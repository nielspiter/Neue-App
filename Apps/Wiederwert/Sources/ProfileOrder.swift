import Foundation
import PhotoCore

/// WW-0248 (Soll-Video E2, Koordination 10.12. 07:32): Reihenfolge der Blöcke im Profil, zur Wahl in der Vorschau.
/// Das Video legt nur fest, dass die Börsen zuerst kommen (05:03) – das gilt schon heute (App-Block zuerst). Über die
/// übrigen Blöcke sagt es nichts Eindeutiges (05:16 meint die Reihenfolge der Börsen selbst), darum zwei Vorschläge; der
/// Inhaber wählt. Ab Werk (leer) bleibt das Profil genau wie heute. Datenschutz und Rechtliches bleiben in jeder Fassung
/// eigene, sichtbare Blöcke (nie unter „Weiteres“); Kern-Inhalte sind ohnehin nicht abwählbar (`CoreSettingsLayout`).
enum ProfileOrder: String, CaseIterable, Identifiable {
    /// Täglich Gebrauchtes zuerst: Börsen und Einstellungen, Datenschutz, Hilfe; Abo und Rechtliches am Ende.
    case dailyFirst
    /// Abo direkt nach den Börsen (Video 06:27 „was gut wäre, wäre Pro“); Rechtliches gleich unter Datenschutz als eine Gruppe.
    case aboAfterBoersen

    static let defaultsKey = "profileOrder"

    var id: String { rawValue }
    var titleKey: String { "labs.profileOrder.\(rawValue)" }

    /// Gewählte Fassung; `nil` = ab Werk (heutiges Profil).
    static func current(defaults: UserDefaults = .standard) -> ProfileOrder? {
        defaults.string(forKey: defaultsKey).flatMap(ProfileOrder.init(rawValue:))
    }

    var layout: CoreSettingsLayout {
        switch self {
        case .dailyFirst:
            return CoreSettingsLayout(order: [.app, .privacy, .help, .subscription, .legal])
        case .aboAfterBoersen:
            return CoreSettingsLayout(order: [.app, .subscription, .privacy, .legal, .help],
                                      titles: [.privacy: T("profile.group.privacyLegal"), .legal: ""])
        }
    }
}
