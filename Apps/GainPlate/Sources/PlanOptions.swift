import Foundation

// Entscheidung des Inhabers vom 30.11.2026 (Streich-Kandidaten, Abschnitt C): Funktionen, die jetzt gebaut und nach dem
// Kaskaden-Prinzip eingeordnet werden. Hier nur die Regeln ohne Ansicht, damit Tests sie festhalten:
// - 7 Trainingserfahrung (Ebene 1, Fragebogen): nur, weil die Antwort den Plan sichtbar ändert.
// - 121 Schritte berücksichtigen, 122 Ziel vorausdenken (Ebene 3, `PL-ZB#Verbrauch`): sichtbare Schalter, ab Werk aus.
// - 34 Profilname (Ebene 3, `AD-NAME`): bleibt auf dem iPhone.
// - 164 Vorher-nachher-Bild (Ebene 2, `FS-KOE#Fotos`): Vergleich lokal, Teilen nur über eine ausdrückliche Handlung.
// - 155 Kleines Spiel: nur „später“ vorgemerkt, nicht gebaut (`LaterFunctions`).

/// Trainingserfahrung (MacroFactor Nr. 7). Die Antwort ändert sichtbar Eiweiß je kg und, wenn Muskeln Teil des Ziels sind,
/// Überschuss und Tempo. „Unter 2 Jahre“ ist der bisherige Standard; ohne Antwort bleibt alles wie bisher.
enum TrainingExperience: String, CaseIterable, Identifiable {
    /// Kein Krafttraining.
    case noLifting = "none"
    /// Neu im Krafttraining (unter einem Jahr): Muskeln wachsen am Anfang schneller.
    case beginner = "new"
    /// Ein bis zwei Jahre (bisheriger Standard).
    case intermediate = "some"
    /// Mehr als zwei Jahre: langsamer zunehmen, damit weniger Fett dazukommt.
    case experienced

    var id: String { rawValue }

    struct Effect: Equatable {
        var proteinPerKg: Double
        var surplusDelta: Double
        var paceDelta: Double
    }

    /// Bisheriger Standard (ohne Frage): 1,8 g Eiweiß je kg, keine Änderung an Überschuss und Tempo.
    /// Quelle für 1,8 g/kg (Messlatte Nr. 38, `NumberSources`): Mitte der Spanne 1,4–2,0 g/kg/Tag in Jäger R, Kerksick CM,
    /// Campbell BI et al. ISSN Position Stand: protein and exercise. J Int Soc Sports Nutr. 2017;14:20.
    /// doi:10.1186/s12970-017-0177-8 (PMC5477153), Position 2: „1.4–2.0 g protein/kg body weight/day“. Knapp über dem
    /// Knickpunkt 1,62 g/kg/Tag (95-%-KI 1,03–2,20) in Morton RW et al. Br J Sports Med. 2018;52(6):376–384.
    /// doi:10.1136/bjsports-2017-097608 (PMC5867436).
    static let baseline = Effect(proteinPerKg: 1.8, surplusDelta: 0, paceDelta: 0)

