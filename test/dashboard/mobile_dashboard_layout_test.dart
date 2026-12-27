import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/dashboard/models/mobile_dashboard_layout.dart';
import 'package:island/dashboard/pods/mobile_dashboard_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MobileDashboardConfig', () {
    test('defaults expose every module in the approved phone order', () {
      final config = MobileDashboardConfig.defaults();

      expect(config.version, MobileDashboardConfig.currentVersion);
      expect(config.modules.map((module) => module.id), [
        'hero',
        'nextUp',
        'miniApps',
        'overview',
        'spotlight',
        'questions',
        'projects',
        'columns',
        'competitions',
      ]);
      expect(config.modules.every((module) => module.visible), isTrue);
    });

    test('round-trips order, visibility and variant', () {
      final original = MobileDashboardConfig(
        modules: const [
          MobileDashboardModuleConfig(id: 'nextUp', variant: 'standard'),
          MobileDashboardModuleConfig(id: 'hero', visible: false),
          MobileDashboardModuleConfig(id: 'miniApps'),
          MobileDashboardModuleConfig(id: 'overview'),
          MobileDashboardModuleConfig(id: 'spotlight'),
          MobileDashboardModuleConfig(id: 'questions'),
          MobileDashboardModuleConfig(id: 'projects', visible: false),
          MobileDashboardModuleConfig(id: 'columns'),
          MobileDashboardModuleConfig(id: 'competitions'),
        ],
      );

      final restored = MobileDashboardConfig.resolve(
        jsonEncode(original.toJson()),
      );

      expect(
        restored.modules.map((module) => module.id),
        original.modules.map((module) => module.id),
      );
      expect(restored.modules.first.variant, 'standard');
      expect(
        restored.modules.firstWhere((module) => module.id == 'hero').visible,
        isFalse,
      );
      expect(
        restored.modules
            .firstWhere((module) => module.id == 'projects')
            .visible,
        isFalse,
      );
    });

    test('drops unknown and duplicate entries, appends missing as hidden', () {
      final raw = jsonEncode({
        'version': 2,
        'items': [
          {'id': 'spotlight', 'visible': true, 'variant': 'auto'},
          {'id': 'unknown', 'visible': true},
          {'id': 'spotlight', 'visible': false},
          {'id': 'hero', 'visible': false},
          {'id': 'miniApps', 'visible': 'yes'},
        ],
      });

      final config = MobileDashboardConfig.resolve(raw);

      expect(config.modules.first.id, 'spotlight');
      expect(
        config.modules.firstWhere((module) => module.id == 'spotlight').visible,
        isTrue,
      );
      expect(
        config.modules.firstWhere((module) => module.id == 'hero').visible,
        isFalse,
      );
      // Invalid visibility values fall back to visible rather than crashing.
      expect(
        config.modules.firstWhere((module) => module.id == 'miniApps').visible,
        isTrue,
      );
      expect(config.modules.length, MobileDashboardModules.defaultOrder.length);
      expect(
        config.modules.firstWhere((module) => module.id == 'questions').visible,
        isFalse,
      );
      expect(
        MobileDashboardConfig.resolve('{bad json').visibleModuleIds,
        MobileDashboardConfig.defaults().visibleModuleIds,
      );
    });

    test('migrates the legacy mobile card order and removed cards', () {
      final fromLegacy = MobileDashboardConfig.fromLegacyLayouts([
        'competitions',
        'questions',
      ]);

      expect(
        fromLegacy.modules
            .where((module) => module.visible)
            .map((module) => module.id),
        [
          'hero',
          'nextUp',
          'miniApps',
          'overview',
          'spotlight',
          'competitions',
          'questions',
        ],
      );
      expect(
        fromLegacy.modules
            .firstWhere((module) => module.id == 'projects')
            .visible,
        isFalse,
      );
      expect(
        MobileDashboardConfig.fromLegacyLayouts(null).visibleModuleIds,
        MobileDashboardModules.defaultOrder,
      );
    });
  });

  group('mobileDashboardConfigProvider', () {
    test(
      'falls back to legacy vertical layouts until it saves its own',
      () async {
        SharedPreferences.setMockInitialValues({
          kAppDashboardConfig: jsonEncode(
            DashboardConfig(
              verticalLayouts: const ['columns', 'questions'],
              horizontalLayouts: const [
                'questions',
                'projects',
                'columns',
                'competitions',
              ],
              showSearchBar: false,
              showClockAndCountdown: false,
            ).toJson(),
          ),
        });
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        final migrated = container.read(mobileDashboardConfigProvider);
        expect(
          migrated.modules
              .where((module) => module.visible)
              .map((module) => module.id),
          containsAllInOrder(['hero', 'columns', 'questions']),
        );
        expect(
          migrated.modules
              .firstWhere((module) => module.id == 'projects')
              .visible,
          isFalse,
        );

        final next = MobileDashboardConfig(
          modules: const [
            MobileDashboardModuleConfig(id: 'miniApps'),
            MobileDashboardModuleConfig(id: 'hero', visible: false),
          ],
        );
        container.read(mobileDashboardConfigProvider.notifier).save(next);
        expect(prefs.getString(kAppMobileDashboardLayout), isNotNull);
        final reloaded = container.read(mobileDashboardConfigProvider);
        expect(reloaded.modules.first.id, 'miniApps');
        expect(
          reloaded.modules.firstWhere((module) => module.id == 'hero').visible,
          isFalse,
        );
        // Missing known modules are appended hidden so the editor can restore
        // them without losing the saved order.
        expect(
          reloaded.modules.length,
          MobileDashboardModules.defaultOrder.length,
        );

        container.read(mobileDashboardConfigProvider.notifier).reset();
        expect(prefs.getString(kAppMobileDashboardLayout), isNull);
        expect(
          container.read(mobileDashboardConfigProvider).visibleModuleIds,
          MobileDashboardModules.defaultOrder,
        );
      },
    );
  });
}
