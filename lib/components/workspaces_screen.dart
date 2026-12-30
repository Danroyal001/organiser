// Your workspaces, and the two ways into a new one: start it or join it.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/workspace_rules.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _workspacesScreen(BuildContext context) {
  final DVSignal<bool> started = context.signal(false);
  final DVSignal<List<Workspace>?> workspaces = context.signal<List<Workspace>?>(null);
  final DVSignal<String> problem = context.signal('');
  onFirstFrame(context, started, () async {
    try {
      workspaces.value = await myWorkspaces();
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  });
  final bool wide = MediaQuery.sizeOf(context).width >= 900;
  final List<Workspace>? mine = workspaces.value;
  return PageColumn(
    maxWidth: 1040,
    children: <Widget>[
      const PageTitle(title: 'Workspaces', lead: 'A workspace is your team’s shared space. Start one and share its code, or join one with the code someone gave you.'),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
      if (mine == null && problem.value.isEmpty) const LoadingLine(),
      if (mine != null && mine.isEmpty) const BodyText(text: 'You are not in a workspace yet. Start one below, or join with a code.', muted: true),
      if (mine != null && mine.isNotEmpty)
        DVBox.list(<Widget>[
          for (final Workspace workspace in mine) WorkspaceRow(workspace: workspace),
        ], spacing: Space.md),
      DVBox.grid(const <Widget>[StartWorkspaceForm(), JoinWorkspaceForm()], columns: wide ? 2 : 1, spacing: Space.xl, modifier: const DVModifier().paddingOnly(top: Space.x2)),
    ],
  );
}

@DVFunctionalWidget()
Widget _workspaceRow(BuildContext context, {required Workspace workspace}) {
  final Palette palette = Palette.of(context);
  final bool mine = DV.Auth.currentUser?.id == workspace.ownerId;
  return DVNavLink(
    to: DVRoutes.workspacesId(id: workspace.id),
    preview: DVLinkPreview.none,
    semanticLabel: '${workspace.name}. ${mine ? 'You own it' : 'Owned by ${workspace.ownerName}'}',
    child: DVBox.list(<Widget>[
      SectionTitle(title: workspace.name, level: 2, size: 20),
      BodyText(text: mine ? 'You own this workspace' : 'Owned by ${workspace.ownerName}', size: 15, muted: true),
    ], spacing: 0, modifier: const DVModifier().backgroundColor(palette.surface).rounded(12).border(Border.all(color: palette.rule)).padding(Space.lg).tooltip('Open ${workspace.name}')),
  );
}

@DVFunctionalWidget()
Widget _startWorkspaceForm(BuildContext context) {
  final DVSignal<String> name = context.signal('');
  final DVSignal<bool> busy = context.signal(false);
  final DVSignal<String> problem = context.signal('');

  Future<void> start() async {
    final String? wrong = workspaceNameProblem(name.read());
    if (wrong != null) {
      problem.value = wrong;
      return;
    }
    busy.value = true;
    problem.value = '';
    try {
      final Workspace made = await createWorkspace(name: name.read().trim());
      if (context.mounted) context.navigateToPage(DVRoutes.workspacesId(id: made.id));
    } on Object catch (error) {
      problem.value = problemText(error);
    } finally {
      busy.value = false;
    }
  }

  return Panel(
    children: <Widget>[
      const SectionTitle(title: 'Start a workspace', level: 2),
      const BodyText(text: 'You get a join code to share with your team.', size: 15, muted: true),
      Field(label: 'Workspace name', value: name.value, hint: 'Design team', onChanged: (String typed) => name.value = typed, onSubmitted: start),
      DVBox.row(<Widget>[PrimaryButton(label: 'Start workspace', tooltip: 'Create the workspace and get its join code', busy: busy.value, onTap: start)], spacing: 0),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
    ],
  );
}

@DVFunctionalWidget()
Widget _joinWorkspaceForm(BuildContext context) {
  final DVSignal<String> code = context.signal('');
  final DVSignal<bool> busy = context.signal(false);
  final DVSignal<String> problem = context.signal('');

  Future<void> join() async {
    final String? tidy = normaliseJoinCode(code.read());
    if (tidy == null) {
      problem.value = 'A join code is 8 letters and numbers, like K7M3QPX2.';
      return;
    }
    busy.value = true;
    problem.value = '';
    try {
      final Workspace joined = await joinWorkspace(code: tidy);
      if (context.mounted) context.navigateToPage(DVRoutes.workspacesId(id: joined.id));
    } on Object catch (error) {
      problem.value = problemText(error);
    } finally {
      busy.value = false;
    }
  }

  return Panel(
    children: <Widget>[
      const SectionTitle(title: 'Join with a code', level: 2),
      const BodyText(text: 'Ask whoever runs the workspace for its code.', size: 15, muted: true),
      Field(label: 'Join code', value: code.value, hint: 'K7M3QPX2', onChanged: (String typed) => code.value = typed, onSubmitted: join),
      DVBox.row(<Widget>[QuietButton(label: busy.value ? 'Joining…' : 'Join workspace', tooltip: 'Join the workspace with this code', onTap: busy.value ? () {} : join)], spacing: 0),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
    ],
  );
}
