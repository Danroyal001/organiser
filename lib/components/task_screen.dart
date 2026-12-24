// One task on its own page: every field to edit, and delete.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/task_rules.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _taskScreen(BuildContext context, {required String id}) {
  final DVSignal<bool> started = context.signal(false);
  final DVSignal<Task?> task = context.signal<Task?>(null);
  final DVSignal<Project?> project = context.signal<Project?>(null);
  final DVSignal<List<WorkspaceMember>> members = context.signal<List<WorkspaceMember>>(const <WorkspaceMember>[]);
  final DVSignal<String> problem = context.signal('');

  onFirstFrame(context, started, () async {
    try {
      final Task found = await getTask(taskId: id);
      project.value = await getProject(projectId: found.projectId);
      members.value = await workspaceMembers(workspaceId: found.workspaceId);
      task.value = found;
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  });

  final Task? shown = task.value;
  final Project? parent = project.value;
  if (shown == null || parent == null) {
    return PageColumn(maxWidth: 760, children: <Widget>[
      const PageTitle(title: 'Task'),
      if (problem.value.isNotEmpty) Notice(text: problem.value) else const LoadingLine(),
      const RouteLink(label: 'My tasks', to: DVRoutes.today, tooltip: 'Everything assigned to you'),
    ]);
  }
  return PageColumn(maxWidth: 760, children: <Widget>[
    RouteLink(label: parent.name, to: DVRoutes.projects(id: parent.id), tooltip: 'Back to the project’s board', size: 15),
    PageTitle(title: shown.title, lead: 'In ${parent.name}. Added ${shortDay(shown.createdAt)}, last changed ${shortDay(shown.updatedAt)}.'),
    TaskEditor(task: shown, members: members.value, onSaved: (Task saved) => task.value = saved, projectId: parent.id),
  ]);
}

/// A day as "24 Dec 2026".
String shortDay(DateTime moment) {
  const List<String> months = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final DateTime local = moment.toLocal();
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}

@DVFunctionalWidget()
Widget _taskEditor(BuildContext context, {required Task task, required List<WorkspaceMember> members, required ValueChanged<Task> onSaved, required String projectId}) {
  final Palette palette = Palette.of(context);
  final DVSignal<String> title = context.signal(task.title);
  final DVSignal<String> notes = context.signal(task.notes);
  final DVSignal<String> due = context.signal(task.due);
  final DVSignal<String> priority = context.signal(task.priority);
  final DVSignal<String> status = context.signal(task.status);
  final DVSignal<String> assignee = context.signal(task.assigneeId);
  final DVSignal<bool> busy = context.signal(false);
  final DVSignal<String> problem = context.signal('');
  final DVSignal<String> saved = context.signal('');
  final DVSignal<bool> confirmingDelete = context.signal(false);
  final DateTime today = DateTime.now();
  final String? dueProblem = normaliseDueDate(due.value) == null ? 'Write the date as YYYY-MM-DD or DD/MM/YYYY, or pick one below.' : null;

  Future<void> save() async {
    final String? wrong = taskTitleProblem(title.read()) ?? (normaliseDueDate(due.read()) == null ? 'Fix the due date first.' : null);
    if (wrong != null) {
      problem.value = wrong;
      return;
    }
    busy.value = true;
    problem.value = '';
    saved.value = '';
    try {
      final Task result = await updateTask(
        taskId: task.id,
        title: title.read().trim(),
        taskNotes: notes.read(),
        due: normaliseDueDate(due.read()) ?? '',
        priority: priority.read(),
        status: status.read(),
        assigneeId: assignee.read(),
      );
      due.value = result.due;
      saved.value = 'Saved.';
      onSaved(result);
    } on Object catch (error) {
      problem.value = problemText(error);
    } finally {
      busy.value = false;
    }
  }

  Future<void> remove() async {
    try {
      await deleteTask(taskId: task.id);
      if (context.mounted) context.navigateToPage(DVRoutes.projects(id: projectId));
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  }

  final String myId = DV.Auth.currentUser?.id ?? '';
  return DVBox.list(<Widget>[
    Panel(spacing: 0, children: <Widget>[
      Field(label: 'Title', value: title.value, onChanged: (String typed) => title.value = typed),
      Field(label: 'Notes', value: notes.value, hint: 'Links, details, what done looks like', multiline: true, onChanged: (String typed) => notes.value = typed),
      ChoiceRow(label: 'Status', options: <(String, String)>[for (final TaskStatus each in TaskStatus.values) (each.name, each.label)], selected: status.value, onChanged: (String chosen) => status.value = chosen),
      ChoiceRow(label: 'Priority', options: <(String, String)>[for (final TaskPriority each in TaskPriority.values) (each.name, each.label)], selected: priority.value, onChanged: (String chosen) => priority.value = chosen),
      Field(label: 'Due date', value: due.value, hint: 'YYYY-MM-DD, or empty for none', error: dueProblem, onChanged: (String typed) => due.value = typed),
      DVBox.wrapLine(<Widget>[
        for (final QuickDue choice in QuickDue.values) QuietButton(label: choice.label, tooltip: choice == QuickDue.none ? 'Clear the due date' : 'Due ${dueLabel(quickDueDate(choice, today), today).toLowerCase()}', onTap: () => due.value = quickDueDate(choice, today), size: 15),
      ], spacing: 0, modifier: const DVModifier().paddingOnly(bottom: Space.md)),
      if ((normaliseDueDate(due.value) ?? '').isNotEmpty) BodyText(text: 'Due ${dueLabel(normaliseDueDate(due.value)!, today).toLowerCase()} (${dueBucketOf(normaliseDueDate(due.value)!, today).label.toLowerCase()}).', size: 14, muted: true),
      ChoiceRow(
        label: 'Who has it',
        options: <(String, String)>[
          ('', 'Nobody'),
          for (final WorkspaceMember member in members) (member.userId, member.userId == myId ? 'Me' : member.name),
        ],
        selected: assignee.value,
        onChanged: (String chosen) => assignee.value = chosen,
      ),
      DVBox.wrapLine(<Widget>[
        PrimaryButton(label: 'Save task', tooltip: 'Save every change to this task', busy: busy.value, onTap: save),
        if (saved.value.isNotEmpty) DVText(saved.value).modifier(const DVModifier().fontFamily(textFont).fontSize(15).fontWeight(FontWeight.w600).color(palette.success).semanticRole('status')),
      ], spacing: Space.md, crossAlign: DVCrossAlign.center, modifier: const DVModifier().paddingOnly(top: Space.sm)),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
    ]),
    DVBox.wrapLine(<Widget>[
      if (!confirmingDelete.value)
        QuietButton(label: 'Delete task', tooltip: 'Delete this task', color: palette.danger, onTap: () => confirmingDelete.value = true)
      else ...<Widget>[
        QuietButton(label: 'Yes, delete it', tooltip: 'Delete this task for good', color: palette.danger, onTap: remove),
        QuietButton(label: 'Keep it', tooltip: 'Do not delete the task', onTap: () => confirmingDelete.value = false),
      ],
    ], spacing: Space.sm, crossAlign: DVCrossAlign.center),
  ], spacing: Space.lg);
}
