import Foundation

// Navigationskarte Fassung 4.1, Teil F „Schritt 0“: EINE Datei mit
//  1. den Bildschirm-IDs aus dem Register C0 (`ScreenID`),
//  2. je Funktions-ID dem einen Editor und seinem Anker (`FunctionRoute.all`, nur gebaute und sichtbare Funktionen),
//  3. den offenen Funktionen, die bis zur Entscheidung des Inhabers NICHT sichtbar sind (`FunctionRoute.openFunctions`,
//     Grundsatz A 3: keine Zeile, kein Schalter, kein Suchtreffer; vorhandener Code bleibt), dazu seit der Entscheidung
//     vom 30.11.2026 (Streich-Kandidaten) die entschiedenen Zeilen ohne eigene Bedienung (`decidedWithoutControl`) und
//     die „später“ vorgemerkten (`laterFunctions`),
//  4. den Direktlinks (`DeepLink`), die nur auf IDs aus C0 zeigen.
// Die Einstellungssuche (`SettingsIndex.search`), die Zeilen von „App und Daten“, die App-Karte im Hilfe-Center und
// die Direktlinks lesen nur von hier. Vor jedem Anzeigen und Auslösen fragen sie die Schutzprüfung (`ProtectionGate`).
// Neue Funktion = eine Zeile in `FunctionRoute.all`, Titel und Suchwörter in den Übersetzungen
// (`plan3.idx.<key>` und `plan3.idx.<key>.k`; Zeilen ab F8/F9 unter `own4.idx.<key>`, siehe `own4Keys`).

// MARK: - Bildschirm-Register C0

/// Jede Seite der App genau einmal (Teil C0). Der Rohwert ist die ID aus der Karte.
enum ScreenID: String, CaseIterable, Identifiable {
    // Erster Start
    case start = "S-START", questionnaire = "S-FRAGE", consent = "S-ZUST"
    // Heute und Tagebuch
    case today = "H"
    case diary = "TB", diaryEntry = "TB-EIN", diaryCalendar = "TB-KAL", diaryDay = "TB-TAG", diaryState = "TB-STAND"
    case diarySum = "TB-SUM", diaryDisplay = "TB-DAR"
    // Foto und Eintragen
    case camera = "FO-KAM", photoResult = "FO-ERG", photoFix = "FO-KORR", photoParts = "FO-TEILE"
    case log = "EI", logPortion = "EI-POR", logProduct = "EI-PROD", logLabel = "EI-ETI", logPlate = "EI-TEL"
    // Fortschritt
    case progress = "FS", weight = "FS-GEW", weighIn = "FS-WIEG", weeklyCheck = "FS-ABG", weeklyBasis = "FS-ABG-GR"
    case foodHistory = "FS-ESS", nutrients = "FS-NAE", nutrient = "FS-NAE-D", body = "FS-KOE", measurement = "FS-MESS"
    case energy = "FS-VB", everyday = "FS-ALL", reports = "FS-BER", badges = "FS-ABZ"
    // Plan
    case plan = "PL", goal = "PL-ZIEL", dailyTargets = "PL-TZ", training = "PL-TRAIN", goalState = "PL-ZUST"
    case goalHistory = "PL-ZV", goalCalc = "PL-ZB", weekPlan = "PL-WO", recipes = "PL-REZ", recipe = "PL-REZ-D"
    case shopping = "PL-EINK", fixedMeals = "PL-FEST", planMeal = "PL-PLAN", ownFoods = "PL-EIG", ownFood = "PL-LM"
    case ownDish = "PL-GER", exclusions = "PL-NICHT", ideaPrefs = "PL-VORL"
    // App und Daten
    case appData = "AD", help = "AD-HILFE", edHelp = "AD-ES", report = "AD-MELD", sources = "AD-QUEL"
    case subscription = "AD-ABO", reminders = "AD-ERI", health = "AD-HEALTH", watch = "AD-WATCH", widgets = "AD-WIDG"
    case siri = "AD-SIRI", layout = "AD-UEB", entryBar = "AD-LEISTE", fewNumbers = "AD-ZAHL", units = "AD-EINH"
    case profileName = "AD-NAME", logSettings = "AD-EIN", dataSheet = "AD-DATEN", backup = "AD-SICH"
    case restore = "AD-SICH-EIN", export = "AD-EXP", deleteAll = "AD-DEL"

