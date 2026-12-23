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
}) => _parse(text, grammar, today, null);

/// Söylenen cümlenin sözcükleri ve hangilerinin komuta girdiği; ekranda
/// anlaşılan sözcükler vurgulanır. Düzeltme sözleri ("hayır") anlaşılan
/// sayılmaz. Sayı sözcükleri rakamla gelir ("yedi" → "7").
List<VoiceWord> voiceUnderstoodWords(
  String text,
  VoiceGrammar grammar, {
  required DateTime today,
}) {
  final trace = _Trace();
  _parse(text, grammar, today, trace);
  return [
    for (final (i, token) in trace.tokens.indexed)
      (
        word: token.word,
        understood: (token.consumed || token.noted) && !trace.skipped(i),
      ),
  ];
}

typedef VoiceWord = ({String word, bool understood});

/// Örnek cümle yazıldığı gibi, sözcük sözcük; asistanın dinlediği
/// sözcükler işaretli (rehberde koyu yazılır). Ayrıştırmada tek başına
/// karşılığı olmayan parça (birleşik sayının parçası) düz kalır.
List<VoiceWord> voiceExampleWords(
  String text,
  VoiceGrammar grammar, {
  required DateTime today,
}) {
  final parsed = voiceUnderstoodWords(text, grammar, today: today);
  var next = 0;
  return [
    for (final piece in text.trim().split(RegExp(r'\s+')))
      if (piece.isNotEmpty)
        (
          word: piece,
          understood: () {
            final own = [for (final t in grammar.tokenize(piece)) t.word];
            if (own.isEmpty) return false;
            final at = _runAt(parsed, own, next);
            if (at < 0) return false;
            next = at + own.length;
            return parsed.sublist(at, next).any((w) => w.understood);
          }(),
        ),
  ];
}

/// [run] sözcüklerinin [words] içinde [from]'dan sonra art arda geçtiği
/// yer; yoksa -1.
int _runAt(List<VoiceWord> words, List<String> run, int from) {
  for (var i = from; i + run.length <= words.length; i++) {
    var same = true;
    for (var j = 0; j < run.length && same; j++) {
      same = words[i + j].word == run[j];
    }
    if (same) return i;
  }
  return -1;
}

/// Ayrıştırmanın kullandığı sözcükler ve baştaki düzeltme sözleri.
class _Trace {
  List<VoiceToken> tokens = const [];
  Set<int> _skipped = const {};

  bool skipped(int index) => _skipped.contains(index);

  void record(List<VoiceToken> tokens) {
    this.tokens = tokens;
    _skipped = {
      for (final (i, token) in tokens.indexed)
        if (token.consumed) i,
    };
  }
}

