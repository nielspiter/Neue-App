import SwiftUI

/// Der Fernseher als feiner Umriss: auf Pult, Tafel und Apps (spiegelt jede Taste), größer bei der Suche, klein in der Geräteliste.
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

/// Der Umriss auf Pult, Tafel und Apps, immer an derselben Stelle: spiegelt jede Taste und zeigt sonst, welches Gerät es ist.
/// Leuchtet kurz grün, wenn der Fernseher eine Taste selbst bestätigt.
struct TVFrame: View {
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var still
    let device: TVDevice
    let onCheck: () -> Void
    @State private var glow = false
    /// Weg des Pfeils bzw. des zusammenfallenden Bildes: 0 = Anfang, 1 = Ende.
    @State private var way = 1.0

    private var isSilent: Bool { store.reachable == false && !store.isWaiting }

    var body: some View {
        Group {
            if isSilent { silent } else {
                screen
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(store.isWaiting ? T("tv.waiting") : (store.shown ?? device.name))
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 88)
        .padding(.bottom, 8)
        .background(TVOutline().stroke(glow ? Palette.accent : (isSilent ? Palette.sub.opacity(0.5) : Palette.ink),
                                       style: StrokeStyle(lineWidth: glow ? 2.5 : 1.5, lineCap: .round)))
        .animation(.easeOut(duration: 0.2), value: glow)
        .task(id: device.id) { await store.probe() }
        .onChange(of: store.answers) { _, _ in
            glow = true
            Task {
                try? await Task.sleep(for: .milliseconds(450))
                glow = false
            }
        }
        .onChange(of: store.echoes) { _, _ in
            guard !still else { return }
            way = 0
            withAnimation(.easeOut(duration: 0.35)) { way = 1 }
        }
    }

    /// Antwortet nicht: ein Satz, ein Knopf. Alles andere auf der Seite tritt zurück.
    private var silent: some View {
        VStack(spacing: 4) {
            Text(T("tv.silent")).font(StyleFont.label(20)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.6)
            Button(action: onCheck) {
                Text(T("check.open")).font(StyleFont.key(17)).foregroundStyle(Palette.onAccent)
                    .padding(.horizontal, 28).frame(minHeight: 44)
                    .background(Palette.accent, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(PressDim())
        }
    }

    @ViewBuilder private var screen: some View {
        if store.isWaiting { word(T("tv.waiting"), size: 20, color: Palette.sub) } else {
            switch store.echo {
            case .volume(let v): volume(v)
            case .text(let s): word(s, size: 28, color: Palette.ink)
            case .arrow(let key): arrow(key)
            case .off:
                // Das Bild fällt zu einem Strich zusammen.
                Capsule().fill(Palette.ink).frame(width: 40 + 200 * (1 - way), height: 2 + 40 * (1 - way))
            case nil: word(device.name, size: 20, color: Palette.ink)
            }
        }
    }

    private func word(_ text: String, size: CGFloat, color: Color) -> some View {
        Text(text).font(StyleFont.label(size)).foregroundStyle(color)
            .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.5)
    }

    /// Lautstärke als Balken mit Zahl, wie sie der Fernseher meldet.
    private func volume(_ v: TVVolume) -> some View {
        HStack(spacing: 14) {
            Image(systemName: v.muted ? "speaker.slash.fill" : "speaker.wave.2.fill").font(.system(size: 20, weight: .semibold))
            if v.muted {
                Text(T("key.mute")).font(StyleFont.key(24))
            } else {
                GeometryReader { geo in
                    Capsule().fill(Palette.rail)
                        .overlay(alignment: .leading) { Capsule().fill(Palette.accent).frame(width: max(8, geo.size.width * v.share)) }
                }
                .frame(height: 8)
                Text("\(v.level)").font(StyleFont.keyNumber(28)).monospacedDigit()
            }
        }
        .foregroundStyle(Palette.ink)
        .animation(.snappy, value: v)
    }

    private func arrow(_ key: TVKey) -> some View {
        let look: (name: String, x: Double, y: Double) = switch key {
        case .up: ("chevron.up", 0, -1)
        case .down: ("chevron.down", 0, 1)
        case .left: ("chevron.left", -1, 0)
        default: ("chevron.right", 1, 0)
        }
        return Image(systemName: look.name).font(.system(size: 28, weight: .semibold)).foregroundStyle(Palette.ink)
            .offset(x: look.x * (way * 2 - 1) * 60, y: look.y * (way * 2 - 1) * 16)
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