    var id: String { rawValue }

    /// Ebene laut C0 (S = erster Start, 1, 2, 3).
    enum Level: String { case start = "S", one = "1", two = "2", three = "3" }

    var level: Level {
        switch self {
        case .start, .questionnaire, .consent: return .start
        case .today, .diary, .camera, .photoResult, .progress, .plan: return .one
        case .logPortion, .logProduct, .logLabel, .weeklyBasis, .nutrient, .measurement, .recipe, .planMeal, .ownFood,
             .ownDish, .help, .edHelp, .report, .sources, .subscription, .reminders, .health, .watch, .widgets, .siri,
             .layout, .entryBar, .fewNumbers, .units, .profileName, .logSettings, .dataSheet, .backup, .restore,
             .export, .deleteAll:
            return .three
        default: return .two
        }
    }

    /// Reiter, auf dem die Seite liegt (`nil`: erster Start oder Blatt über allen Reitern).
    var tab: SettingsIndex.Tab? {
        switch self {
        case .start, .questionnaire, .consent: return nil
        case .camera, .photoResult, .photoFix, .photoParts, .log, .logPortion, .logProduct, .logLabel, .logPlate:
            return .photo
        default: break
        }
        if rawValue == "H" { return .today }
        if rawValue.hasPrefix("TB") { return .diary }
        if rawValue.hasPrefix("FS") { return .progress }
        return .plan
    }

    /// Alle Seiten sind sichtbar, seit der Profilname (`AD-NAME`, Nr. 34) am 30.11.2026 entschieden und gebaut ist.
    var isVisible: Bool { true }

    /// Welche Ausgabe der Schutzmatrix (V3) die ganze Seite trägt. `nil`: die Seite ist in jedem Zustand erlaubt
    /// (sie zeigt dann selbst die passende Form, z. B. zahlenarm).
    var gatedOutput: GatedOutput? {
        switch self {
        case .energy: return .expenditure
        case .nutrients, .nutrient: return .nutrients
        case .badges: return .badges
        default: return nil
        }
    }
}

// MARK: - Funktionen: je Funktions-ID ein Editor und ein Anker

/// Eine Funktion und ihr verantwortlicher Ort.
struct FunctionRoute: Identifiable, Equatable {
    /// Woher die Eingabe ihren Zusammenhang bekommt (Tag, Mahlzeitenplatz). Einstellungen brauchen keinen.
    enum InputContext: String, Equatable {
        case none, day, daySlot
    }

    /// Wer den Eintrag sehen darf (Schutzmatrix: Normalfall, wenig Appetit, zahlenarm, Schutzfall).
    /// Der Schutz wirkt vor dem Anzeigen: was hier verborgen ist, findet auch die Suche nicht.
    enum Visibility: String, Equatable {
        case always
        /// Nicht im Schutzfall (z. B. Essens-Ideen, Wochenbudget).
        case notInProtection
        /// Nicht im Schutzfall und nicht bei wenig Appetit (Druck durch Optimierung vermeiden).
        case notInProtectionOrLittleAppetite
        /// Nicht in der zahlenarmen Ansicht und nicht im Schutzfall.
        case notWithFewNumbers

        func allows(_ audience: SettingsAudience) -> Bool {
            switch self {
            case .always: return true
            case .notInProtection: return !audience.protection
            case .notInProtectionOrLittleAppetite: return !audience.protection && !audience.littleAppetite
            case .notWithFewNumbers: return !audience.protection && !audience.fewNumbers
            }
        }
    }

