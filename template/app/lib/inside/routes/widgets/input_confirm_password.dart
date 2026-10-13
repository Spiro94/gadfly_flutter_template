import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// Repeats [password] so a typo doesn't lock the user out. Only checks the
/// match; the password field validates the rules.
class Routes_Input_ConfirmPassword extends StatefulWidget {
  const Routes_Input_ConfirmPassword({
    required this.password,
    required this.label,
    required this.mismatchError,
    super.key,
  });

  final TextEditingController password;
  final String label;
  final String mismatchError;

  @override
  State<Routes_Input_ConfirmPassword> createState() =>
      _Routes_Input_ConfirmPasswordState();
}

class _Routes_Input_ConfirmPasswordState
    extends State<Routes_Input_ConfirmPassword> {
  final _controller = TextEditingController();
  final _fieldKey = GlobalKey<FormFieldState<String>>();

  @override
  void initState() {
    super.initState();
    widget.password.addListener(_clearFixedMismatch);
  }

  /// Fixing the password field can resolve the mismatch, so drop the error
  /// then instead of waiting for the next submit.
  void _clearFixedMismatch() {
    final field = _fieldKey.currentState;
    if (field != null &&
        field.hasError &&
        _controller.text == widget.password.text) {
      field.validate();
    }
  }

  @override
  void dispose() {
    widget.password.removeListener(_clearFixedMismatch);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FTextFormField.password(
      formFieldKey: _fieldKey,
      control: FTextFieldControl.managed(controller: _controller),
      label: Text(widget.label),
      validator:
          (value) =>
              value == widget.password.text ? null : widget.mismatchError,
    );
  }
}
