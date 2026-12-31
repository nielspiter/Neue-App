import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) für zwei Zustände: der Weg zur ersten Hausrunde und „ohne Standort“.

/// Nummerierter Schritt; `isOn`: jetzt dran, `isDone`: Haken statt Nummer.
struct StepRow: View {
    let number: Int
    let title: String
    let detail: String
    var isOn = false
    var isDone = false
    @ScaledMetric(relativeTo: .body) private var badge = 26.0

    private var filled: Bool { isOn || isDone }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle().fill(filled ? S.ink : S.bg)
                Circle().strokeBorder(filled ? S.ink : S.dash, lineWidth: 1.5)
                if isDone {
                    Image(systemName: "checkmark").font(.system(size: badge * 0.46, weight: .bold)).foregroundStyle(S.onAc)
                } else {
                    Text(verbatim: "\(number)").font(S.fixed(badge * 0.6, medium: true)).foregroundStyle(isOn ? S.onAc : S.sub)
                }
            }
            .frame(width: badge, height: badge)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(S.text(17, weight: .medium)).foregroundStyle(S.ink).hrLine(17, 23)
                Text(detail).font(S.text(15)).foregroundStyle(S.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(number). \(title). \(detail)")
    }
}

/// Der Weg zur ersten Hausrunde: Was aus der ersten und der zweiten Aufzeichnung wird. `track`: die erste Strecke, wenn sie schon da ist.
struct FirstDaySteps: View {
    let track: Activity?
    var isLow = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FirstRings(done: track == nil ? 0 : 1).frame(height: isLow ? 150 : 236)
                .padding(.top, isLow ? 0 : 10).padding(.bottom, isLow ? 4 : 12)
            Text(T(track == nil ? "today.first.title" : "first.again.title")).font(S.head(isLow ? 24 : 28)).foregroundStyle(S.ink).hrLine(28, 34)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let track {
                StepRow(number: 1, title: T("first.s1.done"), detail: Self.fact(track), isDone: true).padding(.vertical, air)
            } else {
                StepRow(number: 1, title: T("first.s1"), detail: T("first.s1.d"), isOn: true).padding(.vertical, air)
            }
            Hairline()
            StepRow(number: 2, title: T("first.s2"), detail: T("first.s2.d"), isOn: track != nil).padding(.vertical, air)
            Hairline()
            StepRow(number: 3, title: T("first.s3"), detail: T("today.rings.green")).padding(.vertical, air)
        }
    }

    private var air: CGFloat { isLow ? 5 : 9 }

    /// „Lauf · 5,0 km“
    static func fact(_ run: Activity) -> String { "\(run.sport.title) · \(Units.distance(run.distance)) \(Units.distanceUnit)" }

    /// Die neueste Einheit mit einer Strecke, die eine Runde werden kann. Eine Einheit ohne Spur (leere Liste) oder unter 400 m zählt nicht.
    static func track(in activities: [Activity]) -> Activity? { activities.first { $0.distance >= 400 && ($0.pointsData?.count ?? 0) > 2 } }
}

/// Drei Ringe um dieselbe Runde mit den Nummern der Schritte: der gelaufene durchgezogen, der nächste schwarz gestrichelt, der Rest leise.
struct FirstRings: View {
    let done: Int

    /// Größe der Ringe, innen der erste.
    static let scales: [CGFloat] = [0.7, 0.85, 1]
    /// Wo auf dem Ring die Nummer sitzt, als Anteil am Weg.
    static let places: [Double] = [0, 0.41, 0.26]

    var body: some View {
        Canvas { ctx, size in
            let loop = RouteGlyph.sample
            guard let place = RouteGlyph.projector(loop, in: size, inset: 16) else { return }
            let middle = CGPoint(x: size.width / 2, y: size.height / 2)
            for (index, scale) in Self.scales.enumerated() {
                let points: [CGPoint] = loop.map { point in
                    let p = place(point)
                    return CGPoint(x: middle.x + (p.x - middle.x) * scale, y: middle.y + (p.y - middle.y) * scale)
                }
                let isDone = index < done, isNext = index == done
                var path = Path()
                path.addLines(points)
                path.closeSubpath()
                let dash: [CGFloat] = isDone ? [] : [8, 8]
                let style = StrokeStyle(lineWidth: isDone || isNext ? 3 : 2, lineCap: .round, lineJoin: .round, dash: dash)
                ctx.stroke(path, with: .color(isDone || isNext ? S.ink : S.dash), style: style)
                let at = points[min(points.count - 1, Int(Double(points.count) * Self.places[index]))]
                badge(ctx, at: at, number: index + 1, isDone: isDone, isNext: isNext)
            }
        }
        .accessibilityHidden(true)
    }

