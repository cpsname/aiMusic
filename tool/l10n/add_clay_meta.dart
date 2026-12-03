// Makes both Chinese ARBs carry the `@` metadata for the appearance keys — the
// resource audit requires a description in every locale, and the strings were
// written without it.
import 'dart:convert';
import 'dart:io';

const _meta = {
  'settingsSectionAppearance': 'Settings section: how the app looks.',
  'appearanceSystem': 'Appearance option: follow the system light/dark setting.',
  'appearanceLight': 'Appearance option: always light.',
  'appearanceDark': 'Appearance option: always dark.',
  'appearanceClay': 'Appearance option: the warm clay skin.',
};

void main() {
  const encoder = JsonEncoder.withIndent('  ');
  for (final locale in const ['app_zh_Hans', 'app_zh_Hant']) {
    final file = File('lib/l10n/arb/$locale.arb');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    _meta.forEach((key, description) {
      json['@$key'] = {'description': description};
    });
    file.writeAsStringSync('${encoder.convert(json)}\n');
  }
  stdout.writeln('metadata added');
}
