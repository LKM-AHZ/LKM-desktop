import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/pods/account_pod.dart';
import 'package:island/creators/screens/publishers_form.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// 个人账号作为署名者时的 `SnPublisher` 视图（type=0，id 即账号 id）。
SnPublisher personalSignerOf(SnAccount account) {
  return SnPublisher(
    id: account.id,
    type: 0,
    name: account.name,
    nick: account.nick,
    bio: account.profile.bio,
    picture: account.profile.picture,
    background: account.profile.background,
    account: account,
    accountId: account.id,
    createdAt: account.createdAt,
    updatedAt: account.updatedAt,
  );
}

/// 可用的署名者：个人账号（首位）+ 已加入的组织。
final signersManagedProvider = FutureProvider<List<SnPublisher>>((ref) async {
  final organizations = await ref.watch(publishersManagedProvider.future);
  final account = await ref.watch(userInfoProvider.future);
  if (account == null) return organizations;
  return [personalSignerOf(account), ...organizations];
});

/// 组织署名（type=1）需带 `org` 参数；个人账号直接走登录态。
bool isPersonalSigner(SnPublisher? signer) => signer == null || signer.type == 0;

String? signerOrganizationName(SnPublisher? signer) =>
    signer != null && signer.type == 1 ? signer.name : null;

Map<String, dynamic> signerQueryParams(SnPublisher? signer) {
  final org = signerOrganizationName(signer);
  return org == null ? const {} : {'org': org};
}

Map<String, dynamic> signerListQuery(SnPublisher? signer) {
  if (signer == null) return const {};
  if (signer.type == 1) return {'org': signer.name};
  return {'author': signer.name};
}
