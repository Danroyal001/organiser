// Workspaces are joined with a short code a person can read out or paste.
import 'package:flutter_test/flutter_test.dart';
import 'package:organiser/services/workspace_rules.dart';

void main() {
  test('join codes are 8 characters with no look-alike letters', () {
    for (int index = 0; index < 200; index++) {
      final String code = newJoinCode();
      expect(code, hasLength(8));
      expect(code, matches(RegExp(r'^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{8}$')));
    }
  });

  test('a typed code is tidied before it is checked', () {
    expect(normaliseJoinCode(' ab3k-9zq4 '), 'AB3K9ZQ4');
    expect(normaliseJoinCode('ab3k9zq'), isNull);
    expect(normaliseJoinCode('AB3K9ZQO'), isNull);
  });

  test('a workspace needs a name of at most 60 characters', () {
    expect(workspaceNameProblem(''), contains('name'));
    expect(workspaceNameProblem('   '), contains('name'));
    expect(workspaceNameProblem('x' * 61), contains('60'));
    expect(workspaceNameProblem('Design team'), isNull);
  });

  test('a project needs a name of at most 60 characters', () {
    expect(projectNameProblem(''), contains('name'));
    expect(projectNameProblem('y' * 61), contains('60'));
    expect(projectNameProblem('Website relaunch'), isNull);
  });

  test('only owner and member are roles; only the owner renames', () {
    expect(roleFrom('owner'), WorkspaceRole.owner);
    expect(roleFrom(' Member '), WorkspaceRole.member);
    expect(roleFrom('admin'), isNull);
    expect(mayRenameWorkspace('owner'), isTrue);
    expect(mayRenameWorkspace('member'), isFalse);
  });
}
