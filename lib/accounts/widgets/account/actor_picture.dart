import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// Avatar of a publisher.
class PublisherAvatarWidget extends StatelessWidget {
  final SnPublisher publisher;
  final double radius;

  const PublisherAvatarWidget({
    super.key,
    required this.publisher,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final avatarUrl = publisher.picture?.storageUrl;
    if (avatarUrl == null || avatarUrl.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        child: Icon(
          Symbols.person,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      backgroundImage: CachedNetworkImageProvider(avatarUrl),
    );
  }
}