VoiceCommand _parse(
  String text,
  VoiceGrammar grammar,
  DateTime today,
  _Trace? trace,
) {
  final tokens = grammar.tokenize(text);
  _skipCorrections(tokens, grammar);
  trace?.record(tokens);
  if (tokens.every((t) => t.consumed)) return const UnknownVoiceCommand();

  // Soru önce: "bugün ne işim var" görev değil, "12 en son ne zaman
  // muayene" muayene değil.
  for (final MapEntry(key: kind, value: phrases) in grammar.queries.entries) {
    if (findAny(tokens, phrases) case final match?) {
      consume(tokens, match);
      return QueryVoiceCommand(
        kind: kind,
        hiveNumber: kind == VoiceQueryKind.lastInspection
            ? _takeHiveNumber(tokens, grammar) ?? _bareNumber(tokens)
            : null,
      );
    }
  }

  final saysInspect = findAny(tokens, grammar.inspect) != null;
  final saysTask =
      findAny(tokens, grammar.task) != null ||
      _laterDayMentioned(tokens, grammar);
  if (saysTask) return _task(tokens, grammar, today);

  // "12'ye ilaç verdim", "varroa saydım": formu açılır, alanlar orada.
  // Muayene dendiyse muayene kalır.
  if (!saysInspect) {
    for (final MapEntry(key: kind, value: phrases) in grammar.records.entries) {
      if (findAny(tokens, phrases) case final match?) {
        consume(tokens, match);
        final wholeApiary = findAny(tokens, grammar.wholeApiary) != null;
        return RecordVoiceCommand(
          kind: kind,
          wholeApiary: wholeApiary && kind == VoiceRecordKind.treat,
          hiveNumber: kind == VoiceRecordKind.harvest
              ? null
              : _takeHiveNumber(tokens, grammar) ??
                    _takeDativeNumber(tokens, grammar) ??
                    _bareNumber(tokens),
        );
      }
    }
  }

  if (findAny(tokens, grammar.addHive) case final match?) {
    consume(tokens, match);
    // "yeni kovan 14": "kovan" kalıpta kaldı; tek sayı kovan numarası.
    return AddHiveVoiceCommand(
      hiveNumber: _takeHiveNumber(tokens, grammar) ?? _bareNumber(tokens),
    );
  }

  final saysFeeding =
      !saysInspect &&
      (grammar.feedingKinds.values.any((p) => findAny(tokens, p) != null) ||
          findAny(tokens, grammar.syrup) != null ||
          (findAny(tokens, grammar.feed) != null &&
              findAny(tokens, grammar.units) != null));
  final hiveNumber = _takeHiveNumber(tokens, grammar);
  if (saysFeeding) {
    return _feeding(
      tokens,
      grammar,
      hiveNumber ?? _takeDativeNumber(tokens, grammar),
    );
  }

  final inspection = parseVoiceInspection(tokens, grammar);
  // "kovanlara mama verdim": muayene denmedi, tek işlem besleme; besleme.
  if (!saysInspect &&
      inspection.fields.isEmpty &&
      inspection.cleared.isEmpty &&
      inspection.values.actions.length == 1 &&
      inspection.values.actions.single == InspectionAction.fed) {
    final fresh = grammar.tokenize(text);
    _skipCorrections(fresh, grammar);
    trace?.record(fresh);
    return _feeding(
      fresh,
      grammar,
      _takeHiveNumber(fresh, grammar) ?? _takeDativeNumber(fresh, grammar),
    );
  }
  if (!inspection.isEmpty || saysInspect || inspection.save) {
    return InspectVoiceCommand(inspection: inspection, hiveNumber: hiveNumber);
  }
  if (findAny(tokens, grammar.feed) != null) {
    return FeedVoiceCommand(hiveNumber: hiveNumber);
  }
  return const UnknownVoiceCommand();
}

/// Bir cümlede birden çok komut: "5'e şurup verdim, yarın da ilaç
/// hatırlat" besleme ve görev. Cümle "bir de", "ondan sonra" gibi sözlerde
/// ve virgülde bölünür. Sözle ayrılan parça kendi başına bir komutsa ayrı
/// komut olur; virgülle ayrılan parça ise ancak öncekinden başka türde ve
/// kendi başına bir komutsa ayrılır ("ana var, 7 arılı" tek muayene).
/// Önceki parça tek başına anlaşılmadıysa ("kovan 8, varroa saydım")
/// virgülde ayrılmaz. Ayrı sayılmayan parça öncekine eklenir. Sırayla, her
/// biri söylendiği metinle.
List<VoiceUtterance> parseVoiceCommands(
  String text,
  VoiceGrammar grammar, {
  required DateTime today,
}) {
  VoiceCommand parse(String part) =>
      parseVoiceCommand(part, grammar, today: today);
  final parts = _splitCommands(text, grammar);
  final result = <VoiceUtterance>[];
  for (final (:part, :spokenBreak) in parts) {
    if (result.isEmpty) {
      result.add(VoiceUtterance(text: part, command: parse(part)));
      continue;
    }
    final previous = result.last;
    final alone = parse(part);
    final separate =
        _standalone(alone, part, grammar) &&
        (spokenBreak ||
            (previous.command is! UnknownVoiceCommand &&
                alone.runtimeType != previous.command.runtimeType));
    if (separate) {
      result.add(VoiceUtterance(text: part, command: alone));
    } else {
      final joined = '${previous.text}, $part';
      result.last = VoiceUtterance(text: joined, command: parse(joined));
    }
  }
  return result.isEmpty
      ? [VoiceUtterance(text: text, command: parse(text))]
      : result;
}

