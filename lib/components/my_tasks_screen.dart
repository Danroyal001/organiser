// My tasks: everything assigned to you in every workspace, open work grouped
// by when it is due, today first after anything overdue.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/task_rules.dart';
import 'task_screen.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _myTasksScreen(BuildContext context) {
  final DVSignal<bool> started = context.signal(false);
  final DVSignal<List<Task>?> tasks = context.signal<List<Task>?>(null);
  final DVSignal<Map<String, String>> projectNames = context.signal<Map<String, String>>(const <String, String>{});
  final DVSignal<String> problem = context.signal('');
  final DVSignal<bool> showDone = context.signal(false);

  onFirstFrame(context, started, () async {
    try {
      final List<Project> projects = await myProjects();
      projectNames.value = <String, String>{for (final Project project in projects) project.id: project.name};
      tasks.value = await myTasks();
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  });

  Future<void> move(Task task, TaskStatus status) async {
    problem.value = '';
    try {
      final Task moved = await setTaskStatus(taskId: task.id, status: status.name);
      tasks.value = <Task>[for (final Task each in tasks.read() ?? const <Task>[]) each.id == moved.id ? moved : each];
    } on Object catch (error) {
      problem.value = problemText(error);
    }
  }

  final DateTime today = DateTime.now();
  final List<Task>? mine = tasks.value;
  final Map<DueBucket, List<Task>> groups = mine == null ? const <DueBucket, List<Task>>{} : groupForMyTasks(mine, factsOf, today);
  final List<Task> finished = <Task>[
    for (final Task task in mine ?? const <Task>[])
      if (statusFrom(task.status) == TaskStatus.done) task,
  ];
  final int dueToday = groups[DueBucket.today]?.length ?? 0;
  final int overdue = groups[DueBucket.overdue]?.length ?? 0;
  final String summary = mine == null
      ? 'Everything assigned to you, in every workspace.'
      : '${shortDay(today)}. ${dueToday == 0 ? 'Nothing due today' : '$dueToday due today'}${overdue == 0 ? '' : ', $overdue overdue'}.';
  return PageColumn(
    maxWidth: 880,
    children: <Widget>[
      PageTitle(title: 'My tasks', lead: summary),
      if (problem.value.isNotEmpty) Notice(text: problem.value),
      if (mine == null && problem.value.isEmpty) const LoadingLine(),
      if (mine != null && groups.isEmpty)
        const Panel(children: <Widget>[
          BodyText(text: 'Nothing open is assigned to you. Open a project and pick “Me” under “Who has it” when you add a task.', muted: true),
          RouteLink(label: 'Go to your workspaces', to: DVRoutes.workspaces, tooltip: 'Your workspaces and their projects'),
        ]),
      for (final MapEntry<DueBucket, List<Task>> group in groups.entries) ...<Widget>[
        SectionTitle(title: '${group.key.label} (${group.value.length})', level: 2, size: 19),
        DVBox.list(<Widget>[
          for (final Task task in group.value) TaskRow(task: task, today: today, onMove: move, where: projectNames.value[task.projectId] ?? ''),
        ], spacing: Space.sm),
      ],
      if (finished.isNotEmpty) ...<Widget>[
        DVBox.row(<Widget>[
          QuietButton(label: showDone.value ? 'Hide ${finished.length} done' : 'Show ${finished.length} done', tooltip: 'Tasks assigned to you that are finished', onTap: () => showDone.value = !showDone.read()),
        ], spacing: 0, modifier: const DVModifier().paddingOnly(top: Space.lg)),
        if (showDone.value)
          DVBox.list(<Widget>[
            for (final Task task in sortTasks(finished, factsOf)) TaskRow(task: task, today: today, onMove: move, where: projectNames.value[task.projectId] ?? ''),
          ], spacing: Space.sm),
      ],
    ],
  );
}
