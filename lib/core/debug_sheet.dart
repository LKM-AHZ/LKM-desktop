import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:island/accounts/widgets/check_in.dart';
import 'package:island/accounts/pods/progression_ws.dart';
import 'package:island/accounts/widgets/friend_status_toast.dart';
import 'package:island/core/check_in_debug.dart';
import 'package:island/core/database.dart';
import 'package:island/core/notification.dart';
import 'package:island/core/network.dart';
import 'package:solsynth_express/solsynth_express.dart';
import 'package:island/core/services/notify.dart' as local_notify;
import 'package:island/e2ee/mls_engine.dart';
import 'package:island/e2ee/mls_storage.dart';
import 'package:island/e2ee/mls_client.dart';
import 'package:island/e2ee/widgets/key_package_popup.dart';
import 'package:island/shared/widgets/alert.dart';
import 'package:island/core/widgets/content/network_status_sheet.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:island/core/config.dart';
import 'package:island/chat/pods/native_call_bridge.dart';
import 'package:logging/logging.dart';
import 'package:island/shared/widgets/app_onboarding_sheet.dart';
import 'package:island/shared/widgets/app_wrapper.dart';
import 'package:island/core/widgets/draggable_log_overlay.dart';
import 'package:island/main.dart';
import 'package:island/route.dart';
import 'package:island/shared/widgets/layouts/sheet_scaffold.dart';
import 'package:island/tasks/models/app_task.dart';
import 'package:island/tasks/pods/tasks_notifier.dart';

import 'package:solar_network_sdk/solar_network_sdk.dart';

/// Synthetic DioException carrying a server-style ApiError payload, so the
/// debug tools can preview the localized error dialog (code chip included).
DioException _testApiError() {
  final body = <String, dynamic>{
    'code': 'POST_ALREADY_BOOSTED',
    'message': 'debugTestErrorBody'.tr(),
    'status': 409,
    'traceId': '00-debug-trace-0001',
  };
  final options = RequestOptions(path: '/debug/test-error');
  return DioException(
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: 409, data: body),
  );
}

SnAccount _createTestAccount({
  required String id,
  required String name,
  String? nick,
}) {
  return SnAccount(
    id: id,
    name: name,
    nick: nick ?? name,
    language: 'en',
    isSuperuser: false,
    automatedId: null,
    profile: SnAccountProfile(
      id: 'profile-$id',
      experience: 0,
      level: 1,
      levelingProgress: 0.0,
      picture: null,
      background: null,
      verification: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      deletedAt: null,
    ),
    perkSubscription: null,
    badges: [],
    contacts: [],
    activatedAt: DateTime.now(),
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    deletedAt: null,
  );
}

OverlayEntry? _debugOverlayEntry;

final _debugOverlayStateProvider =
    NotifierProvider<_DebugOverlayStateNotifier, _DebugOverlayState>(
      _DebugOverlayStateNotifier.new,
    );

class _DebugOverlayState {
  final Offset position;
  final Size size;
  final bool isCollapsed;

  const _DebugOverlayState({
    this.position = const Offset(16, 80),
    this.size = const Size(360, 580),
    this.isCollapsed = false,
  });

  _DebugOverlayState copyWith({
    Offset? position,
    Size? size,
    bool? isCollapsed,
  }) {
    return _DebugOverlayState(
      position: position ?? this.position,
      size: size ?? this.size,
      isCollapsed: isCollapsed ?? this.isCollapsed,
    );
  }
}

class _DebugOverlayStateNotifier extends Notifier<_DebugOverlayState> {
  @override
  _DebugOverlayState build() => const _DebugOverlayState();

  void updatePosition(Offset delta) {
    state = state.copyWith(
      position: Offset(
        state.position.dx + delta.dx,
        state.position.dy + delta.dy,
      ),
    );
  }

  void setPosition(Offset position) {
    state = state.copyWith(position: position);
  }

  void updateSize(Size delta) {
    const minWidth = 280.0;
    const minHeight = 300.0;
    const maxWidth = 600.0;
    const maxHeight = 800.0;

    final newWidth = (state.size.width + delta.width).clamp(minWidth, maxWidth);
    final newHeight = (state.size.height + delta.height).clamp(
      minHeight,
      maxHeight,
    );
    state = state.copyWith(size: Size(newWidth, newHeight));
  }

  void setCollapsed(bool value) {
    state = state.copyWith(isCollapsed: value);
  }
}

void showDebugOverlay() {
  if (_debugOverlayEntry != null) return;

  final state = _container.read(_debugOverlayStateProvider);
  _debugOverlayEntry = OverlayEntry(
    builder: (context) => _DraggableDebugPanel(
      initialPosition: state.position,
      initialSize: state.size,
      initialCollapsed: state.isCollapsed,
    ),
  );
  globalOverlay.currentState?.insert(_debugOverlayEntry!);
}

void hideDebugOverlay() {
  _debugOverlayEntry?.remove();
  _debugOverlayEntry = null;
}

void toggleDebugOverlay(WidgetRef ref) {
  if (!ref.read(developerModeProvider)) {
    Logger.root.info('[DeveloperMode] Blocked debug overlay toggle');
    return;
  }
  if (_debugOverlayEntry != null) {
    hideDebugOverlay();
  } else {
    showDebugOverlay();
  }
}

final ProviderContainer _container = ProviderContainer();

Future<void> _showSetTokenDialog(BuildContext context, WidgetRef ref) async {
  final TextEditingController controller = TextEditingController();
  final prefs = ref.read(sharedPreferencesProvider);

  return showDialog<void>(
    context: ref.read(routerProvider).navigatorKey.currentState!.context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('debugSetAccessToken'.tr()),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'debugSetTokenHint'.tr(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
          autofocus: true,
        ),
        actions: <Widget>[
          TextButton(
            child: Text('cancel'.tr()),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: Text('debugSetButton'.tr()),
            onPressed: () async {
              final token = controller.text.trim();
              if (token.isNotEmpty) {
                await setToken(prefs, token);
                ref.invalidate(tokenProvider);
                final navigatorContext = context;
                if (navigatorContext.mounted) {
                  Navigator.of(navigatorContext).pop();
                }
              }
            },
          ),
        ],
      );
    },
  );
}

