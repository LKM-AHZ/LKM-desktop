import 'dart:io';

import 'package:island/core/theme.dart';
import 'package:island/files/utils/file_presentation.dart';
import 'package:island/files/widgets/file_detail_preview.dart';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/files/widgets/upload_dialog.dart';
import 'package:island/chat/widgets/chat_share_picker.dart';
import 'package:island/sharing/widgets/share_sheet.dart';
import 'package:island/files/screens/library_screen.dart';
import 'package:island/posts/widgets/compose/post_item.dart';
import 'package:island/route.gr.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:island/shared/widgets/content/image.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';
import 'package:url_launcher/url_launcher_string.dart';

final fileDetailProvider = FutureProvider.autoDispose.family<LkmFile, String>((
  ref,
  id,
) {
  final session = ref.watch(lkmApiSessionProvider);
  return session.run(() => ref.watch(filesApiProvider).file(id));
});

final fileVersionsProvider = FutureProvider.autoDispose
    .family<List<LkmFile>, String>((ref, id) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(() => ref.watch(filesApiProvider).versions(id));
    });

/// The file detail surface: library metadata, inline preview, downloads and
/// version history, plus the source post when the file was opened from one.
@RoutePage()
class FileDetailScreen extends HookConsumerWidget {
  final String id;
  final String? heroTag;
  final SnPost? sourcePost;

