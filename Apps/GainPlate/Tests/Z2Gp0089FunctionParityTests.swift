import XCTest
import SwiftUI
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0089 (D259, zu D194): Funktions-Gleichstand als Test. Für jede Stufe-1-Aktion steht hier der Weg in Stufe 2:
/// die Ansicht, die sich öffnet (Typbezug, muss kompilieren), und eine Prüfung über die reinen Funktionen dahinter.
/// Stufe 2 wird nur über `SurfaceStyle.isStage2(defaults:)` abgefragt (D237); jede Prüfung stellt zuerst fest, dass die
/// Test-Einstellungen wirklich Stufe 2 bzw. Stufe 1 ergeben. Fehlt eine Aktion in der Tabelle oder liefert ihr Weg nicht,
/// was er soll, schlägt der Test fehl. Eine bekannte Lücke gehört in `missingInStage2` (dann schlägt der Test ebenfalls
/// fehl, bis sie geschlossen ist) – nie still weglassen.
@MainActor
final class Z2Gp0089FunctionParityTests: XCTestCase {

    /// Die Stufe-1-Aktionen laut D259, in dieser Reihenfolge (dazu D266: Kopieren auf einen anderen Tag).
    enum ParityAction: String, CaseIterable {
        /// D275: „Merken“ (Zu Gespeichert) im Eintrag-Detail. „Als Mahlzeit speichern“ gibt es in Stufe 1 dort nicht; nichts Neues gebaut.
        case saveToSaved
        case log, edit, delete, search, barcode, photo, weight, goals, export, help
        /// D266: „Auf anderen Tag kopieren“. „Gestern wiederholen“ gibt es in Stufe 1 nicht (nur „Heute wieder“); nichts Neues gebaut.
        case copyToDay
    }

    /// Test-Umgebung: neue Oberfläche an, einmal Stufe 1 und einmal Stufe 2, dazu ein Speicher im Arbeitsspeicher.
    struct Env {
        let stage1: UserDefaults
        let stage2: UserDefaults
        let context: ModelContext
    }

    /// Ein Eintrag der Tabelle: Aktion → Weg in Stufe 1 und Stufe 2.
    struct Route {
        let action: ParityAction
        /// Einstieg in Stufe 1 (zum Lesen).
        let stage1: String
        /// Weg in Stufe 2 (zum Lesen).
        let stage2: String
        /// Ansicht, die der Weg in Stufe 2 öffnet.
        let screen: any View.Type
        /// Prüft den Weg; zurück kommen die Abweichungen (leer = in Ordnung).
        let check: @MainActor (Env) throws -> [String]
    }

    /// Bekannte Lücken: Aktion → was fehlt. Muss leer sein; ein Eintrag hier lässt den Test bewusst fehlschlagen.
    static let missingInStage2: [ParityAction: String] = [:]

    private var containers: [ModelContainer] = []
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    // MARK: Tabelle

    var routes: [Route] {
        [
            Route(action: .saveToSaved,
                  stage1: "Eintrag-Detail → Lesezeichen oben rechts (Favorites.toggle)",
                  stage2: "Eintrag-Detail → Zeile „Merken“ wie Löschen (Z2EntrySaveSection), Rückgängig in der einen Leiste (Z2EntrySave)",
                  screen: Z2EntrySaveSection.self, check: Self.checkSaveToSaved),
            Route(action: .log,
                  stage1: "Mittelknopf → NewEntrySheet, sechs Wege (NewEntryChoice)",
                  stage2: "Mittelknopf → NewEntrySheet, dieselben sechs Wege mit Tätigkeitswörtern (Stage2Wording s2.np45.choice.*)",
                  screen: NewEntrySheet.self, check: Self.checkLog),
            Route(action: .edit,
                  stage1: "Eintrag auf Heute antippen → MealDetailView, Werte ändern",
                  stage2: "Eintrag antippen → MealDetailView; Ändern meldet „Werte geändert · Rückgängig“ in der einen Leiste (Z2EntryDetail.valuesChanged)",
                  screen: MealDetailView.self, check: Self.checkEdit),
            Route(action: .delete,
                  stage1: "Wischen oder Eintrag-Detail → MealUndo.delete, alte Rückgängig-Zeile",
                  stage2: "Wischen oder Eintrag-Detail → MealUndo.delete / Z2EntryDetail.delete, Rückgängig in der einen Leiste (UndoBar)",
                  screen: MealDetailView.self, check: Self.checkDelete),
            Route(action: .search,
                  stage1: "Eintragen → Suchen/Gespeichert → QuickAddView(.search) → NewSearchSheet, vier Reiter",
                  stage2: "gleich; Reiter „Gemerkt“, Herkunfts-Etikett (Z2SearchOrigin), Mengen-Blatt (Z2SearchAmount)",
                  screen: NewSearchSheet.self, check: Self.checkSearch),
            Route(action: .barcode,
                  stage1: "Eintragen → Strichcode → QuickAddView(.barcode) → NewBarcodeFlowView",
                  stage2: "gleich; „Je 100 g“ neben „Deine Menge“ (NewBarcodeLogic.showsCompareColumns)",
                  screen: NewBarcodeFlowView.self, check: Self.checkBarcode),
            Route(action: .photo,
                  stage1: "Kamera-Knopf/Eintragen → Foto → Kern-Kamera → MealResultView",
                  stage2: "gleich; Spanne unter der Zahl (Z2PhotoRange), Mengen-Blatt (Z2ItemAmounts)",
                  screen: MealResultView.self, check: Self.checkPhoto),
            Route(action: .weight,
                  stage1: "Eintragen → Gewicht → WeightEntrySheet",
                  stage2: "Eintragen → Gewicht → WeightEntrySheet mit großem Feld (Z2WeightEntry), Rückgängig in der einen Leiste",
                  screen: WeightEntrySheet.self, check: Self.checkWeight),
            Route(action: .goals,
                  stage1: "Profil → Zeile „Ziele“ → GoalEditorView / DailyTargetsView",
                  stage2: "Profil → Gruppe „Ziele“ → Zeile „Ziele“ → GoalEditorView / DailyTargetsView",
                  screen: GoalEditorView.self, check: Self.checkGoals),
            Route(action: .export,
                  stage1: "Profil → Zeile „Daten“ → Export (ExportOptions) und Sicherung",
                  stage2: "Profil → Gruppe „Daten“ (mit Datenkarte) → Zeile „Daten“ → Export (ExportOptions) und Sicherung",
                  screen: ExportOptions.self, check: Self.checkExport),
            Route(action: .help,
                  stage1: "Profil → Zeile „Hilfe“ → HelpCenterView",
                  stage2: "Profil → Gruppe „Hilfe“ → HelpCenterView mit Häufigen Fragen (HelpFAQ), dazu „Ringfarben erklärt“",
                  screen: HelpCenterView.self, check: Self.checkHelp),
            Route(action: .copyToDay,
                  stage1: "Eintrag lange drücken → Kopieren → unten „Einfügen“ → Tage wählen (DiaryPasteSheet)",
                  stage2: "Eintrag-Detail → „Auf anderen Tag kopieren“ (Z2CopyToDaySheet), Rückgängig in der einen Leiste (Z2EntryCopy)",
                  screen: Z2CopyToDaySheet.self, check: Self.checkCopyToDay)
        ]
    }

    // MARK: Umgebung

    private func makeEnv() throws -> Env {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return Env(stage1: defaults(stage2: false), stage2: defaults(stage2: true), context: made.mainContext)
    }

