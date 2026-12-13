/// Local fixtures for the standalone chat preview and its layout checks.
///
/// Everything here is plain data: no provider, no widget, no network. The
/// preview entry and the screenshot test both build their provider overrides
/// from these, so what the preview shows is exactly what the test asserts on.
library;

import 'package:island/data/message.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';

/// The signed-in account used by every chat preview surface.
const String kPreviewSelfId = 'me';

/// The room the room preview opens.
const String kPreviewRoomId = 'preview-room';

final DateTime _now = DateTime.utc(2026, 3, 20, 9, 30);

SnAccount _account(String id, String nick, {String? bio}) {
  final profile = SnAccountProfile(
    id: 'profile-$id',
    bio: bio ?? '',
    experience: 0,
    level: 1,
    levelingProgress: 0,
    picture: null,
    background: null,
    verification: null,
    createdAt: _now,
    updatedAt: _now,
    deletedAt: null,
  );
  return SnAccount(
    id: id,
    name: id,
    nick: nick,
    language: 'zh',
    isSuperuser: false,
    automatedId: null,
    profile: profile,
    perkSubscription: null,
    activatedAt: _now,
    createdAt: _now,
    updatedAt: _now,
    deletedAt: null,
  );
}

SnChatMember _member(SnAccount account, String roomId) {
  return SnChatMember(
    createdAt: _now,
    updatedAt: _now,
    deletedAt: null,
    id: 'member-$roomId-${account.id}',
    chatRoomId: roomId,
    chatRoom: null,
    accountId: account.id,
    account: account,
    nick: null,
    notify: 0,
    joinedAt: _now,
    breakUntil: null,
    timeoutUntil: null,
    lastReadAt: _now,
    status: null,
    realmNick: null,
    realmBio: null,
    realmExperience: null,
    realmLevel: null,
    realmLevelingProgress: null,
    realmLabel: null,
  );
}

/// The signed-in account, as [userInfoProvider] would report it.
SnAccount get chatPreviewSelf => _account(kPreviewSelfId, '我');

/// The signed-in account's member row in [kPreviewRoomId].
SnChatMember get chatPreviewSelfMember =>
    _member(chatPreviewSelf, kPreviewRoomId);

SnChatRoom _room(
  String id,
  String? name, {
  int type = 0,
  bool pinned = false,
  String? description,
  List<SnChatMember>? members,
}) {
  return SnChatRoom(
    id: id,
    name: name,
    description: description,
    type: type,
    picture: null,
    background: null,
    realmId: null,
    accountId: kPreviewSelfId,
    realm: null,
    createdAt: _now,
    updatedAt: _now,
    deletedAt: null,
    members: members,
    isPinned: pinned,
  );
}

/// The room the room preview renders: a small group with three peers.
SnChatRoom get chatPreviewRoom {
  final peers = chatPreviewPeers;
  return _room(
    kPreviewRoomId,
    '设计评审',
    description: 'LKM 桌面端的设计与交互讨论',
    members: [chatPreviewSelfMember, for (final peer in peers) _member(peer, kPreviewRoomId)],
  );
}

/// The three peers in the preview room.
List<SnAccount> get chatPreviewPeers => [
  _account('lin', '林间观测者', bio: '硬件与数据分析'),
  _account('che', '阿澈', bio: '前端'),
  _account('dot', '小数点', bio: '数学漫游'),
];

/// Every room the list preview shows, newest activity first.
List<SnChatRoom> get chatPreviewRooms {
  final peers = chatPreviewPeers;
  return [
    chatPreviewRoom,
    _room(
      'preview-dm-lin',
      null,
      type: 1,
      pinned: true,
      members: [chatPreviewSelfMember, _member(peers[0], 'preview-dm-lin')],
    ),
    _room(
      'preview-ops',
      '运维值班',
      description: '线上问题与发布窗口',
      members: [chatPreviewSelfMember, _member(peers[1], 'preview-ops')],
    ),
    _room(
      'preview-dm-dot',
      null,
      type: 1,
      members: [chatPreviewSelfMember, _member(peers[2], 'preview-dm-dot')],
    ),
    _room(
      'preview-archive',
      '归档 · 2025 秋季',
      description: '只读存档',
      pinned: true,
      members: [chatPreviewSelfMember, _member(peers[0], 'preview-archive')],
    ),
  ];
}

/// Summary rows keyed by room id: unread counts and last-message previews.
Map<String, SnChatSummary> get chatPreviewSummaries {
  final peers = chatPreviewPeers;
  return {
    kPreviewRoomId: SnChatSummary(
      unreadCount: 0,
      hasUnread: false,
      lastMessage: _remoteMessage(
        'm-latest',
        kPreviewRoomId,
        _member(peers[1], kPreviewRoomId),
        '那我把间距统一到 SolSpace 上',
        _now.subtract(const Duration(minutes: 2)),
      ),
    ),
    'preview-dm-lin': SnChatSummary(
      unreadCount: 3,
      hasUnread: true,
      lastMessage: _remoteMessage(
        'm-dm-lin',
        'preview-dm-lin',
        _member(peers[0], 'preview-dm-lin'),
        '气象站的外壳我今天寄出',
        _now.subtract(const Duration(minutes: 14)),
      ),
    ),
    'preview-ops': SnChatSummary(
      unreadCount: 1,
      hasUnread: true,
      lastMessage: _remoteMessage(
        'm-ops',
        'preview-ops',
        _member(peers[1], 'preview-ops'),
        '发布窗口改到今晚 22:00',
        _now.subtract(const Duration(hours: 2)),
      ),
    ),
    'preview-dm-dot': SnChatSummary(
      unreadCount: 0,
      hasUnread: false,
      lastMessage: _remoteMessage(
        'm-dm-dot',
        'preview-dm-dot',
        _member(peers[2], 'preview-dm-dot'),
        '欧拉公式那张图我重画了',
        _now.subtract(const Duration(days: 1)),
      ),
    ),
    'preview-archive': SnChatSummary(
      unreadCount: 0,
      hasUnread: false,
      lastMessage: null,
    ),
  };
}

