// The server's side of Organiser: who is asking, which workspace they are in,
// and the records each action writes. The backend functions are thin calls
// into this, and every one checks membership first.
import 'dart:math' as math;

import 'package:dartvel_core/dartvel.dart';

import '../dartvel_client/dartvel_server.dart';
import '../services/task_rules.dart';
import '../services/workspace_rules.dart';

final math.Random _random = math.Random.secure();

String _newId() => '${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}${_random.nextInt(1 << 30).toRadixString(36)}';

/// The person behind [context], or a refusal asking them to sign in.
Future<AuthUser> signedIn(DVContext context) async {
  final DVSessionPrincipal? principal = context.session;
  if (principal != null) {
    final Object? user = principal.user;
    if (user is AuthUser) return user;
    final AuthUser? found = await DVAuthEndpoints.accountDirectory?.userById(principal.userId);
    if (found != null) return found;
  }
  throw const DVRefusal('Sign in first.', status: 401);
}

String displayName(AuthUser user) => (user.name ?? '').trim().isNotEmpty ? user.name!.trim() : user.email.split('@').first;

Future<WorkspaceMember?> membershipOf(String workspaceId, String userId) => WorkspaceMember.find('$workspaceId:$userId');

/// The workspace and [user]'s place in it, or a refusal.
Future<(Workspace, WorkspaceMember)> memberOrRefuse(String workspaceId, AuthUser user) async {
  final Workspace? workspace = await Workspace.find(workspaceId);
  final WorkspaceMember? membership = await membershipOf(workspaceId, user.id);
  if (workspace == null || membership == null) throw const DVRefusal('You are not in that workspace.', status: 403);
  return (workspace, membership);
}

Future<Project> _projectOrRefuse(String projectId, AuthUser user) async {
  final Project? project = await Project.find(projectId);
  if (project == null) throw const DVRefusal('That project no longer exists.', status: 404);
  await memberOrRefuse(project.workspaceId, user);
  return project;
}

Future<Task> _taskOrRefuse(String taskId, AuthUser user) async {
  final Task? task = await Task.find(taskId);
  if (task == null) throw const DVRefusal('That task no longer exists.', status: 404);
  await memberOrRefuse(task.workspaceId, user);
  return task;
}

Future<Workspace?> _workspaceByCode(String code) async {
  for (final Workspace workspace in await Workspace.all()) {
    if (workspace.joinCode == code) return workspace;
  }
  return null;
}

/// Someone starts a workspace; they own it and are its first member.
Future<Workspace> startWorkspace(AuthUser owner, String name) async {
  final String? problem = workspaceNameProblem(name);
  if (problem != null) throw DVRefusal(problem);
  String code = newJoinCode();
  while ((await _workspaceByCode(code)) != null) {
    code = newJoinCode();
  }
  final DateTime now = DateTime.now().toUtc();
  final Workspace workspace = await Workspace(id: _newId(), name: name.trim(), joinCode: code, ownerId: owner.id, ownerName: displayName(owner), createdAt: now).save();
  await WorkspaceMember(id: '${workspace.id}:${owner.id}', workspaceId: workspace.id, userId: owner.id, name: displayName(owner), email: owner.email, role: WorkspaceRole.owner.name, joinedAt: now).save();
  return workspace;
}

/// The owner renames a workspace.
Future<Workspace> renameWorkspaceAs(AuthUser user, String workspaceId, String name) async {
  final (Workspace workspace, WorkspaceMember me) = await memberOrRefuse(workspaceId, user);
  if (!mayRenameWorkspace(me.role)) throw const DVRefusal('Only the workspace owner can rename it.', status: 403);
  final String? problem = workspaceNameProblem(name);
  if (problem != null) throw DVRefusal(problem);
  return workspace.copyWith(name: name.trim()).save();
}

