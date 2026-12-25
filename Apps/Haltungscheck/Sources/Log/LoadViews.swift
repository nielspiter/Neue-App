import SwiftUI
import PhotoCore

/// Was von einer Übung auf der Stange liegt. Alle Bilder der App (Start, Training, Verlauf, Übungs-Seite, Abschluss)
/// rechnen hier, damit dasselbe Gewicht überall gleich aussieht.
enum LiftLoad {
    /// Gewicht der Stange selbst in der gewählten Einheit; nur bei Langhantel und SZ-Stange.
    static func bar(_ equipment: Equipment, unit: WeightUnit) -> Double {
        switch equipment {
        case .barbell: return unit == .kg ? 20 : 45
        case .ezBar: return unit == .kg ? 10 : 25
        default: return 0
        }
    }

    /// Scheiben je Seite, so wie heute geladen wird; orange ist genau, was seit dem letzten Mal dazukommt.
    static func plates(kg: Double?, previous: Double?, equipment: Equipment, unit: WeightUnit = .current) -> [LoadPlate] {
        guard let kg, kg > 0 else { return [] }
        return LoadBarMath.plates(load: unit.value(kg), previous: previous.map(unit.value), bar: bar(equipment, unit: unit),
                                  sizes: unit.plates, look: unit.kgLookalike)
    }

    /// Was in einem Training je Übung auf der Stange lag, mit dem Bestwert davor als dunklem Teil.
    struct Lifted: Identifiable, Equatable {
        let liftID: String
        let kg: Double?
        let before: Double?
        var id: String { liftID }
        var isMore: Bool {
            guard let kg, let before else { return false }
            return kg > before + 0.01
        }
    }

    /// Je Training die schwersten Sätze der ersten Übungen, verglichen mit allem davor. Ein Durchgang, älteste zuerst.
    static func byWorkout(_ workouts: [Workout]) -> [UUID: [Lifted]] {
        var best: [String: Double] = [:]
        var result: [UUID: [Lifted]] = [:]
        for workout in workouts.sorted(by: { $0.start < $1.start }) {
            var seen = Set<String>()
            var list: [Lifted] = []
            let entries = workout.entries
            for entry in entries where seen.insert(entry.liftID).inserted {
                let sets = LogMath.doneSets(of: entry.liftID, in: entries)
                guard let top = LogMath.bestSet(sets) else { continue }
                let kg = (top.kg ?? 0) > 0 ? top.kg : nil
                list.append(Lifted(liftID: entry.liftID, kg: kg, before: best[entry.liftID]))
                if let kg { best[entry.liftID] = max(best[entry.liftID] ?? 0, kg) }
            }
            result[workout.id] = list
        }
        return result
    }

    /// Neue Bestgewichte in der laufenden Kalenderwoche, für Statistik und Rekorde dieselbe Zählung.
    static func bestsThisWeek(_ workouts: [Workout], now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        let lifted = byWorkout(workouts)
        return workouts.filter { week.contains($0.start) }.reduce(0) { sum, workout in
            sum + (lifted[workout.id] ?? []).filter(\.isMore).count
        }
    }

    /// Bestes Gewicht je Übung mit dem Bestwert davor, schwerste zuerst.
    static func bests(_ workouts: [Workout]) -> [Lifted] {
        var best: [String: Lifted] = [:]
        let lifted = byWorkout(workouts)
        for workout in workouts.sorted(by: { $0.start < $1.start }) {
            for item in lifted[workout.id] ?? [] {
                guard let kg = item.kg, kg > (best[item.liftID]?.kg ?? 0) else { continue }
                best[item.liftID] = item
            }
        }
        return best.values.sorted { a, b in
            (a.kg ?? 0) == (b.kg ?? 0) ? a.liftID < b.liftID : (a.kg ?? 0) > (b.kg ?? 0)
        }
    }