    /// Stand der Zeile in Teil C. Nur `built` und `partial` (mit vorhandenem Anker) werden Treffer.
    enum Status: String, Equatable {
        case built, partial, open
    }

    /// Stelle außerhalb des Stammplatzes, die nur verknüpft (kein zweiter Bearbeitungsort).
    enum LinkPlace: String, CaseIterable, Equatable {
        case progressWeekly, progressBody, progressEnergy, logSheet, today, weekPlan

        var title: String { T("plan3.link.\(rawValue)") }
    }

    /// Funktionsnummer aus der Karte (MacroFactor 1–211, E- für eigene Funktionen), damit Karte und Code zusammenpassen.
    let id: String
    /// Schlüssel der Texte.
    let key: String
    /// Bereich, in dem der Bearbeitungsort liegt.
    let area: SettingsIndex.Area
    /// Der eine Bearbeitungsort.
    let editor: SettingsPage
    /// Fester Anker im Bearbeitungsort (Abschnitt), zu dem ein Treffer springt; `nil` = Seitenanfang.
    var anchor: String? = nil
    var links: [LinkPlace] = []
    var context: InputContext = .none
    var visibility: Visibility = .always
    var status: Status = .built
    /// Ausgabe der Schutzmatrix, die dieser Treffer zeigt (V3); `nil` = in jedem Zustand erlaubt.
    var output: GatedOutput? = nil

    /// Zeilen ab F8/F9 tragen ihre Texte unter `own4.idx.`.
    static let own4Keys: Set<String> = [
        "tolerable", "ownFood", "ownDish", "shareFood", "shareDish", "cookedWeight", "dishLink", "fixedMeals",
        "planAhead", "nutrientTargets", "nutrientHistory", "nothingEaten", "dayState", "daySum", "mealSlots",
        "restore", "backupCreate"
    ]

    /// Zeilen aus der Entscheidung vom 30.11.2026 tragen ihre Texte unter `dec5.idx.`.
    static let dec5Keys: Set<String> = ["alcohol", "profileName", "steps", "ahead", "floor", "macroSplit", "dishFromPhoto"]

    private var textPrefix: String {
        if key == DepthSetting.routeKey { return "depth6.idx." }
        if FunctionRoute.dec5Keys.contains(key) { return "dec5.idx." }
        return FunctionRoute.own4Keys.contains(key) ? "own4.idx." : "plan3.idx."
    }
    var title: String { T(textPrefix + key) }
    var keywords: String { T(textPrefix + key + ".k") }
    var path: String { area.path }
    /// Bildschirm-ID des Editors aus C0.
    var screen: ScreenID { editor.screen }

    static func == (lhs: FunctionRoute, rhs: FunctionRoute) -> Bool { lhs.id == rhs.id && lhs.key == rhs.key }

    /// Darf diese Funktion als Zeile oder Treffer erscheinen? Offen nie; sonst Sichtbarkeit und Schutzprüfung.
    func isShown(for audience: SettingsAudience) -> Bool {
        // GP-0370 (P6): keine Uhr-Seite, solange die Uhr-App nicht mitkommt.
        if editor == .watch, !WatchDelivery.isIncluded { return false }
        guard status != .open, screen.isVisible, visibility.allows(audience) else { return false }
        guard let output else { return true }
        return ProtectionGate.display(output, audience.gate) != .hidden
    }

