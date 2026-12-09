import SwiftUI
import PhotoCore

/// GP-0245 (SOLL.md „Hauptaufgabe mit Tippern“, G-23 „höchstens drei Aktionen“; Auftrag Koordinator 8.12.): In Stufe 2
/// öffnet die Mitte der Menüleiste direkt die Kamera, wenn eine Foto-Schätzung möglich ist. Die übrigen Wege aus dem
/// Plus-Blatt (E13: Strichcode, Suchen, Gemerkte) stehen dort als Reihe unter dem Auslöser (Kern
/// `ScanFlowConfig.alternateEntries`, PR 488). Foto nach Code: Mitte, Auslöser, Eintragen = 3 Tipper (gemessen 9.12.: 4, weil das Ergebnis als Karte auf
/// „Heute“ landet, GP-0263/GP-0266); die anderen Wege bleiben bei
/// 2 (Mitte, Weg). Ohne Test/Premium oder an der Tagesgrenze öffnet die Mitte wie bisher das Plus-Blatt, damit die freien
/// Wege nie hinter einem Kaufhinweis liegen. Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`.
enum Z2MiddleCamera {
    enum MiddleAction: Equatable { case camera, sheet }

    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Was die Mitte öffnet: Kamera nur in Stufe 2 und nur, wenn eine Schätzung jetzt starten darf.
    static func middleAction(stage2: Bool, start: EstimateStart) -> MiddleAction {
        stage2 && start == .allowed ? .camera : .sheet
    }

    /// Wege der Reihe in der Kamera: die Kacheln des Plus-Blatts ohne „Foto“, in derselben Reihenfolge, nur sichtbare.
    static func rowChoices(visible: [NewEntryChoice]) -> [NewEntryChoice] {
        Z2PlusSheet.tiles(from: visible).filter { $0 != .photo }
    }

    /// GP-0258 (Bewertung 8.12. 19:45, Lücke 3; Freigabe Koordinator 8.12.): Ab den Bedienungshilfen-Größen zeigt die
    /// Kamera keine Reihe. Dort stehen die Knöpfe untereinander in voller Breite, zusammen mit dem langen Datenschutz-Satz
    /// unter dem Auslöser wird es sonst höher als der Bildschirm. Ohne neuen Text und ohne Kern-Änderung: Die Wege bleiben
    /// über das Plus-Blatt erreichbar (dann ein Tipp mehr, nur bei dieser Schrift). Bei normaler Schrift bleibt alles gleich.
    static func showsRow(typeSize: DynamicTypeSize) -> Bool { !Z2XxlLayout.stacked(for: typeSize) }

    /// Knöpfe für den Kern; `pick` schließt den Foto-Ablauf und merkt den Weg (die App öffnet ihn nach dem Schließen).
    /// Bei den Bedienungshilfen-Größen leer (`showsRow`).
    static func entries(visible: [NewEntryChoice], typeSize: DynamicTypeSize = .large,
                        pick: @escaping (NewEntryChoice) -> Void) -> [AlternateEntry] {
        guard showsRow(typeSize: typeSize) else { return [] }
        return rowChoices(visible: visible).map { choice in
            AlternateEntry(title: T(Stage2Wording.key(choice.titleKey, on: true)), systemImage: choice.systemImage) {
                pick(choice)
            }
        }
    }
}
