/// Preview-only shell that reproduces the layout the real app gives the chat
/// surfaces, so a screenshot shows what a user would actually see.
///
/// Two things the bare widgets do not carry on their own:
///   * the desktop master-detail split — above [kWideScreenWidth] `ChatScreen`
///     puts the list in a 320px aside and the room in a rounded card, and that
///     split is the layout the restyle was tuned against. There is no
///     standalone list page at that width;
///   * the legacy Material theme — a few chat widgets still import
///     `package:flutter/material.dart` (the thread reply chip, the markdown
///     body), and `MaterialUiCompatibilityBridge` is what gives them the app's
///     fonts and colours instead of the framework defaults.
library;

import 'package:gap/gap.dart';
import 'package:island/chat/widgets/chat_list_screen.dart';
import 'package:island/chat/widgets/chat_room_screen.dart';
import 'package:island/core/services/responsive.dart';
import 'package:island/core/theme.dart';
import 'package:island/debug/chat_preview_data.dart';
import 'package:island/shared/widgets/app_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Which chat surface the shell should present.
///
/// [split] is the only wide-screen shape: the chat tab is a master-detail at
/// that width, so the list and the room are captured together. [room] and
/// [list] are the two narrow-screen pages.
enum ChatPreviewSurface { split, room, list }

class ChatPreviewShell extends StatelessWidget {
  const ChatPreviewShell({super.key, required this.surface});

  final ChatPreviewSurface surface;

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return MaterialUiCompatibilityBridge(
      child: Builder(
        builder: (context) => switch (surface) {
          ChatPreviewSurface.split => const _WideSplit(),
          ChatPreviewSurface.room => const AppBackground(
            isRoot: true,
            child: ChatRoomScreen(id: kPreviewRoomId),
          ),
          ChatPreviewSurface.list => const AppBackground(
            isRoot: true,
            child: ChatListWidget(),
          ),
        },
      ),
    );
  }
}

/// The desktop master-detail the chat tab uses above [kWideScreenWidth].
class _WideSplit extends StatelessWidget {
  const _WideSplit();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const cardRadius = BorderRadius.only(
      topLeft: Radius.circular(SolRadius.card),
      topRight: Radius.circular(SolRadius.card),
    );

    return AppBackground(
      isRoot: true,
      child: SafeArea(
        child: Row(
          children: [
            // One gutter on every edge of the split, matching `ChatScreen`.
            const Padding(
              padding: EdgeInsets.only(left: SolSpace.sm),
              child: ChatListWidget(isAside: true),
            ),
            const Gap(SolSpace.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 16, right: SolSpace.sm),
                child: ClipRRect(
                  borderRadius: cardRadius,
                  child: Card(
                    color: scheme.surfaceContainerLowest,
                    margin: EdgeInsets.zero,
                    shape: const RoundedRectangleBorder(
                      borderRadius: cardRadius,
                    ),
                    child: const ChatRoomScreen(id: kPreviewRoomId),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
