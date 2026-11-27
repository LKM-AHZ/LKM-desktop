import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:island/chat/backend/chat_support_api.dart';
import 'package:island/core/api/api_client.dart';

/// Canned LKM chat endpoints; the backend answers these with bare JSON.
class _SupportAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final body = switch (path) {
      '/chat/uids/resolve' => [
        {'account_id': 'acct-1', 'tinode_uid': 'usrABC123'},
      ],
      '/chat/profiles/resolve' => [
        {
          'tinode_uid': 'usrABC123',
          'account_id': 'acct-1',
          'username': 'bob',
          'name': 'Bob',
          'avatar_url': 'https://cdn.example/a.png',
        },
      ],
      '/chat/invites' => [
        {
          'id': 'inv-1',
          'room_id': 'grpRoom',
          'room_name': 'Room',
          'inviter_id': 'acct-2',
          'inviter_name': 'Alice',
          'role': 0,
          'status': 'pending',
          'created_at': '2026-11-27T00:00:00Z',
        },
      ],
      '/chat/users/search' => [
        {
          'id': 'acct-1',
          'name': 'bob',
          'nick': 'Bob',
          'language': 'zh',
          'region': '',
          'is_superuser': false,
          'profile': {
            'id': 'acct-1',
            'experience': 0,
            'level': 1,
            'leveling_progress': 0.0,
            'picture': null,
            'background': null,
            'verification': null,
            'created_at': '2026-11-27T00:00:00Z',
            'updated_at': '2026-11-27T00:00:00Z',
            'deleted_at': null,
          },
          'created_at': '2026-11-27T00:00:00Z',
          'updated_at': '2026-11-27T00:00:00Z',
          'deleted_at': null,
        },
      ],
      _ => {'code': 404, 'message': 'unexpected $path'},
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: const ['application/json'],
      },
    );
  }
}

ChatSupportApi _api() {
  final dio = Dio()..httpClientAdapter = _SupportAdapter();
  return ChatSupportApi(
    ApiClient(serverUrl: 'http://test', dio: dio, tokenProvider: () async => 't'),
  );
}

void main() {
  final api = _api();

  test('resolves an account id to a Tinode uid', () async {
    expect(await api.resolveUid('acct-1'), 'usrABC123');
    expect(await api.resolveUid('acct-other'), isNull);
  });

  test('resolves Tinode uids to LKM profiles', () async {
    final profiles = await api.resolveProfiles(['usrABC123']);
    expect(profiles['usrABC123']!.accountId, 'acct-1');
    expect(profiles['usrABC123']!.name, 'Bob');
    expect(profiles['usrABC123']!.avatarUrl, 'https://cdn.example/a.png');
  });

  test('lists pending invites with their room', () async {
    final invites = await api.listInvites();
    expect(invites, hasLength(1));
    expect(invites.single.roomId, 'grpRoom');
    expect(invites.single.roomName, 'Room');
    expect(invites.single.inviterName, 'Alice');
  });

  test('searches LKM accounts for the picker', () async {
    final accounts = await api.searchAccounts('bo');
    expect(accounts.single.id, 'acct-1');
    expect(accounts.single.nick, 'Bob');
  });
}
