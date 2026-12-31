import SwiftUI
import SwiftData
import PhotoCore

/// GP-0083 (D253, Stufe 2): „Gewicht eintragen“ mit großem Gewichtsfeld und −/+ 0,1-Knöpfen. Der letzte Wert ist
/// vorbelegt, die Einheit kommt aus dem Profil (`Units.mass`), ein neuer Eintrag lässt sich über die eine
/// Rückgängig-Leiste (`UndoBar`, D199/D216) zurücknehmen. Es gibt kein neues Datenmodell: gespeichert wird wie bisher
/// eine `WeightEntry` in kg. Nur Anzeige und Eintragen: kein Ziel, keine Wertung, keine Veränderung zum Vorwert.
/// Die Logik steht in reinen Funktionen (rechnen in der angezeigten Einheit, auf 0,1 gerundet), damit sie ohne
/// Bildschirm prüfbar ist.
enum Z2WeightEntry {
    /// Schrittweite der −/+ Knöpfe in der angezeigten Einheit (kg oder lb).
    static let step: Double = 0.1
    /// Startwert in kg ohne Vorwert (Wiegung, Plan-Startgewicht): ein neutraler Mittelwert, kein Ziel.
    static let defaultKg: Double = 70
    /// Erlaubter Bereich in kg (wie der bisherige Regler).
    static let kgRange: ClosedRange<Double> = 35...200

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus `SurfaceStyle.isStage2`, nie aus dem rohen Schalter.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Erlaubter Bereich in der angezeigten Einheit, auf 0,1 gerundet.
    static func displayRange(_ unit: Units.Mass = Units.mass) -> ClosedRange<Double> {
        round1(Units.displayMass(kgRange.lowerBound, unit))...round1(Units.displayMass(kgRange.upperBound, unit))
    }

    /// Eine Nachkommastelle.
    static func round1(_ value: Double) -> Double { (value * 10).rounded() / 10 }

    /// Wert in den erlaubten Bereich und auf 0,1 (angezeigte Einheit).
    static func clampedDisplay(_ value: Double, _ unit: Units.Mass = Units.mass) -> Double {
        let range = displayRange(unit)
        guard value.isFinite else { return round1(Units.displayMass(defaultKg, unit)) }
        return min(max(round1(value), range.lowerBound), range.upperBound)
    }

    /// Vorbelegung in kg: der letzte Wert (auf 0,1 der angezeigten Einheit gerundet); ohne brauchbaren Vorwert
    /// (fehlt, 0, unendlich) der neutrale Startwert 70 kg.
    static func startKg(last: Double?, _ unit: Units.Mass = Units.mass) -> Double {
        let base: Double = (last.map { $0.isFinite && $0 > 0 } ?? false) ? (last ?? defaultKg) : defaultKg
        return Units.kg(fromDisplay: clampedDisplay(Units.displayMass(base, unit), unit), unit)
    }

    /// Ein Schritt (`direction` +1 oder −1) in der angezeigten Einheit: ±0,1, auf eine Nachkommastelle gerundet, in den Grenzen.
    static func stepped(kg: Double, direction: Int, _ unit: Units.Mass = Units.mass) -> Double {
        let shown: Double = clampedDisplay(Units.displayMass(kg, unit), unit)
        let next: Double = clampedDisplay(shown + (direction >= 0 ? step : -step), unit)
        return Units.kg(fromDisplay: next, unit)
    }

    /// Geht ein Schritt in diese Richtung noch? (Knopf sperren an den Grenzen.)
    static func canStep(kg: Double, direction: Int, _ unit: Units.Mass = Units.mass) -> Bool {
        let shown: Double = clampedDisplay(Units.displayMass(kg, unit), unit)
        let range = displayRange(unit)
        return direction >= 0 ? shown < range.upperBound : shown > range.lowerBound
    }

    /// Zahl im Feld: eine Nachkommastelle in der Sprache des Geräts („72,5“ / „72.5“).
    static func fieldText(kg: Double, _ unit: Units.Mass = Units.mass, locale: Locale = .current) -> String {
        Units.number(clampedDisplay(Units.displayMass(kg, unit), unit), decimals: 1, signed: false, locale: locale)
    }

    /// Wert zum Speichern in kg (wie `Units.storedKg`: auf 0,1 der angezeigten Einheit gerundet).
    static func storedKg(kg: Double, _ unit: Units.Mass = Units.mass) -> Double {
        Units.storedKg(fromDisplay: clampedDisplay(Units.displayMass(kg, unit), unit), unit)
    }

    /// Eintragen: legt die Wiegung an. In Stufe 2 steht danach in der einen Leiste „Rückgängig“; das nimmt die Wiegung
    /// wieder weg. Außerhalb von Stufe 2 bleibt alles wie bisher (keine Leiste).
    @discardableResult
    static func saveNew(date: Date, kg: Double, in context: ModelContext, defaults: UserDefaults = .standard,
                        fallback: Bool = SurfaceStyle.stage2Default, bar: UndoBar = .shared, now: Date = Date()) -> WeightEntry {
        let entry = WeightEntry(date: date, kg: kg)
        let service = EntryService(context: context)
        service.addAndSave(entry)
        if isOn(defaults: defaults, fallback: fallback) {
            bar.show(.added, text: T("z2.weight.saved"), now: now, undo: { ctx in
                EntryService(context: ctx).removeAndSave(entry)
            })
        }
        return entry
    }

