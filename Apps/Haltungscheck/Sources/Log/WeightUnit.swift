import Foundation

/// Gewichts-Einheit für Anzeige und Eingabe (Ich → Einheit). Gespeichert wird immer in kg, alte Daten bleiben unverändert;
/// umgerechnet wird nur beim Zeigen und beim Eintippen. Alle Stellen, die ein Gewicht zeigen, gehen über diesen Helfer.
enum WeightUnit: String, CaseIterable, Identifiable {
    case kg, lb

    var id: String { rawValue }

    static let storageKey = "setfolio.unit"
    /// 1 lb = 0,45359237 kg (internationale Definition).
    static let kgPerPound = 0.45359237

    /// Voreinstellung: lb nur in Ländern, die im Studio in Pfund rechnen (USA, Liberia, Myanmar), sonst kg.
    static func regionDefault(_ locale: Locale = .current) -> WeightUnit {
        let region = locale.region?.identifier ?? ""
        return ["US", "LR", "MM"].contains(region) ? .lb : .kg
    }

    /// Voreinstellung ohne eigene Wahl: die der Region. Bei Bildschirmfotos (`-seedDemo YES`) immer kg, damit die
    /// Fotos aller Sprachen gleich bleiben, egal welche Region der Simulator hat (lb gezielt mit `-setfolio.unit lb`).
    static var defaultUnit: WeightUnit {
        UserDefaults.standard.bool(forKey: "seedDemo") ? .kg : regionDefault()
    }

    /// Gewählte Einheit (lokal in UserDefaults), ohne Wahl die Voreinstellung.
    static var current: WeightUnit {
        UserDefaults.standard.string(forKey: storageKey).flatMap(WeightUnit.init(rawValue:)) ?? defaultUnit
    }

    /// Kürzel „kg“ oder „lb“ (Spaltenkopf, Tabelle).
    var symbol: String {
        switch self {
        case .kg: return T("set.col.kg")
        case .lb: return T("set.col.lb")
        }
    }

    // MARK: Umrechnen

    /// kg → Zahl in dieser Einheit. lb auf 0,01 genau, damit eingetippte Werte unverändert zurückkommen.
    func value(_ kg: Double) -> Double {
        switch self {
        case .kg: return kg
        case .lb: return (kg / Self.kgPerPound * 100).rounded() / 100
        }
    }

    /// Zahl in dieser Einheit → kg (zum Speichern).
    func kilograms(from value: Double) -> Double {
        switch self {
        case .kg: return value
        case .lb: return value * Self.kgPerPound
        }
    }

    // MARK: Anzeigen

    /// Zahl ohne Einheit: kg wie bisher („62,5“), lb auf 0,5 gerundet („135“, „132,5“).
    func number(_ kg: Double) -> String {
        switch self {
        case .kg: return LogMath.kg(kg)
        case .lb: return LogMath.kg((value(kg) * 2).rounded() / 2)
        }
    }

    /// Fertige Zahl mit Einheit an eine Zahl hängen: „60 kg“, „135 lb“.
    func label(_ number: String) -> String {
        switch self {
        case .kg: return T("volume.kg", number)
        case .lb: return T("volume.lb", number)
        }
    }

    /// Gewicht mit Einheit: „60 kg“, „135 lb“.
    func format(_ kg: Double) -> String {
        label(number(kg))
    }

    /// Gewicht mit Einheit auf ganze Zahlen gerundet (geschätztes Maximum): „103 kg“, „227 lb“.
    func formatWhole(_ kg: Double) -> String {
        label(LogMath.kg(value(kg).rounded()))
    }

    /// Volumen kurz: „4.250 kg“ / „12,3 t“ bzw. „9.370 lb“ / „27,1k lb“.
    func volume(_ kg: Double) -> String {
        switch self {
        case .kg:
            return kg >= 10_000 ? T("volume.t", (kg / 1000).oneDecimal) : T("volume.kg", kg.rounded().whole)
        case .lb:
            let pounds = kg / Self.kgPerPound
            return pounds >= 20_000 ? T("volume.klb", (pounds / 1000).oneDecimal) : T("volume.lb", pounds.rounded().whole)
        }
    }

    /// Bewegtes Gewicht eines Trainings, in dieser Einheit auf ganze Zahlen gerundet. Alle Summen zählen diese Werte
    /// zusammen, damit Tage, Wochen und das Ganze auf jeder Seite zusammenpassen.
    func moved(_ kg: Double) -> Double {
        switch self {
        case .kg: return kg.rounded()
        case .lb: return (kg / Self.kgPerPound).rounded()
        }
    }

    /// Summe über mehrere Trainings, in dieser Einheit.
    func moved(_ workouts: [Workout]) -> Double {
        workouts.reduce(0.0) { $0 + moved($1.volume) }
    }

    /// „25.658 kg“ aus einem schon gerundeten Wert, immer ausgeschrieben.
    func movedText(_ value: Double) -> String { label(value.whole) }

    // MARK: Eingabe

    /// Schritt der − und + Knöpfe: in kg die Steigerung der Übung (wie bisher), in lb immer 5.
    func step(kgIncrement: Double) -> Double {
        self == .kg ? kgIncrement : 5
    }

    /// Gewicht nach dem Steigern-Hinweis: kg + Steigerung bzw. in lb auf 0,5 gerundet plus 5 lb.
    func increased(_ kg: Double, kgIncrement: Double) -> Double {
        switch self {
        case .kg: return kg + kgIncrement
        case .lb: return self.kilograms(from: (value(kg) * 2).rounded() / 2 + step(kgIncrement: kgIncrement))
        }
    }

    /// Aufwärmsätze in dieser Einheit gerechnet (lb: Stange 45 lb bzw. SZ 25 lb, Schritt 5 lb), gespeichert in kg.
    func warmupSets(workKg: Double, ezBar: Bool, kgIncrement: Double) -> [LoggedSet] {
        switch self {
        case .kg:
            return LogMath.warmupSets(workKg: workKg, bar: ezBar ? 10 : 20, step: kgIncrement)
        case .lb:
            let sets = LogMath.warmupSets(workKg: value(workKg), bar: ezBar ? 25 : 45, step: 5)
            return sets.map { set in
                var converted = set
                converted.kg = set.kg.map { self.kilograms(from: $0) }
                return converted
            }
        }
    }

    // MARK: Scheibenrechner (Werte in dieser Einheit)

    /// Übliche Stangen: kg 20/15/10, lb 45/35/25/15.
    var bars: [Double] {
        switch self {
        case .kg: return [20, 15, 10]
        case .lb: return [45, 35, 25, 15]
        }
    }

    /// Übliche Scheiben, schwerste zuerst: kg wie bisher, lb 45/35/25/10/5/2,5.
    var plates: [Double] {
        switch self {
        case .kg: return LogMath.standardPlates
        case .lb: return [45, 35, 25, 10, 5, 2.5]
        }
    }

    /// Schritt und Obergrenze des Zielgewichts im Scheibenrechner.
    var plateStep: Double { self == .kg ? 2.5 : 5 }
    var plateMax: Double { self == .kg ? 400 : 900 }

    /// Gleich große kg-Scheibe für Farbe und Größe der Zeichnung (45 lb ≈ 20 kg usw.).
    func kgLookalike(_ plate: Double) -> Double {
        guard self == .lb else { return plate }
        switch plate {
        case 45: return 20
        case 35: return 15
        case 25: return 10
        case 10: return 5
        case 5: return 2.5
        default: return 1.25
        }
    }
}
