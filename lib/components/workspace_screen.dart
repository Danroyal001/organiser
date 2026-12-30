// One workspace: its projects, its join code, the people in it, and (for the
// owner) its name.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/workspace_rules.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _workspaceScreen(BuildContext context, {required String id}) {
  final Palette palette = Palette.of(context);
  final DVSignal<bool> started = context.signal(false);
  final DVSignal<Workspace?> workspace = context.signal<Workspace?>(null);
  final DVSignal<List<WorkspaceMember>> members = context.signal<List<WorkspaceMember>>(const <WorkspaceMember>[]);
  final DVSignal<List<Project>> projects = context.signal<List<Project>>(const <Project>[]);
  final DVSignal<String> problem = context.signal('');
  final DVSignal<bool> renaming = context.signal(false);

  Future<void> load() async {
    try {
      workspace.value = await getWorkspace(workspaceId: id);
      members.value = await workspaceMembers(workspaceId: id);
      projects.value = await workspaceProjects(workspaceId: id);
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  }

  onFirstFrame(context, started, load);
  final Workspace? shown = workspace.value;
  if (shown == null) {
    return PageColumn(maxWidth: 1040, children: <Widget>[
      const PageTitle(title: 'Workspace'),
      if (problem.value.isNotEmpty) Notice(text: problem.value) else const LoadingLine(),
      const RouteLink(label: 'All workspaces', to: DVRoutes.workspaces, tooltip: 'Back to your workspaces'),
    ]);
  }
  final String myId = DV.Auth.currentUser?.id ?? '';
  final WorkspaceMember? me = members.value.where((WorkspaceMember member) => member.userId == myId).firstOrNull;
  final bool owner = mayRenameWorkspace(me?.role ?? '');
  final bool wide = MediaQuery.sizeOf(context).width >= 900;

  final Widget projectsColumn = DVBox.list(<Widget>[
    const SectionTitle(title: 'Projects', level: 2),
    if (projects.value.isEmpty) const BodyText(text: 'No projects yet. A project holds a list of tasks: a launch, a client, a week.', muted: true),
    for (final Project project in projects.value)
      DVNavLink(
        to: DVRoutes.projects(id: project.id),
        preview: DVLinkPreview.none,
        semanticLabel: 'Open project ${project.name}',
        child: DVBox.row(<Widget>[
          DVText(project.name).modifier(const DVModifier().fontFamily(displayFont).fontSize(18).fontWeight(FontWeight.w700).color(palette.ink)),
          const DVText('Open board').modifier(const DVModifier().fontFamily(textFont).fontSize(14).fontWeight(FontWeight.w600).color(palette.link)),
        ], align: DVAlign.spaceBetween, crossAlign: DVCrossAlign.center, modifier: const DVModifier().backgroundColor(palette.surface).rounded(12).border(Border.all(color: palette.rule)).padding(Space.lg).tooltip('Open ${project.name}')),
      ),
    NewProjectForm(workspaceId: id, onMade: (Project made) => context.navigateToPage(DVRoutes.projects(id: made.id))),
  ], spacing: Space.md);

  final Widget sideColumn = DVBox.list(<Widget>[
    Panel(children: <Widget>[
      const SectionTitle(title: 'Invite people', level: 2, size: 19),
      const BodyText(text: 'Share this code. Anyone signed in to Organiser can join with it from the Workspaces page.', size: 15, muted: true),
      DVText(shown.joinCode).modifier(const DVModifier().fontFamily(displayFont).fontSize(28).fontWeight(FontWeight.w700).letterSpacing(4).color(palette.onHighlight).backgroundColor(palette.highlight).rounded(8).paddingSymmetric(horizontal: Space.lg, vertical: Space.sm).semanticLabel('Join code ${shown.joinCode.split('').join(' ')}')),
    ]),
    Panel(spacing: Space.sm, children: <Widget>[
      SectionTitle(title: 'People (${members.value.length})', level: 2, size: 19),
      for (final WorkspaceMember member in members.value)
        DVBox.list(<Widget>[
          BodyText(text: member.userId == myId ? '${member.name} (you)' : member.name, size: 15, bold: true),
          BodyText(text: '${member.role == WorkspaceRole.owner.name ? 'Owner' : 'Member'} · ${member.email}', size: 14, muted: true),
        ], spacing: 0),
    ]),
  ], spacing: Space.lg);

  return PageColumn(
    maxWidth: 1120,
    children: <Widget>[
      const RouteLink(label: 'All workspaces', to: DVRoutes.workspaces, tooltip: 'Back to your workspaces', size: 15),
      PageTitle(title: shown.name, lead: owner ? 'You own this workspace.' : 'Owned by ${shown.ownerName}.'),
      if (owner && !renaming.value) DVBox.row(<Widget>[QuietButton(label: 'Rename workspace', tooltip: 'Change the workspace’s name', onTap: () => renaming.value = true)], spacing: 0),
      if (owner && renaming.value)
        RenameForm(
          label: 'Workspace name',
          current: shown.name,
          onCancel: () => renaming.value = false,
          onSave: (String name) async {
            workspace.value = await renameWorkspace(workspaceId: id, name: name);
            renaming.value = false;
          },
        ),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
      if (wide)
        DVBox.row(<Widget>[
          DVBox(projectsColumn, const DVModifier().fill()),
          DVBox(sideColumn, const DVModifier().width(360)),
        ], spacing: Space.x2, crossAlign: DVCrossAlign.start)
      else
        DVBox.list(<Widget>[projectsColumn, sideColumn], spacing: Space.x2),
    ],
  );
}

