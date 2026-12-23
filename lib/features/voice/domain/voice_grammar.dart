import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_de.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_es.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_fa.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_hi.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_pt.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_ru.dart';
import 'package:mobil_arici/features/voice/domain/grammars/voice_grammar_uk.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_text.dart';

/// Bir dilin sesli komut sözlüğü: sayı sözcükleri, olumsuzluk, alan ve
/// komut kalıpları. Ayrıştırıcı (`parseVoiceCommand`) dilden bağımsızdır,
/// dile özgü her şey burada. Kalıplar sırayla denenir: uzun ve özel kalıp
/// önce.
class VoiceGrammar {
  const new({
    required this.languageCode,
    required this.numberWords,
    required this.numberSuffixes,
    required this.half,
    required this.andHalf,
    required this.ratioRules,
    required this.clauseBreaks,
    required this.fillers,
    required this.negationsBefore,
    required this.negationBefore,
    required this.negationsAfter,
    required this.negationAfter,
    required this.hiveBefore,
    required this.hiveAfter,
    required this.inspect,
    required this.save,
    required this.queen,
    required this.queenless,
    required this.eggs,
    required this.beeFrames,
    required this.broodFrames,
    required this.honeyFrames,
    required this.calm,
    required this.nervous,
    required this.swarmSigns,
    required this.queenCellKinds,
    required this.queenCells,
    required this.disease,
    required this.actions,
    required this.feed,
    required this.feedingKinds,
    required this.syrup,
    required this.units,
    required this.wholeApiary,
    required this.addHive,
    required this.task,
    required this.taskStopWords,
    required this.today,
    required this.tomorrow,
    required this.dayAfterTomorrow,
    required this.nextWeek,
    required this.daysLater,
    required this.weeksLater,
    required this.weekdays,
    required this.hints,
    required this.corrections,
    required this.clear,
    required this.stopListening,
    required this.temperamentWords,
    required this.commandBreaks,
    this.dativeSuffixes = const [],
    this.numberJoiners = const [],
    this.records = const {},
    this.queries = const {},
  });

  /// Bileşik sayının parçalarını bağlayan sözcük ("treinta y uno",
  /// "بیست و یک"); arada sayı yoksa cümle bölen bağlaç olarak kalır.
  final List<String> numberJoiners;

  /// Kayıt formu açan sözler ("ilaç verdim", "varroa saydım").
  final Map<VoiceRecordKind, List<VoicePhrase>> records;

  /// Soru sözleri ("en son ne zaman", "bugün ne işim var").
  final Map<VoiceQueryKind, List<VoicePhrase>> queries;

  final String languageCode;

  /// Sayı sözcükleri ("on" 10, "yüz" 100).
  final Map<String, int> numberWords;

  /// Sayıya gelebilen ekler, uzundan kısaya ("ıncı", "ye", "e").
  final List<String> numberSuffixes;

  /// "yarım": 0.5.
  final List<String> half;

  /// Sayıdan sonra "buçuk": +0.5.
  final List<String> andHalf;

  /// Oran söyleyişleri ve yerine geçecek sözcük ("bire bir" → `1x1`).
  final List<(RegExp, String)> ratioRules;

  /// Cümle parçasını bölen bağlaçlar ("ve", "ama").
  final List<String> clauseBreaks;

  /// Sayı ile alan sözcüğü arasında atlanabilenler ("çerçeve", "tane").
  final List<String> fillers;

  /// Alan sözcüğünün önüne gelen olumsuzluk ("no queen", "didn't see the
  /// queen") ve en çok kaç sözcük önünde aranacağı.
  final List<String> negationsBefore;
  final int negationBefore;

  /// Ardına gelen olumsuzluk ("ana yok", "queen not seen").
  final List<String> negationsAfter;
  final int negationAfter;

  /// Kovan numarasının önüne ("kovan 12") ve ardına ("12 numaralı") gelen.
  final List<String> hiveBefore;
  final List<String> hiveAfter;