    /// Jede trainierte Übung mit Gewicht einmal, zuletzt trainierte zuerst, so wie sie beim letzten Mal auf der Stange lag.
    static func latest(_ workouts: [Workout]) -> [Lifted] {
        let lifted = byWorkout(workouts)
        var seen = Set<String>()
        var result: [Lifted] = []
        for workout in workouts.sorted(by: { $0.start > $1.start }) {
            for item in lifted[workout.id] ?? [] where item.kg != nil && seen.insert(item.liftID).inserted {
                result.append(item)
            }
        }
        return result
    }

    /// Die eine Übung mit Bild oben in der Übungs-Liste: die zuletzt gesteigerte, sonst die zuletzt trainierte.
    static func lead(_ latest: [Lifted]) -> Lifted? {
        latest.first(where: \.isMore) ?? latest.first
    }
}

/// Ein Bild zum Gewicht einer Übung: bei Langhantel und SZ-Stange die Hantel mit ihren Scheiben, sonst ihr eigenes Gerät.
struct LiftImage: View, Animatable {
    @Environment(\.colorScheme) private var scheme
    let lift: Lift
    let kg: Double?
    var previous: Double?
    let place: LoadPlace
    /// 0 = die neuen Scheiben sind noch draußen, 1 = sie sitzen.
    var seated: Double = 1

    var animatableData: Double {
        get { seated }
        set { seated = newValue }
    }

    var body: some View {
        let drawing = LiftDrawing(lift: lift, kg: kg, previous: previous)
        let colors = LoadColors.of(scheme)
        Canvas { context, size in
            drawing.drawEnd(in: context, size: size, place: place, colors: colors, seated: seated)
        }
        .accessibilityHidden(true)
    }
}

/// Dieselbe Übung angehoben: die ganze Hantel, unter dem Gewicht leicht gebogen. Übungen ohne Langhantel zeigen auch hier ihr Gerät.
struct RaisedImage: View, Animatable {
    @Environment(\.colorScheme) private var scheme
    let lift: Lift
    let kg: Double?
    var previous: Double?
    var bend: Double

    var animatableData: Double {
        get { bend }
        set { bend = newValue }
    }

    var body: some View {
        let drawing = LiftDrawing(lift: lift, kg: kg, previous: previous)
        let colors = LoadColors.of(scheme)
        Canvas { context, size in
            drawing.drawRaised(in: context, size: size, bend: bend, colors: colors)
        }
        .accessibilityHidden(true)
    }
}

/// Die Hantel der Pause: Sie liegt blass da und füllt sich von links nach rechts mit dem, was als Nächstes gehoben wird.
/// Ohne nächsten Satz füllt sich die leere Stange.
struct RestImage: View {
    @Environment(\.colorScheme) private var scheme
    let next: RestNext?
    /// 0 am Anfang der Pause, 1 am Ende.
    let progress: Double

    var body: some View {
        let colors = LoadColors.of(scheme)
        Canvas { context, size in
            var faint = context
            faint.opacity = 0.2
            faint.drawLayer { draw(in: $0, size: size, colors: colors) }
            guard progress > 0 else { return }
            var filled = context
            filled.clip(to: Path(Self.filled(progress, in: size, isWide: isWide)))
            draw(in: filled, size: size, colors: colors)
        }
        .accessibilityHidden(true)
    }

    private var drawing: LiftDrawing? {
        next.map { LiftDrawing(lift: $0.lift, kg: $0.kg, previous: $0.previousKg) }
    }

    private var isWide: Bool { drawing?.isBarbell ?? true }

    private func draw(in context: GraphicsContext, size: CGSize, colors: LoadColors) {
        if let drawing {
            drawing.drawRaised(in: context, size: size, bend: LoadBarMath.bend(kg: drawing.kg ?? 0), colors: colors)
        } else {
            LoadArc(plates: [], bend: 0).draw(in: context, size: size, colors: colors)
        }
    }

    /// Der gefüllte Teil. Schmale Geräte stehen in der Mitte; dort zählt nur ihr eigenes Stück Breite, sonst stünde das Bild lange still.
    static func filled(_ progress: Double, in size: CGSize, isWide: Bool) -> CGRect {
        let width = isWide ? size.width : min(size.width, size.height * 1.3)
        let left = (size.width - width) / 2
        return CGRect(x: 0, y: 0, width: left + width * CGFloat(min(max(progress, 0), 1)), height: size.height)
    }
}

