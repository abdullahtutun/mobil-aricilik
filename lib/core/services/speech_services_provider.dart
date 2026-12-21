import 'package:mobil_arici/core/services/speech_recognizer.dart';
import 'package:mobil_arici/core/services/speech_synthesizer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'speech_services_provider.g.dart';

/// Testler sahte tanımayla override eder.
@Riverpod(keepAlive: true)
SpeechRecognizer speechRecognizer(Ref ref) => DeviceSpeechRecognizer();

/// Testler sahte okuyucuyla override eder.
@Riverpod(keepAlive: true)
SpeechSynthesizer speechSynthesizer(Ref ref) => DeviceSpeechSynthesizer();
