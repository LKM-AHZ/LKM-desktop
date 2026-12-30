import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:island/core/webf/webf_module_host.dart';
import 'package:island/mini_apps/host/mini_app_bridge.dart';
import 'package:island/mini_apps/host/mini_app_bundle_server.dart';
import 'package:island/mini_apps/host/mini_app_updates.dart';
import 'package:webf/webf.dart';

/// Pin one verified release for the entire lifetime of a WebF controller.
class MiniAppHost extends StatefulWidget {
  const MiniAppHost({
    super.key,
    required this.controllerName,
    required this.bridge,
    required this.loadingWidget,
    this.src,
  });

  final String controllerName;
  final MiniAppBridge bridge;
  final String? src;
  final Widget loadingWidget;

  @override
  State<MiniAppHost> createState() => _MiniAppHostState();
}

class _MiniAppHostState extends State<MiniAppHost> {
  MiniAppBundleServer? _server;
  MiniAppRelease? _release;
  Timer? _startup;
  late Future<Uri> _entry = _open();

  Future<Uri> _builtin() async {
    final app = widget.bridge.app;
    widget.bridge.activeVersion = null;
    return app.isBundle
        ? miniAppBundleServer.entryUri(app.asset)
        : Uri.parse('assets:///${app.asset}');
  }

  Future<Uri> _open() async {
    final app = widget.bridge.app;
    try {
      final updates = await MiniAppUpdates.configured();
      if (updates != null) {
        final cached = await updates.current(app);
        unawaited(
          updates.refresh(app).catchError((Object error) {
            debugPrint(
              'WebF update skipped for ${app.id}: ${error.runtimeType}',
            );
          }),
        );
        if (cached != null && mounted) {
          final prefix = app.isBundle
              ? 'assets/webf/${app.id}/'
              : 'assets/webf/';
          final server = MiniAppBundleServer(
            loader: (key) async {
              final bytes = key.startsWith(prefix)
                  ? cached.files[key.substring(prefix.length)]
                  : null;
              if (bytes == null) throw FlutterError('Missing mini app asset');
              return ByteData.sublistView(bytes);
            },
          );
          _server = server;
          final uri = await server.entryUri(app.asset);
          if (!mounted) {
            await server.close();
            return uri;
          }
          _release = cached;
          widget.bridge.activeVersion = cached.version;
          return uri;
        }
      }
    } catch (error) {
      debugPrint('WebF cache unavailable: ${error.runtimeType}');
    }
    if (!mounted) return Uri();
    return _builtin();
  }

  void _rollback(MiniAppRelease release) {
    if (!mounted || _release != release) return;
    _startup?.cancel();
    _release = null;
    unawaited(
      release.reject().catchError((Object error) {
        debugPrint('Could not quarantine WebF release: ${error.runtimeType}');
      }),
    );
    unawaited(_server?.close());
    _server = null;
    setState(() => _entry = _builtin());
  }

  @override
  void dispose() {
    _startup?.cancel();
    unawaited(_server?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uri>(
    future: _entry,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text('WebF: ${snapshot.error}'));
      }
      if (snapshot.connectionState != ConnectionState.done ||
          !snapshot.hasData) {
        return widget.loadingWidget;
      }
      final release = _release;
      final name = release == null
          ? widget.controllerName
          : '${widget.controllerName}-${release.version}';
      return WebfModuleHost(
        key: ValueKey(name),
        controllerName: name,
        bundle: WebFBundle.fromUrl(snapshot.requireData.toString()),
        loadingWidget: widget.loadingWidget,
        createController: () {
          final controller = WebFController();
          controller.javascriptChannel.onMethodCall = widget.bridge.call;
          if (release != null) {
            _startup = Timer(
              const Duration(seconds: 30),
              () => _rollback(release),
            );
            controller.onLoad = (_) {
              _startup?.cancel();
              controller.onJSError = null;
            };
            controller.onLoadError = (_, _) => _rollback(release);
            controller.onJSError = (_) => _rollback(release);
          }
          return controller;
        },
      );
    },
  );
}
