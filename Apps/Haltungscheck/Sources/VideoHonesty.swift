import Foundation

/// Ehrliche Aussagen zur Video-Prüfung (Messlatte A12, Nr. 37; Freigabe-Befund 16.12.2026).
///
/// Das Video liefert nur Winkel-Schätzungen aus 2D-Bildern in einem Blickwinkel. Einen runden Rücken oder
/// einknickende Knie sieht es nicht. Deshalb gilt für Video-Ergebnisse:
/// - nie „sicher gesehen“, sondern immer „geschätzt“,
/// - nie eine grüne Entwarnung („Keine offenen Fehler“, „Behoben“ mit grünem Haken),
/// - der Satz zur Grenze der Video-Prüfung steht immer im Bericht.
/// Reine Regeln ohne Ansichten, damit Tests sie prüfen können.
enum VideoHonesty {
    /// Quelle einer Aufnahme aus dem Video (`TechniqueCheck.source`).
    static let videoSource = "video"

    /// Sicherheits-Stufe, mit der Video-Ergebnisse gespeichert werden (statt "high"). Zählt nicht als „sicher gesehen“.
    static let estimateConfidence = "estimate"

    /// Was die Fehlerbilder-Seite zeigt, wenn gerade keine offenen Fehler da sind.
    enum OpenState: Equatable {
        /// Es gibt offene Fehler: die Liste zeigen.
        case hasOpenFaults
        /// Nur Foto-Auswertungen, keine offenen Fehler (gibt es erst ab 1.1 mit der Foto-Prüfung).
        case photoNothingOpen
        /// Mindestens ein jüngstes Ergebnis stammt aus dem Video (oder es gibt keins): neutraler Satz, keine Entwarnung.
        case videoNoDeviation
    }

    /// `latestSources`: Quelle der jüngsten Aufnahme je gezeigter Übung.
    static func openState(openCount: Int, latestSources: [String]) -> OpenState {
        if openCount > 0 { return .hasOpenFaults }
        if latestSources.isEmpty || latestSources.contains(videoSource) { return .videoNoDeviation }
        return .photoNothingOpen
    }

    /// Ob die Seite eine grüne Entwarnung zeigen darf.
    static func showsAllClear(_ state: OpenState) -> Bool { state == .photoNothingOpen }

    /// Ob ein nicht mehr gesehener Fehler als „Behoben“ (grüner Haken) erscheinen darf. Aus dem Video nie.
    static func mayShowAsFixed(source: String) -> Bool { source != videoSource }

    /// Sätze in der Kopf-Karte des Video-Berichts, in dieser Reihenfolge. Die Kopf-Karte steht ganz oben, vor dem Bild,
    /// damit Vorbehalt und Grenze ohne Scrollen über dem festen Knopf „Im Verlauf speichern“ stehen
    /// (Freigabe-Befund A12, vierte Runde, Foto `4h`). Ohne Abweichung zuerst der Satz „… keine Bestätigung sauberer Technik“.
    static func reportHeadNoteKeys(hasFindings: Bool) -> [String] {
        hasFindings ? ["video.limits", "video.head.d"] : ["video.noDeviation", "video.limits", "video.head.d"]
    }

    /// Neue Gestaltung: was immer offen steht, über „Bei Schmerzen sofort aufhören.“ (`video.pain`). Die Grenze der Prüfung in einer
    /// kurzen Zeile; ohne Abweichung davor der Satz, dass das keine Bestätigung ist.
    static func openNoteKeys(hasFindings: Bool) -> [String] {
        hasFindings ? ["video.limits.short"] : ["video.noDeviation", "video.limits.short"]
    }

    /// Neue Gestaltung: der volle Wortlaut hinter „Mehr“.
    static let moreNoteKeys = ["video.limits", "video.head.d", "disclaimer"]

    /// Wie sicher ein Fehlerbild angezeigt wird.
    enum Certainty: Equatable {
        case sure
        case check
        case estimate
    }

    /// Video-Ergebnisse sind immer Schätzungen, auch ältere, die noch mit "high" gespeichert sind.
    static func certainty(confidence: String, fromVideo: Bool) -> Certainty {
        if fromVideo || confidence == estimateConfidence { return .estimate }
        return confidence == "high" ? .sure : .check
    }
}
