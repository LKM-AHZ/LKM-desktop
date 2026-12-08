import 'package:flutter/widgets.dart';
import 'package:island/core/webf/webf_module_host.dart';
import 'package:island/mini_apps/host/mini_app_bundle_server.dart';
import 'package:webf/webf.dart';

/// Native renderer. The app and bridge do not depend on WebF types.
class MiniAppHost extends StatelessWidget {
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

  /// Multi-file bundle: serve through the loopback asset server, because
  /// WebF cannot resolve relative ESM imports from `assets://`.
  final bool bundled;

  /// Web-only entry URL; native derives its own for bundles.
  final String? src;
  final Future<String> Function(String, dynamic) onMethodCall;
  final Widget loadingWidget;

  @override
  Widget build(BuildContext context) {
    if (!bundled) return _host(WebFBundle.fromUrl('assets:///$asset'));
    return FutureBuilder<Uri>(
      future: miniAppBundleServer.entryUri(asset),
      builder: (context, snapshot) {
        final uri = snapshot.data;
        if (uri == null) return loadingWidget;
        return _host(WebFBundle.fromUrl(uri.toString()));
      },
    );
  }

  Widget _host(WebFBundle bundle) => WebfModuleHost(
    controllerName: controllerName,
    bundle: bundle,
    loadingWidget: loadingWidget,
    createController: () {
      final controller = WebFController();
      controller.javascriptChannel.onMethodCall = onMethodCall;
      return controller;
    },
  );
}
