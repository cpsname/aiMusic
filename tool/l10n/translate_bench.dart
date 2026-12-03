// Fills the workbench strings in every locale. The eight keys were added with
// the three-step flow; the table below is the translation, so no locale is left
// reading English in a product that ships zh first.
//
//   dart tool/l10n/translate_bench.dart
import 'dart:convert';
import 'dart:io';

const _table = <String, Map<String, String>>{
  'en': {
    'benchTitle': 'The workbench',
    'benchStep': 'Step 2 of 3',
    'benchSoundStep': 'Step 3 of 3',
    'benchWho': 'Who it is for',
    'benchMood': 'The mood',
    'benchMemory': 'Something you remember',
    'benchEmpty': 'Tap a chip below',
    'benchNext': 'Next: the sound',
  },
  'zh_Hans': {
    'benchTitle': '配料台',
    'benchStep': '第 2 步，共 3 步',
    'benchSoundStep': '第 3 步，共 3 步',
    'benchWho': '写给谁',
    'benchMood': '什么感觉',
    'benchMemory': '想记住的一件事',
    'benchEmpty': '点下面的卡片',
    'benchNext': '下一步：选声音',
  },
  'zh_Hant': {
    'benchTitle': '配料台',
    'benchStep': '第 2 步，共 3 步',
    'benchSoundStep': '第 3 步，共 3 步',
    'benchWho': '寫給誰',
    'benchMood': '什麼感覺',
    'benchMemory': '想記住的一件事',
    'benchEmpty': '點下面的卡片',
    'benchNext': '下一步：選聲音',
  },
  'ja': {
    'benchTitle': '材料台',
    'benchStep': 'ステップ 2 / 3',
    'benchSoundStep': 'ステップ 3 / 3',
    'benchWho': '誰に贈る',
    'benchMood': 'どんな気分',
    'benchMemory': '覚えていること',
    'benchEmpty': '下のカードをタップ',
    'benchNext': '次へ：サウンド',
  },
  'ko': {
    'benchTitle': '재료대',
    'benchStep': '2단계 / 3',
    'benchSoundStep': '3단계 / 3',
    'benchWho': '누구에게',
    'benchMood': '어떤 기분',
    'benchMemory': '기억나는 일',
    'benchEmpty': '아래 카드를 탭하세요',
    'benchNext': '다음: 사운드',
  },
  'es': {
    'benchTitle': 'La mesa',
    'benchStep': 'Paso 2 de 3',
    'benchSoundStep': 'Paso 3 de 3',
    'benchWho': 'Para quién es',
    'benchMood': 'El ánimo',
    'benchMemory': 'Algo que recuerdas',
    'benchEmpty': 'Toca una tarjeta',
    'benchNext': 'Siguiente: el sonido',
  },
  'fr': {
    'benchTitle': "L'établi",
    'benchStep': 'Étape 2 sur 3',
    'benchSoundStep': 'Étape 3 sur 3',
    'benchWho': 'Pour qui',
    'benchMood': "L'ambiance",
    'benchMemory': 'Un souvenir',
    'benchEmpty': 'Touchez une carte',
    'benchNext': 'Suivant : le son',
  },
  'de': {
    'benchTitle': 'Werkbank',
    'benchStep': 'Schritt 2 / 3',
    'benchSoundStep': 'Schritt 3 / 3',
    'benchWho': 'Für wen',
    'benchMood': 'Stimmung',
    'benchMemory': 'Erinnerung',
    'benchEmpty': 'Karte antippen',
    'benchNext': 'Weiter: Klang',
  },
  'pt_BR': {
    'benchTitle': 'A bancada',
    'benchStep': 'Etapa 2 de 3',
    'benchSoundStep': 'Etapa 3 de 3',
    'benchWho': 'Para quem é',
    'benchMood': 'O clima',
    'benchMemory': 'Algo que você lembra',
    'benchEmpty': 'Toque em um cartão',
    'benchNext': 'Próximo: o som',
  },
  'id': {
    'benchTitle': 'Meja kerja',
    'benchStep': 'Langkah 2 dari 3',
    'benchSoundStep': 'Langkah 3 dari 3',
    'benchWho': 'Untuk siapa',
    'benchMood': 'Suasananya',
    'benchMemory': 'Sesuatu yang diingat',
    'benchEmpty': 'Ketuk kartu di bawah',
    'benchNext': 'Lanjut: suaranya',
  },
  'vi': {
    'benchTitle': 'Bàn pha',
    'benchStep': 'Bước 2 / 3',
    'benchSoundStep': 'Bước 3 / 3',
    'benchWho': 'Dành cho ai',
    'benchMood': 'Cảm xúc',
    'benchMemory': 'Một kỷ niệm',
    'benchEmpty': 'Chạm vào thẻ bên dưới',
    'benchNext': 'Tiếp: âm thanh',
  },
  'tr': {
    'benchTitle': 'Tezgâh',
    'benchStep': 'Adım 2 / 3',
    'benchSoundStep': 'Adım 3 / 3',
    'benchWho': 'Kimin için',
    'benchMood': 'Duygu',
    'benchMemory': 'Hatırladığın bir şey',
    'benchEmpty': 'Aşağıdaki karta dokun',
    'benchNext': 'Sonraki: ses',
  },
  'hi': {
    'benchTitle': 'वर्कबेंच',
    'benchStep': 'चरण 2 / 3',
    'benchSoundStep': 'चरण 3 / 3',
    'benchWho': 'किसके लिए',
    'benchMood': 'मूड',
    'benchMemory': 'याद की कोई बात',
    'benchEmpty': 'नीचे कार्ड पर टैप करें',
    'benchNext': 'आगे: आवाज़',
  },
};

void main() {
  final dir = Directory('lib/l10n/arb');
  const encoder = JsonEncoder.withIndent('  ');
  var changed = 0;
  for (final entry in _table.entries) {
    final file = File('${dir.path}/app_${entry.key}.arb');
    if (!file.existsSync()) {
      stderr.writeln('missing ${file.path}');
      continue;
    }
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final value in entry.value.entries) {
      json[value.key] = value.value;
    }
    file.writeAsStringSync('${encoder.convert(json)}\n');
    changed++;
  }
  stdout.writeln('translated $changed locales');
}
