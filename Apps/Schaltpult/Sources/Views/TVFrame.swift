import SwiftUI

/// Der Fernseher als feiner Umriss: groß auf dem Pult (mit dem, was er zuletzt selbst gemeldet hat), größer bei der Suche, klein in der Geräteliste.
struct TVOutline: Shape {
    var corner: CGFloat = 10
    var foot: CGFloat = 8

    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - foot)
        var p = Path(roundedRect: body, cornerRadius: corner, style: .continuous)
        for x in [rect.minX + rect.width * 0.26, rect.minX + rect.width * 0.74] {
            p.move(to: CGPoint(x: x, y: body.maxY))
            p.addLine(to: CGPoint(x: x, y: rect.maxY))
        }
        return p
    }
}

/// Umriss auf dem Pult. Leuchtet kurz grün, wenn der Fernseher eine Taste bestätigt.
struct TVFrame: View {
    @Environment(TVStore.self) private var store
    let device: TVDevice
    let isSilent: Bool
    let onCheck: () -> Void
    @State private var glow = false

    var body: some View {
        Group {
            if isSilent && !store.isWaiting {
                Button(action: onCheck) { screen }.buttonStyle(PressDim())
            } else {
                screen.accessibilityElement(children: .combine)
            }
        }
        .onChange(of: store.answers) { _, _ in
            glow = true
            Task {
                try? await Task.sleep(for: .milliseconds(450))
                glow = false
            }
        }
    }

    private var screen: some View {
        Text(line)
            .font(isSilent ? StyleFont.text(15) : StyleFont.label(20))
            .foregroundStyle(isSilent || !confirmed ? Palette.sub : Palette.ink)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.6)
            .contentTransition(.opacity)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 64)
            .padding(.bottom, 8)
            .background(TVOutline().stroke(glow ? Palette.accent : (isSilent ? Palette.sub.opacity(0.5) : Palette.ink),
                                           style: StrokeStyle(lineWidth: glow ? 2.5 : 1.5, lineCap: .round)))
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.2), value: glow)
            .animation(.easeOut(duration: 0.2), value: line)
    }

    private var confirmed: Bool { store.shown != nil || store.volume != nil }

    /// Nur Bestätigtes; sonst schlicht, welches Gerät es ist.
    private var line: String {
        if store.isWaiting { return T("tv.waiting") }
        if isSilent { return T("pult.status.off", device.name) }
        if let s = store.shown { return s }
        if let v = store.volume { return v.muted ? T("key.mute") : T("tv.volume", v.level) }
        return device.model.isEmpty ? device.brand.name : device.model
    }
}

/// Lichtpunkt, der von der gedrückten Taste in den Umriss läuft.
@MainActor
@Observable
final class Spark {
    static let space = "pult"
    private(set) var from = CGPoint.zero
    private(set) var count = 0

    func fly(from point: CGPoint) {
        from = point
        count += 1
    }
}

struct SparkDot: View {
    @Environment(\.accessibilityReduceMotion) private var still
    let spark: Spark
    let target: CGPoint
    private struct Flight { var t = 0.0 }

    var body: some View {
        if !still {
            Circle().fill(Palette.accent).frame(width: 10, height: 10)
                .keyframeAnimator(initialValue: Flight(), trigger: spark.count) { dot, f in
                    dot
                        .opacity(f.t > 0 && f.t < 1 ? 1 : 0)
                        .position(x: spark.from.x + (target.x - spark.from.x) * f.t,
                                  y: spark.from.y + (target.y - spark.from.y) * f.t)
                } keyframes: { _ in
                    KeyframeTrack(\.t) {
                        MoveKeyframe(0.01)
                        CubicKeyframe(1, duration: 0.2)
                        MoveKeyframe(0)
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    /// Merkt sich die Mitte dieser Ansicht auf dem Pult.
    func center(_ point: Binding<CGPoint>) -> some View {
        background {
            GeometryReader { g in
                let f = g.frame(in: .named(Spark.space))
                let mid = CGPoint(x: f.midX, y: f.midY)
                Color.clear
                    .onAppear { point.wrappedValue = mid }
                    .onChange(of: mid) { _, new in point.wrappedValue = new }
            }
        }
    }
}
