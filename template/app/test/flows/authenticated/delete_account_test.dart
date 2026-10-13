//
// ignore_for_file: lines_longer_than_80_chars

import 'package:flow_test/flow_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:gadfly_flutter_template/inside/blocs/auth/events.dart';
import 'package:gadfly_flutter_template/inside/routes/authenticated/home/widgets/icon_delete_account.dart';
import 'package:gadfly_flutter_template/inside/routes/unauthenticated/sign_in/page.dart';
import 'package:gadfly_flutter_template/outside/repositories/auth/errors.dart';
import 'package:mocktail/mocktail.dart';

import '../../util/flow_config.dart';
import 'epic_description.dart';

void main() {
  final baseDescriptions = [
    epicDescription_authenticated,
    FTDescription(
      descriptionType: 'STORY',
      directoryName: 'delete_account',
      description: '''As a user, I should be able to delete my account.''',
      atScreenshotsLevel: true,
    ),
  ];

  flowTest(
    'success',
    config: createFlowConfig(hasAccessToken: true),
    descriptions: [
      ...baseDescriptions,
      FTDescription(
        descriptionType: 'AC',
        directoryName: 'success',
        description: '''Deleting the account signs the user out''',
      ),
    ],
    test: (tester) async {
      await tester.setUp();

      await tester.screenshot(
        description: 'initial state',
        actions: (actions) async {
          await actions.testerAction.pumpAndSettle();
        },
        expectedEvents: [
          '[app_builder] INFO: locale: en',
          '[routes_deep_link_handler] INFO: incoming deep link uri: /',
          '[ANALYTIC] [page]: Home_Route',
        ],
      );

      await tester.screenshot(
        description: 'tap delete account',
        actions: (actions) async {
          await actions.userAction.tap(find.byType(Home_Icon_DeleteAccount));
          await actions.testerAction.pumpAndSettle();
        },
        expectations: (expectations) {
          expectations.expect(
            find.text('Delete your account?'),
            findsOneWidget,
            reason: 'Should see the confirm dialog',
          );
        },
        expectedEvents: [],
      );

      await tester.screenshot(
        description: 'tap confirm',
        arrangeBeforeActions: (arrange) {
          when(
            () => arrange.mocks.repositories.authRepository.deleteAccount(),
          ).thenAnswer((_) async {});
          when(
            () =>
                arrange.mocks.repositories.authRepository
                    .updatesUsersInClients(),
          ).thenAnswer((_) async {});
        },
        actions: (actions) async {
          await actions.userAction.tap(find.byKey(const Key('confirm')));
          await actions.testerAction.pumpAndSettle();
        },
        expectations: (expectations) {
          expectations.expect(
            find.byType(SignIn_Page),
            findsOneWidget,
            reason: 'Should be on the sign in page',
          );
        },
        expectedEvents: [
          Auth_Event_DeleteAccount,
          '[ANALYTIC] [page]: SignIn_Route',
        ],
      );
    },
  );

  flowTest(
    'failure',
    config: createFlowConfig(hasAccessToken: true),
    descriptions: [
      ...baseDescriptions,
      FTDescription(
        descriptionType: 'AC',
        directoryName: 'failure',
        description: '''Deleting the account failed''',
      ),
    ],
    test: (tester) async {
      await tester.setUp();

      await tester.screenshot(
        description: 'initial state',
        actions: (actions) async {
          await actions.testerAction.pumpAndSettle();
        },
        expectedEvents: [
          '[app_builder] INFO: locale: en',
          '[routes_deep_link_handler] INFO: incoming deep link uri: /',
          '[ANALYTIC] [page]: Home_Route',
        ],
      );

      await tester.screenshot(
        description: 'tap delete and confirm',
        arrangeBeforeActions: (arrange) {
          when(
            () => arrange.mocks.repositories.authRepository.deleteAccount(),
          ).thenThrow(const Auth_Error(code: Auth_ErrorCode.network));
        },
        actions: (actions) async {
          await actions.userAction.tap(find.byType(Home_Icon_DeleteAccount));
          await actions.testerAction.pumpAndSettle();
          await actions.userAction.tap(find.byKey(const Key('confirm')));
          await actions.testerAction.pumpAndSettle();
        },
        expectations: (expectations) {
          expectations.expect(
            find.byType(Home_Icon_DeleteAccount),
            findsOneWidget,
            reason: 'Should still be on the home page',
          );
        },
        expectedEvents: [
          Auth_Event_DeleteAccount,
          '[auth_bloc] WARNING: Auth_Event_DeleteAccount: error',
        ],
      );
    },
  );
}
