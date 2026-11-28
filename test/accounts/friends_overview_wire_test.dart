import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:island/accounts/widgets/account/friends_overview.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/api_session.dart';

/// Answers the `/stargate` compatibility surface: a bare JSON list with no
/// ApiResp envelope, which is what the backend actually returns.
class _StargateAdapter implements HttpClientAdapter {
  _StargateAdapter(this.friends);

  final List<Map<String, dynamic>> friends;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(friends),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _account(String id) => {
  'id': id,
  'name': 'user_$id',
  'nick': 'User $id',
  'language': 'zh-CN',
  'region': '',
  'is_superuser': false,
  'automated_id': null,
  'profile': {
    'id': id,
    'experience': 0,
    'level': 1,
    'leveling_progress': 0.0,
    'picture': null,
    'background': null,
    'verification': null,
    'created_at': '2026-11-01T00:00:00Z',
    'updated_at': '2026-11-01T00:00:00Z',
    'deleted_at': null,
  },
  'perk_subscription': null,
  'activated_at': null,
  'created_at': '2026-11-01T00:00:00Z',
  'updated_at': '2026-11-01T00:00:00Z',
  'deleted_at': null,
};

Map<String, dynamic> _overview(String id) => {
  'account': _account(id),
  'status': {
    'id': 'status-$id',
    'attitude': 0,
    'is_online': true,
    'is_customized': false,
    'type': 0,
    'label': '',
    'meta': null,
    'account_id': id,
    'created_at': '2026-11-01T00:00:00Z',
    'updated_at': '2026-11-01T00:00:00Z',
    'deleted_at': null,
  },
  'activities': <Map<String, dynamic>>[],
};

Future<ProviderContainer> _container(_StargateAdapter adapter) async {
  SharedPreferences.setMockInitialValues({
    apiTokenStoreKey('https://community.example'): jsonEncode({
      'access_token': 'test-token',
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  final session = ApiSession(
    prefs: prefs,
    serverUrl: 'https://community.example',
    dio: Dio()..httpClientAdapter = adapter,
  );
  final container = ProviderContainer(
    overrides: [lkmApiSessionProvider.overrideWithValue(session)],
  );
  addTearDown(() {
    container.dispose();
    session.dispose();
  });
  final subscription = container.listen(friendsOverviewProvider, (_, _) {});
  addTearDown(subscription.close);
  return container;
}

String _jwt(Map<String, dynamic> payload) {
  String segment(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${segment({'alg': 'none'})}.${segment(payload)}.sig';
}

void main() {
  test('userId is the access token user_id claim', () async {
    SharedPreferences.setMockInitialValues({
      apiTokenStoreKey('https://community.example'): jsonEncode({
        'access_token': _jwt({'user_id': 'account-1'}),
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final session = ApiSession(
      prefs: prefs,
      serverUrl: 'https://community.example',
    );
    addTearDown(session.dispose);

    expect(session.userId, 'account-1');
  });

  test('parses the bare-list overview from the LKM stargate surface', () async {
    final adapter = _StargateAdapter([_overview('a'), _overview('b')]);
    final container = await _container(adapter);

    final friends = await container.read(friendsOverviewProvider.future);

    expect(friends.map((f) => f.account.id), ['a', 'b']);
    expect(friends.first.status.isOnline, isTrue);
    expect(adapter.requests.single.path, '/stargate/friends/overview');
    expect(adapter.requests.single.queryParameters, isEmpty);
  });

  test('the expanded provider asks for offline friends too', () async {
    final adapter = _StargateAdapter([_overview('a')]);
    final container = await _container(adapter);
    final subscription = container.listen(
      friendsOverviewExpandedProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    final friends = await container.read(
      friendsOverviewExpandedProvider.future,
    );

    expect(friends, hasLength(1));
    expect(
      adapter.requests.last.queryParameters,
      containsPair('includeOffline', 'true'),
    );
  });

  test('a signed-out session does not call the backend', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final adapter = _StargateAdapter([]);
    final session = ApiSession(
      prefs: prefs,
      serverUrl: 'https://community.example',
      dio: Dio()..httpClientAdapter = adapter,
    );
    final container = ProviderContainer(
      overrides: [lkmApiSessionProvider.overrideWithValue(session)],
    );
    addTearDown(() {
      container.dispose();
      session.dispose();
    });
    final subscription = container.listen(friendsOverviewProvider, (_, _) {});
    addTearDown(subscription.close);

    expect(await container.read(friendsOverviewProvider.future), isEmpty);
    expect(adapter.requests, isEmpty);
  });
}
