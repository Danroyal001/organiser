import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Owner, 30 Dec 2026: no free trial on any app, and every app's copyright
/// is SigmaDev Digital Ltd. Scans every shipped source of the app (the app,
/// every module, pubspecs, web files and docs).
void main() {
  final root = Directory('.');
  bool shipped(String path) =>
      !path.contains('/.dart_tool/') && !path.contains('/build/') && !path.contains('/dartvel_client/') && !path.contains('/test/') && !path.contains('/node_modules/') && !path.endsWith('.g.dart');
  final files = [
    for (final top in ['lib', 'modules', 'web', 'docs'])
      if (Directory('${root.path}/$top').existsSync())
        for (final entity in Directory('${root.path}/$top').listSync(recursive: true))
          if (entity is File && shipped(entity.path) && RegExp(r'\.(dart|yaml|html|json|md|js)$').hasMatch(entity.path)) entity,
    File('${root.path}/pubspec.yaml'),
    File('${root.path}/README.md'),
  ];

  test('the scan finds the app', () => expect(files.length, greaterThan(15)));

  test('no free-trial words anywhere', () {
    final banned = RegExp(r'free trial|trial days|days free|month free|start free|try free|try it free|no card needed|trialDays', caseSensitive: false);
    final hits = [
      for (final file in files)
        for (final (index, line) in file.readAsLinesSync().indexed)
          if (banned.hasMatch(line)) '${file.path}:${index + 1}: ${line.trim()}',
    ];
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test('no trial plan in code', () {
    final hits = [
      for (final file in files)
        if (file.path.endsWith('.dart'))
          for (final (index, line) in file.readAsLinesSync().indexed)
            if (RegExp(r'''plan:\s*'trial'|plan\s*=\s*'trial'|what:\s*'[^']*trial''', caseSensitive: false).hasMatch(line)) '${file.path}:${index + 1}: ${line.trim()}',
    ];
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test('copyright is SigmaDev Digital Ltd, never Daniel Effiong', () {
    final hits = [
      for (final file in files)
        for (final (index, line) in file.readAsLinesSync().indexed)
          if (RegExp(r'(©|copyright|\(c\)|made by)[^\n]*daniel effiong', caseSensitive: false).hasMatch(line)) '${file.path}:${index + 1}: ${line.trim()}',
    ];
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test('the footer carries "© <year> SigmaDev Digital Ltd" as a real link to the apps page', () {
    final chrome = File('${root.path}/lib/components/site_chrome.dart').readAsStringSync();
    expect(chrome, contains(r"'© ${DateTime.now().year} SigmaDev Digital Ltd'"));
    expect(chrome, matches(RegExp(r"DVNavLink\.external\(\s*'https://tools\.sigmadev\.digital/'")));
    expect(chrome, contains('target: DVLinkTarget.sameTab'));
    expect(chrome, contains("'SigmaDev Digital Ltd: more apps'"));
  });
}
