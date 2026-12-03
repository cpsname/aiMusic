// Copies any key the template has and a locale is missing into that locale,
// using the template's English string. Keeps the 13 ARBs key-complete without
// hand-editing twelve JSON files.
//
//   dart tool/l10n/backfill.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final dir = Directory('lib/l10n/arb');
  final template = jsonDecode(
    File('${dir.path}/app_en.arb').readAsStringSync(),
  ) as Map<String, dynamic>;
  var added = 0;
  for (final file in dir.listSync().whereType<File>()) {
    if (!file.path.endsWith('.arb')) continue;
    if (file.path.endsWith('app_en.arb')) continue;
    final json =
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    var changed = false;
    for (final entry in template.entries) {
      if (entry.key.startsWith('@')) continue;
      if (json.containsKey(entry.key)) continue;
      json[entry.key] = entry.value;
      final meta = template['@${entry.key}'];
      if (meta != null) json['@${entry.key}'] = meta;
      changed = true;
      added++;
    }
    if (!changed) continue;
    const encoder = JsonEncoder.withIndent('  ');
    file.writeAsStringSync('${encoder.convert(json)}\n');
    stdout.writeln('updated ${file.uri.pathSegments.last}');
  }
  stdout.writeln('added $added entries');
}