    /// Alle sichtbaren Funktionen mit Bearbeitungsort in Plan, App und Daten, Fortschritt › Körper und Gewicht und
    /// Tagebuch › Darstellung, in der Reihenfolge der Karte (Teil B5, B4, B2). Noch nicht gebaute Funktionen stehen hier
    /// nicht (keine Treffer auf Fehlendes); offene stehen in `openFunctions`.
    static let all: [FunctionRoute] = [
        // App und Daten › Hilfe
        FunctionRoute(id: "E-39", key: "helpCenter", area: .help, editor: .helpCenter),
        // Unterstützung bei Essstörung (`AD-ES`), verknüpft von der Regel E-14 (E-08 ist „verträgliche Speisen“).
        FunctionRoute(id: "E-14", key: "edHelp", area: .help, editor: .edHelp),
        FunctionRoute(id: "199", key: "contact", area: .help, editor: .helpCenter, anchor: "contact", status: .partial),
        FunctionRoute(id: "E-25", key: "sources", area: .help, editor: .sources),
        // Abo (Kern-Abschnitt auf „App und Daten“)
        FunctionRoute(id: "196", key: "subscription", area: .subscription, editor: .appData, output: .purchaseHints),
        // Erinnerungen
        FunctionRoute(id: "E-16", key: "remMeals", area: .reminders, editor: .reminders, status: .partial),
        FunctionRoute(id: "E-16b", key: "remWeight", area: .reminders, editor: .reminders, status: .partial,
                      output: .notifyWeigh),
        // Verbindungen
        FunctionRoute(id: "168", key: "health", area: .connections, editor: .health),
        FunctionRoute(id: "169", key: "healthBodyFat", area: .connections, editor: .health, links: [.progressBody]),
        FunctionRoute(id: "169b", key: "healthWeight", area: .connections, editor: .health),
        FunctionRoute(id: "169c", key: "healthSteps", area: .connections, editor: .health),
        FunctionRoute(id: "168b", key: "healthWrite", area: .connections, editor: .health),
        FunctionRoute(id: "188", key: "watch", area: .connections, editor: .watch, status: .partial),
        FunctionRoute(id: "E-35", key: "widgets", area: .connections, editor: .widgets, status: .partial),
        FunctionRoute(id: "E-18", key: "siri", area: .connections, editor: .siri),
        // Darstellung
        FunctionRoute(id: "24", key: "todayLayout", area: .display, editor: .todayLayout, links: [.today],
                      status: .partial),
        FunctionRoute(id: "E-31", key: "fewNumbers", area: .display, editor: .fewNumbers),
        FunctionRoute(id: "174", key: "units", area: .display, editor: .units),
        FunctionRoute(id: "175", key: "language", area: .display, editor: .appData, status: .partial),
        // Profilname (34, entschieden 30.11.2026): nur die Anrede auf „Heute“, bleibt auf dem iPhone.
        FunctionRoute(id: "34", key: "profileName", area: .display, editor: .profileName),
        // Eintragen (`AD-EIN`): Alkohol erfassen und anzeigen (33, entschieden 30.11.2026), Schalter nur hier (D-33).
        FunctionRoute(id: "33", key: "alcohol", area: .logging, editor: .logSettings, anchor: "alcohol"),
        // Tiefensensor (Test), Entscheidung 2.12.2026: ab Werk aus, Schalter nur hier.
        FunctionRoute(id: "E-T1", key: DepthSetting.routeKey, area: .logging, editor: .logSettings,
                      anchor: DepthSetting.routeKey),
        // Deine Daten
        // F9: eigenes Datenblatt nach A 9 (`AD-DATEN`).
        FunctionRoute(id: "E-42", key: "dataSheet", area: .data, editor: .dataSheet),
        FunctionRoute(id: "G-26", key: "consent", area: .data, editor: .appData),
        // Sicherung (`AD-SICH`) mit „Sicherung erstellen“; „Sicherung einlesen“ ist der eine Import (`AD-SICH-EIN`).
        // „Sicherung einlesen“ zuerst: Suchprobe „Backup“ / „umziehen“ führt zum einen Import.
        FunctionRoute(id: "181", key: "restore", area: .data, editor: .restore, status: .partial),
        FunctionRoute(id: "181b", key: "backupCreate", area: .data, editor: .backup),
        FunctionRoute(id: "178", key: "export", area: .data, editor: .export, status: .partial),
        FunctionRoute(id: "180", key: "deleteAll", area: .data, editor: .appData),
        // Plan › Mein Ziel
        FunctionRoute(id: "10", key: "goal", area: .myGoal, editor: .goalEditor),
        FunctionRoute(id: "133", key: "targets", area: .myGoal, editor: .dailyTargets),
        // F8: „Weitere Nährstoffziele“ in den Tageszielen; frühere Nährstoffziele im Zielverlauf (Filter „Nährstoff“).
        FunctionRoute(id: "92", key: "nutrientTargets", area: .myGoal, editor: .dailyTargets, anchor: "more",
                      output: .nutrients),
        FunctionRoute(id: "93", key: "nutrientHistory", area: .myGoal, editor: .goalHistory, anchor: "nutrients",
                      output: .nutrients),
        FunctionRoute(id: "127", key: "program", area: .myGoal, editor: .program),
        // Verteilung von Eiweiß, Fett und Kohlenhydraten frei wählbar, ohne Diät-Namen (Ersatz für 11, Streich-Liste A).
        FunctionRoute(id: "11", key: "macroSplit", area: .myGoal, editor: .program),
        FunctionRoute(id: "E-41", key: "training", area: .myGoal, editor: .training),
        FunctionRoute(id: "E-28", key: "goalMode", area: .myGoal, editor: .goalMode),
        FunctionRoute(id: "131", key: "goalHistory", area: .myGoal, editor: .goalHistory),
        // Plan › Mein Ziel › Zielberechnung anpassen
        FunctionRoute(id: "129", key: "budget", area: .goalFine, editor: .goalFine, anchor: "budget",
                      visibility: .notInProtection),
        FunctionRoute(id: "138", key: "checkDay", area: .goalFine, editor: .goalFine, anchor: "check",
                      links: [.progressWeekly]),
        FunctionRoute(id: "144", key: "checkParts", area: .goalFine, editor: .goalFine, anchor: "check",
                      links: [.progressWeekly], status: .partial),
        FunctionRoute(id: "142", key: "checkPause", area: .goalFine, editor: .goalFine, anchor: "check"),
        FunctionRoute(id: "123", key: "expStart", area: .goalFine, editor: .goalFine, anchor: "expenditure",
                      links: [.progressEnergy]),
        FunctionRoute(id: "124", key: "expFixed", area: .goalFine, editor: .goalFine, anchor: "expenditure",
                      links: [.progressEnergy]),
        // „Neue Basis ab einem Tag“ gehört zum Abschnitt Verbrauch (wie 123); früher hier als 119 geführt. 119
        // („Trend mit wählbarer Grundlage“) ist offen und steht in `openFunctions`.
        FunctionRoute(id: "123b", key: "expSince", area: .goalFine, editor: .goalFine, anchor: "expenditure"),
        // Entschieden 30.11.2026 (Streich-Kandidaten C und A): sichtbare Schalter mit Erklärung, ab Werk aus.
        FunctionRoute(id: "121", key: "steps", area: .goalFine, editor: .goalFine, anchor: "expenditure",
                      visibility: .notInProtection),
        FunctionRoute(id: "122", key: "ahead", area: .goalFine, editor: .goalFine, anchor: "expenditure"),
        FunctionRoute(id: "12", key: "floor", area: .goalFine, editor: .goalFine, anchor: "floor"),
        FunctionRoute(id: "3", key: "redo", area: .goalFine, editor: .goalFine, anchor: "redo"),
        // Plan › Mein Essen
        FunctionRoute(id: "E-09", key: "weekPlan", area: .myFood, editor: .weekPlan),
        FunctionRoute(id: "E-10", key: "recipes", area: .myFood, editor: .recipes),
        FunctionRoute(id: "E-11", key: "shopping", area: .myFood, editor: .shopping),
        FunctionRoute(id: "E-12", key: "exclusions", area: .myFood, editor: .exclusions, links: [.weekPlan]),
        // F7: Feste Mahlzeiten (`PL-FEST`) und der eine Planungs-Editor (`PL-PLAN`, Suchprobe „Restaurant“).
        FunctionRoute(id: "E-13", key: "fixedMeals", area: .myFood, editor: .fixedMeals),
        FunctionRoute(id: "112", key: "planAhead", area: .myFood, editor: .planMeal, context: .daySlot,
                      status: .partial),
        // F8: Pflege unter Plan (`PL-EIG`), Auswahl über Eintragen (`EI#Meine`). Neu und Ändern in `PL-LM` / `PL-GER`.
        FunctionRoute(id: "68", key: "myFoods", area: .myFood, editor: .myFoods, links: [.logSheet]),
        FunctionRoute(id: "71", key: "ownFood", area: .myFood, editor: .myFoods, anchor: "foods", links: [.logSheet]),
        FunctionRoute(id: "77", key: "ownDish", area: .myFood, editor: .myFoods, anchor: "dishes", links: [.logSheet]),
        FunctionRoute(id: "78", key: "cookedWeight", area: .myFood, editor: .myFoods, anchor: "dishes"),
        FunctionRoute(id: "79", key: "dishLink", area: .myFood, editor: .myFoods, anchor: "dishes", status: .partial),
        // Gericht aus Foto oder Text (80, entschieden 30.11.2026): `PL-EIG` „Neu › Aus Foto oder Text“.
        FunctionRoute(id: "80", key: "dishFromPhoto", area: .myFood, editor: .myFoods, anchor: "dishes"),
        FunctionRoute(id: "76a", key: "shareFood", area: .myFood, editor: .myFoods, anchor: "foods"),
        FunctionRoute(id: "76b", key: "shareDish", area: .myFood, editor: .myFoods, anchor: "dishes"),
        FunctionRoute(id: "E-08", key: "tolerable", area: .myFood, editor: .myFoods, status: .partial),
        // Plan › Mein Essen › Ideen und Plan-Vorlieben
        FunctionRoute(id: "E-07", key: "ideas", area: .foodFine, editor: .foodFine, links: [.today],
                      visibility: .notInProtection, output: .ideas),
        FunctionRoute(id: "E-09b", key: "planPrefs", area: .foodFine, editor: .foodFine, links: [.weekPlan]),
        // Fortschritt › Gewicht: der eine Gewichtseditor (Suchprobe E 4 „früher wiegen“)
        FunctionRoute(id: "G-41", key: "weighIn", area: .weight, editor: .weighIn, context: .day, status: .partial),
        // Fortschritt › Körper
        FunctionRoute(id: "158", key: "measures", area: .body, editor: .bodySettings, status: .partial),
        // Zyklus (166) ist offen, bleibt aber „so wie gebaut“ (A 3): Schalter in den Körper-Einstellungen, ab Werk aus.
        FunctionRoute(id: "166", key: "cycle", area: .body, editor: .bodySettings),
        // Tagebuch › Darstellung
        FunctionRoute(id: "99", key: "diaryView", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "100", key: "diaryHours", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "101", key: "diaryHand", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "104", key: "diaryStrip", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "106", key: "diarySums", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "E-38", key: "mealSlots", area: .diaryDisplay, editor: .diaryDisplay, status: .partial),
        // Tagebuch › Tag und Erfassungsstand (F7). „Fastentag“ findet „Nichts gegessen“ (nur rückblickend, V2);
        // im Schutzfall kein Treffer darauf.
        FunctionRoute(id: "114", key: "nothingEaten", area: .diaryDay, editor: .diaryState, context: .day,
                      visibility: .notInProtection, status: .partial),
        FunctionRoute(id: "E-45", key: "dayState", area: .diaryDay, editor: .diaryState, context: .day,
                      status: .partial),
        FunctionRoute(id: "55", key: "daySum", area: .diaryDay, editor: .diarySum, context: .day)
    ]

