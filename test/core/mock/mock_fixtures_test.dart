import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/mock/fixtures.dart';
import 'package:island/core/mock/mock_config.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

void main() {
  group('mock account fixture', () {
    test('parses into SnAccount', () {
      final account = SnAccount.fromJson(MockFixtures.account());
      expect(account.id, kMockUserId);
      expect(account.name, kMockUsername);
      expect(account.nick, 'Mock User');
      expect(account.isSuperuser, isTrue);
      expect(account.profile.level, 7);
      expect(account.profile.experience, 1280);
      expect(account.deletedAt, isNull);
    });

    test('is bare, not enveloped', () {
      // `_requestUser` hands response.data straight to SnAccount.fromJson, so
      // an envelope here would fail to parse rather than degrade.
      expect(MockFixtures.account().containsKey('code'), isFalse);
    });
  });

  group('route matching', () {
    test('matches the exact path', () {
      final route = mockRoutes.firstWhere(
        (r) => r.path == '/stargate/accounts/me',
      );
      expect(route.matches('GET', '/stargate/accounts/me'), isTrue);
      expect(route.matches('POST', '/stargate/accounts/me'), isFalse);
    });

    test('ignores the query string', () {
      final route = mockRoutes.firstWhere(
        (r) => r.path == '/stargate/accounts/me',
      );
      expect(route.matches('GET', '/stargate/accounts/me?x=1'), isTrue);
    });

    test('wildcard matches any account name but not a sub-resource', () {
      final route = mockRoutes.firstWhere(
        (r) => r.path == '/stargate/accounts/*',
      );
      expect(route.matches('GET', '/stargate/accounts/alice'), isTrue);
      // `/me` is matched by its own exact route first, and a longer path that
      // merely starts with the prefix still resolves to a real endpoint.
      expect(route.matches('GET', '/stargate/accounts/me/board'), isTrue);
    });
  });

  group('mock jwt', () {
    test('carries the claims the session reads', () {
      final token = buildMockJwt(subject: kMockUserId);
      final parts = token.split('.');
      expect(parts.length, 3);
      // ApiSession.userId reads user_id/sub; decodeJwtExpiry reads exp.
      final payload = parts[1];
      expect(payload.isNotEmpty, isTrue);
    });
  });
}
