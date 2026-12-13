import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// The native context menu registers its channels on the extension package's
// own context, whose mock seam is not re-exported from its public entry point.
// ignore: implementation_imports
import 'package:super_native_extensions/src/native/context.dart';
import 'package:island/chat/widgets/chat_room_list_tile.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme.dart';
import 'package:island/data/database.dart';
import 'package:island/debug/chat_preview_shell.dart';
import 'package:island/debug/chat_preview_scope.dart';
import 'package:island/route.gr.dart';
import 'package:material_ui/material_ui.dart';
import 'package:relative_time/relative_time.dart';
import 'package:shared_preferences/shared_preferences.dart';

late Map<String, dynamic> _translations;

class _Translations extends AssetLoader {
  const _Translations();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      _translations;
}

class _Router extends RootStackRouter {
  _Router(this.home);

  final Widget home;

  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(name: ChatRoomRoute.name, path: '/', builder: (_, _) => home),
    NamedRouteDef(
      name: ChatListRoute.name,
      path: '/chat',
      builder: (_, _) =>
          const ChatPreviewShell(surface: ChatPreviewSurface.list),
    ),
    for (final name in [ChatDetailRoute.name, 'SearchMessagesRoute'])
      NamedRouteDef(
        name: name,
        path: '/preview/$name',
        builder: (_, _) => Scaffold(body: Text(name)),
      ),
  ];
}

/// What a pumped surface leaves behind: the boundary to capture plus the
/// teardown that has to run on the real clock.
class _Surface {
  const _Surface(this.key, this._dispose);

  final GlobalKey key;

  final Future<void> Function() _dispose;

  Future<void> dispose() => _dispose();
}

/// Pumps one chat surface at [size] and returns the boundary to capture.
Future<_Surface> _pump(
  WidgetTester tester,
  ChatPreviewSurface surface,
  Size size, {
  bool dark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  // The chat pages reach for desktop-only affordances (a native context menu
  // and the window drag bridge); pinning the platform keeps them on their
  // desktop branches instead of the mobile ones the test host would pick.
  final previousPlatform = debugDefaultTargetPlatformOverride;
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;

  // The theme builds its font stack from this preference: the first entry is
  // the family and the rest are fallbacks. The test host has no system font
  // fallback, so the emoji face has to be named here or the reaction chips
  // paint as tofu.
  SharedPreferences.setMockInitialValues({
    kAppCustomFonts: 'Nunito,NotoSansSC,Noto Color Emoji',
  });
  final preferences = await SharedPreferences.getInstance();
  final database = AppDatabase.web();
  final realtime = ChatPreviewRealtimeService();

  final container = ProviderContainer(
    overrides: chatPreviewOverrides(
      preferences: preferences,
      database: database,
      chatApi: Dio()..httpClientAdapter = ChatPreviewEmptyAdapter(),
      realtime: realtime,
    ),
  );

  final themes = createAppThemeSet(container.read(appSettingsProvider));

  final key = GlobalKey();
  final router = _Router(
    RepaintBoundary(key: key, child: ChatPreviewShell(surface: surface)),
  );

  await tester.runAsync(() async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: EasyLocalization(
          supportedLocales: const [Locale('zh', 'CN')],
          startLocale: const Locale('zh', 'CN'),
          path: 'assets/i18n',
          assetLoader: const _Translations(),
          saveLocale: false,
          child: Builder(
            builder: (context) => MaterialApp.router(
              routerConfig: router.config(),
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                ...context.localizationDelegates,
                ...GlobalMaterialLocalizations.delegates,
                // The room list tile stamps relative timestamps; without this
                // delegate its lookup throws a null-check error.
                RelativeTimeLocalizations.delegate,
              ],
              theme: dark ? themes.dark : themes.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: true),
                child: child!,
              ),
            ),
          ),
        ),
      ),
    );
    // EasyLocalization paints nothing until its bundle resolves, which needs
    // real time rather than the test clock.
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });

  // The pages keep repeating sync timers, so they never settle.
  for (var i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  // The reaction chips are `Image.asset`, and decoding runs on the real
  // isolate — the fake clock above never lets it finish, which would leave the
  // chips painted without their icon.
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  });
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  return _Surface(key, () async {
    router.dispose();
    container.dispose();
    realtime.close();
    // The store is `NativeDatabase.memory()`, so nothing outlives the process
    // if this never lands. Its flush chain was built inside the fake-async
    // zone and only advances on the real clock, which has already stopped by
    // the time tear-down runs — so it is best-effort rather than awaited.
    unawaited(
      database
          .close()
          .timeout(const Duration(seconds: 2))
          .catchError((Object _) {}),
    );
    debugDefaultTargetPlatformOverride = previousPlatform;
  });
}

Future<void> _capture(GlobalKey key, String name) async {
  final output = Platform.environment['CHAT_SCREENSHOT_DIR'];
  if (output == null) return;
  await TestWidgetsFlutterBinding.instance.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$output/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _disposeTree(WidgetTester tester, _Surface surface) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
  // Bounded: tearing the page down can surface a late plugin error, and an
  // unbounded drain would spin forever if one keeps arriving.
  for (var i = 0; i < 20 && tester.takeException() != null; i++) {}
  // Released inside the test body rather than in a tear-down: the framework
  // verifies that no foundation debug variable outlives it.
  await tester.runAsync(surface.dispose);
}

