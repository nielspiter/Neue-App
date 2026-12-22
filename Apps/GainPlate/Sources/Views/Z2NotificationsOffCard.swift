import SwiftUI
import UIKit

/// GP-0370 (P10): Ist eine Erinnerung eingeschaltet, sind die Mitteilungen aber in den iPhone-Einstellungen gesperrt, kommt
/// nichts an. Die Seite sah trotzdem aktiv aus. Diese Karte sagt es und führt direkt zu den Einstellungen.
enum Z2NotificationsOff {
    /// Nur zeigen, wenn jemand Erinnerungen will und iOS sie nicht zulässt; vor der ersten Antwort von iOS nichts behaupten.
    static func shows(anyReminderOn: Bool, authorized: Bool?) -> Bool { anyReminderOn && authorized == false }
}

struct Z2NotificationsOffSection: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        Section {
            Label(T("gp370.rem.off"), systemImage: "bell.slash")
                .fixedSize(horizontal: false, vertical: true)
            Button(T("gp370.rem.off.open")) {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            }
        }
    }
}
