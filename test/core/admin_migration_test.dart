import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:island/admin/widgets/admin_bot_tab.dart';
import 'package:island/admin/widgets/admin_dashboard_tab.dart';
import 'package:island/admin/widgets/admin_users_tab.dart';
import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/core/api/admin_api.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/config.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handle);
  final ResponseBody Function(RequestOptions) handle;
  final requests = <RequestOptions>[];
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(options);
    return handle(options);
  }
}

ResponseBody _json(
  Object? data, {
  int code = 0,
  Map<String, List<String>>? headers,
}) => ResponseBody.fromString(
  jsonEncode({'code': code, 'data': data, 'message': 'result'}),
  200,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
    ...?headers,
  },
);
ResponseBody _rawJson(Object? data, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);
String _token() =>
    'h.${base64Url.encode(utf8.encode(jsonEncode({'exp': DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000})))}.s';
const _user = {
  'id': 'u1',
  'username': 'alice',
  'account_level': 'normal',
  'is_locked': true,
  'created_at': '2026-11-12T00:00:00Z',
  'email': 'a@example.test',
};
const _admission = {
  'user_id': 'u1',
  'username': 'alice',
  'account_level': 'normal',
  'admission_status': 'pending',
  'apply_reason': 'Science',
  'applied_at': '2026-11-12T00:00:00Z',
};
Future<AdminApi> _api(
  _Adapter adapter, {
  String server = 'http://localhost:8000',
  bool login = true,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final api = AdminApi(
    client: ApiClient(
      serverUrl: server,
      dio: Dio()..httpClientAdapter = adapter,
    ),
    prefs: prefs,
  );
  if (login) {
    await prefs.setString(api.accessStoreKey, _token());
    await prefs.setString(api.refreshStoreKey, 'refresh');
  }
  api.restore();
  return api;
}

Future<void> _pump(WidgetTester tester, AdminApi api, Widget child) async {
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await tester.runAsync(() async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en')],
        path: 'assets/i18n',
        saveLocale: false,
        child: ProviderScope(
          overrides: [
            adminApiProvider.overrideWithValue(api),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: Builder(
            builder: (context) => MaterialApp(
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              home: Scaffold(body: child),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'admin projections use real stats/trend/queues and paginated user contract',
    () async {
      final adapter = _Adapter(
        (o) => switch (o.path) {
          '/admin/stats' => _json({
            'user_count': 4,
            'post_count': 3,
            'file_count': 2,
            'file_pending_count': 1,
          }),
          '/admin/stats/trend' => _json({
            'items': [
              {'date': '2026-11-12', 'user_delta': 2, 'post_delta': 1},
            ],
          }),
          '/admin/review-summary' => _json({
            'total_pending': 3,
            'queues': [
              {
                'key': 'files',
                'count': 3,
                'oldest_waiting_seconds': 7200,
                'href': '/admin/files',
              },
            ],
          }),
          '/admin/users' => _json({
            'items': [_user],
            'total': 21,
            'page': 2,
            'pages': 2,
          }),
          '/admin/admission/users' => _json([_admission]),
          _ => throw StateError(o.path),
        },
      );
      final api = await _api(adapter);
      expect((await api.stats()).pendingFiles, 1);
      expect((await api.trend()).single.users, 2);
      expect(adapter.requests.last.queryParameters, {'days': 14});
      expect((await api.reviewSummary()).queues.single.waitingSeconds, 7200);
      final users = await api.users(
        page: 2,
        keyword: ' alice ',
        includePii: true,
      );
      expect(users.pages, 2);
      expect(users.items.single.locked, isTrue);
      expect(users.items.single.email, 'a@example.test');
      expect(adapter.requests.last.queryParameters, {
        'page': 2,
        'limit': 20,
        'include_pii': true,
        'keyword': 'alice',
      });
      expect((await api.admissionUsers()).single.reason, 'Science');
      expect(adapter.requests.last.queryParameters, {'status': 'pending'});
      expect(
        adapter.requests.every(
          (o) => '${o.headers['Cookie']}'.startsWith('admin_session='),
        ),
        isTrue,
      );
    },
  );

  test(
    'admission validates rejection before sending and preserves MFA_REQUIRED',
    () async {
      final adapter = _Adapter((o) => _json(null, code: ApiCode.mfaRequired));
      final api = await _api(adapter);
      await expectLater(
        api.decideAdmission('u1', approve: false, reason: '  '),
        throwsArgumentError,
      );
      await expectLater(
        api.decideAdmission('u1', approve: false, reason: 'x' * 501),
        throwsArgumentError,
      );
      expect(adapter.requests, isEmpty);
      await expectLater(
        api.decideAdmission('u1', approve: false, reason: ' why '),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ApiCode.mfaRequired,
          ),
        ),
      );
      expect(adapter.requests.single.data, {
        'action': 'reject',
        'reason': 'why',
      });
      expect(
        adapter.requests.single.path,
        '/admin/admission/users/u1/decision',
      );
    },
  );

  test('bot panel session exchanges a fresh one-use ticket', () async {
    var tickets = 0;
    final adapter = _Adapter((o) {
      if (o.path.endsWith('sso-ticket')) {
        return _json({'ticket': 'one-use-${++tickets}', 'expires_in': 60});
      }
      expect(o.uri.path, '/bot/api/v1/auth/sso/token');
      expect(o.queryParameters['ticket'], 'one-use-1');
      expect(o.headers['Authorization'], isNull);
      return _rawJson({
        'status': 'ok',
        'message': '',
        'data': {'token': 'panel-token', 'username': 'lkmbot'},
      });
    });
    final api = await _api(adapter);
    final session = await api.botPanelSession();
    expect(session.apiBase, 'http://localhost:8000/bot');
    expect(session.token, 'panel-token');
    expect(session.username, 'lkmbot');
    // 每次打开都从后台铸新票据，不复用旧票。
    expect(await api.botTicket(), 'one-use-2');
  });

  test('bot panel session stays token-less when the exchange is rejected', () async {
    final adapter = _Adapter((o) {
      if (o.path.endsWith('sso-ticket')) return _json({'ticket': 'spent'});
      return _rawJson(
        {'status': 'error', 'message': 'SSO ticket rejected', 'data': null},
        status: 401,
      );
    });
    final api = await _api(adapter);
    final session = await api.botPanelSession();
    expect(session.apiBase, 'http://localhost:8000/bot');
    expect(session.token, isNull);
  });

  test(
    'admin cookies never cross deployments or restore unscoped legacy credentials',
    () async {
      final adapter = _Adapter((o) => _json(null));
      final first = await _api(adapter);
      final second = await _api(
        adapter,
        server: 'http://localhost:8001',
        login: false,
      );
      expect(first.isSignedIn, isTrue);
      expect(second.isSignedIn, isFalse);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kAdminAccessTokenKey, _token());
      await prefs.setString(kAdminRefreshTokenKey, 'legacy');
      second.restore();
      expect(second.isSignedIn, isFalse);
      final restored = await _api(adapter, login: false);
      expect(restored.isSignedIn, isTrue);
    },
  );

  testWidgets(
    'admission confirms, steps up, and retries once with fresh cookies',
    (tester) async {
      var accepted = false;
      var verified = false;
      var writes = 0;
      final adapter = _Adapter((o) {
        if (o.path == '/admin/admission/users') {
          return _json(accepted ? [] : [_admission]);
        }
        if (o.path == '/admin/auth/2fa') {
          expect(o.data, {'code': '123456'});
          verified = true;
          return _json(
            {'ok': true},
            headers: {
              'set-cookie': ['admin_session=${_token()}; Path=/'],
            },
          );
        }
        writes++;
        expect(o.data, {'action': 'approve'});
        if (!verified) return _json(null, code: ApiCode.mfaRequired);
        accepted = true;
        return _json({..._admission, 'admission_status': 'approved'});
      });
      final api = await _api(adapter);
      await _pump(tester, api, const AdminAdmissionTab());
      expect(find.text('alice'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Approve'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(writes, 0);
      await tester.tap(find.widgetWithText(FilledButton, 'Approve').last);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Two-factor verification'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.tap(find.widgetWithText(FilledButton, 'Verify'));
      await tester.pumpAndSettle();
      expect(writes, 2);
      expect(accepted, isTrue);
      expect(find.text('No records'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('bot tab shows the webf panel launcher and overview', (
    tester,
  ) async {
    final adapter = _Adapter((o) => _json(null));
    final api = await _api(adapter);
    await _pump(tester, api, const AdminBotTab());
    expect(find.text('Bot panel'), findsOneWidget);
    expect(find.text('Open bot panel'), findsOneWidget);
    expect(
      find.text('Runs inside the app. Sign in to the admin console first.'),
      findsOneWidget,
    );
    expect(
      adapter.requests.map((r) => r.uri.path),
      contains('/api/v1/admin/bot/overview'),
    );
    expect(
      find.text('Bot is not connected to this deployment.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'users hide PII by default, reset search pagination and show locked state',
    (tester) async {
      final adapter = _Adapter(
        (o) => _json({
          'items': [_user],
          'total': 21,
          'page': o.queryParameters['page'],
          'pages': 2,
        }),
      );
      final api = await _api(adapter);
      await _pump(tester, api, const AdminUsersTab());
      expect(find.text('Locked'), findsOneWidget);
      expect(find.textContaining('a@example.test'), findsNothing);
      expect(adapter.requests.last.queryParameters['include_pii'], false);
      await tester.tap(find.byTooltip('adminPanel.next'.tr()));
      await tester.pumpAndSettle();
      expect(adapter.requests.last.queryParameters['page'], 2);
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(adapter.requests.last.queryParameters['page'], 1);
      expect(adapter.requests.last.queryParameters['include_pii'], true);
      expect(find.textContaining('a@example.test'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'alice');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(adapter.requests.last.queryParameters['keyword'], 'alice');
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'dashboard sections fail independently and skip unauthorized activity feeds',
    (tester) async {
      final adapter = _Adapter(
        (o) => switch (o.path) {
          '/admin/auth/me' => _json({
            'id': 'a1',
            'permissions': ['admin.dashboard'],
          }),
          '/admin/stats' => _json({
            'user_count': 4,
            'post_count': 3,
            'file_count': 2,
            'file_pending_count': 1,
          }),
          '/admin/stats/trend' => _json(null, code: ApiCode.unavailable),
          '/admin/review-summary' => _json({'total_pending': 3, 'queues': []}),
          _ => throw StateError(o.path),
        },
      );
      final api = await _api(adapter);
      await _pump(tester, api, AdminDashboardTab(onOpen: (_) {}));
      expect(find.text('4'), findsOneWidget);
      expect(find.textContaining('result'), findsOneWidget);
      expect(find.text('Total pending: 3'), findsOneWidget);
      expect(
        adapter.requests.where(
          (o) => [
            '/admin/users',
            '/admin/content/items',
            '/admin/reports',
          ].contains(o.path),
        ),
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  test('admin session info carries admission mode (default open)', () {
    expect(AdminSessionInfo.fromJson({'id': 'a1'}).admissionMode, 'open');
    expect(
      AdminSessionInfo.fromJson({
        'id': 'a1',
        'admission_mode': 'apply',
      }).admissionMode,
      'apply',
    );
  });
}
