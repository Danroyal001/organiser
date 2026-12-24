// Rules for workspaces and projects that need no server: join codes, roles, names.
import 'dart:math' as math;

/// Who someone is in a workspace.
enum WorkspaceRole { owner, member }

/// Letters and digits that cannot be misread (no 0/O, 1/I/L).
const String joinCodeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// How long a join code is.
const int joinCodeLength = 8;

final math.Random _random = math.Random.secure();

/// A fresh join code.
String newJoinCode() => String.fromCharCodes(
      List<int>.generate(joinCodeLength, (_) => joinCodeAlphabet.codeUnitAt(_random.nextInt(joinCodeAlphabet.length))),
    );

/// [typed] in upper case without spaces or dashes, or null when it cannot be a code.
String? normaliseJoinCode(String typed) {
  final String code = typed.toUpperCase().replaceAll(RegExp(r'[\s\-]'), '');
  if (code.length != joinCodeLength) return null;
  for (final int unit in code.codeUnits) {
    if (!joinCodeAlphabet.codeUnits.contains(unit)) return null;
  }
  return code;
}

String? _nameProblem(String name, String what, String example) {
  if (name.trim().isEmpty) return 'Give the $what a name, for example "$example".';
  if (name.trim().length > 60) return 'Keep the $what name under 60 characters.';
  return null;
}

/// What is wrong with a workspace name, or null when it is fine.
String? workspaceNameProblem(String name) => _nameProblem(name, 'workspace', 'Design team');

/// What is wrong with a project name, or null when it is fine.
String? projectNameProblem(String name) => _nameProblem(name, 'project', 'Website relaunch');

WorkspaceRole? roleFrom(String text) {
  for (final WorkspaceRole role in WorkspaceRole.values) {
    if (role.name == text.trim().toLowerCase()) return role;
  }
  return null;
}

/// Only the person who made a workspace renames it; everyone in it plans in it.
bool mayRenameWorkspace(String role) => roleFrom(role) == WorkspaceRole.owner;