  final List<VoicePhrase> inspect;
  final List<VoicePhrase> save;
  final List<VoicePhrase> queen;
  final List<VoicePhrase> queenless;
  final List<VoicePhrase> eggs;
  final List<VoicePhrase> beeFrames;
  final List<VoicePhrase> broodFrames;
  final List<VoicePhrase> honeyFrames;
  final List<VoicePhrase> calm;
  final List<VoicePhrase> nervous;
  final List<VoicePhrase> swarmSigns;

  /// Meme türleri ("oğul memesi", "acil meme").
  final Map<QueenCells, List<VoicePhrase>> queenCellKinds;

  /// Türü söylenmeyen meme ("meme yok" → [QueenCells.none]).
  final List<VoicePhrase> queenCells;
  final List<VoicePhrase> disease;
  final Map<InspectionAction, List<VoicePhrase>> actions;

  final List<VoicePhrase> feed;
  final Map<FeedingKind, List<VoicePhrase>> feedingKinds;

  /// Oranı söylenmeyen şurup; tür formda seçilir.
  final List<VoicePhrase> syrup;

  /// Miktar birimleri ("litre", "kilo").
  final List<VoicePhrase> units;
  final List<VoicePhrase> wholeApiary;

  final List<VoicePhrase> addHive;
  final List<VoicePhrase> task;

  /// Görev başlığından atılan dolgu sözcükleri ("bana", "lütfen").
  final List<String> taskStopWords;
  final List<VoicePhrase> today;
  final List<VoicePhrase> tomorrow;
  final List<VoicePhrase> dayAfterTomorrow;
  final List<VoicePhrase> nextWeek;

  /// Sayıdan sonra gelir: "3 gün sonra", "2 hafta sonra".
  final List<VoicePhrase> daysLater;
  final List<VoicePhrase> weeksLater;

  /// Pazartesiden pazara (`DateTime.monday` sırası).
  final List<List<VoicePhrase>> weekdays;

  /// Tanımaya ipucu olarak verilen alan sözcükleri.
  final List<String> hints;

  /// Düzeltmenin başına gelen, anlamı olmayan sözcükler ("hayır",
  /// "yanlış"); cümlenin ilk iki sözcüğündeyse atlanır.
  final List<String> corrections;

  /// Aynı cümle parçasındaki alanı siler ("anayı sil", "mizacı kaldır").
  final List<VoicePhrase> clear;

  /// Ellerin serbest olduğu dinlemeyi bitirir ("dur", "bitir").
  final List<VoicePhrase> stopListening;

  /// Mizaç alanının adı ("mizaç", "huy"); silmede kullanılır.
  final List<VoicePhrase> temperamentWords;

  /// Bir cümledeki ayrı komutları bölen sözler ("bir de", "ondan sonra");
  /// küçük harf, tam söyleyiş.
  final List<String> commandBreaks;

  /// Sayıya gelince "kovana" anlamı veren ekler ("5'e", "beşe").
  final List<String> dativeSuffixes;

  /// Uygulamanın dilindeki sözlük; o dilde sesli komut yoksa null.
  static VoiceGrammar? forLanguage(String languageCode) =>
      switch (languageCode) {
        'tr' => turkishVoiceGrammar,
        'en' => englishVoiceGrammar,
        'de' => germanVoiceGrammar,
        'es' => spanishVoiceGrammar,
        'pt' => portugueseVoiceGrammar,
        'ru' => russianVoiceGrammar,
        'uk' => ukrainianVoiceGrammar,
        'fa' => persianVoiceGrammar,
        'hi' => hindiVoiceGrammar,
        _ => null,
      };

