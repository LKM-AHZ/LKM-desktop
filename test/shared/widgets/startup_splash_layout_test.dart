import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/app_startup_progress.dart';
import 'package:island/shared/widgets/startup_splash_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

late ThemeSet _themes;
late Map<String, Map<String, dynamic>> _translations;

class _LoadedTranslations extends AssetLoader {
  const _LoadedTranslations();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      _translations[locale.toString()]!;
}

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  bool dark = false,
  bool reducedMotion = true,
  double textScale = 1,
  String status = 'Preparing local notifications',
  bool isErrored = false,
  Locale locale = const Locale('en', 'US'),
  String? actionLabel,
  VoidCallback? onAction,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en', 'US'), Locale('zh', 'CN')],
      startLocale: locale,
      path: 'assets/i18n',
      assetLoader: const _LoadedTranslations(),
      saveLocale: false,
      child: Builder(
        builder: (context) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: [
            ...context.localizationDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: dark ? _themes.dark : _themes.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: reducedMotion,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
          home: StartupSplashView(
            progress: 0.625,
            status: status,
            isBusy: !isErrored,
            isErrored: isErrored,
            version: '0.1.1+1',
            actionLabel: actionLabel,
            onAction: onAction,
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  if (reducedMotion || isErrored) await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    final previousPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    _themes = createAppThemeSet(container.read(appSettingsProvider));
    debugDefaultTargetPlatformOverride = previousPlatform;
    container.dispose();
    await EasyLocalization.ensureInitialized();
    _translations = {};
    for (final locale in ['en-US', 'zh-CN']) {
      _translations[locale.replaceAll('-', '_')] =
          jsonDecode(await rootBundle.loadString('assets/i18n/$locale.json'))
              as Map<String, dynamic>;
    }
    for (final (family, asset) in [
      ('Nunito', 'assets/fonts/Nunito-Regular.ttf'),
      ('NotoSansSC', 'assets/fonts/NotoSansSC-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  for (final (name, size) in [
    ('phone', const Size(390, 844)),
    ('small phone', const Size(320, 568)),
    ('desktop', const Size(1440, 900)),
    ('short landscape', const Size(844, 390)),
  ]) {
    testWidgets(
      '$name: readable LKM branding, status and single progress bar',
      (tester) async {
        await _pump(tester, size);
        expect(tester.takeException(), isNull);
        expect(find.text('LKM'), findsOneWidget);
        expect(find.text('Phientist'), findsOneWidget);
        expect(find.text('Solar Network'), findsNothing);
        expect(find.text('v0.1.1+1'), findsOneWidget);
        expect(find.text('63%'), findsOneWidget);
        expect(find.byType(StartupProgressBar), findsOneWidget);
        expect(
          tester
              .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator),
              )
              .value,
          0.625,
        );
        expect(find.byKey(const Key('startup-orbit-artwork')), findsOneWidget);
        expect(tester.binding.hasScheduledFrame, isFalse);
      },
    );
  }

  testWidgets(
    'Chinese locale renders with the Material localization delegates',
    (tester) async {
      await _pump(
        tester,
        const Size(390, 844),
        locale: const Locale('zh', 'CN'),
      );
      expect(find.text('理科迷'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'dark mode, large text and long offline message remain scrollable; retry works',
    (tester) async {
      var retried = false;
      const message =
          'No internet connection. Waiting to resume startup. Please check your network and try again.';
      await _pump(
        tester,
        const Size(320, 568),
        dark: true,
        textScale: 2,
        status: message,
        isErrored: true,
        actionLabel: 'Retry',
        onAction: () => retried = true,
      );
      expect(tester.takeException(), isNull);
      expect(find.text(message), findsOneWidget);
      expect(find.text('63%'), findsNothing);
      await tester.ensureVisible(find.text('Retry'));
      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'orbit animation stops for reduced motion and when startup stops',
    (tester) async {
      await _pump(tester, const Size(390, 844), reducedMotion: false);
      expect(tester.binding.hasScheduledFrame, isTrue);
      await _pump(tester, const Size(390, 844), reducedMotion: true);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await _pump(
        tester,
        const Size(390, 844),
        reducedMotion: false,
        isErrored: true,
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );
}
