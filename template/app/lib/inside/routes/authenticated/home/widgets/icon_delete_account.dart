import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:forui/forui.dart';
import '../../../../blocs/auth/bloc.dart';
import '../../../../blocs/auth/events.dart';
import '../../../../i18n/translations.g.dart';

class Home_Icon_DeleteAccount extends StatelessWidget {
  const Home_Icon_DeleteAccount({super.key});

  @override
  Widget build(BuildContext context) {
    return FButton.icon(
      onPress: () => _delete(context),
      child: const Icon(FLucideIcons.userX),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final t = context.t.home.deleteAccount;
    final confirmed = await showFDialog<bool>(
      context: context,
      builder:
          (context, style, animation) => FDialog(
            animation: animation,
            title: Text(t.title),
            body: Text(t.body),
            actions: [
              FButton(
                key: const Key('confirm'),
                variant: FButtonVariant.destructive,
                onPress: () => Navigator.pop(context, true),
                child: Text(t.confirm),
              ),
              FButton(
                key: const Key('cancel'),
                variant: FButtonVariant.outline,
                onPress: () => Navigator.pop(context, false),
                child: Text(t.cancel),
              ),
            ],
          ),
    );
    if (confirmed != true || !context.mounted) return;

    final completer = Completer<String?>();
    context.read<Auth_Bloc>().add(
      Auth_Event_DeleteAccount(errorMessageCompleter: completer),
    );
    final errorMessage = await completer.future;
    if (errorMessage == null || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: FAlert(
          title: Text(errorMessage),
          variant: FAlertVariant.destructive,
        ),
      ),
    );
  }
}
