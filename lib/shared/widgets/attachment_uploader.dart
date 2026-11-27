import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/posts/widgets/compose/compose_shared.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// Upload options for one attachment. Pools/quota belonged to the retired
/// Drive backend; the file library has neither, so only compression survives.
class AttachmentUploadConfig {
  final String poolId;
  final bool hasConstraints;
  final bool encryptedUpload;
  final bool imageCompressionEnabled;
  final int imageCompressionQuality;

  const AttachmentUploadConfig({
    required this.poolId,
    required this.hasConstraints,
    required this.imageCompressionEnabled,
    required this.imageCompressionQuality,
    this.encryptedUpload = false,
  });
}

/// Kept as the single entry point for attachment options; the Drive pool
/// picker is gone, so the defaults apply immediately.
Future<AttachmentUploadConfig?> showAttachmentUploaderModal({
  required WidgetRef ref,
  ComposeState? state,
  List<UniversalFile>? attachments,
  required int index,
  bool encryptedUpload = false,
}) async {
  final settings = ref.read(appSettingsProvider);
  return AttachmentUploadConfig(
    poolId: '',
    hasConstraints: false,
    encryptedUpload: encryptedUpload,
    imageCompressionEnabled: settings.imageCompressionEnabled,
    imageCompressionQuality: settings.imageCompressionQuality,
  );
}
