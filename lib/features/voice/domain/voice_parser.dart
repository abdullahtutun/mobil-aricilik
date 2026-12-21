import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_rules.dart';
import 'package:mobil_arici/features/voice/domain/voice_command.dart';
import 'package:mobil_arici/features/voice/domain/voice_grammar.dart';
import 'package:mobil_arici/features/voice/domain/voice_text.dart';

/// Tanınan metni komuta çevirir; internet gerekmez. [today] yerel takvim
/// günü ("yarın" ondan sayılır).
///
/// Sıra: görev ("hatırlat", ileri bir gün), kovan ekleme, besleme (tür ya
/// da miktar birimi söylendiyse ve "muayene" denmediyse), muayene. Hiçbiri
/// çıkmazsa [UnknownVoiceCommand].
VoiceCommand parseVoiceCommand(
  String text,
  VoiceGrammar grammar, {
  required DateTime today,
}) {
  final tokens = grammar.tokenize(text);
  if (tokens.isEmpty) return const UnknownVoiceCommand();

  final saysInspect = findAny(tokens, grammar.inspect) != null;
  final saysTask =
      findAny(tokens, grammar.task) != null ||
      _laterDayMentioned(tokens, grammar);
  if (saysTask) return _task(tokens, grammar, today);

  if (findAny(tokens, grammar.addHive) case final match?) {
    consume(tokens, match);
    // "yeni kovan 14": "kovan" kalıpta kaldı; tek sayı kovan numarası.
    return AddHiveVoiceCommand(
      hiveNumber:
          _takeHiveNumber(tokens, grammar) ??
          tokens
              .where((t) => t.isNumber && !t.consumed)
              .map((t) => t.word)
              .where((w) => !w.contains('.'))
              .firstOrNull,
    );
  }

  final saysFeeding =
      !saysInspect &&
      (grammar.feedingKinds.values.any((p) => findAny(tokens, p) != null) ||
          findAny(tokens, grammar.syrup) != null ||
          (findAny(tokens, grammar.feed) != null &&
              findAny(tokens, grammar.units) != null));
  final hiveNumber = _takeHiveNumber(tokens, grammar);
  if (saysFeeding) return _feeding(tokens, grammar, hiveNumber);

  final inspection = parseVoiceInspection(tokens, grammar);
  if (!inspection.isEmpty || saysInspect || inspection.save) {
    return InspectVoiceCommand(inspection: inspection, hiveNumber: hiveNumber);
  }
  if (findAny(tokens, grammar.feed) != null) {
    return FeedVoiceCommand(hiveNumber: hiveNumber);
  }
  return const UnknownVoiceCommand();
}

/// Açık muayene formunda söylenen: yalnız muayene alanları ve "kaydet".
VoiceInspection parseVoiceInspectionText(String text, VoiceGrammar grammar) {
  final tokens = grammar.tokenize(text);
  _takeHiveNumber(tokens, grammar);
  return parseVoiceInspection(tokens, grammar);
}

/// Sözcüklerden muayene alanları. Önce işlemler ("bal katı ekledim") ve
/// memeler okunur, sonra ana ve çerçeveler; böylece "bal katı" ballı
/// çerçeve, "oğul memesi" oğul belirtisi sayılmaz.
VoiceInspection parseVoiceInspection(
  List<VoiceToken> tokens,
  VoiceGrammar grammar,
) {
  final fields = <InspectionField>{};
  var values = const InspectionValues();

  final actions = <InspectionAction>{};
  for (final MapEntry(key: action, value: patterns)
      in grammar.actions.entries) {
    if (findAny(tokens, patterns) case final match?) {
      consume(tokens, match);
      actions.add(action);
    }
  }
  values = values.copyWith(actions: actions);

  final save = _take(tokens, grammar.save) != null;

  // Memeler.
  QueenCells? cells;
  for (final MapEntry(key: kind, value: patterns)
      in grammar.queenCellKinds.entries) {
    if (_take(tokens, patterns) != null) {
      cells = kind;
      break;
    }
  }
  if (cells == null) {
    if (findAny(tokens, grammar.queenCells) case final match?) {
      if (_negated(tokens, match, grammar)) cells = QueenCells.none;
      consume(tokens, match);
    }
  }
  if (cells != null) {
    values = values.copyWith(queenCells: cells);
    fields.add(InspectionField.queenCells);
  }

  // Ana: görüldü > taze yumurta > yok.
  bool? queenSeen;
  if (_take(tokens, grammar.queenless) != null) {
    queenSeen = false;
  } else if (findAny(tokens, grammar.queen) case final match?) {
    queenSeen = !_negated(tokens, match, grammar);
    consume(tokens, match);
  }
  bool? eggs;
  if (findAny(tokens, grammar.eggs) case final match?) {
    eggs = !_negated(tokens, match, grammar);
    consume(tokens, match);
  }
  final queenState = switch ((queenSeen, eggs)) {
    (true, _) => QueenState.seen,
    (_, true) => QueenState.eggs,
    (false, _) || (null, false) => QueenState.none,
    (null, null) => null,
  };
  if (queenState != null) {
    values = values.copyWith(queenState: queenState);
    fields.add(InspectionField.queenState);
  }

  // Mizaç: "sakin değil" sinirli, "sinirli değil" sakin.
  Temperament? temperament;
  if (findAny(tokens, grammar.nervous) case final match?) {
    temperament = _negated(tokens, match, grammar)
        ? Temperament.calm
        : Temperament.nervous;
    consume(tokens, match);
  } else if (findAny(tokens, grammar.calm) case final match?) {
    temperament = _negated(tokens, match, grammar)
        ? Temperament.nervous
        : Temperament.calm;
    consume(tokens, match);
  }
  if (temperament != null) {
    values = values.copyWith(temperament: temperament);
    fields.add(InspectionField.temperament);
  }

  if (_yesNo(tokens, grammar.swarmSigns, grammar) case final seen?) {
    values = values.copyWith(swarmSigns: seen);
    fields.add(InspectionField.swarmSigns);
  }
  if (_yesNo(tokens, grammar.disease, grammar) case final suspected?) {
    values = values.copyWith(diseaseSuspected: suspected);
    fields.add(InspectionField.diseaseSuspected);
  }

  if (_frames(tokens, grammar.beeFrames, grammar) case final frames?) {
    values = values.copyWith(beeFrames: frames);
    fields.add(InspectionField.beeFrames);
  }
  if (_frames(tokens, grammar.broodFrames, grammar) case final frames?) {
    values = values.copyWith(broodFrames: frames);
    fields.add(InspectionField.broodFrames);
  }
  if (_frames(tokens, grammar.honeyFrames, grammar) case final frames?) {
    values = values.copyWith(honeyFrames: frames);
    fields.add(InspectionField.honeyFrames);
  }

  return VoiceInspection(values: values, fields: fields, save: save);
}