  /// Metni küçük harfe çevirir, noktalamayı atar, sayı sözcüklerini
  /// rakama çevirir ve cümle parçalarına böler.
  List<VoiceToken> tokenize(String text) {
    var normalized = languageCode == 'tr'
        ? text.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase()
        : text.toLowerCase();
    normalized = normalizeVoiceScript(normalized)
        .replaceAll(RegExp('[\'’`ʼ«»“”„‟‹›"]'), '')
        // Ondalık: "1,5" ve "1.5".
        .replaceAllMapped(
          RegExp(r'(\d)[.,](\d)'),
          (m) => '${m[1]}$_decimal${m[2]}',
        )
        // Sıra: "5. kovan".
        .replaceAllMapped(RegExp(r'(\d)\.(\s|$)'), (m) => '${m[1]}${m[2]}')
        // Oran: "1:1", "2/1".
        .replaceAllMapped(
          RegExp(r'(\d)\s*[:/]\s*(\d)'),
          (m) => ' ${m[1]}x${m[2]} ',
        );
    for (final (pattern, replacement) in ratioRules) {
      normalized = normalized.replaceAll(pattern, ' $replacement ');
    }
    normalized = normalized
        .replaceAll(RegExp('[,;!?.¿¡،؛؟।]'), ' | ')
        .replaceAll(_decimal, '.');

    final tokens = <VoiceToken>[];
    var clause = 0;
    final words = normalized
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    double? pending;
    int? lastPart;
    var pendingSuffix = '';
    void flush() {
      if (pending case final value?) {
        tokens.add(
          VoiceToken(
            _format(value),
            number: value,
            clause: clause,
            suffix: pendingSuffix,
          ),
        );
      }
      pending = null;
      lastPart = null;
      pendingSuffix = '';
    }

    for (final (index, word) in words.indexed) {
      // "treinta y uno", "vinte e um", "بیست و یک": bağlaç sayıyı birleştirir.
      if (numberJoiners.contains(word) && index + 1 < words.length) {
        final last = lastPart;
        final next = numberWords[words[index + 1]];
        if (pending != null && last != null && next != null) {
          if (_joins(last, next)) continue;
        }
      }
      if (word == '|' || clauseBreaks.contains(word)) {
        flush();
        clause++;
        continue;
      }
      if (half.contains(word)) {
        flush();
        pending = 0.5;
        flush();
        continue;
      }
      if (pending != null && andHalf.contains(word)) {
        pending = pending! + 0.5;
        flush();
        continue;
      }
      final part = _numberWord(word);
      if (part != null) {
        // "on iki" 12, "iki yüz" 200; "iki üç" iki ayrı sayı.
        final last = lastPart;
        if (pending != null && last != null && _joins(last, part)) {
          pending = part == 100 || part == 1000
              ? pending! * part
              : pending! + part;
          lastPart = part;
        } else {
          flush();
          pending = part.toDouble();
          lastPart = part;
        }
        pendingSuffix = numberWords.containsKey(word) ? '' : _suffixOf(word);
        continue;
      }
      flush();
      final digits = RegExp(r'^(\d+(?:\.\d+)?)([^\dx]*)$').firstMatch(word);
      if (digits != null && (digits[2]!.length) <= 5) {
        final value = double.parse(digits[1]!);
        tokens.add(
          VoiceToken(
            _format(value),
            number: value,
            clause: clause,
            suffix: digits[2]!,
          ),
        );
      } else {
        tokens.add(VoiceToken(word, clause: clause));
      }
    }
    flush();
    return tokens;
  }

  /// Sayı sözcüğü, ekli de olsa ("beşe", "ikinci", "dörde").
  int? _numberWord(String word) {
    if (numberWords[word] case final value?) return value;
    for (final suffix in numberSuffixes) {
      if (word.length > suffix.length + 1 && word.endsWith(suffix)) {
        final stem = word.substring(0, word.length - suffix.length);
        if (numberWords[stem] case final value?) return value;
        // Ünsüz yumuşaması: "dörd-e", "dörd-üncü".
        final hardened = stem
            .replaceAll(RegExp(r'd$'), 't')
            .replaceAll(RegExp(r'b$'), 'p');
        if (numberWords[hardened] case final value?) return value;
      }
    }
    return null;
  }

  /// Ekli sayı sözcüğünün eki ("beşe" → `e`, "dördüncü" → `üncü`).
  String _suffixOf(String word) {
    for (final suffix in numberSuffixes) {
      if (word.endsWith(suffix)) return suffix;
    }
    return '';
  }

  /// Kovana yönelme eki ("5'e", "yediye"): beslemede kovan numarası.
  bool isDative(String suffix) => dativeSuffixes.contains(suffix);

