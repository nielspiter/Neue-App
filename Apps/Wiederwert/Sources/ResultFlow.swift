import Foundation
import CoreGraphics
import SwiftData
import PhotoCore

// Reine Regeln rund um das Ablegen eines Ergebnisses (Leitfaden Fragen 5, 8, 10 und 23). Ohne Oberfläche, damit sie
// testbar sind. Alles hier bleibt auf dem iPhone und nur im Arbeitsspeicher.

/// Das Teil im Stapel anlegen (Leitfaden Frage 6: Doppeltipp erzeugt genau ein Teil). Aus `ItemResultView.saveOnly`
/// herausgezogen, damit ein Test es mit einem Speicher nur im Arbeitsspeicher zweimal aufrufen kann; das Verhalten ist gleich.
enum ResultSave {
    /// Gibt es schon ein Teil zu diesem Ergebnis (`existing`), wird nichts angelegt und dieses zurückgegeben.
    /// Aus einer unbrauchbaren Auswertung wird kein Teil (`nil`). Sonst wird genau ein Teil eingefügt und gesichert.
    @MainActor
    static func store(existing: ClosetItem?, analysis: ResaleAnalysis, photo: Data?, strategy: PriceStrategy,
                      studioPhoto: Data?, useStudio: Bool, confirmed: Set<String>, scanPhotos: [Data] = [],
                      in context: ModelContext) -> ClosetItem? {
        if let existing { return existing }
        // W-14: Aus einer unbrauchbaren Auswertung wird kein Teil im Stapel.
        guard Selling.mayStore(analysis) else { return nil }
        let item = ClosetItem(analysis: analysis, photo: photo, strategy: strategy)
        item.studioPhoto = studioPhoto
        item.useStudioPhoto = useStudio && studioPhoto != nil
        // Einzeln bestätigte Angaben (z. B. das Material) am Teil merken: Nur damit stehen sie später im Namen.
        item.confirmedFacts = confirmed
        // WW-0077: alle Aufnahme-Fotos am Teil (nur neue Oberfläche, der Aufrufer gibt sonst eine leere Liste).
        item.scanPhotos = scanPhotos
        context.insert(item)
        try? context.save()
        return item
    }
}

/// „Rückgängig“ an der Bestätigung „Im Stapel abgelegt“ (Leitfaden Frage 5).
enum ResultUndo {
    /// Rückgängig gibt es, solange das Teil nur abgelegt ist. Hat der Verkäufer es als online bestätigt oder einen
    /// Verkauf eingetragen, wird nichts mehr still entfernt; dann bleibt „Teil löschen“ mit Rückfrage.
    static func allowed(stage: SaleStage) -> Bool { stage < .listed }
}

/// Stand der Ergebnis-Ansicht vor dem Ablegen: Den stellt „Rückgängig“ wieder her.
struct HandoverSnapshot: Equatable {
    var decision: PriceDecision?
    var confirmed: Set<String>
}

/// „Noch einmal so ein Teil“ (Leitfaden Frage 10): Plattform, Versand und Verkaufstempo eines gespeicherten Teils
/// gelten als Vorbelegung für das nächste Foto. Die Auswertung selbst bleibt unberührt: Art, Zustand und Preis kommen
/// wie immer aus dem neuen Foto, und es wird nichts zusätzlich übertragen.
struct RepeatTemplate: Equatable {
    /// Name des Vorbilds, nur für die Zeile „Übernommen von …“.
    var title: String
    var platform: ListingPlatform
    var shipping: ShippingSelection
    var strategy: PriceStrategy

    /// Vorlage aus den gespeicherten Angaben eines Teils. Unbekannte Plattform-Kennungen fallen auf Vinted zurück.
    static func make(title: String, marketplace: String, shipping: ShippingSelection, strategy: PriceStrategy) -> RepeatTemplate {
        RepeatTemplate(title: title, platform: ListingPlatform(rawValue: marketplace) ?? .vinted, shipping: shipping, strategy: strategy)
    }

    /// Versand für das neue Ergebnis: die Vorlage nur, solange der Verkäufer dort noch nichts gewählt hat.
    func shipping(current: ShippingSelection) -> ShippingSelection {
        current == ShippingSelection() ? shipping : current
    }

    /// Zeile im Ergebnis, die sagt, was übernommen wurde.
    var note: String {
        shipping.size == .unset
            ? T("repeat.applied.noParcel", title, platform.name)
            : T("repeat.applied", title, platform.name, shipping.size.title)
    }
}

/// Die gerade gewählte Vorlage. Gilt für die Fotos einer Runde und endet, wenn die Kamera geschlossen wird.
enum RepeatStore {
    static var pending: RepeatTemplate?
}

/// Ein beim Verlassen der App gesichertes Ergebnis (Leitfaden Frage 8) gehört zu einer Aufnahme. Wird dieselbe
/// Aufnahme danach mit geänderten Angaben neu bewertet, ersetzt das neue Ergebnis die Sicherung, statt ein zweites
/// Teil anzulegen.
enum ResultDrafts {
    private static var last: (capture: UUID, item: UUID)?

    static func noteAutoSaved(capture: UUID?, item: UUID) {
        guard let capture else { return }
        last = (capture: capture, item: item)
    }

    /// Kennung des gesicherten Teils dieser Aufnahme, falls es eines gibt.
    static func autoSavedItem(for capture: UUID?) -> UUID? {
        guard let capture, let last, last.capture == capture else { return nil }
        return last.item
    }

    /// Das Teil ist inzwischen bewusst abgelegt oder entfernt: Es ist keine bloße Sicherung mehr.
    static func forget(item: UUID) {
        if last?.item == item { last = nil }
    }

    /// Eine Sicherung darf nur ersetzt werden, solange der Verkäufer an ihr noch nichts getan hat.
    static func replaceable(stage: SaleStage, listingReadyAt: Date?) -> Bool {
        stage == .valued && listingReadyAt == nil
    }
}

/// Signatur-Moment (Leitfaden Abschnitt 6, Frage 23): Beim Ablegen wandert das Foto des Teils als kleine Karte auf den
/// Stapel in der Bestätigung. Hier stehen nur Anfang und Ende der Bewegung; die Ansicht ist `StackDropMark`.
enum StackDrop {
    struct Pose: Equatable {
        var scale: CGFloat
        var offsetX: CGFloat
        var offsetY: CGFloat
        var opacity: Double
    }

    /// Breite des Fotos im Kopf des Ergebnisses und der Karte auf dem Stapel (gleicher Ausschnitt, `ItemPhoto.aspect`).
    static let photoWidth: CGFloat = 128
    static let markWidth: CGFloat = 44

    /// Endlage: Die Karte liegt auf dem Stapel.
    static let rest = Pose(scale: 1, offsetX: 0, offsetY: 0, opacity: 1)

    /// Ausgangslage. Mit „Bewegung reduzieren“ gibt es keinen Weg und keine Größenänderung, nur eine Überblendung.
    static func start(reduceMotion: Bool) -> Pose {
        reduceMotion
            ? Pose(scale: 1, offsetX: 0, offsetY: 0, opacity: 0)
            : Pose(scale: photoWidth / markWidth, offsetX: -16, offsetY: -200, opacity: 1)
    }
}

/// Ein Bildausschnitt für dasselbe Teil überall (Leitfaden Frage 19): Ergebnis, Liste, Fahrplan und Stapel-Karte
/// zeigen das Foto im selben Seitenverhältnis, mittig beschnitten.
enum ItemPhoto {
    /// Höhe geteilt durch Breite.
    static let aspect: CGFloat = 1.25
}
