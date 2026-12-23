import SwiftUI
import UIKit
import PhotoCore

/// Eine Hälfte des Abholscheins: außen runde Ecken, an der Abrisskante links und rechts ein Viertelkreis ausgespart.
struct SlipPart: Shape {
    enum Side { case top, stub }
    let side: Side
    var corner: CGFloat = 24
    var notch: CGFloat = 10
    /// Für den Rand bleibt die Abrisskante offen, dort sitzt die Lochreihe.
    var closed = true

    func path(in r: CGRect) -> Path {
        // Oberteil zeichnen; der Abschnitt ist dasselbe, an der Waagrechten gespiegelt.
        var p = Path()
        p.move(to: CGPoint(x: r.minX + notch, y: r.maxY))
        p.addArc(center: CGPoint(x: r.minX, y: r.maxY), radius: notch, startAngle: .degrees(0), endAngle: .degrees(-90), clockwise: true)
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + corner))
        p.addArc(center: CGPoint(x: r.minX + corner, y: r.minY + corner), radius: corner, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.addLine(to: CGPoint(x: r.maxX - corner, y: r.minY))
        p.addArc(center: CGPoint(x: r.maxX - corner, y: r.minY + corner), radius: corner, startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - notch))
        p.addArc(center: CGPoint(x: r.maxX, y: r.maxY), radius: notch, startAngle: .degrees(270), endAngle: .degrees(180), clockwise: true)
        if closed { p.closeSubpath() }
        guard side == .stub else { return p }
        return p.applying(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: r.minY + r.maxY))
    }
}

/// Markenzeichen „Abholschein“: Ort, riesiger Code, gelochte Abrisskante und der Abschnitt mit der Frist.
struct PickupSlip: View {
    let place: String
    let code: String
    let title: String
    let stub: String
    var codeSize: CGFloat = 72
    var height: CGFloat = 400
    var holes: DayHoles? = nil
    /// Der Abschnitt reißt ab und fällt aus dem Bild.
    var torn = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let stubHeight: CGFloat = 76
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize { big } else { normal }
    }

    /// Bei sehr großer Schrift zuerst, was am Automaten zählt: Code, dann Frist, dann der Ort.
    private var big: some View {
        SlipFrame(holes: holes, torn: torn) {
            Text(code).font(.system(size: codeSize, weight: .bold, design: .rounded)).monospacedDigit()
                .foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.35)
                .padding(.horizontal, 18).padding(.vertical, 22)
        } stub: {
            VStack(alignment: .leading, spacing: 10) {
                Text(stub).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                Text(place).font(Typo.text(17)).foregroundStyle(Palette.ink)
                Text(title).font(Typo.text(15)).foregroundStyle(Palette.muted)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 18).padding(.top, 20).padding(.bottom, 18)
        }
    }

    private var normal: some View {
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                Text(place).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Text(code)
                    .font(.system(size: codeSize, weight: .bold, design: .rounded)).monospacedDigit()
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.35)
                    .frame(maxWidth: .infinity)
                Spacer(minLength: 4)
                Text(title).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .padding(22)
            .frame(maxWidth: .infinity, minHeight: height - Self.stubHeight)
            .background(Palette.paper, in: SlipPart(side: .top))
            .overlay(SlipPart(side: .top, closed: false).stroke(Palette.slipEdge, lineWidth: 1))
            Text(stub).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 22).padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: Self.stubHeight)
                .background(Palette.paper, in: SlipPart(side: .stub))
                .overlay(SlipPart(side: .stub, closed: false).stroke(Palette.slipEdge, lineWidth: 1))
                .overlay(alignment: .top) { HoleLine(holes: holes) }
                .rotationEffect(.degrees(torn && !reduceMotion ? 9 : 0), anchor: .topTrailing)
                .offset(y: torn && !reduceMotion ? 700 : 0)
                .opacity(torn ? 0 : 1)
        }
    }
}

/// Abrisskante. Mit bekannter Frist ist jedes Loch ein Tag: gefüllt = bleibt noch, nur Umriss = vorbei. Sonst eine neutrale Lochreihe.
struct HoleLine: View {
    var holes: DayHoles? = nil

    var body: some View {
        Group {
            if let holes {
                HStack(spacing: 0) {
                    ForEach(0..<holes.total, id: \.self) { i in
                        if i > 0 { Spacer(minLength: 0) }
                        Circle().fill(i < holes.left ? Palette.accent : Palette.paper)
                            .overlay(Circle().strokeBorder(i < holes.left ? Palette.accent : Palette.hole, lineWidth: 1))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity)
                .offset(y: -4)
            } else {
                GeometryReader { geo in
                    Path { p in
                        p.move(to: CGPoint(x: 16, y: 0))
                        p.addLine(to: CGPoint(x: geo.size.width - 14, y: 0))
                    }
                    .stroke(Palette.slipEdge, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.01, 8]))
                }
            }
        }
        .frame(height: 1, alignment: .top)
        .accessibilityHidden(true)
    }
}

