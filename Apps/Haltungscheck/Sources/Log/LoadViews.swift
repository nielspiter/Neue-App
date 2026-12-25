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

    /// Scheiben je Seite, so wie heute geladen wird; orange ist, was über dem letzten Mal liegt.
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

/// Dieselbe Übung angehoben: die ganze Hantel, unter dem Gewicht gebogen. In der Pause füllt sie sich von links nach rechts.
/// Übungen ohne Langhantel zeigen auch hier ihr Gerät.
struct RaisedImage: View, Animatable {
    @Environment(\.colorScheme) private var scheme
    let lift: Lift
    let kg: Double?
    var previous: Double?
    var bend: Double
    var progress: Double = 1

    init(lift: Lift, kg: Double?, previous: Double? = nil, bend: Double? = nil, progress: Double = 1) {
        self.lift = lift
        self.kg = kg
        self.previous = previous
        self.bend = bend ?? LoadBarMath.bend(kg: kg ?? 0)
        self.progress = progress
    }

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(bend, progress) }
        set {
            bend = newValue.first
            progress = newValue.second
        }
    }

    var body: some View {
        let drawing = LiftDrawing(lift: lift, kg: kg, previous: previous)
        let colors = LoadColors.of(scheme)
        Canvas { context, size in
            guard progress < 1 else {
                drawing.drawRaised(in: context, size: size, bend: bend, colors: colors)
                return
            }
            // Was noch fehlt, steht blass da.
            var faint = context
            faint.opacity = 0.2
            faint.drawLayer { drawing.drawRaised(in: $0, size: size, bend: bend, colors: colors) }
            guard progress > 0 else { return }
            var filled = context
            filled.clip(to: Path(CGRect(x: 0, y: 0, width: size.width * CGFloat(progress), height: size.height)))
            drawing.drawRaised(in: filled, size: size, bend: bend, colors: colors)
        }
        .accessibilityHidden(true)
    }
}

/// Die leere Stange, solange noch nichts eingetragen ist.
struct EmptyBar: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let colors = LoadColors.of(scheme)
        Canvas { context, size in
            LoadArc(plates: [], bend: 0.16).draw(in: context, size: size, colors: colors)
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

    func end(place: LoadPlace) -> LoadEnd {
        let sign = unit.symbol.uppercased()
        switch gear {
        case .pin:
            // Das ganze Zusatzgewicht hängt auf einer Seite.
            let plates = LoadBarMath.plates(load: 2 * unit.value(kg ?? 0), previous: previous.map { 2 * unit.value($0) }, bar: 0,
                                            sizes: unit.plates, look: unit.kgLookalike)
            return LoadEnd(plates: plates, place: place, isPin: true, unitText: sign)
        case .disc:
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

/// Beladung einer Seite in Zahlen: „Je Seite 25 kg“, davon „+2,5 kg“ neu, „Stange 20 kg“.
struct SideLoad: Equatable {
    /// Gewicht je Seite, Zuwachs je Seite und Stange in der gewählten Einheit.
    let side: Double
    let plus: Double
    let bar: Double
    /// Die Scheiben einer Seite von innen nach außen, zum Vorlesen.
    let plates: [Double]

    /// `nil`, wenn die Zahl nicht mit den üblichen Scheiben aufgeht, damit nie eine falsche Beladung dasteht.
    static func of(kg: Double?, previous: Double?, equipment: Equipment, unit: WeightUnit = .current) -> SideLoad? {
        let bar = LiftLoad.bar(equipment, unit: unit)
        guard bar > 0, let kg else { return nil }
        let load = unit.value(kg)
        guard load > bar + 0.01 else { return nil }
        let plates = LoadBarMath.plates(load: load, previous: previous.map(unit.value), bar: bar, sizes: unit.plates)
        let side = plates.reduce(0.0) { $0 + $1.weight }
        guard abs(bar + 2 * side - load) < 0.02 else { return nil }
        return SideLoad(side: side, plus: plates.reduce(0.0) { $0 + $1.weight * $1.fresh }, bar: bar, plates: plates.map(\.weight))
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