/// Answers the platform channels the chat surfaces touch while they build.
///
/// The test host has no native side, so an unstubbed channel throws from an
/// async callback that outlives the frame — which the framework reports as a
/// failure even though the page itself painted. The composer creates an audio
/// recorder, and the native context menu the room list builds registers its own
/// message channels.
void _mockPlatformChannels() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  messenger.setMockMethodCallHandler(
    const MethodChannel('com.llfbandit.record/messages'),
    (call) async => null,
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.irondash.engine_context'),
    (call) async => 0,
  );

  final nativeContext = superNativeExtensionsContext;
  // `MockMessageChannelContext` lives in `irondash_message_channel`, which is
  // not a direct dependency; duck-type the two handlers it exposes instead of
  // pulling that package into the test's imports.
  final dynamic mockContext = nativeContext;
  try {
    for (final channel in const ['MenuManager', 'DragManager']) {
      mockContext.registerMockChannelHandler(
        channel,
        (dynamic message) async => const ['ok', null],
      );
    }
  } on NoSuchMethodError {
    // A real native context is in play; nothing to stub.
  }
}

/// Registers the app's bundled fonts plus the host's emoji face.
///
/// The test host has no system font fallback, so anything the bundled faces do
/// not cover would paint as tofu. Three gaps matter for the chat surfaces: the
/// framework's `MaterialIcons` (the room header's call and overflow buttons),
/// the `MaterialSymbols` package face, and emoji (the reaction chips and the
/// timeline's reaction symbols).
Future<void> _loadFonts() async {
  final faces = <(String, String)>[
    ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ('Nunito', 'assets/fonts/Nunito-Regular.ttf'),
    ('NotoSansSC', 'assets/fonts/NotoSansSC-Regular.otf'),
    // `Symbols` picks its face from the name suffix, so all three variants
    // have to be registered or the ones the chat pages use would tofu.
    for (final variant in ['Outlined', 'Rounded', 'Sharp'])
      (
        'packages/material_symbols_icons/MaterialSymbols$variant',
        'packages/material_symbols_icons/lib/fonts/MaterialSymbols$variant.ttf',
      ),
  ];
  for (final (family, asset) in faces) {
    await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
  }

  const emojiPath = '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf';
  final emojiFile = File(emojiPath);
  if (emojiFile.existsSync()) {
    await (FontLoader('Noto Color Emoji')
          ..addFont(
            Future.value(
              ByteData.sublistView(
                Uint8List.fromList(emojiFile.readAsBytesSync()),
              ),
            ),
          ))
        .load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    _mockPlatformChannels();
    _translations =
        jsonDecode(await rootBundle.loadString('assets/i18n/zh-CN.json'))
            as Map<String, dynamic>;
    await _loadFonts();
  });

  // Wide is the chat tab's master-detail: the list aside and the room card are
  // one page, so they are captured together. Narrow has two separate pages.
  for (final (name, dark) in [('light', false), ('dark', true)]) {
    testWidgets('split $name renders the restyled desktop chat tab', (
      tester,
    ) async {
      final surface = await _pump(
        tester,
        ChatPreviewSurface.split,
        const Size(1280, 900),
        dark: dark,
      );
      try {
        expect(tester.takeException(), isNull);
        // Both panes have to survive the restyle in one frame. The newest
        // message shows twice here: once as the room's last bubble and once as
        // the list tile's preview line.
        expect(find.byType(ChatRoomListTile), findsWidgets);
        expect(find.text('设计评审'), findsWidgets);
        expect(find.text('那我把间距统一到 SolSpace 上'), findsWidgets);
        expect(find.text('早上好，评审的稿子我已经放到共享盘了。'), findsOneWidget);
        expect(
          find.text('空状态也统一成 EmptyState 了，不再是裸的一行字。'),
          findsOneWidget,
        );

        await _capture(surface.key, 'lkm-chat-split-$name');
      } finally {
        await _disposeTree(tester, surface);
      }
    });

    testWidgets('room $name renders the restyled timeline', (tester) async {
      final surface = await _pump(
        tester,
        ChatPreviewSurface.room,
        const Size(420, 900),
        dark: dark,
      );
      try {
        expect(tester.takeException(), isNull);
        // The fixture timeline is what the room paints: the plain group, the
        // reply with its quote, the reaction row, the edited message and the
        // thread root all have to survive the restyle.
        expect(find.text('那我把间距统一到 SolSpace 上'), findsOneWidget);
        expect(find.text('早上好，评审的稿子我已经放到共享盘了。'), findsOneWidget);
        expect(
          find.text('空状态也统一成 EmptyState 了，不再是裸的一行字。'),
          findsOneWidget,
        );

        await _capture(surface.key, 'lkm-chat-room-$name');
      } finally {
        await _disposeTree(tester, surface);
      }
    });

    testWidgets('list $name renders the restyled rooms', (tester) async {
      final surface = await _pump(
        tester,
        ChatPreviewSurface.list,
        const Size(420, 900),
        dark: dark,
      );
      try {
        expect(tester.takeException(), isNull);
        expect(find.byType(ChatRoomListTile), findsWidgets);
        expect(find.text('设计评审'), findsWidgets);

        await _capture(surface.key, 'lkm-chat-list-$name');
      } finally {
        await _disposeTree(tester, surface);
      }
    });
  }
}