FeedVoiceCommand _feeding(
  List<VoiceToken> tokens,
  VoiceGrammar grammar,
  String? hiveNumber,
) {
  FeedingKind? kind;
  for (final MapEntry(key: candidate, value: patterns)
      in grammar.feedingKinds.entries) {
    if (_take(tokens, patterns) != null) {
      kind = candidate;
      break;
    }
  }
  _take(tokens, grammar.syrup);
  final wholeApiary = _take(tokens, grammar.wholeApiary) != null;

  double? amount;
  if (findAny(tokens, grammar.units) case final unit?) {
    amount = _numberNear(tokens, unit, grammar, integer: false);
    consume(tokens, unit);
  }
  amount ??= tokens
      .where((t) => t.isNumber && !t.consumed)
      .map((t) => t.number)
      .firstOrNull;
  if (amount != null && amount <= 0) amount = null;

  return FeedVoiceCommand(
    hiveNumber: hiveNumber,
    kind: kind,
    amount: amount,
    wholeApiary: wholeApiary,
  );
}

TaskVoiceCommand _task(
  List<VoiceToken> tokens,
  VoiceGrammar grammar,
  DateTime today,
) {
  while (_take(tokens, grammar.task) != null) {}
  final day = _takeDay(
    tokens,
    grammar,
    DateTime(today.year, today.month, today.day),
  );
  final title = tokens
      .where((t) => !t.consumed && !grammar.taskStopWords.contains(t.word))
      .map((t) => t.word)
      .join(' ');
  final hiveNumber = _takeHiveNumber(tokens, grammar);
  return TaskVoiceCommand(
    title: _capitalize(title, grammar.languageCode),
    day: day,
    hiveNumber: hiveNumber,
  );
}

/// "yarın", "cuma", "3 gün sonra" gibi bugünden sonraki bir gün söylendi.
bool _laterDayMentioned(List<VoiceToken> tokens, VoiceGrammar grammar) =>
    [
      grammar.tomorrow,
      grammar.dayAfterTomorrow,
      grammar.nextWeek,
      ...grammar.weekdays,
    ].any((patterns) => findAny(tokens, patterns) != null) ||
    _relativeDays(tokens, grammar) != null;

/// Söylenen günü okur ve sözcüklerini kullanır; yoksa null.
DateTime? _takeDay(
  List<VoiceToken> tokens,
  VoiceGrammar grammar,
  DateTime today,
) {
  DateTime plus(int days) =>
      DateTime(today.year, today.month, today.day + days);
  if (_take(tokens, grammar.dayAfterTomorrow) != null) return plus(2);
  if (_take(tokens, grammar.tomorrow) != null) return plus(1);
  if (_take(tokens, grammar.today) != null) return today;
  if (_take(tokens, grammar.nextWeek) != null) return plus(7);
  if (_relativeDays(tokens, grammar, consumeTokens: true) case final days?) {
    return plus(days);
  }
  for (final (index, patterns) in grammar.weekdays.indexed) {
    if (_take(tokens, patterns) != null) {
      final weekday = index + 1;
      final ahead = (weekday - today.weekday + 7) % 7;
      return plus(ahead == 0 ? 7 : ahead);
    }
  }
  return null;
}

