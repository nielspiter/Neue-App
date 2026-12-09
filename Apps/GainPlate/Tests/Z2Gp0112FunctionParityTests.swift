import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// GP-0112 (D282, zu D259): Funktions-Gleichstand um die Wege aus D268 bis D281 ergänzt. Eigene Datei, damit der Block
/// neben `Z2Gp0089FunctionParityTests` keine Abgleich-Konflikte mit anderen Paketen macht. Schon in D259 stehen: Plus-Blatt
/// (D271, `testGp0101PlusSheetKeepsEveryRoute`), Zeile „Sprache“ und Erinnerungs-Karten (D269, D280, `settingsCards`),
/// Eintrag-Detail „Merken“ (D275, `saveToSaved`), Gespeichert-Karten (D278, `testGp0108SavedCardsKeepEveryRoute`) und
/// Kalender-Punkte (D277, `calendar`). Hier kommen die übrigen: Lebensmittel-Detail, Wunsch schicken, Analyse läuft,
/// Fehlerkarten, Schnell-Eintrag und Einheiten. Stufe 2 wird nur über `SurfaceStyle`/die Schalter der Bausteine gelesen
/// (die nutzen `SurfaceStyle.isStage2`), nie über den rohen Schlüssel; die Test-Einstellungen setzen ihn nur.
@MainActor
final class Z2Gp0112FunctionParityTests: XCTestCase {

    enum Action: String, CaseIterable {
        case foodDetail, wishMail, analysisRunning, errorCards, quickEntry, units
    }

    struct Env {
        let stage1: UserDefaults
        let stage2: UserDefaults
    }

    struct Route {
        let action: Action
        let stage1: String
        let stage2: String
        let screen: any View.Type
        let check: @MainActor (Env) -> [String]
    }

    var routes: [Route] {
        [
            Route(action: .foodDetail,
                  stage1: "Suche → Lebensmittel antippen → Detail mit Kopf und allen Nährwerten (FoodLookupSection)",
                  stage2: "gleich; Kopf wie Foto-Ergebnis, zweite wischbare Karte Ballaststoffe/Zucker/Natrium (Z2FoodDetailHeader)",
                  screen: Z2FoodDetailHeader.self, check: Self.checkFoodDetail),
            Route(action: .wishMail,
                  stage1: "Profil → Hilfe → „Wunsch senden“ (HelpCenter.mailURL)",
                  stage2: "Profil → Hilfe → „Funktion vorschlagen“/„Wunsch schicken“ (FeatureSuggestion), nur mit Support-Adresse, nur Betreff",
                  screen: HelpCenterView.self, check: Self.checkWishMail),
            Route(action: .analysisRunning,
                  stage1: "Heute → Karte „Wird ausgewertet“ mit Wartezeichen",
                  stage2: "Heute → dieselbe Karte mit drei ruhigen Schritten, ohne Prozentzahl, mit Abbrechen (Z2AnalysisSteps)",
                  screen: NewTodayView.self, check: Self.checkAnalysisRunning),
            Route(action: .errorCards,
                  stage1: "Fehler bei Foto oder Strichcode: Karte mit „Noch einmal“ und den Wegen ohne KI",
                  stage2: "gleiche Wege als Karten mit einem Satz und nächstem Schritt, auch unklares Foto und Tagesgrenze (Z2ErrorStates)",
                  screen: NewTodayView.self, check: Self.checkErrorCards),
            Route(action: .quickEntry,
                  stage1: "Eintragen → Schnell von Hand → LogQuickTab (kcal, Makros)",
                  stage2: "Eintragen → Schnell von Hand → Karte mit großem kcal-Feld, Chips für die Mahlzeit (Z2QuickEntryView), derselbe Speicherweg",
                  screen: Z2QuickEntryView.self, check: Self.checkQuickEntry),
            Route(action: .units,
                  stage1: "Einstellungen → Einheiten (UnitsSettingsSection)",
                  stage2: "Profil → Karte „Einheiten“ (Z2UnitsCardView), dieselben drei Schlüssel; Heute, Gewicht, Fortschritt, Export folgen",
                  screen: Z2UnitsCardView.self, check: Self.checkUnits)
        ]
    }

    // MARK: Umgebung

