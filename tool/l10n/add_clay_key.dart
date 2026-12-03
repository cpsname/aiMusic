// Adds the clay skin's label to en and both Chinese scripts.
import 'dart:convert';
import 'dart:io';

void main() {
  const values = {
    'app_en': 'Clay',
    'app_zh_Hans': '暖陶',
    'app_zh_Hant': '暖陶',
  };
  const encoder = JsonEncoder.withIndent('  ');
  for (final entry in values.entries) {
    final file = File('lib/l10n/arb/${entry.key}.arb');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    json['appearanceClay'] = entry.value;
    if (entry.key == 'app_en') {
      json['@appearanceClay'] = {
        'description': 'Appearance option: the warm clay skin.',
      };
    }
    file.writeAsStringSync('${encoder.convert(json)}\n');
  }
  stdout.writeln('clay label added');
}