Future<String?> _promptForRoomId(BuildContext context, String title) async {
  final TextEditingController controller = TextEditingController();

  return showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('debugRoomIdTitle'.tr(args: [title])),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'debugRoomIdHint'.tr(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
          autofocus: true,
        ),
        actions: <Widget>[
          TextButton(
            child: Text('cancel'.tr()),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: Text('start'.tr()),
            onPressed: () {
              final roomId = controller.text.trim();
              if (roomId.isNotEmpty) {
                Navigator.of(context).pop(roomId);
              }
            },
          ),
        ],
      );
    },
  );
}

void _startDebugProgressTask(WidgetRef ref) {
  final tasks = ref.read(tasksProvider.notifier);
  final taskId = tasks.addTask(
    title: 'debugTaskUploadTitle'.tr(),
    type: AppTaskType.driveUpload,
    status: AppTaskStatus.inProgress,
    metadata: {
      'fileSize': 16 * 1024 * 1024,
      'totalChunks': 8,
      'uploadedChunks': 0,
      'transmissionProgress': 0.0,
    },
  );

  Future<void>(() async {
    for (var i = 1; i <= 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      tasks.updateTask(
        taskId,
        status: AppTaskStatus.inProgress,
        progress: i / 5,
        statusMessage: 'debugTaskUploadProgress'.tr(args: ['${i * 20}']),
        metadata: {
          'fileSize': 16 * 1024 * 1024,
          'totalChunks': 8,
          'uploadedChunks': (i * 8 / 5).round(),
          'transmissionProgress': i / 5,
        },
      );
    }
    tasks.updateTask(
      taskId,
      status: AppTaskStatus.completed,
      progress: 1,
      statusMessage: 'debugTaskUploadComplete'.tr(),
      metadata: {
        'fileSize': 16 * 1024 * 1024,
        'totalChunks': 8,
        'uploadedChunks': 8,
        'transmissionProgress': 1.0,
      },
    );
  });
}

void _addDebugSuccessTask(WidgetRef ref) {
  final tasks = ref.read(tasksProvider.notifier);
  final taskId = tasks.addTask(
    title: 'debugTaskSuccessTitle'.tr(),
    type: AppTaskType.postPublish,
    status: AppTaskStatus.inProgress,
  );
  tasks.updateTask(
    taskId,
    status: AppTaskStatus.completed,
    progress: 1,
    statusMessage: 'debugTaskSuccessMessage'.tr(),
  );
}

void _addDebugFailedTask(WidgetRef ref) {
  final tasks = ref.read(tasksProvider.notifier);
  final taskId = tasks.addTask(
    title: 'debugTaskFailedTitle'.tr(),
    type: AppTaskType.driveDownload,
    status: AppTaskStatus.inProgress,
  );
  tasks.updateTask(
    taskId,
    status: AppTaskStatus.failed,
    progress: 0.62,
    statusMessage: 'debugTaskFailedMessage'.tr(),
    errorMessage: 'debugTaskFailedError'.tr(),
    metadata: {
      'totalBytes': 20 * 1024 * 1024,
      'downloadedBytes': (20 * 1024 * 1024 * 0.62).round(),
    },
  );
}

void _showCheckInDebugSheet(BuildContext context, {required bool autoDraw}) {
  showCheckInSheet(
    context,
    debugOptions: CheckInDebugOptions.simulated(autoDraw: autoDraw),
  );
}

class _DraggableDebugPanel extends ConsumerStatefulWidget {
  final Offset initialPosition;
  final Size initialSize;
  final bool initialCollapsed;

  const _DraggableDebugPanel({
    required this.initialPosition,
    required this.initialSize,
    required this.initialCollapsed,
  });

  @override
  ConsumerState<_DraggableDebugPanel> createState() =>
      _DraggableDebugPanelState();
}

