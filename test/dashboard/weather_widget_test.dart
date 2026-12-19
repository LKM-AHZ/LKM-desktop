import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/dashboard/widgets/weather.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Translations extends AssetLoader {
  const _Translations();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('assets/i18n/en-US.json').readAsStringSync())
          as Map<String, dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  for (final (size, scale) in [
    (const Size(700, 900), 1.0),
    (const Size(320, 568), 2.0),
  ]) {
    testWidgets(
      'weather detail tolerates null metrics at ${size.width}/$scale',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance(),
            now = DateTime.now().toUtc();
        final weather = WeatherSnapshot.fromJson({
          'schema_version': 1,
          'latitude': 39.9,
          'longitude': 116.4,
          'location_label': 'Beijing',
          'timezone': 'Asia/Shanghai',
          'provider_id': 'qweather',
          'attributions': [
            {'name': 'QWeather', 'url': 'https://www.qweather.com/'},
          ],
          'licence_url': 'https://dev.qweather.com/en/terms/',
          'fetched_at': now.toIso8601String(),
          'weather_code': 999,
          'hourly': [
            {'time': now.toIso8601String()},
          ],
          'daily': [
            {'date': '2099-01-01'},
          ],
        });
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('en', 'US')],
            startLocale: const Locale('en', 'US'),
            path: 'unused',
            assetLoader: const _Translations(),
            child: ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                weatherSnapshotProvider.overrideWith((ref) async => weather),
              ],
              child: Builder(
                builder: (context) => MaterialApp(
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: [
                    ...context.localizationDelegates,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: const Scaffold(body: WeatherDetailSheet()),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.textContaining('NaN'), findsNothing);
        expect(find.textContaining('暂无'), findsNothing);
        await tester.scrollUntilVisible(
          find.textContaining('QWeather'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('QWeather'), findsWidgets);
        expect(find.textContaining('Open-Meteo'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