    /// Nur die Test-Einstellungen werden gesetzt; gelesen wird Stufe 2 ausschließlich über `SurfaceStyle.isStage2`.
    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0089-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    /// Gemeinsamer Vorbau jeder Prüfung: Stufe 2 ist wirklich an, Stufe 1 wirklich aus.
    private static func stageProblems(_ env: Env) -> [String] {
        var problems: [String] = []
        if !SurfaceStyle.isStage2(defaults: env.stage2) { problems.append("Stufe-2-Einstellungen ergeben nicht Stufe 2") }
        if SurfaceStyle.isStage2(defaults: env.stage1) { problems.append("Stufe-1-Einstellungen ergeben Stufe 2") }
        return problems
    }

    private static func makeMeal(_ ctx: ModelContext, at date: Date) throws -> Meal {
        let meal = Meal(date: date, name: "Hähnchen mit Reis", kcal: 600, protein: 40, carbs: 70, fat: 15)
        ctx.insert(meal)
        try ctx.save()
        return meal
    }

    // MARK: Prüfungen je Aktion

    static func checkLog(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let stage2 = SurfaceStyle.isStage2(defaults: env.stage2)
        if NewEntryChoice.visible(exerciseOffered: true, weightOffered: true) != NewEntryChoice.allCases {
            p.append("Eintragen: nicht alle sechs Wege sichtbar")
        }
        for choice in NewEntryChoice.allCases {
            if Stage2Wording.key(choice.titleKey, on: stage2) != "s2." + choice.titleKey {
                p.append("Eintragen: kein Stufe-2-Wort für \(choice.rawValue)")
            }
            if Stage2Wording.key(choice.titleKey, on: false) != choice.titleKey {
                p.append("Eintragen: Stufe-1-Wort für \(choice.rawValue) geändert")
            }
        }
        return p
    }

    static func checkEdit(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let meal = try makeMeal(env.context, at: Date(timeIntervalSince1970: 1_800_000_000))
        // Stufe 2: Ändern zeigt die eine Leiste, Rückgängig stellt den Wert wieder her.
        let bar = UndoBar()
        let before = MealSnapshot(meal)
        meal.kcal = 900
        Z2EntryDetail.valuesChanged(meal, before: before, defaults: env.stage2, bar: bar)
        if bar.pending?.kind != .changed { p.append("Ändern: keine Rückgängig-Leiste in Stufe 2") }
        bar.undo(in: env.context)
        if meal.kcal != 600 { p.append("Ändern: Rückgängig stellt den Wert nicht her") }
        // Stufe 1 bleibt: Ändern ohne Leiste, der Wert bleibt geändert.
        let bar1 = UndoBar()
        let before1 = MealSnapshot(meal)
        meal.kcal = 800
        Z2EntryDetail.valuesChanged(meal, before: before1, defaults: env.stage1, bar: bar1)
        if bar1.pending != nil { p.append("Ändern: Stufe 1 zeigt plötzlich die Stufe-2-Leiste") }
        if meal.kcal != 800 { p.append("Ändern: Stufe-1-Wert nicht übernommen") }
        return p
    }

    static func checkDelete(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let ctx = env.context
        // Stufe 2: Eintrag weg, Rückgängig in der einen Leiste bringt ihn zurück.
        let meal = try makeMeal(ctx, at: Date(timeIntervalSince1970: 1_800_000_000))
        let bar = UndoBar()
        let undo = MealUndo()
        Z2EntryDetail.delete(meal, in: ctx, defaults: env.stage2, bar: bar, undo: undo)
        if try ctx.fetch(FetchDescriptor<Meal>()).count != 0 { p.append("Löschen: Eintrag in Stufe 2 nicht gelöscht") }
        if bar.pending?.kind != .deleted { p.append("Löschen: keine Rückgängig-Leiste in Stufe 2") }
        bar.undo(in: ctx)
        if try ctx.fetch(FetchDescriptor<Meal>()).count != 1 { p.append("Löschen: Rückgängig bringt den Eintrag nicht zurück") }
        // Stufe 1 bleibt: Löschen über MealUndo mit der alten Rückgängig-Zeile, ohne Stufe-2-Leiste.
        let again = try ctx.fetch(FetchDescriptor<Meal>())
        let bar1 = UndoBar()
        let undo1 = MealUndo()
        undo1.delete(again, in: ctx, defaults: env.stage1, bar: bar1)
        if try ctx.fetch(FetchDescriptor<Meal>()).count != 0 { p.append("Löschen: Eintrag in Stufe 1 nicht gelöscht") }
        if undo1.pending?.kind != .deleted { p.append("Löschen: Stufe-1-Rückgängig fehlt") }
        if bar1.pending != nil { p.append("Löschen: Stufe 1 zeigt plötzlich die Stufe-2-Leiste") }
        return p
    }

    static func checkSearch(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let stage2 = SurfaceStyle.isStage2(defaults: env.stage2)
        if NewEntryChoice.search.quickAddStart != .search { p.append("Suchen: Weg öffnet nicht die Suche") }
        if NewEntryChoice.saved.quickAddStart != .search { p.append("Suchen: „Gemerkte wählen“ öffnet nicht die Suche") }
        if NewSearchTab.allCases != [.all, .dishes, .foods, .saved] { p.append("Suchen: Reiter fehlen") }
        if Stage2Wording.key(NewSearchTab.saved.titleKey, on: stage2) != "s2." + NewSearchTab.saved.titleKey {
            p.append("Suchen: Reiter „Gemerkt“ fehlt in Stufe 2")
        }
        if !Z2SearchOrigin.isShown(defaults: env.stage2) { p.append("Suchen: Herkunfts-Etikett in Stufe 2 aus") }
        if !Z2SearchAmount.isOn(defaults: env.stage2) { p.append("Suchen: Mengen-Blatt in Stufe 2 aus") }
        if Z2SearchAmount.amount(base: 100, step: .fits) != 100 { p.append("Suchen: „Passt“ ändert die Menge") }
        if Z2SearchOrigin.isShown(defaults: env.stage1) || Z2SearchAmount.isOn(defaults: env.stage1) {
            p.append("Suchen: Stufe-2-Zusatz in Stufe 1 sichtbar")
        }
        return p
    }

    static func checkBarcode(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        if NewEntryChoice.barcode.quickAddStart != .barcode { p.append("Strichcode: Weg öffnet nicht die Kamera") }
        let code = "4006381333931"
        if NewBarcodeLogic.step(code: code, ownBarcodes: [code]) != .ownFood(index: 0) {
            p.append("Strichcode: eigenes Lebensmittel wird nicht erkannt")
        }
        if NewBarcodeLogic.options(for: .unknown, cameraAvailable: true).isEmpty {
            p.append("Strichcode: kein nächster Schritt bei unbekanntem Code")
        }
        if !NewBarcodeLogic.showsCompareColumns(stage2: SurfaceStyle.isStage2(defaults: env.stage2), gate: GateState()) {
            p.append("Strichcode: „Je 100 g“ fehlt in Stufe 2")
        }
        if NewBarcodeLogic.showsCompareColumns(stage2: SurfaceStyle.isStage2(defaults: env.stage1), gate: GateState()) {
            p.append("Strichcode: Stufe 1 zeigt die Stufe-2-Spalten")
        }
        return p
    }

