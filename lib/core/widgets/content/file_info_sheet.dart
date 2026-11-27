import 'dart:convert';

import 'package:solar_network_foundation/solar_network_foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/network.dart';
import 'package:island/accounts/widgets/account/account_picker.dart';
import 'package:island/core/utils/file_icon_utils.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:url_launcher/url_launcher_string.dart';

class FileInfoSheet extends ConsumerWidget {
  final IDisplayableCloudFile item;
  final VoidCallback? onClose;

  const FileInfoSheet({super.key, required this.item, this.onClose});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    const tileHorizontalPadding = 18.0;
    final exifData = item.fileMeta['exif'];
    final file = item is SnCloudFile ? item as SnCloudFile : null;
    final hash = item.hash;
    final permissionStatus = file?.permissionStatus;
    final childrenCount = file?.childrenCount ?? 0;
    final mimeTypeLabel = file?.isFolder == true
        ? 'folder'.tr()
        : item.mimeType;
    return SheetScaffold(
      onClose: onClose,
      title: Row(
        children: [
          Icon(Symbols.info, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Text('fileInfoTitle'.tr()),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.55,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: file == null
                        ? Icon(
                            Symbols.insert_drive_file,
                            size: 30,
                            color: theme.colorScheme.primary,
                          )
                        : getFileIcon(file, size: 30, tinyPreview: false),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mimeTypeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.name.isEmpty ? 'untitled'.tr() : item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _FileInfoBadge(
                              icon: Symbols.data_usage,
                              label: formatFileSize(item.size),
                            ),
                            if (permissionStatus != null)
                              _FileInfoBadge(
                                icon: permissionStatus.readable
                                    ? Symbols.lock_open
                                    : Symbols.lock,
                                label: permissionStatus.visibility.tr(),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _FileInfoMetric(
                      label: 'mimeType'.tr(),
                      value: mimeTypeLabel,
                    ),
                  ),
                  const SizedBox(height: 36, child: VerticalDivider()),
                  Expanded(
                    child: _FileInfoMetric(
                      label: 'fileSize'.tr(),
                      value: formatFileSize(item.size),
                    ),
                  ),
                  if (hash != null && hash.isNotEmpty) ...[
                    const SizedBox(height: 36, child: VerticalDivider()),
                    Expanded(
                      child: GestureDetector(
                        onLongPress: () {
                          Clipboard.setData(ClipboardData(text: hash));
                          showSnackBar('fileHashCopied'.tr());
                        },
                        child: _FileInfoMetric(
                          label: 'fileHash'.tr(),
                          value: hash.length > 6
                              ? '${hash.substring(0, 6)}...'
                              : hash,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Symbols.tag),
              title: Text('ID').tr(),
              subtitle: Text(
                item.id,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: tileHorizontalPadding,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: item.id));
                  showSnackBar('fileIdCopied'.tr());
                },
              ),
            ),
            ListTile(
              leading: const Icon(Symbols.file_present),
              title: Text('Name').tr(),
              subtitle: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: tileHorizontalPadding,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: item.name));
                  showSnackBar('fileNameCopied'.tr());
                },
              ),
            ),
            if (file?.isFolder != true)
              ListTile(
                leading: const Icon(Symbols.launch),
                title: Text('openInBrowser').tr(),
                subtitle: Text('https://solian.app/files/${item.id}'),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: tileHorizontalPadding,
                ),
                onTap: () {
                  launchUrlString(
                    'https://solian.app/files/${item.id}',
                    mode: LaunchMode.externalApplication,
                  );
                },
              ),
            if (file != null) ...[
              const Divider(height: 1),
              if (file.usage case final usage?)
                ListTile(
                  leading: const Icon(Symbols.asterisk),
                  title: Text('fileUsage').tr(),
                  subtitle: Text(usage),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: tileHorizontalPadding,
                  ),
                ),
              if (file.applicationType case final applicationType?)
                ListTile(
                  leading: const Icon(Symbols.category),
                  title: Text('applicationType').tr(),
                  subtitle: Text(applicationType),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: tileHorizontalPadding,
                  ),
                ),
              ListTile(
                leading: const Icon(Symbols.folder_copy),
                title: const Text('children').tr(),
                subtitle: Text(childrenCount.toString()),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: tileHorizontalPadding,
                ),
              ),
            ],
            if (exifData is Map && exifData.isNotEmpty) ...[
              const Divider(height: 1),
              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: tileHorizontalPadding,
                  ),
                  title: Text(
                    'exifData'.tr(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...exifData.entries.map(
                          (entry) => ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: tileHorizontalPadding,
                            ),
                            title: Text(
                              entry.key.contains('-')
                                  ? entry.key.split('-').last
                                  : entry.key,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ).bold(),
                            subtitle: Text(
                              '${entry.value}'.isNotEmpty
                                  ? '${entry.value}'
                                  : 'N/A',
                              style: theme.textTheme.bodyMedium,
                            ),
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: '${entry.value}'),
                              );
                              showSnackBar('valueCopied'.tr());
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (item.fileMeta.isNotEmpty) ...[
              const Divider(height: 1),
              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: tileHorizontalPadding,
                  ),
                  title: Text(
                    'fileMetadata'.tr(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...item.fileMeta.entries.map(
                          (entry) => ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: tileHorizontalPadding,
                            ),
                            title: Text(
                              entry.key,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ).bold(),
                            subtitle: Text(
                              jsonEncode(entry.value),
                              style: theme.textTheme.bodyMedium,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: jsonEncode(entry.value)),
                              );
                              showSnackBar('valueCopied'.tr());
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (item.userMeta.isNotEmpty) ...[
              const Divider(height: 1),
              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: tileHorizontalPadding,
                  ),
                  title: Text(
                    'userMetadata'.tr(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...item.userMeta.entries.map(
                          (entry) => ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: tileHorizontalPadding,
                            ),
                            title: Text(
                              entry.key,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ).bold(),
                            subtitle: Text(
                              jsonEncode(entry.value),
                              style: theme.textTheme.bodyMedium,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: jsonEncode(entry.value)),
                              );
                              showSnackBar('valueCopied'.tr());
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _FileInfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FileInfoBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: scheme.onSurface),
            const SizedBox(width: 5),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileInfoMetric extends StatelessWidget {
  final String label;
  final String value;

  const _FileInfoMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