    private func makeEnv() -> Env {
        Env(stage1: defaults(stage2: false), stage2: defaults(stage2: true))
    }

    /// Nur die Test-Einstellungen werden gesetzt; gelesen wird Stufe 2 über die Schalter der Bausteine.
    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0112-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private static func stageProblems(_ env: Env) -> [String] {
        var p: [String] = []
        if !SurfaceStyle.isStage2(defaults: env.stage2) { p.append("Stufe-2-Einstellungen ergeben nicht Stufe 2") }
        if SurfaceStyle.isStage2(defaults: env.stage1) { p.append("Stufe-1-Einstellungen ergeben Stufe 2") }
        return p
    }

    // MARK: Prüfungen je Weg

    /// D268: Detail mit zweiter Karte nur in Stufe 2; die drei Werte bleiben erreichbar, im Schutzfall ohne Richtwerte.
    static func checkFoodDetail(_ env: Env) -> [String] {
        var p = stageProblems(env)
        if !Z2FoodDetail.isOn(defaults: env.stage2) { p.append("Lebensmittel-Detail: zweite Karte in Stufe 2 aus") }
        if Z2FoodDetail.isOn(defaults: env.stage1) { p.append("Lebensmittel-Detail: zweite Karte in Stufe 1 an") }
        let rings = Z2FoodDetail.rings(from: ["fiber": 15, "sugars": 4, "sodium": 600], grams: 100, showsTargets: true)
        if rings.map(\.key) != ["fiber", "sugars", "sodium"] { p.append("Lebensmittel-Detail: nicht alle drei Werte") }
        let protectedRings = Z2FoodDetail.rings(from: ["fiber": 15], grams: 100, showsTargets: false)
        if protectedRings.contains(where: { $0.reference != nil || $0.fill != nil }) { p.append("Lebensmittel-Detail: Richtwert im Schutzfall") }
        if Z2FoodDetail.pageCount != 2 { p.append("Lebensmittel-Detail: Kartenzahl") }
        return p
    }