    static func checkPhoto(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        if NewEntryChoice.photo.action != .scan { p.append("Foto: Weg öffnet nicht die Kamera") }
        // GP-0197 (F4): Spanne ab Werk aus; die Regel selbst liefert in Stufe 2 weiter eine Zeile.
        if Z2PhotoRange.line(low: 520, high: 640, enabled: Z2PhotoRange.isOn(defaults: env.stage2, shown: true)) == nil {
            p.append("Foto: Spanne-Regel liefert in Stufe 2 nichts")
        }
        if Z2PhotoRange.line(low: 520, high: 640, enabled: Z2PhotoRange.isOn(defaults: env.stage2)) != nil {
            p.append("Foto: Spanne trotz GP-0197 sichtbar")
        }
        if Z2PhotoRange.line(low: 520, high: 640, enabled: Z2PhotoRange.isOn(defaults: env.stage1)) != nil {
            p.append("Foto: Stufe 1 zeigt die Stufe-2-Spanne")
        }
        if !Z2ItemAmounts.isStage2(defaults: env.stage2) { p.append("Foto: Mengen-Blatt in Stufe 2 aus") }
        return p
    }

    static func checkWeight(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let ctx = env.context
        if NewEntryChoice.weight.action != .weight { p.append("Gewicht: Weg öffnet nicht das Gewicht-Blatt") }
        if !NewEntryChoice.visible(exerciseOffered: true, weightOffered: true).contains(.weight) {
            p.append("Gewicht: Weg nicht sichtbar")
        }
        if !Z2WeightEntry.isOn(defaults: env.stage2) { p.append("Gewicht: großes Feld in Stufe 2 aus") }
        let bar = UndoBar()
        Z2WeightEntry.saveNew(date: Date(timeIntervalSince1970: 1_800_000_000), kg: 72.4, in: ctx, defaults: env.stage2, bar: bar)
        if try ctx.fetch(FetchDescriptor<WeightEntry>()).count != 1 { p.append("Gewicht: Stufe 2 speichert nicht") }
        if bar.pending?.kind != .added { p.append("Gewicht: kein Rückgängig in Stufe 2") }
        // Stufe 1 bleibt: speichern ohne Stufe-2-Leiste.
        let bar1 = UndoBar()
        Z2WeightEntry.saveNew(date: Date(timeIntervalSince1970: 1_800_086_400), kg: 72.6, in: ctx, defaults: env.stage1, bar: bar1)
        if try ctx.fetch(FetchDescriptor<WeightEntry>()).count != 2 { p.append("Gewicht: Stufe 1 speichert nicht") }
        if bar1.pending != nil { p.append("Gewicht: Stufe 1 zeigt plötzlich die Stufe-2-Leiste") }
        return p
    }

    /// Profil in Stufe 2: Zeile in ihrer Gruppe, mit derselben Seite wie in Stufe 1.
    private static func profileProblems(_ row: NewProfileRows.Row, group: NewProfileRows.Group,
                                        destination: NewProfileRows.Destination, name: String) -> [String] {
        var p: [String] = []
        let rows = NewProfileRows.rows(gate: GateState())
        if !rows.contains(row) { p.append("\(name): Zeile fehlt im Profil (Stufe 1)") }
        let grouped = NewProfileRows.grouped(rows, protection: false)
        let members: [NewProfileRows.Row] = grouped.first(where: { $0.group == group })?.rows ?? []
        if !members.contains(row) {
            p.append("\(name): Zeile fehlt in der Stufe-2-Gruppe \(group.rawValue)")
        }
        if row.destination != destination { p.append("\(name): Zeile führt woanders hin") }
        return p
    }

    static func checkCopyToDay(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let ctx = env.context
        let cal = Calendar.current
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let meal = try makeMeal(ctx, at: now)
        if !Z2EntryCopy.isOffered(for: meal, defaults: env.stage2) { p.append("Kopieren: Knopf fehlt in Stufe 2") }
        if Z2EntryCopy.isOffered(for: meal, defaults: env.stage1) { p.append("Kopieren: Knopf erscheint in Stufe 1") }
        let past = cal.date(byAdding: .day, value: -2, to: cal.startOfDay(for: now)) ?? now
        let future = cal.date(byAdding: .day, value: 3, to: cal.startOfDay(for: now)) ?? now
        // Stufe 2: bis heute eine echte Mahlzeit, danach vorgeplant; Rückgängig in der einen Leiste nimmt beides weg.
        let bar = UndoBar()
        let out = Z2EntryCopy.copy(meal, onto: [past, future], in: ctx, defaults: env.stage2, bar: bar, now: now)
        if out.logged != 1 || out.planned != 1 { p.append("Kopieren: Ergebnis \(out.logged)/\(out.planned) statt 1/1") }
        if try ctx.fetch(FetchDescriptor<Meal>()).count != 2 { p.append("Kopieren: Original oder Kopie fehlt") }
        if try ctx.fetch(FetchDescriptor<PlannedMeal>()).count != 1 { p.append("Kopieren: Vorplanung fehlt") }
        if bar.pending?.kind != .added { p.append("Kopieren: keine Rückgängig-Leiste in Stufe 2") }
        bar.undo(in: ctx)
        if try ctx.fetch(FetchDescriptor<Meal>()).count != 1 { p.append("Kopieren: Rückgängig entfernt die Kopie nicht") }
        if try ctx.fetch(FetchDescriptor<PlannedMeal>()).count != 0 { p.append("Kopieren: Rückgängig entfernt die Vorplanung nicht") }
        if try ctx.fetch(FetchDescriptor<Meal>()).first?.id != meal.id { p.append("Kopieren: Original verändert") }
        // Stufe 1 bleibt: Kopie wird angelegt, aber keine Stufe-2-Leiste.
        let bar1 = UndoBar()
        Z2EntryCopy.copy(meal, onto: [past], in: ctx, defaults: env.stage1, bar: bar1, now: now)
        if bar1.pending != nil { p.append("Kopieren: Stufe 1 zeigt plötzlich die Stufe-2-Leiste") }
        return p
    }

    // D275 (GP-0105): eigener Block.
    static func checkSaveToSaved(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let ctx = env.context
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let meal = try makeMeal(ctx, at: now)
        if !Z2EntrySave.isOffered(for: meal, defaults: env.stage2) { p.append("Merken: Zeile fehlt in Stufe 2") }
        if Z2EntrySave.isOffered(for: meal, defaults: env.stage1) { p.append("Merken: Zeile erscheint in Stufe 1") }
        func favorites() throws -> [FavoriteMeal] { try ctx.fetch(FetchDescriptor<FavoriteMeal>()) }
        let bar = UndoBar()
        let saved = Z2EntrySave.toggle(meal, favorites: try favorites(), in: ctx, defaults: env.stage2, bar: bar, now: now)
        let countAfterSave = try favorites().count
        if !saved || countAfterSave != 1 { p.append("Merken: Mahlzeit nicht gemerkt") }
        if bar.pending?.kind != .added { p.append("Merken: keine Rückgängig-Leiste in Stufe 2") }
        bar.undo(in: ctx)
        let countAfterUndo = try favorites().count
        if countAfterUndo != 0 { p.append("Merken: Rückgängig nimmt das Merken nicht zurück") }
        _ = Z2EntrySave.toggle(meal, favorites: try favorites(), in: ctx, defaults: env.stage2, bar: UndoBar(), now: now)
        let bar2 = UndoBar()
        let again = Z2EntrySave.toggle(meal, favorites: try favorites(), in: ctx, defaults: env.stage2, bar: bar2, now: now)
        let countAfterRemove = try favorites().count
        if again || countAfterRemove != 0 { p.append("Merken: Herausnehmen klappt nicht") }
        if bar2.pending == nil { p.append("Merken: keine Leiste beim Herausnehmen") }
        bar2.undo(in: ctx)
        let back = try favorites()
        if back.count != 1 || back.first?.kcal != 600 || back.first?.protein != 40 { p.append("Merken: Rückgängig holt die Werte nicht zurück") }
        // Stufe 1: gleiche Rechnung, aber keine Stufe-2-Leiste.
        let bar1 = UndoBar()
        _ = Z2EntrySave.toggle(meal, favorites: try favorites(), in: ctx, defaults: env.stage1, bar: bar1, now: now)
        if bar1.pending != nil { p.append("Merken: Stufe 1 zeigt plötzlich die Stufe-2-Leiste") }
        return p
    }

