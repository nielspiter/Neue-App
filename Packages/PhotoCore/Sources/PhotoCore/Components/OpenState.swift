import SwiftUI

/// Wie fest ein Ergebnis steht (Messlatte Nr. 37: ein offener Zustand bleibt überall offen).
/// Die App speichert diesen Zustand einmal am Eintrag; jede Ansicht (Ergebnis, Verlauf, Zusammenfassung,
/// Teilen, PDF, Statistik, Ziel) liest ihn von dort und zeigt ihn gleich an.
public enum ResultState: String, Codable, CaseIterable, Sendable {
    /// Von der KI geschätzt oder unsicher, vom Nutzer noch nicht bestätigt.
    case open
    /// Vom Nutzer bestätigt oder selbst eingetragen.
    case confirmed
    /// Ließ sich nicht klären (z. B. Schrift unlesbar). Zählt nie als Ergebnis.
    case unclear

    /// Zustand direkt nach der Auswertung: Nur eine sichere Auswertung gilt ohne Bestätigung als fest.
    public static func afterAnalysis(_ confidence: Confidence?) -> ResultState {
        confidence == .high ? .confirmed : .open
    }

    /// `true`, wenn der Eintrag in Summen, Statistik und Zielen als feste Zahl mitzählen darf.
    public var countsAsCertain: Bool { self == .confirmed }

    public var label: String {
        switch self {
        case .open: return L("state.open")
        case .confirmed: return L("state.confirmed")
        case .unclear: return L("state.unclear")
        }
    }

    public var systemImage: String {
        switch self {
        case .open: return "questionmark.circle"
        case .confirmed: return "checkmark.circle.fill"
        case .unclear: return "exclamationmark.circle"
        }
    }
}

/// Zählung über mehrere Einträge mit einer einzigen Grundmenge, damit Zusammenfassung, Verlauf und Statistik
/// dieselben Zahlen nennen („5 Einträge, 3 bestätigt, 2 offen").
public struct ResultTally: Equatable, Sendable {
    public let total: Int
    public let confirmed: Int
    public let open: Int
    public let unclear: Int

    public init(_ states: [ResultState]) {
        total = states.count
        confirmed = states.filter { $0 == .confirmed }.count
        open = states.filter { $0 == .open }.count
        unclear = states.filter { $0 == .unclear }.count
    }

    /// `true`, wenn nichts mehr offen oder ungeklärt ist. Nur dann darf eine Summe ohne Zusatz stehen.
    public var isSettled: Bool { open == 0 && unclear == 0 }

    /// Ein Satz für jede Ansicht, immer mit derselben Grundmenge.
    public var text: String {
        if total == 0 { return L("state.tally.none") }
        if isSettled { return L("state.tally.settled", total) }
        return L("state.tally.mixed", total, confirmed, open + unclear)
    }

    /// Zusatz für eine Summe, in der noch Offenes steckt (z. B. hinter „1.240 kcal"). Leer, wenn alles feststeht.
    public var sumNote: String { isSettled ? "" : L("state.tally.sumNote", open + unclear) }
}

/// Kleines Zeichen für den Zustand, in jeder Ansicht gleich.
public struct ResultStateBadge: View {
    private let state: ResultState

    public init(_ state: ResultState) {
        self.state = state
    }

    public var body: some View {
        Label(state.label, systemImage: state.systemImage)
            .font(.caption.weight(.semibold))
            .foregroundStyle(state == .confirmed ? Color.green : Color.orange)
            .lineLimit(1)
            .accessibilityLabel(state.label)
    }
}
