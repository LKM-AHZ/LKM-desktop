import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/creators/signer.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:styled_widget/styled_widget.dart';

class PublisherModal extends HookConsumerWidget {
  const PublisherModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final publishers = ref.watch(signersManagedProvider);

    return SizedBox(
      height: math.min(MediaQuery.of(context).size.height * 0.4, 480),
      child: Column(
        children: [
          Expanded(
            child: publishers.when(
              data: (value) => SingleChildScrollView(
                child: Column(
                  children: [
                    for (final publisher in value)
                      ListTile(
                        leading: ProfilePictureWidget(
                          file: publisher.picture,
                          fallbackName: publisher.nick,
                        ),
                        title: Text(publisher.nick),
                        subtitle: Text(
                          publisher.type == 0
                              ? '@${publisher.name}'
                              : '${publisher.name} · ${'publisher'.tr()}',
                        ),
                        onTap: () {
                          Navigator.pop(context, publisher);
                        },
                      ),
                  ],
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
          ),
        ],
      ),
    );
  }
}