    static func checkGoals(_ env: Env) throws -> [String] {
        stageProblems(env) + profileProblems(.goals, group: .goals, destination: .pages([.goalEditor, .dailyTargets]), name: "Ziele")
    }

    static func checkExport(_ env: Env) throws -> [String] {
        var p = stageProblems(env) + profileProblems(.data, group: .data, destination: .pages([.export, .backup]), name: "Export")
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let meals = [Meal(date: now, name: "Riegel", kcal: 200, protein: 10)]
        let weights = [WeightEntry(date: now, kg: 66.2)]
        for meal in meals { env.context.insert(meal) }
        for weight in weights { env.context.insert(weight) }
        if ExportPreview.make(meals: meals, weights: weights).areas != [.meals, .weights] {
            p.append("Export: Datei enthält nicht Mahlzeiten und Gewicht")
        }
        return p
    }

    static func checkHelp(_ env: Env) throws -> [String] {
        var p = stageProblems(env) + profileProblems(.help, group: .help, destination: .page(.helpCenter), name: "Hilfe")
        let protectedGate = GateState(protection: true)
        if NewProfileRows.grouped(NewProfileRows.rows(gate: protectedGate), protection: true).first?.group != .help {
            p.append("Hilfe: im Schutzfall nicht zuerst")
        }
        if HelpFAQ.items(plan: nil, defaults: env.stage2).isEmpty { p.append("Hilfe: Häufige Fragen fehlen in Stufe 2") }
        if !NewProfileRingsLink.isShown(defaults: env.stage2) { p.append("Hilfe: „Ringfarben erklärt“ fehlt in Stufe 2") }
        return p
    }

    // MARK: Tests

    /// Jede Aktion hat genau einen Eintrag in der Tabelle; keine Aktion fehlt, keine steht doppelt.
    func testEveryActionHasExactlyOneStage2Route() {
        let listed: [ParityAction] = routes.map(\.action)
        for action in ParityAction.allCases {
            let count = listed.filter { $0 == action }.count
            let known = Self.missingInStage2[action] != nil
            XCTAssertEqual(count + (known ? 1 : 0), 1, "\(action.rawValue): \(count) Weg(e) in der Tabelle, bekannte Lücke: \(known)")
        }
        XCTAssertEqual(listed.count, ParityAction.allCases.count)
        XCTAssertEqual(ParityAction.allCases.count, 12, "D259 nennt zehn Aktionen, dazu D266 „Auf anderen Tag kopieren“ und D275 „Merken“ im Eintrag-Detail")
    }

    /// Bekannte Lücken werden nicht still geduldet: solange eine eingetragen ist, schlägt dieser Test fehl.
    func testNoKnownGapsRemain() {
        let text = Self.missingInStage2.map { "\($0.key.rawValue): \($0.value)" }.sorted().joined(separator: "; ")
        XCTAssertTrue(Self.missingInStage2.isEmpty, "Fehlt noch in Stufe 2: \(text)")
    }

    /// Jeder Weg ist beschrieben und zeigt auf eine echte Ansicht.
    func testRoutesAreDescribed() {
        for route in routes {
            XCTAssertFalse(route.stage1.isEmpty, route.action.rawValue)
            XCTAssertFalse(route.stage2.isEmpty, route.action.rawValue)
            XCTAssertFalse(String(describing: route.screen).isEmpty, route.action.rawValue)
        }
    }

    /// Jeder Weg liefert in Stufe 2, was er soll, und der Stufe-1-Weg bleibt.
    func testEveryStage2RouteWorks() throws {
        for route in routes {
            let env = try makeEnv()
            let problems = try route.check(env)
            XCTAssertEqual(problems, [], "\(route.action.rawValue): \(problems.joined(separator: "; "))")
        }
    }

    /// Profil: Stufe 2 ordnet nur in Gruppen, keine Zeile geht verloren (auch im Schutzfall und bei wenigen Zahlen).
    func testStage2ProfileKeepsEveryRow() {
        let gates: [GateState] = [GateState(), GateState(protection: true), GateState(fewNumbersChosen: true),
                                  GateState(littleAppetite: true), GateState(goalLocked: true)]
        for gate in gates {
            let rows = NewProfileRows.rows(gate: gate)
            let grouped = NewProfileRows.grouped(rows, protection: gate.protection).flatMap(\.rows)
            XCTAssertEqual(grouped.count, rows.count)
            XCTAssertEqual(Set(grouped), Set(rows))
        }
    }

    /// Aktionen, deren Stufe-2-Weg dieselbe Seite wie in Stufe 1 ist (nur die Profil-Gruppe ist neu, rein gerechnet);
    /// ihre Prüfung hängt darum nicht am Schalter.
    static let sameScreenInBothStages: Set<ParityAction> = [.goals, .export]

    /// Die Prüfungen schlagen wirklich an: werden Stufe 1 und Stufe 2 vertauscht, melden alle Wege mit eigenem
    /// Stufe-2-Teil eine Abweichung, die über den Vorbau (Stufe an/aus) hinausgeht.
    func testChecksDetectMissingStage2() throws {
        let stageOnly = Set(Self.stageProblems(try makeEnv()))
        XCTAssertTrue(stageOnly.isEmpty)
        for route in routes where !Self.sameScreenInBothStages.contains(route.action) {
            let real = try makeEnv()
            let swapped = Env(stage1: real.stage2, stage2: real.stage1, context: real.context)
            let problems = try route.check(swapped)
            let beyondStage = problems.filter { !Self.stageProblems(swapped).contains($0) }
            XCTAssertFalse(beyondStage.isEmpty, "\(route.action.rawValue): Prüfung merkt fehlende Stufe 2 nicht")
        }
    }

    // MARK: GP-0101 (D271) Plus-Blatt Stufe 2 – eigener Block, damit ein Abgleich mit anderen Änderungen einfach bleibt