    /// Offene Funktionen (Grundsatz A 3): registriert mit ihrem künftigen Editor, aber bis zur Entscheidung des
    /// Inhabers ohne Zeile, ohne Schalter und ohne Suchtreffer. Wo schon Code existiert, bleibt er (nur nicht sichtbar).
    struct OpenFunction: Equatable {
        let id: String
        /// Künftiger Editor laut C (`nil`: kein Editor).
        let screen: ScreenID?
        /// Code existiert schon und ist nur ausgeblendet.
        let hasHiddenCode: Bool
    }

    /// Noch offen (nicht Teil der Entscheidung vom 30.11.2026): Rezeptlink-Import (Frage 4 an den Inhaber). Das Melden
    /// an Open Food Facts (74, 75) und Gemeinschaft/Newsletter (200, 201) sind lokal entschieden (Streich-Liste B):
    /// es bleibt lokal bzw. bei der Hilfe in der App; ein späterer Weg nach außen wäre eine neue Entscheidung.
    static let openFunctions: [OpenFunction] = [
        OpenFunction(id: "79i", screen: .ownDish, hasHiddenCode: false),      // echter Rezeptlink-Import
        OpenFunction(id: "74", screen: nil, hasHiddenCode: false),            // Etiketten an Open Food Facts (Weg d)
        OpenFunction(id: "75", screen: nil, hasHiddenCode: false),            // Produktfehler melden (Weg d)
        OpenFunction(id: "200", screen: nil, hasHiddenCode: false),           // Gemeinschaft
        OpenFunction(id: "201", screen: nil, hasHiddenCode: false)            // Newsletter
    ]

