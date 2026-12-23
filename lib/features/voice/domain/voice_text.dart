/// Tanınan metnin sözcükleri. Ayrıştırıcı sözcükleri okurken kullananları
/// [consumed] işaretler; aynı sözcük iki alana gitmez.
class VoiceToken {
  new(this.word, {this.number, this.clause = 0, this.suffix = ''});

  /// Küçük harfli, noktalamasız sözcük; sayıysa rakamla ("12", "1.5").
  final String word;

  /// Sözcük bir sayıysa değeri.
  final double? number;

  /// Sözcüğün bulunduğu cümle parçası; "ve", "ama" ve noktalama yeni parça
  /// açar. Olumsuzluk ("yok") yalnız kendi parçasında geçerli.
  final int clause;

  /// Sayıya gelen ek ("5'e", "beşe" → `e`); yoksa boş.
  final String suffix;

  bool consumed = false;

  /// Anlamı komuta girdi ama başka kalıba kapanmadı (olumsuzluk: "ana
  /// yok"taki "yok"); yalnız ekranda vurgulanır.
  bool noted = false;

  bool get isNumber => number != null;

  @override
  String toString() => word;
}

/// Sözcük kalıbı: sonu `*` ise önek eşleşir ("kat ekle*" "ekledim"i de
/// tutar), değilse sözcük birebir.
bool wordMatches(String pattern, String word) => pattern.endsWith('*')
    ? word.startsWith(pattern.substring(0, pattern.length - 1))
    : word == pattern;

/// Çok sözcüklü kalıp ("bal katı ekle*"). Kalıbın sözcükleri arasında en
/// çok [gap] başka sözcük olabilir ("bir kat ekledim", "added a super").
/// [blockedNext]: eşleşmenin hemen ardından bu sözcüklerden biri geliyorsa
/// eşleşme sayılmaz ("ana" + "ızgarası", "polen" + "tuzağı").
class VoicePhrase {
  const new(this.pattern, {this.blockedNext = const [], this.gap = 1});

  final String pattern;
  final List<String> blockedNext;
  final int gap;

  List<String> get words => pattern.split(' ');
}

/// Bir kalıbın metindeki yeri: `start` ilk, `end` son sözcüğün ardı.
typedef PhraseMatch = ({int start, int end});

/// [tokens] içinde [phrase]'in kullanılmamış sözcüklerle ilk eşleşmesi.
PhraseMatch? findPhrase(List<VoiceToken> tokens, VoicePhrase phrase) {
  final words = phrase.words;
  for (var start = 0; start < tokens.length; start++) {
    if (tokens[start].consumed ||
        !wordMatches(words.first, tokens[start].word)) {
      continue;
    }
    var position = start;
    var matched = true;
    for (final word in words.skip(1)) {
      var found = -1;
      for (
        var next = position + 1;
        next <= position + 1 + phrase.gap && next < tokens.length;
        next++
      ) {
        final token = tokens[next];
        if (token.consumed || token.clause != tokens[start].clause) break;
        if (wordMatches(word, token.word)) {
          found = next;
          break;
        }
      }
      if (found < 0) {
        matched = false;
        break;
      }
      position = found;
    }
    if (!matched) continue;
    final end = position + 1;
    if (end < tokens.length &&
        phrase.blockedNext.any((p) => wordMatches(p, tokens[end].word))) {
      continue;
    }
    return (start: start, end: end);
  }
  return null;
}

/// [phrases]'tan ilk eşleşen; kalıplar verildiği sırayla denenir (uzun ve
/// özel kalıp önce).
PhraseMatch? findAny(List<VoiceToken> tokens, List<VoicePhrase> phrases) {
  for (final phrase in phrases) {
    if (findPhrase(tokens, phrase) case final match?) return match;
  }
  return null;
}

/// Eşleşmenin sözcüklerini kullanıldı işaretler.
void consume(List<VoiceToken> tokens, PhraseMatch match) {
  for (var i = match.start; i < match.end; i++) {
    tokens[i].consumed = true;
  }
}

/// Kalıp listesini kısaca yazmak için: `phrases(['ana', 'kraliçe*'])`.
List<VoicePhrase> phrases(
  List<String> patterns, {
  List<String> blockedNext = const [],
}) => [
  for (final pattern in patterns)
    VoicePhrase(pattern, blockedNext: blockedNext),
];

/// Yazı farklarını giderir: Farsça ve Hintçe rakamlar ASCII rakam olur,
/// Arapça harf biçimleri Farsçaya (ي→ی, ك→ک), harekeler atılır, sözcük
/// içi görünmez birleştirici (ZWNJ, "می‌کنم") boşluk olur.
String normalizeVoiceScript(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final digit = _digitOf(rune);
    if (digit != null) {
      buffer.write(digit);
    } else if (rune == 0x064A || rune == 0x0649) {
      buffer.writeCharCode(0x06CC);
    } else if (rune == 0x0643) {
      buffer.writeCharCode(0x06A9);
    } else if (rune == 0x200C) {
      buffer.write(' ');
    } else if ((rune >= 0x064B && rune <= 0x065F) || rune == 0x0670) {
      continue;
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// Farsça (۰–۹), Arapça (٠–٩) ve Devanagari (०–९) rakamın değeri.
int? _digitOf(int rune) {
  for (final zero in const [0x06F0, 0x0660, 0x0966]) {
    if (rune >= zero && rune <= zero + 9) return rune - zero;
  }
  return null;
}

/// Kalıbı yalnız tam sözcük olarak tutan düzenli ifade; `\b` yalnız Latin
/// harflerde çalıştığından Kiril, Fars ve Devanagari yazısı için harf
/// sınırı elle yazılır.
RegExp wholeWords(String pattern) => RegExp(
  '(?<![\\p{L}\\p{M}\\p{N}])(?:$pattern)(?![\\p{L}\\p{M}\\p{N}])',
  unicode: true,
);
