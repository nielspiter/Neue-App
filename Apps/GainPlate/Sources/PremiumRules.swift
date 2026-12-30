import Foundation
import StoreKit
import PhotoCore

// Bezahlmodell (Entscheidung des Inhabers 30.11.2026, 23:08 UTC):
// - Für immer gratis ist nur, was nichts kostet: Tagebuch, Eintragen von Hand, Suche, Strichcode, Gewicht, Verlauf
//   und alles andere ohne KI-Aufruf (außer den unten genannten Planungs-Teilen von Premium).
// - Schätzungen per Foto und per Text nur im 14-Tage-Test und mit Premium. Keine Gratis-Fotos außerhalb des Tests.
// - Faire Tagesgrenze (Festlegung 2.12.2026, Auftrag des Inhabers „sinnvolle Annahmen zur Begrenzung der Kosten“):
//   im 14-Tage-Test höchstens 5, im Abo höchstens 8 Schätzungen am Tag, nur auf diesem iPhone gezählt.
//   Hinweis erst kurz vorher (Test ab der 4., Abo ab der 6.), freundlich, mit den kostenlosen Wegen daneben. Der Vermittler (proxy)
//   kennt keine Nutzer und speichert nichts.
// - Premium-Funktionen stehen sichtbar an ihrem Platz mit einem kleinen Zeichen. Keine Fenster, die von selbst
//   aufgehen, kein Zähler, kein „nur noch heute“. Im Schutzfall gar keine Kaufhinweise (`ProtectionGate.purchaseHints`),
//   nie ein Kaufhinweis nach Gewichtsverlust, verfehltem Ziel oder ausgelassener Mahlzeit.
// Der Test ist das Einführungsangebot von Apple: Wer testet, hat ein laufendes Abo, also `purchases.hasAccess`.

/// Alles, was Premium freischaltet: die zwei Versprechen „Bequemer erfassen“ und „Besser planen“.
enum PremiumFeature: String, CaseIterable, Identifiable {
    case photoEstimate, textEstimate, menuPhoto, recipeFromPhoto
    // Widgets sind gratis (Entscheidung des Inhabers 2.12.2026): kein Premium-Fall „Alle Widgets“ mehr.
    case weekPlan, weeklyAdjust, deepInsights

    var id: String { rawValue }

    enum Promise: String { case capture, plan }

    var promise: Promise {
        switch self {
        case .photoEstimate, .textEstimate, .menuPhoto, .recipeFromPhoto: return .capture
        case .weekPlan, .weeklyAdjust, .deepInsights: return .plan
        }
    }

    /// Ruft die KI auf (kostet je Aufruf Geld) und zählt deshalb zur Tagesgrenze.
    var callsAI: Bool { promise == .capture }

    var title: String {
        switch self {
        case .photoEstimate: return T("pay5.f.photoEstimate")
        case .textEstimate: return T("pay5.f.textEstimate")
        case .menuPhoto: return T("pay5.f.menuPhoto")
        case .recipeFromPhoto: return T("pay5.f.recipeFromPhoto")
        case .weekPlan: return T("pay5.f.weekPlan")
        case .weeklyAdjust: return T("pay5.f.weeklyAdjust")
        case .deepInsights: return T("pay5.f.deepInsights")
        }
    }

    /// Ein Satz, was die Funktion tut.
    var purpose: String {
        switch self {
        case .photoEstimate: return T("pay5.f.photoEstimate.d")
        case .textEstimate: return T("pay5.f.textEstimate.d")
        case .menuPhoto: return T("pay5.f.menuPhoto.d")
        case .recipeFromPhoto: return T("pay5.f.recipeFromPhoto.d")
        case .weekPlan: return T("pay5.f.weekPlan.d")
        case .weeklyAdjust: return T("pay5.f.weeklyAdjust.d")
        case .deepInsights: return T("pay5.f.deepInsights.d")
        }
    }

    /// Ein greifbares Beispiel, das beim Tippen auf das Zeichen erscheint.
    var example: String {
        switch self {
        case .photoEstimate: return T("pay5.f.photoEstimate.ex")
        case .textEstimate: return T("pay5.f.textEstimate.ex")
        case .menuPhoto: return T("pay5.f.menuPhoto.ex")
        case .recipeFromPhoto: return T("pay5.f.recipeFromPhoto.ex")
        case .weekPlan: return T("pay5.f.weekPlan.ex")
        case .weeklyAdjust: return T("pay5.f.weeklyAdjust.ex")
        case .deepInsights: return T("pay5.f.deepInsights.ex")
        }
    }

