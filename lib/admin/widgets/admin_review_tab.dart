import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/admin/pods/admin_pod.dart';
import 'package:island/core/api/admin_api.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/review_api.dart';

typedef _ReviewAction =
    Future<void> Function(String id, {required bool approve, String? note});

class _QueueSpec {
  const _QueueSpec({
    required this.labelKey,
    required this.provider,
    required this.review,
  });

  final String labelKey;
  final FutureProvider<ApiPage<ReviewApplication>> provider;
  final _ReviewAction review;
}

/// 后台审核工作台：板块 / 专栏 / 项目申请与待审文章。
///
/// 列表读自己的 bearer 会话（审核权限点），通过/驳回走后台 cookie 会话
/// （`AdminApi`，含 step-up 2FA）。
class AdminReviewTab extends ConsumerWidget {
  const AdminReviewTab({super.key, required this.info});

  final AdminSessionInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminApiProvider);
    final queues = <_QueueSpec>[
      if (info.can('boards.review_application'))
        _QueueSpec(
          labelKey: 'adminReview.boards',
          provider: adminBoardApplicationsProvider,
          review: (id, {required approve, note}) => admin.reviewBoardApplication(
            id,
            approve: approve,
            note: note,
          ),
        ),
      if (info.can('columns.application_review'))
        _QueueSpec(
          labelKey: 'adminReview.columns',
          provider: adminColumnApplicationsProvider,
          review: (id, {required approve, note}) =>
              admin.reviewColumnApplication(id, approve: approve, note: note),
        ),
      if (info.can('projects.application_review'))
        _QueueSpec(
          labelKey: 'adminReview.projects',
          provider: adminProjectApplicationsProvider,
          review: (id, {required approve, note}) =>
              admin.reviewProjectApplication(id, approve: approve, note: note),
        ),
    ];
    final showArticles = info.can('articles.review');
    if (queues.isEmpty && !showArticles) {
      return Center(child: Text('adminPanel.noPermission'.tr()));
    }
    final labels = [
      for (final queue in queues) queue.labelKey,
      if (showArticles) 'adminReview.articles',
    ];
    return DefaultTabController(
      length: labels.length,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final label in labels) Tab(text: label.tr())],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final queue in queues)
                  _ApplicationList(provider: queue.provider, review: queue.review),
                if (showArticles) const _PendingArticleList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationList extends ConsumerWidget {
  const _ApplicationList({required this.provider, required this.review});

  final FutureProvider<ApiPage<ReviewApplication>> provider;
  final _ReviewAction review;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(provider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _QueueError(
            error: error,
            onRetry: () => ref.invalidate(provider),
          ),
          data: (page) => page.items.isEmpty
              ? Center(child: Text('adminReview.empty'.tr()))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: page.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _ApplicationCard(
                    app: page.items[index],
                    onDecision: (approve) =>
                        _decide(context, ref, page.items[index], approve),
                  ),
                ),
        );
  }

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    ReviewApplication app,
    bool approve,
  ) async {
    final note = await _askNote(context, approve);
    if (note == null || !context.mounted) return;
    try {
      await review(app.id, approve: approve, note: note);
      ref.invalidate(provider);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('adminReview.done'.tr())));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.app, required this.onDecision});

  final ReviewApplication app;
  final ValueChanged<bool> onDecision;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(app.title, style: theme.textTheme.titleMedium),
                ),
                if (app.slug != null)
                  Text(app.slug!, style: theme.textTheme.bodySmall),
              ],
            ),
            if (app.summary.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(app.summary, maxLines: 3, overflow: TextOverflow.ellipsis),
            ],
            if (app.reason.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '${'adminReview.reason'.tr()}: ${app.reason}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (app.applicantId != null) ...[
              const SizedBox(height: 6),
              Text(
                '${'adminReview.applicant'.tr()}: ${app.applicantId}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (app.createdAt != null)
              Text(
                '${'adminReview.submittedAt'.tr()}: ${app.createdAt}',
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => onDecision(false),
                  child: Text('adminReview.reject'.tr()),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => onDecision(true),
                  child: Text('adminReview.approve'.tr()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingArticleList extends ConsumerWidget {
  const _PendingArticleList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(adminPendingArticlesProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _QueueError(
            error: error,
            onRetry: () => ref.invalidate(adminPendingArticlesProvider),
          ),
          data: (page) => page.items.isEmpty
              ? Center(child: Text('adminReview.empty'.tr()))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: page.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _ArticleCard(
                    article: page.items[index],
                    onDecision: (approve) =>
                        _decide(context, ref, page.items[index], approve),
                  ),
                ),
        );
  }

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    PendingArticle article,
    bool approve,
  ) async {
    final confirmed = await _askNote(context, approve);
    if (confirmed == null || !context.mounted) return;
    try {
      await ref
          .read(reviewApiProvider)
          .reviewArticle(article.slug, approve: approve);
      ref.invalidate(adminPendingArticlesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('adminReview.done'.tr())));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article, required this.onDecision});

  final PendingArticle article;
  final ValueChanged<bool> onDecision;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    article.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(article.slug, style: theme.textTheme.bodySmall),
              ],
            ),
            if (article.categoryTitle.isNotEmpty)
              Text(article.categoryTitle, style: theme.textTheme.bodySmall),
            if (article.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                article.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => onDecision(false),
                  child: Text('adminReview.reject'.tr()),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => onDecision(true),
                  child: Text('adminReview.approve'.tr()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Returns the trimmed note (possibly empty), or null when cancelled.
Future<String?> _askNote(BuildContext context, bool approve) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        (approve ? 'adminReview.approve' : 'adminReview.reject').tr(),
      ),
      content: TextField(
        controller: controller,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: 'adminReview.note'.tr(),
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text('adminReview.cancel'.tr()),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(controller.text.trim()),
          child: Text('adminReview.confirm'.tr()),
        ),
      ],
    ),
  );
}

class _QueueError extends StatelessWidget {
  const _QueueError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text('$error', textAlign: TextAlign.center),
        ),
        TextButton(onPressed: onRetry, child: Text('adminReview.retry'.tr())),
      ],
    ),
  );
}