class _DraggableDebugPanelState extends ConsumerState<_DraggableDebugPanel>
    with SingleTickerProviderStateMixin {
  late Offset _position;
  late Size _size;
  late bool _isCollapsed;
  late AnimationController _animController;
  late Animation<double> _expandAnim;

  @override
  void initState() {
    super.initState();
    _position = widget.initialPosition;
    _size = widget.initialSize;
    _isCollapsed = widget.initialCollapsed;
    _animController = AnimationController(
      duration: const Duration(milliseconds: 280),
      vsync: this,
      value: _isCollapsed ? 0.0 : 1.0,
    );
    _expandAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleCollapsed() {
    setState(() => _isCollapsed = !_isCollapsed);
    ref.read(_debugOverlayStateProvider.notifier).setCollapsed(_isCollapsed);
    if (_isCollapsed) {
      _animController.reverse();
    } else {
      _animController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    const collapsedWidth = 140.0;
    const collapsedHeight = 140.0;
    final currentWidth =
        collapsedWidth + (_size.width - collapsedWidth) * _expandAnim.value;
    final currentHeight =
        collapsedHeight + (_size.height - collapsedHeight) * _expandAnim.value;

    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onPanUpdate: (details) {
            final screenSize = MediaQuery.of(context).size;
            final overlayWidth = _isCollapsed ? collapsedWidth : _size.width;
            final overlayHeight = _isCollapsed ? collapsedHeight : _size.height;

            setState(() {
              _position = Offset(
                (_position.dx + details.delta.dx).clamp(
                  0,
                  screenSize.width - overlayWidth,
                ),
                (_position.dy + details.delta.dy).clamp(
                  0,
                  screenSize.height - overlayHeight,
                ),
              );
            });
            ref
                .read(_debugOverlayStateProvider.notifier)
                .updatePosition(details.delta);
          },
          child: AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: currentWidth,
              height: currentHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _buildPanelContainer(context),
                  ),
                  if (!_isCollapsed) ...[
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: _buildResizeHandle(theme),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanelContainer(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: _isCollapsed
            ? _buildCollapsedContent(context)
            : _buildExpandedContent(context),
      ),
    );
  }

  Widget _buildResizeHandle(ThemeData theme) {
    const minWidth = 280.0;
    const minHeight = 300.0;
    const maxWidth = 600.0;
    const maxHeight = 800.0;

    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          final newWidth = (_size.width + details.delta.dx).clamp(
            minWidth,
            maxWidth,
          );
          final newHeight = (_size.height + details.delta.dy).clamp(
            minHeight,
            maxHeight,
          );
          _size = Size(newWidth, newHeight);
        });
      },
      onPanEnd: (_) {
        ref
            .read(_debugOverlayStateProvider.notifier)
            .updateSize(Size(_size.width - 360, _size.height - 580));
      },
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(8),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Icon(
          Icons.drag_handle,
          size: 14,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),
        Container(height: 1, color: Theme.of(context).dividerColor),
        Expanded(child: _buildContent(context)),
      ],
    );
  }

  Widget _buildCollapsedContent(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: _toggleCollapsed,
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Symbols.bug_report,
                color: theme.colorScheme.onPrimary,
                size: 24,
              ),
            ),
            const Gap(6),
            Text(
              'debugTitle'.tr(),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Gap(4),
            Icon(
              Icons.expand_more,
              size: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.surfaceContainerHighest.withOpacity(0.7),
            theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
          ],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withOpacity(0.6),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Icon(Symbols.bug_report, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            'debugTitle'.tr(),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          _HeaderButton(
            icon: _isCollapsed ? Symbols.open_in_full : Symbols.minimize,
            tooltip: _isCollapsed ? 'expand'.tr() : 'debugMinimize'.tr(),
            onTap: _toggleCollapsed,
          ),
          const SizedBox(width: 2),
          _HeaderButton(
            icon: Symbols.close,
            tooltip: 'close'.tr(),
            onTap: () {
              hideDebugOverlay();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        if (!kIsWeb && !isWindowsPackagedBuild && kDistributionProductId.isNotEmpty)
          _DebugItem(
            icon: Symbols.update,
            title: 'debugForceUpdate'.tr(),
            onTap: () async {
              final svc = UpdateService(
                channel: ref.read(updateChannelProvider),
                productId: kDistributionProductId,
              );
              showLoadingModal(context);
              final release = await svc.fetchLatestRelease();
              if (!context.mounted) return;
              hideLoadingModal(context);
              if (release != null) {
                await svc.showUpdateSheet(
                  ref.read(routerProvider).navigatorKey.currentContext!,
                  release,
                );
              } else {
                showInfoAlert(
                  'debugUpdateUnavailableBody'.tr(),
                  'debugUpdateUnavailableTitle'.tr(),
                );
              }
            },
          ),
        _DebugItem(
          icon: Symbols.slideshow,
          title: 'debugShowOnboarding'.tr(),
          onTap: () async {
            await showAppOnboardingSheet(
              ref.read(routerProvider).navigatorKey.currentContext!,
              suggestAuth: true,
            );
          },
        ),
        _DebugItem(
          icon: Symbols.splitscreen,
          title: 'debugForceShowSplash'.tr(),
          onTap: () {
            ref.read(forcedStartupSplashProvider.notifier).setVisible(true);
          },
        ),
        _DebugItem(
          icon: Symbols.visibility_off,
          title: 'debugHideSplash'.tr(),
          onTap: () {
            ref.read(forcedStartupSplashProvider.notifier).setVisible(false);
          },
        ),
        _DebugItem(
          icon: Symbols.check_circle,
          title: 'debugShowSplashAfterDone'.tr(),
          onTap: () {
            ref
                .read(forcedStartupSplashProvider.notifier)
                .setVisible(true, afterDone: true);
          },
        ),
        _Divider(),
        _DebugItem(
          icon: Symbols.wifi,
          title: 'debugConnectionStatus'.tr(),
          onTap: () {
            showModalBottomSheet(
              context: ref.read(routerProvider).navigatorKey.currentContext!,
              isScrollControlled: true,
              builder: (context) => NetworkStatusSheet(),
            );
          },
        ),
        _DebugItem(
          icon: Symbols.terminal,
          title: 'debugLogViewer'.tr(),
          onTap: () {
            toggleLogOverlay();
          },
        ),
        _Divider(),
        _DebugItem(
          icon: Symbols.error,
          title: 'debugTestErrorAlert'.tr(),
          onTap: () {
            showErrorAlert(
              'debugTestErrorBody'.tr(),
            );
          },
        ),
        _DebugItem(
          icon: Symbols.info,
          title: 'debugTestInfoAlert'.tr(),
          onTap: () {
            showInfoAlert(
              'debugTestInfoBody'.tr(),
              'debugTestAlertTitle'.tr(),
            );
          },
        ),
        _DebugItem(
          icon: Symbols.chat_bubble,
          title: 'debugTestSnackbar'.tr(),
          onTap: () {
            showSnackBar('debugTestSnackbarBody'.tr());
          },
        ),
        _DebugItem(
          icon: Symbols.notifications,
          title: 'debugTestNotificationOverlay'.tr(),
          onTap: () {
            final notification = SnNotification(
              createdAt: DateTime.now(),
              id: 'local_${DateTime.now().millisecondsSinceEpoch}',
              topic: 'local',
              title: 'debugTestNotificationTitle'.tr(),
              subtitle: '',
              body: 'debugTestNotificationBody'.tr(),
              meta: const {},
              viewedAt: null,
              accountId: 'local',
            );
            ref.read(notificationStateProvider.notifier).add(notification);
          },
        ),
        if (!kIsWeb)
          _DebugItem(
            icon: Symbols.notifications_active,
            title: 'debugTestLocalNotification'.tr(),
            onTap: () {
              local_notify.showDebugLocalNotification(ref);
            },
          ),
        _DebugItem(
          icon: Symbols.progress_activity,
          title: 'debugTestTaskProgress'.tr(),
          onTap: () {
            _startDebugProgressTask(ref);
          },
        ),
        _DebugItem(
          icon: Symbols.check_circle,
          title: 'debugTestTaskSuccess'.tr(),
          onTap: () {
            _addDebugSuccessTask(ref);
          },
        ),
        _DebugItem(
          icon: Symbols.error,
          title: 'debugTestTaskFailure'.tr(),
          onTap: () {
            _addDebugFailedTask(ref);
          },
        ),
        _Divider(),
        _DebugItem(
          icon: Symbols.person_add,
          title: 'debugTestFriendOnline'.tr(),
          onTap: () {
            final event = FriendStatusChangeEvent(
              account: _createTestAccount(
                id: 'test-friend-1',
                name: 'alice',
                nick: 'Alice',
              ),
              status: SnAccountStatus(
                id: 'status-1',
                attitude: 2,
                isOnline: true,
                isCustomized: false,
                type: 0,
                label: '',
                symbol: null,
                meta: null,
                clearedAt: null,
                appIdentifier: null,
                isAutomated: false,
                accountId: 'test-friend-1',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
                deletedAt: null,
              ),
              changeType: FriendStatusChangeType.online,
            );
            ref.read(notificationStateProvider.notifier).addFriendStatus(event);
          },
        ),
        _DebugItem(
          icon: Symbols.person_remove,
          title: 'debugTestFriendOffline'.tr(),
          onTap: () {
            final event = FriendStatusChangeEvent(
              account: _createTestAccount(
                id: 'test-friend-2',
                name: 'bob',
                nick: 'Bob',
              ),
              changeType: FriendStatusChangeType.offline,
            );
            ref.read(notificationStateProvider.notifier).addFriendStatus(event);
          },
        ),
        _DebugItem(
          icon: Symbols.sports_esports,
          title: 'debugTestFriendGaming'.tr(),
          onTap: () {
            final event = FriendStatusChangeEvent(
              account: _createTestAccount(
                id: 'test-friend-3',
                name: 'carol',
                nick: 'Carol',
              ),
              activities: [
                SnPresenceActivity(
                  id: 'activity-1',
                  type: 'gaming',
                  manualId: 'steam',
                  title: 'Dyson Sphere Program',
                  subtitle: 'Playing Dyson Sphere Program',
                  caption: null,
                  titleUrl: null,
                  subtitleUrl: null,
                  smallImage: null,
                  largeImage: null,
                  meta: null,
                  leaseMinutes: 5,
                  leaseExpiresAt: DateTime.now().add(Duration(hours: 1)),
                  accountId: 'test-friend-3',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                  deletedAt: null,
                ),
              ],
              changeType: FriendStatusChangeType.activityStarted,
            );
            ref.read(notificationStateProvider.notifier).addFriendStatus(event);
          },
        ),
        _DebugItem(
          icon: Symbols.music_note,
          title: 'debugTestFriendMusic'.tr(),
          onTap: () {
            final event = FriendStatusChangeEvent(
              account: _createTestAccount(
                id: 'test-friend-4',
                name: 'david',
                nick: 'David',
              ),
              activities: [
                SnPresenceActivity(
                  id: 'activity-2',
                  type: 'music',
                  manualId: 'spotify',
                  title: 'Blinding Lights',
                  subtitle: 'The Weeknd - Blinding Lights',
                  caption: null,
                  titleUrl: null,
                  subtitleUrl: null,
                  smallImage: null,
                  largeImage: null,
                  meta: {'progress_ms': 120000, 'track_duration_ms': 200000},
                  leaseMinutes: 5,
                  leaseExpiresAt: DateTime.now().add(Duration(hours: 1)),
                  accountId: 'test-friend-4',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                  deletedAt: null,
                ),
              ],
              changeType: FriendStatusChangeType.activityStarted,
            );
            ref.read(notificationStateProvider.notifier).addFriendStatus(event);
          },
        ),
        _DebugItem(
          icon: Symbols.do_not_disturb_on,
          title: 'debugTestFriendBusy'.tr(),
          onTap: () {
            final event = FriendStatusChangeEvent(
              account: _createTestAccount(
                id: 'test-friend-5',
                name: 'eve',
                nick: 'Eve',
              ),
              status: SnAccountStatus(
                id: 'status-2',
                attitude: 2,
                isOnline: true,
                isCustomized: true,
                type: 1,
                label: 'debugFriendBusyLabel'.tr(),
                symbol: 'calendar',
                meta: null,
                clearedAt: null,
                appIdentifier: null,
                isAutomated: false,
                accountId: 'test-friend-5',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
                deletedAt: null,
              ),
              changeType: FriendStatusChangeType.busy,
            );
            ref.read(notificationStateProvider.notifier).addFriendStatus(event);
          },
        ),
        _DebugItem(
          icon: Symbols.military_tech,
          title: 'debugTestAchievement'.tr(),
          onTap: () {
            final notifier = ref.read(progressionWebSocketProvider.notifier);
            notifier.testShowCompletion(
              kind: 'achievement',
              title: 'debugAchievementTitle'.tr(),
              reward: const SnProgressRewardDefinition(
                experience: 100,
                sourcePoints: 50,
              ),
            );
          },
        ),
        _DebugItem(
          icon: Symbols.assignment,
          title: 'debugTestQuest'.tr(),
          onTap: () {
            final notifier = ref.read(progressionWebSocketProvider.notifier);
            notifier.testShowCompletion(
              kind: 'quest',
              title: 'debugQuestTitle'.tr(),
              reward: const SnProgressRewardDefinition(experience: 50),
            );
          },
        ),
        _DebugItem(
          icon: Symbols.temple_buddhist,
          title: 'debugTestCheckInAuto'.tr(),
          onTap: () => _showCheckInDebugSheet(
            ref.read(routerProvider).navigatorKey.currentContext!,
            autoDraw: true,
          ),
        ),
        _DebugItem(
          icon: Symbols.local_fire_department,
          title: 'debugTestCheckInManual'.tr(),
          onTap: () => _showCheckInDebugSheet(
            ref.read(routerProvider).navigatorKey.currentContext!,
            autoDraw: false,
          ),
        ),
        _DebugItem(
          icon: Symbols.lock,
          title: 'debugTestKeyPackageDepleted'.tr(),
          onTap: () {
            final notifier = ref.read(mlsStatePopupProvider.notifier);
            notifier.testShowRefill(
              mlsDeviceId: 'test-device-123',
              deviceLabel: 'debugTestIphone'.tr(),
              currentCount: 1,
            );
          },
        ),
        _DebugItem(
          icon: Symbols.login,
          title: 'debugTestExternalJoin'.tr(),
          onTap: () {
            final notifier = ref.read(mlsStatePopupProvider.notifier);
            notifier.testShowExternalJoin(deviceLabel: 'debugTestIphone'.tr());
          },
        ),
        _DebugItem(
          icon: Symbols.sync,
          title: 'debugTestEpochRecovery'.tr(),
          onTap: () {
            final notifier = ref.read(mlsStatePopupProvider.notifier);
            notifier.testShowRecoveringEpoch(deviceLabel: 'debugTestIphone'.tr());
          },
        ),
        _Divider(),
        _DebugItem(
          icon: Symbols.copy_all,
          title: 'debugCopyAccessToken'.tr(),
          onTap: () async {
            final token = ref.read(tokenProvider)?.token;
            if (token == null) return;
            Clipboard.setData(ClipboardData(text: token));
          },
        ),
        _DebugItem(
          icon: Symbols.edit,
          title: 'debugSetAccessToken'.tr(),
          onTap: () async {
            await _showSetTokenDialog(context, ref);
          },
        ),
        _DebugItem(
          icon: Symbols.refresh,
          title: 'debugForceRefreshToken'.tr(),
          onTap: () async {
            try {
              await forceRefreshToken(
                prefs: ref.read(sharedPreferencesProvider),
                serverUrl: ref.read(serverUrlProvider),
              );
              if (!context.mounted) return;
              showSnackBar('debugTokenRefreshed'.tr());
            } on RefreshTokenExpiredException catch (e) {
              showErrorAlert(e.message);
            } catch (e) {
              if (!context.mounted) return;
              showErrorAlert(e);
            }
          },
        ),
        _Divider(),
        _DebugItem(
          icon: Symbols.delete,
          title: 'debugResetDatabase'.tr(),
          onTap: () async {
            resetDatabase(ref);
          },
        ),
        _DebugItem(
          icon: Symbols.security,
          title: 'debugMlsDiagnostics'.tr(),
          onTap: () async {
            try {
              showLoadingModal(context);

              final mlsClient = ref.read(mlsClientProvider);
              final mlsService = MlsEngineService.getInstance();
              final engine = await mlsService;

              final deviceId = await mlsClient.getDeviceId();
              final signerPub = await mlsClient.identityManager
                  .getSignerPublicKey();
              final kpCount = await mlsClient.identityManager
                  .getKeyPackageUploadCount();
              final accountId = await mlsClient.identityManager
                  .getCurrentAccountId();

              final info = StringBuffer();
              info.writeln('debugMlsDiagnostics'.tr());
              info.writeln('─' * 30);
              info.writeln('debugMlsEngineInitialized'.tr(args: [engine.isInitialized.toString()]));
              info.writeln('debugMlsDeviceId'.tr(args: [deviceId ?? 'null']));
              info.writeln('debugMlsAccountId'.tr(args: [accountId ?? 'null']));
              final signerPubStr = base64Encode(signerPub);
              info.writeln(
                'debugMlsSignerKey'.tr(args: [signerPubStr.length > 20 ? '${signerPubStr.substring(0, 20)}...' : signerPubStr]),
              );
              info.writeln('debugMlsLocalKeyPackages'.tr(args: ['$kpCount']));

              if (accountId != null) {
                final serverKps = await mlsClient.identityManager
                    .getDeviceKeyPackages(accountId);
                info.writeln('debugMlsServerKeyPackages'.tr(args: ['${serverKps.length}']));
                for (final kp in serverKps) {
                  info.writeln(
                    'debugMlsDeviceLine'.tr(args: ['${kp['device_id']}', kp['key_package'] != null ? 'yes'.tr() : 'no'.tr()]),
                  );
                }
              }

              if (!context.mounted) return;
              hideLoadingModal(context);
              showInfoAlert(info.toString(), 'debugMlsDiagnostics'.tr());
            } catch (e) {
              if (!context.mounted) return;
              hideLoadingModal(context);
              showErrorAlert(e);
            }
          },
        ),
        _DebugItem(
          icon: Icons.delete_outline,
          title: 'debugClearMlsStorage'.tr(),
          onTap: () async {
            final confirmed = await showConfirmAlert(
              'debugMlsStorageClearBody'.tr(),
              'debugMlsStorageClearedTitle'.tr(),
              isDanger: true,
            );
            if (confirmed == true) {
              final storage = MlsStorage();
              await storage.clearAll();
              MlsEngineService.resetInstance();
              showInfoAlert(
                'debugMlsStorageCleared'.tr(),
                'done'.tr(),
              );
            }
          },
        ),
        _DebugItem(
          icon: Symbols.mail,
          title: 'debugFetchPendingEnvelopes'.tr(),
          onTap: () async {
            try {
              final mlsClient = ref.read(mlsClientProvider);
              await mlsClient.fetchAndProcessPendingEnvelopes();
              if (!context.mounted) return;
              showSnackBar('debugEnvelopesProcessed'.tr());
            } catch (e) {
              if (!context.mounted) return;
              showErrorAlert(e);
            }
          },
        ),
        if (!kIsWeb && Platform.isIOS) ...[
          _Divider(),
          _DebugItem(
            icon: Symbols.call,
            title: 'debugCallKitIncoming'.tr(),
            onTap: () async {
              try {
                final roomId = await _promptForRoomId(context, 'debugCallIncomingTitle'.tr());
                if (roomId == null) return;
                await ref
                    .read(nativeCallBridgeProvider.notifier)
                    .showIncomingCall(roomId: roomId, callerName: 'debugTestUser'.tr());
                if (!context.mounted) return;
                showSnackBar('debugCallIncomingTriggered'.tr(args: [roomId]));
              } catch (e) {
                if (!context.mounted) return;
                showErrorAlert(e);
              }
            },
          ),
          _DebugItem(
            icon: Symbols.call_end,
            title: 'debugCallKitOutgoing'.tr(),
            onTap: () async {
              try {
                final roomId = await _promptForRoomId(context, 'debugCallOutgoingTitle'.tr());
                if (roomId == null) return;
                await ref
                    .read(nativeCallBridgeProvider.notifier)
                    .startOutgoingCall(
                      roomId: roomId,
                      callerName: 'debugDebugCall'.tr(),
                    );
                if (!context.mounted) return;
                showSnackBar('debugCallOutgoingTriggered'.tr(args: [roomId]));
              } catch (e) {
                if (!context.mounted) return;
                showErrorAlert(e);
              }
            },
          ),
          _DebugItem(
            icon: Symbols.copy_all,
            title: 'debugCallKitCopyToken'.tr(),
            onTap: () async {
              try {
                final token =
                    await FlutterCallkitIncoming.getDevicePushTokenVoIP();
                if (token != null) {
                  await Clipboard.setData(ClipboardData(text: token));
                  if (!context.mounted) return;
                  showSnackBar('debugVoipCopied'.tr());
                } else {
                  if (!context.mounted) return;
                  showSnackBar('debugVoipUnavailable'.tr());
                }
              } catch (e) {
                if (!context.mounted) return;
                showErrorAlert(e);
              }
            },
          ),
        ],
        const Gap(8),
      ],
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final dynamic icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _DebugItem extends StatelessWidget {
  final dynamic icon;
  final String title;
  final VoidCallback onTap;

  const _DebugItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Icon(
                Symbols.chevron_right,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 4);
  }
}

class DebugSheet extends HookConsumerWidget {
  const DebugSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canForceUpdate =
        !kIsWeb && !isWindowsPackagedBuild && kDistributionProductId.isNotEmpty;
    return SheetScaffold(
      titleText: 'debugTitle'.tr(),
      heightFactor: 0.6,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Gap(4),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.progress_activity),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestTaskProgress'.tr()),
              onTap: () {
                _startDebugProgressTask(ref);
                Navigator.pop(context);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.check_circle),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestTaskSuccess'.tr()),
              onTap: () {
                _addDebugSuccessTask(ref);
                Navigator.pop(context);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.error),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestTaskFailure'.tr()),
              onTap: () {
                _addDebugFailedTask(ref);
                Navigator.pop(context);
              },
            ),
            const Divider(height: 8),
            if (canForceUpdate)
              ListTile(
                minTileHeight: 48,
                leading: const Icon(Symbols.update),
                trailing: const Icon(Symbols.chevron_right),
                title: Text('debugForceUpdate'.tr()),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                onTap: () async {
                  final svc = UpdateService(
                    channel: ref.read(updateChannelProvider),
                    productId: kDistributionProductId,
                  );
                  showLoadingModal(context);
                  final release = await svc.fetchLatestRelease();
                  if (!context.mounted) return;
                  hideLoadingModal(context);
                  if (release != null) {
                    await svc.showUpdateSheet(context, release);
                  } else {
                    showInfoAlert(
                      'debugUpdateUnavailableBody'.tr(),
                      'debugUpdateUnavailableTitle'.tr(),
                    );
                  }
                },
              ),
            const Divider(height: 8),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.slideshow),
              trailing: const Icon(Symbols.chevron_right),
              title: Text('debugShowOnboarding'.tr()),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: () async {
                await showAppOnboardingSheet(
                  ref.read(routerProvider).navigatorKey.currentContext!,
                  suggestAuth: true,
                );
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.splitscreen),
              trailing: const Icon(Symbols.chevron_right),
              title: Text('debugForceShowSplash'.tr()),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: () {
                ref.read(forcedStartupSplashProvider.notifier).setVisible(true);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.visibility_off),
              trailing: const Icon(Symbols.chevron_right),
              title: Text('debugHideSplash'.tr()),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: () {
                ref
                    .read(forcedStartupSplashProvider.notifier)
                    .setVisible(false);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.check_circle),
              trailing: const Icon(Symbols.chevron_right),
              title: Text('debugShowSplashAfterDone'.tr()),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: () {
                ref
                    .read(forcedStartupSplashProvider.notifier)
                    .setVisible(true, afterDone: true);
              },
            ),
            const Divider(height: 8),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.wifi),
              trailing: const Icon(Symbols.chevron_right),
              title: Text('debugConnectionStatus'.tr()),
              contentPadding: EdgeInsets.symmetric(horizontal: 24),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) => NetworkStatusSheet(),
                );
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.terminal),
              trailing: const Icon(Symbols.chevron_right),
              title: Text('debugLogViewer'.tr()),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              onTap: () {
                toggleLogOverlay();
              },
            ),
            const Divider(height: 8),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.error),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestErrorAlert'.tr()),
              onTap: () {
                showErrorAlert(_testApiError());
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.info),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestInfoAlert'.tr()),
              onTap: () {
                showInfoAlert(
                  'debugTestInfoBody'.tr(),
                  'debugTestAlertTitle'.tr(),
                );
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.chat_bubble),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestSnackbar'.tr()),
              onTap: () {
                showSnackBar('debugTestSnackbarBody'.tr());
                Navigator.pop(context);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.notifications),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestNotificationOverlay'.tr()),
              onTap: () {
                final notification = SnNotification(
                  createdAt: DateTime.now(),
                  id: 'local_${DateTime.now().millisecondsSinceEpoch}',
                  topic: 'local',
                  title: 'debugTestNotificationTitle'.tr(),
                  subtitle: '',
                  body: 'debugTestNotificationBody'.tr(),
                  meta: const {},
                  viewedAt: null,
                  accountId: 'local',
                );
                ref.read(notificationStateProvider.notifier).add(notification);
                Navigator.pop(context);
              },
            ),
            if (!kIsWeb)
              ListTile(
                minTileHeight: 48,
                leading: const Icon(Symbols.notifications_active),
                trailing: const Icon(Symbols.chevron_right),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text('debugTestLocalNotification'.tr()),
                onTap: () {
                  local_notify.showDebugLocalNotification(ref);
                  Navigator.pop(context);
                },
              ),
            const Divider(height: 8),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.person_add),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestFriendOnline'.tr()),
              onTap: () {
                final event = FriendStatusChangeEvent(
                  account: _createTestAccount(
                    id: 'test-friend-1',
                    name: 'alice',
                    nick: 'Alice',
                  ),
                  status: SnAccountStatus(
                    id: 'status-1',
                    attitude: 2,
                    isOnline: true,
                    isCustomized: false,
                    type: 0,
                    label: '',
                    symbol: null,
                    meta: null,
                    clearedAt: null,
                    appIdentifier: null,
                    isAutomated: false,
                    accountId: 'test-friend-1',
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    deletedAt: null,
                  ),
                  changeType: FriendStatusChangeType.online,
                );
                ref
                    .read(notificationStateProvider.notifier)
                    .addFriendStatus(event);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.person_remove),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestFriendOffline'.tr()),
              onTap: () {
                final event = FriendStatusChangeEvent(
                  account: _createTestAccount(
                    id: 'test-friend-2',
                    name: 'bob',
                    nick: 'Bob',
                  ),
                  changeType: FriendStatusChangeType.offline,
                );
                ref
                    .read(notificationStateProvider.notifier)
                    .addFriendStatus(event);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.sports_esports),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestFriendGaming'.tr()),
              onTap: () {
                final event = FriendStatusChangeEvent(
                  account: _createTestAccount(
                    id: 'test-friend-3',
                    name: 'carol',
                    nick: 'Carol',
                  ),
                  activities: [
                    SnPresenceActivity(
                      id: 'activity-1',
                      type: 'gaming',
                      manualId: 'steam',
                      title: 'Dyson Sphere Program',
                      subtitle: 'Playing Dyson Sphere Program',
                      caption: null,
                      titleUrl: null,
                      subtitleUrl: null,
                      smallImage: null,
                      largeImage: null,
                      meta: null,
                      leaseMinutes: 5,
                      leaseExpiresAt: DateTime.now().add(Duration(hours: 1)),
                      accountId: 'test-friend-3',
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      deletedAt: null,
                    ),
                  ],
                  changeType: FriendStatusChangeType.activityStarted,
                );
                ref
                    .read(notificationStateProvider.notifier)
                    .addFriendStatus(event);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.music_note),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestFriendMusic'.tr()),
              onTap: () {
                final event = FriendStatusChangeEvent(
                  account: _createTestAccount(
                    id: 'test-friend-4',
                    name: 'david',
                    nick: 'David',
                  ),
                  activities: [
                    SnPresenceActivity(
                      id: 'activity-2',
                      type: 'music',
                      manualId: 'spotify',
                      title: 'Blinding Lights',
                      subtitle: 'The Weeknd - Blinding Lights',
                      caption: null,
                      titleUrl: null,
                      subtitleUrl: null,
                      smallImage: null,
                      largeImage: null,
                      meta: {
                        'progress_ms': 120000,
                        'track_duration_ms': 200000,
                      },
                      leaseMinutes: 5,
                      leaseExpiresAt: DateTime.now().add(Duration(hours: 1)),
                      accountId: 'test-friend-4',
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      deletedAt: null,
                    ),
                  ],
                  changeType: FriendStatusChangeType.activityStarted,
                );
                ref
                    .read(notificationStateProvider.notifier)
                    .addFriendStatus(event);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.do_not_disturb_on),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestFriendBusy'.tr()),
              onTap: () {
                final event = FriendStatusChangeEvent(
                  account: _createTestAccount(
                    id: 'test-friend-5',
                    name: 'eve',
                    nick: 'Eve',
                  ),
                  status: SnAccountStatus(
                    id: 'status-2',
                    attitude: 2,
                    isOnline: true,
                    isCustomized: true,
                    type: 1,
                    label: 'debugFriendBusyLabel'.tr(),
                    symbol: 'calendar',
                    meta: null,
                    clearedAt: null,
                    appIdentifier: null,
                    isAutomated: false,
                    accountId: 'test-friend-5',
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    deletedAt: null,
                  ),
                  changeType: FriendStatusChangeType.busy,
                );
                ref
                    .read(notificationStateProvider.notifier)
                    .addFriendStatus(event);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.military_tech),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestAchievement'.tr()),
              onTap: () {
                final notifier = ref.read(
                  progressionWebSocketProvider.notifier,
                );
                notifier.testShowCompletion(
                  kind: 'achievement',
                  title: 'debugAchievementTitle'.tr(),
                  reward: const SnProgressRewardDefinition(
                    experience: 100,
                    sourcePoints: 50,
                  ),
                );
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.assignment),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestQuest'.tr()),
              onTap: () {
                final notifier = ref.read(
                  progressionWebSocketProvider.notifier,
                );
                notifier.testShowCompletion(
                  kind: 'quest',
                  title: 'debugQuestTitle'.tr(),
                  reward: const SnProgressRewardDefinition(experience: 50),
                );
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.temple_buddhist),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestCheckInAuto'.tr()),
              onTap: () => _showCheckInDebugSheet(context, autoDraw: true),
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.local_fire_department),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestCheckInManual'.tr()),
              onTap: () => _showCheckInDebugSheet(context, autoDraw: false),
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.lock),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestKeyPackageDepleted'.tr()),
              onTap: () {
                final notifier = ref.read(mlsStatePopupProvider.notifier);
                notifier.testShowRefill(
                  mlsDeviceId: 'test-device-123',
                  deviceLabel: 'debugTestIphone'.tr(),
                  currentCount: 1,
                );
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.login),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestExternalJoin'.tr()),
              onTap: () {
                final notifier = ref.read(mlsStatePopupProvider.notifier);
                notifier.testShowExternalJoin(deviceLabel: 'debugTestIphone'.tr());
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.sync),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugTestEpochRecovery'.tr()),
              onTap: () {
                final notifier = ref.read(mlsStatePopupProvider.notifier);
                notifier.testShowRecoveringEpoch(deviceLabel: 'debugTestIphone'.tr());
              },
            ),
            const Divider(height: 8),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.copy_all),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugCopyAccessToken'.tr()),
              onTap: () async {
                final token = ref.read(tokenProvider)?.token;
                if (token == null) return;
                Clipboard.setData(ClipboardData(text: token));
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.edit),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugSetAccessToken'.tr()),
              onTap: () async {
                await _showSetTokenDialog(context, ref);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.refresh),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugForceRefreshToken'.tr()),
              onTap: () async {
                try {
                  await forceRefreshToken(
                    prefs: ref.read(sharedPreferencesProvider),
                    serverUrl: ref.read(serverUrlProvider),
                  );
                  if (!context.mounted) return;
                  showSnackBar('debugTokenRefreshed'.tr());
                } on RefreshTokenExpiredException catch (e) {
                  showErrorAlert(e.message);
                } catch (e) {
                  if (!context.mounted) return;
                  showErrorAlert(e);
                }
              },
            ),
            const Divider(height: 8),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.delete),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugResetDatabase'.tr()),
              onTap: () async {
                resetDatabase(ref);
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.info),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugMlsDiagnostics'.tr()),
              onTap: () async {
                try {
                  showLoadingModal(context);

                  final mlsClient = ref.read(mlsClientProvider);
                  final mlsService = MlsEngineService.getInstance();
                  final engine = await mlsService;

                  final deviceId = await mlsClient.getDeviceId();
                  final signerPub = await mlsClient.identityManager
                      .getSignerPublicKey();
                  final kpCount = await mlsClient.identityManager
                      .getKeyPackageUploadCount();
                  final accountId = await mlsClient.identityManager
                      .getCurrentAccountId();

                  final info = StringBuffer();
                  info.writeln('debugMlsDiagnostics'.tr());
                  info.writeln('─' * 30);
                  info.writeln('debugMlsEngineInitialized'.tr(args: [engine.isInitialized.toString()]));
                  info.writeln('debugMlsDeviceId'.tr(args: [deviceId ?? 'null']));
                  info.writeln('debugMlsAccountId'.tr(args: [accountId ?? 'null']));
                  final signerPubStr = base64Encode(signerPub);
                  info.writeln(
                    'debugMlsSignerKey'.tr(args: [signerPubStr.length > 20 ? '${signerPubStr.substring(0, 20)}...' : signerPubStr]),
                  );
                  info.writeln('debugMlsLocalKeyPackages'.tr(args: ['$kpCount']));

                  if (accountId != null) {
                    final serverKps = await mlsClient.identityManager
                        .getDeviceKeyPackages(accountId);
                    info.writeln('debugMlsServerKeyPackages'.tr(args: ['${serverKps.length}']));
                    for (final kp in serverKps) {
                      info.writeln(
                        'debugMlsDeviceLine'.tr(args: ['${kp['device_id']}', kp['key_package'] != null ? 'yes'.tr() : 'no'.tr()]),
                      );
                    }
                  }

                  if (!context.mounted) return;
                  hideLoadingModal(context);
                  showInfoAlert(info.toString(), 'debugMlsDiagnostics'.tr());
                } catch (e) {
                  if (!context.mounted) return;
                  hideLoadingModal(context);
                  showErrorAlert(e);
                }
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.security),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugClearMlsStorage'.tr()),
              onTap: () async {
                final confirmed = await showConfirmAlert(
                  'debugMlsStorageClearBody'.tr(),
                  'debugMlsStorageClearedTitle'.tr(),
                  isDanger: true,
                );
                if (confirmed == true) {
                  final mlsClient = ref.read(mlsClientProvider);
                  final accountId = await mlsClient.identityManager
                      .getCurrentAccountId();
                  final deviceId = await mlsClient.getDeviceId();

                  final storage = MlsStorage();
                  await storage.clearAll();
                  MlsEngineService.resetInstance();

                  if (deviceId != null) {
                    await storage.setDeviceId(deviceId);
                  }
                  if (accountId != null) {
                    await storage.setAccountId(accountId);
                  }

                  showInfoAlert(
                    'debugMlsStorageClearedPreserved'.tr(),
                    'done'.tr(),
                  );
                }
              },
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Symbols.mail),
              trailing: const Icon(Symbols.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text('debugFetchPendingEnvelopes'.tr()),
              onTap: () async {
                try {
                  final mlsClient = ref.read(mlsClientProvider);
                  await mlsClient.fetchAndProcessPendingEnvelopes();
                  if (!context.mounted) return;
                  showSnackBar('debugEnvelopesProcessed'.tr());
                } catch (e) {
                  if (!context.mounted) return;
                  showErrorAlert(e);
                }
              },
            ),
            const Divider(height: 8),
            if (!kIsWeb && Platform.isIOS) ...[
              ListTile(
                minTileHeight: 48,
                leading: const Icon(Symbols.call),
                trailing: const Icon(Symbols.chevron_right),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text('debugCallKitIncoming'.tr()),
                onTap: () async {
                  try {
                    final roomId = await _promptForRoomId(
                      context,
                      'debugCallIncomingTitle'.tr(),
                    );
                    if (roomId == null) return;
                    await ref
                        .read(nativeCallBridgeProvider.notifier)
                        .showIncomingCall(
                          roomId: roomId,
                          callerName: 'debugTestUser'.tr(),
                        );
                    if (!context.mounted) return;
                    showSnackBar(
                      'debugCallIncomingTriggered'.tr(args: [roomId]),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    showErrorAlert(e);
                  }
                },
              ),
              ListTile(
                minTileHeight: 48,
                leading: const Icon(Symbols.call_end),
                trailing: const Icon(Symbols.chevron_right),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text('debugCallKitOutgoing'.tr()),
                onTap: () async {
                  try {
                    final roomId = await _promptForRoomId(
                      context,
                      'debugCallOutgoingTitle'.tr(),
                    );
                    if (roomId == null) return;
                    await ref
                        .read(nativeCallBridgeProvider.notifier)
                        .startOutgoingCall(
                          roomId: roomId,
                          callerName: 'debugDebugCall'.tr(),
                        );
                    if (!context.mounted) return;
                    showSnackBar(
                      'debugCallOutgoingTriggered'.tr(args: [roomId]),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    showErrorAlert(e);
                  }
                },
              ),
              ListTile(
                minTileHeight: 48,
                leading: const Icon(Symbols.copy_all),
                trailing: const Icon(Symbols.chevron_right),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text('debugCallKitCopyToken'.tr()),
                onTap: () async {
                  try {
                    final token =
                        await FlutterCallkitIncoming.getDevicePushTokenVoIP();
                    if (token != null) {
                      await Clipboard.setData(ClipboardData(text: token));
                      if (!context.mounted) return;
                      showSnackBar('debugVoipCopied'.tr());
                    } else {
                      if (!context.mounted) return;
                      showSnackBar('debugVoipUnavailable'.tr());
                    }
                  } catch (e) {
                    if (!context.mounted) return;
                    showErrorAlert(e);
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
