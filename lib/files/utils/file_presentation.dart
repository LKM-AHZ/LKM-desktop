import 'package:easy_localization/easy_localization.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import '../data/categories.dart';
import 'package:island/core/theme.dart';

String libraryCategoryLabel(String id, {String fallback = ''}) {
  for (final category in fileCategories) {
    if (category.id == id) return 'libraryMore.categories.${category.key}'.tr();
  }
  return fallback.isNotEmpty
      ? fallback
      : id.isNotEmpty
      ? id
      : 'libraryUpload.uncategorized'.tr();
}

String libraryFileSize(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = (bytes < 0 ? 0 : bytes).toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(unit == 0 ? 0 : 1)} ${units[unit]}';
}

IconData libraryFileIcon(String mime) {
  if (mime.startsWith('image/')) return Symbols.image;
  if (mime.startsWith('audio/')) return Symbols.audio_file;
  if (mime.startsWith('video/')) return Symbols.video_file;
  if (mime.contains('pdf')) return Symbols.picture_as_pdf;
  if (mime.contains('zip') ||
      mime.contains('tar') ||
      mime.contains('compressed')) {
    return Symbols.folder_zip;
  }
  return Symbols.description;
}

/// Native preview suffix; Office previews are converted to PDF by the server.
String? libraryPreviewExtension(String name, String mime) {
  if (RegExp(
    r'\.(docx?|pptx?|odt|odp)$',
    caseSensitive: false,
  ).hasMatch(name)) {
    return 'pdf';
  }
  if (mime == 'application/pdf') return 'pdf';
  if (mime.startsWith('text/')) return 'txt';
  return switch (mime) {
    'audio/mpeg' => 'mp3',
    'video/mp4' => 'mp4',
    _ => null,
  };
}

class LibraryStatusBadge extends StatelessWidget {
  const LibraryStatusBadge({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (status) {
      'approved' => colors.primary,
      'rejected' || 'deleted' => colors.error,
      _ => colors.tertiary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SolSpace.sm,
        vertical: SolSpace.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(SolRadius.xs),
      ),
      child: Text(
        'libraryUpload.status.$status'.tr(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