    /// Das Plus-Blatt in Stufe 2 (Kacheln) erreicht jeden Weg aus Stufe 1: alle sechs Wege sind Kachel oder Zeile,
    /// keiner geht verloren, jede Kachel meldet dieselbe Wahl; Stufe 1 bleibt ohne Kacheln.
    func testGp0101PlusSheetKeepsEveryRoute() throws {
        let env = try makeEnv()
        XCTAssertEqual(Self.stageProblems(env), [])
        XCTAssertTrue(Z2PlusSheet.isOn(defaults: env.stage2))
        XCTAssertFalse(Z2PlusSheet.isOn(defaults: env.stage1))
        let all = NewEntryChoice.visible(exerciseOffered: true, weightOffered: true)
        // GP-0180 (Masterplan Nr. 1, E13): Training und Gewicht haben einen anderen Ort, gehen aber nicht verloren.
        XCTAssertEqual(Set(Z2PlusSheet.tiles(from: all) + Z2PlusSheet.rows(from: all) + Z2PlusSheet.movedOut),
                       Set(NewEntryChoice.allCases))
        XCTAssertEqual(Z2PlusSheet.tiles(from: all), [.photo, .barcode, .search, .saved])
        // Schutzfall: nicht angebotene Wege bleiben weg, die übrigen bleiben erreichbar.
        let protectedChoices = NewEntryChoice.visible(exerciseOffered: false, weightOffered: false)
        XCTAssertEqual(Z2PlusSheet.rows(from: protectedChoices), [])
        XCTAssertEqual(Z2PlusSheet.tiles(from: protectedChoices).count, 4)
        XCTAssertEqual(NewEntryChoice.photo.action, .scan)
        XCTAssertEqual(NewEntryChoice.barcode.quickAddStart, .barcode)
        XCTAssertEqual(NewEntryChoice.search.quickAddStart, .search)
        XCTAssertEqual(NewEntryChoice.saved.quickAddStart, .search)
    }

    // MARK: GP-0108 (D278) Gespeichert Stufe 2 – eigener Block, damit ein Abgleich mit anderen Änderungen einfach bleibt

    /// „Gespeichert“ (Stufe 2: „Gemerkt“) als Karten: der Weg bleibt Eintragen → Gemerkte wählen → Suche (Reiter), alle drei
    /// Aktionen der Stufe 1 (Eintragen, Löschen mit Rückgängig, Bearbeiten) bleiben erreichbar; Stufe 1 bleibt ohne Karten.
    func testGp0108SavedCardsKeepEveryRoute() throws {
        let env = try makeEnv()
        XCTAssertEqual(Self.stageProblems(env), [])
        XCTAssertTrue(Z2SavedCards.isOn(defaults: env.stage2))
        XCTAssertFalse(Z2SavedCards.isOn(defaults: env.stage1))
        XCTAssertEqual(NewEntryChoice.saved.quickAddStart, .search)
        XCTAssertTrue(NewSearchTab.allCases.contains(.saved))
        _ = Z2SavedCardsView.self
        // Löschen: Rückgängig in der einen Leiste bringt den Eintrag zurück.
        let fav = FavoriteMeal(from: Meal(date: t0, name: "Hähnchen mit Reis", kcal: 600, protein: 40, carbs: 70, fat: 15))
        env.context.insert(fav)
        try env.context.save()
        let bar = UndoBar()
        UndoBar.deleteLater([fav], text: T(Z2SavedCards.Kind.meal.removedKey), in: env.context, bar: bar)
        XCTAssertEqual(bar.pending?.kind, .deleted)
        bar.undo(in: env.context)
        XCTAssertFalse(bar.hides(fav))
        XCTAssertEqual(try env.context.fetch(FetchDescriptor<FavoriteMeal>()).count, 1)
        // Bearbeiten bleibt für eigene Lebensmittel erreichbar (vorhandener Editor).
        XCTAssertTrue(Z2SavedCards.Kind.food.canEdit)
    }

    // MARK: GP-0124 (D286) Suchtreffer Stufe 2 – eigener Block, damit ein Abgleich mit anderen Änderungen einfach bleibt

    /// Suchtreffer in Stufe 2: Zeile mit Portion und kcal, Antippen öffnet weiter das Mengen-Blatt mit Detail (`PortionSheet`),
    /// Plus trägt die übliche Portion ein (derselbe Buchungsweg); Stufe 1 bleibt ohne die neue Zeile, Schutzfall ohne kcal.
    func testGp0124SearchHitKeepsEveryRoute() throws {
        let env = try makeEnv()
        XCTAssertEqual(Self.stageProblems(env), [])
        XCTAssertTrue(Z2SearchHit.isOn(defaults: env.stage2))
        XCTAssertFalse(Z2SearchHit.isOn(defaults: env.stage1))
        _ = Z2SearchHitRow.self
        _ = PortionSheet.self
        let item = FoodProduct(id: "gp0124", name: "Banane", brand: "", kcal100: 90, protein100: 1, carbs100: 20, fat100: 0.3,
                               servingGrams: 120)
        XCTAssertTrue(Z2SearchHit.detail(item, showsKcal: true).contains("kcal"))
        XCTAssertFalse(Z2SearchHit.detail(item, showsKcal: false).contains("kcal"))
        let meal = Z2SearchHit.quickMeal(item, date: t0)
        let draft = BookingDraft()
        let booked = Booking.commit([meal], day: draft.day, slotID: draft.slotID, date: draft.date, context: env.context,
                                    registerUndo: false)
        XCTAssertEqual(booked.count, 1)
    }

    // MARK: GP-0144 (D298) Neue Wege aus GP-0114 bis GP-0134 – eigener Block, damit ein Abgleich mit anderen Änderungen einfach bleibt

    /// Neue Wege, die im Stand von rszyxa vorhanden sind (Einstieg, Training, Kalender, Vorschläge, Serie, Tageswertung,
    /// Schritte/Verbrannt, Gewichtsverlauf, Suche, Eintrag-Menge, Einstellungen). Plus-Menü-Kacheln (GP-0101) und
    /// Gespeichert-Karten (GP-0108) stehen oben in eigenen Blöcken, Suchtreffer (GP-0124) ebenso. Nicht aufgenommen:
    /// Training „beschreiben“ (gibt es nicht, der Vermittler kann kein Training) und alles aus noch offenen PRs
    /// (Seite „So rechnet GainPlate“, Wasser-Zahlfeld, Profil-Gruppen/Support, Live-Aktivität, Ziel „Abnehmen“,
    /// Mahlzeiten auf Heute, Speichern schlägt fehl, Leere Zustände, Kontrast, Begriffe).
    enum NewParityAction: String, CaseIterable {
        case startPages, startLanguageSource, startNameAndPace, training, calendar, ideas, streak, dayScore, activity
        case weightHistory, searchExtras, entryAmount, settingsCards, pdfReport
    }

    struct NewRoute {
        let action: NewParityAction
        let stage1: String
        let stage2: String
        let screen: any View.Type
        let check: @MainActor (Env) throws -> [String]
    }

    /// Wege, die in beiden Stufen dieselben sind (nur neue Oberfläche, kein Stufe-2-Teil); sie prüfen den Stufe-1-Weg mit.
    static let newSameInBothStages: Set<NewParityAction> = [.startPages]

