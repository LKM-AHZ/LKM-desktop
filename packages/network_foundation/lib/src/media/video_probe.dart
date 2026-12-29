import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:media_kit/media_kit.dart';

import '../media_kit_init.dart';

/// Result of probing a local video file with the bundled libmpv.
class LocalVideoProbe {
  /// Metadata the server accepts as `client_analysis` (`width`, `height`,
  /// `duration_ms`, `rotation`, `aspect_ratio`). Empty when the stream could
  /// not be read.
  final Map<String, dynamic> analysis;

  /// Representative JPEG frame, or null when one could not be encoded.
  final Uint8List? thumbnail;

  const LocalVideoProbe({required this.analysis, required this.thumbnail});
}

/// One lazily created libmpv player shared by every local media probe.
///
/// Initialising a libmpv context is expensive and decoding is not free, so
/// thumbnail and metadata probes are serialised through this single player.
Future<void> _probeQueue = Future<void>.value();
Player? _probePlayer;

/// Runs [operation] on the shared probe player, one call at a time.
///
/// A failing operation never poisons the queue: the slot is always released and
/// the error is delivered only to that caller.
Future<T> withLocalMediaProbe<T>(
  Future<T> Function(Player player) operation,
) async {
  final previous = _probeQueue;
  final release = Completer<void>();
  _probeQueue = release.future;
  try {
    await previous;
  } catch (_) {
    // The failure already reached its own caller.
  }
  try {
    if (!ensureMediaKitInitialized()) {
      throw StateError('bundled media player is unavailable');
    }
    final player = _probePlayer ??= Player(
      configuration: const PlayerConfiguration(muted: true),
    );
    return await operation(player);
  } finally {
    if (!release.isCompleted) release.complete();
  }
}

/// Reads video metadata and (optionally) a thumbnail from a local file.
///
/// Returns null when libmpv is unavailable or the file has no decodable video
/// stream. Web is not supported: a browser video element cannot be read back
/// from a blob/`file:` source without CORS approval.
Future<LocalVideoProbe?> probeLocalVideo(
  String path, {
  bool thumbnail = true,
  int thumbnailMaxWidth = 320,
  int thumbnailQuality = 60,
}) async {
  if (kIsWeb) return null;
  try {
    return await withLocalMediaProbe(
      (player) => _probeVideo(
        player,
        path,
        thumbnail: thumbnail,
        thumbnailMaxWidth: thumbnailMaxWidth,
        thumbnailQuality: thumbnailQuality,
      ),
    );
  } catch (err) {
    debugPrint('LocalVideoProbe: $path failed: $err');
    return null;
  }
}

/// Generates a JPEG thumbnail for a local video, or null when unavailable.
///
/// Results are cached per file path, width and quality so repeated widget
/// rebuilds do not decode the same video again.
Future<Uint8List?> generateVideoThumbnail(
  String path, {
  int maxWidth = 320,
  int quality = 60,
}) {
  if (kIsWeb) return Future.value(null);
  final key = '$path|$maxWidth|$quality';
  final cached = _thumbnailCache[key];
  if (cached != null) return cached;
  if (_thumbnailCache.length >= _thumbnailCacheLimit) {
    _thumbnailCache.remove(_thumbnailCache.keys.first);
  }
  final future = probeLocalVideo(
    path,
    thumbnailMaxWidth: maxWidth,
    thumbnailQuality: quality,
  ).then((probe) => probe?.thumbnail);
  _thumbnailCache[key] = future;
  return future;
}