/// Metnin parçaları; `spokenBreak` parçanın önünde "bir de" gibi söz var
/// (virgül değil).
List<({String part, bool spokenBreak})> _splitCommands(
  String said,
  VoiceGrammar grammar,
) {
  final breaks = grammar.commandBreaks.map(RegExp.escape).join('|');
  final pattern = RegExp(
    r'([,;،؛।]|(?<!\d)\.\s|(?<![\p{L}\p{M}\p{N}])(?:'
    '$breaks'
    r')(?![\p{L}\p{M}\p{N}]))',
    caseSensitive: false,
    unicode: true,
  );
  final result = <({String part, bool spokenBreak})>[];
  var start = 0;
  var spoken = false;
  // Farsça ve Hintçe rakam ve harf biçimleri sözlükteki gibi olsun.
  final text = normalizeVoiceScript(said);
  for (final match in pattern.allMatches(text)) {
    final part = text.substring(start, match.start).trim();
    if (part.isNotEmpty) result.add((part: part, spokenBreak: spoken));
    spoken = match[0]!.trim().length > 1;
    start = match.end;
  }
  final last = text.substring(start).trim();
  if (last.isNotEmpty) result.add((part: last, spokenBreak: spoken));
  return result;
}

/// Parça kendi başına bir komut: muayene ancak kovan numarası ya da
/// "muayene" sözüyle; anlaşılmayan değil.
bool _standalone(VoiceCommand command, String text, VoiceGrammar grammar) =>
    switch (command) {
      UnknownVoiceCommand() => false,
      InspectVoiceCommand(:final hiveNumber) =>
        hiveNumber != null ||
            findAny(grammar.tokenize(text), grammar.inspect) != null,
      _ => true,
    };

/// Açık muayene formunda söylenen: yalnız muayene alanları ve "kaydet".
VoiceInspection parseVoiceInspectionText(String text, VoiceGrammar grammar) {
  final tokens = grammar.tokenize(text);
  _skipCorrections(tokens, grammar);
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
  final cleared = _cleared(tokens, grammar);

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

  return VoiceInspection(
    values: values,
    fields: fields.difference(cleared),
    cleared: cleared,
    save: save,
  );
}

/// Silme sözcüğü ("sil", "kaldır") olan cümle parçalarındaki alanlar:
/// "anayı sil", "ballı çerçeveyi kaldır". Sözcüklerini kullanır.
Set<InspectionField> _cleared(List<VoiceToken> tokens, VoiceGrammar grammar) {
  final cleared = <InspectionField>{};
  for (
    var verb = findAny(tokens, grammar.clear);
    verb != null;
    verb = findAny(tokens, grammar.clear)
  ) {
    consume(tokens, verb);
    final clause = tokens[verb.start].clause;
    final inClause = [
      for (final t in tokens)
        if (t.clause == clause) t,
    ];
    for (final MapEntry(key: field, value: patterns) in _fieldNames(
      grammar,
    ).entries) {
      if (findAny(inClause, patterns) case final match?) {
        consume(inClause, match);
        cleared.add(field);
      }
    }
  }
  return cleared;
}

/// Alanların adları (sayısız): silmede alanı tanımak için.
Map<InspectionField, List<VoicePhrase>> _fieldNames(VoiceGrammar grammar) => {
  InspectionField.queenCells: [
    for (final kind in grammar.queenCellKinds.values) ...kind,
    ...grammar.queenCells,
  ],
  InspectionField.queenState: [
    ...grammar.queenless,
    ...grammar.queen,
    ...grammar.eggs,
  ],
  InspectionField.beeFrames: grammar.beeFrames,
  InspectionField.broodFrames: grammar.broodFrames,
  InspectionField.honeyFrames: grammar.honeyFrames,
  InspectionField.temperament: [
    ...grammar.temperamentWords,
    ...grammar.calm,
    ...grammar.nervous,
  ],
  InspectionField.swarmSigns: grammar.swarmSigns,
  InspectionField.diseaseSuspected: grammar.disease,
};

