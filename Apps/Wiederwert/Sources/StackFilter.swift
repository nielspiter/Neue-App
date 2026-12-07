import Foundation

/// Paket WW-0036, nur mit `NewSurface.isOn`: Über der Stapel-Liste wählbare Filter nach Stand, wie „Meine Anzeigen“
/// bei den Plattformen. Rein rechnend (ohne Oberfläche), damit ein Test Zahlen und Auswahl mit 500 Teilen prüfen kann.
///
/// Die Zahlen kommen aus dem vorhandenen `StackDigest` (keine eigene Zählung). „Übergeben“ zeigt alle übergebenen Teile,
/// also auch die, bei denen bei der Plattform noch eine Angabe fehlt (eigener Abschnitt in der Liste); darum ist seine Zahl
/// `count(.ready) + atPlatform`, genau die Teile, die nach dem Antippen in der Liste stehen.
enum StackFilter: Int, CaseIterable, Identifiable, Hashable {
    case all
    case toCheck
    case ready
    case online
    case sold

    var id: Int { rawValue }

    /// Stand, auf den der Filter einschränkt; `nil` = alle.
    var status: StackStatus? {
        switch self {
        case .all: return nil
        case .toCheck: return .toCheck
        case .ready: return .ready
        case .online: return .online
        case .sold: return .sold
        }
    }

    /// Kurzer, sichtbarer Name des Filters.
    var label: String { T("stack.filter.\(self)") }

    /// VoiceOver: Name und Zahl, z. B. „Online, 3 Teile“.
    func accessibilityLabel(count: Int) -> String {
        count == 1 ? T("stack.filter.a11y.one", label) : T("stack.filter.a11y.many", label, count)
    }

    /// Zahl der Teile in diesem Filter, aus dem Überblick des Stapels.
    func count(in digest: StackDigest) -> Int {
        switch self {
        case .all: return digest.rows.count
        case .ready: return digest.count(.ready) + digest.atPlatform
        case .toCheck, .online, .sold: return digest.count(status ?? .toCheck)
        }
    }

    /// Alle Zahlen auf einmal (einmal je Neuzeichnen gelesen).
    static func counts(in digest: StackDigest) -> [StackFilter: Int] {
        Dictionary(uniqueKeysWithValues: allCases.map { ($0, $0.count(in: digest)) })
    }

    /// WW-0079 (Niels' Video 7.12., 00:52): Die Zahlen im Kopf des Stapels sind selbst die Filter; die zweite Reihe Reiter
    /// darunter entfällt. „Alle“ hat keine eigene Zahl: dieselbe Zahl noch einmal antippen zeigt wieder alles.
    static let heroFilters: [StackFilter] = [.toCheck, .ready, .online, .sold]

    /// Antippen einer Zahl: wählt diesen Stand; ist er schon gewählt, wieder alle.
    func tapped(current: StackFilter) -> StackFilter { current == self ? .all : self }

    /// Nur die Abschnitte dieses Stands; Reihenfolge und Inhalt bleiben, wie `StackDigest.sections` sie liefert.
    func apply(_ sections: [StackSection]) -> [StackSection] {
        guard let status else { return sections }
        return sections.filter { $0.status == status }
    }
}
