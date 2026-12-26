import 'dart:io' show Platform;
import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/route.gr.dart';
import 'package:island/mini_apps/screens/mini_apps_screen.dart';

Widget _callScreenTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  return FadeTransition(
    opacity: curved,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(curved),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
        alignment: Alignment.bottomCenter,
        child: child,
      ),
    ),
  );
}

bool get supportsAnalytics =>
    kIsWeb || Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

// Provider for the router
final routerProvider = Provider((ref) {
  return AppRouter();
});

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => (!kIsWeb && Platform.isIOS)
      ? RouteType.cupertino()
      : RouteType.material();

  @override
  List<AutoRoute> get routes => [
    // Standalone routes (outside of tabs)
    AutoRoute(page: ArticleComposeRoute.page, path: '/articles/compose'),
    AutoRoute(page: ArticleEditRoute.page, path: '/articles/:id/edit'),
    AutoRoute(page: BlogComposeRoute.page, path: '/blogs/compose'),
    AutoRoute(page: BlogEditRoute.page, path: '/blogs/:id/edit'),
    AutoRoute(page: PostComposeRoute.page, path: '/compose'),

    // Auth routes
    AutoRoute(page: LoginRoute.page, path: '/auth/login'),
    AutoRoute(page: RegisterRoute.page, path: '/auth/register'),
    AutoRoute(page: OnboardingRoute.page, path: '/auth/onboarding'),
    AutoRoute(page: RecoveryRoute.page, path: '/auth/recovery'),
    AutoRoute(page: AuthorizeRoute.page, path: '/auth/authorize'),

    // Other standalone routes
    AutoRoute(page: ContentDetailRoute.page, path: '/content/:id'),
    AutoRoute(page: ProgressRoute.page, path: '/points'),
    AutoRoute(page: ExamAttemptRoute.page, path: '/exam/attempt'),
    AutoRoute(page: ExamResultRoute.page, path: '/exam/result/:attemptId'),
    AutoRoute(page: ExamTrialRoute.page, path: '/exam/trials/:trialKey'),
    AutoRoute(page: ExamDetailRoute.page, path: '/exam/:id'),
    AutoRoute(page: ExamHallRoute.page, path: '/exam'),
    AutoRoute(page: AdminRoute.page, path: '/admin'),
    AutoRoute(page: HubRoute.page, path: '/hub'),
    AutoRoute(page: QaDetailRoute.page, path: '/hub/qa/:id'),
    AutoRoute(page: ColumnDetailRoute.page, path: '/hub/columns/:id'),
    AutoRoute(page: ProjectDetailRoute.page, path: '/hub/projects/:id'),
    AutoRoute(page: BoardDetailRoute.page, path: '/hub/boards/:id'),
    CustomRoute(
      page: CallRoute.page,
      path: '/call',
      transitionsBuilder: _callScreenTransition,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 240),
    ),
    AutoRoute(page: SettingsRoute.page, path: '/settings'),
    AutoRoute(page: MyContentRoute.page, path: '/my/content'),
    AutoRoute(page: MyFollowRoute.page, path: '/my/following'),
    AutoRoute(page: SeriesEditorRoute.page, path: '/editor'),
    NamedRouteDef(
      name: 'MiniAppRoute',
      path: '/mini-apps/:appId',
      builder: (_, data) =>
          MiniAppScreen(appId: data.pathParams.getString('appId')),
    ),
    AutoRoute(
      page: ChatRoomStorageRoute.page,
      path: '/settings/chat-room-storage',
    ),
    AutoRoute(page: AboutRoute.page, path: '/about'),
    AutoRoute(page: LegalDocumentRoute.page, path: '/legal/:document'),
    RedirectRoute(path: '/privacy', redirectTo: '/legal/privacy'),
    RedirectRoute(path: '/terms', redirectTo: '/legal/terms'),
    AutoRoute(page: CfIpSpeedTestRoute.page, path: '/cf-ip-speed-test'),
    AutoRoute(page: FileDetailRoute.page, path: '/files/:id'),
    AutoRoute(page: PostShuffleRoute.page, path: '/posts/shuffle'),
    AutoRoute(page: PostCategoriesListRoute.page, path: '/posts/categories'),
    AutoRoute(
      page: PostCategoryDetailRoute.page,
      path: '/posts/categories/:slug',
    ),
    AutoRoute(page: DraftBoxRoute.page, path: '/drafts'),
    AutoRoute(page: BookmarksRoute.page, path: '/bookmarks'),
    AutoRoute(page: PublisherProfileRoute.page, path: '/publishers/:name'),
    AutoRoute(page: AccountProfileRoute.page, path: '/accounts/:name'),
    AutoRoute(page: EventHubRoute.page, path: '/calendar/:name'),
    AutoRoute(
      page: CalendarEventDetailRoute.page,
      path: '/calendar/:name/events/:id',
    ),

    AutoRoute(page: SurveySubmitRoute.page, path: '/surveys/:id'),

    // Main tabs shell route
    AutoRoute(
      page: TabsRoute.page,
      path: '/',
      initial: true,
      children: [
        // Dashboard tab
        AutoRoute(
          page: DashboardRoute.page,
          path: '',
          initial: true,
          maintainState: false,
        ),

        // Explore tab
        AutoRoute(
          page: ExploreRoute.page,
          path: 'explore',
          maintainState: false,
        ),

        // Universal search tab
        AutoRoute(
          page: UniversalSearchRoute.page,
          path: 'search',
          maintainState: false,
        ),

        // Chat tab with nested routes - ChatScreen handles the layout internally
        AutoRoute(
          page: ChatRoute.page,
          path: 'chat',
          maintainState: false,
          children: [
            // Default child route -> Chat list
            AutoRoute(page: ChatListRoute.page, path: '', initial: true),
            // Chat room
            AutoRoute(page: ChatRoomRoute.page, path: ':id'),
            // Chat room detail
            AutoRoute(page: ChatDetailRoute.page, path: ':id/detail'),
            // Search inside a chat room
            AutoRoute(page: SearchMessagesRoute.page, path: ':id/search'),
          ],
        ),

        // Resource and tool tabs retain their existing public URLs.
        AutoRoute(page: LibraryRoute.page, path: 'library/files'),
        NamedRouteDef(
          name: 'MiniAppsRoute',
          path: 'mini-apps',
          builder: (_, _) => const MiniAppsScreen(),
        ),

        // Account tab with nested shell
        AutoRoute(
          page: AccountRoute.page,
          path: 'account',
          maintainState: false,
          children: [
            // Default child route -> Account list
            AutoRoute(page: AccountListRoute.page, path: '', initial: true),
            AutoRoute(page: StickerMarketplaceRoute.page, path: 'stickers'),
            AutoRoute(
              page: StickerMarketplacePackDetailRoute.page,
              path: 'stickers/:id',
            ),

            AutoRoute(page: RelationshipRoute.page, path: 'relationships'),
            AutoRoute(page: AccountActivationRoute.page, path: 'me/activation'),
            AutoRoute(page: AccountBoardEditRoute.page, path: 'me/board'),
            AutoRoute(page: LevelingRoute.page, path: 'me/leveling'),
            AutoRoute(page: AccountSettingsRoute.page, path: 'me/settings'),
            // About lives inside the account tab so it opens in the tab's
            // nested router (and in its wide split pane) instead of replacing
            // the whole shell.
            AutoRoute(page: AboutRoute.page, path: 'about'),
            AutoRoute(page: PulsarManageRoute.page, path: 'me/pulsar'),
            AutoRoute(page: AccountQrRoute.page, path: 'me/qr'),
            AutoRoute(page: ActionLogsRoute.page, path: 'me/action-logs'),
            AutoRoute(
              page: PhysicalPassportRoute.page,
              path: 'me/physical-passports',
            ),
            AutoRoute(page: PunishmentsRoute.page, path: 'me/punishments'),
            AutoRoute(page: AffiliationRoute.page, path: 'me/affiliations'),
            AutoRoute(
              page: AffiliationDetailRoute.page,
              path: 'me/affiliations/:id',
            ),
          ],
        ),

        // Creator hub tab with nested routes
        AutoRoute(
          page: CreatorHubRoute.page,
          path: 'creators',
          maintainState: false,
          children: [
            // Default child route -> Creator hub list
            AutoRoute(page: CreatorHubListRoute.page, path: '', initial: true),
            AutoRoute(page: CreatorPostListRoute.page, path: ':pubName/posts'),
            AutoRoute(
              page: CreatorPostManageDetailRoute.page,
              path: ':pubName/posts/:postId',
            ),
            AutoRoute(
              page: CreatorPostCollectionsRoute.page,
              path: ':pubName/collections',
            ),
            AutoRoute(
              page: CreatorSurveyListRoute.page,
              path: ':pubName/surveys',
            ),
            AutoRoute(
              page: CreatorStickerListRoute.page,
              path: ':pubName/stickers',
            ),
            AutoRoute(
              page: CreatorStickerPackDetailRoute.page,
              path: ':pubName/stickers/:packId',
            ),
            AutoRoute(
              page: CreatorDomainManageRoute.page,
              path: ':pubName/domains',
            ),
            AutoRoute(page: CreatorTagManageRoute.page, path: ':pubName/tags'),
          ],
        ),
      ],
    ),

    // 404 catch-all (must be last)
    AutoRoute(page: NotFoundRoute.page, path: '*', fullscreenDialog: true),
  ];
}
