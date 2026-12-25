import SwiftUI
import PhotoCore

/// GP-0245 (SOLL.md „Hauptaufgabe mit Tippern“, G-23 „höchstens drei Aktionen“; Auftrag Koordinator 8.12.): In Stufe 2
/// öffnet die Mitte der Menüleiste direkt die Kamera, wenn eine Foto-Schätzung möglich ist. Die übrigen Wege aus dem
/// Plus-Blatt (E13: Strichcode, Suchen, Gemerkte) stehen dort neben dem Auslöser und hinter „Mehr“ (Kern
/// `ScanFlowConfig.alternateEntries`, PR 488). Foto: Mitte, Auslöser, „Eintragen“ auf der Karte = 3 Tipper (gemessen 9.12., UI-Test GP-0263/GP-0267;
/// Karte mit Werten GP-0266); der Strichcode bleibt bei
/// 2 (Mitte, Weg), seit GP-0376 auch Suchen; Gemerkte brauchen einen mehr („Mehr“). Ohne Test/Premium oder an der Tagesgrenze öffnet die Mitte wie bisher das Plus-Blatt, damit die freien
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

    /// Name im Kamerabild: „Strichcode“ steht kurz neben dem Auslöser, die übrigen heißen wie im Plus-Blatt.
    static func title(_ choice: NewEntryChoice) -> String {
        choice == .barcode ? T("gp375.camera.barcode") : T(Stage2Wording.key(choice.titleKey, on: true))
    }

    /// GP-0376: „Lebensmittel suchen“ steht ausgeschrieben unter dem Auslöser (Kern `ScanFlowConfig.alternateEntry`) und ist ohne
    /// Kamera der Hauptknopf. `nil`, wenn Suchen gerade nicht angeboten wird.
    static func searchEntry(visible: [NewEntryChoice], pick: @escaping (NewEntryChoice) -> Void) -> AlternateEntry? {
        guard rowChoices(visible: visible).contains(.search) else { return nil }
        return AlternateEntry(title: T("gp376.camera.search")) { pick(.search) }
    }

    /// Knöpfe für den Kern; `pick` schließt den Foto-Ablauf und merkt den Weg (die App öffnet ihn nach dem Schließen).
    /// GP-0375: Der erste Weg (Strichcode) steht mit Zeichen und Wort neben dem Auslöser, Gemerkte hinter „Mehr“ oben im
    /// Sucher; Suchen hat seine eigene Zeile (`searchEntry`). Beides passt in jeder Schriftgröße; die frühere Ausnahme für die Bedienungshilfen-Größen entfällt.
    static func entries(visible: [NewEntryChoice], pick: @escaping (NewEntryChoice) -> Void) -> [AlternateEntry] {
        rowChoices(visible: visible).filter { $0 != .search }.map { choice in
            AlternateEntry(title: title(choice), systemImage: choice.systemImage) {
                pick(choice)
            }
        }
    }
}
