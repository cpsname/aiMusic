// Restores route literals that a directory rename touched by accident:
// `'/create/...'` is a URL, not a path — the scheme stays `/create`.
//
//   dart tool/fix_urls.dart studio create
import 'dart:io';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: dart tool/fix_urls.dart <old> <new>');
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
          '$quote/$oldName/',
          '$quote/$newName/',
        );
      }
      if (text != before) {
        entity.writeAsStringSync(text);
        touched++;
      }
    }
  }
  stdout.writeln('restored $touched files');
}
