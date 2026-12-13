/// flutter run --debug -d linux -t lib/debug/chat_preview.dart
///
/// Renders the real chat surfaces against local fixtures, with no server, no
/// socket and no account. Toggle what it shows with `--dart-define`:
///   CHAT_PREVIEW_PAGE=split|room|list  (default split)
///   CHAT_PREVIEW_DARK=true|false      (default false)
library;

import 'package:auto_route/auto_route.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/desktop_multiview.dart';
import 'package:island/core/lifecycle.dart';
import 'package:island/core/multiview/multiview.dart' as mvd;
import 'package:island/core/theme.dart';
import 'package:island/data/database.dart';
import 'package:island/debug/chat_preview_shell.dart';
import 'package:island/debug/chat_preview_scope.dart';
import 'package:island/route.gr.dart';
import 'package:material_ui/material_ui.dart';
import 'package:relative_time/relative_time.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _page = String.fromEnvironment(
  'CHAT_PREVIEW_PAGE',
  defaultValue: 'split',
);
const _dark = bool.fromEnvironment('CHAT_PREVIEW_DARK');

Future<void> main() async {
  SolianWidgetsFlutterBinding();
  // A separate in-memory preference store keeps installed app settings intact.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});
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
  await EasyLocalization.ensureInitialized();
  Widget scope(Widget child) => UncontrolledProviderScope(
    container: container,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: EasyLocalization(
        supportedLocales: const [Locale('zh', 'CN'), Locale('en', 'US')],
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('zh', 'CN'),
        saveLocale: false,
        path: 'assets/i18n',
        child: child,
      ),
    ),
  );

  if (isMultiViewDesktopSupported) {
    multiViewDesktopEnabled = true;
    mvd.runMultiApp(
      home: (_, _) => const _PreviewApp(),
      globalScope: scope,
      config: mvd.MultiAppConfig(
        mainWindowOptions: const mvd.WindowOptions(
          title: 'LKM · 聊天预览',
          size: Size(1280, 900),
          minimumSize: Size(320, 320),
          titleBarStyle: mvd.TitleBarStyle.normal,
          windowButtonVisibility: true,
          showOnInit: true,
        ),
      ),
    );
  } else {
    runApp(scope(const _PreviewApp()));
  }
}

class _PreviewApp extends ConsumerStatefulWidget {
  const _PreviewApp();

  @override
  ConsumerState<_PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends ConsumerState<_PreviewApp> {
  final _router = _PreviewRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themes = ref.watch(themeProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router.config(),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        ...context.localizationDelegates,
        ...GlobalMaterialLocalizations.delegates,
        // The room list tile stamps relative timestamps; without this delegate
        // its lookup throws a null-check error.
        RelativeTimeLocalizations.delegate,
      ],
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
    );
  }
}

/// The room page reads its leading button and its detail push from the router,
/// so the preview registers the real route names and stubs their destinations.
class _PreviewRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(
      name: ChatRoomRoute.name,
      path: '/',
      builder: (_, _) => ChatPreviewShell(
        surface: switch (_page) {
          'list' => ChatPreviewSurface.list,
          'room' => ChatPreviewSurface.room,
          _ => ChatPreviewSurface.split,
        },
      ),
    ),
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
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: Text('LKM · $name')),
          body: Center(
            child: TextButton.icon(
              onPressed: () => context.router.maybePop(),
              icon: const Icon(Icons.arrow_back),
              label: Text('back'.tr()),
            ),
          ),
        ),
      ),
  ];
}
