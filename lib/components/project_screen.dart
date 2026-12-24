// One project: its tasks as a board (a column per status) or as a list you
// filter by status and due date, a quick way to add a task, and rename/delete.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/task_rules.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _projectScreen(BuildContext context, {required String id}) {
  final DVSignal<bool> started = context.signal(false);
  final DVSignal<Project?> project = context.signal<Project?>(null);
  final DVSignal<Workspace?> workspace = context.signal<Workspace?>(null);
  final DVSignal<List<Task>> tasks = context.signal<List<Task>>(const <Task>[]);
  final DVSignal<List<WorkspaceMember>> members = context.signal<List<WorkspaceMember>>(const <WorkspaceMember>[]);
  final DVSignal<String> problem = context.signal('');
  final DVSignal<String> view = context.signal(context.dvQuery['view'] == 'list' ? 'list' : 'board');
  final DVSignal<String> statusFilter = context.signal(StatusFilter.open.name);
  final DVSignal<String> dueFilter = context.signal(DueFilter.any.name);
  final DVSignal<bool> renaming = context.signal(false);
  final DVSignal<bool> confirmingDelete = context.signal(false);

  onFirstFrame(context, started, () async {
    try {
      final Project found = await getProject(projectId: id);
      project.value = found;
      workspace.value = await getWorkspace(workspaceId: found.workspaceId);
      members.value = await workspaceMembers(workspaceId: found.workspaceId);
      tasks.value = await projectTasks(projectId: id);
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  });

  Future<void> move(Task task, TaskStatus status) async {
    problem.value = '';
    try {
      final Task moved = await setTaskStatus(taskId: task.id, status: status.name);
      tasks.value = <Task>[for (final Task each in tasks.read()) each.id == moved.id ? moved : each];
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  }

  Future<void> removeProjectNow() async {
    try {
      await deleteProject(projectId: id);
      final Workspace? parent = workspace.read();
      if (context.mounted) context.navigateToPage(parent == null ? DVRoutes.workspaces : DVRoutes.workspacesId(id: parent.id));
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  }

  final Project? shown = project.value;
  if (shown == null) {
    return PageColumn(children: <Widget>[
      const PageTitle(title: 'Project'),
      if (problem.value.isNotEmpty) Notice(text: problem.value) else const LoadingLine(),
      const RouteLink(label: 'All workspaces', to: DVRoutes.workspaces, tooltip: 'Back to your workspaces'),
    ]);
  }
  final Palette palette = Palette.of(context);
  final DateTime today = DateTime.now();
  final Workspace? parent = workspace.value;
  final int open = tasks.value.where((Task task) => statusFrom(task.status) != TaskStatus.done).length;

  return PageColumn(
    maxWidth: 1240,
    children: <Widget>[
      if (parent != null) RouteLink(label: parent.name, to: DVRoutes.workspacesId(id: parent.id), tooltip: 'Back to the workspace', size: 15),
      PageTitle(title: shown.name, lead: '$open open of ${tasks.value.length} task${tasks.value.length == 1 ? '' : 's'}.'),
      DVBox.wrapLine(<Widget>[
        ChoiceRow(
          label: 'View',
          options: const <(String, String)>[('board', 'Board'), ('list', 'List')],
          selected: view.value,
          onChanged: (String chosen) => view.value = chosen,
        ),
        if (!renaming.value) QuietButton(label: 'Rename', tooltip: 'Change the project’s name', onTap: () => renaming.value = true, size: 15),
        if (!confirmingDelete.value)
          QuietButton(label: 'Delete project', tooltip: 'Delete this project and all its tasks', color: palette.danger, onTap: () => confirmingDelete.value = true, size: 15)
        else ...<Widget>[
          QuietButton(label: 'Yes, delete it and its ${tasks.value.length} tasks', tooltip: 'This cannot be undone', color: palette.danger, onTap: removeProjectNow, size: 15),
          QuietButton(label: 'Keep it', tooltip: 'Do not delete the project', onTap: () => confirmingDelete.value = false, size: 15),
        ],
      ], spacing: Space.lg, crossAlign: DVCrossAlign.end),
      if (renaming.value)
        RenameForm(
          label: 'Project name',
          current: shown.name,
          onCancel: () => renaming.value = false,
          onSave: (String name) async {
            project.value = await renameProject(projectId: id, name: name);
            renaming.value = false;
          },
        ),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
      QuickAddTask(
        projectId: id,
        members: members.value,
        onAdded: (Task added) => tasks.value = <Task>[...tasks.read(), added],
      ),
      if (view.value == 'board')
        BoardView(tasks: tasks.value, today: today, onMove: move)
      else
        TaskListView(
          tasks: tasks.value,
          today: today,
          statusFilter: statusFilter.value,
          dueFilter: dueFilter.value,
          onStatusFilter: (String chosen) => statusFilter.value = chosen,
          onDueFilter: (String chosen) => dueFilter.value = chosen,
          onMove: move,
        ),
    ],
  );
}

/// The board: To do, Doing and Done side by side (stacked on a phone).
@DVFunctionalWidget()
Widget _boardView(BuildContext context, {required List<Task> tasks, required DateTime today, required Future<void> Function(Task task, TaskStatus status) onMove}) {
  final Palette palette = Palette.of(context);
  final bool wide = MediaQuery.sizeOf(context).width >= 900;
  final Map<TaskStatus, List<Task>> columns = boardColumns(tasks, factsOf);
  return DVBox.grid(<Widget>[
    for (final TaskStatus status in TaskStatus.values)
      DVBox.list(<Widget>[
        DVBox.row(<Widget>[
          SectionTitle(title: status.label, level: 2, size: 18),
          DVText('${columns[status]!.length}').modifier(const DVModifier().fontFamily(textFont).fontSize(14).fontWeight(FontWeight.w600).color(palette.muted).paddingOnly(top: Space.xl, bottom: Space.sm)),
        ], spacing: Space.sm, crossAlign: DVCrossAlign.end),
        if (columns[status]!.isEmpty) BodyText(text: status == TaskStatus.done ? 'Nothing finished yet.' : 'Nothing here.', size: 15, muted: true),
        for (final Task task in columns[status]!) TaskCard(task: task, today: today, onMove: onMove),
      ], spacing: Space.sm, modifier: const DVModifier().backgroundColor(palette.sunken).rounded(12).paddingSymmetric(horizontal: Space.md, vertical: Space.xs).paddingOnly(bottom: Space.md)),
  ], columns: wide ? 3 : 1, spacing: Space.lg, modifier: const DVModifier().paddingOnly(top: Space.lg));
}

/// What a task can move to from [status]: (target, button label, hint).
List<(TaskStatus, String, String)> movesFrom(TaskStatus status) => switch (status) {
      TaskStatus.todo => <(TaskStatus, String, String)>[(TaskStatus.doing, 'Start', 'Move to Doing'), (TaskStatus.done, 'Done', 'Mark it done')],
      TaskStatus.doing => <(TaskStatus, String, String)>[(TaskStatus.todo, 'Back to To do', 'Move back to To do'), (TaskStatus.done, 'Done', 'Mark it done')],
      TaskStatus.done => <(TaskStatus, String, String)>[(TaskStatus.todo, 'Reopen', 'Move back to To do')],
    };

/// A task on the board: its title (a link to the task), tags and moves.
@DVFunctionalWidget()
Widget _taskCard(BuildContext context, {required Task task, required DateTime today, required Future<void> Function(Task task, TaskStatus status) onMove}) {
  final Palette palette = Palette.of(context);
  final TaskStatus status = statusFrom(task.status) ?? TaskStatus.todo;
  final List<Widget> tags = taskTags(task, today);
  return DVBox.list(<Widget>[
    DVNavLink(
      to: DVRoutes.tasks(id: task.id),
      preview: DVLinkPreview.none,
      semanticLabel: 'Open task ${task.title}',
      child: DVText(task.title).modifier(
        const DVModifier().fontFamily(textFont).fontSize(16).fontWeight(FontWeight.w600).lineHeight(1.35).color(palette.ink).decoration(status == TaskStatus.done ? TextDecoration.lineThrough : TextDecoration.none).tooltip('Open and edit this task'),
      ),
    ),
    if (tags.isNotEmpty) DVBox.wrapLine(tags, spacing: Space.xs),
    DVBox.wrapLine(<Widget>[
      for (final (TaskStatus target, String label, String hint) in movesFrom(status)) QuietButton(label: label, tooltip: '$hint: ${task.title}', onTap: () => onMove(task, target), size: 14),
    ], spacing: 0),
  ], spacing: Space.sm, modifier: const DVModifier().backgroundColor(palette.surface).rounded(10).border(Border.all(color: palette.rule)).paddingOnly(left: Space.md, right: Space.sm, top: Space.md));
}

/// The list: every task in one column, filtered by status and due date.
@DVFunctionalWidget()
Widget _taskListView(
  BuildContext context, {
  required List<Task> tasks,
  required DateTime today,
  required String statusFilter,
  required String dueFilter,
  required ValueChanged<String> onStatusFilter,
  required ValueChanged<String> onDueFilter,
  required Future<void> Function(Task task, TaskStatus status) onMove,
}) {
  final Palette palette = Palette.of(context);
  final StatusFilter status = StatusFilter.values.firstWhere((StatusFilter each) => each.name == statusFilter, orElse: () => StatusFilter.open);
  final DueFilter due = DueFilter.values.firstWhere((DueFilter each) => each.name == dueFilter, orElse: () => DueFilter.any);
  final List<Task> shown = filterTasks(sortTasks(tasks, factsOf), factsOf, status: status, due: due, today: today);
  return DVBox.list(<Widget>[
    ChoiceRow(label: 'Show status', options: <(String, String)>[for (final StatusFilter each in StatusFilter.values) (each.name, each.label)], selected: status.name, onChanged: onStatusFilter),
    ChoiceRow(label: 'Show due', options: <(String, String)>[for (final DueFilter each in DueFilter.values) (each.name, each.label)], selected: due.name, onChanged: onDueFilter),
    BodyText(text: '${shown.length} of ${tasks.length} task${tasks.length == 1 ? '' : 's'} shown', size: 14, muted: true),
    if (shown.isEmpty) const BodyText(text: 'No task matches these filters.', muted: true),
    for (final Task task in shown) TaskRow(task: task, today: today, onMove: onMove),
  ], spacing: Space.sm, modifier: const DVModifier().paddingOnly(top: Space.lg).color(palette.ink));
}

/// A task as one line: a done/reopen button, its title (a link), its tags.
@DVFunctionalWidget()
Widget _taskRow(BuildContext context, {required Task task, required DateTime today, required Future<void> Function(Task task, TaskStatus status) onMove, String where = ''}) {
  final Palette palette = Palette.of(context);
  final TaskStatus status = statusFrom(task.status) ?? TaskStatus.todo;
  final bool done = status == TaskStatus.done;
  return DVBox.row(<Widget>[
    DVText(done ? '✓' : '').modifier(
      const DVModifier()
          .fontFamily(textFont)
          .fontSize(16)
          .fontWeight(FontWeight.w700)
          .color(palette.onAction)
          .backgroundColor(done ? palette.action : palette.surface)
          .border(Border.all(color: done ? palette.action : palette.muted, width: 2))
          .rounded(6)
          .width(28)
          .height(28)
          .align(Alignment.center)
          .minimumTapTarget()
          .semanticLabel(done ? 'Done: ${task.title}. Reopen it' : 'Not done: ${task.title}. Mark it done')
          .tooltip(done ? 'Reopen this task' : 'Mark this task done')
          .onTap(() => onMove(task, done ? TaskStatus.todo : TaskStatus.done)),
    ),
    DVBox(
      DVBox.list(<Widget>[
        DVNavLink(
          to: DVRoutes.tasks(id: task.id),
          preview: DVLinkPreview.none,
          semanticLabel: 'Open task ${task.title}',
          child: DVText(task.title).modifier(
            const DVModifier().fontFamily(textFont).fontSize(16).fontWeight(FontWeight.w600).lineHeight(1.35).color(done ? palette.muted : palette.ink).decoration(done ? TextDecoration.lineThrough : TextDecoration.none).tooltip('Open and edit this task'),
          ),
        ),
        DVBox.wrapLine(<Widget>[
          if (status == TaskStatus.doing) const Tag(text: 'Doing'),
          if (where.isNotEmpty) Tag(text: where),
          ...taskTags(task, today),
        ], spacing: Space.xs),
      ], spacing: Space.xs),
      const DVModifier().fill(),
    ),
  ], spacing: Space.md, crossAlign: DVCrossAlign.start, modifier: const DVModifier().backgroundColor(palette.surface).rounded(10).border(Border.all(color: palette.rule)).padding(Space.md));
}

/// Adds a task: a title, and optionally a due day and who has it.
@DVFunctionalWidget()
Widget _quickAddTask(BuildContext context, {required String projectId, required List<WorkspaceMember> members, required ValueChanged<Task> onAdded}) {
  final DVSignal<String> title = context.signal('');
  final DVSignal<String> due = context.signal('');
  final DVSignal<String> assignee = context.signal('');
  final DVSignal<bool> busy = context.signal(false);
  final DVSignal<String> problem = context.signal('');
  final DateTime today = DateTime.now();

  Future<void> add() async {
    final String? wrong = taskTitleProblem(title.read());
    if (wrong != null) {
      problem.value = wrong;
      return;
    }
    busy.value = true;
    problem.value = '';
    try {
      final Task added = await createTask(projectId: projectId, title: title.read().trim(), due: due.read(), priority: TaskPriority.normal.name, status: TaskStatus.todo.name, assigneeId: assignee.read());
      onAdded(added);
      title.value = '';
    } on Object catch (error) {
      problem.value = problemText(error);
    } finally {
      busy.value = false;
    }
  }

  final String myId = DV.Auth.currentUser?.id ?? '';
  return DVBox(
    Panel(spacing: 0, padding: Space.lg, children: <Widget>[
      const SectionTitle(title: 'Add a task', level: 2, size: 18),
      Field(label: 'Task title', value: title.value, hint: 'Send the invoice', onChanged: (String typed) => title.value = typed, onSubmitted: add),
      ChoiceRow(
        label: 'Due',
        options: <(String, String)>[for (final QuickDue choice in QuickDue.values) (quickDueDate(choice, today), choice.label)],
        selected: due.value,
        onChanged: (String chosen) => due.value = chosen,
      ),
      if (members.isNotEmpty)
        ChoiceRow(
          label: 'Who has it',
          options: <(String, String)>[
            ('', 'Nobody yet'),
            for (final WorkspaceMember member in members) (member.userId, member.userId == myId ? 'Me' : member.name),
          ],
          selected: assignee.value,
          onChanged: (String chosen) => assignee.value = chosen,
        ),
      DVBox.row(<Widget>[PrimaryButton(label: 'Add task', tooltip: 'Add the task to To do', busy: busy.value, onTap: add)], spacing: 0),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
    ]),
    const DVModifier().maxWidth(720),
  );
}