    var symbol: String {
        switch self {
        case .photoEstimate: return "camera.fill"
        case .textEstimate: return "text.bubble"
        case .menuPhoto: return "menucard"
        case .recipeFromPhoto: return "book.pages"
        case .weekPlan: return "calendar"
        case .weeklyAdjust: return "arrow.triangle.2.circlepath"
        case .deepInsights: return "chart.xyaxis.line"
        }
    }
}

/// Was beim Start einer Schätzung (Foto, Text, Speisekarte, Rezept) passiert.
enum EstimateStart: Equatable {
    case allowed
    /// Ohne Test und ohne Premium: Erklärung mit Beispiel statt Kamera.
    case premiumNeeded
    /// Premium, aber die faire Tagesgrenze ist erreicht: neutraler Satz, kein Kaufhinweis.
    case dailyCapReached
    /// Nachprüfung 28.12. (N1): In diesem Stand ist keine Adresse der KI-Auswertung hinterlegt. Ehrlicher Satz und die Wege
    /// ohne KI; nichts wird geschätzt, gezählt oder verkauft.
    case notConfigured
}

/// Beispiel-Ergebnis (`DemoMeal.json`): nur für automatische Bildschirmfotos und Bedien-Tests (`-shotStage`). Sonst sähe ein
/// Stand ohne KI-Adresse bei jedem Foto wie eine echte Auswertung aus und ließe sich eintragen (Nachprüfung 28.12., N1).
enum DemoAnswer {
    static func isAllowed(defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: "shotStage") != nil
    }
}

/// Die eine Stelle, die über Premium entscheidet. Liest den Zugang aus dem Kern (`Purchases`), ändert ihn nie.
enum PremiumGate {
    /// Faire Obergrenze im Abo: Schätzungen per Foto oder Text je Kalendertag.
    static let dailyCap = 8
    /// Faire Obergrenze im 14-Tage-Test.
    static let trialDailyCap = 5
    /// Ab so vielen schon gemachten Schätzungen erscheint der Hinweis auf die Grenze.
    static let capHintFrom = 6
    static let trialCapHintFrom = 4

    static func cap(inTrial: Bool) -> Int { inTrial ? trialDailyCap : dailyCap }

    /// Hinweis auf die Tagesgrenze nur kurz vorher, nie vorher.
    static func showsCapHint(usedToday: Int, inTrial: Bool) -> Bool {
        usedToday >= (inTrial ? trialCapHintFrom : capHintFrom)
    }
    /// Gratis-Schätzungen außerhalb des Tests. Der Kern braucht dafür `AppConfig(freeScans: 0)`.
    static let freeEstimates = 0

    static func isUnlocked(_ feature: PremiumFeature, hasAccess: Bool) -> Bool {
        hasAccess
    }

    static func estimateStart(hasAccess: Bool, usedToday: Int, inTrial: Bool = false) -> EstimateStart {
        guard hasAccess else { return .premiumNeeded }
        return usedToday >= cap(inTrial: inTrial) ? .dailyCapReached : .allowed
    }

    /// Kaufhinweise (Zeichen, „Premium ansehen“, Gutschein) nur ohne Schutzfall.
    static func showsPurchaseHints(_ gate: GateState) -> Bool {
        ProtectionGate.shows(.purchaseHints, gate)
    }

    /// Kleines „Premium“-Zeichen an einer Funktion: nur ohne Zugang und ohne Schutzfall.
    static func showsMark(hasAccess: Bool, gate: GateState) -> Bool {
        !hasAccess && showsPurchaseHints(gate)
    }

    /// Wochen-Abgleich: ein Hinweis auf Premium nur, wenn die Woche nach Plan oder besser lief. Nie nach
    /// Gewichtsverlust oder einem verfehlten Ziel.
    static func allowsHintInWeeklyCheck(actualPerWeek: Double, plannedPerWeek: Double, gate: GateState) -> Bool {
        guard showsPurchaseHints(gate) else { return false }
        return actualPerWeek >= 0 && actualPerWeek >= plannedPerWeek
    }