/// Someone joins with the code. Joining again changes nothing.
Future<Workspace> joinWithCode(AuthUser user, String code) async {
  final String? tidy = normaliseJoinCode(code);
  if (tidy == null) throw const DVRefusal('A join code is 8 letters and numbers, like K7M3QPX2.');
  final Workspace? workspace = await _workspaceByCode(tidy);
  if (workspace == null) throw DVRefusal('No workspace has the code $tidy. Check it with whoever invited you.');
  if (await membershipOf(workspace.id, user.id) == null) {
    await WorkspaceMember(
      id: '${workspace.id}:${user.id}',
      workspaceId: workspace.id,
      userId: user.id,
      name: displayName(user),
      email: user.email,
      role: WorkspaceRole.member.name,
      joinedAt: DateTime.now().toUtc(),
    ).save();
  }
  return workspace;
}

/// The workspaces [user] is in, newest first.
Future<List<Workspace>> workspacesOf(AuthUser user) async {
  final List<Workspace> found = <Workspace>[];
  for (final WorkspaceMember membership in await WorkspaceMember.all()) {
    if (membership.userId != user.id) continue;
    final Workspace? workspace = await Workspace.find(membership.workspaceId);
    if (workspace != null) found.add(workspace);
  }
  found.sort((Workspace first, Workspace second) => second.createdAt.compareTo(first.createdAt));
  return found;
}

Future<Workspace> workspaceFor(AuthUser user, String workspaceId) async => (await memberOrRefuse(workspaceId, user)).$1;

/// Everyone in a workspace, the owner first, then by name.
Future<List<WorkspaceMember>> membersOf(AuthUser user, String workspaceId) async {
  await memberOrRefuse(workspaceId, user);
  return <WorkspaceMember>[
    for (final WorkspaceMember member in await WorkspaceMember.all())
      if (member.workspaceId == workspaceId) member,
  ]..sort((WorkspaceMember first, WorkspaceMember second) {
      if (first.role != second.role) return first.role == WorkspaceRole.owner.name ? -1 : 1;
      return first.name.toLowerCase().compareTo(second.name.toLowerCase());
    });
}

/// A workspace's projects, by name.
Future<List<Project>> projectsOf(AuthUser user, String workspaceId) async {
  await memberOrRefuse(workspaceId, user);
  return <Project>[
    for (final Project project in await Project.all())
      if (project.workspaceId == workspaceId) project,
  ]..sort((Project first, Project second) => first.name.toLowerCase().compareTo(second.name.toLowerCase()));
}

/// Every project in every workspace [user] is in.
Future<List<Project>> allProjectsOf(AuthUser user) async {
  final Set<String> mine = <String>{for (final Workspace workspace in await workspacesOf(user)) workspace.id};
  return <Project>[
    for (final Project project in await Project.all())
      if (mine.contains(project.workspaceId)) project,
  ];
}

Future<Project> startProject(AuthUser user, String workspaceId, String name) async {
  await memberOrRefuse(workspaceId, user);
  final String? problem = projectNameProblem(name);
  if (problem != null) throw DVRefusal(problem);
  return Project(id: _newId(), workspaceId: workspaceId, name: name.trim(), createdBy: user.id, createdAt: DateTime.now().toUtc()).save();
}

Future<Project> projectFor(AuthUser user, String projectId) => _projectOrRefuse(projectId, user);

Future<Project> renameProjectAs(AuthUser user, String projectId, String name) async {
  final Project project = await _projectOrRefuse(projectId, user);
  final String? problem = projectNameProblem(name);
  if (problem != null) throw DVRefusal(problem);
  return project.copyWith(name: name.trim()).save();
}

/// Deletes a project and every task in it.
Future<void> removeProject(AuthUser user, String projectId) async {
  final Project project = await _projectOrRefuse(projectId, user);
  for (final Task task in await Task.all()) {
    if (task.projectId == project.id) await task.destroy();
  }
  await project.destroy();
}

