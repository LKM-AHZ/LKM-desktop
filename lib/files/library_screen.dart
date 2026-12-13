import 'package:island/files/categories.dart';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/core/api/quota_api.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/files/upload_dialog.dart';
import 'package:island/shared/widgets/page_app_bar.dart';

typedef LibraryFilter = ({
  String? status,
  String sort,
  int page,
  String? category,
  String? mime,
  String? keyword,
});

/// Per-resource storage quotas for the signed-in viewer (`GET /quotas/me`).
final myQuotasProvider = FutureProvider.autoDispose<List<QuotaItem>>((ref) {
  final session = ref.watch(lkmApiSessionProvider);
  if (!session.isSignedIn) return Future.value(const <QuotaItem>[]);
  return session.run(() => ref.watch(quotaApiProvider).mine());
});

final libraryFilesProvider = FutureProvider.autoDispose
    .family<ApiPage<LkmFile>, LibraryFilter>((ref, filter) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(
        () => ref
            .watch(filesApiProvider)
            .files(
              status: filter.status,
              sort: filter.sort,
              page: filter.page,
              categoryId: filter.category,
              mimePrefix: filter.mime,
              keyword: filter.keyword,
            ),
      );
    });

/// The website's `/files` list: server-side visibility filtering, status tabs
/// and newest/downloads sorting, with the website's shared category IDs.
@RoutePage()
class LibraryScreen extends HookConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = useState<String?>(null);
    final sort = useState('newest');
    final number = useState(1);
    final category = useState<String?>(null);
    final mime = useState<String?>(null);
    final grid = useState(false);
    final searchText = useTextEditingController();
    final query = useState('');
    final busy = useState(false);
    final filter = (
      status: status.value,
      sort: sort.value,
      page: number.value,
      category: category.value,
      mime: mime.value,
      keyword: query.value.isEmpty ? null : query.value,
    );
    final page = ref.watch(libraryFilesProvider(filter));

    return AppScaffold(
      isNoBackground: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: SolDrawerButton.isShownIn(context)
            ? const SolDrawerButton()
            : null,
        title: Text('library.title'.tr()),
        actions: [
          IconButton(
            tooltip: 'library.quota'.tr(),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              builder: (_) => const _QuotaSheet(),
            ),
            icon: const Icon(Icons.data_usage),
          ),
          IconButton(
            tooltip: 'libraryMore.grid'.tr(),
            onPressed: () => grid.value = !grid.value,
            icon: const Icon(Icons.grid_view),
          ),
          IconButton(
            tooltip: 'libraryMore.upload'.tr(),
            onPressed: busy.value
                ? null
                : () async {
                    busy.value = true;
                    try {
                      final uploaded = await showLibraryUploadDialog(
                        context,
                        ref,
                        categoryId: category.value ?? '',
                      );
                      if (uploaded == null) return;
                      ref.invalidate(myQuotasProvider);
                      if (context.mounted) {
                        showSnackBar('libraryUpload.success'.tr());
                      }
                      ref.invalidate(libraryFilesProvider);
                    } catch (e) {
                      if (context.mounted) showSnackBar('$e');
                    } finally {
                      if (context.mounted) busy.value = false;
                    }
                  },
            icon: const Icon(Icons.upload_file),
          ),
        ],
      ),
      body: Column(
        children: [
          if (busy.value) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchText,
              maxLength: 200,
              decoration: InputDecoration(
                labelText: 'libraryMore.search'.tr(),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (query.value.isNotEmpty)
                      IconButton(
                        tooltip: 'libraryUpload.clearSearch'.tr(),
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchText.clear();
                          query.value = '';
                          number.value = 1;
                        },
                      ),
                    IconButton(
                      tooltip: 'libraryMore.search'.tr(),
                      icon: const Icon(Icons.search),
                      onPressed: () {
                        query.value = searchText.text.trim();
                        number.value = 1;
                      },
                    ),
                  ],
                ),
              ),
              onSubmitted: (v) {
                query.value = v.trim();
                number.value = 1;
              },
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              if (category.value != null)
                ActionChip(
                  label: Text('libraryMore.back'.tr()),
                  onPressed: () {
                    category.value = fileCategories
                        .firstWhere((c) => c.id == category.value)
                        .parent;
                    number.value = 1;
                  },
                ),
              for (final c in fileCategories.where(
                (c) => c.parent == category.value,
              ))
                ActionChip(
                  label: Text('libraryMore.categories.${c.key}'.tr()),
                  onPressed: () {
                    category.value = c.id;
                    number.value = 1;
                  },
                ),
            ],
          ),
          DropdownButton<String?>(
            value: mime.value,
            items: [
              for (final (value, label) in <(String?, String)>[
                (null, 'allTypes'),
                ('image/', 'images'),
                ('application/pdf', 'pdf'),
                ('text/', 'text'),
                ('audio/', 'audio'),
                ('video/', 'video'),
              ])
                DropdownMenuItem(
                  value: value,
                  child: Text('libraryMore.$label'.tr()),
                ),
            ],
            onChanged: (value) {
              mime.value = value;
              number.value = 1;
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<String?>(
                  segments: [
                    ButtonSegment(
                      value: null,
                      label: Text('library.filterAll'.tr()),
                    ),
                    ButtonSegment(
                      value: 'approved',
                      label: Text('library.filterApproved'.tr()),
                    ),
                    ButtonSegment(
                      value: 'pending',
                      label: Text('library.filterPending'.tr()),
                    ),
                    ButtonSegment(
                      value: 'rejected',
                      label: Text('libraryUpload.status.rejected'.tr()),
                    ),
                  ],
                  selected: {status.value},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) {
                    status.value = selection.first;
                    number.value = 1;
                  },
                ),
                DropdownButton<String>(
                  value: sort.value,
                  onChanged: (value) {
                    if (value != null) {
                      sort.value = value;
                      number.value = 1;
                    }
                  },
                  items: [
                    DropdownMenuItem(
                      value: 'newest',
                      child: Text('library.sortNewest'.tr()),
                    ),
                    DropdownMenuItem(
                      value: 'downloads',
                      child: Text('library.sortDownloads'.tr()),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(libraryFilesProvider(filter));
                await ref.read(libraryFilesProvider(filter).future);
              },
              child: page.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _Message(
                  text: '$error',
                  retry: () => ref.invalidate(libraryFilesProvider(filter)),
                ),
                data: (result) {
                  if (result.items.isEmpty) {
                    return _Message(text: 'library.empty'.tr());
                  }
                  Widget tile(LkmFile file) => ListTile(
                    leading: Icon(_iconFor(file.mimeType)),
                    title: Text(file.originalName),
                    subtitle: Text(
                      '${file.documentCode ?? ''} · v${file.version} · ${_size(file.size)} · ${file.downloadCount}',
                    ),
                    trailing: _StatusChip(status: file.status),
                    onTap: () =>
                        context.router.push(FileDetailRoute(id: file.id)),
                  );
                  if (grid.value) {
                    return GridView.extent(
                      physics: const AlwaysScrollableScrollPhysics(),
                      maxCrossAxisExtent: 400,
                      childAspectRatio: 2.8,
                      children: [
                        for (final file in result.items)
                          Card(child: tile(file)),
                      ],
                    );
                  }
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [for (final file in result.items) tile(file)],
                  );
                },
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'libraryMore.previous'.tr(),
                onPressed: number.value > 1 ? () => number.value-- : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${'libraryMore.page'.tr()} ${number.value}'),
              IconButton(
                tooltip: 'libraryMore.next'.tr(),
                onPressed: page.value?.hasMore == true
                    ? () => number.value++
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'approved' => Theme.of(context).colorScheme.primary,
      'rejected' => Theme.of(context).colorScheme.error,
      _ => Theme.of(context).colorScheme.tertiary,
    };
    return Chip(
      label: Text('libraryUpload.status.$status'.tr()),
      labelStyle: TextStyle(color: color),
      side: BorderSide(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.retry});

  final String text;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Text(text, textAlign: TextAlign.center),
        if (retry != null)
          TextButton(onPressed: retry, child: Text('retry'.tr())),
      ],
    );
  }
}

IconData _iconFor(String mime) {
  if (mime.startsWith('image/')) return Icons.image_outlined;
  if (mime.startsWith('audio/')) return Icons.audio_file_outlined;
  if (mime.startsWith('video/')) return Icons.video_file_outlined;
  if (mime.contains('pdf')) return Icons.picture_as_pdf_outlined;
  if (mime.contains('zip') || mime.contains('tar')) {
    return Icons.folder_zip_outlined;
  }
  return Icons.insert_drive_file_outlined;
}

String _size(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Storage quota card shown from the library app bar.
class _QuotaSheet extends ConsumerWidget {
  const _QuotaSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotas = ref.watch(myQuotasProvider);
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
              const SizedBox(height: 8),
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
    );
  }
}
