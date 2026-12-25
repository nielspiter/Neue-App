import Foundation
import PhotoCore
#if canImport(AlarmKit)
import AlarmKit
import AppIntents
import SwiftUI
#endif

/// Zugang zum System-Wecker (AlarmKit, ab iOS 26) für den Rest der App. Auf älteren iPhones liefert alles „gibt es nicht“.
/// Der System-Wecker klingelt auch, wenn Tintono beendet wurde, das iPhone stumm ist oder ein Fokus läuft.
enum SystemWake {
    /// Eine Minute nach der Weckzeit: Wer über die App aufsteht, hört ihn nie; der sanfte Anstieg wird nicht abgeschnitten.
    static let delay: TimeInterval = 60

    enum Permission { case unsupported, open, allowed, denied }

    static var isSupported: Bool {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) { return true }
        #endif
        return false
    }

    static func time(for alarm: Date) -> Date? { isSupported ? alarm.addingTimeInterval(delay) : nil }

    static var permission: Permission {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            switch AlarmManager.shared.authorizationState {
            case .authorized: return .allowed
            case .denied: return .denied
            default: return .open
            }
        }
        #endif
        return .unsupported
    }

    static func requestPermission() async -> Bool {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            return (try? await AlarmManager.shared.requestAuthorization()) == .authorized
        }
        #endif
        return false
    }

    /// Stellt den System-Wecker und liefert die Zeit, zu der er wirklich gestellt ist; `nil` = nicht gestellt.
    static func schedule(at alarm: Date, test: Bool = false) async -> Date? {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            let date = test ? alarm : alarm.addingTimeInterval(delay)
            return await SystemAlarm.schedule(at: date, test: test) ? date : nil
        }
        #endif
        return nil
    }

    static func cancel() {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) { SystemAlarm.cancel() }
        #endif
    }
}

#if canImport(AlarmKit)
/// Keine Zusatzdaten nötig; AlarmKit verlangt trotzdem einen Typ.
@available(iOS 26.0, *)
struct TintonoAlarmData: AlarmMetadata {}

@available(iOS 26.0, *)
enum SystemAlarm {
    private static let idKey = "nacht.alarm.systemID"

    static func schedule(at date: Date, test: Bool) async -> Bool {
        let manager = AlarmManager.shared
        guard (try? await manager.requestAuthorization()) == .authorized else { return false }
        if !test { cancel() }
        let stop = AlarmButton(text: LocalizedStringResource(stringLiteral: T("night.stop")),
                               textColor: .white, systemImageName: "sun.max")
        let snooze = AlarmButton(text: LocalizedStringResource(stringLiteral: T("profile.snooze")),
                                 textColor: .white, systemImageName: "zzz")
        let title = LocalizedStringResource(stringLiteral: T(test ? "facts.test.title" : "alarm.backup.title"))
        let alert = test
            ? AlarmPresentation.Alert(title: title, stopButton: stop)
            : AlarmPresentation.Alert(title: title, stopButton: stop, secondaryButton: snooze, secondaryButtonBehavior: .custom)
        let attributes = AlarmAttributes<TintonoAlarmData>(presentation: AlarmPresentation(alert: alert),
                                                           tintColor: Color(red: 0.96, green: 0.62, blue: 0.11))
        let id = UUID()
        // Bewusst der Standardton des Systems: Er ist laut und kann nicht an einer fehlenden Datei scheitern.
        let configuration = test
            ? AlarmManager.AlarmConfiguration<TintonoAlarmData>(schedule: .fixed(date), attributes: attributes)
            : AlarmManager.AlarmConfiguration<TintonoAlarmData>(schedule: .fixed(date), attributes: attributes,
                                                                stopIntent: WakeUpIntent(alarmID: id.uuidString),
                                                                secondaryIntent: SnoozeIntent(alarmID: id.uuidString))
        do {
            _ = try await manager.schedule(id: id, configuration: configuration)
            if !test { UserDefaults.standard.set(id.uuidString, forKey: idKey) }
            return true
        } catch {
            return false
        }
    }

    static func cancel() {
        guard let text = UserDefaults.standard.string(forKey: idKey), let id = UUID(uuidString: text) else { return }
        // Klingelt er gerade, beendet ihn nur `stop`; sonst löscht ihn `cancel`.
        try? AlarmManager.shared.stop(id: id)
        try? AlarmManager.shared.cancel(id: id)
        UserDefaults.standard.removeObject(forKey: idKey)
    }
}

/// „Aufstehen“ auf dem Sperrbildschirm: beendet auch den Ton der App und merkt sich die Aufstehzeit.
@available(iOS 26.0, *)
struct WakeUpIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Wake up"
    static var isDiscoverable: Bool = false

    @Parameter(title: "Alarm") var alarmID: String

    init() { alarmID = "" }
    init(alarmID: String) { self.alarmID = alarmID }

    func perform() async throws -> some IntentResult {
        await AlarmEngine.shared.systemStop()
        return .result()
    }
}

/// „Schlummern“ auf dem Sperrbildschirm: stellt Ton und Sicherung neu.
@available(iOS 26.0, *)
struct SnoozeIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Snooze"
    static var isDiscoverable: Bool = false

    @Parameter(title: "Alarm") var alarmID: String

    init() { alarmID = "" }
    init(alarmID: String) { self.alarmID = alarmID }

    func perform() async throws -> some IntentResult {
        await AlarmEngine.shared.systemSnooze()
        // Erst fertig, wenn der neue Ersatzwecker steht: Danach darf iOS die App wieder schlafen legen.
        await AlarmEngine.shared.planningDone()
        return .result()
    }
}
#endif
