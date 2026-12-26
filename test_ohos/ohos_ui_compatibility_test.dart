import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinput/pinput.dart';

import 'ohos_platform.dart';

void main() {
  testWidgets('shared UI supports the OHOS platform and text input', (
    tester,
  ) async {
    expect(
      VisualDensity.defaultDensityForPlatform(ohosTargetPlatform),
      VisualDensity.standard,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: ohosTargetPlatform),
        home: Scaffold(
          body: Column(
            children: [
              const Pinput(length: 4),
              Math.tex('x + 1'),
              cupertino.CupertinoButton(
                onPressed: () {},
                child: const Text('Continue'),
              ),
              const Expanded(child: TextField(maxLines: null)),
            ],
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(Pinput), '1234');
    await tester.pump();
    expect(find.text('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant({ohosTargetPlatform}));
}
