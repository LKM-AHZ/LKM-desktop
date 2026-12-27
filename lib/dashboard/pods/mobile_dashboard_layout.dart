import 'dart:convert';

import 'package:island/core/config.dart';
import 'package:island/dashboard/models/mobile_dashboard_layout.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Separate preference key for the phone module layout.
const kAppMobileDashboardLayout = 'app_mobile_dashboard_layout';

final mobileDashboardConfigProvider =
    NotifierProvider<MobileDashboardConfigNotifier, MobileDashboardConfig>(
      MobileDashboardConfigNotifier.new,
    );

class MobileDashboardConfigNotifier extends Notifier<MobileDashboardConfig> {
  @override
  MobileDashboardConfig build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = prefs.getString(kAppMobileDashboardLayout);
    if (stored != null) return MobileDashboardConfig.resolve(stored);
    // First run after the upgrade: keep the old phone card order and any cards
    // the user removed from the mobile layout.
    final legacy = ref
        .read(appSettingsProvider)
        .dashboardConfig
        ?.verticalLayouts;
    return MobileDashboardConfig.fromLegacyLayouts(legacy);
  }

  void save(MobileDashboardConfig config) {
    final normalized = MobileDashboardConfig.resolve(_encode(config));
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(kAppMobileDashboardLayout, _encode(normalized));
    state = normalized;
  }

  void reset() {
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.remove(kAppMobileDashboardLayout);
    state = MobileDashboardConfig.defaults();
  }

  String _encode(MobileDashboardConfig config) => jsonEncode(config.toJson());
}
