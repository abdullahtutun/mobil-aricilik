import AVFoundation
import Flutter
import UIKit
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Periyodik senkron (lib/app/background_sync.dart). Kimlik Info.plist'teki
    // BGTaskSchedulerPermittedIdentifiers ile aynı; iOS 15 dakikadan önce
    // başlatmaz, zamanı kullanıma göre kendisi seçer.
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: "com.tutunsoft.mobilarici.sync",
      earliestBeginInSeconds: NSNumber(value: 15 * 60)
    )
    // Çıkarma hatırlatıcısı (flutter_local_notifications) uygulama açıkken
    // de görünsün.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Sesli asistanın sesli okuması (lib/core/services/speech_synthesizer.dart).
  private var speech: SpeechSynthesizerChannel?

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SpeechSynthesizerChannel") {
      speech = SpeechSynthesizerChannel(messenger: registrar.messenger())
    }
  }
}

/// AVSpeechSynthesizer ile sesli okuma (internet gerekmez). `speak` okuma
/// bitince `true`, susturulunca ya da dil yoksa `false` döner.
final class SpeechSynthesizerChannel: NSObject, AVSpeechSynthesizerDelegate {
  private let channel: FlutterMethodChannel
  private let synthesizer = AVSpeechSynthesizer()
  private var pending: [ObjectIdentifier: FlutterResult] = [:]

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "mobil_arici/speech_synthesizer", binaryMessenger: messenger)
    super.init()
    synthesizer.delegate = self
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return }
      switch call.method {
      case "speak":
        let args = call.arguments as? [String: Any]
        self.speak(args?["text"] as? String ?? "", language: args?["language"] as? String ?? "", result: result)
      case "stop":
        self.synthesizer.stopSpeaking(at: .immediate)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func speak(_ text: String, language: String, result: @escaping FlutterResult) {
    // "tr" gibi yalın dil kodu her sürümde ses vermez; o dildeki ilk ses.
    let voice = AVSpeechSynthesisVoice(language: language)
      ?? AVSpeechSynthesisVoice.speechVoices().first { $0.language.hasPrefix(language) }
    guard !text.isEmpty, let voice else {
      result(false)
      return
    }
    // Sessiz moddaki telefonda da duyulsun; diğer sesleri kısar.
    try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.duckOthers])
    if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    let utterance = AVSpeechUtterance(string: text)
    utterance.voice = voice
    pending[ObjectIdentifier(utterance)] = result
    synthesizer.speak(utterance)
  }

  private func finish(_ utterance: AVSpeechUtterance, done: Bool) {
    pending.removeValue(forKey: ObjectIdentifier(utterance))?(done)
    if pending.isEmpty {
      try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
    finish(utterance, done: true)
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
    finish(utterance, done: false)
  }
}