  const FileDetailScreen({
    super.key,
    required this.id,
    this.heroTag,
    this.sourcePost,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(fileDetailProvider(id));
    final versions = ref.watch(fileVersionsProvider(id));
    final busy = useState(false);
    final session = ref.watch(lkmApiSessionProvider);
    final headers = session.cachedAccessToken == null
        ? null
        : {'Authorization': 'Bearer ${session.cachedAccessToken}'};

    Future<void> download(LkmFile value) async {
      busy.value = true;
      try {
        final api = ref.read(filesApiProvider);
        final info = await session.run(() => api.downloadUrl(value.id));
        if (info.isPresigned) {
          if (!await launchUrlString(
            info.url,
            mode: LaunchMode.externalApplication,
          )) {
            throw StateError('libraryUpload.openFailed'.tr());
          }
        } else {
          final bytes = await session.run(() => api.downloadBytes(value.id));
          final saved = await FilePicker.saveFile(
            fileName: value.originalName,
            bytes: bytes,
            mimeType: value.mimeType,
          );
          if (saved == null) return;
        }
        ref.invalidate(fileDetailProvider(value.id));
        ref.invalidate(libraryFilesProvider);
        if (context.mounted) showSnackBar('library.downloadStarted'.tr());
      } catch (error) {
        if (context.mounted) showSnackBar('$error');
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    Future<void> preview(LkmFile value) async {
      busy.value = true;
      try {
        final extension = libraryPreviewExtension(
          value.originalName,
          value.mimeType,
        );
        if (extension == null) {
          throw StateError('libraryMore.previewUnsupported'.tr());
        }
        final bytes = await session.run(
          () => ref.read(filesApiProvider).previewBytes(value.id),
        );
        final directory = await getTemporaryDirectory();
        final output = File(
          '${directory.path}/library-${DateTime.now().microsecondsSinceEpoch}.$extension',
        );
        await output.writeAsBytes(bytes);
        final result = await OpenFile.open(output.path);
        if (result.type != ResultType.done) {
          throw StateError(result.message);
        }
        ref.invalidate(fileDetailProvider(value.id));
      } catch (error) {
        if (context.mounted) showSnackBar('$error');
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    Future<void> uploadVersion(LkmFile value) async {
      busy.value = true;
      try {
        final uploaded = await showLibraryUploadDialog(
          context,
          ref,
          versionOf: value,
        );
        if (uploaded == null) return;
        ref.invalidate(libraryFilesProvider);
        ref.invalidate(myQuotasProvider);
        if (context.mounted) showSnackBar('libraryUpload.success'.tr());
        ref.invalidate(fileVersionsProvider(id));
        ref.invalidate(fileDetailProvider(id));
      } catch (error) {
        if (context.mounted) showSnackBar('$error');
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return AppScaffold(
      isNoBackground: false,
      appBar: AppBar(
        leading: const AutoLeadingButton(),
        title: Text('library.fileTitle'.tr()),
        actions: [
          if (file.value?.isApproved == true)
            IconButton(
              tooltip: 'share'.tr(),
              icon: const Icon(Symbols.share),
              onPressed: () => showShareSheetLink(
                context: context,
                link: chatShareUrl(id: id, file: true),
                title: file.value!.originalName,
              ),
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: ListView(
            padding: const EdgeInsets.all(SolSpace.lg),
            children: [
              if ((file.isLoading && file.value == null && heroTag != null) ||
                  (file.value?.isApproved == true &&
                      file.value!.mimeType.startsWith('image/'))) ...[
                FileDetailPreview(
                  heroTag: heroTag,
                  child: file.value == null
                      ? null
                      : UniversalImage(
                          uri: ref.read(filesApiProvider).previewUrl(id),
                          httpHeaders: headers,
                          fit: BoxFit.contain,
                        ),
                ),
                const SizedBox(height: SolSpace.lg),
              ],
              file.when(
                loading: () => heroTag != null
                    ? const SizedBox.shrink()
                    : const Center(child: CircularProgressIndicator()),
                error: (error, _) => _Message(
                  text: '$error',
                  retry: () => ref.invalidate(fileDetailProvider(id)),
                ),
                data: (value) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (sourcePost != null) ...[
                      PostItem(
                        item: sourcePost!,
                        padding: EdgeInsets.zero,
                        isCompact: true,
                        hideAttachments: true,
                        isEmbedReply: false,
                        isShowReference: false,
                        isTextSelectable: false,
                        isTranslatable: false,
                      ),
                      const Divider(height: 24),
                    ],
                    Row(
                      children: [
                        Icon(libraryFileIcon(value.mimeType), size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            value.originalName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        LibraryStatusBadge(status: value.status),
                      ],
                    ),
                    const SizedBox(height: SolSpace.md),
                    if (value.documentCode != null)
                      _Info(
                        'libraryUpload.documentCode'.tr(),
                        value.documentCode!,
                      ),
                    if (value.chatRoomId != null) ...[
                      _Info(
                        'chatSharing.retention'.tr(),
                        value.expiresAt == null
                            ? 'chatSharing.permanent'.tr()
                            : 'chatSharing.expires'.tr(
                                args: [
                                  DateFormat(
                                    'yyyy-MM-dd HH:mm',
                                  ).format(value.expiresAt!),
                                ],
                              ),
                      ),
                      if (session.userId == value.uploaderId &&
                          value.libraryFileId == null)
                        OutlinedButton.icon(
                          icon: const Icon(Symbols.library_add),
                          label: Text('chatSharing.keepInLibrary'.tr()),
                          onPressed: busy.value
                              ? null
                              : () async {
                                  busy.value = true;
                                  try {
                                    await session.run(
                                      () => ref
                                          .read(filesApiProvider)
                                          .shareToLibrary(value.id),
                                    );
                                    ref.invalidate(fileDetailProvider(id));
                                    ref.invalidate(libraryFilesProvider);
                                    if (context.mounted) {
                                      showSnackBar(
                                        'chatSharing.submitted'.tr(),
                                      );
                                    }
                                  } catch (error) {
                                    if (context.mounted) showSnackBar('$error');
                                  } finally {
                                    if (context.mounted) busy.value = false;
                                  }
                                },
                        ),
                    ],
                    _Info('library.versions'.tr(), 'v${value.version}'),
                    _Info(
                      'libraryUpload.classification'.tr(),
                      'libraryUpload.${value.classification}'.tr(),
                    ),
                    if (value.projectId != null)
                      _Info('libraryUpload.project'.tr(), value.projectId!),
                    _Info(
                      'library.category'.tr(),
                      libraryCategoryLabel(
                        value.categoryId,
                        fallback: value.categoryName,
                      ),
                    ),
                    _Info('library.size'.tr(), libraryFileSize(value.size)),
                    _Info('library.uploader'.tr(), value.uploaderName),
                    _Info(
                      'library.downloads'.tr(),
                      '${value.downloadCount} / ${value.viewCount}',
                    ),
                    if (value.description.isNotEmpty) ...[
                      const SizedBox(height: SolSpace.md),
                      Text(value.description),
                    ],
                    if (value.tags.isNotEmpty) ...[
                      const SizedBox(height: SolSpace.md),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final tag in value.tags) Chip(label: Text(tag)),
                        ],
                      ),
                    ],
                    if (value.reviewComment != null &&
                        value.reviewComment!.isNotEmpty) ...[
                      const SizedBox(height: SolSpace.md),
                      Text(
                        '${'library.reviewComment'.tr()}: ${value.reviewComment}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: SolSpace.xl),
                    if (value.isApproved &&
                        !value.mimeType.startsWith('image/') &&
                        libraryPreviewExtension(
                              value.originalName,
                              value.mimeType,
                            ) !=
                            null)
                      OutlinedButton.icon(
                        icon: const Icon(Symbols.preview),
                        label: Text('libraryMore.preview'.tr()),
                        onPressed: busy.value ? null : () => preview(value),
                      ),
                    if (value.isApproved &&
                        !value.mimeType.startsWith('image/') &&
                        libraryPreviewExtension(
                              value.originalName,
                              value.mimeType,
                            ) ==
                            null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: SolSpace.md),
                        child: Text('libraryMore.previewUnsupported'.tr()),
                      ),
                    if (value.chatRoomId == null &&
                        session.userId == value.uploaderId &&
                        (value.isApproved || value.isPending))
                      OutlinedButton.icon(
                        onPressed: busy.value
                            ? null
                            : () => uploadVersion(value),
                        icon: const Icon(Symbols.upload_file),
                        label: Text('libraryMore.uploadVersion'.tr()),
                      ),
                    FilledButton.icon(
                      onPressed: busy.value || !value.isApproved
                          ? null
                          : () => download(value),
                      icon: const Icon(Symbols.download),
                      label: Text('library.download'.tr()),
                    ),
                    const SizedBox(height: SolSpace.xl),
                    Text(
                      'library.versions'.tr(),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    versions.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (error, _) => _Message(
                        text: '$error',
                        retry: () => ref.invalidate(fileVersionsProvider(id)),
                      ),
                      data: (items) => items.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text('library.noVersions'.tr()),
                            )
                          : Column(
                              children: [
                                for (final version in items)
                                  ListTile(
                                    onTap: version.id == id
                                        ? null
                                        : () => context.router.push(
                                            FileDetailRoute(id: version.id),
                                          ),
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      'v${version.version} · ${version.originalName}',
                                    ),
                                    subtitle: Text(
                                      libraryFileSize(version.size),
                                    ),
                                    trailing: LibraryStatusBadge(
                                      status: version.status,
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.retry});

  final String text;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, textAlign: TextAlign.center),
          if (retry != null)
            TextButton(onPressed: retry, child: Text('retry'.tr())),
        ],
      ),
    );
  }
}
