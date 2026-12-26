import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:island/core/api/admin_api.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/exam_api.dart';
import 'package:island/core/api/review_api.dart';
import 'package:island/core/config.dart';
import 'package:island/exam/pods/exam_pod.dart';

final adminApiProvider = Provider<AdminApi>((ref) {
  final api = AdminApi(
    client: ref.watch(lkmApiSessionProvider).client,
    prefs: ref.watch(sharedPreferencesProvider),
  )..restore();
  return api;
});

/// 只读 SharedPreferences 的后台会话探测：不构造 AdminApi，因此不要求社区登录态。
/// 用于小程序目录这类未登录也会渲染的页面判断是否显示后台类应用。
final adminHasSessionProvider = Provider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  if (kIsWeb) {
    final base = normalizeApiBase(ref.watch(lkmServerUrlProvider));
    return prefs.getBool(adminWebSessionStoreKey(base)) ?? false;
  }
  final token = prefs.getString(kAdminAccessTokenKey);
  return token != null && token.isNotEmpty;
});

/// Whether the admin cookie session is present. Mutated only by the login /
/// logout views; every data provider below watches it so a fresh sign-in
/// refetches without the screens manually invalidating each other.
class AdminSignedInNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(adminApiProvider).isSignedIn;

  void set(bool value) => state = value;
}

final adminSignedInProvider = NotifierProvider<AdminSignedInNotifier, bool>(
  AdminSignedInNotifier.new,
);

/// Permission points of the current admin session; null when signed out.
final adminMeProvider = FutureProvider.autoDispose<AdminSessionInfo?>((ref) {
  if (!ref.watch(adminSignedInProvider)) return Future.value(null);
  return ref.watch(adminApiProvider).me();
});

final adminRulesProvider = FutureProvider.autoDispose<List<AdminRule>>((ref) {
  if (!ref.watch(adminSignedInProvider)) return const [];
  return ref.watch(adminApiProvider).rules();
});

typedef AdminContentQuery = ({int page, String? type});

final adminContentProvider = FutureProvider.autoDispose
    .family<ApiPage<AdminContentItem>, AdminContentQuery>((ref, query) {
      if (!ref.watch(adminSignedInProvider)) return const ApiPage.empty();
      return ref
          .watch(adminApiProvider)
          .contentItems(page: query.page, contentType: query.type);
    });

typedef AdminReportQuery = ({int page, String? status});

final adminReportsProvider = FutureProvider.autoDispose
    .family<ApiPage<AdminReport>, AdminReportQuery>((ref, query) {
      if (!ref.watch(adminSignedInProvider)) return const ApiPage.empty();
      return ref
          .watch(adminApiProvider)
          .reports(page: query.page, status: query.status);
    });

typedef AdminFileQuery = ({int page, String status});

final adminFilesProvider = FutureProvider.autoDispose
    .family<ApiPage<AdminFile>, AdminFileQuery>((ref, query) {
      if (!ref.watch(adminSignedInProvider)) return const ApiPage.empty();
      return ref
          .watch(adminApiProvider)
          .files(page: query.page, status: query.status);
    });

final adminDlqProvider = FutureProvider.autoDispose
    .family<List<AdminDlqItem>, String>((ref, status) {
      if (!ref.watch(adminSignedInProvider)) return const [];
      return ref.watch(adminApiProvider).dlq(status: status);
    });

final adminEventFailuresProvider =
    FutureProvider.autoDispose<List<AdminEventFailure>>((ref) {
      if (!ref.watch(adminSignedInProvider)) return const [];
      return ref.watch(adminApiProvider).eventFailures();
    });

final adminChatBansProvider = FutureProvider.autoDispose<List<AdminChatBan>>((
  ref,
) {
  if (!ref.watch(adminSignedInProvider)) return const [];
  return ref.watch(adminApiProvider).chatBans();
});

final adminPointsReportProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
      if (!ref.watch(adminSignedInProvider)) return const {};
      return ref.watch(adminApiProvider).pointsReport();
    });

final adminAnalyticsSummaryProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>((ref, dataset) {
      if (!ref.watch(adminSignedInProvider)) {
        return const <Map<String, dynamic>>[];
      }
      return ref.watch(adminApiProvider).analyticsSummary(dataset);
    });

typedef AdminDimQuery = ({int page, String query});
final adminDimProvider = FutureProvider.autoDispose
    .family<ApiPage<AdminDimUser>, AdminDimQuery>((ref, query) {
      if (!ref.watch(adminSignedInProvider)) return const ApiPage.empty();
      return ref
          .watch(adminApiProvider)
          .userDim(page: query.page, query: query.query);
    });

final adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) {
  if (!ref.watch(adminSignedInProvider)) {
    throw StateError('Admin session required');
  }
  return ref.watch(adminApiProvider).stats();
});
final adminTrendProvider = FutureProvider.autoDispose<List<AdminTrend>>((ref) {
  if (!ref.watch(adminSignedInProvider)) {
    throw StateError('Admin session required');
  }
  return ref.watch(adminApiProvider).trend();
});
final adminReviewSummaryProvider =
    FutureProvider.autoDispose<AdminReviewSummary>((ref) {
      if (!ref.watch(adminSignedInProvider)) {
        throw StateError('Admin session required');
      }
      return ref.watch(adminApiProvider).reviewSummary();
    });

typedef AdminUserQuery = ({int page, String keyword, bool pii});
final adminUsersProvider = FutureProvider.autoDispose
    .family<ApiPage<AdminUser>, AdminUserQuery>((ref, query) {
      if (!ref.watch(adminSignedInProvider)) return const ApiPage.empty();
      return ref
          .watch(adminApiProvider)
          .users(
            page: query.page,
            keyword: query.keyword,
            includePii: query.pii,
          );
    });
final adminAdmissionProvider = FutureProvider.autoDispose<List<AdmissionUser>>((
  ref,
) {
  if (!ref.watch(adminSignedInProvider)) return const [];
  return ref.watch(adminApiProvider).admissionUsers();
});
final adminRecentUsersProvider = FutureProvider.autoDispose<ApiPage<AdminUser>>(
  (ref) {
    if (!ref.watch(adminSignedInProvider)) return const ApiPage.empty();
    return ref.watch(adminApiProvider).users(limit: 5);
  },
);
final adminRecentContentProvider =
    FutureProvider.autoDispose<ApiPage<AdminContentItem>>((ref) {
      if (!ref.watch(adminSignedInProvider)) return const ApiPage.empty();
      return ref.watch(adminApiProvider).contentItems(limit: 5);
    });
final adminRecentReportsProvider =
    FutureProvider.autoDispose<ApiPage<AdminReport>>((ref) {
      if (!ref.watch(adminSignedInProvider)) return const ApiPage.empty();
      return ref.watch(adminApiProvider).reports(limit: 5);
    });

/// Review queues read through the reviewer's own bearer session; the approve /
/// reject actions go through the admin cookie session (`AdminApi`).
final adminBoardApplicationsProvider =
    FutureProvider.autoDispose<ApiPage<ReviewApplication>>((ref) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => ref.watch(reviewApiProvider).boardApplications(),
      );
    });
final adminColumnApplicationsProvider =
    FutureProvider.autoDispose<ApiPage<ReviewApplication>>((ref) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => ref.watch(reviewApiProvider).columnApplications(),
      );
    });
final adminProjectApplicationsProvider =
    FutureProvider.autoDispose<ApiPage<ReviewApplication>>((ref) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => ref.watch(reviewApiProvider).projectApplications(),
      );
    });
final adminPendingArticlesProvider =
    FutureProvider.autoDispose<ApiPage<PendingArticle>>((ref) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(() => ref.watch(reviewApiProvider).pendingArticles());
    });

/// Exam administration reads (bearer `RequireLevel("admin")`).
final adminExamsProvider = FutureProvider.autoDispose<ApiPage<Exam>>((ref) {
  final session = ref.watch(lkmApiSessionProvider);
  return session.run(() => ref.watch(examApiProvider).adminExams());
});
final adminExamGroupsProvider = FutureProvider.autoDispose<ApiPage<ExamGroup>>((
  ref,
) {
  final session = ref.watch(lkmApiSessionProvider);
  return session.run(() => ref.watch(examApiProvider).adminGroups());
});
final adminExamAttemptsProvider =
    FutureProvider.autoDispose<ApiPage<AdminExamAttempt>>((ref) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(() => ref.watch(examApiProvider).adminAttempts());
    });
final adminExamQuestionsProvider =
    FutureProvider.autoDispose<ApiPage<AdminExamQuestion>>((ref) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => ref.watch(examApiProvider).adminQuestions(limit: 100),
      );
    });

/// Native bot overview card (`GET /admin/bot/overview`, admin cookie).
final adminBotOverviewProvider = FutureProvider.autoDispose<AdminBotOverview>((
  ref,
) {
  return ref.watch(adminApiProvider).botOverview();
});
