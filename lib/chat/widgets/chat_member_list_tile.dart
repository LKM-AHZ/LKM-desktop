import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:island/accounts/widgets/account/account_pfc.dart';
import 'package:island/accounts/widgets/account/status.dart';
import 'package:island/shared/widgets/content/cloud_files.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

class ChatMemberListTile extends StatelessWidget {
  final SnChatMember member;
  final bool isE2eeReady;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry contentPadding;
  final bool enableProfileCard;

  const ChatMemberListTile({
    super.key,
    required this.member,
    this.isE2eeReady = false,
    this.trailing,
    this.onTap,
    this.contentPadding = const EdgeInsets.only(left: 16, right: 12),
    this.enableProfileCard = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget avatar = ProfilePictureWidget(
      file: member.account.profile.picture,
      fallbackName: member.account.nick,
    );
    if (enableProfileCard) {
      avatar = AccountPfcRegion(uname: member.account.name, child: avatar);
    }
    return ListTile(
      contentPadding: contentPadding,
      leading: avatar,
      title: Row(
        spacing: 6,
        children: [
          Flexible(child: Text(member.account.nick)),
          // Only the two elevated tiers get a marker; a plain member needs none.
          if (member.role != SnChatRole.member)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: member.role == SnChatRole.owner
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.tertiary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                member.role.labelKey.tr(),
                style: TextStyle(
                  fontSize: 11,
                  color: member.role == SnChatRole.owner
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onTertiary,
                ),
              ),
            ),
          if (member.status != null)
            Flexible(
              child: AccountStatusLabel(
                status: member.status!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (member.joinedAt == null)
            const Icon(Symbols.pending_actions, size: 20),
          if (member.joinedAt != null)
            Tooltip(
              message: isE2eeReady ? 'E2EE Ready' : 'E2EE Not Available',
              child: Icon(
                isE2eeReady ? Symbols.lock : Symbols.lock_open,
                size: 16,
                color: isE2eeReady
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline,
              ),
            ),
        ],
      ),
      subtitle: Text('@${member.account.name}'),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
