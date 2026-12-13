/// Standalone visual preview. Does not start networking or account bootstrap.
/// flutter run -d linux -t lib/debug/startup_splash_preview.dart
/// Add --dart-define=STARTUP_PREVIEW_STATE=offline (or ready / skipped),
///     --dart-define=STARTUP_PREVIEW_DARK=true to inspect other states.
library;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/desktop_multiview.dart';
import 'package:island/core/lifecycle.dart';
import 'package:island/core/multiview/multiview.dart' as mvd;
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/startup_splash_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  SolianWidgetsFlutterBinding();
  // Keep preview settings in memory, separate from the installed app.
  // This entry point is a visual fixture, so the testing store is intentional.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  final themes = createAppThemeSet(container.read(appSettingsProvider));
  container.dispose();
  await EasyLocalization.ensureInitialized();

  Widget localized(Widget child) => Directionality(
    textDirection: TextDirection.ltr,
    child: EasyLocalization(
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
        Locale('zh', 'TW'),
      ],
      fallbackLocale: const Locale('en', 'US'),
      startLocale: const Locale('zh', 'CN'),
      saveLocale: false,
      path: 'assets/i18n',
      child: child,
    ),
  );

  if (isMultiViewDesktopSupported) {
    // The native desktop runners keep their primary window hidden until the
    // multiview host renders its first frame and explicitly shows that window.
    multiViewDesktopEnabled = true;
    mvd.runMultiApp(
      home: (context, id) => _Preview(themes: themes),
      globalScope: localized,
      config: mvd.MultiAppConfig(
        mainWindowOptions: const mvd.WindowOptions(
          title: 'LKM · 加载页预览',
          size: Size(1100, 760),
          minimumSize: Size(320, 320),
          titleBarStyle: mvd.TitleBarStyle.normal,
          windowButtonVisibility: true,
          showOnInit: true,
        ),
      ),
    );
  } else {
    runApp(localized(_Preview(themes: themes)));
  }
}

class _Preview extends StatefulWidget {
  final ThemeSet themes;

  const _Preview({required this.themes});

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  String _state = const String.fromEnvironment('STARTUP_PREVIEW_STATE');

  @override
  Widget build(BuildContext context) {
    final offline = _state == 'offline';
    final skipped = _state == 'skipped';
    final ready = _state == 'ready';
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        ...context.localizationDelegates,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: widget.themes.light,
      darkTheme: widget.themes.dark,
      themeMode: const bool.fromEnvironment('STARTUP_PREVIEW_DARK')
          ? ThemeMode.dark
          : ThemeMode.light,
      home: StartupSplashView(
        progress: ready || skipped
            ? 1
            : offline
            ? 0
            : 0.625,
        status:
            (offline
                    ? 'startupNoInternet'
                    : skipped
                    ? 'startupIncomplete'
                    : ready
                    ? 'startupReady'
                    : 'startupStageLocalNotifications')
                .tr(),
        isBusy: !offline && !ready && !skipped,
        isErrored: offline || skipped,
        version: '0.1.1+1',
        actionLabel: offline
            ? 'retry'.tr()
            : skipped
            ? 'startupContinue'.tr()
            : 'startupSkipOptional'.tr(),
        onAction: ready
            ? null
            : () => setState(() => _state = offline ? '' : 'ready'),
      ),
    );
  }
}
