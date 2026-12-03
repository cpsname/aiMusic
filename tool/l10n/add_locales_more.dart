// Second batch of locales: nl, pl, uk, ms, fil. Same shape as add_locales.dart
// — clone the English template so every key exists, then translate the core
// strings. Anything left English is listed in docs/l10n/pending.md.
//
//   dart tool/l10n/add_locales_more.dart
import 'dart:convert';
import 'dart:io';

const _core = <String, Map<String, String>>{
  'nl': {
    'settingsLanguageNativeName': 'Nederlands',
    'navCreate': 'Maken',
    'navLibrary': 'Bibliotheek',
    'navSettings': 'Instellingen',
    'appTagline': 'Liedjes voor wie je liefhebt',
    'inspirationHeader': 'Inspiratie',
    'commonSeeAll': 'Alles',
    'benchTitle': 'De werkbank',
    'benchStep': 'Stap 2 van 3',
    'benchSoundStep': 'Stap 3 van 3',
    'benchWho': 'Voor wie',
    'benchMood': 'De sfeer',
    'benchMemory': 'Iets dat je onthoudt',
    'benchEmpty': 'Tik op een kaart',
    'benchNext': 'Verder: het geluid',
    'commonContinue': 'Doorgaan',
    'commonBack': 'Terug',
    'commonDone': 'Klaar',
    'commonCancel': 'Annuleren',
    'commonDelete': 'Verwijderen',
    'commonMore': 'Meer',
    'actionDownload': 'Downloaden',
    'actionShare': 'Delen',
    'libraryEmpty': 'Hier komen je liedjes.',
    'libraryEmptyAction': 'Maak je eerste liedje',
    'playerPlay': 'Afspelen',
    'playerPause': 'Pauze',
    'settingsTitle': 'Instellingen',
    'settingsUpgrade': 'Upgraden',
    'composerPromptHint': 'Beschrijf het liedje of kies een idee',
    'libraryFilterAll': 'Alles',
  },
  'pl': {
    'settingsLanguageNativeName': 'Polski',
    'navCreate': 'Utwórz',
    'navLibrary': 'Biblioteka',
    'navSettings': 'Ustawienia',
    'appTagline': 'Piosenki dla tych, których kochasz',
    'inspirationHeader': 'Inspiracje',
    'commonSeeAll': 'Wszystko',
    'benchTitle': 'Warsztat',
    'benchStep': 'Krok 2 z 3',
    'benchSoundStep': 'Krok 3 z 3',
    'benchWho': 'Dla kogo',
    'benchMood': 'Nastrój',
    'benchMemory': 'Coś, co pamiętasz',
    'benchEmpty': 'Dotknij karty',
    'benchNext': 'Dalej: dźwięk',
    'commonContinue': 'Kontynuuj',
    'commonBack': 'Wstecz',
    'commonDone': 'Gotowe',
    'commonCancel': 'Anuluj',
    'commonDelete': 'Usuń',
    'commonMore': 'Więcej',
    'actionDownload': 'Pobierz',
    'actionShare': 'Udostępnij',
    'libraryEmpty': 'Tu pojawią się Twoje piosenki.',
    'libraryEmptyAction': 'Stwórz pierwszą piosenkę',
    'playerPlay': 'Odtwórz',
    'playerPause': 'Pauza',
    'settingsTitle': 'Ustawienia',
    'settingsUpgrade': 'Ulepsz',
    'composerPromptHint': 'Opisz piosenkę lub wybierz pomysł',
    'libraryFilterAll': 'Wszystko',
  },
  'uk': {
    'settingsLanguageNativeName': 'Українська',
    'navCreate': 'Створити',
    'navLibrary': 'Бібліотека',
    'navSettings': 'Налаштування',
    'appTagline': 'Пісні для тих, кого ви любите',
    'inspirationHeader': 'Натхнення',
    'commonSeeAll': 'Усі',
    'benchTitle': 'Верстат',
    'benchStep': 'Крок 2 з 3',
    'benchSoundStep': 'Крок 3 з 3',
    'benchWho': 'Для кого',
    'benchMood': 'Настрій',
    'benchMemory': 'Щось, що пам’ятається',
    'benchEmpty': 'Натисніть картку',
    'benchNext': 'Далі: звук',
    'commonContinue': 'Продовжити',
    'commonBack': 'Назад',
    'commonDone': 'Готово',
    'commonCancel': 'Скасувати',
    'commonDelete': 'Видалити',
    'commonMore': 'Ще',
    'actionDownload': 'Завантажити',
    'actionShare': 'Поділитися',
    'libraryEmpty': 'Тут будуть ваші пісні.',
    'libraryEmptyAction': 'Створіть першу пісню',
    'playerPlay': 'Відтворити',
    'playerPause': 'Пауза',
    'settingsTitle': 'Налаштування',
    'settingsUpgrade': 'Покращити',
    'composerPromptHint': 'Опишіть пісню або виберіть ідею',
    'libraryFilterAll': 'Усі',
  },
  'ms': {
    'settingsLanguageNativeName': 'Bahasa Melayu',
    'navCreate': 'Cipta',
    'navLibrary': 'Pustaka',
    'navSettings': 'Tetapan',
    'appTagline': 'Lagu untuk orang yang anda sayangi',
    'inspirationHeader': 'Inspirasi',
    'commonSeeAll': 'Semua',
    'benchTitle': 'Meja kerja',
    'benchStep': 'Langkah 2 daripada 3',
    'benchSoundStep': 'Langkah 3 daripada 3',
    'benchWho': 'Untuk siapa',
    'benchMood': 'Suasana',
    'benchMemory': 'Sesuatu yang diingati',
    'benchEmpty': 'Ketik kad di bawah',
    'benchNext': 'Seterusnya: bunyi',
    'commonContinue': 'Teruskan',
    'commonBack': 'Kembali',
    'commonDone': 'Selesai',
    'commonCancel': 'Batal',
    'commonDelete': 'Padam',
    'commonMore': 'Lagi',
    'actionDownload': 'Muat turun',
    'actionShare': 'Kongsi',
    'libraryEmpty': 'Lagu anda akan muncul di sini.',
    'libraryEmptyAction': 'Cipta lagu pertama',
    'playerPlay': 'Main',
    'playerPause': 'Jeda',
    'settingsTitle': 'Tetapan',
    'settingsUpgrade': 'Tingkatkan',
    'composerPromptHint': 'Terangkan lagu atau pilih idea',
    'libraryFilterAll': 'Semua',
  },
  'fil': {
    'settingsLanguageNativeName': 'Filipino',
    'navCreate': 'Gumawa',
    'navLibrary': 'Aklatan',
    'navSettings': 'Mga Setting',
    'appTagline': 'Mga awit para sa minamahal mo',
    'inspirationHeader': 'Inspirasyon',
    'commonSeeAll': 'Lahat',
    'benchTitle': 'Ang bangkito',
    'benchStep': 'Hakbang 2 ng 3',
    'benchSoundStep': 'Hakbang 3 ng 3',
    'benchWho': 'Para kanino',
    'benchMood': 'Ang damdamin',
    'benchMemory': 'Isang alaala',
    'benchEmpty': 'Pindutin ang card',
    'benchNext': 'Susunod: ang tunog',
    'commonContinue': 'Magpatuloy',
    'commonBack': 'Bumalik',
    'commonDone': 'Tapos',
    'commonCancel': 'Kanselahin',
    'commonDelete': 'Burahin',
    'commonMore': 'Iba pa',
    'actionDownload': 'I-download',
    'actionShare': 'Ibahagi',
    'libraryEmpty': 'Dito lalabas ang mga awit mo.',
    'libraryEmptyAction': 'Gumawa ng unang awit',
    'playerPlay': 'I-play',
    'playerPause': 'I-pause',
    'settingsTitle': 'Mga Setting',
    'settingsUpgrade': 'Mag-upgrade',
    'composerPromptHint': 'Ilarawan ang awit o pumili ng ideya',
    'libraryFilterAll': 'Lahat',
  },
};

void main() {
  final dir = Directory('lib/l10n/arb');
  final template =
      jsonDecode(File('${dir.path}/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
  const encoder = JsonEncoder.withIndent('  ');
  final backlog = StringBuffer();
  for (final entry in _core.entries) {
    final json = Map<String, dynamic>.from(template);
    json['@@locale'] = entry.key;
    for (final value in entry.value.entries) {
      json[value.key] = value.value;
    }
    File('${dir.path}/app_${entry.key}.arb')
        .writeAsStringSync('${encoder.convert(json)}\n');
    final total = json.keys.where((k) => !k.startsWith('@')).length;
    backlog.writeln(
      '- `${entry.key}`: ${total - entry.value.length} of $total strings '
      'still English',
    );
  }
  final file = File('docs/l10n/pending.md');
  final existing = file.existsSync() ? file.readAsStringSync() : '# Backlog\n';
  file.writeAsStringSync('$existing\n$backlog');
  stdout.writeln('added ${_core.length} locales');
}