/// Reads audio metadata from a local file, or an empty map when unavailable.
Future<Map<String, dynamic>> probeLocalAudio(String path) async {
  if (kIsWeb) return const {};
  try {
    return await withLocalMediaProbe((player) async {
      // Subscriptions must exist before `open` starts emitting, and every one
      // of them must be awaited (or completed with null) so a silent stream
      // cannot surface as an unhandled async error.
      final duration = _firstOrNull(
        player.stream.duration,
        (value) => value > Duration.zero,
      );
      final params = _firstOrNull(
        player.stream.audioParams,
        (value) => (value.sampleRate ?? 0) > 0 || (value.channelCount ?? 0) > 0,
      );
      try {
        await player.open(Media(path), play: false);
        final durationValue = await duration;
        final paramsValue = await params;
        if (durationValue == null || paramsValue == null) return const {};
        return <String, dynamic>{
          'duration_ms': durationValue.inMilliseconds,
          if ((paramsValue.sampleRate ?? 0) > 0)
            'sample_rate': paramsValue.sampleRate,
          if ((paramsValue.channelCount ?? 0) > 0)
            'channels': paramsValue.channelCount,
        };
      } finally {
        await player.stop();
      }
    });
  } catch (_) {
    return const {};
  }
}

Future<LocalVideoProbe?> _probeVideo(
  Player player,
  String path, {
  required bool thumbnail,
  required int thumbnailMaxWidth,
  required int thumbnailQuality,
}) async {
  final params = _firstOrNull(
    player.stream.videoParams,
    (value) => (value.w ?? 0) > 0 && (value.h ?? 0) > 0,
  );
  final duration = _firstOrNull(
    player.stream.duration,
    (value) => value > Duration.zero,
  );
  try {
    await player.open(Media(path), play: false);
    // media_kit opens every file with `--vid=no`; selecting the video track is
    // what makes libmpv decode the stream and report a frame size.
    await player.setVideoTrack(VideoTrack.auto());
    final paramsValue = await params;
    if (paramsValue == null) return null;
    final durationValue = await duration ?? Duration.zero;
    return LocalVideoProbe(
      analysis: _buildVideoAnalysis(paramsValue, durationValue),
      thumbnail: thumbnail
          ? await _captureFrame(
              player,
              durationValue,
              maxWidth: thumbnailMaxWidth,
              quality: thumbnailQuality,
            )
          : null,
    );
  } finally {
    await player.stop();
  }
}

/// First matching event, or null when the stream times out or errors.
///
/// The null-on-failure contract is what keeps the timeout out of the caller's
/// zone as an unhandled error.
Future<T?> _firstOrNull<T>(
  Stream<T> stream,
  bool Function(T value) matches, {
  Duration timeout = const Duration(seconds: 8),
}) {
  final completer = Completer<T?>();
  StreamSubscription<T>? subscription;
  Timer? timer;
  var finished = false;
  void finish(T? value) {
    if (finished) return;
    finished = true;
    timer?.cancel();
    completer.complete(value);
    final active = subscription;
    if (active != null) unawaited(active.cancel());
  }

  final active = stream.listen(
    (value) {
      if (matches(value)) finish(value);
    },
    onError: (Object _) => finish(null),
    onDone: () => finish(null),
    cancelOnError: true,
  );
  subscription = active;
  // A synchronous first event completes before `subscription` was assigned.
  if (finished) unawaited(active.cancel());
  timer = Timer(timeout, () => finish(null));
  return completer.future;
}

Map<String, dynamic> _buildVideoAnalysis(
  VideoParams params,
  Duration duration,
) {
  final metadata = <String, dynamic>{};
  final width = params.w ?? 0;
  final height = params.h ?? 0;
  if (width > 0) metadata['width'] = width;
  if (height > 0) metadata['height'] = height;
  if (duration > Duration.zero) {
    metadata['duration_ms'] = duration.inMilliseconds;
  }
  if (params.rotate != null) metadata['rotation'] = params.rotate;
  if (width > 0 && height > 0) {
    final divisor = _greatestCommonDivisor(width, height);
    metadata['aspect_ratio'] = '${width ~/ divisor}:${height ~/ divisor}';
  }
  return metadata;
}

/// Below this mean luma (0–255) a frame is treated as black and a later one is
/// tried: clips frequently fade in from black, and a black thumbnail is worse
/// than the file icon it replaces.
const double _minimumFrameLuma = 10;

