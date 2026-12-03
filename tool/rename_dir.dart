// Renames one directory under lib/ and rewrites every import/export that points
// at it, so each rename can be compiled and tested on its own.
//
//   dart tool/rename_dir.dart lib/ui/common lib/ui/plates
import 'dart:io';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: dart tool/rename_dir.dart <old> <new>');
    exit(64);
  }
  final oldPath = args[0].replaceAll('\\', '/');
  final newPath = args[1].replaceAll('\\', '/');
  final from = Directory(oldPath);
  if (!from.existsSync()) {
    stderr.writeln('missing $oldPath');
    exit(66);
  }
  final oldName = oldPath.split('/').last;
  final newName = newPath.split('/').last;

  from.renameSync(newPath);

  // `../plates/x.dart`, `package:songlet/ui/plates/x.dart`, and the bare
  // `common/x.dart` of a sibling reference all carry the segment boundary.
  final patterns = <String, String>{
    '/$oldName/': '/$newName/',
    '"/$oldName/': '"/$newName/',
    "'/$oldName/": "'/$newName/",
  };
  var touched = 0;
  for (final root in const ['lib', 'test', 'tool', 'integration_test']) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      var text = entity.readAsStringSync();
      final before = text;
      for (final entry in patterns.entries) {
        text = text.replaceAll(entry.key, entry.value);
      }
      if (text != before) {
        entity.writeAsStringSync(text);
        touched++;
      }
    }
  }
  stdout.writeln('renamed $oldPath → $newPath; rewrote $touched files');
}
