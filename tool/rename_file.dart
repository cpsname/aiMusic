// Renames a project file and rewrites every import/export that names it.
//
//   dart tool/rename_file.dart lib/ui/plates/music_booth_layout.dart \
//       lib/ui/plates/music_booth_layout.dart
import 'dart:io';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: dart tool/rename_file.dart <old> <new>');
    exit(64);
  }
  final oldPath = args[0].replaceAll('\\', '/');
  final newPath = args[1].replaceAll('\\', '/');
  final from = File(oldPath);
  if (!from.existsSync()) {
    stderr.writeln('missing $oldPath');
    exit(66);
  }
  final oldName = oldPath.split('/').last;
  final newName = newPath.split('/').last;
  from.renameSync(newPath);

  var touched = 0;
  for (final root in const ['lib', 'test', 'tool', 'integration_test']) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      if (!text.contains(oldName)) continue;
      final next = text.replaceAll(oldName, newName);
      if (next != text) {
        entity.writeAsStringSync(next);
        touched++;
      }
    }
  }
  stdout.writeln('$oldName → $newName: rewrote $touched files');
}
