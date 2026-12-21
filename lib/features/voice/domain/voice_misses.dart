import 'package:mobil_arici/features/feedback/domain/feedback_rules.dart';

/// Saklanan en çok anlaşılamayan cümle; eskisi düşer.
const voiceMissesMax = 30;

/// [text]'i [misses]'in başına ekler (en yeni önce). Aynı cümle bir kez
/// durur; boş cümle eklenmez; [voiceMissesMax]'tan fazlası düşer.
List<String> addVoiceMiss(List<String> misses, String text) {
  final said = text.trim();
  if (said.isEmpty) return misses;
  return [
    said,
    ...misses.where((m) => m.toLowerCase() != said.toLowerCase()),
  ].take(voiceMissesMax).toList();
}

/// Geri bildirim olarak gönderilecek metin: [header] ve her cümle ayrı
/// satırda, dili ile. Geri bildirim sınırını aşarsa eski cümleler düşer.
String voiceMissesMessage(
  List<String> misses, {
  required String header,
  required String languageCode,
}) {
  final lines = <String>['$header ($languageCode)', ''];
  for (final miss in misses) {
    final line = '• $miss';
    if ([...lines, line].join('\n').length > feedbackMessageMaxLength) break;
    lines.add(line);
  }
  return lines.join('\n');
}
