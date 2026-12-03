// Renames one project symbol across the workspace (whole-word, code only) and
// prints what it touched. Flutter overrides (build, initState, dispose …) are
// never touched: the caller is expected to pass app-owned names.
//
//   dart tool/rename_symbol.dart MusicBoothFrame MusicBoothFrame
import 'dart:io';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: dart tool/rename_symbol.dart <old> <new>');
    exit(64);
  }
  final from = args[0];
  final to = args[1];
  final pattern = RegExp('\\b${RegExp.escape(from)}\\b');
  var files = 0;
  var hits = 0;
  for (final root in const ['lib', 'test', 'tool', 'integration_test']) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      final matches = pattern.allMatches(text).length;
      if (matches == 0) continue;
      entity.writeAsStringSync(text.replaceAll(pattern, to));
      files++;
      hits += matches;
    }
  }
  stdout.writeln('$from → $to: $hits references in $files files');
}