/// Cümlenin başındaki "hayır", "yanlış" gibi düzeltme sözcüklerini atlar.
void _skipCorrections(List<VoiceToken> tokens, VoiceGrammar grammar) {
  for (final token in tokens.take(2)) {
    if (grammar.corrections.contains(token.word)) token.consumed = true;
  }
}

/// [previous] komutun düzeltmesi ya da eki olarak söylenen [text]:
/// "hayır, 8 çerçeve", "anayı sil", "12 numara", "cuma". Söylenen başka
/// türde tam bir komutsa (ör. muayeneden sonra "5'e şurup") o komut
/// döner; değilse söylenenler [previous]'un üstüne yazılır.
VoiceCommand refineVoiceCommand(
  VoiceCommand previous,
  String text,
  VoiceGrammar grammar, {
  required DateTime today,
}) {
  final next = parseVoiceCommand(text, grammar, today: today);
  return switch ((previous, next)) {
    (final InspectVoiceCommand before, final InspectVoiceCommand after) =>
      InspectVoiceCommand(
        inspection: mergeVoiceInspection(before.inspection, after.inspection),
        hiveNumber: after.hiveNumber ?? before.hiveNumber,
      ),
    (final FeedVoiceCommand before, final FeedVoiceCommand after) =>
      FeedVoiceCommand(
        hiveNumber: after.hiveNumber ?? before.hiveNumber,
        kind: after.kind ?? before.kind,
        amount: after.amount ?? before.amount,
        wholeApiary: after.wholeApiary || before.wholeApiary,
      ),
    (final TaskVoiceCommand before, final TaskVoiceCommand after) =>
      TaskVoiceCommand(
        title: after.title.isEmpty ? before.title : after.title,
        day: after.day ?? before.day,
        hiveNumber: after.hiveNumber ?? before.hiveNumber,
      ),
    (final AddHiveVoiceCommand before, final AddHiveVoiceCommand after) =>
      AddHiveVoiceCommand(hiveNumber: after.hiveNumber ?? before.hiveNumber),
    (final RecordVoiceCommand before, final RecordVoiceCommand after)
        when before.kind == after.kind =>
      RecordVoiceCommand(
        kind: after.kind,
        hiveNumber: after.hiveNumber ?? before.hiveNumber,
        wholeApiary: after.wholeApiary || before.wholeApiary,
      ),
    (_, UnknownVoiceCommand()) => _refineFragment(previous, text, grammar),
    _ => next,
  };
}

/// Tek başına komut olmayan düzeltme: sayılar ve birimler önceki komuta
/// göre okunur ("12" kovan numarası, "3 litre" miktar, "15" yeni kovanın
/// numarası).
VoiceCommand _refineFragment(
  VoiceCommand previous,
  String text,
  VoiceGrammar grammar,
) {
  final tokens = grammar.tokenize(text);
  _skipCorrections(tokens, grammar);
  final marked = _takeHiveNumber(tokens, grammar);
  String? bareNumber() => _bareNumber(tokens);
  switch (previous) {
    case InspectVoiceCommand(:final inspection, :final hiveNumber):
      final added = parseVoiceInspection(tokens, grammar);
      return InspectVoiceCommand(
        inspection: mergeVoiceInspection(inspection, added),
        hiveNumber:
            marked ?? (added.isEmpty ? bareNumber() : null) ?? hiveNumber,
      );
    case FeedVoiceCommand(:final kind, :final amount, :final wholeApiary):
      final saidUnit = findAny(tokens, grammar.units) != null;
      final fragment = _feeding(tokens, grammar, marked);
      final amountAsHive = fragment.amount;
      return FeedVoiceCommand(
        hiveNumber:
            marked ??
            (saidUnit || amountAsHive == null
                ? null
                : _wholeNumber(amountAsHive)) ??
            previous.hiveNumber,
        kind: fragment.kind ?? kind,
        amount: saidUnit ? fragment.amount ?? amount : amount,
        wholeApiary: fragment.wholeApiary || wholeApiary,
      );
    case AddHiveVoiceCommand(:final hiveNumber):
      return AddHiveVoiceCommand(
        hiveNumber: marked ?? bareNumber() ?? hiveNumber,
      );
    case RecordVoiceCommand(:final kind, :final wholeApiary):
      return RecordVoiceCommand(
        kind: kind,
        wholeApiary:
            wholeApiary || findAny(tokens, grammar.wholeApiary) != null,
        hiveNumber:
            marked ??
            _takeDativeNumber(tokens, grammar) ??
            bareNumber() ??
            previous.hiveNumber,
      );
    case QueryVoiceCommand(:final kind):
      return QueryVoiceCommand(
        kind: kind,
        hiveNumber: marked ?? bareNumber() ?? previous.hiveNumber,
      );
    case TaskVoiceCommand():
      return previous;
    case UnknownVoiceCommand():
      return previous;
  }
}

