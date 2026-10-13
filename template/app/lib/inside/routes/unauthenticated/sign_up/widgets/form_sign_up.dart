import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../outside/theme/theme.dart';
import '../../../../../shared/mixins/logging.dart';
import '../../../../blocs/sign_up/bloc.dart';
import '../../../../blocs/sign_up/events.dart';
import '../../../../i18n/translations.g.dart';
import '../../../widgets/input_confirm_password.dart';
import 'button_submit.dart';
import 'checkbox_accept_legal.dart';
import 'input_email.dart';
import 'input_password.dart';

class SignUp_Form_SignUp extends StatefulWidget with SharedMixin_Logging {
  const SignUp_Form_SignUp({super.key});

  @override
  State<SignUp_Form_SignUp> createState() => _SignUp_Form_SignUpState();
}

class _SignUp_Form_SignUpState extends State<SignUp_Form_SignUp> {
  final _formKey = GlobalKey<FormState>();
  bool _hasSubmittedBefore = false;

  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  void _refresh() {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    emailController = TextEditingController();
    passwordController = TextEditingController();

    emailController.addListener(_refresh);
    passwordController.addListener(_refresh);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    widget.log.info('submitting form');

    setState(() {
      _hasSubmittedBefore = true;
    });

    if (!_formKey.currentState!.validate()) {
      widget.log.warning('form not valid');
      // short-circuit if not valid
      return;
    }
    widget.log.info('form valid');

    context.read<SignUp_Bloc>().add(
      SignUp_Event_SignUp(
        email: emailController.text,
        password: passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode:
          _hasSubmittedBefore
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: context.tokens.spacing.medium),
          SignUp_Input_Email(controller: emailController),
          SizedBox(height: context.tokens.spacing.medium),
          SignUp_Input_Password(controller: passwordController),
          SizedBox(height: context.tokens.spacing.medium),
          Routes_Input_ConfirmPassword(
            password: passwordController,
            label: context.t.signUp.form.confirmPassword.label,
            mismatchError: context.t.signUp.form.confirmPassword.error,
          ),
          SizedBox(height: context.tokens.spacing.medium),
          const SignUp_Checkbox_AcceptLegal(),
          SizedBox(height: context.tokens.spacing.medium),
          SignUp_Button_Submit(onSubmit: _onSubmit),
          SizedBox(height: context.tokens.spacing.medium),
        ],
      ),
    );
  }
}
