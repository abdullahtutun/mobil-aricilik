import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobil_arici/features/feeding/domain/feeding.dart';
import 'package:mobil_arici/features/inspections/domain/inspection.dart';
import 'package:mobil_arici/features/inspections/domain/inspection_draft.dart';

part 'voice_command.freezed.dart';

/// Sesle söylenen muayene: yalnız söylenen alanlar [fields]'ta; işlemler
/// [InspectionValues.actions]'ta. [cleared] silinmesi söylenen alanlar
/// ("anayı sil"). [save] "kaydet" ya da "sıradaki" de söylendi.
@freezed
abstract class VoiceInspection with _$VoiceInspection {
  const factory({
    @Default(InspectionValues()) InspectionValues values,
    @Default(<InspectionField>{}) Set<InspectionField> fields,
    @Default(<InspectionField>{}) Set<InspectionField> cleared,
    @Default(false) bool save,
  }) = _VoiceInspection;
}

extension VoiceInspectionContent on VoiceInspection {
  /// Ne alan ne işlem söylendi, silinen de yok.
  bool get isEmpty =>
      fields.isEmpty && cleared.isEmpty && values.actions.isEmpty;
}

/// Söylenenden çıkan komut. Komut kayıt yazmaz: ilgili form, söylenenlerle
/// dolu açılır ve arıcı orada onaylar.
///
/// Sınıf kapalı (`sealed`); asistan komutları `switch` ile işlediği için
/// yeni bir komut eklenince derleyici işlenmeyeni gösterir.
sealed class VoiceCommand {
  const new();

  /// Söylenen kovan numarası ("12"); söylenmediyse null.
  String? get hiveNumber;
}

/// Kovanın muayenesi.
final class InspectVoiceCommand extends VoiceCommand {
  const new({required this.inspection, this.hiveNumber});

  final VoiceInspection inspection;

  @override
  final String? hiveNumber;
}

/// Kovana ya da arılığın tümüne besleme. [amount] kovan başına, kullanıcının
/// biriminde (şurupta litre, değilse kilogram).
final class FeedVoiceCommand extends VoiceCommand {
  const new({
    this.hiveNumber,
    this.kind,
    this.amount,
    this.wholeApiary = false,
  });

  @override
  final String? hiveNumber;
  final FeedingKind? kind;
  final double? amount;
  final bool wholeApiary;
}

/// Arılığa yeni kovan.
final class AddHiveVoiceCommand extends VoiceCommand {
  const new({this.hiveNumber});

  @override
  final String? hiveNumber;
}

/// Görev; [day] söylenen gün (yerel takvim günü), söylenmediyse null.
final class TaskVoiceCommand extends VoiceCommand {
  const new({required this.title, this.day, this.hiveNumber});

  final String title;
  final DateTime? day;

  @override
  final String? hiveNumber;
}

/// Sesle açılan kayıt formu: alanları formda seçilir, asistan yalnız
/// kovanı (hasatta arılığı) bulur.
enum VoiceRecordKind { treat, varroa, queen, harvest }

/// Kovana (ya da [wholeApiary] ile arılığın tümüne) ilaç, varroa ölçümü,
/// yeni ana ya da arılığa hasat formu.
final class RecordVoiceCommand extends VoiceCommand {
  const new({required this.kind, this.hiveNumber, this.wholeApiary = false});

  final VoiceRecordKind kind;
  final bool wholeApiary;

  @override
  final String? hiveNumber;
}

/// Sesle sorulan: kayıt açmaz, cevabı sesle okunur.
enum VoiceQueryKind {
  /// "12 en son ne zaman muayene edildi?"
  lastInspection,

  /// "Bugün ne işim var?"
  today,
}

final class QueryVoiceCommand extends VoiceCommand {
  const new({required this.kind, this.hiveNumber});

  final VoiceQueryKind kind;

  @override
  final String? hiveNumber;
}

/// Söylenenden komut çıkmadı.
final class UnknownVoiceCommand extends VoiceCommand {
  const new();

  @override
  String? get hiveNumber => null;
}

/// Bir cümleden çıkan komutlardan biri ve onun söylendiği parça.
final class VoiceUtterance {
  const new({required this.text, required this.command});

  final String text;
  final VoiceCommand command;
}
