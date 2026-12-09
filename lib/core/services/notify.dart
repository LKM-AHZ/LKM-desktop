import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:island/core/config.dart';
import 'package:island/core/api/api_client.dart';
import 'package:island/core/api/api_providers.dart';
import 'package:island/core/notification.dart';
import 'package:solar_network_sdk/solar_network_sdk.dart';
import 'notify.huawei.dart' as huawei_notify;

// Conditional imports based on platform
import 'notify.windows.dart' as windows_notify;
import 'notify.universal.dart' as universal_notify;
import 'push_provider.dart';

// Platform-specific delegation
Future<void> initializeLocalNotifications(WidgetRef ref) async {
  if (kIsWeb) {
    // No local notifications on web
    return;
  }
  if (Platform.isWindows) {
    return windows_notify.initializeLocalNotifications(ref);
  } else {
    return universal_notify.initializeLocalNotifications(ref);
  }
}

StreamSubscription? setupNotificationListener(
  BuildContext context,
  WidgetRef ref,
) {
  if (kIsWeb) {
    // No notification listener on web
    return null;
  }
  if (Platform.isWindows) {
    return windows_notify.setupNotificationListener(context, ref);
  } else {
    return universal_notify.setupNotificationListener(context, ref);
  }
}

/// Routes one incoming notification to the platform bridge. Web has no
/// system-notification channel, so it only shows the in-app toast.
Future<void> handleIncomingNotification(
  BuildContext context,
  WidgetRef ref,
  SnNotification notification,
) {
  if (kIsWeb) {
    ref.read(notificationStateProvider.notifier).add(notification);
    return Future.value();
  }
  if (Platform.isWindows) {
    return windows_notify.handleIncomingNotification(context, ref, notification);
  }
  return universal_notify.handleIncomingNotification(context, ref, notification);
}

/// Show a local notification (fixed id = 0, replacing previous).
/// Main isolate only (plugin initialised by [initializeLocalNotifications]).
Future<void> showLocalNotificationFromFcm({
  required String title,
  String? body,
  String? payload,
}) async {
  if (kIsWeb || Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    return;
  }
  return universal_notify.showLocalNotificationFromFcm(
    title: title,
    body: body,
    payload: payload,
  );
}

/// Background-isolate variant.  Creates a fresh plugin instance per call.
Future<void> showBackgroundNotificationFromFcm({
  required String title,
  String? body,
  String? payload,
}) async {
  if (kIsWeb || Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    return;
  }
  await universal_notify.ensureFcmNotificationPlugin(
    title: title,
    body: body,
    payload: payload,
  );
}

Future<void> showDebugLocalNotification(WidgetRef ref) async {
  if (kIsWeb) {
    return;
  }
  if (Platform.isWindows) {
    return windows_notify.showDebugLocalNotification(ref);
  } else {
    return universal_notify.showDebugLocalNotification(ref);
  }
}

/// Unregisters this device's push token before signing out.
///
/// Must run while [apiClient] still carries the bearer session; failures are
/// swallowed because local sign-out must not depend on the network.
Future<void> unsubscribePushNotification(ApiClient apiClient) async {
  if (kIsWeb) return;
  try {
    if (Platform.operatingSystem == 'ohos') {
      return await huawei_notify.unsubscribePushNotification(apiClient);
    }
    if (Platform.isWindows) {
      return await windows_notify.unsubscribePushNotification(apiClient.dio);
    }
    return await universal_notify.unsubscribePushNotification(apiClient.dio);
  } catch (_) {
    // Best effort: the session is cleared either way.
  }
}

Future<void> subscribePushNotification(
  Dio apiClient, {
  bool detailedErrors = false,
  BuildContext? context,
}) async {
  if (kIsWeb) {
    // No push notification subscription on web
    return;
  }
  final effectiveContext = context;
  if (effectiveContext == null) {
    throw ArgumentError(
      'BuildContext is required to register push notifications.',
    );
  }

  if (Platform.operatingSystem == 'ohos') {
    final session = ProviderScope.containerOf(
      effectiveContext,
      listen: false,
    ).read(lkmApiSessionProvider);
    if (session.tokens == null) {
      throw StateError('Sign in to LKM before registering Huawei Push');
    }
    return huawei_notify.subscribeHuaweiPush(session.client);
  }

  final prefs = ProviderScope.containerOf(
    effectiveContext,
    listen: false,
  ).read(sharedPreferencesProvider);
  await resolvePushProvider(effectiveContext, prefs);

  if (Platform.isWindows) {
    return windows_notify.subscribePushNotification(
      apiClient,
      detailedErrors: detailedErrors,
    );
  } else {
    return universal_notify.subscribePushNotification(
      apiClient,
      detailedErrors: detailedErrors,
    );
  }
}