/// Die leere Stange, solange noch nichts eingetragen ist.
struct EmptyBar: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let colors = LoadColors.of(scheme)
        Canvas { context, size in
            LoadArc(plates: [], bend: 0).draw(in: context, size: size, colors: colors)
        }
        .accessibilityHidden(true)
    }
}

extension LoadColors {
    static func of(_ scheme: ColorScheme) -> LoadColors { scheme == .dark ? .dark : .light }
}

/// Wählt zur Übung die passende Zeichnung.
struct LiftDrawing {
    let lift: Lift
    let kg: Double?
    let previous: Double?
    var unit: WeightUnit = .current

    private var gear: Gear { Gear.of(lift, kg: kg) }
    /// Die Hantel reicht über die ganze Breite, alles andere steht in der Mitte.
    var isBarbell: Bool { gear == .barbell }

    func end(place: LoadPlace) -> LoadEnd {
        let sign = unit.symbol.uppercased()
        switch gear {
        case .pin:
            // Das ganze Zusatzgewicht hängt auf einer Seite.
            let plates = LoadBarMath.plates(load: 2 * unit.value(kg ?? 0), previous: previous.map { 2 * unit.value($0) }, bar: 0,
                                            sizes: unit.plates, look: unit.kgLookalike)
            return LoadEnd(plates: plates, place: place, isPin: true, unitText: sign)
        case .disc:
            // Eine Scheibe für das ganze Gewicht: orange ist nur ihr Anteil, der dazukam.
            let share = LoadBarMath.share(load: kg ?? 0, previous: previous)
            return LoadEnd(plates: [LoadPlate(20, fresh: share)], place: place, isMute: true)
        default:
            return LoadEnd(plates: LiftLoad.plates(kg: kg, previous: previous, equipment: lift.equipment, unit: unit), place: place, unitText: sign)
        }
    }

    func drawEnd(in context: GraphicsContext, size: CGSize, place: LoadPlace, colors: LoadColors, seated: Double) {
        switch gear {
        case .barbell, .pin, .disc: end(place: place).draw(in: context, size: size, colors: colors, seated: seated)
        default:
            // Neben einer großen Zahl steht das Gerät ganz rechts, sonst mittig.
            let free = place == .today ? size.width * place.clear : 0
            var aside = context
            aside.translateBy(x: free, y: 0)
            drawGear(in: aside, size: CGSize(width: size.width - free - (free > 0 ? 8 : 0), height: size.height), colors: colors)
        }
    }

    func drawRaised(in context: GraphicsContext, size: CGSize, bend: Double, colors: LoadColors) {
        switch gear {
        case .barbell:
            LoadArc(plates: LiftLoad.plates(kg: kg, previous: previous, equipment: lift.equipment, unit: unit), bend: bend)
                .draw(in: context, size: size, colors: colors)
        case .pin, .disc:
            let high = LoadPlace(size: LoadArc.size, diameter: 190, gap: 14, sleeve: 60)
            end(place: high).draw(in: context, size: size, colors: colors)
        default:
            drawGear(in: context, size: size, colors: colors)
        }
    }

    private func drawGear(in context: GraphicsContext, size: CGSize, colors: LoadColors) {
        let load = unit.value(kg ?? 0)
        GearDrawing(gear: gear, number: load > 0 ? unit.number(kg ?? 0) : nil, load: load, previous: previous.map(unit.value))
            .draw(in: context, size: size, colors: colors)
    }
}

