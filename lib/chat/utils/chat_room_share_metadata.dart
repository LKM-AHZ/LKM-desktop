import 'package:island/core/api/api_client.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// Library preview for a file id on the LKM deployment.
///
/// The consumers of these URLs (system share suggestions) fetch without a
/// bearer; that is fine for public files, while private ones simply render no
/// picture. The old `/drive/files` route does not exist on LKM-service.
String _libraryPreviewUrl(String serverUrl, String fileId) =>
    '${normalizeApiBase(serverUrl)}/files/$fileId/preview';

String? getDirectChatCounterpartAccountName(
  SnChatRoom room,
  String? currentUserId,
) {
  if (room.type != 1) return null;
  final members = room.members ?? const <SnChatMember>[];
  final others = members.where((member) => member.accountId != currentUserId);
  for (final member in others) {
    final accountName = member.account.name.trim();
    if (accountName.isNotEmpty) return accountName;
  }
  return null;
}

String? getDirectChatCounterpartNick(SnChatRoom room, String? currentUserId) {
  if (room.type != 1) return null;
  final members = room.members ?? const <SnChatMember>[];
  final others = members.where((member) => member.accountId != currentUserId);
  for (final member in others) {
    final nick = member.account.nick.trim();
    if (nick.isNotEmpty) return nick;
  }
  return null;
}

String? getDirectChatCounterpartFirstName(
  SnChatRoom room,
  String? currentUserId,
) {
  if (room.type != 1) return null;
  final members = room.members ?? const <SnChatMember>[];
  final others = members.where((member) => member.accountId != currentUserId);
  for (final member in others) {
    final firstName = member.account.profile.firstName.trim();
    if (firstName.isNotEmpty) return firstName;
  }
  return null;
}

String? getDirectChatCounterpartAccountId(
  SnChatRoom room,
  String? currentUserId,
) {
  if (room.type != 1) return null;
  final members = room.members ?? const <SnChatMember>[];
  final others = members.where((member) => member.accountId != currentUserId);
  for (final member in others) {
    final accountId = member.accountId;
    if (accountId.isNotEmpty) return accountId;
  }
  return null;
}

String? getDirectChatCounterpartPictureUrl(
  SnChatRoom room,
  String? currentUserId,
  String serverUrl,
) {
  if (room.type != 1) return null;
  final members = room.members ?? const <SnChatMember>[];
  final others = members.where((member) => member.accountId != currentUserId);
  for (final member in others) {
    final picture = member.account.profile.picture;
    if (picture == null) continue;
    return _libraryPreviewUrl(serverUrl, picture.id);
  }
  return null;
}

String? getAccountPictureUrl(SnAccount? account, String serverUrl) {
  final pictureId = account?.profile.picture?.id;
  if (pictureId == null || pictureId.isEmpty) return null;
  return _libraryPreviewUrl(serverUrl, pictureId);
}

String getChatRoomSuggestionDisplayName(
  SnChatRoom room,
  String? currentUserId,
) {
  final explicitName = room.name?.trim();
  if (explicitName != null && explicitName.isNotEmpty) {
    return explicitName;
  }

  final nick = getDirectChatCounterpartNick(room, currentUserId);
  if (nick != null && nick.isNotEmpty) {
    return nick;
  }

  final accountName = getDirectChatCounterpartAccountName(room, currentUserId);
  if (accountName != null && accountName.isNotEmpty) {
    return accountName;
  }

  return room.type == 1 ? 'Direct Message' : 'Chat';
}
