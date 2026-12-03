// Fails when the repository tracks a file that is never source: Finder
// metadata, build and package caches, golden-failure artefacts, logs, editor
// state. Works from `git ls-files`, so it catches junk that slipped in before
// the ignore rules existed.
//
//   dart tool/check_tracked_junk.dart
import 'dart:io';

final _junk = RegExp(
  r'(^|/)\.DS_Store$'
  r'|(^|/)\._'
  r'|(^|/)\.dart_tool/'
  r'|(^|/)build/'
  r'|(^|/)Pods/'
  r'|(^|/)ephemeral/'
  r'|(^|/)failures/'
  r'|\.pyc$'
  r'|(^|/)__pycache__/'
  r'|\.log$'
  r'|(^|/)\.idea/'
  r'|(^|/)xcuserdata/'
  r'|(^|/)rename_migration/'
  r'|chk_[a-z_]*\.txt$',
);

void main() {
  final result = Process.runSync('git', ['ls-files']);
  if (result.exitCode != 0) {
    stderr.writeln('git ls-files failed: ${result.stderr}');
    exit(1);
  }
  final tracked = (result.stdout as String)
      .split('\n')
      .where((line) => line.trim().isNotEmpty);
  final offenders = tracked.where(_junk.hasMatch).toList();
  if (offenders.isEmpty) {
    stdout.writeln('tracked junk: none (${tracked.length} files)');
    return;
  }
  stderr.writeln('tracked junk: ${offenders.length} files');
  for (final path in offenders.take(20)) {
    stderr.writeln('  $path');
  }
  stderr.writeln('Remove them with: git rm -r --cached <path>');
  exit(1);
}
