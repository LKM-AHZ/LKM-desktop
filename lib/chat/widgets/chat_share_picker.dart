import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/search_api.dart';
import 'package:island/core/services/deeplink_service.dart';
import 'package:island/core/theme.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

typedef ChatShareEntry = ({
  String id,
  String title,
  String subtitle,
  bool file,
});

final chatShareEntriesProvider = FutureProvider.autoDispose
    .family<
      ({List<ChatShareEntry> items, int pages}),
      ({bool files, String query, int page})
    >((ref, filter) async {
      final session = ref.watch(lkmApiSessionProvider);
      if (filter.files) {
        final page = await session.run(
          () => ref
              .watch(filesApiProvider)
              .files(
                page: filter.page,
                status: 'approved',
                keyword: filter.query,
              ),
        );
        return (
          items: [
            for (final f in page.items)
              (
                id: f.id,
                title: f.originalName,
                subtitle: f.description,
                file: true,
              ),
          ],
          pages: page.pages,
        );
      }
      if (filter.query.isNotEmpty) {
        final page = await session.run(
          () =>
              SearchApi(session.client).search(filter.query, page: filter.page),
        );
        return (
          items: [
            for (final p in page.items)
              if (p.contentType != 'library_file')
                (id: p.id, title: p.title, subtitle: p.authorName, file: false),
          ],
          pages: page.pages,
        );
      }
      final page = await session.run(
        () => ref.watch(contentApiProvider).items(page: filter.page),
      );
      return (
        items: [
          for (final p in page.items)
            (id: p.id, title: p.title, subtitle: p.authorName, file: false),
        ],
        pages: page.pages,
      );
    });

String chatShareUrl({required String id, required bool file}) =>
    DeeplinkService().siteOrigin
        .resolve('${file ? 'files' : 'content'}/${Uri.encodeComponent(id)}')
        .toString();

/// Selecting an item only edits the composer; the normal send/outbox path owns delivery.
class ChatSharePicker extends ConsumerStatefulWidget {
  const ChatSharePicker({super.key});

  @override
  ConsumerState<ChatSharePicker> createState() => _ChatSharePickerState();
}

class _ChatSharePickerState extends ConsumerState<ChatSharePicker> {
  bool files = true;
  String query = '';
  int page = 1;
  Timer? debounce;

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = (files: files, query: query, page: page);
    final entries = ref.watch(chatShareEntriesProvider(filter));
    return SheetScaffold(
      titleText: 'chatSharing.title'.tr(),
      heightFactor: 0.8,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(SolSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: SolSpace.sm,
                  children: [
                    ChoiceChip(
                      label: Text('library.title'.tr()),
                      selected: files,
                      onSelected: (_) => setState(() {
                        files = true;
                        page = 1;
                      }),
                    ),
                    ChoiceChip(
                      label: Text('chatSharing.posts'.tr()),
                      selected: !files,
                      onSelected: (_) => setState(() {
                        files = false;
                        page = 1;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: SolSpace.sm),
                TextField(
                  key: const ValueKey('chat-share-search'),
                  maxLength: 200,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Symbols.search),
                    hintText: 'search'.tr(),
                    counterText: '',
                  ),
                  onChanged: (value) {
                    debounce?.cancel();
                    debounce = Timer(const Duration(milliseconds: 300), () {
                      if (mounted) {
                        setState(() {
                          query = value.trim();
                          page = 1;
                        });
                      }
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: entries.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: TextButton.icon(
                  onPressed: () =>
                      ref.invalidate(chatShareEntriesProvider(filter)),
                  icon: const Icon(Symbols.refresh),
                  label: Text('retry'.tr()),
                ),
              ),
              data: (data) => data.items.isEmpty
                  ? Center(child: Text('chatSharing.empty'.tr()))
                  : ListView.builder(
                      itemCount: data.items.length,
                      itemBuilder: (context, index) {
                        final entry = data.items[index];
                        return ListTile(
                          key: ValueKey('share-${entry.id}'),
                          leading: Icon(
                            entry.file ? Symbols.description : Symbols.article,
                          ),
                          title: Text(
                            entry.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: entry.subtitle.isEmpty
                              ? null
                              : Text(
                                  entry.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                          trailing: const Icon(Symbols.add),
                          onTap: () => Navigator.of(
                            context,
                          ).pop(chatShareUrl(id: entry.id, file: entry.file)),
                        );
                      },
                    ),
            ),
          ),
          SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'chatSharing.previous'.tr(),
                  icon: const Icon(Symbols.chevron_left),
                  onPressed: page <= 1 ? null : () => setState(() => page--),
                ),
                Text(
                  '$page / ${entries.value?.pages == 0 ? 1 : entries.value?.pages ?? page}',
                ),
                IconButton(
                  tooltip: 'chatSharing.next'.tr(),
                  icon: const Icon(Symbols.chevron_right),
                  onPressed:
                      entries.isLoading ||
                          page >= (entries.value?.pages ?? page)
                      ? null
                      : () => setState(() => page++),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
