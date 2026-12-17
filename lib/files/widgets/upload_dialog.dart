import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/api/files_api.dart';
import 'package:island/core/theme.dart';
import 'package:island/files/data/categories.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';

final fileUploadProjectsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
      final session = ref.watch(lkmApiSessionProvider);
      return session.run(() => ref.watch(filesApiProvider).uploadProjects());
    });

Future<LkmFile?> showLibraryUploadDialog(
  BuildContext context,
  WidgetRef ref, {
  String categoryId = '',
  LkmFile? versionOf,
}) async {
  final picked = await FilePicker.pickFile();
  if (picked == null || !context.mounted) return null;
  return showDialog<LkmFile>(
    context: context,
    barrierDismissible: false,
    builder: (_) => LibraryUploadDialog(
      fileName: picked.name,
      categoryId: categoryId,
      versionOf: versionOf,
      upload: (category, description, tags, classification, projectId) async {
        final bytes = await picked.xFile.readAsBytes();
        final mime =
            lookupMimeType(picked.name, headerBytes: bytes) ??
            'application/octet-stream';
        final api = ref.read(filesApiProvider);
        return ref
            .read(lkmApiSessionProvider)
            .run(
              () => versionOf != null
                  ? api.uploadVersion(
                      versionOf.id,
                      bytes: bytes,
                      originalName: picked.name,
                      mimeType: mime,
                    )
                  : api.upload(
                      bytes: bytes,
                      originalName: picked.name,
                      mimeType: mime,
                      categoryId: category,
                      description: description,
                      tags: tags,
                      classification: classification,
                      projectId: projectId,
                    ),
            );
      },
    ),
  );
}

class LibraryUploadDialog extends HookConsumerWidget {
  const LibraryUploadDialog({
    super.key,
    required this.fileName,
    required this.upload,
    this.categoryId = '',
    this.versionOf,
  });

  final String fileName;
  final String categoryId;
  final LkmFile? versionOf;
  final Future<LkmFile> Function(
    String category,
    String description,
    List<String> tags,
    String classification,
    String? projectId,
  )
  upload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = useState(categoryId);
    final classification = useState('public');
    final projectId = useState<String?>(null);
    final description = useTextEditingController();
    final tags = useTextEditingController();
    final busy = useState(false);
    final error = useState<String?>(null);
    final projects = versionOf == null
        ? ref.watch(fileUploadProjectsProvider)
        : const AsyncData<List<Map<String, dynamic>>>([]);

    return PopScope(
      canPop: !busy.value,
      child: AlertDialog(
        title: Text(
          (versionOf == null
                  ? 'libraryMore.upload'
                  : 'libraryMore.uploadVersion')
              .tr(),
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(fileName),
                const SizedBox(height: SolSpace.md),
                if (versionOf != null)
                  Text(
                    'libraryUpload.versionHint'.tr(
                      args: [
                        versionOf!.documentCode ?? versionOf!.originalName,
                      ],
                    ),
                  )
                else ...[
                  DropdownButtonFormField<String>(
                    initialValue: category.value,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'library.category'.tr(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text('libraryUpload.uncategorized'.tr()),
                      ),
                      for (final c in fileCategories)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text('libraryMore.categories.${c.key}'.tr()),
                        ),
                    ],
                    onChanged: busy.value
                        ? null
                        : (value) => category.value = value ?? '',
                  ),
                  TextField(
                    controller: description,
                    enabled: !busy.value,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'libraryUpload.description'.tr(),
                    ),
                  ),
                  TextField(
                    controller: tags,
                    enabled: !busy.value,
                    decoration: InputDecoration(
                      labelText: 'libraryUpload.tags'.tr(),
                    ),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: classification.value,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'libraryUpload.classification'.tr(),
                    ),
                    items: [
                      for (final level in [
                        'public',
                        'internal',
                        'confidential',
                      ])
                        DropdownMenuItem(
                          value: level,
                          child: Text(
                            'libraryUpload.$level'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: busy.value
                        ? null
                        : (value) => classification.value = value ?? 'public',
                  ),
                  projects.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => TextButton(
                      onPressed: () =>
                          ref.invalidate(fileUploadProjectsProvider),
                      child: Text('libraryUpload.projectsRetry'.tr()),
                    ),
                    data: (items) => DropdownButtonFormField<String>(
                      initialValue: projectId.value ?? '',
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'libraryUpload.project'.tr(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text('libraryUpload.noProject'.tr()),
                        ),
                        for (final project in items)
                          DropdownMenuItem(
                            value: '${project['id']}',
                            child: Text(
                              '${project['title'] ?? project['name'] ?? project['id']}',
                            ),
                          ),
                      ],
                      onChanged: busy.value
                          ? null
                          : (value) =>
                                projectId.value = value == '' ? null : value,
                    ),
                  ),
                  const SizedBox(height: SolSpace.md),
                  Text('libraryUpload.visibilityHint'.tr()),
                ],
                if (busy.value) const LinearProgressIndicator(),
                if (error.value != null)
                  Text(
                    error.value!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy.value ? null : () => Navigator.of(context).pop(),
            child: Text('cancel'.tr()),
          ),
          FilledButton(
            onPressed: busy.value
                ? null
                : () async {
                    busy.value = true;
                    error.value = null;
                    try {
                      final result = await upload(
                        category.value,
                        description.text.trim(),
                        tags.text
                            .split(RegExp(r'[,，]'))
                            .map((tag) => tag.trim())
                            .where((tag) => tag.isNotEmpty)
                            .toSet()
                            .toList(),
                        classification.value,
                        projectId.value,
                      );
                      if (context.mounted) Navigator.of(context).pop(result);
                    } catch (e) {
                      if (context.mounted) {
                        error.value = '$e';
                        busy.value = false;
                      }
                    }
                  },
            child: Text('libraryMore.upload'.tr()),
          ),
        ],
      ),
    );
  }
}
