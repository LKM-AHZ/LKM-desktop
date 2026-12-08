import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:island/mini_apps/host/mini_app_browser.dart';
import 'package:web/web.dart' as web;

/// Flutter's browser view only loads assets and attaches the platform adapter.
class MiniAppHost extends StatefulWidget {
  const MiniAppHost({
    super.key,
    required this.controllerName,
    required this.asset,
    required this.onMethodCall,
    required this.loadingWidget,
    this.bundled = false,
    this.src,
  });

  final String controllerName;
  final String asset;

  /// Native-only hint; the web host decides by [src].
  final bool bundled;

  /// 多文件应用的入口 URL；非空时 iframe 直接加载它（保留子资源与懒加载 chunk）。
  final String? src;
  final Future<String> Function(String, dynamic) onMethodCall;
  final Widget loadingWidget;

  @override
  State<MiniAppHost> createState() => _MiniAppHostState();
}

class _MiniAppHostState extends State<MiniAppHost> {
  Future<String>? _html;
  MiniAppBrowser? _browser;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.src == null) {
      _html ??= DefaultAssetBundle.of(context).loadString(widget.asset);
    }
  }

  @override
  void dispose() {
    _browser?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.src != null) return _frame(widget.src, null);
    return FutureBuilder<String>(
      future: _html,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('miniApps.loadFailed'.tr()));
        }
        if (!snapshot.hasData) return widget.loadingWidget;
        return _frame(null, snapshot.data);
      },
    );
  }

  Widget _frame(String? src, String? html) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      _browser?.dispose();
      _browser = MiniAppBrowser(
        frame: element as web.HTMLIFrameElement,
        src: src,
        html: html,
        title: widget.controllerName,
        onMethodCall: widget.onMethodCall,
      );
    },
  );
}