    var newRoutes: [NewRoute] {
        [
            NewRoute(action: .startPages,
                     stage1: "Fragebogen der neuen Oberfläche: Mut-Seite, andere Apps, Hindernisse, Apple Health (GP-0114)",
                     stage2: "gleich; dieselben Seiten in Stufe 2 (NewQuestionnaire)",
                     screen: OnboardingFlow.self, check: Self.checkStartPages),
            NewRoute(action: .startLanguageSource,
                     stage1: "Fragebogen ohne die Seiten „Sprache“ und „Woher kennst du uns?“",
                     stage2: "Fragebogen mit Seite „Sprache“ (iPhone-Einstellungen) und „Woher kennst du uns?“ (Z2StartExtras)",
                     screen: OnboardingFlow.self, check: Self.checkStartExtras),
            NewRoute(action: .startNameAndPace,
                     stage1: "Start ohne Vorname-Seite, Tempo als Frage mit drei Stufen",
                     stage2: "Seite „Vorname“ (Z2StartNameView), Tempo-Schieber (Z2StartPaceView), Erinnerungs-Vorschau (Z2StartRemindersView)",
                     screen: Z2StartNameView.self, check: Self.checkStartNameAndPace),
            NewRoute(action: .training,
                     stage1: "Eintragen → Training → NewTrainingSheet (Dauer, Stärke)",
                     stage2: "Eintragen → Training (Kachel im Plus-Blatt) → NewTrainingSheet mit „Mit Zeit“ und „Selbst eintragen“ (Z2TrainingModes)",
                     screen: NewTrainingSheet.self, check: Self.checkTraining),
            NewRoute(action: .calendar,
                     stage1: "Heute → Kalender → DiaryCalendarSheet, Tag wählen",
                     stage2: "gleich; ruhiger Punkt je Tag mit Eintrag (Z2MonthDots)",
                     screen: DiaryCalendarSheet.self, check: Self.checkCalendar),
            NewRoute(action: .ideas,
                     stage1: "Heute → Karte „Nächster Schritt“ mit Ideen (TodayNextStepCard)",
                     stage2: "Heute → Karte „Essensvorschläge“ (NewTodayIdeasCard), höchstens zwei, im Schutzfall keine",
                     screen: NewTodayIdeasCard.self, check: Self.checkIdeas),
            NewRoute(action: .streak,
                     stage1: "Abzeichen mit Serie über aufeinanderfolgende Tage (Streaks)",
                     stage2: "Heute → Serien-Zähler → Blatt mit Woche, ein freier Tag wird überbrückt (Z2StreakSheet)",
                     screen: Z2StreakSheet.self, check: Self.checkStreak),
            NewRoute(action: .dayScore,
                     stage1: "Tagesübersicht ohne Wertung (NewDaySheet)",
                     stage2: "Tagesübersicht ohne Wertung; Tageswertung 1 bis 10 ruht (GP-0177, Masterplan Nr. 1 E10)",
                     screen: NewDayScoreCard.self, check: Self.checkDayScore),
            NewRoute(action: .activity,
                     stage1: "Heute ohne Schritte- und Verbrannt-Karte",
                     stage2: "Heute → Schritte- und Verbrannt-Karte (Z2ActivityCards), nur mit Apple Health, im Schutzfall aus, ab Werk im Archiv (GP-0355f)",
                     screen: Z2ActivityCards.self, check: Self.checkActivity),
            NewRoute(action: .weightHistory,
                     stage1: "Fortschritt → Gewichtsverlauf (NewProgressView)",
                     stage2: "Fortschritt → Gewichtsverlauf mit Trend und Zeitraum-Chips (Z2WeightHistoryView)",
                     screen: Z2WeightHistoryView.self, check: Self.checkWeightHistory),
            NewRoute(action: .searchExtras,
                     stage1: "Suche ohne Vorschläge, Portionen nur als Dezimalzahl",
                     stage2: "Suche mit Vorschlägen und Portionen als Bruch (Z2SearchExtras, Z2PortionCountRow)",
                     screen: Z2PortionCountRow.self, check: Self.checkSearchExtras),
            NewRoute(action: .entryAmount,
                     stage1: "Eintrag-Detail → Menge in g (MealDetailView)",
                     stage2: "Eintrag-Detail → Menge in Portion, g oder oz (Z2EntryAmountSection)",
                     screen: Z2EntryAmountSection.self, check: Self.checkEntryAmount),
            NewRoute(action: .settingsCards,
                     stage1: "Profil → Erinnerungen, Sprache, Export in der bisherigen Form",
                     stage2: "Profil → Erinnerungen als Karten (Z2ReminderCardsSection), Zeile Sprache (Z2LanguageRow), Export als Karte (Z2ExportCardView)",
                     screen: Z2ReminderCardsSection.self, check: Self.checkSettingsCards),
            NewRoute(action: .pdfReport,
                     stage1: "Einstellungen → Meine Daten → Bericht für die Ärztin oder den Arzt (DoctorReportSection)",
                     stage2: "Profil → Support und Rechtliches → PDF-Bericht (Z2SummaryReportView), Zeitraum wählbar, Inhalt unverändert",
                     screen: Z2SummaryReportView.self, check: Self.checkPdfReport)
        ]
    }

    private static let newT0 = Date(timeIntervalSince1970: 1_800_000_000)

