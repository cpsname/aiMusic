// Rewrites directory-relative imports that start with the segment itself
// (`import 'plates/x.dart'`), which the first pass of rename_dir.dart missed.
//
//   dart tool/fix_segments.dart common plates
import 'dart:io';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: dart tool/fix_segments.dart <old> <new>');
    exit(64);
  }
  final oldName = args[0];
  final newName = args[1];
  var touched = 0;
  for (final root in const ['lib', 'test', 'tool', 'integration_test']) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      var text = entity.readAsStringSync();
      final before = text;
      for (final quote in const ["'", '"']) {
        text = text.replaceAll(
          "import $quote$oldName/",
          "import $quote$newName/",
        );
        text = text.replaceAll(
          "export $quote$oldName/",
          "export $quote$newName/",
        );
      }
      if (text != before) {
        entity.writeAsStringSync(text);
        touched++;
      }
    }
  }
  stdout.writeln('fixed $touched files');
}
