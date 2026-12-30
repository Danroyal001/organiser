// Every record is written and read through the backend functions in
// lib/backend/functions, which check workspace membership. The data API is
// closed, so nobody can list another team's tasks or members directly.
import 'package:dartvel_core/dartvel.dart';

import '../dartvel_client/dartvel_server.dart';

@DVPolicy(Workspace)
class WorkspacePolicy {
  bool viewAny(AuthUser? user, Workspace? workspace) => false;
  bool view(AuthUser? user, Workspace? workspace) => false;
  bool create(AuthUser? user, Workspace? workspace) => false;
  bool update(AuthUser? user, Workspace? workspace) => false;
  bool delete(AuthUser? user, Workspace? workspace) => false;
}

@DVPolicy(WorkspaceMember)
class WorkspaceMemberPolicy {
  bool viewAny(AuthUser? user, WorkspaceMember? member) => false;
  bool view(AuthUser? user, WorkspaceMember? member) => false;
  bool create(AuthUser? user, WorkspaceMember? member) => false;
  bool update(AuthUser? user, WorkspaceMember? member) => false;
  bool delete(AuthUser? user, WorkspaceMember? member) => false;
}

@DVPolicy(Project)
class ProjectPolicy {
  bool viewAny(AuthUser? user, Project? project) => false;
  bool view(AuthUser? user, Project? project) => false;
  bool create(AuthUser? user, Project? project) => false;
  bool update(AuthUser? user, Project? project) => false;
  bool delete(AuthUser? user, Project? project) => false;
}

@DVPolicy(Task)
class TaskPolicy {
  bool viewAny(AuthUser? user, Task? task) => false;
  bool view(AuthUser? user, Task? task) => false;
  bool create(AuthUser? user, Task? task) => false;
  bool update(AuthUser? user, Task? task) => false;
  bool delete(AuthUser? user, Task? task) => false;
}
