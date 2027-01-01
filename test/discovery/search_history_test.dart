import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/discovery/pods/search_pods.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('search history deduplicates, removes and clears entries', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(searchHistoryProvider.notifier);
    notifier.add('AI 智能体');
    notifier.add('线性代数');
    notifier.add('AI 智能体');

    expect(container.read(searchHistoryProvider), ['AI 智能体', '线性代数']);
    await Future<void>.delayed(Duration.zero);
    expect(prefs.getStringList('universal_search_history_v1'), [
      'AI 智能体',
      '线性代数',
    ]);

    notifier.remove('线性代数');
    expect(container.read(searchHistoryProvider), ['AI 智能体']);

    notifier.clear();
    expect(container.read(searchHistoryProvider), isEmpty);
  });

  test('search history is capped at ten entries', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(searchHistoryProvider.notifier);
    for (var i = 0; i < 12; i++) {
      notifier.add('query-$i');
    }

    final history = container.read(searchHistoryProvider);
    expect(history.length, kSearchHistoryLimit);
    expect(history.first, 'query-11');
    expect(history.last, 'query-2');
  });
}
