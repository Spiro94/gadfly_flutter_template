import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../shared/util/legal.dart';
import '../../../../i18n/translations.g.dart';

/// Required consent to the terms and privacy policy, with both named inline
/// as links. The accepted versions are recorded server side when the account
/// is created.
class SignUp_Checkbox_AcceptLegal extends StatefulWidget {
  const SignUp_Checkbox_AcceptLegal({super.key});

  @override
  State<SignUp_Checkbox_AcceptLegal> createState() =>
      _SignUp_Checkbox_AcceptLegalState();
}

class _SignUp_Checkbox_AcceptLegalState
    extends State<SignUp_Checkbox_AcceptLegal> {
  final _terms = TapGestureRecognizer()..onTap = () => _open(termsUrl);
  final _privacy = TapGestureRecognizer()..onTap = () => _open(privacyUrl);

  static void _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.signUp.form.legal;
    const link = TextStyle(decoration: TextDecoration.underline);

    return FormField<bool>(
      initialValue: false,
      validator: (value) => (value ?? false) ? null : t.error,
      builder:
          (field) => FCheckbox(
            label: Text.rich(
              t.label(
                terms:
                    (text) =>
                        TextSpan(text: text, style: link, recognizer: _terms),
                privacy:
                    (text) =>
                        TextSpan(text: text, style: link, recognizer: _privacy),
              ),
            ),
            value: field.value ?? false,
            onChange: field.didChange,
            error: field.errorText == null ? null : Text(field.errorText!),
          ),
    );
  }
}
