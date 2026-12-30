import AppIntents
import Observation
import UIKit
import PhotoCore

/// Wunsch von außen, eine Aufnahme zu starten (Aktionstaste, Siri, Kurzbefehle, Widget). `RootView` erfüllt ihn auf demselben Weg wie
/// der Knopf „Aufnehmen“. Steht nur im Arbeitsspeicher.
@MainActor
@Observable
final class RecordRequest {
    static let shared = RecordRequest()

    /// Älter als das: Der Wunsch gilt nicht mehr, sonst begänne die App später unerwartet mit einer Aufnahme.
    static let lifetime: TimeInterval = 60

    private(set) var askedAt: Date?

    func ask(now: Date = .now) { askedAt = now }

    /// `true`, wenn ein frischer Wunsch da war. Danach ist er erledigt.
    @discardableResult
    func take(now: Date = .now) -> Bool {
        defer { askedAt = nil }
        guard let askedAt else { return false }
        return now.timeIntervalSince(askedAt) < Self.lifetime
    }
}

/// Weg zur Aufnahme, für den Knopf und den Kurzbefehl derselbe: erst die Gratis-Grenze, dann das Einverständnis.
enum RecordPath: Equatable {
    case plus, consent, record

    static func next(counted: [Date], hasAccess: Bool, asksConsent: Bool, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> RecordPath {
        guard Allowance.canRecord(dates: counted, hasAccess: hasAccess, now: now, calendar: calendar) else { return .plus }
        return asksConsent ? .consent : .record
    }
}

/// „Aufnahme starten“: für die Aktionstaste, Siri und die Kurzbefehle-App. Öffnet Fonotinta; das Mikrofon läuft erst dort und erst nach
/// der Frage nach dem Einverständnis (wenn sie nicht im Profil abgeschaltet ist).
struct StartRecordingIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.record.title"
    static var description = IntentDescription("intent.record.description")
    static var openAppWhenRun: Bool = true

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        RecordRequest.shared.ask()
        return .result()
    }
}

/// Sätze für Siri; die anderen Sprachen stehen in Resources/<sprache>.lproj/AppShortcuts.strings.
struct WortlautShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartRecordingIntent(),
            phrases: [
                "Aufnahme mit \(.applicationName) starten",
                "Gespräch mit \(.applicationName) aufnehmen",
                "Mit \(.applicationName) aufnehmen"
            ],
            shortTitle: "intent.record.title",
            systemImageName: "mic.fill"
        )
    }
}

/// Zwei Blätter gleichzeitig zeigt iOS nicht: Was von außen kommt (Kurzbefehl, geteilte Datei), wartet, bis die Seite frei ist.
@MainActor
enum FreeScreen {
    static var isFree: Bool {
        guard UIApplication.shared.applicationState == .active else { return false }
        let windows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
        return !windows.isEmpty && windows.allSatisfy { $0.rootViewController?.presentedViewController == nil }
    }

    /// `false`: Das Warten wurde abgebrochen.
    static func wait() async -> Bool {
        while !isFree {
            try? await Task.sleep(for: .milliseconds(300))
            if Task.isCancelled { return false }
        }
        return !Task.isCancelled
    }
}
