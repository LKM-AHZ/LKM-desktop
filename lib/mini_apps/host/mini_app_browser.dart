import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Browser platform adapter, independent of Flutter's rendering lifecycle.
class MiniAppBrowser {
  MiniAppBrowser({
    required this.frame,
    String? html,
    String? src,
    required Future<String> Function(String, dynamic) onMethodCall,
    required String title,
  }) : _onMethodCall = onMethodCall,
       _usesSrc = src != null {
    _listener = ((web.MessageEvent event) {
      unawaited(_receive(event));
    }).toJS;
    web.window.addEventListener('message', _listener);
    // 多文件内置包（src）需要与宿主同源，否则不透明源下模块脚本/样式会被 CORS 拦截；
    // 单文件 srcdoc 小程序继续维持不透明源隔离。
    frame.setAttribute(
      'sandbox',
      _usesSrc ? 'allow-scripts allow-same-origin' : 'allow-scripts',
    );
    frame.setAttribute('title', title);
    frame.style
      ..width = '100%'
      ..height = '100%'
      ..border = '0';
    if (src != null) {
      frame.src = src;
    } else {
      frame.srcdoc = (html ?? '').toJS;
    }
  }

  final web.HTMLIFrameElement frame;
  final Future<String> Function(String, dynamic) _onMethodCall;
  final bool _usesSrc;
  late final JSFunction _listener;
  bool _disposed = false;

  Future<void> _receive(web.MessageEvent event) async {
    if (_disposed ||
        !identical(event.source, frame.contentWindow) ||
        (event.origin != 'null' &&
            event.origin != web.window.location.origin)) {
      return;
    }
    try {
      final data = event.data.dartify();
      if (data is! String) return;
      final message = jsonDecode(data);
      if (message is! Map ||
          message['channel'] != 'lkm-mini-app' ||
          message['type'] != 'request' ||
          message['id'] is! int ||
          message['method'] is! String ||
          message['args'] is! List) {
        return;
      }
      final reply = await _onMethodCall(
        message['method'] as String,
        message['args'],
      );
      if (_disposed) return;
      // Validate source before replying: the frame may be opaque or same-origin.
      frame.contentWindow?.postMessage(
        jsonEncode({
          'channel': 'lkm-mini-app',
          'type': 'response',
          'id': message['id'],
          'reply': reply,
        }).toJS,
        '*'.toJS,
      );
    } on FormatException {
      // Ignore messages which are not part of the mini app protocol.
    }
  }

  void dispose() {
    _disposed = true;
    web.window.removeEventListener('message', _listener);
    if (!_usesSrc) frame.srcdoc = ''.toJS;
  }
}
