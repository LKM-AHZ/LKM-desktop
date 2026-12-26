/// Reusable building blocks shared by Solar Network Flutter clients:
/// presentation primitives, markdown rendering, the Solar editor and the
/// cloud drive service.
library;

export 'src/solar_editor/solar_editor.dart'
    hide
    SolarMentionInlineSyntax,
    SolarHighlightInlineSyntax,
    SolarSpoilerInlineSyntax;
export 'src/security/certificate_pinning.dart';
export 'src/cloud_files.dart';
export 'src/cloud_file_widgets.dart';
export 'src/format.dart';
export 'src/markdown.dart';
export 'src/markdown_content.dart';
export 'src/media_kit_init.dart';

// Local media (libmpv-backed metadata probing and thumbnails).
export 'src/media/video_probe.dart';

// File preview engine (.docx, .doc, .pptx, .ppt, .xlsx, .xls, .md, archives, code).
export 'src/file_preview/file_preview_parsers.dart';
export 'src/file_preview/file_preview_types.dart';
export 'src/file_preview/file_preview_widget.dart';

// Authentication.
export 'src/auth/auth_factor_widgets.dart';
export 'src/auth/auth_form_widgets.dart';
export 'src/auth/auth_host.dart';
export 'src/auth/sudo_prompt.dart';

// Cloud drive.
export 'src/drive/client_image_compressor.dart';
export 'src/drive/drive_host.dart';
export 'src/drive/drive_service.dart';
export 'src/drive/drive_task.dart';
export 'src/drive/quota_sidebar.dart';
export 'src/drive/upload_tasks.dart';

// Relays.
export 'src/relay/relay_catalog.dart';
export 'src/relay/relay_connection.dart';
export 'src/relay/relay_latency.dart';
