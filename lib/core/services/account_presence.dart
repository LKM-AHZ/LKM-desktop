import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:island/core/api/api_session.dart';
import 'package:island/core/services/udid.dart';
import 'package:logging/logging.dart';

/// Reports a short lease; idle means five minutes without input or background.
class AccountPresenceReporter with WidgetsBindingObserver {
  AccountPresenceReporter(
    this.session, {
    Future<String> Function()? deviceId,
    Future<String> Function()? deviceName,
    DateTime Function()? clock,
  }) : _deviceId = deviceId ?? getUdid,
       _deviceName = deviceName ?? getDeviceName,
       _clock = clock ?? DateTime.now {
    _lastInput = _clock();
    WidgetsBinding.instance.addObserver(this);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    HardwareKeyboard.instance.addHandler(_key);
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _send());
    unawaited(_send());
  }

  final ApiSession session;
  Timer? _timer;
  final Future<String> Function() _deviceId;
  final Future<String> Function() _deviceName;
  final DateTime Function() _clock;
  late DateTime _lastInput;
  bool _background = false;
  bool _sending = false;
  bool _disposed = false;

  void _pointer(PointerEvent event) => _lastInput = _clock();
  bool _key(KeyEvent event) {
    _lastInput = _clock();
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _background = state != AppLifecycleState.resumed;
    if (!_background) _lastInput = _clock();
    unawaited(_send());
  }

  Future<void> _send() async {
    if (_disposed || _sending || !session.isSignedIn) return;
    _sending = true;
    try {
      final deviceId = await _deviceId();
      final deviceName = await _deviceName();
      if (_disposed) return;
      await session.client.post(
        '/stargate/accounts/me/presence',
        body: {
          'device_id': deviceId,
          'device_name': deviceName,
          'is_idle':
              _background || _clock().difference(_lastInput).inMinutes >= 5,
          'app_identifier': 'lkm-desktop',
        },
      );
    } catch (error) {
      Logger.root.fine('Account presence heartbeat failed: $error');
    } finally {
      _sending = false;
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    HardwareKeyboard.instance.removeHandler(_key);
  }
}