    static func effect(_ experience: TrainingExperience?, goal: GainPlan.Goal) -> Effect {
        // Beim reinen Zunehmen („gain“) ändert die Erfahrung nur das Eiweiß.
        let builds: Bool = goal.buildsMuscle
        guard let experience else { return baseline }
        switch experience {
        case .noLifting:
            // 1,6 g/kg (Messlatte Nr. 38): unterer Teil der Spanne 1,4–2,0 g/kg/Tag (Jäger et al. 2017, oben) und nicht
            // über dem, was die EFSA für Erwachsene als sicher einstuft: EFSA NDA Panel. Scientific Opinion on Dietary
            // Reference Values for protein. EFSA Journal 2012;10(2):2557. doi:10.2903/j.efsa.2012.2557, PRI 0,83 g/kg/Tag,
            // „In adults an intake of twice the PRI is considered safe.“ (2 × 0,83 ≈ 1,66). Ohne Krafttraining fehlt der
            // Reiz, für den die höheren Werte gelten; darum die vorsichtigere Stufe.
            return Effect(proteinPerKg: 1.6, surplusDelta: 0, paceDelta: 0)
        case .beginner:
            // +50 kcal und +0,05 kg/Woche (Messlatte Nr. 38): Richtung aus Iraki J, Fitschen P, Espinar S, Helms E.
            // Nutrition Recommendations for Bodybuilders in the Off-Season: A Narrative Review. Sports (Basel).
            // 2019;7(7):154. doi:10.3390/sports7070154 (PMC6680710): Einsteiger/Fortgeschrittene ~10–20 % über dem Erhalt
            // und ~0,25–0,5 % Körpergewicht je Woche, Erfahrene ~5–10 %. Die Größe der Schritte ist eine eigene
            // Festlegung: bewusst klein (zusammen mit −75 kcal 125 kcal Abstand, bei 2.500 kcal Erhalt der kleinste
            // Unterschied dort), damit der Plan nur leicht verschoben wird.
            return Effect(proteinPerKg: 1.8, surplusDelta: builds ? 50 : 0, paceDelta: builds ? 0.05 : 0)
        case .experienced:
            // −75 kcal und −0,05 kg/Woche (Messlatte Nr. 38): Iraki et al. 2019 (siehe `.beginner`): „Advanced
            // bodybuilders should be more conservative with the caloric surplus and weekly weight gain.“ Größe: eigene
            // Festlegung, vorsichtig klein (siehe `.beginner`).
            // 2,0 g/kg: oberes Ende der Spanne 1,4–2,0 g/kg/Tag in Jäger R, Kerksick CM, Campbell BI et al. International
            // Society of Sports Nutrition Position Stand: protein and exercise. J Int Soc Sports Nutr. 2017;14:20.
            // doi:10.1186/s12970-017-0177-8 (PMC5477153), Position 2. Liegt im 95-%-Konfidenzintervall 1,03–2,20
            // (Knickpunkt 1,62 g/kg/Tag) aus Morton RW, Murphy KT, McKellar SR et al. Br J Sports Med.
            // 2018;52(6):376–384. doi:10.1136/bjsports-2017-097608 (PMC5867436).
            return Effect(proteinPerKg: 2.0, surplusDelta: builds ? -75 : 0, paceDelta: builds ? -0.05 : 0)
        case .intermediate:
            return baseline
        }
    }

    /// Satz für den Plan (nur, wenn die Antwort etwas geändert hat), sonst `nil`.
    static func planNoteKey(_ raw: String?, goal: GainPlan.Goal) -> String? {
        guard let experience = TrainingExperience(rawValue: raw ?? "") else { return nil }
        guard effect(experience, goal: goal) != baseline else { return nil }
        let builds: Bool = goal.buildsMuscle
        switch experience {
        case .noLifting: return "dec5.exp.note.none"
        case .beginner: return builds ? "dec5.exp.note.new" : nil
        case .experienced: return builds ? "dec5.exp.note.experienced" : "dec5.exp.note.experienced.gain"
        case .intermediate: return nil
        }
    }
}

/// „Schritte berücksichtigen“ (121): die Formel-Schätzung des Verbrauchs nimmt die Aktivität aus dem Schnitt der Schritte
/// der letzten 14 Tage (Apple Health) statt aus dem Fragebogen. Nie eine Kalorien-Gutschrift je Tag, im Schutzfall nie.
enum StepsActivity {
    static let averageKey = "gain.steps.average"
    static let averageDateKey = "gain.steps.averageDate"
    /// So lange gilt ein gemerkter Schnitt (danach wird neu gelesen).
    static let maxAgeDays = 3.0
    static let days = 14

    /// Aktivitätsfaktor aus dem Schnitt der Schritte am Tag.
    static func factor(averageSteps: Double) -> Double {
        switch averageSteps {
        case ..<5_000: return 1.35
        case ..<7_500: return 1.5
        case ..<10_000: return 1.65
        case ..<12_500: return 1.75
        default: return 1.85
        }
    }

    /// Faktor, wenn der Schalter an ist, Schritte bekannt sind und kein Schutzfall besteht; sonst `nil` (Fragebogen gilt).
    static func factor(settings: ExpenditureSettings, plan: GainPlan?, averageSteps: Double?) -> Double? {
        guard settings.countsSteps, !Protection(plan: plan).isActive else { return nil }
        guard let average = averageSteps, average > 0, average.isFinite else { return nil }
        return factor(averageSteps: average)
    }