  /// [next] sayısı [last]'ın ardından aynı sayıya eklenir mi.
  static bool _joins(int last, int next) {
    if (next == 100 || next == 1000) return last < next;
    if (last >= 100) return next < 100;
    if (last >= 10 && last % 10 == 0) return next < 10;
    return false;
  }

  /// Ondalık ayırıcının noktalama temizliğinden geçerken yeri.
  static const _decimal = '\u066B';

  static String _format(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
}

List<VoicePhrase> _p(
  List<String> patterns, {
  List<String> blockedNext = const [],
}) => phrases(patterns, blockedNext: blockedNext);

/// Türkçe sözlük.
final turkishVoiceGrammar = VoiceGrammar(
  languageCode: 'tr',
  numberWords: const {
    'sıfır': 0,
    'bir': 1,
    'iki': 2,
    'üç': 3,
    'dört': 4,
    'beş': 5,
    'altı': 6,
    'yedi': 7,
    'sekiz': 8,
    'dokuz': 9,
    'on': 10,
    'yirmi': 20,
    'otuz': 30,
    'kırk': 40,
    'elli': 50,
    'altmış': 60,
    'yetmiş': 70,
    'seksen': 80,
    'doksan': 90,
    'yüz': 100,
    'bin': 1000,
  },
  // "on"un ekli hâlleri ("ona", "onu") zamirle karışır; yalnız sıra eki.
  numberSuffixes: const [
    'ıncı',
    'inci',
    'uncu',
    'üncü',
    'ncı',
    'nci',
    'ncu',
    'ncü',
    'ye',
    'ya',
    'yi',
    'yı',
    'yu',
    'yü',
    'e',
    'a',
    'i',
    'ı',
    'u',
    'ü',
  ],
  half: const ['yarım'],
  andHalf: const ['buçuk'],
  ratioRules: [
    (RegExp(r'\b1\s?e\s?1\b'), '1x1'),
    (RegExp(r'\b2\s?ye\s?1\b'), '2x1'),
    (RegExp(r'\bbire\s?bir\b'), '1x1'),
    (RegExp(r'\bikiye\s?bir\b'), '2x1'),
  ],
  clauseBreaks: const ['ve', 'ama', 'fakat', 'ancak', 'ayrıca'],
  fillers: const ['çerçeve*', 'tane', 'adet', 'tam'],
  negationsBefore: const [],
  negationBefore: 0,
  negationsAfter: const [
    'yok',
    'yoktu',
    'yokmuş',
    'değil',
    'değildi',
    'hayır',
    'görmedim',
    'göremedim',
    'görmedik',
    'görülmedi',
    'görünmedi',
    'gözükmedi',
    'bulamadım',
    'bulmadım',
    'rastlamadım',
  ],
  negationAfter: 2,
  hiveBefore: const ['kovan*', 'numara*'],
  hiveAfter: const ['numara*', 'nolu', 'no'],
  inspect: _p(['muayene*', 'kontrol*', 'baktım', 'bakım', 'açtım', 'yokladım']),
  save: _p([
    'kaydet*',
    'kayıt et*',
    'sıradaki*',
    'sonraki kovan*',
    'diğer kovan*',
  ]),
  queen: _p(
    ['ana arı*', 'kraliçe*', 'ana', 'anayı', 'anası', 'anamız*'],
    blockedNext: ['ızgara*', 'meme*', 'değiştir*', 'arı meme*'],
  ),
  queenless: _p(['anasız*']),
  eggs: _p(['taze yumurta*', 'yumurta*', 'dölüt*']),
  beeFrames: _p(['arılı*', 'arı']),
  broodFrames: _p([
    'kapalı yavru*',
    'açık yavru*',
    'yavrulu*',
    'yavru*',
    'kurtlu*',
  ]),
  honeyFrames: _p(
    ['ballı*', 'sırlı*', 'bal dolu*', 'bal'],
    blockedNext: ['kat*'],
  ),
  calm: _p(['sakin*', 'uysal*', 'yumuşak*', 'uslu', 'rahat*', 'munis*']),
  nervous: _p([
    'sinirli*',
    'saldırgan*',
    'hırçın*',
    'agresif*',
    'huysuz*',
    'azgın*',
    'sokuyor*',
    'sokucu*',
    'gergin*',
    'öfkeli*',
    'kızgın*',
    'deli',
  ]),
  swarmSigns: _p(
    [
      'oğul belirti*',
      'oğul eğilim*',
      'oğul hazırlı*',
      'oğul atma*',
      'oğul verme*',
      'oğul verece*',
      'oğul',
    ],
    blockedNext: ['meme*'],
  ),
  queenCellKinds: {
    QueenCells.swarm: _p(['oğul meme*']),
    QueenCells.supersedure: _p([
      'sessiz ana değiştir*',
      'sessiz meme*',
      'sessiz değiştir*',
    ]),
    QueenCells.emergency: _p(['acil meme*', 'acil ana meme*']),
  },
  queenCells: _p([
    'ana arı meme*',
    'ana meme*',
    'ana yüksü*',
    'kraliçe hücre*',
    'meme*',
    'yüksük*',
  ]),
  disease: _p([
    'hastalık*',
    'hasta',
    'hastalan*',
    'kireç*',
    'yavru çürük*',
    'çürüklük*',
    'nosema*',
    'ishal*',
  ]),
  actions: {
    InspectionAction.superAdded: _p([
      'bal katı ekle*',
      'bal katı verdi*',
      'bal katı koy*',
      'kat ekle*',
      'kat verdi*',
      'kat koy*',
      'kat attı*',
      'kat bastı*',
      'ballık ekle*',
      'ballık koy*',
      'ballık verdi*',
      'ballık bastı*',
      'ballık attı*',
      'üst kat*',
    ]),
    InspectionAction.superRemoved: _p([
      'bal katı al*',
      'bal katı çıkar*',
      'kat aldı*',
      'kat aldık',
      'kat çıkar*',
      'kat indir*',
      'katı aldı*',
      'katı çıkar*',
      'ballık al*',
      'ballığı al*',
      'ballık çıkar*',
      'ballığı çıkar*',
      'ballık indir*',
    ]),
    InspectionAction.framesAdded: _p([
      'çerçeve ekle*',
      'çerçeve verdi*',
      'çerçeve koy*',
      'boş çerçeve*',
    ]),
    InspectionAction.foundationAdded: _p([
      'temel petek*',
      'petek ekle*',
      'petek verdi*',
      'petek koy*',
      'kabartma*',
      'mum levha*',
      'petek levha*',
    ]),
    InspectionAction.fed: _p([
      'besledi*',
      'besleme yaptı*',
      'şurup verdi*',
      'kek verdi*',
      'mama verdi*',
      'şeker verdi*',
    ]),
    InspectionAction.excluderFitted: _p(['ana ızgara*', 'ızgara*']),
    InspectionAction.entranceReduced: _p([
      'giriş* daralt*',
      'uçuş delik* daralt*',
      'kapı* daralt*',
      'daralttı*',
      'uçma delik* daralt*',
    ]),
    InspectionAction.pollenTrapFitted: _p(['polen tuza*']),
  },
  feed: _p(['besle*', 'besleme*', 'mama*', 'yemle*', 'ver']),
  feedingKinds: {
    FeedingKind.syrup1to1: _p([
      '1x1',
      'teşvik*',
      'sulu şurup*',
      'ince şurup*',
      'açık şurup*',
    ]),
    FeedingKind.syrup2to1: _p([
      '2x1',
      'kışlık*',
      'koyu şurup*',
      'yoğun şurup*',
    ]),
    FeedingKind.pollenSubstitute: _p(
      ['polen ikame*', 'polenli kek*', 'polen yerine*', 'polen'],
      blockedNext: ['tuza*'],
    ),
    FeedingKind.beeCake: _p([
      'arı keki*',
      'şeker hamuru*',
      'fondan*',
      'kek*',
      'pasta*',
    ]),
  },
  syrup: _p(['şurup*', 'şeker suyu*', 'şekerli su*', 'şerbet*']),
  units: _p(['litre*', 'lt', 'kilo*', 'kg', 'kilogram*']),
  wholeApiary: _p([
    'arılığın tamamı*',
    'arılığın tümü*',
    'bütün kovan*',
    'tüm kovan*',
    'hepsi*',
    'hepsine',
    'tümü*',
    'tümüne',
    'hepsini',
    'bütün arılı*',
    'bütün*',
    'tüm',
  ]),
  addHive: _p([
    'yeni kovan*',
    'kovan ekle*',
    'kovan oluştur*',
    'kovan aç*',
    'kovan kur*',
    'kovan kaydet*',
  ]),
  task: _p([
    'hatırlat*',
    'görev*',
    'yapılacak*',
    'unutma*',
    'not al*',
    'ajanda*',
  ]),
  taskStopWords: const [
    'bana',
    'beni',
    'için',
    'diye',
    'lütfen',
    'ekle',
    'oluştur',
    'yaz',
    'şunu',
    'bunu',
    'olarak',
    'günü',
  ],
  today: _p(['bugün*']),
  tomorrow: _p(['yarın*']),
  dayAfterTomorrow: _p([
    'yarından sonra',
    'öbür gün*',
    'ertesi gün*',
    'öbürsü gün*',
  ]),
  nextWeek: _p(['gelecek hafta*', 'önümüzdeki hafta*', 'haftaya']),
  daysLater: _p(['gün sonra', 'gün içinde', 'güne']),
  weeksLater: _p(['hafta sonra', 'hafta içinde']),
  weekdays: [
    _p(['pazartesi*']),
    _p(['salı*']),
    _p(['çarşamba*']),
    _p(['perşembe*']),
    _p(['cuma', 'cumaya', 'cuması']),
    _p(['cumartesi*']),
    _p(['pazar', 'pazara', 'pazarı', 'pazar günü']),
  ],
  hints: const [
    'muayene',
    'kovan',
    'numaralı',
    'ana arı',
    'yumurta',
    'arılı çerçeve',
    'yavrulu',
    'ballı',
    'sakin',
    'sinirli',
    'oğul',
    'meme',
    'hastalık',
    'bal katı',
    'ızgara',
    'ballık',
    'kurtlu',
    'sırlı',
    'temel petek',
    'şurup',
    'kek',
    'polen ikamesi',
    'litre',
    'kilo',
    'hatırlat',
    'kaydet',
    'sıradaki',
  ],
  corrections: const [
    'hayır',
    'yanlış',
    'düzelt',
    'düzeltme',
    'pardon',
    'yani',
  ],
  clear: _p(['sil*', 'kaldır*', 'boşalt*', 'temizle*', 'iptal*']),
  stopListening: _p([
    'dinlemeyi bitir*',
    'mikrofonu kapat*',
    'sesi kapat*',
    'dur',
    'bitir',
    'yeter',
  ]),
  temperamentWords: _p(['mizaç*', 'mizac*', 'huy*']),
  commandBreaks: const [
    'bir de',
    'ayrıca',
    'ardından',
    'ondan sonra',
    'sonra da',
    'bunun dışında',
  ],
  dativeSuffixes: const ['e', 'a', 'ye', 'ya', 'ne', 'na'],
  records: {
    VoiceRecordKind.treat: _p([
      'ilaçla*',
      'ilaç ver*',
      'ilaç uygula*',
      'ilaç at*',
      'ilaç koy*',
      'ilaç as*',
      'şerit as*',
      'şerit koy*',
      'okzalik*',
      'oksalik*',
      'amitraz*',
      'tedavi*',
    ]),
    VoiceRecordKind.varroa: _p([
      'varroa say*',
      'varroa ölç*',
      'varroa test*',
      'akar say*',
      'şeker testi*',
      'pudra şeker*',
      'alkol testi*',
    ]),
    // Arada sözcük yok: "ana ızgarası taktım" ana vermek değil.
    VoiceRecordKind.queen: [
      for (final pattern in [
        'ana ver*',
        'ana koy*',
        'ana tak*',
        'ana değiştir*',
        'anayı değiştir*',
        'ana kafes*',
        'yeni ana',
      ])
        VoicePhrase(pattern, gap: 0),
    ],
    VoiceRecordKind.harvest: _p([
      'hasat*',
      'bal sağ*',
      'bal al*',
      'bal çek*',
      'bal süz*',
    ]),
  },
  queries: {
    VoiceQueryKind.lastInspection: _p([
      'en son ne zaman',
      'son muayene*',
      'ne zaman muayene*',
      'ne zaman bak*',
      'son bakım*',
    ]),
    VoiceQueryKind.today: _p([
      'ne işim var',
      'işim ne*',
      'ne yapacağ*',
      'neler yapacağ*',
      'ne yapmam*',
      'bugünkü görev*',
      'görevlerim*',
      'bugün ne var',
      'yapılacaklar ne*',
    ]),
  },
);

/// İngilizce sözlük.
final englishVoiceGrammar = VoiceGrammar(
  languageCode: 'en',
  numberWords: const {
    'zero': 0,
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    'eleven': 11,
    'twelve': 12,
    'thirteen': 13,
    'fourteen': 14,
    'fifteen': 15,
    'sixteen': 16,
    'seventeen': 17,
    'eighteen': 18,
    'nineteen': 19,
    'twenty': 20,
    'thirty': 30,
    'forty': 40,
    'fifty': 50,
    'sixty': 60,
    'seventy': 70,
    'eighty': 80,
    'ninety': 90,
    'hundred': 100,
    'thousand': 1000,
  },
  numberSuffixes: const [],
  half: const ['half'],
  andHalf: const [],
  ratioRules: [
    (RegExp(r'\b(1|one) to (1|one)\b'), '1x1'),
    (RegExp(r'\b(2|two) to (1|one)\b'), '2x1'),
  ],
  clauseBreaks: const ['and', 'but', 'also', 'then', 'plus'],
  fillers: const ['frame*', 'of', 'with', 'the'],
  negationsBefore: const [
    'no',
    'not',
    'without',
    'didnt',
    'didn',
    'never',
    'cant',
    'couldnt',
  ],
  negationBefore: 3,
  negationsAfter: const ['not', 'none', 'isnt', 'wasnt'],
  negationAfter: 2,
  hiveBefore: const ['hive*', 'number', 'no', 'colony'],
  hiveAfter: const [],
  inspect: _p(['inspect*', 'check*']),
  save: _p(['save', 'next hive', 'next']),
  queen: _p(['queen'], blockedNext: ['excluder*', 'cell*', 'cup*']),
  queenless: _p(['queenless', 'queen less']),
  eggs: _p(['fresh egg*', 'egg*']),
  beeFrames: _p(['bee*']),
  broodFrames: _p(['capped brood', 'open brood', 'brood', 'larva*']),
  honeyFrames: _p(['capped honey', 'honey'], blockedNext: ['super*', 'box*']),
  calm: _p(['calm', 'gentle', 'docile', 'quiet']),
  nervous: _p([
    'nervous',
    'aggressive',
    'defensive',
    'angry',
    'runny',
    'stingy',
    'mean',
    'hot',
  ]),
  swarmSigns: _p(['swarm sign*', 'swarming', 'swarm'], blockedNext: ['cell*']),
  queenCellKinds: {
    QueenCells.swarm: _p(['swarm cell*']),
    QueenCells.supersedure: _p(['supersedure*', 'supercedure*']),
    QueenCells.emergency: _p(['emergency cell*', 'emergency']),
  },
  queenCells: _p(['queen cell*', 'queen cup*', 'cell*']),
  disease: _p([
    'disease*',
    'sick*',
    'chalkbrood',
    'foulbrood',
    'nosema',
    'dysentery',
  ]),
  actions: {
    InspectionAction.superAdded: _p([
      'add* honey super*',
      'add* super*',
      'super* added',
      'put on super*',
      'put super*',
      'add* honey box*',
      'add* a box',
      'put on a box',
    ]),
    InspectionAction.superRemoved: _p([
      'remov* honey super*',
      'remov* super*',
      'took off super*',
      'took super*',
      'super* removed',
      'pulled super*',
    ]),
    InspectionAction.framesAdded: _p(['add* frame*', 'frames added']),
    InspectionAction.foundationAdded: _p(['foundation']),
    InspectionAction.fed: _p(['fed']),
    InspectionAction.excluderFitted: _p(['queen excluder', 'excluder']),
    InspectionAction.entranceReduced: _p([
      'reduc* entrance',
      'entrance reduc*',
    ]),
    InspectionAction.pollenTrapFitted: _p(['pollen trap*']),
  },
  feed: _p(['feed*', 'give']),
  feedingKinds: {
    FeedingKind.syrup1to1: _p(['1x1', 'light syrup', 'thin syrup']),
    FeedingKind.syrup2to1: _p(['2x1', 'heavy syrup', 'thick syrup']),
    FeedingKind.pollenSubstitute: _p(
      ['pollen substitute*', 'pollen patt*', 'pollen'],
      blockedNext: ['trap*'],
    ),
    FeedingKind.beeCake: _p([
      'bee cake*',
      'sugar cake*',
      'fondant',
      'candy',
      'cake*',
    ]),
  },
  syrup: _p(['syrup', 'sugar water']),
  units: _p(['liter*', 'litre*', 'l', 'kilo*', 'kg', 'kilogram*']),
  wholeApiary: _p([
    'whole apiary',
    'entire apiary',
    'every hive',
    'all hives',
    'all',
  ]),
  addHive: _p(['add* hive', 'new hive', 'create* hive', 'add* colony']),
  task: _p(['remind*', 'task', 'todo', 'to do', 'reminder']),
  taskStopWords: const [
    'me',
    'to',
    'please',
    'that',
    'on',
    'in',
    'add',
    'a',
    'create',
    'for',
  ],
  today: _p(['today']),
  tomorrow: _p(['tomorrow'], blockedNext: ['after']),
  dayAfterTomorrow: _p(['day after tomorrow']),
  nextWeek: _p(['next week']),
  daysLater: _p(['days', 'day']),
  weeksLater: _p(['weeks', 'week']),
  weekdays: [
    _p(['monday']),
    _p(['tuesday']),
    _p(['wednesday']),
    _p(['thursday']),
    _p(['friday']),
    _p(['saturday']),
    _p(['sunday']),
  ],
  hints: const [
    'inspect',
    'hive',
    'queen',
    'eggs',
    'frames of bees',
    'brood',
    'honey',
    'calm',
    'aggressive',
    'swarm',
    'queen cells',
    'disease',
    'super',
    'excluder',
    'foundation',
    'syrup',
    'fondant',
    'pollen substitute',
    'liters',
    'remind me',
    'save',
    'next',
  ],
  corrections: const [
    'no',
    'wrong',
    'correction',
    'actually',
    'sorry',
    'i mean',
  ],
  clear: _p(['clear', 'remove', 'delete', 'erase', 'undo']),
  stopListening: _p(['stop listening', 'stop', 'that is all', 'done']),
  temperamentWords: _p(['temper*', 'mood']),
  commandBreaks: const ['and then', 'after that', 'also', 'then'],
  records: {
    VoiceRecordKind.treat: _p([
      'treat*',
      'appl* treatment',
      'oxalic*',
      'amitraz*',
      'medicat*',
    ]),
    VoiceRecordKind.varroa: _p([
      'mite count*',
      'varroa count*',
      'count* mites',
      'count* varroa',
      'sugar roll*',
      'alcohol wash*',
      'varroa test*',
    ]),
    VoiceRecordKind.queen: _p([
      'new queen',
      'introduc* queen',
      'requeen*',
      'replac* queen',
    ]),
    VoiceRecordKind.harvest: _p(['harvest*', 'extract* honey', 'pull* honey']),
  },
  queries: {
    VoiceQueryKind.lastInspection: _p([
      'when was',
      'when did',
      'last inspect*',
      'last check*',
    ]),
    VoiceQueryKind.today: _p([
      'what do i have',
      'my tasks',
      'what should i do',
      'what is on today',
      'what to do today',
    ]),
  },
);