    private func badge(_ ctx: GraphicsContext, at p: CGPoint, number: Int, isDone: Bool, isNext: Bool) {
        let filled = isDone || isNext
        ctx.dot(p, radius: 13, color: filled ? S.ink : S.dash, rim: 3)
        if !filled { ctx.dot(p, radius: 11.5, color: S.bg, rim: 0) }
        if isDone {
            ctx.draw(Text(Image(systemName: "checkmark")).font(.system(size: 12, weight: .bold)).foregroundStyle(S.onAc), at: p)
        } else {
            ctx.draw(Text(verbatim: "\(number)").font(S.fixed(15, medium: true)).foregroundStyle(filled ? S.onAc : S.sub), at: p)
        }
    }
}

/// Ganze Seite statt einer Meldung, wenn der Standort fehlt: warum nichts startet, drei Schritte, ein Knopf. Ist er nach dem Zurückkommen
/// erlaubt, startet derselbe Knopf, was vorher nicht ging.
struct LocationPage: View {
    /// „Lauf starten“ oder „Fortsetzen“
    let goTitle: String
    let onGo: () -> Void
    @Environment(Recorder.self) private var recorder
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var page = CGSize.zero

    private var isLow: Bool { page.height > 0 && page.height < 700 }
    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let isReady = !recorder.isBlocked, isReduced = recorder.access == .reduced
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).foregroundStyle(S.ink)
                        .frame(width: 44, height: 44, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.cancel"))
                if !large { WaitingLoop(isReady: isReady).frame(height: isLow ? 150 : 236).padding(.vertical, isLow ? 4 : 16) }
                Text(T(Self.title(isReady: isReady, isReduced: isReduced))).font(S.head(isLow ? 24 : 28)).foregroundStyle(S.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if !isReady {
                    Text(T("loc.page.text")).font(S.text(16)).foregroundStyle(S.sub)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 2).padding(.bottom, isLow ? 4 : 10)
                    StepRow(number: 1, title: T("loc.settings"), detail: T("loc.s1.d"), isOn: true).padding(.vertical, air)
                    Hairline()
                    StepRow(number: 2, title: T(isReduced ? "loc.s2.precise" : "loc.s2"), detail: T("loc.s2.d")).padding(.vertical, air)
                    Hairline()
                    StepRow(number: 3, title: T("loc.s3"), detail: T("loc.s3.d")).padding(.vertical, air)
                }
            }
            .padding(.horizontal, 16).padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button {
                if isReady { onGo() } else { LocationHint.openSettings() }
            } label: {
                Text(isReady ? goTitle : T("loc.settings"))
            }
            .buttonStyle(StartButtonStyle())
            .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 12).hrFadeAbove()
        }
        .onGeometryChange(for: CGSize.self) { $0.size } action: { page = $0 }
        .hrScreen()
    }

    private var air: CGFloat { isLow ? 6 : 10 }

    static func title(isReady: Bool, isReduced: Bool) -> String {
        if isReady { return "loc.page.ready" }
        return isReduced ? "loc.page.precise" : "loc.page.title"
    }
}

/// Die Runde bleibt gestrichelt und die Uhr auf 0:00, bis der Standort erlaubt ist.
private struct WaitingLoop: View {
    let isReady: Bool

    var body: some View {
        ZStack {
            Canvas { ctx, size in
                let loop = RouteGlyph.sample
                guard let place = RouteGlyph.projector(loop, in: size, inset: 12) else { return }
                var path = Path()
                path.addLines(loop.map(place))
                path.closeSubpath()
                let style = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round, dash: isReady ? [] : [9, 9])
                ctx.stroke(path, with: .color(isReady ? S.ink : S.dash), style: style)
                if isReady { ctx.dot(place(loop[0]), radius: 7, color: S.ink) }
            }
            GeometryReader { box in
                // Auf kleinen iPhones bleibt die Schrift innerhalb der gestrichelten Runde.
                let small = box.size.height < 190
                VStack(spacing: 0) {
                    Text(verbatim: "0:00").font(S.fixed(small ? 34 : 44, medium: true)).foregroundStyle(S.ink).monospacedDigit()
                    if !isReady { Text(T("loc.page.clock")).font(S.fixed(small ? 13 : 16)).foregroundStyle(S.sub) }
                }
                .frame(width: box.size.width, height: box.size.height)
            }
        }
        .accessibilityHidden(true)
    }
}
