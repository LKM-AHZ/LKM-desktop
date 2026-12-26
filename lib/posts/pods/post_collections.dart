import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/core/network.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

final publisherCollectionsProvider = FutureProvider.autoDispose
    .family<List<SnPostCollection>, ({String name, bool personal})>((
      ref,
      arg,
    ) async {
      final client = ref.watch(sphereNetworkClientProvider);
      return client.sphere.listPublisherCollections(
        arg.name,
        personal: arg.personal,
      );
    });
