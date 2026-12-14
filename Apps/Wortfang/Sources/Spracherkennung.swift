import Foundation
import AVFoundation
import Speech
import PhotoCore

/// Nachsprechen (SOLL P7): Spracherkennung nur auf dem iPhone (`requiresOnDeviceRecognition`), nichts wird übertragen.
/// Fehlt die Erkennung für die Lernsprache auf diesem iPhone oder ist sie nicht erlaubt, wird die Aufgabe übersprungen.
final class Zuhoerer: ObservableObject {
    enum Lage: Equatable {
        case bereit
        case hoert
        case keinZugriff
        case nichtDa
    }

    @Published private(set) var erkannt = ""
    @Published private(set) var lage: Lage = .bereit

    private let engine = AVAudioEngine()
    private var anfrage: SFSpeechAudioBufferRecognitionRequest?
    private var auftrag: SFSpeechRecognitionTask?
    private var erkenner: SFSpeechRecognizer?
    private var tapAktiv = false

    /// Gibt es auf diesem iPhone eine Erkennung ohne Netz für die Sprache, und ist sie nicht verboten?
    static func moeglich(sprache: String) -> Bool {
        let status = SFSpeechRecognizer.authorizationStatus()
        if status == .denied || status == .restricted { return false }
        if AVAudioApplication.shared.recordPermission == .denied { return false }
        guard let erkenner = SFSpeechRecognizer(locale: Locale(identifier: Lernsprache.voiceCode(sprache))) else { return false }
        return erkenner.supportsOnDeviceRecognition
    }

    /// Erlaubnis für Spracherkennung und Mikrofon (fragt nur beim ersten Mal).
    func erlaubnis(_ fertig: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            guard status == .authorized else {
                DispatchQueue.main.async { fertig(false) }
                return
            }
            AVAudioApplication.requestRecordPermission { erlaubt in
                DispatchQueue.main.async { fertig(erlaubt) }
            }
        }
    }

    func start(sprache: String) {
        stopp()
        erlaubnis { [weak self] erlaubt in
            guard let self else { return }
            if erlaubt { self.losHoeren(sprache: sprache) } else { self.lage = .keinZugriff }
        }
    }

    private func losHoeren(sprache: String) {
        guard let erkenner = SFSpeechRecognizer(locale: Locale(identifier: Lernsprache.voiceCode(sprache))),
              erkenner.isAvailable, erkenner.supportsOnDeviceRecognition else {
            lage = .nichtDa
            return
        }
        self.erkenner = erkenner
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            lage = .nichtDa
            return
        }
        let anfrage = SFSpeechAudioBufferRecognitionRequest()
        anfrage.requiresOnDeviceRecognition = true
        anfrage.shouldReportPartialResults = true
        self.anfrage = anfrage
        let eingang = engine.inputNode
        let format = eingang.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            lage = .nichtDa
            return
        }
        eingang.installTap(onBus: 0, bufferSize: 1024, format: format) { puffer, _ in
            anfrage.append(puffer)
        }
        tapAktiv = true
        engine.prepare()
        do {
            try engine.start()
        } catch {
            stopp()
            lage = .nichtDa
            return
        }
        erkannt = ""
        lage = .hoert
        auftrag = erkenner.recognitionTask(with: anfrage) { [weak self] ergebnis, fehler in
            let text = ergebnis?.bestTranscription.formattedString
            let ende = fehler != nil || (ergebnis?.isFinal ?? false)
            DispatchQueue.main.async {
                guard let self else { return }
                if let text { self.erkannt = text }
                if ende { self.stopp() }
            }
        }
    }

    /// Zuhören beenden; das bisher Erkannte bleibt stehen.
    func stopp() {
        if engine.isRunning { engine.stop() }
        if tapAktiv {
            engine.inputNode.removeTap(onBus: 0)
            tapAktiv = false
        }
        anfrage?.endAudio()
        anfrage = nil
        auftrag?.finish()
        auftrag = nil
        if lage == .hoert { lage = .bereit }
    }
}
