import UserNotifications

/// Erlaubnis für die Mitteilung „Aufnahme angehalten“.
enum AlertPermission {
    enum Status: Equatable { case allowed, open, denied }

    /// Leise Mitteilungen (nur in der Mitteilungszentrale) gelten als „offen“: Gefragt wurde noch nicht.
    static func status() async -> Status {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .authorized, .ephemeral: return .allowed
        case .notDetermined, .provisional: return .open
        case .denied: return .denied
        @unknown default: return .denied
        }
    }

    /// Schon vor der ersten Aufnahme: leise Mitteilungen ohne Rückfrage, damit auch beim ersten Gespräch eine Spur bleibt,
    /// wenn es angehalten wurde. Wer später ausdrücklich zustimmt, bekommt sie laut.
    static func allowQuietly() async {
        let center = UNUserNotificationCenter.current()
        guard await center.notificationSettings().authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .provisional])
    }
}
