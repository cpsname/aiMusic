// Adds the appearance strings (en + both Chinese scripts), then backfills the
// other locales from English.
//
//   dart tool/l10n/set_appearance_strings.dart
import 'dart:convert';
import 'dart:io';

const _en = {
  'settingsSectionAppearance': 'Appearance',
  'appearanceSystem': 'Follow system',
  'appearanceLight': 'Light',
  'appearanceDark': 'Dark',
};

const _meta = {
  'settingsSectionAppearance': 'Settings section: how the app looks.',
  'appearanceSystem': 'Appearance option: follow the system light/dark setting.',
  'appearanceLight': 'Appearance option: always light.',
  'appearanceDark': 'Appearance option: always dark.',
};

const _zhHans = {
  'settingsSectionAppearance': '外观',
  'appearanceSystem': '跟随系统',
  'appearanceLight': '浅色',
  'appearanceDark': '深色',
};

const _zhHant = {
  'settingsSectionAppearance': '外觀',
  'appearanceSystem': '跟隨系統',
  'appearanceLight': '淺色',
  'appearanceDark': '深色',
};

void main() {
  final dir = Directory('lib/l10n/arb');
  const encoder = JsonEncoder.withIndent('  ');
  for (final entry in {'app_en': _en, 'app_zh_Hans': _zhHans, 'app_zh_Hant': _zhHant}.entries) {
    final file = File('${dir.path}/${entry.key}.arb');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    entry.value.forEach((k, v) => json[k] = v);
    if (entry.key == 'app_en') {
      _meta.forEach((k, v) => json['@$k'] = {'description': v});
    }
    file.writeAsStringSync('${encoder.convert(json)}\n');
  }
  stdout.writeln('added appearance strings');
}