@DVFunctionalWidget()
Widget _newProjectForm(BuildContext context, {required String workspaceId, required ValueChanged<Project> onMade}) {
  final DVSignal<String> name = context.signal('');
  final DVSignal<bool> busy = context.signal(false);
  final DVSignal<String> problem = context.signal('');

  Future<void> make() async {
    final String? wrong = projectNameProblem(name.read());
    if (wrong != null) {
      problem.value = wrong;
      return;
    }
    busy.value = true;
    problem.value = '';
    try {
      final Project made = await createProject(workspaceId: workspaceId, name: name.read().trim());
      onMade(made);
    } on Object catch (error) {
      problem.value = problemText(error);
    } finally {
      busy.value = false;
    }
  }

  return Panel(children: <Widget>[
    const SectionTitle(title: 'New project', level: 3, size: 18),
    Field(label: 'Project name', value: name.value, hint: 'Website relaunch', onChanged: (String typed) => name.value = typed, onSubmitted: make),
    DVBox.row(<Widget>[PrimaryButton(label: 'Create project', tooltip: 'Create the project and open its board', busy: busy.value, onTap: make)], spacing: 0),
    if (problem.value.isNotEmpty) Notice(text: problem.value),
  ]);
}

/// A name field with Save and Cancel, for renaming a workspace or a project.
@DVFunctionalWidget()
Widget _renameForm(BuildContext context, {required String label, required String current, required Future<void> Function(String name) onSave, required VoidCallback onCancel}) {
  final DVSignal<String> name = context.signal(current);
  final DVSignal<bool> busy = context.signal(false);
  final DVSignal<String> problem = context.signal('');

  Future<void> save() async {
    final String? wrong = projectNameProblem(name.read())?.replaceAll('project', 'name');
    if (wrong != null) {
      problem.value = wrong;
      return;
    }
    busy.value = true;
    problem.value = '';
    try {
      await onSave(name.read().trim());
    } on Object catch (error) {
      problem.value = problemText(error);
    } finally {
      busy.value = false;
    }
  }

  return DVBox.list(<Widget>[
    Field(label: label, value: name.value, onChanged: (String typed) => name.value = typed, onSubmitted: save),
    DVBox.wrapLine(<Widget>[
      PrimaryButton(label: 'Save name', tooltip: 'Save the new name', busy: busy.value, onTap: save),
      QuietButton(label: 'Cancel', tooltip: 'Keep the old name', onTap: onCancel),
    ], spacing: Space.sm, crossAlign: DVCrossAlign.center),
    if (problem.value.isNotEmpty) Notice(text: problem.value),
  ], spacing: 0, modifier: const DVModifier().maxWidth(520).paddingOnly(bottom: Space.lg));
}