/// Kullanılmamış ilk tam sayı ("yeni kovan 14"); yoksa null.
String? _bareNumber(List<VoiceToken> tokens) => tokens
    .where((t) => t.isNumber && !t.consumed)
    .map((t) => t.word)
    .where((w) => !w.contains('.'))
    .firstOrNull;

String? _wholeNumber(double value) =>
    value == value.roundToDouble() && value > 0 ? '${value.toInt()}' : null;

/// [added]'da söylenenler [base]'in üstüne: yeni alanlar yazılır, silinen
/// alanlar çıkar, işlemler eklenir.
VoiceInspection mergeVoiceInspection(
  VoiceInspection base,
  VoiceInspection added,
) {
  var values = base.values;
  final said = added.values;
  for (final field in added.fields) {
    values = _copyField(values, said, field);
  }
  for (final field in added.cleared) {
    values = _copyField(values, const InspectionValues(), field);
  }
  return VoiceInspection(
    values: values.copyWith(actions: {...values.actions, ...said.actions}),
    fields: {...base.fields.difference(added.cleared), ...added.fields},
    cleared: {...base.cleared.difference(added.fields), ...added.cleared},
    save: base.save || added.save,
  );
}

/// [from]'daki [field] değerini [to]'ya yazar.
InspectionValues _copyField(
  InspectionValues to,
  InspectionValues from,
  InspectionField field,
) => switch (field) {
  InspectionField.queenState => to.copyWith(queenState: from.queenState),
  InspectionField.beeFrames => to.copyWith(beeFrames: from.beeFrames),
  InspectionField.broodFrames => to.copyWith(broodFrames: from.broodFrames),
  InspectionField.honeyFrames => to.copyWith(honeyFrames: from.honeyFrames),
  InspectionField.temperament => to.copyWith(temperament: from.temperament),
  InspectionField.swarmSigns => to.copyWith(swarmSigns: from.swarmSigns),
  InspectionField.queenCells => to.copyWith(queenCells: from.queenCells),
  InspectionField.diseaseSuspected => to.copyWith(
    diseaseSuspected: from.diseaseSuspected,
  ),
};

/// Ellerin serbest olduğu dinlemeyi bitirme sözü ("dur", "bitir").
bool saysStopListening(String text, VoiceGrammar grammar) =>
    findAny(grammar.tokenize(text), grammar.stopListening) != null;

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

/// Yönelme ekli tam sayı ("5'e şurup", "yediye kek"): kovan numarası.
/// Sözcüğü kullanır; yoksa null.
String? _takeDativeNumber(List<VoiceToken> tokens, VoiceGrammar grammar) {
  for (final token in tokens) {
    final value = token.number;
    if (token.consumed ||
        value == null ||
        value != value.roundToDouble() ||
        !grammar.isDative(token.suffix)) {
      continue;
    }
    token.consumed = true;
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
  bool negation(int i, List<String> words) {
    final found =
        i >= 0 &&
        i < tokens.length &&
        tokens[i].clause == clause &&
        words.contains(tokens[i].word);
    if (found) tokens[i].noted = true;
    return found;
  }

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
