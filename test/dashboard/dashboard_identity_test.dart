import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/community/pods/user_pod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/api_session.dart';
import 'package:island/core/api/auth_api.dart';
import 'package:island/core/api/points_api.dart';
import 'package:island/core/api/exam_api.dart';
import 'package:island/core/config.dart';
import 'package:island/dashboard/widgets/dashboard_utilities.dart';
import 'package:island/accounts/screens/progress.dart';
import 'package:island/exam/pods/exam_pod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _memberContainer() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final session = ApiSession(
    prefs: prefs,
    serverUrl: 'http://localhost:8000',
    dio: Dio(),
  );
  await session.adopt(
    LkmTokenPair(
      accessToken: 'access',
      accessExpiresAt: DateTime.now().add(const Duration(hours: 1)),
    ),
  );
  addTearDown(session.client.close);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      lkmApiSessionProvider.overrideWithValue(session),
      lkmMeProvider.overrideWith(
        (ref) async => const LkmAccount(
          id: 'one',
          username: 'linjian',
          accountLevel: 'member',
          role: 'member',
          nickname: '林间观测者',
        ),
      ),
      pointsBalanceProvider.overrideWith(
        (ref) async => const LkmPointsBalance(userId: 'one', balance: 1280),
      ),
      myCertificatesProvider.overrideWith(
        (ref) async => [
          ExamCertificate(
            id: 'cert-1',
            examId: 'exam-1',
            examTitle: '数学与逻辑',
            score: 96,
            passed: true,
            certNo: 'LKM-1',
            issuedAt: DateTime(2026, 12, 1),
          ),
          ExamCertificate(
            id: 'cert-2',
            examId: 'exam-2',
            examTitle: '生活物理',
            score: 58,
            passed: false,
            certNo: 'LKM-2',
            issuedAt: DateTime(2026, 12, 2),
          ),
        ],
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Widget _wrap(ProviderContainer container, Widget child) {
  return UncontrolledProviderScope(
    container: container,
    child: EasyLocalization(
      supportedLocales: const [Locale('en')],
      startLocale: const Locale('en'),
      path: 'assets/i18n',
      saveLocale: false,
      child: Builder(
        builder: (context) => MaterialApp(
          locale: const Locale('en'),
          supportedLocales: const [Locale('en')],
          localizationsDelegates: context.localizationDelegates,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0D8D84),
            ),
          ),
          home: Scaffold(
            body: Center(child: SizedBox(width: 464, child: child)),
          ),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('signed-in state swaps the welcome card for personal overview', (
    tester,
  ) async {
    final container = await _memberContainer();
    await tester.runAsync(() async {
      await tester.pumpWidget(_wrap(container, const DashboardIdentityCard()));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('dashboard-guest-card')), findsNothing);
    expect(
      find.byKey(const ValueKey('dashboard-personal-overview')),
      findsOneWidget,
    );
    expect(find.text('Personal overview'), findsOneWidget);
    expect(find.text('林间观测者'), findsOneWidget);
    expect(find.text('Contribution points'), findsOneWidget);
    expect(find.text('1280'), findsOneWidget);
    expect(find.text('1280'), findsOneWidget);
    expect(find.text('Certificates earned'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('My content'), findsOneWidget);
    expect(
      tester
          .getSize(find.byKey(const ValueKey('dashboard-personal-overview')))
          .height,
      186,
    );
  });

  testWidgets('signed-out state keeps the guest card copy and login CTA', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    final session = ApiSession(
      prefs: prefs,
      serverUrl: 'http://localhost:8000',
      dio: Dio(),
    );
    addTearDown(session.client.close);
    final guest = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        lkmApiSessionProvider.overrideWithValue(session),
        lkmMeProvider.overrideWith((ref) async => null),
      ],
    );
    addTearDown(guest.dispose);
    await tester.runAsync(() async {
      await tester.pumpWidget(_wrap(guest, const DashboardIdentityCard()));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey('dashboard-personal-overview')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('dashboard-guest-card')), findsOneWidget);
    expect(find.text('Sign in to keep exploring'), findsOneWidget);
    expect(find.text('Sign in / Register'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('dashboard-guest-card'))).height,
      186,
    );
  });
}
