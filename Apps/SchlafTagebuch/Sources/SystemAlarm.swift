#if canImport(AlarmKit)
import AlarmKit
import SwiftUI

/// Keine Zusatzdaten nötig; AlarmKit verlangt trotzdem einen Typ.
@available(iOS 26.0, *)
struct TintonoAlarmData: AlarmMetadata {}

/// Sicherung über den System-Wecker (AlarmKit, ab iOS 26): klingelt auch, wenn Tintono beendet wurde oder das iPhone
/// stumm ist. Er wird eine Minute nach der Weckzeit gestellt; wer vorher über die App aufsteht oder schlummert,
/// löscht ihn wieder (AlarmEngine.stop/snooze). Der sanfte Anstieg bleibt Sache der offenen App.
@available(iOS 26.0, *)
enum SystemAlarm {
    private static let idKey = "nacht.alarm.systemID"

    static func schedule(at date: Date) async {
        // Bei automatischen Bildschirmfotos keine Systemabfrage.
        if UserDefaults.standard.bool(forKey: "seedDemo") { return }
        let manager = AlarmManager.shared
        var state = manager.authorizationState
        if state == .notDetermined {
            state = (try? await manager.requestAuthorization()) ?? .denied
        }
        guard state == .authorized else { return }
        cancel()
        let stop = AlarmButton(text: LocalizedStringResource(stringLiteral: T("night.stop")),
                               textColor: .white, systemImageName: "sun.max")
        let alert = AlarmPresentation.Alert(title: LocalizedStringResource(stringLiteral: T("alarm.backup.title")),
                                            stopButton: stop)
        let attributes = AlarmAttributes<TintonoAlarmData>(presentation: AlarmPresentation(alert: alert),
                                                           tintColor: Color(red: 0.87, green: 0.57, blue: 0.15))
        let configuration = AlarmManager.AlarmConfiguration<TintonoAlarmData>(schedule: .fixed(date), attributes: attributes)
        let id = UUID()
        do {
            _ = try await manager.schedule(id: id, configuration: configuration)
            UserDefaults.standard.set(id.uuidString, forKey: idKey)
        } catch {
            // Ohne System-Wecker bleiben Ton der offenen App und Mitteilungen als Sicherung.
        }
    }

    static func cancel() {
        guard let text = UserDefaults.standard.string(forKey: idKey), let id = UUID(uuidString: text) else { return }
        try? AlarmManager.shared.cancel(id: id)
        UserDefaults.standard.removeObject(forKey: idKey)
    }
}
#endif
