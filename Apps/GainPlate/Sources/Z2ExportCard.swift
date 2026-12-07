import SwiftUI
import PhotoCore

/// GP-0094 (D264, Stufe 2): Karte auf der Export-Seite, die zeigt, was genau in der Datei steht, und dass sie auf dem
/// Gerät erstellt wird. Die Spaltennamen werden aus denselben Schlüsseln gebaut wie die Kopfzeilen im Export-Code
/// (`DiaryExport.daily`, `DiaryExport.make`, `FullExport.rows`); der Test `Z2Gp0094ExportCardTests` prüft die Liste
/// gegen die wirklich erzeugten Kopfzeilen. Keine neue Rechnung, nichts wird gespeichert oder gesendet.
enum Z2ExportCard {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus `SurfaceStyle.isStage2(defaults:)`, nie aus dem rohen Schlüssel.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Eine Gruppe zusammengehöriger Spalten mit kurzer Erklärung. `columns` leer = Spalten hängen von den Daten ab.
    struct Item: Equatable, Identifiable {
        let id: String
        let columns: [String]
        /// Überschrift der Zeile: die Spaltennamen, bei datenabhängigen Teilen der Name des Teils.
        let headline: String
        let noteKey: String
    }

    private static func item(_ id: String, _ columns: [String], _ noteKey: String) -> Item {
        Item(id: id, columns: columns, headline: columns.joined(separator: ", "), noteKey: noteKey)
    }

    // Spaltennamen genau wie im Export-Code.
    private static var protein: String { "\(T("macro.protein")) g" }   // Export.swift (Kopfzeilen)
    private static var carbs: String { "\(T("macro.carbs")) g" }
    private static var fat: String { "\(T("macro.fat")) g" }

    /// Ausführlich, alles: die Datei der Voreinstellung (`DiaryExport.make(meals:weights:)`).
    static var detailed: [Item] {
        [item("kind", [T("export.col.type"), T("export.col.date"), T("export.col.name")], "z2.export.n.kind"),
         item("kcal", ["kcal", T("export.col.low"), T("export.col.high")], "z2.export.n.kcal"),
         item("origin", [T("export.col.origin")], "z2.export.n.origin"),
         item("protein", [protein, T("export.col.proteinLow"), T("export.col.proteinHigh")], "z2.export.n.protein"),
         item("carbsFat", [carbs, fat], "z2.export.n.carbsFat"),
         item("kg", ["kg"], "z2.export.n.kg.detailed")]
    }

    /// Schnell: eine Zeile je Tag (`DiaryExport.daily`).
    static var quick: [Item] {
        [item("date", [T("export.col.date")], "z2.export.n.date"),
         item("kcal", ["kcal", T("export.col.low"), T("export.col.high")], "z2.export.n.kcal"),
         item("protein", [protein, T("export.col.proteinLow"), T("export.col.proteinHigh")], "z2.export.n.protein"),
         item("carbsFat", [carbs, fat], "z2.export.n.carbsFat"),
         item("meals", [T("export.col.meals")], "z2.export.n.meals"),
         item("kg", ["kg"], "z2.export.n.kg.quick")]
    }

    /// Komplette Tabelle: je Teil der Auswahl (`ExportPart`) die Spalten; die erste Spalte ist immer das Datum.
    static var full: [Item] {
        ExportPart.allCases.map { part in
            switch part {
            case .food:
                return item("food", ["kcal", protein, carbs, fat, T("export.col.meals")], "z2.export.n.full.food")
            case .weight:
                return item("weight", [T("p5.export.col.weight") + " kg", T("p5.export.col.trend") + " kg"], "z2.export.n.full.weight")
            case .expenditure:
                return item("expenditure", [T("p5.export.col.expLow") + " kcal", T("p5.export.col.expHigh") + " kcal"],
                            "z2.export.n.full.expenditure")
            case .targets:
                return item("targets", [T("p5.export.col.kcalTarget") + " kcal", T("p5.export.col.proteinTarget") + " g"],
                            "z2.export.n.full.targets")
            case .bodyFat:
                return item("bodyFat", [T("p5.export.col.bodyFat") + " %"], "z2.export.n.full.bodyFat")
            case .measures:
                return Item(id: "measures", columns: [], headline: part.title, noteKey: "z2.export.n.full.measures")
            case .nutrients:
                return Item(id: "nutrients", columns: [], headline: part.title, noteKey: "z2.export.n.full.nutrients")
            }
        }
    }
}

/// Die Karte. Wächst mit der Schrift (Text bricht um), reiner Text ohne Tippflächen; jede Gruppe ist für VoiceOver
/// ein Element mit Spalten und Erklärung.
struct Z2ExportCardView: View {
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Text(T("z2.export.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("z2.export.device"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                Text(T("z2.export.share"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                if Z2Units.exportNoteShown() {
                    Text(T("gp111.units.export"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            block(titleKey: "z2.export.detailed.title", items: Z2ExportCard.detailed)
            block(titleKey: "z2.export.quick.title", items: Z2ExportCard.quick)
            block(titleKey: "z2.export.full.title", items: Z2ExportCard.full)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func block(titleKey: String, items: [Z2ExportCard.Item]) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T(titleKey))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ForEach(items) { entry in
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.headline)
                        .font(.footnote.weight(.medium))
                        .foregroundColor(style.primaryText.color)
                    Text(T(entry.noteKey))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
