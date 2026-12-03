import 'package:auto_route/auto_route.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../i18n/translations.g.dart';
import '../../../../router.dart';

class ForgotPassword_Header extends StatelessWidget {
  const ForgotPassword_Header({super.key});

  @override
  Widget build(BuildContext context) {
    final title = context.t.forgotPassword.title;

    return FHeader.nested(
      title: Text(title),
      prefixes: [
        FHeaderAction.back(
          onPress: () {
            context.router.navigate(const SignIn_Route());
          },
        ),
      ],
    );
  }
}