    private static func newAnswers(goal: String = NewQuestionnaire.buildRaw, ed: String = "no") -> OnboardingAnswers {
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": "1990", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": ed
        ]
        if goal == NewQuestionnaire.buildRaw { values["target"] = "75" }
        return OnboardingAnswers(values: values)
    }

    private static func newPlan(ed: String = "no") -> GainPlan {
        let answers = newAnswers(ed: ed)
        return P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(answers), now: newT0), answers: answers)
    }

    static func checkStartPages(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let answers = newAnswers()
        let ids: [String] = Recipe.questionsNewSurface.map(\.id)
        let old: [String] = Recipe.questions.map(\.id)
        for id in [NewQuestionnaire.motivationID, NewQuestionnaire.otherAppsID, NewQuestionnaire.hurdlesID] {
            if !ids.contains(id) { p.append("Einstieg: Seite \(id) fehlt in der neuen Oberfläche") }
            // GP-0196: „Andere Apps“ und „Hindernisse“ entfallen in Stufe 2 (E4, ohne Wirkung); die Regel bleibt prüfbar.
            if id == NewQuestionnaire.motivationID,
               Recipe.questionsNewSurface.first(where: { $0.id == id })?.isVisible(answers) != true {
                p.append("Einstieg: Seite \(id) nicht sichtbar")
            }
            if old.contains(id) { p.append("Einstieg: Seite \(id) ändert die alte Oberfläche") }
        }
        // Schutzfall: Apple-Health-Seite weg, Fragebogen sonst erreichbar.
        let health = NewQuestionnaire.healthPage(available: { true }, anyOn: { false })
        if !health.isVisible(answers) { p.append("Einstieg: Apple-Health-Seite fehlt") }
        if health.isVisible(newAnswers(ed: "yes")) { p.append("Einstieg: Apple-Health-Seite im Schutzfall") }
        return p
    }

    static func checkStartExtras(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let answers = newAnswers()
        if !Z2StartExtras.isActive(defaults: env.stage2) { p.append("Einstieg: Sprache/Woher in Stufe 2 aus") }
        if Z2StartExtras.isActive(defaults: env.stage1) { p.append("Einstieg: Sprache/Woher in Stufe 1 an") }
        let on2 = Z2StartExtras.isActive(defaults: env.stage2)
        let on1 = Z2StartExtras.isActive(defaults: env.stage1)
        if !Z2StartExtras.languagePage(active: { on2 }).isVisible(answers) { p.append("Einstieg: Sprache-Seite fehlt in Stufe 2") }
        if !Z2StartExtras.sourcePage(active: { on2 }, trimmed: { false }).isVisible(answers) { p.append("Einstieg: Woher-Seite fehlt in Stufe 2") }
        if Z2StartExtras.sourcePage(active: { on2 }).isVisible(answers) { p.append("Einstieg: Woher-Seite trotz GP-0196 sichtbar") }
        if Z2StartExtras.languagePage(active: { on1 }).isVisible(answers) { p.append("Einstieg: Sprache-Seite in Stufe 1 sichtbar") }
        if Z2StartExtras.sourcePage(active: { on1 }).isVisible(answers) { p.append("Einstieg: Woher-Seite in Stufe 1 sichtbar") }
        return p
    }

    static func checkStartNameAndPace(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        if !Z2Start.isOn(defaults: env.stage2) { p.append("Einstieg: neuer Start in Stufe 2 aus") }
        if Z2Start.isOn(defaults: env.stage1) { p.append("Einstieg: neuer Start in Stufe 1 an") }
        let on2 = Z2Start.isOn(defaults: env.stage2)
        let on1 = Z2Start.isOn(defaults: env.stage1)
        if !Z2StartName.shows(on: on2, stage: 0, chosen: true, asked: false, onboardingIndex: 0) { p.append("Einstieg: Vorname-Seite fehlt in Stufe 2") }
        if Z2StartName.shows(on: on1, stage: 0, chosen: true, asked: false, onboardingIndex: 0) { p.append("Einstieg: Vorname-Seite in Stufe 1") }
        if !Z2StartPace.replacesQuestion(defaults: env.stage2) { p.append("Einstieg: Tempo-Schieber in Stufe 2 aus") }
        if Z2StartPace.replacesQuestion(defaults: env.stage1) { p.append("Einstieg: Tempo-Schieber in Stufe 1 an") }
        let plan = newPlan()
        let gate = GateState.current(plan: plan, defaults: env.stage2, now: newT0)
        if !Z2StartPace.shows(plan: plan, state: gate, on: on2, doneMark: 0) { p.append("Einstieg: Tempo-Seite nicht erreichbar") }
        if Z2StartPace.shows(plan: plan, state: gate, on: on1, doneMark: 0) { p.append("Einstieg: Tempo-Seite in Stufe 1") }
        // Der Name bleibt freiwillig: Überspringen speichert nichts.
        let d = try XCTUnwrap(UserDefaults(suiteName: "z2gp0144-" + UUID().uuidString))
        Z2StartName.skip(defaults: d)
        if d.string(forKey: ProfileName.storageKey) != nil { p.append("Einstieg: Überspringen speichert einen Namen") }
        return p
    }

    static func checkTraining(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let all = NewEntryChoice.visible(exerciseOffered: true, weightOffered: true)
        if !all.contains(.training) { p.append("Training: Weg im Plus-Blatt nicht sichtbar") }
        // GP-0180: Training steht auf „Fortschritt“ (Karte Bewegung), nicht mehr im Plus-Blatt.
        if Z2PlusSheet.tiles(from: all).contains(.training) { p.append("Training: noch im Plus-Blatt") }
        if !Z2TrainingEntry.isOn(defaults: env.stage2) { p.append("Training: Karte auf Fortschritt aus") }
        if !Z2TrainingModes.isOn(defaults: env.stage2) { p.append("Training: Auswahl in Stufe 2 aus") }
        if Z2TrainingModes.isOn(defaults: env.stage1) { p.append("Training: Stufe-2-Auswahl in Stufe 1 an") }
        if Z2TrainingModes.modes(showsKcal: true) != [.timed, .manual] { p.append("Training: nicht beide Arten") }
        if Z2TrainingModes.modes(showsKcal: false) != [.timed] { p.append("Training: Schutzfall zeigt Selbst eintragen") }
        if !Z2TrainingModes.canSave(mode: .timed, manual: nil) { p.append("Training: Speichern mit Zeit geht nicht") }
        if Z2TrainingModes.canSave(mode: .manual, manual: nil) { p.append("Training: Selbst eintragen ohne Wert speicherbar") }
        return p
    }

    static func checkCalendar(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let cal = Calendar.current
        if Z2MonthDots.mark(stage2: Z2MonthDots.isStage2(defaults: env.stage2), hasEntry: true) != .dot { p.append("Kalender: Punkt fehlt in Stufe 2") }
        if Z2MonthDots.mark(stage2: Z2MonthDots.isStage2(defaults: env.stage1), hasEntry: true) != .legacy { p.append("Kalender: Stufe 1 geändert") }
        if Z2MonthDots.daysWithEntries(dates: [newT0], month: newT0, calendar: cal).count != 1 { p.append("Kalender: Tag mit Eintrag fehlt") }
        let days = Z2MonthDots.grid(month: newT0, calendar: cal).compactMap { $0 }
        if days.count < 28 { p.append("Kalender: nicht alle Tage wählbar") }
        return p
    }

    static func checkIdeas(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let own = [TodayIdeas.Own(id: "fav:porridge", name: "Porridge", kcal: 450, protein: 15)]
        func state(_ defaults: UserDefaults, protection: Protection = .none) -> NewTodayIdeas.State {
            NewTodayIdeas.state(stage2: SurfaceStyle.isStage2(defaults: defaults), isToday: true, own: own, list: FillUpFood.all,
                                remainingKcal: 900, withinBudget: false, paused: false, skippedDay: "", now: newT0,
                                protection: protection)
        }
        if state(env.stage2) == .hidden { p.append("Vorschläge: Karte fehlt in Stufe 2") }
        if state(env.stage1) != .hidden { p.append("Vorschläge: Karte in Stufe 1") }
        if state(env.stage2, protection: .edCaution) != .hidden { p.append("Vorschläge: Karte im Schutzfall") }
        return p
    }

    static func checkStreak(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let plan = newPlan()
        let gate = GateState()
        if !Z2Streak.shows(stage2: Z2Streak.isStage2(defaults: env.stage2), plan: plan, gate: gate) { p.append("Serie: Zähler fehlt in Stufe 2") }
        if Z2Streak.shows(stage2: Z2Streak.isStage2(defaults: env.stage1), plan: plan, gate: gate) { p.append("Serie: Zähler in Stufe 1") }
        if Z2Streak.shows(stage2: true, plan: plan, gate: GateState(protection: true)) { p.append("Serie: Zähler im Schutzfall") }
        // Ein freier Tag wird in Stufe 2 überbrückt, Stufe 1 zählt streng wie bisher.
        let cal = Calendar.current
        let dates = [newT0, cal.date(byAdding: .day, value: -2, to: newT0) ?? newT0]
        if Z2Streak.badgeCount(dates: dates, stage2: true, now: newT0, calendar: cal) != 2 { p.append("Serie: Überbrückung fehlt in Stufe 2") }
        if Z2Streak.badgeCount(dates: dates, stage2: false, now: newT0, calendar: cal) != 1 { p.append("Serie: Stufe-1-Zählung geändert") }
        return p
    }

    static func checkDayScore(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        if !NewDayScore.isStage2(defaults: env.stage2) { p.append("Tageswertung: Stufe 2 aus") }
        if NewDayScore.isStage2(defaults: env.stage1) { p.append("Tageswertung: Stufe 1 an") }
        if NewDayScore.isShown(stage2: NewDayScore.isStage2(defaults: env.stage2), gate: GateState()) { p.append("Tageswertung: sichtbar, obwohl Masterplan Nr. 1 E10 sie ausschließt") }
        if !NewDayScore.isShown(stage2: NewDayScore.isStage2(defaults: env.stage2), gate: GateState(), enabled: true) { p.append("Tageswertung: Regel greift nicht") }
        if NewDayScore.isShown(stage2: NewDayScore.isStage2(defaults: env.stage1), gate: GateState()) { p.append("Tageswertung: Karte in Stufe 1") }
        if NewDayScore.isShown(stage2: true, gate: GateState(protection: true)) { p.append("Tageswertung: Karte im Schutzfall") }
        return p
    }

    static func checkActivity(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let on2 = Z2Activity.isActive(defaults: env.stage2, fallback: false)
        let on1 = Z2Activity.isActive(defaults: env.stage1, fallback: false)
        if !Z2Activity.showsCards(active: on2, healthAvailable: true, gate: GateState()) { p.append("Schritte: Karten fehlen in Stufe 2") }
        if Z2Activity.showsCards(active: on1, healthAvailable: true, gate: GateState()) { p.append("Schritte: Karten in Stufe 1") }
        if Z2Activity.showsCards(active: on2, healthAvailable: true, gate: GateState(protection: true)) { p.append("Schritte: Karten im Schutzfall") }
        // Ohne Antwort „Ja“ keine Zielerhöhung.
        if Z2Activity.goalBonus(burnedKcal: 400, optedIn: false, protection: false, active: on2) != 0 { p.append("Schritte: Zielerhöhung ohne Ja") }
        return p
    }

    static func checkWeightHistory(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        if !Z2WeightHistory.isOn(defaults: env.stage2) { p.append("Gewichtsverlauf: Stufe 2 aus") }
        if Z2WeightHistory.isOn(defaults: env.stage1) { p.append("Gewichtsverlauf: Stufe 1 an") }
        if Z2WeightHistory.Range.allCases != [.week, .month, .year, .all] { p.append("Gewichtsverlauf: Zeiträume fehlen") }
        let cal = Calendar.current
        let list: [(date: Date, kg: Double)] = [0, 3, 6].map { (date: cal.date(byAdding: .day, value: -$0, to: newT0) ?? newT0, kg: 72.0 + Double($0)) }
        let model = Z2WeightHistory.make(weights: list, range: .month, goalKg: 80, showsGoal: true, now: newT0, calendar: cal)
        if model.points.count != 3 { p.append("Gewichtsverlauf: Wiegungen fehlen") }
        let none = Z2WeightHistory.make(weights: [], range: .all, goalKg: 80, showsGoal: false, now: newT0, calendar: cal)
        if none.goalKg != nil || !none.points.isEmpty { p.append("Gewichtsverlauf: Schutzfall zeigt Ziel oder Punkte") }
        return p
    }

    static func checkSearchExtras(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        if !Z2SearchExtras.isOn(defaults: env.stage2) { p.append("Suche: Zusätze in Stufe 2 aus") }
        if Z2SearchExtras.isOn(defaults: env.stage1) { p.append("Suche: Zusätze in Stufe 1 an") }
        if Z2SearchExtras.suggestions(from: BasicFoods.load(), diet: nil).isEmpty { p.append("Suche: keine Vorschläge") }
        if Z2SearchExtras.grams(servings: 2, serving: 30) != 60 { p.append("Suche: Portionen in Gramm falsch") }
        return p
    }

    static func checkEntryAmount(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        if !Z2EntryAmount.isOn(defaults: env.stage2) { p.append("Menge: Einheiten in Stufe 2 aus") }
        if Z2EntryAmount.isOn(defaults: env.stage1) { p.append("Menge: Einheiten in Stufe 1 an") }
        if Z2EntryAmount.units(amountGrams: 150, isLiquid: false) != [.portion, .grams, .ounces] { p.append("Menge: Portion, g und oz fehlen") }
        if Z2EntryAmount.factor(.grams, entered: 300, grams: 150, portions: 1) != 2 { p.append("Menge: Umrechnung in g falsch") }
        return p
    }

    static func checkSettingsCards(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        if !Z2ReminderCards.isOn(defaults: env.stage2) { p.append("Einstellungen: Erinnerungs-Karten in Stufe 2 aus") }
        if Z2ReminderCards.isOn(defaults: env.stage1) { p.append("Einstellungen: Erinnerungs-Karten in Stufe 1 an") }
        if Z2ReminderCards.kinds(gate: GateState()) != [.meals, .weigh] { p.append("Einstellungen: Erinnerungen fehlen") }
        if !Z2LanguageRow.isShown(defaults: env.stage2) { p.append("Einstellungen: Zeile Sprache in Stufe 2 aus") }
        if Z2LanguageRow.isShown(defaults: env.stage1) { p.append("Einstellungen: Zeile Sprache in Stufe 1 an") }
        if !Z2ExportCard.isOn(defaults: env.stage2) { p.append("Einstellungen: Export-Karte in Stufe 2 aus") }
        if Z2ExportCard.isOn(defaults: env.stage1) { p.append("Einstellungen: Export-Karte in Stufe 1 an") }
        return p
    }

    /// GP-0157 (D309): Der PDF-Bericht ist im Profil der Stufe 2 erreichbar (Gruppe „Hilfe“), in Stufe 1 nicht.
    static func checkPdfReport(_ env: Env) throws -> [String] {
        var p = stageProblems(env)
        let on2 = Z2ProfileExtras.extras(in: .help, gate: GateState(), address: nil, defaults: env.stage2)
        let on1 = Z2ProfileExtras.extras(in: .help, gate: GateState(), address: nil, defaults: env.stage1)
        if !on2.contains(.report) { p.append("PDF-Bericht: Zeile im Profil der Stufe 2 fehlt") }
        if on1.contains(.report) { p.append("PDF-Bericht: Zeile im Profil der Stufe 1 sichtbar") }
        return p
    }

    /// Jeder neue Weg hat genau einen Eintrag in der Tabelle.
    func testGp0144EveryNewActionHasExactlyOneRoute() {
        let listed: [NewParityAction] = newRoutes.map(\.action)
        for action in NewParityAction.allCases {
            XCTAssertEqual(listed.filter { $0 == action }.count, 1, action.rawValue)
        }
        XCTAssertEqual(listed.count, NewParityAction.allCases.count)
        XCTAssertEqual(NewParityAction.allCases.count, 14)
        for route in newRoutes {
            XCTAssertFalse(route.stage1.isEmpty, route.action.rawValue)
            XCTAssertFalse(route.stage2.isEmpty, route.action.rawValue)
            XCTAssertFalse(String(describing: route.screen).isEmpty, route.action.rawValue)
        }
    }

    /// Jeder neue Weg liefert in Stufe 2, was er soll, und der Stufe-1-Weg bleibt.
    func testGp0144EveryNewStage2RouteWorks() throws {
        for route in newRoutes {
            let env = try makeEnv()
            let problems = try route.check(env)
            XCTAssertEqual(problems, [], "\(route.action.rawValue): \(problems.joined(separator: "; "))")
        }
    }

    /// Die Prüfungen schlagen an: bei vertauschten Stufen melden alle Wege mit eigenem Stufe-2-Teil eine Abweichung.
    func testGp0144ChecksDetectMissingStage2() throws {
        for route in newRoutes where !Self.newSameInBothStages.contains(route.action) {
            let real = try makeEnv()
            let swapped = Env(stage1: real.stage2, stage2: real.stage1, context: real.context)
            let problems = try route.check(swapped)
            let beyondStage = problems.filter { !Self.stageProblems(swapped).contains($0) }
            XCTAssertFalse(beyondStage.isEmpty, "\(route.action.rawValue): Prüfung merkt fehlende Stufe 2 nicht")
        }
    }
}
