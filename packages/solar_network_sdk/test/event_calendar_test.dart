import 'package:solar_network_sdk/solar_network_sdk.dart';
import 'package:test/test.dart';

void main() {
  group('SnEventCalendarEntry', () {
    test('fromJson handles account with null profile in user_events', () {
      final entry = SnEventCalendarEntry.fromJson({
        'date': '2026-11-21T00:00:00Z',
        'check_in_result': {
          'id': 'check-in-1',
          'level': 4,
          'tips': const <Map<String, dynamic>>[],
          'fortune_report': null,
          'account_id': 'acc-1',
          'account': null,
          'created_at': '2026-11-21T00:00:00Z',
          'updated_at': '2026-11-21T00:00:00Z',
          'deleted_at': null,
        },
        'statuses': const <Map<String, dynamic>>[],
        'user_events': [
          {
            'id': 'evt-1',
            'title': 'Birthday',
            'start_time': '2026-11-21T00:00:00Z',
            'end_time': '2026-11-21T23:59:59Z',
            'account_id': 'acc-2',
            'account': {
              'id': 'acc-2',
              'name': 'friend',
              'nick': 'Friend',
              'language': 'en',
              'is_superuser': false,
              'automated_id': null,
              'profile': null,
              'perk_subscription': null,
              'badges': [
                {
                  'id': 'badge-1',
                  'type': 'supporter',
                  'label': 'Supporter',
                  'caption': null,
                  'meta': null,
                  'expired_at': null,
                  'account_id': 'acc-2',
                  'created_at': '2026-11-21T00:00:00Z',
                  'updated_at': '2026-11-21T00:00:00Z',
                  'activated_at': null,
                  'deleted_at': null,
                },
              ],
              'contacts': const <Map<String, dynamic>>[],
              'activated_at': null,
              'created_at': '2026-11-21T00:00:00Z',
              'updated_at': '2026-11-21T00:00:00Z',
              'deleted_at': null,
            },
            'created_at': '2026-11-21T00:00:00Z',
            'updated_at': '2026-11-21T00:00:00Z',
          },
        ],
        'notable_days': const <Map<String, dynamic>>[],
      });

      expect(entry.checkInResult?.level, 4);
      expect(entry.userEvents, hasLength(1));
      final account = entry.userEvents.first.account;
      expect(account, isNotNull);
      expect(account!.profile.id, isEmpty);
      expect(account.badges.first.meta, isEmpty);
    });
  });
}
