// Adds ru, ar, th and it: each new locale is cloned from the English template
// so every key exists, then the core strings below are translated. The rest
// stays English until a native pass lands (see docs/l10n/pending.md).
//
//   dart tool/l10n/add_locales.dart
import 'dart:convert';
import 'dart:io';

const _core = <String, Map<String, String>>{
  'ru': {
    'settingsLanguageNativeName': 'Русский',
    'navCreate': 'Создать',
    'navLibrary': 'Библиотека',
    'navSettings': 'Настройки',
    'appTagline': 'Песни для тех, кого вы любите',
    'inspirationHeader': 'Вдохновение',
    'commonSeeAll': 'Все',
    'benchTitle': 'Верстак',
    'benchStep': 'Шаг 2 из 3',
    'benchSoundStep': 'Шаг 3 из 3',
    'benchWho': 'Для кого',
    'benchMood': 'Настроение',
    'benchMemory': 'Что запомнилось',
    'benchEmpty': 'Нажмите карточку',
    'benchNext': 'Далее: звук',
    'commonContinue': 'Продолжить',
    'commonBack': 'Назад',
    'commonDone': 'Готово',
    'commonCancel': 'Отмена',
    'commonDelete': 'Удалить',
    'commonMore': 'Ещё',
    'actionDownload': 'Скачать',
    'actionShare': 'Поделиться',
    'libraryEmpty': 'Здесь будут ваши песни.',
    'libraryEmptyAction': 'Создать первую песню',
    'playerPlay': 'Играть',
    'playerPause': 'Пауза',
    'settingsTitle': 'Настройки',
    'settingsUpgrade': 'Улучшить',
    'composerPromptHint': 'Опишите песню или выберите идею',
    'libraryFilterAll': 'Все',
  },
  'ar': {
    'settingsLanguageNativeName': 'العربية',
    'navCreate': 'إنشاء',
    'navLibrary': 'المكتبة',
    'navSettings': 'الإعدادات',
    'appTagline': 'أغانٍ لمن تحب',
    'inspirationHeader': 'إلهام',
    'commonSeeAll': 'الكل',
    'benchTitle': 'طاولة العمل',
    'benchStep': 'الخطوة 2 من 3',
    'benchSoundStep': 'الخطوة 3 من 3',
    'benchWho': 'لمن',
    'benchMood': 'المزاج',
    'benchMemory': 'شيء تتذكره',
    'benchEmpty': 'اضغط على بطاقة',
    'benchNext': 'التالي: الصوت',
    'commonContinue': 'متابعة',
    'commonBack': 'رجوع',
    'commonDone': 'تم',
    'commonCancel': 'إلغاء',
    'commonDelete': 'حذف',
    'commonMore': 'المزيد',
    'actionDownload': 'تنزيل',
    'actionShare': 'مشاركة',
    'libraryEmpty': 'ستظهر أغانيك هنا.',
    'libraryEmptyAction': 'أنشئ أول أغنية',
    'playerPlay': 'تشغيل',
    'playerPause': 'إيقاف مؤقت',
    'settingsTitle': 'الإعدادات',
    'settingsUpgrade': 'ترقية',
    'composerPromptHint': 'صف الأغنية أو اختر فكرة',
    'libraryFilterAll': 'الكل',
  },
  'th': {
    'settingsLanguageNativeName': 'ไทย',
    'navCreate': 'สร้าง',
    'navLibrary': 'คลัง',
    'navSettings': 'ตั้งค่า',
    'appTagline': 'เพลงสำหรับคนที่คุณรัก',
    'inspirationHeader': 'แรงบันดาลใจ',
    'commonSeeAll': 'ทั้งหมด',
    'benchTitle': 'โต๊ะปรุงเพลง',
    'benchStep': 'ขั้นที่ 2 จาก 3',
    'benchSoundStep': 'ขั้นที่ 3 จาก 3',
    'benchWho': 'ให้ใคร',
    'benchMood': 'อารมณ์',
    'benchMemory': 'ความทรงจำ',
    'benchEmpty': 'แตะการ์ดด้านล่าง',
    'benchNext': 'ต่อไป: เสียง',
    'commonContinue': 'ดำเนินการต่อ',
    'commonBack': 'ย้อนกลับ',
    'commonDone': 'เสร็จ',
    'commonCancel': 'ยกเลิก',
    'commonDelete': 'ลบ',
    'commonMore': 'เพิ่มเติม',
    'actionDownload': 'ดาวน์โหลด',
    'actionShare': 'แชร์',
    'libraryEmpty': 'เพลงของคุณจะอยู่ที่นี่',
    'libraryEmptyAction': 'สร้างเพลงแรก',
    'playerPlay': 'เล่น',
    'playerPause': 'หยุดชั่วคราว',
    'settingsTitle': 'ตั้งค่า',
    'settingsUpgrade': 'อัปเกรด',
    'composerPromptHint': 'อธิบายเพลงหรือเลือกไอเดีย',
    'libraryFilterAll': 'ทั้งหมด',
  },
  'it': {
    'settingsLanguageNativeName': 'Italiano',
    'navCreate': 'Crea',
    'navLibrary': 'Libreria',
    'navSettings': 'Impostazioni',
    'appTagline': 'Canzoni per chi ami',
    'inspirationHeader': 'Ispirazione',
    'commonSeeAll': 'Tutto',
    'benchTitle': 'Il banco',
    'benchStep': 'Passo 2 di 3',
    'benchSoundStep': 'Passo 3 di 3',
    'benchWho': 'Per chi',
    'benchMood': "L'umore",
    'benchMemory': 'Un ricordo',
    'benchEmpty': 'Tocca una scheda',
    'benchNext': 'Avanti: il suono',
    'commonContinue': 'Continua',
    'commonBack': 'Indietro',
    'commonDone': 'Fatto',
    'commonCancel': 'Annulla',
    'commonDelete': 'Elimina',
    'commonMore': 'Altro',
    'actionDownload': 'Scarica',
    'actionShare': 'Condividi',
    'libraryEmpty': 'Le tue canzoni vivranno qui.',
    'libraryEmptyAction': 'Crea la prima canzone',
    'playerPlay': 'Riproduci',
    'playerPause': 'Pausa',
    'settingsTitle': 'Impostazioni',
    'settingsUpgrade': 'Passa a Pro',
    'composerPromptHint': 'Descrivi la canzone o scegli un’idea',
    'libraryFilterAll': 'Tutte',
  },
};

void main() {
  final dir = Directory('lib/l10n/arb');
  final template =
      jsonDecode(File('${dir.path}/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
  const encoder = JsonEncoder.withIndent('  ');
  final pending = StringBuffer()
    ..writeln('# Translation backlog')
    ..writeln()
    ..writeln(
      'Locales added for the 2.0 shell carry the English string until a native '
      'pass lands. Core strings are translated; the counts below are what is '
      'left.',
    )
    ..writeln();

  for (final entry in _core.entries) {
    final json = Map<String, dynamic>.from(template);
    json['@@locale'] = entry.key;
    for (final value in entry.value.entries) {
      json[value.key] = value.value;
    }
    File('${dir.path}/app_${entry.key}.arb')
        .writeAsStringSync('${encoder.convert(json)}\n');
    final total = json.keys.where((k) => !k.startsWith('@')).length;
    pending.writeln(
      '- `${entry.key}`: ${total - entry.value.length} of $total strings '
      'still English',
    );
  }
  File('docs/l10n/pending.md')
    ..createSync(recursive: true)
    ..writeAsStringSync(pending.toString());
  stdout.writeln('added ${_core.length} locales');
}