    /// Gemerkter Schnitt (nur auf dem iPhone), wenn er nicht älter als `maxAgeDays` ist.
    static func stored(defaults: UserDefaults = .standard, now: Date = .now) -> Double? {
        let value: Double = defaults.double(forKey: averageKey)
        let stamp: Double = defaults.double(forKey: averageDateKey)
        guard value > 0, stamp > 0, now.timeIntervalSince1970 - stamp <= maxAgeDays * 86_400 else { return nil }
        return value
    }

    static func store(_ average: Double?, defaults: UserDefaults = .standard, now: Date = .now) {
        guard let average, average > 0 else {
            defaults.removeObject(forKey: averageKey)
            defaults.removeObject(forKey: averageDateKey)
            return
        }
        defaults.set(average, forKey: averageKey)
        defaults.set(now.timeIntervalSince1970, forKey: averageDateKey)
    }
}

/// „Ziel vorausdenken“ (122): Beim Zunehmen steigt der Verbrauch mit dem Gewicht. Ist der Schalter an, plant ein Vorschlag
/// zum Erhöhen den Anstieg für die nächsten vier Wochen schon ein (10 kcal je kg Grundumsatz × Aktivität), statt erst
/// nach dem nächsten Abgleich nachzuziehen. Meist 10 bis 40 kcal. Nie beim Halten oder Definieren.
enum GoalAnticipation {
    static let weeksAhead = 4.0
    /// Grundumsatz steigt nach Mifflin-St Jeor um 10 kcal je kg.
    static let kcalPerKg = 10.0

    static func kcal(plan: GainPlan) -> Double {
        guard plan.currentPhase == .gain, plan.weeklyGainKg > 0 else { return 0 }
        let raw: Double = plan.weeklyGainKg * weeksAhead * kcalPerKg * plan.activityFactor
        return (raw / 10).rounded() * 10
    }
}

/// Profilname (34): nur für die Anrede auf „Heute“, liegt nur auf dem iPhone und geht mit der Sicherung mit
/// (Schlüssel unter „gain.“), nie an die Auswertung.
enum ProfileName {
    static let storageKey = "gain.profile.name"
    static let maxLength = 30

    /// Bereinigt: ohne Leerraum am Rand, höchstens `maxLength` Zeichen; leer = kein Name.
    static func clean(_ raw: String) -> String {
        let trimmed: String = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.prefix(maxLength))
    }

    static func current(defaults: UserDefaults = .standard) -> String {
        clean(defaults.string(forKey: storageKey) ?? "")
    }
}

/// Vorher-nachher-Bild (164): erstes und letztes Fortschrittsfoto als ein Bild, erstellt auf dem iPhone. Gewicht steht
/// nur darauf, wenn die Person es ausdrücklich wählt. Geteilt wird nur über „Teilen“ mit Vorschau (Datenweg d).
enum BeforeAfter {
    /// Gibt es ein Paar (mindestens zwei Fotos an verschiedenen Tagen)?
    static func pair<Photo>(_ photos: [Photo], date: (Photo) -> Date,
                            calendar: Calendar = .current) -> (before: Photo, after: Photo)? {
        let sorted: [Photo] = photos.sorted { date($0) < date($1) }
        guard let first = sorted.first, let last = sorted.last else { return nil }
        guard !calendar.isDate(date(first), inSameDayAs: date(last)) else { return nil }
        return (first, last)
    }

    /// Darf das Bild erstellt und geteilt werden? Nie im Schutzfall (V3 `bodyCompare`, `enableBeforeAfter`).
    static func allowed(_ gate: GateState) -> Bool {
        ProtectionGate.shows(.bodyCompare, gate) && ProtectionGate.mayTrigger(.enableBeforeAfter, gate)
    }

    /// Darf das Gewicht ins Bild? Nur wenn das Bild erlaubt ist und der Zustand Zahlen zeigt (nicht zahlenarm, V3
    /// `bodyCompare`). Sonst gibt es den Schalter gar nicht.
    static func showsWeight(_ gate: GateState) -> Bool {
        allowed(gate) && ProtectionGate.showsNumbers(.bodyCompare, gate)
    }
}

/// Entschieden, aber bewusst später (Streich-Kandidaten C): ohne Zeile, ohne Schalter, ohne Suchtreffer.
enum LaterFunctions {
    /// 155 Kleines Spiel als Belohnung: später; nicht an Körperwerte gekoppelt.
    static let ids: [String] = ["155"]
}
