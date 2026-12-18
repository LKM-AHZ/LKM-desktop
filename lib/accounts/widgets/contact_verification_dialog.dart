import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

class ContactVerificationDialog extends StatefulWidget {
  const ContactVerificationDialog({super.key, required this.onClose});

  final void Function(String?) onClose;

  @override
  State<ContactVerificationDialog> createState() =>
      _ContactVerificationDialogState();
}

class _ContactVerificationDialogState extends State<ContactVerificationDialog> {
  final _controller = TextEditingController();
  bool _invalid = false;

  void _submit() {
    final value = _controller.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      setState(() => _invalid = true);
      return;
    }
    widget.onClose(value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('contactVerificationCode'.tr()),
    content: TextField(
      controller: _controller,
      autofocus: true,
      keyboardType: TextInputType.number,
      maxLength: 6,
      decoration: InputDecoration(
        labelText: 'contactVerificationCode'.tr(),
        errorText: _invalid ? 'contactVerificationCodeInvalid'.tr() : null,
      ),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(
        onPressed: () => widget.onClose(null),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      TextButton(
        onPressed: _submit,
        child: Text(MaterialLocalizations.of(context).okButtonLabel),
      ),
    ],
  );
}