    /// D270: Wunsch per Mail nur mit Adresse und nur in Stufe 2; ohne Adresse bleibt Stufe 1 bei „Wunsch senden“.
    static func checkWishMail(_ env: Env) -> [String] {
        var p = stageProblems(env)
        if !FeatureSuggestion.isVisible(address: "hilfe@example.com", defaults: env.stage2) { p.append("Wunsch: Zeile mit Adresse in Stufe 2 fehlt") }
        if FeatureSuggestion.isVisible(address: "hilfe@example.com", defaults: env.stage1) { p.append("Wunsch: Stufe-2-Zeile in Stufe 1") }
        if FeatureSuggestion.isVisible(address: "", defaults: env.stage2) { p.append("Wunsch: Zeile ohne Adresse sichtbar") }
        guard let url = FeatureSuggestion.mailURL(address: "hilfe@example.com", appName: "GainPlate", version: "2.3"),
              let parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return p + ["Wunsch: kein Mail-Entwurf"]
        }
        if parts.queryItems?.map(\.name) != ["subject"] { p.append("Wunsch: mehr als der Betreff im Entwurf") }
        if HelpCenter.mailURL(.wish, address: "hilfe@example.com", version: "2.3") == nil { p.append("Wunsch: Stufe-1-Weg „Wunsch senden“ fehlt") }
        return p
    }

    /// D272: drei Schritte nur in Stufe 2, Stufe 1 behält ihre vier; nie eine Prozentzahl, Abbrechen groß genug.
    static func checkAnalysisRunning(_ env: Env) -> [String] {
        var p = stageProblems(env)
        if !Z2AnalysisSteps.isOn(defaults: env.stage2) { p.append("Analyse: Schritte in Stufe 2 aus") }
        if Z2AnalysisSteps.isOn(defaults: env.stage1) { p.append("Analyse: Stufe-2-Schritte in Stufe 1") }
        if Z2AnalysisSteps.coreStepKeys(stage2: true).count != 3 { p.append("Analyse: nicht drei Schritte in Stufe 2") }
        if Z2AnalysisSteps.coreStepKeys(stage2: false).count != 4 { p.append("Analyse: Stufe-1-Schritte geändert") }
        if Z2AnalysisSteps.showsPercent { p.append("Analyse: Prozentzahl") }
        if Z2AnalysisSteps.cancelMinHeight < 44 { p.append("Analyse: Abbrechen kleiner als 44 pt") }
        if Z2AnalysisSteps.spins(reduceMotion: true) { p.append("Analyse: dreht sich trotz „Bewegung reduzieren“") }
        return p
    }

    /// D273: jede Fehlerart hat einen Satz und einen nächsten Schritt; Tagesgrenze und unklares Foto bieten einen Weg ohne KI.
    static func checkErrorCards(_ env: Env) -> [String] {
        var p = stageProblems(env)
        if !Z2ErrorStates.isOn(defaults: env.stage2, fallback: false) { p.append("Fehlerkarten: Stufe 2 aus") }
        if Z2ErrorStates.isOn(defaults: env.stage1, fallback: false) { p.append("Fehlerkarten: Stufe 1 an") }
        for kind in Z2ErrorKind.allCases {
            if T(Z2ErrorStates.titleKey(kind)) == Z2ErrorStates.titleKey(kind) { p.append("Fehlerkarten: Titel fehlt für \(kind.rawValue)") }
            if T(Z2ErrorStates.bodyKey(kind)) == Z2ErrorStates.bodyKey(kind) { p.append("Fehlerkarten: Satz fehlt für \(kind.rawValue)") }
        }
        if Z2ErrorStates.kind(for: AnalysisError.unreadable) != .photoUnclear { p.append("Fehlerkarten: unklares Foto") }
        if Z2ErrorStates.kind(for: AnalysisError.rateLimited) != .dailyLimit { p.append("Fehlerkarten: Tagesgrenze") }
        let limit = Z2ErrorStates.photoSteps(.dailyLimit).compactMap { Z2ErrorStates.way(for: $0) }
        if Set(limit) != [.search, .manual] { p.append("Fehlerkarten: Tagesgrenze ohne Suche und von Hand") }
        if !Z2ErrorStates.photoSteps(.photoUnclear).contains(.byHand) { p.append("Fehlerkarten: unklares Foto ohne „von Hand“") }
        // Jeder Strichcode-Ausgang aus Stufe 1 bleibt als Schritt erreichbar.
        for failure in [NewBarcodeLogic.Failure.unknown, .offline] {
            let options = NewBarcodeLogic.options(for: failure, cameraAvailable: true)
            if options.isEmpty { p.append("Fehlerkarten: Strichcode ohne Wege") }
            if options.map({ Z2ErrorStates.step(for: $0) }).count != options.count { p.append("Fehlerkarten: Strichcode-Weg geht verloren") }
        }
        return p
    }

    /// D279: Schnell-Eintrag als Karte nur in Stufe 2; derselbe Speicherweg, Makros bleiben optional.
    static func checkQuickEntry(_ env: Env) -> [String] {
        var p = stageProblems(env)
        if !Z2QuickEntry.isOn(defaults: env.stage2) { p.append("Schnell-Eintrag: Karte in Stufe 2 aus") }
        if Z2QuickEntry.isOn(defaults: env.stage1) { p.append("Schnell-Eintrag: Karte in Stufe 1 an") }
        let ok = Z2QuickEntry.check(kcal: "450", protein: "", fat: "", carbs: "", alcohol: "", tracksAlcohol: false, energy: .kcal)
        if ok != .ok { p.append("Schnell-Eintrag: nur kcal ist nicht speicherbar") }
        if Z2QuickEntry.canSave(kcal: "", protein: "20", fat: "", carbs: "") { p.append("Schnell-Eintrag: ohne kcal speicherbar") }
        let meal = Z2QuickEntry.meal(date: Date(timeIntervalSince1970: 1_800_000_000), name: "", kcal: "450", protein: "30,5", fat: "",
                                     carbs: "", alcohol: "", tracksAlcohol: false, defaultName: "Eintrag", energy: .kcal)
        if meal.kcal != 450 || meal.protein != 30.5 { p.append("Schnell-Eintrag: Werte nicht übernommen") }
        if Z2QuickEntry.chips(slots: [], selectedID: "").isEmpty { p.append("Schnell-Eintrag: keine Mahlzeit-Chips") }
        return p
    }

    /// D281: Einheiten-Karte nur in Stufe 2, schreibt in dieselben Schlüssel wie die Einstellungen; Stufe 1 behält sie dort.
    static func checkUnits(_ env: Env) -> [String] {
        var p = stageProblems(env)
        if !Z2Units.isOn(defaults: env.stage2) { p.append("Einheiten: Karte in Stufe 2 aus") }
        if Z2Units.isOn(defaults: env.stage1, fallback: false) { p.append("Einheiten: Karte in Stufe 1 an") }
        if Z2Units.massOptions.map(\.id) != Units.Mass.allCases.map(\.rawValue) { p.append("Einheiten: Gewichtswahl verändert") }
        if Z2Units.energyOptions.map(\.symbol) != ["kcal", "kJ"] { p.append("Einheiten: Energiewahl verändert") }
        if !Z2Units.select("lb", key: Units.massKey, defaults: env.stage2) || env.stage2.string(forKey: Units.massKey) != "lb" {
            p.append("Einheiten: Wahl wird nicht gespeichert")
        }
        if Z2Units.select("stone", key: Units.massKey, defaults: env.stage2) { p.append("Einheiten: unbekannter Wert angenommen") }
        if Z2Units.energyNumber(2100, unit: .kJ, locale: Locale(identifier: "en_US")) != "8,786" { p.append("Einheiten: kJ-Zahl falsch") }
        if !Z2Units.exportNoteShown(mass: .lb, length: .cm, energy: .kcal) { p.append("Einheiten: Export-Hinweis fehlt") }
        return p
    }

    // MARK: Tests

    func testEveryNewActionHasExactlyOneRoute() {
        let listed: [Action] = routes.map(\.action)
        for action in Action.allCases {
            XCTAssertEqual(listed.filter { $0 == action }.count, 1, action.rawValue)
        }
        XCTAssertEqual(listed.count, Action.allCases.count)
        XCTAssertEqual(Action.allCases.count, 6)
        for route in routes {
            XCTAssertFalse(route.stage1.isEmpty, route.action.rawValue)
            XCTAssertFalse(route.stage2.isEmpty, route.action.rawValue)
            XCTAssertFalse(String(describing: route.screen).isEmpty, route.action.rawValue)
        }
    }

    func testEveryNewStage2RouteWorks() {
        for route in routes {
            let problems = route.check(makeEnv())
            XCTAssertEqual(problems, [], "\(route.action.rawValue): \(problems.joined(separator: "; "))")
        }
    }

    /// Die Prüfungen schlagen an: bei vertauschten Stufen meldet jeder Weg eine Abweichung.
    func testChecksDetectMissingStage2() {
        for route in routes {
            let real = makeEnv()
            let swapped = Env(stage1: real.stage2, stage2: real.stage1)
            let problems = route.check(swapped)
            let beyondStage = problems.filter { !Self.stageProblems(swapped).contains($0) }
            XCTAssertFalse(beyondStage.isEmpty, "\(route.action.rawValue): Prüfung merkt fehlende Stufe 2 nicht")
        }
    }

    /// Die neuen Bildschirmfoto-Zustände (Fotoliste D214) sind nur mit `-shotStage` wirksam, ab Werk aus.
    func testShotStatesOnlyWithShotStage() {
        let d = UserDefaults(suiteName: "z2gp0112-shot-" + UUID().uuidString)!
        d.set("limit", forKey: Z2ErrorStates.shotKey)
        XCTAssertNil(Z2ErrorStates.shot(defaults: d))
        XCTAssertNil(Z2ErrorStates.shotPhotoError(defaults: d))
        XCTAssertFalse(Z2ErrorStates.shotsRunningCard(defaults: d))
        d.set("2", forKey: "shotStage")
        XCTAssertEqual(Z2ErrorStates.shotPhotoError(defaults: d), .rateLimited)
        d.set("unclear", forKey: Z2ErrorStates.shotKey)
        XCTAssertEqual(Z2ErrorStates.shotPhotoError(defaults: d), .unreadable)
        d.set("running", forKey: Z2ErrorStates.shotKey)
        XCTAssertNil(Z2ErrorStates.shotPhotoError(defaults: d))
        XCTAssertTrue(Z2ErrorStates.shotsRunningCard(defaults: d))
    }
}