/// Der Schein als Rahmen für eigenen Inhalt: oben die Angaben, unter der Lochlinie die Frist.
struct SlipFrame<Top: View, Stub: View>: View {
    var holes: DayHoles? = nil
    var torn = false
    @ViewBuilder let top: () -> Top
    @ViewBuilder let stub: () -> Stub
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            top()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.paper, in: SlipPart(side: .top, corner: 20, notch: 9))
                .overlay(SlipPart(side: .top, corner: 20, notch: 9, closed: false).stroke(Palette.slipEdge, lineWidth: 1))
            stub()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.paper, in: SlipPart(side: .stub, corner: 20, notch: 9))
                .overlay(SlipPart(side: .stub, corner: 20, notch: 9, closed: false).stroke(Palette.slipEdge, lineWidth: 1))
                .overlay(alignment: .top) { HoleLine(holes: holes) }
                .rotationEffect(.degrees(torn && !reduceMotion ? 6 : 0), anchor: .topTrailing)
                .offset(y: torn && !reduceMotion ? 260 : 0)
                .opacity(torn ? 0 : 1)
        }
    }
}

/// Hauptknopf im Pink der App, 56 pt hoch.
struct PinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Face(configuration: configuration) }

    private struct Face: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(Typo.text(17, .semibold))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16).padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(isEnabled ? Palette.onAccent : Palette.muted)
                .background(isEnabled ? Palette.accent : Palette.card, in: Capsule())
                .opacity(configuration.isPressed ? 0.8 : 1)
                .contentShape(Capsule())
        }
    }
}

/// Solange ein Code zu zeigen ist, leuchtet der Bildschirm voll; danach gilt wieder die Helligkeit von vorher.
struct BrightWhileVisible: ViewModifier {
    let active: Bool
    @Environment(\.scenePhase) private var phase
    @State private var before: CGFloat?

    func body(content: Content) -> some View {
        content
            .onAppear { update(active) }
            .onDisappear { update(false) }
            .onChange(of: active) { _, on in update(on) }
            .onChange(of: phase) { _, now in update(active && now == .active) }
    }

    private func update(_ on: Bool) {
        // Bildschirmfotos und Tests: die Helligkeit des Simulators bleibt, wie sie ist.
        guard !UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        if on, before == nil {
            before = UIScreen.main.brightness
            UIScreen.main.brightness = 1
        } else if !on, let old = before {
            UIScreen.main.brightness = old
            before = nil
        }
    }
}

/// Einfügen-Knopf von Apple in voller Breite: liest die Zwischenablage ohne Rückfrage, weil iOS den Tipp selbst sieht.
struct PasteBar: UIViewRepresentable {
    let onText: (String) -> Void

    func makeUIView(context: Context) -> Host {
        let host = Host()
        host.onText = onText
        host.pasteConfiguration = UIPasteConfiguration(forAccepting: NSString.self)
        let look = UIPasteControl.Configuration()
        look.baseBackgroundColor = UIColor(Palette.accent)
        look.baseForegroundColor = UIColor(Palette.onAccent)
        look.cornerStyle = .capsule
        look.displayMode = .iconAndLabel
        let control = UIPasteControl(configuration: look)
        control.target = host
        control.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(control)
        NSLayoutConstraint.activate([
            control.leadingAnchor.constraint(equalTo: host.leadingAnchor), control.trailingAnchor.constraint(equalTo: host.trailingAnchor),
            control.topAnchor.constraint(equalTo: host.topAnchor), control.bottomAnchor.constraint(equalTo: host.bottomAnchor)
        ])
        return host
    }

    func updateUIView(_ host: Host, context: Context) { host.onText = onText }

    final class Host: UIView {
        var onText: ((String) -> Void)?

        override func canPaste(_ itemProviders: [NSItemProvider]) -> Bool { itemProviders.contains { $0.canLoadObject(ofClass: NSString.self) } }

        override func paste(itemProviders: [NSItemProvider]) {
            guard let first = itemProviders.first(where: { $0.canLoadObject(ofClass: NSString.self) }) else { return }
            _ = first.loadObject(ofClass: NSString.self) { [weak self] value, _ in
                guard let text = value as? String else { return }
                DispatchQueue.main.async { self?.onText?(text) }
            }
        }
    }
}