    /// Zugang jetzt: Test oder Abo (aus dem Kern). Bildschirmfotos zeigen Premium, außer mit `-shotFree YES`.
    @MainActor
    static func hasAccess(_ core: CoreServices) -> Bool {
        core.purchases.hasAccess || premiumForShots
    }

    /// Kann die Auswertung antworten? Nur mit hinterlegter Adresse oder (Bildschirmfotos) mit dem Beispiel.
    static func canAnswer(_ analysis: AnalysisClient) -> Bool {
        analysis.proxy.isConfigured || analysis.demoResult != nil
    }

    /// Start einer Schätzung mit dem Zähler dieses iPhones.
    @MainActor
    static func estimateStart(_ core: CoreServices, quota: EstimateQuota = .standard, now: Date = .now) -> EstimateStart {
        guard canAnswer(core.analysis) else { return .notConfigured }
        return estimateStart(hasAccess: hasAccess(core), usedToday: quota.usedToday(now: now), inTrial: TrialStatus.isInTrial)
    }

    /// GP-0388: „Neues Foto“ im Ergebnis. Ist das Abo inzwischen abgelaufen, schließt der Ablauf; der nächste Tipp auf den
    /// Fotoknopf erklärt Premium wie sonst.
    @MainActor
    static func retake(_ core: CoreServices, retake: () -> Void, close: () -> Void) {
        if hasAccess(core) { retake() } else { close() }
    }

    /// Grenze, die heute für dieses iPhone gilt.
    static var currentCap: Int { cap(inTrial: TrialStatus.isInTrial) }

    // MARK: Nur für Bildschirmfotos

    static var premiumForShots: Bool {
        let defaults = UserDefaults.standard
        return defaults.object(forKey: "shotStage") != nil && !defaults.bool(forKey: "shotFree")
    }

    /// `-shotPremiumInfo photoEstimate|weekPlan|…`: Erklärung gleich öffnen.
    static var shotInfo: PremiumFeature? {
        PremiumFeature(rawValue: UserDefaults.standard.string(forKey: "shotPremiumInfo") ?? "")
    }

    /// `-shotDailyCap YES`: Satz zur Tagesgrenze zeigen.
    static var shotDailyCap: Bool { UserDefaults.standard.bool(forKey: "shotDailyCap") }
}

/// Ob das laufende Abo gerade im kostenlosen Test ist (Einführungsangebot von Apple). Liest nur StoreKit auf diesem
/// iPhone und merkt sich das Ergebnis; ohne Antwort gilt „kein Test“ (die höhere Grenze, nie strenger als nötig).
enum TrialStatus {
    static let key = "gain.premium.inTrial"

    static var isInTrial: Bool { UserDefaults.standard.bool(forKey: key) }

    @MainActor
    static func refresh() async {
        var trial = false
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.productID.hasPrefix("gainplate.premium") else { continue }
            if isIntroductory(transaction) { trial = true }
        }
        UserDefaults.standard.set(trial, forKey: key)
    }

    private static func isIntroductory(_ transaction: StoreKit.Transaction) -> Bool {
        if #available(iOS 17.2, *) {
            return transaction.offer?.type == .introductory
        }
        return transaction.offerType == .introductory
    }
}

/// Zählt Schätzungen per Foto und Text je Kalendertag, nur auf diesem iPhone. Kein Server, keine Kennung.
struct EstimateQuota {
    static let dayKey = "gain.premium.estimateDay"
    static let countKey = "gain.premium.estimateCount"
    static let standard = EstimateQuota(defaults: .standard)

    let defaults: UserDefaults
    var calendar: Calendar = .app

    func usedToday(now: Date = .now) -> Int {
        let today: Double = calendar.startOfDay(for: now).timeIntervalSince1970
        let stored: Double = defaults.double(forKey: Self.dayKey)
        guard stored == today else { return 0 }
        return defaults.integer(forKey: Self.countKey)
    }

    /// Nach einer gelungenen Schätzung aufrufen. Ein neuer Tag beginnt bei null.
    func record(now: Date = .now) {
        let today: Double = calendar.startOfDay(for: now).timeIntervalSince1970
        let used: Int = usedToday(now: now)
        defaults.set(today, forKey: Self.dayKey)
        defaults.set(used + 1, forKey: Self.countKey)
    }
}
