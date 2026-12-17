import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/webf/webf_module_host.dart';
import 'package:island/mini_apps/host/mini_app_bundle_server.dart';
import 'package:webf/webf.dart';

/// Real-engine smoke test: the Vuetify panel must boot when served over the
/// loopback origin (WebF cannot resolve its relative ESM chunks from assets://).
void main() {
  final libraryPath = Platform.environment['WEBF_LIBRARY_PATH'];
  final panel = File('assets/webf/bot-panel/index.html');
  final skip = libraryPath == null || !panel.existsSync();

  testWidgets('bot panel boots in WebF over the bundle server', (tester) async {
    HttpOverrides.global = null;
    WebFDynamicLibrary.dynamicLibraryPath = libraryPath!;
    NavigatorModule.setCustomUserAgent('lkm/panel-test');
    final temp = Directory.systemTemp.createTempSync('lkm-panel-webf-');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      getWebFMethodChannel(),
      (_) async => temp.path,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => temp.path,
    );
    WebFControllerManager.instance.initialize(
      const WebFControllerManagerConfig(
        maxAliveInstances: 2,
        maxAttachedInstances: 1,
        enableDevTools: false,
      ),
    );
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final server = MiniAppBundleServer(
      loader: (key) async => ByteData.sublistView(
        File(key).readAsBytesSync(),
      ),
    );
    final errors = <String>[];
    var panelAsked = false;
    var mountedProbe = false;
    WebFController? controller;
    late final Uri entry;

    await tester.runAsync(() async {
      entry = await server.entryUri('assets/webf/bot-panel/index.html');
      controller = await WebFControllerManager.instance.addWithPreload(
        name: 'bot-panel-webf',
        timeout: const Duration(seconds: 20),
        createController: () => WebFController(
          viewportWidth: 1200,
          viewportHeight: 900,
          onJSError: errors.add,
        )..javascriptChannel.onMethodCall = (method, arguments) async {
          if (method == 'probe') {
            mountedProbe = arguments.single == 'true';
            return '{"ok":true}';
          }
          if (method == 'panel') {
            panelAsked = true;
            return '{"ok":true,"data":{"apiBase":"http://127.0.0.1:9",'
                '"token":"t","username":"probe"}}';
          }
          return '{"ok":true,"data":true}';
        },
        bundle: WebFBundle.fromUrl(entry.toString()),
      );
      await controller!.controlledInitCompleter.future.timeout(
        const Duration(seconds: 20),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WebfModuleHost(
            controllerName: 'bot-panel-webf',
            bundle: WebFBundle.fromUrl(entry.toString()),
          ),
        ),
      ),
    );

    var mounted = false;
    for (var i = 0; i < 60 && !mounted; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => controller!.view.evaluateJavaScripts('''
          window.webf.methodChannel.invokeMethod('probe',
            String(!!document.querySelector('.v-application')));
        '''),
      );
      mounted = mountedProbe;
    }

    expect(panelAsked, isTrue, reason: 'panel bridge was not called');
    expect(mounted, isTrue,
        reason: 'Vuetify did not mount; errors: ${errors.join('\n')}');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      await WebFControllerManager.instance.removeAndDisposeController(
        'bot-panel-webf',
      );
      await WebFControllerManager.instance.stopDevTools();
      await server.close();
      await temp.delete(recursive: true);
    });
  }, skip: skip);
}
