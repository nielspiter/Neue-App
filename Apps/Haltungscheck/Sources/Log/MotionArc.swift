import SwiftUI
import PhotoCore

/// Rechnung hinter der Pause: wie weit der Rand der Scheibe schon abgelaufen ist.
enum MotionArc {
    /// Wie weit die Pause ist: 0 beim Start, 1 am Ende.
    static func progress(end: Date, total: Int, now: Date) -> Double {
        guard total > 0 else { return 1 }
        return min(max(1 - end.timeIntervalSince(now) / Double(total), 0), 1)
    }
}

/// Die Pause hat eine eigene ruhige Seite: eine Scheibe von vorn, darin die Zeit, ihr Rand läuft ab. Darunter, was danach kommt.
struct RestPage<Extra: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme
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
                // Auf kleinen iPhones wird erst die Scheibe kleiner, dann rollt die Seite.
                ViewThatFits(in: .vertical) {
                    page(345)
                    page(300)
                    page(250)
                    page(220)
                    ScrollView { page(220) }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .screenBackground()
    }

    private func page(_ diameter: CGFloat) -> some View {
        VStack(spacing: 0) {
            doneText.padding(.top, 2)
            Spacer(minLength: 14)
            plate(diameter)
            keys
                .frame(width: diameter)
                .padding(.top, diameter > 320 ? 32 : 20)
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

    /// Größte Schrift: keine Scheibe, nur die Zeit so groß wie möglich.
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

    private func plate(_ diameter: CGFloat) -> some View {
        let colors = LoadColors.of(scheme)
        let shown = RestPlate.timeSize(diameter: diameter, total: session.restTotal)
        return ZStack {
            if let end = session.restEnd {
                TimelineView(.periodic(from: .now, by: reduceMotion ? 1 : 0.1)) { context in
                    RestPlate(left: 1 - MotionArc.progress(end: end, total: session.restTotal, now: context.date), colors: colors)
                }
            }
            RestTime(size: shown, cap: shown, color: colors.onPlate, isCentered: true)
                .frame(width: diameter * 0.78)
        }
        .frame(width: diameter, height: diameter)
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

    /// Bündig mit den Kanten der Scheibe.
    private var keys: some View {
        HStack(spacing: 10) {
            key("\u{2212}15\u{00A0}" + T("unit.seconds"), label: T("rest.minus")) { session.adjustRest(by: -15) }
            Spacer(minLength: 0)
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

/// Die Scheibe der Pause von vorn. Auf ihrem Rand liegt, was noch bleibt: ab zwölf Uhr im Uhrzeigersinn, es wird kürzer.
struct RestPlate: View {
    /// Rest der Pause: 1 am Anfang, 0 am Ende.
    let left: Double
    let colors: LoadColors

    /// Die Zeit füllt die Vertiefung der Scheibe. „10:00“ hat eine Ziffer mehr und braucht eine kleinere Schrift.
    static func timeSize(diameter: CGFloat, total: Int) -> CGFloat {
        (total >= 600 ? 94 : 128) * diameter / 345
    }

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 313
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let tone = colors.plate

            func circle(_ radius: CGFloat) -> Path {
                let r = radius * scale
                return Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r))
            }
            func shading(_ gradient: Gradient, _ radius: CGFloat) -> GraphicsContext.Shading {
                LoadPainter.shading(gradient, y: center.y, radius: radius * scale)
            }

            context.fill(circle(155.5), with: shading(tone.faces, 155.5))
            context.stroke(circle(155.5), with: shading(tone.edges, 155.5), lineWidth: 1.6)
            context.fill(circle(126.5), with: shading(tone.wells, 126.5))
            context.stroke(circle(126.5), with: .color(tone.bottom.opacity(0.55)), lineWidth: 1.2)
            // Im Dunkeln ist die Scheibe hell, dann ist die Spur dunkel.
            context.stroke(circle(141.5), with: .color(colors.onPlate.opacity(0.12)), lineWidth: 8 * scale)
            guard left > 0.001 else { return }
            var rest = Path()
            rest.addArc(center: center, radius: 141.5 * scale, startAngle: .degrees(-90), endAngle: .degrees(-90 + 360 * min(left, 1)),
                        clockwise: false)
            context.stroke(rest, with: .color(colors.onPlate), style: StrokeStyle(lineWidth: 8 * scale, lineCap: .round))
        }
        .accessibilityHidden(true)
    }
}

/// Was nach der Pause kommt.
struct RestNext: Equatable {
    let title: String
    let detail: String
}

/// Die laufende Zeit der Pause, Ziffern gleich breit.
struct RestTime: View {
    @Environment(WorkoutSession.self) private var session
    let size: CGFloat
    let cap: CGFloat
    var color: Color = Brand.ink
    /// Allein in der Mitte der Seite (`NumberUnit.isCentered`).
    var isCentered = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            NumberUnit(value: LogMath.clock(TimeInterval(session.restRemaining(at: context.date) ?? 0)), size: size, cap: cap,
                       color: color, isClock: true, isCentered: isCentered)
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
