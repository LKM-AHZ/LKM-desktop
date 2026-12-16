import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/file_upload_service.dart';
import 'package:island/core/widgets/content/file_info_sheet.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:island/core/desktop_multiview.dart';
import 'package:island/core/desktop_window_scope.dart';
import 'package:island/core/widgets/content/cloud_file_lightbox_window.dart';
import 'package:island/core/widgets/content/file_detail_window.dart';
import 'package:share_plus/share_plus.dart';

class CloudFileActionsSheet extends ConsumerWidget {
  final IDisplayableCloudFile item;
  final VoidCallback? onClose;
  final ValueChanged<SnCloudFile>? onRenamed;
  final SnPost? sourcePost;
  final String? heroTag;
  final Future<void> Function()? onOpenDetail;
  final VoidCallback? onRevealParentFolder;

  /// Whether this sheet may spawn a native media window. A viewer that is
  /// already hosted by a window passes false so it cannot open a duplicate.
  final bool allowWindowAction;

  const CloudFileActionsSheet({
    super.key,
    required this.item,
    this.onClose,
    this.onRenamed,
    this.onRevealParentFolder,
    this.sourcePost,
    this.heroTag,
    this.onOpenDetail,
    this.allowWindowAction = true,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required IDisplayableCloudFile item,
    ValueChanged<SnCloudFile>? onRenamed,
    VoidCallback? onRevealParentFolder,
    SnPost? sourcePost,
    String? heroTag,
    Future<void> Function()? onOpenDetail,
    bool allowWindowAction = true,
  }) {
    return showModalBottomSheet<T>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      builder: (context) => CloudFileActionsSheet(
        item: item,
        onRenamed: onRenamed,
        onRevealParentFolder: onRevealParentFolder,
        sourcePost: sourcePost,
        heroTag: heroTag,
        onOpenDetail: onOpenDetail,
        allowWindowAction: allowWindowAction,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rootContext = Navigator.of(context, rootNavigator: true).context;
    final isMedia =
        item.mimeType.startsWith('image/') ||
        item.mimeType.startsWith('video/');

    String absoluteUrl(String? value) {
      final raw = value?.trim() ?? '';
      final parsed = Uri.tryParse(raw);
      if (parsed?.hasScheme == true) return raw;
      // A relative path is served by the LKM deployment, not the old host.
      if (raw.startsWith('/')) {
        return '${ref.read(lkmApiSessionProvider).serverUrl}$raw';
      }
      // Only an id is known: the LKM library preview is the authenticated
      // address for it (the old `/drive/files` route does not exist here).
      return ref.read(filesApiProvider).previewUrl(item.id);
    }

    Future<void> closeAndRun(
      Future<void> Function() action, {
      bool waitForDismissal = false,
    }) async {
      final sheetRoute = ModalRoute.of(context);
      Navigator.pop(context);
      if (waitForDismissal) {
        // A detail Hero must start from the viewer, after this sheet leaves.
        await sheetRoute?.completed;
      } else {
        await Future<void>.delayed(Duration.zero);
      }
      if (!rootContext.mounted) return;
      try {
        await action();
      } catch (e) {
        showErrorAlert(e);
      }
    }

    return SheetScaffold(
      onClose: onClose,
      titleText: item.name,
      heightFactor: 0.5,
      child: ListView(
        shrinkWrap: true,
        children: [
          const Gap(8),
          if (!item.isFolder)
            _ActionTile(
              icon: isMedia ? Symbols.save : Symbols.download,
              title: (isMedia ? 'saveToGallery' : 'download').tr(),
              onTap: () => closeAndRun(
                () => ref
                    .read(fileUploadServiceProvider)
                    .saveFile(
                      id: item.id,
                      name: item.name,
                      mimeType: item.mimeType,
                    ),
              ),
            ),
          if (!item.isFolder)
            _ActionTile(
              icon: Symbols.share,
              title: 'share'.tr(),
              onTap: () => closeAndRun(() async {
                final box = rootContext.findRenderObject() as RenderBox?;
                await SharePlus.instance.share(
                  ShareParams(
                    uri: Uri.parse(absoluteUrl(item.storageUrl)),
                    sharePositionOrigin: box == null
                        ? null
                        : box.localToGlobal(Offset.zero) & box.size,
                  ),
                );
              }),
            ),
          _ActionTile(
            icon: Symbols.info,
            title: 'fileInfoTitle'.tr(),
            onTap: () async {
              Navigator.pop(context);
              await Future<void>.delayed(Duration.zero);
              if (!rootContext.mounted) return;
              showModalBottomSheet(
                useRootNavigator: true,
                context: rootContext,
                isScrollControlled: true,
                builder: (context) => FileInfoSheet(item: item),
              );
            },
          ),
          if (item is SnCloudFile && onRevealParentFolder != null)
            _ActionTile(
              icon: Symbols.folder_open,
              title: 'revealParentFolder'.tr(),
              onTap: () {
                Navigator.pop(context);
                onRevealParentFolder?.call();
              },
            ),
          if (item.storageUrl != null && item.storageUrl!.isNotEmpty)
            _ActionTile(
              icon: Symbols.open_in_new,
              title: 'openInBrowser'.tr(),
              onTap: () {
                Navigator.pop(context);
                launchUrlString(
                  absoluteUrl(item.storageUrl),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
          _ActionTile(
            icon: Symbols.content_copy,
            title: 'copyFileId'.tr(),
            onTap: () {
              Clipboard.setData(ClipboardData(text: item.id));
              showSnackBar('fileIdCopied'.tr());
              Navigator.pop(context);
            },
          ),
          if (isMedia &&
              isMultiViewDesktopSupported &&
              allowWindowAction &&
              !SecondaryWindowScope.isSecondary(context))
            _ActionTile(
              icon: Symbols.open_in_new,
              title: 'openInNewWindow'.tr(),
              onTap: () {
                Navigator.pop(context);
                openCloudFileLightboxWindow(
                  items: [item],
                  sourcePost: sourcePost,
                );
              },
            ),
          _ActionTile(
            icon: Symbols.visibility,
            title: 'openInViewer'.tr(),
            onTap: () => closeAndRun(() async {
              final open = onOpenDetail;
              if (open != null) {
                await open();
                return;
              }
              openFileDetail(
                rootContext,
                id: item.id,
                heroTag: heroTag,
                sourcePost: sourcePost,
              );
            }, waitForDismissal: true),
          ),
          const Gap(16),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      title: Text(title),
      trailing: const Icon(Symbols.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
