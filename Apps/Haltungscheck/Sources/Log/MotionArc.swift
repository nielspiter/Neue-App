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

/// Die Pause hat eine eigene ruhige Seite: die Zeit groß, die Stange für den nächsten Satz füllt sich von links nach rechts,
/// darunter, was danach kommt.
struct RestPage<Extra: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(WorkoutSession.self) private var session

    let done: String
    let next: RestNext?
    let onLook: () -> Void
    @ViewBuilder let extra: () -> Extra

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 0) {
                    Text(done)
                        .font(Brand.font(.body))
                        .monospacedDigit()
                        .foregroundStyle(Brand.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    Spacer(minLength: 16)
                    RestTime(size: 184, cap: 184)
                        .padding(.horizontal, 16)
                    bar
                    Spacer(minLength: 16)
                    upcoming
                    Spacer(minLength: 20)
                    VStack(spacing: 14) {
                        extra()
                        keys
                        Button(T("rest.skip")) { session.stopRest() }
                            .buttonStyle(MainButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                }
                .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Brand.calm.ignoresSafeArea())
    }

    @ViewBuilder
    private var bar: some View {
        if let end = session.restEnd {
            TimelineView(.periodic(from: .now, by: reduceMotion ? 1 : 0.1)) { context in
                LiftBar(kg: next?.kg, previous: next?.previousKg, equipment: next?.equipment ?? .barbell, reps: next?.reps,
                        target: next?.target, progress: MotionArc.progress(end: end, total: session.restTotal, now: context.date),
                        style: typeSize.isAccessibilitySize ? .tile : .large)
            }
            .frame(height: typeSize.isAccessibilitySize ? 60 : 202)
        }
    }

    /// „Danach: Satz 2“ mit Gewicht; Tippen zeigt den Satz schon jetzt, damit sich in der Pause umladen lässt.
    @ViewBuilder
    private var upcoming: some View {
        if let next {
            Button(action: onLook) {
                VStack(spacing: 2) {
                    Text(next.title)
                        .font(Brand.font(.title2, weight: .medium))
                        .foregroundStyle(Brand.ink)
                    Text(next.detail)
                        .font(Brand.font(.body))
                        .monospacedDigit()
                        .foregroundStyle(Brand.muted)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .accessibilityHint(T("rest.look"))
        }
    }

    private var keys: some View {
        HStack(spacing: 10) {
            key("\u{2212}15\u{00A0}" + T("unit.seconds"), label: T("rest.minus")) { session.adjustRest(by: -15) }
            key("+15\u{00A0}" + T("unit.seconds"), label: T("rest.plus")) { session.adjustRest(by: 15) }
        }
    }

    private func key(_ title: String, label: String, run: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            run()
        } label: {
            Text(title)
                .font(Brand.font(.body))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Brand.ink)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Brand.calmKey, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Was nach der Pause kommt.
struct RestNext: Equatable {
    let title: String
    let detail: String
    let kg: Double?
    let previousKg: Double?
    let equipment: Equipment
    let reps: Int?
    let target: Int?
}

/// Die laufende Zeit der Pause, Ziffern gleich breit.
struct RestTime: View {
    @Environment(WorkoutSession.self) private var session
    let size: CGFloat
    let cap: CGFloat

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            NumberUnit(value: LogMath.clock(TimeInterval(session.restRemaining(at: context.date) ?? 0)), size: size, cap: cap)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("rest.title"))
        .accessibilityAddTraits(.updatesFrequently)
    }
}

/// Kleine Uhr über dem nächsten Satz, solange die Pause noch läuft; Tippen führt zurück zur Pause.
struct RestStrip: View {
    let onBack: () -> Void

    var body: some View {
        Button(action: onBack) {
            HStack(spacing: 10) {
                Text(T("rest.title")).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                Spacer(minLength: 0)
                RestTime(size: 28, cap: 44)
                RowArrow()
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
