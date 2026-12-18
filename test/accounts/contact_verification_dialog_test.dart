import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:island/accounts/widgets/contact_verification_dialog.dart';

void main() {
  testWidgets('requires a six digit proof before submitting', (tester) async {
    final values = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ContactVerificationDialog(onClose: values.add)),
      ),
    );
    await tester.enterText(find.byType(TextField), '123');
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(values, isEmpty);
    expect(find.text('contactVerificationCodeInvalid'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(values, ['123456']);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancel closes without a proof', (tester) async {
    final values = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ContactVerificationDialog(onClose: values.add)),
      ),
    );
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    expect(values, [null]);
  });
}
