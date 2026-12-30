// ignore_for_file: unused_element_parameter
import 'package:dartvel_core/dartvel.dart';

/// A team's shared space; people join it with [joinCode].
@DVModel(generatePages: false)
class const _Workspace({
  required final String id,
  final String name = '',

  /// Eight characters with no look-alike letters, shared to invite people.
  final String joinCode = '',
  final String ownerId = '',
  final String ownerName = '',
  required final DateTime createdAt,
});

/// Someone in a workspace: its owner or a member. Erased with their account.
@DVModel(generatePages: false, subject: DVSubject.field('userId'))
class const _WorkspaceMember({
  /// `<workspaceId>:<userId>`, so joining twice is the same record.
  required final String id,
  final String workspaceId = '',
  final String userId = '',
  final String name = '',
  final String email = '',

  /// `owner` or `member`.
  final String role = 'member',
  required final DateTime joinedAt,
});

/// A project (a list of tasks) inside a workspace.
@DVModel(generatePages: false)
class const _Project({
  required final String id,
  final String workspaceId = '',
  final String name = '',
  final String createdBy = '',
  required final DateTime createdAt,
});

/// One piece of work.
@DVModel(generatePages: false)
class const _Task({
  required final String id,
  final String workspaceId = '',
  final String projectId = '',
  final String title = '',
  final String notes = '',

  /// YYYY-MM-DD, or empty for no date.
  final String due = '',

  /// `low`, `normal`, `high` or `urgent`.
  final String priority = 'normal',

  /// `todo`, `doing` or `done`.
  final String status = 'todo',

  /// A member's user id, or empty when nobody has it.
  final String assigneeId = '',
  final String assigneeName = '',
  final String createdBy = '',
  required final DateTime createdAt,
  required final DateTime updatedAt,
});