    /// Entschieden am 30.11.2026 (Streich-Kandidaten A und B): nicht in der Form von MacroFactor. GainPlate hat dafür
    /// den genannten Ersatz (eigene Zeile oder Teil einer Seite). Ohne eigenen Schalter und ohne eigenen Suchtreffer.
    struct DecidedFunction: Equatable {
        let id: String
        /// Wo der Ersatz steht (`nil`: entfällt ohne Ersatz, weil es nur ein Rechenweg ist).
        let replacement: ScreenID?
    }

    static let decidedWithoutControl: [DecidedFunction] = [
        DecidedFunction(id: "153", replacement: .diaryCalendar),  // Serien → Kalender zum Nachtragen, ohne Verlust
        DecidedFunction(id: "4", replacement: .body),             // Körperfett aus Bildern → selbst eingetragen (157)
        DecidedFunction(id: "52", replacement: .log),             // nur Kalorien → Eiweiß „unbekannt“ (Schnellwert)
        DecidedFunction(id: "136", replacement: .goalState),      // Diätpausen, Refeeds → Pause und Halten
        DecidedFunction(id: "119", replacement: nil),             // Trend mit wählbarer Grundlage: ein Verfahren
        DecidedFunction(id: "125", replacement: nil),             // Rechenverfahren wählen: ein Verfahren
        DecidedFunction(id: "1", replacement: .start),            // Konto → kein Konto, Kauf über Apple
        DecidedFunction(id: "197", replacement: .start),          // E-Mail und Passwort → kein Konto
        DecidedFunction(id: "181c", replacement: .restore),       // Cloud-Abgleich → verschlüsselte Sicherung als Datei
        DecidedFunction(id: "173", replacement: .health)          // Trainings-App → Apple Health
    ]

