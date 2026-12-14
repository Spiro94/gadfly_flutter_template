import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../blocs/sign_in/bloc.dart';
import '../../../../blocs/sign_in/state.dart';

class SignIn_Listener_StatusChange extends StatelessWidget {
  const SignIn_Listener_StatusChange({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignIn_Bloc, SignIn_State>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case SignIn_Status.signInError:
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: FAlert(
                    title: Text(state.errorMessage!),
                    variant: FAlertVariant.destructive,
                  ),
                ),
              );
            }
          case SignIn_Status.signInInProgress:
          case SignIn_Status.signInSuccess:
          case SignIn_Status.idle:
        }
      },
      child: child,
    );
  }
}
