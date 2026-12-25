import SwiftUI
import PhotoCore

/// Rechnung hinter der Biegung der Stange. Nur aus dem, was eingetragen ist: Ohne Gewicht zeigt sie die geschafften
/// Wiederholungen gegenüber dem Ziel, in der Pause den Fortschritt der Uhr.
enum MotionArc {
    /// Schwächste Biegung, damit auch eine Wiederholung zu sehen ist.
    static let lowest = 0.66

    static func height(reps: Int?, target: Int?) -> Double {
        guard let reps, reps > 0 else { return 1 }
        guard let target, target > 0 else { return 1 }
        return lowest + (1 - lowest) * min(Double(reps) / Double(target), 1)
    }

    /// Strichdicke 2 bis 7 pt: halbes Höchstgewicht oder weniger = dünn, Höchstgewicht = dick. Ohne Gewicht 3 pt.
    static func lineWidth(kg: Double?, heaviest: Double) -> Double {
        guard let kg, kg > 0, heaviest > 0 else { return 3 }
        let share = min(max((kg / heaviest - 0.5) / 0.5, 0), 1)
        return 2 + 5 * share
    }

    /// Wie weit die Pause ist: 0 beim Start, 1 am Ende.
    static func progress(end: Date, total: Int, now: Date) -> Double {
        guard total > 0 else { return 1 }
        return min(max(1 - end.timeIntervalSince(now) / Double(total), 0), 1)
    }
}

/// Die große Stange im Training: das Gewicht des nächsten Satzes, orange was gegenüber dem letzten Mal dazukommt.
/// In der Pause ist sie grau und füllt sich von links nach rechts: Ist sie voll, geht es weiter.
struct SetStage: View {
    @Environment(WorkoutSession.self) private var session
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let set: LoggedSet?
    /// Gewicht vom letzten Mal.
    let previousKg: Double?
    let equipment: Equipment
    let target: Int?

    @ScaledMetric(relativeTo: .largeTitle) private var stageHeight: CGFloat = 170

    var body: some View {
        Group {
            if let end = session.restEnd {
                TimelineView(.periodic(from: .now, by: reduceMotion ? 1 : 0.1)) { context in
                    bar(progress: MotionArc.progress(end: end, total: session.restTotal, now: context.date))
                }
            } else {
                bar(progress: 1)
                    .animation(reduceMotion ? nil : .snappy(duration: 0.3), value: set?.kg)
            }
        }
        .frame(height: min(stageHeight, 210))
        .frame(maxWidth: .infinity)
    }

    private func bar(progress: Double) -> some View {
        LiftBar(kg: set?.kg, previous: previousKg, equipment: equipment, reps: set?.reps, target: target,
                progress: progress, style: .large)
    }
}

/// Pausen-Uhr als große Zahl mit den drei Griffen daneben: 15 Sekunden weniger, 15 Sekunden mehr, weiter.
struct RestClock: View {
    @Environment(WorkoutSession.self) private var session

    var body: some View {
        AdaptiveStack(spacing: 4, vertical: .center) {
            TimelineView(.periodic(from: .now, by: 0.25)) { context in
                Text(LogMath.clock(TimeInterval(session.restRemaining(at: context.date) ?? 0)))
                    .font(Brand.big(56))
                    .monospacedDigit()
                    .foregroundStyle(Brand.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(T("rest.title"))
            .accessibilityAddTraits(.updatesFrequently)
            Spacer(minLength: 4)
            HStack(spacing: 0) {
                action("−15\u{00A0}s", label: T("rest.minus")) { session.adjustRest(by: -15) }
                action("+15\u{00A0}s", label: T("rest.plus")) { session.adjustRest(by: 15) }
                action(T("rest.go"), label: T("rest.skip")) { session.stopRest() }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private func action(_ title: String, label: String, run: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            run()
        } label: {
            Text(title)
                .font(Brand.font(.body, weight: .medium))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(Brand.accentText)
                .padding(.horizontal, 10)
                .frame(minWidth: 44, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Alle Sätze der Übung als Leiste: erledigt mit Wert, der jetzige orange, die kommenden grau.
struct SetTrack: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let sets: [LoggedSet]
    let currentIndex: Int?
    let measure: Measure
    /// Zeile, wenn für die einzelnen Werte kein Platz ist („Satz 2 von 5“).
    let summary: String

    private var showsLabels: Bool { sets.count <= 3 && !typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .top, spacing: sets.count > 8 ? 3 : 8) {
                ForEach(Array(sets.enumerated()), id: \.element.id) { index, set in
                    VStack(alignment: .leading, spacing: 7) {
                        Capsule()
                            .fill(color(index, set))
                            .frame(height: 3)
                        if showsLabels {
                            Text(label(index, set))
                                .font(Brand.font(.subheadline, weight: set.done ? .medium : .regular))
                                .monospacedDigit()
                                .foregroundStyle(set.done || index == currentIndex ? Brand.ink : Color.secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if !showsLabels {
                Text(summary)
                    .font(Brand.font(.subheadline))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary)
    }

    private func color(_ index: Int, _ set: LoggedSet) -> Color {
        if set.done { return Brand.ink }
        return index == currentIndex ? Brand.accent : Brand.line
    }

    private func label(_ index: Int, _ set: LoggedSet) -> String {
        if set.done { return SetText.short(set, measure: measure) }
        return index == currentIndex ? T("focus.now", index + 1) : T("focus.later", index + 1)
    }
}