    /// Entschieden „später“ (Streich-Liste C): ohne Zeile, ohne Schalter, ohne Suchtreffer (`LaterFunctions`).
    static let laterFunctions: [String] = LaterFunctions.ids

    static func isOpen(_ id: String) -> Bool { openFunctions.contains { $0.id == id } }
    static func isDecidedWithoutControl(_ id: String) -> Bool { decidedWithoutControl.contains { $0.id == id } }
    static func isLater(_ id: String) -> Bool { laterFunctions.contains(id) }
}

// MARK: - Editor → Bildschirm-ID

extension SettingsPage {
    /// Bildschirm-ID aus C0, die dieser Bearbeitungsort ist.
    var screen: ScreenID {
        switch self {
        case .appData: return .appData
        case .helpCenter: return .help
        case .edHelp: return .edHelp
        case .sources: return .sources
        case .reminders: return .reminders
        case .health: return .health
        case .watch: return .watch
        case .widgets: return .widgets
        case .siri: return .siri
        case .todayLayout: return .layout
        case .units: return .units
        case .export: return .export
        case .backup: return .backup
        case .goalEditor: return .goal
        case .dailyTargets, .program: return .dailyTargets
        case .training: return .training
        case .goalMode: return .goalState
        case .goalHistory: return .goalHistory
        case .goalFine: return .goalCalc
        case .weekPlan: return .weekPlan
        case .recipes: return .recipes
        case .shopping: return .shopping
        case .exclusions: return .exclusions
        case .myFoods: return .ownFoods
        case .foodFine: return .ideaPrefs
        case .trackedMeasures, .bodySettings: return .body
        case .diaryDisplay: return .diaryDisplay
        case .fewNumbers: return .fewNumbers
        case .weighIn: return .weighIn
        case .fixedMeals: return .fixedMeals
        case .planMeal: return .planMeal
        case .diaryState: return .diaryState
        case .diarySum: return .diarySum
        case .dataSheet: return .dataSheet
        case .restore: return .restore
        case .profileName: return .profileName
        case .logSettings: return .logSettings
        }
    }

