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
        guard reps != nil, target != nil else { return 0.12 }
        return 0.6 * MotionArc.height(reps: reps, target: target)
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
    static let app = LoadBarColors(ink: Brand.ink, added: Brand.accent, open: Brand.oldArc)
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

/// Wochenziel als Stange: je Training eine Scheibe auf jeder Seite, offene Trainings als Umriss.
struct BarbellGoal: View {
    let done: Int
    let goal: Int

    static func plates(done: Int, goal: Int) -> [LoadPlate] {
        let goal = max(goal, 1)
        return (0..<goal).map { LoadPlate(kg: 20, tone: $0 < done ? .base : .open) }
    }

    var body: some View {
        let share = Double(min(max(done, 0), max(goal, 1))) / Double(max(goal, 1))
        LoadBar(plates: Self.plates(done: done, goal: goal), bend: 0.15 + 0.55 * share, style: .goal, colors: .app)
            .accessibilityElement(children: .ignore)
            .accessibilityHidden(false)
            .accessibilityLabel(T("me.goal.a11y", done, goal))
    }
}

extension LoadBarStyle {
    static let goal = LoadBarStyle(unitHeight: 110, plateShare: 0.78, tail: 12, bar: 5, sag: 0.22)
    /// Stufen der Leiter: etwas kräftiger als eine Zeile, ohne viel Stange außen.
    static let step = LoadBarStyle(unitHeight: 92, plateShare: 0.84, tail: 6, bar: 5, sag: 0.24)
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
