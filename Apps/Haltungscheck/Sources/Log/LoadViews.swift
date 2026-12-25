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

    /// Scheiben je Seite: dunkel das letzte Mal, orange was dazukommt. Ohne Gewicht bleibt die Stange leer.
    static func plates(kg: Double?, previous: Double?, equipment: Equipment, unit: WeightUnit = .current) -> [LoadPlate] {
        guard let kg, kg > 0 else { return [] }
        return LoadBarMath.plates(load: unit.value(kg), previous: previous.map(unit.value), bar: bar(equipment, unit: unit),
                                  sizes: unit.plates, look: unit.kgLookalike)
    }

    /// Biegung: mit Gewicht nach der Last, sonst nach den Wiederholungen gegenüber dem Ziel.
    static func bend(kg: Double?, reps: Int? = nil, target: Int? = nil) -> Double {
        if let kg, kg > 0 { return LoadBarMath.bend(kg: kg) }
        guard reps != nil, target != nil else { return 0.10 }
        return 0.5 * MotionArc.height(reps: reps, target: target)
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

    /// Hauptübung eines Trainings: die erste mit Gewicht, wie sie in der Routine steht. Nicht die größte Steigerung,
    /// sonst stünde derselbe Trainingstag jedes Mal für eine andere Übung.
    static func main(_ lifted: [Lifted]) -> Lifted? {
        lifted.first { ($0.kg ?? 0) > 0 } ?? lifted.first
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

    /// Hat dieses Training den Bestwert aufgestellt, der bis heute gilt? Nur dann steht im Verlauf eine Stange.
    static func isStillBest(_ item: Lifted, in bests: [Lifted]) -> Bool {
        item.isMore && bests.contains(item)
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

    /// Stufen der Übungs-Seite: letzte Trainings mit Gewicht, jede Stufe mit dem Bestwert davor.
    struct Step: Identifiable, Equatable {
        let id: Int
        let date: Date
        let kg: Double
        let before: Double?
    }

    static func steps(_ points: [(date: Date, kg: Double)], last count: Int = 6) -> [Step] {
        var best: Double?
        var all: [Step] = []
        for (index, point) in points.enumerated() where point.kg > 0 {
            all.append(Step(id: index, date: point.date, kg: point.kg, before: best))
            best = max(best ?? 0, point.kg)
        }
        return Array(all.suffix(count))
    }
}

extension LoadBarColors {
    static let app = LoadBarColors(ink: Brand.ink, added: Brand.accent, open: Brand.steel, idle: Brand.oldArc)
    /// Frühere Stufen: ganz in Grau.
    static let past = LoadBarColors(ink: Brand.oldArc, added: Brand.oldArc, open: Brand.oldArc)
}

/// Die Stange einer Übung mit dem Gewicht eines Satzes.
struct LiftBar: View {
    let kg: Double?
    var previous: Double?
    let equipment: Equipment
    var reps: Int?
    var target: Int?
    var progress: Double = 1
    var style: LoadBarStyle = .row
    var colors: LoadBarColors = .app

    var body: some View {
        LoadBar(plates: LiftLoad.plates(kg: kg, previous: previous, equipment: equipment),
                bend: LiftLoad.bend(kg: kg, reps: reps, target: target),
                progress: progress, style: style, colors: colors)
    }
}

/// Die große Stange einer Seite: Beim Erscheinen schieben sich die neuen Scheiben von außen auf, und die Stange biegt sich
/// unter dem Gewicht. Bei reduzierter Bewegung liegt alles sofort da.
struct ArrivingBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let kg: Double?
    var previous: Double?
    let equipment: Equipment
    var reps: Int?
    var target: Int?
    var style: LoadBarStyle = .large

    @State private var arrived = false

    private var spring: Animation? { reduceMotion ? nil : .spring(response: 0.7, dampingFraction: 0.55) }

    var body: some View {
        let settled = arrived || reduceMotion
        LoadBar(plates: LiftLoad.plates(kg: kg, previous: previous, equipment: equipment),
                bend: LiftLoad.bend(kg: settled ? kg : previous ?? kg, reps: reps, target: target),
                seated: settled ? 1 : 0, style: style, colors: .app)
            .animation(spring, value: kg)
            .onAppear {
                guard !arrived else { return }
                withAnimation(spring?.delay(0.25)) { arrived = true }
            }
            .onChange(of: kg) { old, new in
                // Nur wenn gerade erst etwas dazukommt, schiebt es sich neu auf; weitere Schritte federn nur.
                guard !reduceMotion, let previous, (old ?? 0) <= previous + 0.01, (new ?? 0) > previous + 0.01 else { return }
                arrived = false
                DispatchQueue.main.async {
                    withAnimation(spring) { arrived = true }
                }
            }
    }
}

/// Wochenziel als Stange: je Training eine Scheibe auf jeder Seite, offene Trainings als Umriss.
struct BarbellGoal: View {
    let done: Int
    let goal: Int

    static func plates(done: Int, goal: Int) -> [LoadPlate] {
        let goal = max(goal, 1)
        return (0..<goal).map { LoadPlate(kg: 20, tone: $0 < done ? .base : .open) }
    }

    var body: some View {
        LoadBar(plates: Self.plates(done: done, goal: goal), bend: 1, style: .goal, colors: .app)
            .accessibilityElement(children: .ignore)
            .accessibilityHidden(false)
            .accessibilityLabel(T("me.goal.a11y", done, goal))
    }
}

extension LoadBarStyle {
    /// Wochenziel und Fragebogen: breite Stange, immer gleich gebogen.
    static let goal = LoadBarStyle(plateShare: 0.84, units: 132, sag: 0.2, tail: 16, bar: 5, margin: 3)
    /// Stufen der Leiter: etwas kräftiger als eine Zeile, ohne viel Stange außen.
    static let step = LoadBarStyle(plateShare: 0.76, units: 100, sag: 0.42, tail: 7, bar: 5, margin: 3, grows: true)
}

/// Fortschritt als Treppe: jede Stange liegt so hoch wie ihr Gewicht, die letzte in voller Farbe.
struct LoadLadder: View {
    let steps: [LiftLoad.Step]
    let equipment: Equipment
    var height: CGFloat = 170
    var barHeight: CGFloat = 50

    /// Höhe einer Stufe von unten (0) nach oben (1). Gleiche Gewichte liegen auf gleicher Höhe.
    static func level(_ kg: Double, in all: [Double]) -> Double {
        guard let low = all.min(), let high = all.max(), high > low else { return 1 }
        return (kg - low) / (high - low)
    }

    var body: some View {
        GeometryReader { geo in
            let count = steps.count
            let width = barWidth(total: geo.size.width)
            let all = steps.map(\.kg)
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                let isLast = index == count - 1
                let x = count > 1 ? (geo.size.width - width) * CGFloat(index) / CGFloat(count - 1) : 0
                let y = (height - barHeight) * CGFloat(1 - Self.level(step.kg, in: all))
                LiftBar(kg: step.kg, previous: isLast ? step.before : nil, equipment: equipment, style: .step,
                        colors: isLast ? .app : .past)
                    .frame(width: width, height: barHeight)
                    .offset(x: x, y: y)
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }

    /// Nebeneinander, solange Platz ist; sonst überlappen sich nur die Enden.
    private func barWidth(total: CGFloat) -> CGFloat {
        let count = CGFloat(max(steps.count, 1))
        return min(max(total / count - 4, 72), total * 0.46)
    }
}

/// „Je Seite 20 + 2,5 + 2,5“: die echten Scheiben einer Seite, getrennt nach „lag schon“ und „kommt dazu“.
struct SideLoad: Equatable {
    var base: [String]
    var added: [String]

    /// `nil`, wenn die Zahl nicht mit den üblichen Scheiben aufgeht, damit nie eine falsche Beladung dasteht.
    static func of(kg: Double?, previous: Double?, equipment: Equipment, unit: WeightUnit = .current) -> SideLoad? {
        let bar = LiftLoad.bar(equipment, unit: unit)
        guard bar > 0, let kg else { return nil }
        let load = unit.value(kg)
        guard load > bar + 0.01 else { return nil }
        let plates = LoadBarMath.plates(load: load, previous: previous.map(unit.value), bar: bar, sizes: unit.plates)
        let sum = plates.reduce(0.0) { $0 + $1.kg }
        guard abs(bar + 2 * sum - load) < 0.02 else { return nil }
        return SideLoad(base: plates.filter { $0.tone == .base }.map { LogMath.kg($0.kg) },
                        added: plates.filter { $0.tone == .added }.map { LogMath.kg($0.kg) })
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
