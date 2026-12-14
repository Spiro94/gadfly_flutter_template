import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../i18n/translations.g.dart';
import 'icon_delete_account.dart';
import 'icon_sign_out.dart';

class Home_Header extends StatelessWidget {
  const Home_Header({super.key});

  @override
  Widget build(BuildContext context) {
    final title = context.t.home.title;

    return FHeader(
      title: Text(title),
      suffixes: const [Home_Icon_DeleteAccount(), Home_Icon_SignOut()],
    );
  }
}