Future<List<Task>> tasksOf(AuthUser user, String projectId) async {
  final Project project = await _projectOrRefuse(projectId, user);
  return <Task>[
    for (final Task task in await Task.all())
      if (task.projectId == project.id) task,
  ];
}

/// The tasks assigned to [user] in every workspace they are still in.
Future<List<Task>> tasksAssignedTo(AuthUser user) async {
  final Set<String> mine = <String>{for (final Workspace workspace in await workspacesOf(user)) workspace.id};
  return <Task>[
    for (final Task task in await Task.all())
      if (task.assigneeId == user.id && mine.contains(task.workspaceId)) task,
  ];
}

Future<Task> taskFor(AuthUser user, String taskId) => _taskOrRefuse(taskId, user);

/// The assignee's id and name, checked to be in the workspace; empty for nobody.
Future<(String, String)> _assignee(String workspaceId, String assigneeId) async {
  if (assigneeId.trim().isEmpty) return ('', '');
  final WorkspaceMember? member = await membershipOf(workspaceId, assigneeId.trim());
  if (member == null) throw const DVRefusal('Assign the task to someone in this workspace.');
  return (member.userId, member.name);
}

String _checkedDue(String due) {
  final String? tidy = normaliseDueDate(due);
  if (tidy == null) throw const DVRefusal('Write the due date as YYYY-MM-DD or DD/MM/YYYY, or leave it empty.');
  return tidy;
}

String _checkedPriority(String priority) {
  final TaskPriority? known = priorityFrom(priority);
  if (known == null) throw const DVRefusal('Priority is low, normal, high or urgent.');
  return known.name;
}

String _checkedStatus(String status) {
  final TaskStatus? known = statusFrom(status);
  if (known == null) throw const DVRefusal('Status is to do, doing or done.');
  return known.name;
}

/// Adds a task to a project.
Future<Task> addTask(AuthUser user, {required String projectId, required String title, required String due, required String priority, required String status, required String assigneeId}) async {
  final Project project = await _projectOrRefuse(projectId, user);
  final String? problem = taskTitleProblem(title);
  if (problem != null) throw DVRefusal(problem);
  final (String assignedId, String assignedName) = await _assignee(project.workspaceId, assigneeId);
  final DateTime now = DateTime.now().toUtc();
  return Task(
    id: _newId(),
    workspaceId: project.workspaceId,
    projectId: project.id,
    title: title.trim(),
    due: _checkedDue(due),
    priority: _checkedPriority(priority),
    status: _checkedStatus(status),
    assigneeId: assignedId,
    assigneeName: assignedName,
    createdBy: user.id,
    createdAt: now,
    updatedAt: now,
  ).save();
}

/// Saves every field of a task.
Future<Task> changeTask(AuthUser user, {required String taskId, required String title, required String notes, required String due, required String priority, required String status, required String assigneeId}) async {
  final Task task = await _taskOrRefuse(taskId, user);
  final String? problem = taskTitleProblem(title);
  if (problem != null) throw DVRefusal(problem);
  if (notes.length > 10000) throw const DVRefusal('Keep the notes under 10,000 characters.');
  final (String assignedId, String assignedName) = await _assignee(task.workspaceId, assigneeId);
  return task
      .copyWith(
        title: title.trim(),
        notes: notes.trim(),
        due: _checkedDue(due),
        priority: _checkedPriority(priority),
        status: _checkedStatus(status),
        assigneeId: assignedId,
        assigneeName: assignedName,
        updatedAt: DateTime.now().toUtc(),
      )
      .save();
}

/// Moves a task to another status column.
Future<Task> moveTask(AuthUser user, String taskId, String status) async {
  final Task task = await _taskOrRefuse(taskId, user);
  return task.copyWith(status: _checkedStatus(status), updatedAt: DateTime.now().toUtc()).save();
}

Future<void> removeTask(AuthUser user, String taskId) async {
  final Task task = await _taskOrRefuse(taskId, user);
  await task.destroy();
}
