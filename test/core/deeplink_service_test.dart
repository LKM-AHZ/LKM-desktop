import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/core/services/deeplink_service.dart';
import 'package:island/core/services/event_bus.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final service = DeeplinkService();

  tearDown(() {
    service.dispose();
    debugDefaultTargetPlatformOverride = null;
  });

  test('desktop protocol handler is only enabled on supported platforms', () {
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(
        supportsDesktopProtocolHandler,
        platform == TargetPlatform.macOS || platform == TargetPlatform.windows,
        reason: platform.name,
      );
    }
  });

  testWidgets('Linux skips plugin channels and retains in-app links', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    for (final channel in [
      'dev.leanflutter.plugins/protocol_handler',
      'dev.leanflutter.plugins/protocol_handler_event',
    ]) {
      final methodChannel = MethodChannel(channel);
      binding.defaultBinaryMessenger.setMockMethodCallHandler(methodChannel, (
        call,
      ) async {
        calls.add(call);
        return null;
      });
      addTearDown(() {
        binding.defaultBinaryMessenger.setMockMethodCallHandler(
          methodChannel,
          null,
        );
      });
    }

    final received = <Uri>[];
    service.initialize(onDeepLink: received.add);
    // Reinitializing must replace the subscription rather than duplicate it.
    service.initialize(onDeepLink: received.add);
    final uri = Uri.parse('lkm://posts/123');
    eventBus.fire(LkmDeepLinkEvent(uri));
    await tester.pump();
    expect(received, [uri]);
    expect(calls, isEmpty);

    service.dispose();
    eventBus.fire(LkmDeepLinkEvent(uri));
    await tester.pump();
    expect(received, [uri]);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}
