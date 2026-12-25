import SwiftUI
import PhotoCore

/// Rechnung hinter der Pause: wie weit sich die Hantel schon gefüllt hat.
enum MotionArc {
    /// Wie weit die Pause ist: 0 beim Start, 1 am Ende.
    static func progress(end: Date, total: Int, now: Date) -> Double {
        guard total > 0 else { return 1 }
        return min(max(1 - end.timeIntervalSince(now) / Double(total), 0), 1)
    }
}

/// Die Pause hat eine eigene ruhige Seite: die Zeit groß in der Mitte, darunter füllt sich die Hantel für den nächsten Satz.
struct RestPage<Extra: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(WorkoutSession.self) private var session

    let done: String
    let next: RestNext?
    let onLook: () -> Void
    @ViewBuilder let extra: () -> Extra

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                ScrollView { large }
            } else {
                // Auf kleinen iPhones werden erst Zeit und Hantel kleiner, dann rollt die Seite.
                ViewThatFits(in: .vertical) {
                    page(time: 168, image: 206)
                    page(time: 140, image: 160)
                    page(time: 112, image: 116)
                    ScrollView { page(time: 112, image: 116) }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .screenBackground()
    }

    private func page(time: CGFloat, image: CGFloat) -> some View {
        VStack(spacing: 0) {
            doneText.padding(.top, 2)
            Spacer(minLength: 14)
            RestTime(size: time, cap: time, isCentered: true)
                // Über und unter den Ziffern lässt die Schrift viel Luft.
                .padding(.vertical, -0.12 * time)
                .padding(.horizontal, 16)
            bar
                .frame(height: image)
                .padding(.top, 14)
            keys.padding(.top, 10)
            Spacer(minLength: 14)
            upcoming
            Spacer(minLength: 14)
            VStack(spacing: 14) {
                extra()
                skip
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity)
    }

    /// Größte Schrift: kein Bild, nur die Zeit so groß wie möglich.
    private var large: some View {
        VStack(spacing: 20) {
            doneText
            RestTime(size: 184, cap: 184, isCentered: true).padding(.horizontal, 16)
            keys.padding(.horizontal, 20)
            upcoming
            VStack(spacing: 14) {
                extra()
                skip
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
    }

    private var doneText: some View {
        Text(done)
            .font(Brand.font(.body))
            .foregroundStyle(Brand.muted)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
    }

    private var skip: some View {
        Button(T("rest.skip")) { session.stopRest() }
            .buttonStyle(MainButtonStyle())
    }

    @ViewBuilder
    private var bar: some View {
        if let end = session.restEnd {
            TimelineView(.periodic(from: .now, by: reduceMotion ? 1 : 0.1)) { context in
                RestImage(next: next, progress: MotionArc.progress(end: end, total: session.restTotal, now: context.date))
            }
        }
    }

    /// „Danach Satz 2 von 3“ mit Übung und Gewicht; Tippen zeigt den Satz schon jetzt, damit sich in der Pause umladen lässt.
    @ViewBuilder
    private var upcoming: some View {
        if let next {
            Button(action: onLook) {
                VStack(spacing: 4) {
                    Text(next.title.softHyphens)
                        .font(Brand.headingBig(26))
                        .foregroundStyle(Brand.ink)
                    Text(next.detail)
                        .font(Brand.font(.title3))
                        .foregroundStyle(Brand.muted)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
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
                .font(Brand.font(.body, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(Brand.ink)
                .padding(.horizontal, 8)
                .frame(width: typeSize.isAccessibilitySize ? 160 : 104)
                .frame(minHeight: 44)
                .background(Brand.surface2, in: Capsule())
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
    /// Was auf der Hantel liegt, die sich füllt.
    let lift: Lift
    let kg: Double?
    let previousKg: Double?
}

/// Die laufende Zeit der Pause, Ziffern gleich breit.
struct RestTime: View {
    @Environment(WorkoutSession.self) private var session
    let size: CGFloat
    let cap: CGFloat
    /// Allein in der Mitte der Seite (`NumberUnit.isCentered`).
    var isCentered = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            NumberUnit(value: LogMath.clock(TimeInterval(session.restRemaining(at: context.date) ?? 0)), size: size, cap: cap,
                       isClock: true, isCentered: isCentered)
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