Future<Uint8List?> _captureFrame(
  Player player,
  Duration duration, {
  required int maxWidth,
  required int quality,
}) async {
  Uint8List? fallback;
  for (final target in _thumbnailCandidates(duration)) {
    try {
      final jpeg = await _grabAt(player, target);
      if (jpeg == null) continue;
      final prepared = await compute(_prepareThumbnail, <Object>[
        jpeg,
        maxWidth,
        quality,
      ]);
      final bytes = prepared?.bytes;
      if (bytes == null) continue;
      if (prepared!.luma >= _minimumFrameLuma) return bytes;
      fallback = bytes;
    } catch (err) {
      debugPrint('LocalVideoProbe: frame at $target failed: $err');
    }
  }
  // Every sample was near-black (or capture failed): a dark frame still beats
  // no frame when at least one was encoded.
  return fallback;
}

/// Seeks to [target] and returns the JPEG frame libmpv presents there.
///
/// A seek alone only moves the demuxer; libmpv presents a frame while playing.
/// A screenshot taken right after the seek therefore returns the pre-seek
/// (usually black) frame, so playback runs until the position passes [target].
Future<Uint8List?> _grabAt(Player player, Duration target) async {
  if (target > Duration.zero) {
    await player.seek(target);
  }
  final presented = _firstOrNull(
    player.stream.position,
    (position) => position >= target + const Duration(milliseconds: 40),
    timeout: const Duration(seconds: 4),
  );
  await player.play();
  await presented;
  await player.pause();
  final jpeg = await player.screenshot(format: 'image/jpeg');
  if (jpeg == null || jpeg.isEmpty) return null;
  return jpeg;
}

/// Times to sample for a thumbnail, earliest first: 10%, 25% and 50% into the
/// clip, clamped to 0.2–3s and kept clear of the end.
List<Duration> _thumbnailCandidates(Duration duration) {
  if (duration <= const Duration(milliseconds: 100)) {
    return const [Duration.zero];
  }
  final latest = duration - const Duration(milliseconds: 100);
  const minimum = Duration(milliseconds: 200);
  const maximum = Duration(seconds: 3);
  final candidates = <Duration>[];
  for (final fraction in const [0.1, 0.25, 0.5]) {
    final raw = Duration(
      milliseconds: (duration.inMilliseconds * fraction).round(),
    );
    var clamped = raw < minimum ? minimum : (raw > maximum ? maximum : raw);
    if (clamped > latest) clamped = latest;
    if (!candidates.contains(clamped)) candidates.add(clamped);
  }
  return candidates;
}

/// Bounded cache of generated thumbnails, keyed by file and requested size.
///
/// Attachment previews rebuild often (progress ticks, parent rebuilds) and each
/// miss would otherwise decode the video again.
final Map<String, Future<Uint8List?>> _thumbnailCache = {};
const int _thumbnailCacheLimit = 32;

typedef _PreparedThumbnail = ({Uint8List bytes, double luma});

/// Decodes, measures and rescales a screenshot off the UI isolate.
_PreparedThumbnail? _prepareThumbnail(List<Object> args) {
  final decoded = img.decodeJpg(args[0] as Uint8List);
  if (decoded == null) return null;
  var luma = 0.0;
  for (final pixel in decoded) {
    luma += pixel.luminance;
  }
  luma /= decoded.width * decoded.height;
  final maxWidth = args[1] as int;
  final quality = args[2] as int;
  final image = decoded.width <= maxWidth
      ? decoded
      : img.copyResize(
          decoded,
          width: maxWidth,
          height: (decoded.height * maxWidth / decoded.width).round(),
          interpolation: img.Interpolation.average,
        );
  return (bytes: img.encodeJpg(image, quality: quality), luma: luma);
}

int _greatestCommonDivisor(int left, int right) {
  while (right != 0) {
    final next = left % right;
    left = right;
    right = next;
  }
  return left == 0 ? 1 : left;
}