    /// GP-0128 (D290): Speichern mit ehrlichem Fehlerweg. Wirft `context.save()`, wird die Ablage zurückgesetzt und es kommt
    /// `.failed` zurück (die Ansicht zeigt dann „Konnte nicht gespeichert werden“ mit „Nochmal“; Zahl und Datum bleiben im
    /// Blatt stehen). „Nochmal“ ruft dieselbe Funktion erneut auf. Bei Erfolg wie `saveNew` / `saveChange` (mit „Rückgängig“).
    /// `save` ist nur für Tests austauschbar.
    static func commit(existing: WeightEntry?, date: Date, kg: Double, in context: ModelContext,
                       defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default,
                       bar: UndoBar = .shared, now: Date = Date(),
                       save: (ModelContext) throws -> Void = { try $0.save() }) -> Z2SaveState {
        let oldKg: Double? = existing?.kg
        let oldDate: Date? = existing?.date
        var created: WeightEntry?
        let state = Z2SaveGuard.attempt({
            if let existing {
                existing.kg = kg
                existing.date = date
            } else {
                let entry = WeightEntry(date: date, kg: kg)
                context.insert(entry)
                created = entry
            }
            try save(context)
        }, cleanUp: {
            context.rollback()
            if let existing, let oldKg, let oldDate {
                existing.kg = oldKg
                existing.date = oldDate
            }
            created = nil
        })
        guard state == .saved, isOn(defaults: defaults, fallback: fallback) else { return state }
        if let existing, let oldKg, let oldDate {
            bar.show(.changed, text: T("z2.weight.changed"), mergeKey: AnyHashable(existing.persistentModelID), now: now, undo: { ctx in
                existing.kg = oldKg
                existing.date = oldDate
                SaveTrouble.save(ctx)
            })
        } else if let created {
            bar.show(.added, text: T("z2.weight.saved"), now: now, undo: { ctx in
                EntryService(context: ctx).removeAndSave(created)
            })
        }
        return state
    }

    /// Berichtigen einer vorhandenen Wiegung: in Stufe 2 mit „Rückgängig“ (Wert und Datum wie vorher).
    static func saveChange(_ entry: WeightEntry, date: Date, kg: Double, in context: ModelContext,
                           defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default,
                           bar: UndoBar = .shared, now: Date = Date()) {
        let oldKg: Double = entry.kg
        let oldDate: Date = entry.date
        EntryService(context: context).saveWeight(existing: entry, date: date, kg: kg)
        if isOn(defaults: defaults, fallback: fallback) {
            bar.show(.changed, text: T("z2.weight.changed"), mergeKey: AnyHashable(entry.persistentModelID), now: now, undo: { ctx in
                entry.kg = oldKg
                entry.date = oldDate
                SaveTrouble.save(ctx)
            })
        }
    }
}

/// Das große Gewichtsfeld: Zahl mit Einheit, links „−“, rechts „+“ (je 0,1). Tippflächen mindestens 44 pt, wächst mit der
/// Schrift, bei größter Schrift stehen Zahl und Knöpfe untereinander.
struct Z2WeightField: View {
    @Binding var kg: Double
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var tapSide: CGFloat = 52
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize: CGFloat = 60

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var unit: Units.Mass { Units.mass }
    private var stacked: Bool { Z2XxlLayout.stacked(for: typeSize, stage2: true) }
    private var side: CGFloat { stacked ? min(max(tapSide, 44), 88) : max(tapSide, 44) }
    private var text: String { Z2WeightEntry.fieldText(kg: kg, unit) }

    var body: some View {
        Group {
            if stacked {
                VStack(spacing: style.spacing.m) {
                    number
                    HStack(spacing: style.spacing.l) { minus; plus }
                }
            } else {
                HStack(spacing: style.spacing.m) {
                    minus
                    number.frame(maxWidth: .infinity)
                    plus
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var number: some View {
        HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
            Text(text)
                .font(.system(size: numberSize, weight: .bold))
                .monospacedDigit()
                .lineLimit(stacked ? nil : 1)
                .minimumScaleFactor(stacked ? 1 : 0.5)
                .contentTransition(.numericText(value: kg))
            Text(Units.massSymbol)
                .font(.title2.weight(.semibold))
                .foregroundStyle(Color.surfaceSecondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("z2.weight.field.a11y", text, Units.massSymbol))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: move(1)
            case .decrement: move(-1)
            @unknown default: break
            }
        }
    }

    private var minus: some View { stepButton(symbol: "minus", direction: -1, label: T("z2.weight.less", Units.massSymbol)) }
    private var plus: some View { stepButton(symbol: "plus", direction: 1, label: T("z2.weight.more", Units.massSymbol)) }

    private func stepButton(symbol: String, direction: Int, label: String) -> some View {
        Button { move(direction) } label: {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .frame(width: side, height: side)
                .background(style.cardBorder.color, in: Circle())
                .foregroundStyle(style.primaryText.color)
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .disabled(!Z2WeightEntry.canStep(kg: kg, direction: direction, unit))
        .accessibilityLabel(label)
    }

    private func move(_ direction: Int) {
        guard Z2WeightEntry.canStep(kg: kg, direction: direction, unit) else { return }
        Haptics.tick()
        Z2Motion.change(.snappy) { kg = Z2WeightEntry.stepped(kg: kg, direction: direction, unit) }
    }
}
