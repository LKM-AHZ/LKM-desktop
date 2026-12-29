import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/network.dart';
import 'package:network_sdk/network_sdk.dart';

final bookmarkStatusProvider = FutureProvider.family<SnPostBookmark?, String>((
  ref,
  postId,
) {
  ref.keepAlive();
  final client = ref.read(sphereNetworkClientProvider);
  return client.sphere.getPostBookmark(postId);
});

Future<void> toggleBookmark(
  WidgetRef ref, {
  required String postId,
  required bool currentlyBookmarked,
}) async {
  final client = ref.read(sphereNetworkClientProvider);
  if (currentlyBookmarked) {
    await client.sphere.unbookmarkPost(postId);
  } else {
    await client.sphere.bookmarkPost(postId);
  }
  ref.invalidate(bookmarkStatusProvider(postId));
}
