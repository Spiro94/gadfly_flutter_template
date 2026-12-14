import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../i18n/translations.g.dart';

class ResetPasswordLinkSent_Text_Subtitle extends StatelessWidget {
  const ResetPasswordLinkSent_Text_Subtitle({super.key});

  @override
  Widget build(BuildContext context) {
    final subtitle = context.t.resetPasswordLinkSent.subtitle;

    return Text(subtitle, style: context.theme.typography.body.lg);
  }
}