/// Das große Bild einer Seite: Beim Erscheinen gleitet auf die Hülse, was heute dazukommt. Bei reduzierter Bewegung liegt
/// alles sofort da.
struct ArrivingImage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let lift: Lift
    let kg: Double?
    var previous: Double?
    let place: LoadPlace

    @State private var arrived = false

    private var slide: Animation { .spring(response: 0.5, dampingFraction: 0.8) }

    var body: some View {
        LiftImage(lift: lift, kg: kg, previous: previous, place: place, seated: arrived || reduceMotion ? 1 : 0)
            .onAppear {
                guard !arrived else { return }
                withAnimation(reduceMotion ? nil : slide.delay(0.25)) { arrived = true }
            }
            .onChange(of: kg) { old, new in
                // Nur wenn gerade erst etwas dazukommt, gleitet es neu auf.
                guard !reduceMotion, let previous, (old ?? 0) <= previous + 0.01, (new ?? 0) > previous + 0.01 else { return }
                arrived = false
                DispatchQueue.main.async {
                    withAnimation(slide) { arrived = true }
                }
            }
    }
}

/// Die gehobene Hantel im Erfolg: Sie kommt von unten und federt einmal unter dem Gewicht.
struct RisingImage: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let lift: Lift
    let kg: Double?
    var previous: Double?

    @State private var arrived = false

    var body: some View {
        let settled = arrived || reduceMotion
        RaisedImage(lift: lift, kg: kg, previous: previous, bend: LoadBarMath.bend(kg: settled ? kg ?? 0 : 0))
            .offset(y: settled ? 0 : 36)
            .opacity(settled ? 1 : 0)
            .onAppear {
                guard !arrived else { return }
                withAnimation(reduceMotion ? nil : Animation.spring(response: 0.7, dampingFraction: 0.55).delay(0.1)) { arrived = true }
            }
    }
}

/// Beladung einer Seite in Zahlen: „20 + 2,5 + 2,5 kg“, die letzten 2,5 davon neu.
struct SideLoad: Equatable {
    /// Gewicht je Seite, Zuwachs je Seite und Stange in der gewählten Einheit.
    let side: Double
    let plus: Double
    let bar: Double
    /// Die Scheiben einer Seite von innen nach außen, neue mit `fresh` 1.
    let plates: [LoadPlate]

    /// `nil`, wenn die Zahl nicht mit den üblichen Scheiben aufgeht, damit nie eine falsche Beladung dasteht.
    static func of(kg: Double?, previous: Double?, equipment: Equipment, unit: WeightUnit = .current) -> SideLoad? {
        let bar = LiftLoad.bar(equipment, unit: unit)
        guard bar > 0, let kg else { return nil }
        let load = unit.value(kg)
        guard load > bar + 0.01 else { return nil }
        let plates = LoadBarMath.plates(load: load, previous: previous.map(unit.value), bar: bar, sizes: unit.plates)
        let side = plates.reduce(0.0) { $0 + $1.weight }
        guard abs(bar + 2 * side - load) < 0.02 else { return nil }
        let before = previous.map { max(unit.value($0), bar) } ?? load
        return SideLoad(side: side, plus: max(0, load - before) / 2, bar: bar, plates: plates)
    }

    /// „Je Seite 2,5 kg mehr“, überall derselbe Satz; `nil` ohne Zuwachs, ohne Langhantel oder wenn sich das Gewicht nicht laden lässt.
    static func moreText(kg: Double?, previous: Double?, equipment: Equipment, unit: WeightUnit = .current) -> String? {
        guard let load = of(kg: kg, previous: previous, equipment: equipment, unit: unit), load.plus > 0.01 else { return nil }
        return T("plates.more", unit.label(LogMath.kg(load.plus)))
    }
}

/// Kurzer Text „5 kg mehr“ für die Zeile unter einer Stange.
enum LoadText {
    /// „+5“ oder „+2,5“ in der gewählten Einheit, ohne Einheit.
    static func plus(from: Double, to: Double, unit: WeightUnit = .current) -> String {
        "+" + LogMath.kg(unit.value(to) - unit.value(from))
    }

    /// „5 kg“ Unterschied in der gewählten Einheit.
    static func difference(from: Double, to: Double, unit: WeightUnit = .current) -> String {
        unit.label(LogMath.kg(unit.value(to) - unit.value(from)))
    }
}