/// "3 gün sonra" 3, "2 hafta sonra" 14.
int? _relativeDays(
  List<VoiceToken> tokens,
  VoiceGrammar grammar, {
  bool consumeTokens = false,
}) {
  for (final (patterns, factor) in [
    (grammar.daysLater, 1),
    (grammar.weeksLater, 7),
  ]) {
    final match = findAny(tokens, patterns);
    if (match == null || match.start == 0) continue;
    final number = tokens[match.start - 1];
    final value = number.number;
    if (number.consumed || value == null || value != value.roundToDouble()) {
      continue;
    }
    if (consumeTokens) {
      consume(tokens, match);
      number.consumed = true;
    }
    return value.toInt() * factor;
  }
  return null;
}

/// Kovan numarası: "12 numaralı", "kovan 12", "12 nolu". Sözcükleri
/// kullanır; söylenmediyse null.
String? _takeHiveNumber(List<VoiceToken> tokens, VoiceGrammar grammar) {
  for (final (i, token) in tokens.indexed) {
    final value = token.number;
    if (token.consumed || value == null || value != value.roundToDouble()) {
      continue;
    }
    bool marks(int index, List<String> patterns) =>
        index >= 0 &&
        index < tokens.length &&
        !tokens[index].consumed &&
        tokens[index].clause == token.clause &&
        patterns.any((p) => wordMatches(p, tokens[index].word));
    final after = marks(i + 1, grammar.hiveAfter);
    final before = marks(i - 1, grammar.hiveBefore);
    if (!after && !before) continue;
    token.consumed = true;
    if (after) tokens[i + 1].consumed = true;
    if (before) tokens[i - 1].consumed = true;
    return token.word;
  }
  return null;
}

/// Alan sözcüğünün yanındaki çerçeve sayısı (önce önünde: "7 arılı",
/// sonra ardında: "arılı 7"). Sayısı olmayan eşleşme atlanır.
int? _frames(
  List<VoiceToken> tokens,
  List<VoicePhrase> patterns,
  VoiceGrammar grammar,
) {
  for (
    var match = findAny(tokens, patterns);
    match != null;
    match = findAny(tokens, patterns)
  ) {
    final value = _numberNear(tokens, match, grammar, integer: true);
    consume(tokens, match);
    if (value != null && value <= maxInspectionFrames) return value.toInt();
  }
  return null;
}

/// [match]'in önündeki ya da ardındaki kullanılmamış sayı; aradaki dolgu
/// sözcükleri ("çerçeve", "of") atlanır. Sayıyı kullanır.
double? _numberNear(
  List<VoiceToken> tokens,
  PhraseMatch match,
  VoiceGrammar grammar, {
  required bool integer,
}) {
  final clause = tokens[match.start].clause;
  bool filler(VoiceToken t) =>
      !t.isNumber && grammar.fillers.any((p) => wordMatches(p, t.word));
  VoiceToken? search(int from, int step) {
    for (
      var i = from, skipped = 0;
      i >= 0 && i < tokens.length && skipped <= 2;
      i += step
    ) {
      final token = tokens[i];
      if (token.clause != clause) return null;
      if (token.isNumber) {
        return token.consumed ? null : token;
      }
      if (!filler(token)) return null;
      skipped++;
    }
    return null;
  }

  final token = search(match.start - 1, -1) ?? search(match.end, 1);
  final value = token?.number;
  if (token == null || value == null) return null;
  if (integer && value != value.roundToDouble()) return null;
  token.consumed = true;
  return value;
}

/// Evet/hayır alanı: sözcük söylendiyse olumsuzlukla false, değilse true.
bool? _yesNo(
  List<VoiceToken> tokens,
  List<VoicePhrase> patterns,
  VoiceGrammar grammar,
) {
  final match = findAny(tokens, patterns);
  if (match == null) return null;
  final negated = _negated(tokens, match, grammar);
  consume(tokens, match);
  return !negated;
}

/// [match]'in kendi cümle parçasında, önünde ya da ardında olumsuzluk var.
bool _negated(
  List<VoiceToken> tokens,
  PhraseMatch match,
  VoiceGrammar grammar,
) {
  final clause = tokens[match.start].clause;
  bool negation(int i, List<String> words) =>
      i >= 0 &&
      i < tokens.length &&
      tokens[i].clause == clause &&
      words.contains(tokens[i].word);
  for (var i = 1; i <= grammar.negationBefore; i++) {
    if (negation(match.start - i, grammar.negationsBefore)) return true;
  }
  for (var i = 0; i < grammar.negationAfter; i++) {
    if (negation(match.end + i, grammar.negationsAfter)) return true;
  }
  return false;
}

PhraseMatch? _take(List<VoiceToken> tokens, List<VoicePhrase> patterns) {
  final match = findAny(tokens, patterns);
  if (match != null) consume(tokens, match);
  return match;
}

String _capitalize(String text, String languageCode) {
  if (text.isEmpty) return text;
  final first = text[0];
  final upper = languageCode == 'tr' && first == 'i'
      ? 'İ'
      : first.toUpperCase();
  return '$upper${text.substring(1)}';
}
