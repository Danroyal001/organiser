// Home: what Organiser is for, a board the way it really looks, and the way in.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/task_rules.dart';
import 'site_chrome.dart';
import 'ui.dart';

/// The example board on the home page: (title, status, tags).
const List<(String, TaskStatus, List<String>)> exampleTasks = <(String, TaskStatus, List<String>)>[
  ('Draft the January newsletter', TaskStatus.todo, <String>['Tomorrow', 'Ada']),
  ('Book the venue for the launch', TaskStatus.todo, <String>['High', '9 Jan']),
  ('Fix the checkout email typo', TaskStatus.doing, <String>['Urgent', 'Today', 'Tunde']),
  ('Photos for the menu page', TaskStatus.doing, <String>['Chioma']),
  ('Send December invoices', TaskStatus.done, <String>['Ada']),
];

/// What Organiser does: title and description.
const List<(String, String)> homeFeatures = <(String, String)>[
  ('Workspaces with a join code', 'Start a workspace for your team and share its eight-letter code. Whoever has it joins; nobody needs an invitation email.'),
  ('Projects, on a board or a list', 'Split the work into projects. See each one as a board of To do, Doing and Done, or as a list you filter by status and due date.'),
  ('My tasks, sorted by when', 'Everything assigned to you across every workspace: overdue first, then today, the next seven days and later.'),
  ('On every device', 'It runs in the browser on a phone, a tablet or a computer, and installs like an app. Your board is the same everywhere.'),
];

@DVFunctionalWidget()
Widget _homeScreen(BuildContext context) {
  final Palette palette = Palette.of(context);
  final double screen = MediaQuery.sizeOf(context).width;
  final bool wide = screen >= 900;
  final bool signedIn = DV.Auth.user.watch(context) != null;
  return PageColumn(
    children: <Widget>[
      const DVText('FOR SMALL TEAMS').modifier(const DVModifier().fontFamily(textFont).fontSize(13).fontWeight(FontWeight.w700).letterSpacing(1.4).color(palette.muted).paddingOnly(bottom: Space.md)),
      const PageTitle(
        title: 'Plan the week on one board. See what is due today.',
        lead: 'Make a workspace, share its join code with your team, and split the work into projects. Every task has a due day, a priority, a status and one person who has it.',
      ),
      DVBox.wrapLine(<Widget>[
        if (signedIn) ...<Widget>[
          PrimaryButton(label: 'Open my tasks', tooltip: 'Everything assigned to you, by when it is due', onTap: () => context.navigateToPage(DVRoutes.today)),
          QuietButton(label: 'Your workspaces', tooltip: 'Your workspaces and their projects', onTap: () => context.navigateToPage(DVRoutes.workspaces)),
        ] else ...<Widget>[
          PrimaryButton(label: 'Sign up free', tooltip: 'Make an account; it takes a minute', onTap: () => context.navigateToPage(accountRoute(DVAccountPage.signUp))),
          QuietButton(label: 'I have an account', tooltip: 'Sign in to your workspaces', onTap: () => context.navigateToPage(accountRoute(DVAccountPage.signIn))),
        ],
      ], spacing: Space.md, crossAlign: DVCrossAlign.center),
      DVBox(
        DVBox.grid(<Widget>[
          for (final TaskStatus status in TaskStatus.values) ExampleColumn(status: status),
        ], columns: wide ? 3 : 1, spacing: Space.lg),
        const DVModifier().backgroundColor(palette.sunken).rounded(16).padding(isNarrow(context) ? Space.md : Space.xl).semanticLabel('An example board with three columns: To do, Doing and Done'),
      ).modifier(const DVModifier().paddingOnly(top: Space.x2)),
      DVBox.grid(<Widget>[
        for (final (String title, String description) in homeFeatures)
          DVBox.list(<Widget>[
            SectionTitle(title: title, level: 2, size: 19),
            BodyText(text: description, size: 16, muted: true),
          ], spacing: 0),
      ], columns: wide ? 2 : 1, spacing: Space.xl, modifier: const DVModifier().paddingOnly(top: Space.x2)),
    ],
  );
}

@DVFunctionalWidget()
Widget _exampleColumn(BuildContext context, {required TaskStatus status}) {
  final Palette palette = Palette.of(context);
  final List<(String, TaskStatus, List<String>)> cards = <(String, TaskStatus, List<String>)>[
    for (final (String, TaskStatus, List<String>) card in exampleTasks)
      if (card.$2 == status) card,
  ];
  return DVBox.list(<Widget>[
    DVBox.row(<Widget>[
      DVText(status.label).modifier(const DVModifier().fontFamily(displayFont).fontSize(17).fontWeight(FontWeight.w700).color(palette.ink)),
      DVText('${cards.length}').modifier(const DVModifier().fontFamily(textFont).fontSize(14).fontWeight(FontWeight.w600).color(palette.muted)),
    ], spacing: Space.sm, crossAlign: DVCrossAlign.center),
    for (final (String title, TaskStatus _, List<String> tags) in cards)
      DVBox.list(<Widget>[
        BodyText(text: title, size: 15, bold: true),
        DVBox.wrapLine(<Widget>[
          for (final String tag in tags) Tag(text: tag, strong: tag == 'Today' || tag == 'Urgent' || tag == 'High'),
        ], spacing: Space.xs),
      ], spacing: Space.sm, modifier: const DVModifier().backgroundColor(palette.surface).rounded(10).border(Border.all(color: palette.rule)).padding(Space.md)),
  ], spacing: Space.sm);
}
