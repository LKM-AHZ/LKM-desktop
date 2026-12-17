import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/core/api/quota_api.dart';
import 'package:island/core/theme.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/shared/widgets/page_app_bar.dart';
import '../widgets/library_browser.dart';
import '../models/library_query.dart';
import '../widgets/upload_dialog.dart';

final myQuotasProvider = FutureProvider.autoDispose<List<QuotaItem>>((ref) {
  final session = ref.watch(lkmApiSessionProvider);
  if (!session.isSignedIn) return Future.value(const <QuotaItem>[]);
  return session.run(() => ref.watch(quotaApiProvider).mine());
});

final libraryFilesProvider = FutureProvider.autoDispose
    .family<ApiPage<LkmFile>, LibraryQuery>((ref, filter) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => ref
            .watch(filesApiProvider)
            .files(
              status: filter.status.isEmpty ? null : filter.status,
              sort: filter.sort,
              page: filter.page,
              categoryId: filter.category.isEmpty ? null : filter.category,
              mimePrefix: filter.mime.isEmpty ? null : filter.mime,
              keyword: filter.keyword.isEmpty ? null : filter.keyword,
            ),
      );
    });

@RoutePage()
class LibraryScreen extends HookConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = useState(const LibraryQuery());
    final busy = useState(false);
    final session = ref.watch(lkmApiSessionProvider);
    final provider = libraryFilesProvider(query.value);
    final page = ref.watch(provider);

    // Deletions or visibility changes can remove the last page while away.
    ref.listen(provider, (_, next) {
      final result = next.asData?.value;
      if (result == null || next.isLoading) return;
      final lastPage = result.pages < 1 ? 1 : result.pages;
      if (query.value.page > lastPage) {
        query.value = query.value.copyWith(page: lastPage);
      }
    });

    Future<void> refresh() async {
      ref.invalidate(provider);
      try {
        await ref.read(provider.future);
      } catch (_) {
        // The list exposes the failed request with an explicit retry action.
      }
    }

    Future<void> upload() async {
      busy.value = true;
      try {
        final uploaded = await showLibraryUploadDialog(
          context,
          ref,
          categoryId: query.value.category,
        );
        if (uploaded == null || !context.mounted) return;
        ref.invalidate(myQuotasProvider);
        ref.invalidate(libraryFilesProvider);
        // A new upload is pending; reveal it rather than leaving it hidden
        // behind an approved/type/search filter or a later page.
        query.value = LibraryQuery(
          status: 'pending',
          category: uploaded.categoryId,
        );
        showSnackBar('libraryUpload.success'.tr());
      } catch (error) {
        if (context.mounted) showSnackBar('$error');
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return AppScaffold(
      isNoBackground: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: SolDrawerButton.isShownIn(context)
            ? const SolDrawerButton()
            : null,
        title: Text('library.title'.tr()),
        actions: [
          if (session.isSignedIn)
            IconButton(
              tooltip: 'library.quota'.tr(),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                useSafeArea: true,
                isScrollControlled: true,
                builder: (_) => const _QuotaSheet(),
              ),
              icon: const Icon(Symbols.data_usage),
            ),
        ],
      ),
      body: LibraryBrowser(
        query: query.value,
        onQueryChanged: (value) => query.value = value,
        files: page,
        onRefresh: refresh,
        uploading: busy.value,
        onUpload: session.isSignedIn ? upload : null,
        onOpen: (file) async {
          await context.router.push(FileDetailRoute(id: file.id));
          if (!context.mounted) return;
          ref.invalidate(libraryFilesProvider);
          ref.invalidate(myQuotasProvider);
        },
      ),
    );
  }
}

/// Storage quota card shown from the library app bar.
class _QuotaSheet extends ConsumerWidget {
  const _QuotaSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotas = ref.watch(myQuotasProvider);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(SolSpace.xxl),
          child: quotas.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$error'),
                TextButton(
                  onPressed: () => ref.invalidate(myQuotasProvider),
                  child: Text('retry'.tr()),
                ),
              ],
            ),
            data: (items) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('library.quota'.tr(), style: theme.textTheme.titleMedium),
                const SizedBox(height: SolSpace.md),
                if (items.isEmpty) Text('libraryUi.noQuotas'.tr()),
                for (final item in items)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.resource),
                    trailing: Text(
                      item.limit == null
                          ? 'library.quotaUnlimited'.tr(args: ['${item.used}'])
                          : 'library.quotaUsage'.tr(
                              args: ['${item.used}', '${item.limit}'],
                            ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
