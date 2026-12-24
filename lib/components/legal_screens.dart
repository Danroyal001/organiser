// What Organiser keeps and the terms of using it, written from what the app really stores.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';

@DVFunctionalWidget()
Widget _privacyScreen(BuildContext context) => const PageColumn(
      maxWidth: 760,
      children: <Widget>[
        PageTitle(title: 'Privacy', lead: 'Last updated 24 December 2026. Organiser is run by SigmaDev Digital (business name BN 8969161, Nigeria). We keep what your workspaces need to work, and nothing else.'),
        SectionTitle(title: 'Without an account'),
        BodyText(text: 'The home page, this page and the terms need no account. Like every website, our server sees your IP address when your browser asks for a page.'),
        SectionTitle(title: 'Your account'),
        BodyText(text: 'Your email address, the name you give, and a one-way hash of your password, never the password itself. For each device you sign in on: what the device reported itself as, when you signed in and when it was last used. A cookie keeps you signed in.'),
        SectionTitle(title: 'Workspaces, projects and tasks'),
        BodyText(text: 'For a workspace: its name, its join code and who started it. For everyone in it: their name, email address and whether they own it. Everyone in a workspace sees its members’ names and email addresses, its projects and every task in them: title, notes, due date, priority, status, who has it, and when it was added and changed.'),
        SectionTitle(title: 'No advertising or tracking'),
        BodyText(text: 'There are no adverts, no tracking analytics, no payments and no AI. Nothing is sold or shared for marketing, and nothing you type is sent to another company.'),
        SectionTitle(title: 'Where it is kept'),
        BodyText(text: 'On our own server in the European Union.'),
        SectionTitle(title: 'Your choices'),
        BodyText(text: 'Delete your account yourself from Account, Delete account: your sign-in and your place in every workspace go with it. Tasks you wrote stay with the team’s workspace. To get a copy of everything we hold about you, or to have a whole workspace deleted, email info@sigmadev.digital from the address you signed up with. We answer within 30 days.'),
        SectionTitle(title: 'The law'),
        BodyText(text: 'We handle personal data under the Nigeria Data Protection Act 2023. Questions or complaints: info@sigmadev.digital.'),
      ],
    );

@DVFunctionalWidget()
Widget _termsScreen(BuildContext context) => const PageColumn(
      maxWidth: 760,
      children: <Widget>[
        PageTitle(title: 'Terms of use', lead: 'Last updated 24 December 2026. Organiser is run by SigmaDev Digital (business name BN 8969161, Nigeria). By using it you agree to these terms.'),
        SectionTitle(title: 'Accounts and workspaces'),
        BodyText(text: 'Keep your password to yourself. A join code lets anyone who has it into the workspace and its tasks, so share it only with your team.'),
        SectionTitle(title: 'What you write'),
        BodyText(text: 'You are responsible for the tasks and notes you write. Do not post anything unlawful, hurtful or that you have no right to share. We may remove it.'),
        SectionTitle(title: 'Fair use'),
        BodyText(text: 'Do not try to break, overload or get around the security of the service, or see workspaces you were not invited to.'),
        SectionTitle(title: 'Price'),
        BodyText(text: 'Organiser is free. If we ever add a paid plan, its price and terms will be shown before you pay anything.'),
        SectionTitle(title: 'The service as it is'),
        BodyText(text: 'We work to keep Organiser running and correct, but provide it as it is, without a promise that it will always be available or free of mistakes. Keep your own copy of anything you cannot afford to lose. To the extent the law allows, we are not liable for loss from relying on it.'),
        SectionTitle(title: 'Changes and the law'),
        BodyText(text: 'If these terms change, the date above changes with them. They are governed by the laws of Nigeria and do not limit rights the law where you live gives you. Questions: info@sigmadev.digital.'),
      ],
    );