    /// Bearbeitungsort zu einer Bildschirm-ID, wenn es einen in „App und Daten“ bzw. Plan gibt (für Direktlinks).
    static func page(for screen: ScreenID) -> SettingsPage? {
        // `program` und `trackedMeasures` teilen sich die Bildschirm-ID mit einer Hauptseite; die Hauptseite gewinnt.
        let preferred: [SettingsPage] = allCases.filter { $0 != .program && $0 != .trackedMeasures }
        return preferred.first { $0.screen == screen }
    }
}

// MARK: - Direktlinks (nur auf IDs aus C0)

/// `gainplate://open/<ID>`, z. B. `gainplate://open/FS-ABG`. Die Widgets nutzen weiter `gainplate://scan` und
/// `gainplate://today`. Ein gesperrtes oder unbekanntes Ziel öffnet Heute mit einer neutralen Zeile (C4).
enum DeepLink {
    static let openHost = "open"

    enum Resolution: Equatable {
        case open(ScreenID)
        /// Ziel unbekannt, nicht sichtbar oder im aktuellen Zustand gesperrt: Heute mit neutraler Zeile.
        case todayNeutral
    }

    static func url(for screen: ScreenID) -> URL? {
        URL(string: "\(GainWidget.Link.scheme)://\(openHost)/\(screen.rawValue)")
    }

    /// Ziel aus der Adresse, geprüft gegen die Schutzprüfung des aktuellen Zustands.
    static func resolve(_ url: URL, gate: GateState) -> Resolution {
        guard url.scheme == GainWidget.Link.scheme else { return .todayNeutral }
        switch url.host {
        case "scan": return resolve(screen: .camera, gate: gate)
        case "today": return .open(.today)
        case openHost:
            let raw: String = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            guard let screen = ScreenID(rawValue: raw) else { return .todayNeutral }
            return resolve(screen: screen, gate: gate)
        default: return .todayNeutral
        }
    }

    static func resolve(screen: ScreenID, gate: GateState) -> Resolution {
        guard screen.isVisible else { return .todayNeutral }
        if let output = screen.gatedOutput, ProtectionGate.display(output, gate) == .hidden { return .todayNeutral }
        return .open(screen)
    }
}