SnChatMessage _remoteMessage(
  String id,
  String roomId,
  SnChatMember sender,
  String content,
  DateTime at, {
  String? repliedMessageId,
  Map<String, int> reactionsCount = const {},
  Map<String, bool> reactionsMade = const {},
  bool isThreadRoot = false,
  int threadRepliesCount = 0,
  DateTime? editedAt,
  List<SnChatReaction> reactions = const [],
}) {
  return SnChatMessage(
    createdAt: at,
    updatedAt: at,
    id: id,
    content: content,
    type: 'text',
    senderId: sender.accountId,
    sender: sender,
    chatRoomId: roomId,
    repliedMessageId: repliedMessageId,
    reactions: reactions,
    reactionsCount: reactionsCount,
    reactionsMade: reactionsMade,
    isThreadRoot: isThreadRoot,
    threadRepliesCount: threadRepliesCount,
    editedAt: editedAt,
  );
}

SnChatReaction _reaction(
  String id,
  String messageId,
  SnChatMember sender,
  String symbol,
) {
  return SnChatReaction(
    createdAt: _now,
    updatedAt: _now,
    deletedAt: null,
    id: id,
    messageId: messageId,
    senderId: sender.accountId,
    sender: sender,
    symbol: symbol,
    attitude: kReactionTemplates[symbol]?.attitude ?? 1,
  );
}

/// The timeline the room preview renders, newest first.
///
/// The run is deliberately varied so every restyled surface shows up in one
/// screenshot: a plain group, a reply with a quote, an edited message, a
/// reaction row, a thread root with its reply count, and the read marker.
List<LocalChatMessage> get chatPreviewMessages {
  final self = chatPreviewSelfMember;
  final peers = chatPreviewPeers
      .map((account) => _member(account, kPreviewRoomId))
      .toList();

  final base = _now;
  final entries = <SnChatMessage>[
    _remoteMessage(
      'm-1',
      kPreviewRoomId,
      peers[0],
      '早上好，评审的稿子我已经放到共享盘了。',
      base.subtract(const Duration(minutes: 52)),
    ),
    _remoteMessage(
      'm-2',
      kPreviewRoomId,
      peers[0],
      '重点是聊天页的间距和圆角，想请大家先看这一块。',
      base.subtract(const Duration(minutes: 51)),
    ),
    _remoteMessage(
      'm-3',
      kPreviewRoomId,
      peers[1],
      '收到，我这边正在把硬编码的 16 / 12 换成 token。',
      base.subtract(const Duration(minutes: 44)),
      repliedMessageId: 'm-2',
    ),
    _remoteMessage(
      'm-4',
      kPreviewRoomId,
      self,
      '好，搜索框我直接继承主题的 inputDecoration，不再自己画边框。',
      base.subtract(const Duration(minutes: 38)),
      reactionsCount: const {'thumb_up': 2, 'party': 1},
      reactionsMade: const {'thumb_up': true},
      reactions: [
        _reaction('r-1', 'm-4', peers[0], 'thumb_up'),
        _reaction('r-2', 'm-4', peers[1], 'thumb_up'),
        _reaction('r-3', 'm-4', peers[2], 'party'),
      ],
    ),
    _remoteMessage(
      'm-5',
      kPreviewRoomId,
      peers[2],
      '空状态也统一成 EmptyState 了，不再是裸的一行字。',
      base.subtract(const Duration(minutes: 27)),
      editedAt: base.subtract(const Duration(minutes: 25)),
    ),
    _remoteMessage(
      'm-6',
      kPreviewRoomId,
      peers[1],
      '这个话题我开了线程，细节在那边继续。',
      base.subtract(const Duration(minutes: 18)),
      isThreadRoot: true,
      threadRepliesCount: 4,
    ),
    _remoteMessage(
      'm-7',
      kPreviewRoomId,
      peers[1],
      '那我把间距统一到 SolSpace 上',
      base.subtract(const Duration(minutes: 2)),
    ),
  ];

  return [
    for (final message in entries.reversed)
      LocalChatMessage.fromRemoteMessage(message, MessageStatus.sent),
  ];
}

/// Online presence for [kPreviewRoomId], as the header reports it.
SnChatOnlineStatus get chatPreviewOnlineStatus {
  final peers = chatPreviewPeers;
  return SnChatOnlineStatus(
    onlineCount: 2,
    onlineUserNames: [peers[0].nick, peers[1].nick],
    onlineAccounts: [
      SnChatOnlineAccount(id: peers[0].id, name: peers[0].name, nick: peers[0].nick),
      SnChatOnlineAccount(id: peers[1].id, name: peers[1].name, nick: peers[1].nick),
    ],
  );
}

/// Friends the list's presence badges read.
List<SnFriendOverviewItem> get chatPreviewFriends {
  final peers = chatPreviewPeers;
  return [
    for (var i = 0; i < peers.length; i++)
      SnFriendOverviewItem(
        account: peers[i],
        status: SnAccountStatus(
          id: 'status-${peers[i].id}',
          attitude: 0,
          isOnline: i < 2,
          isCustomized: false,
          type: i == 1 ? SnAccountStatusType.busy : SnAccountStatusType.defaultType,
          meta: null,
          clearedAt: null,
          accountId: peers[i].id,
          createdAt: _now,
          updatedAt: _now,
          deletedAt: null,
        ),
        activities: const <SnPresenceActivity>[],
      ),
  ];
}
