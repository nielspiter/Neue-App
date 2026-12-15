import SwiftUI

/// Start „Fernbedienung mit Daumenrad“ (Platz 1, leichter Stil): Geräte-Umschalter oben, Verbindung als Klartext-Satz,
/// rundes Steuerkreuz mit grüner OK-Lampe links, hohes Lautstärke-Rad am rechten Rand für den Daumen.
struct PultView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var showDigits = false
    @State private var reachable: Bool?
    @State private var replyMs: Int?

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                switcher
                statusLine
                if let e = store.lastError { ErrorBar(error: e) { nav.showCheck = true } }
                HStack(alignment: .top, spacing: 12) {
                    VStack(spacing: 10) {
                        HStack(spacing: 8) {
                            PultKey(T("key.power"), symbol: "power", danger: true) { store.press(.power) }
                                .layoutPriority(1)
                            PultKey(T("key.source")) { store.press(.source) }
                            PultKey("123", selected: showDigits) { showDigits.toggle() }
                        }
                        if showDigits { digits } else { dpad.padding(.vertical, 24) }
                        HStack(spacing: 8) {
                            PultKey(T("key.back"), symbol: "arrow.uturn.backward") { store.press(.back) }
                            PultKey(T("key.home"), symbol: "house") { store.press(.home) }
                            PultKey(height: 52, action: { store.press(.mute) }) {
                                Image(systemName: "speaker.slash.fill").font(.system(size: 22, weight: .semibold))
                            }
                            .accessibilityLabel(T("key.mute"))
                        }
                        HStack(spacing: 8) {
                            PultKey(T("key.chDown"), symbol: "chevron.down", repeats: true) { store.press(.channelDown) }
                            PultKey(T("key.chUp"), symbol: "chevron.up", repeats: true) { store.press(.channelUp) }
                        }
                    }
                    VolumeWheel()
                        .frame(width: 74)
                }
                FieldTitle(text: T("pult.hint"))
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .task(id: store.currentID) { await probe() }
    }

    /// Geräte-Schalter: alle Fernseher als Schiebeschalter nebeneinander.
    private var switcher: some View {
        VStack(spacing: 6) {
            FieldTitle(text: T("pult.switch"))
            if store.devices.isEmpty {
                SignalButton(title: T("pult.addFirst"), symbol: "plus") { nav.tab = .devices }
            } else {
                // Geräte als Pillen-Umschalter: gewähltes Gerät weiß mit grünem Punkt, die anderen auf grauem Grund.
                HStack(spacing: 4) {
                    ForEach(store.devices) { d in
                        let on = d.id == store.current?.id
                        Button { store.select(d.id) } label: {
                            HStack(spacing: 6) {
                                if on { Circle().fill(Palette.accent).frame(width: 7, height: 7) }
                                Text(d.name).lineLimit(1).minimumScaleFactor(0.7)
                            }
                            .font(StyleFont.label(15))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(on ? Palette.ink : Palette.sub)
                            .background(on ? Palette.card : Color.clear, in: Capsule())
                            .shadow(color: on ? Palette.shadow : .clear, radius: 6, y: 2)
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                .padding(4)
                .background(Palette.tint, in: Capsule())
            }
        }
    }

    /// „LG OLED65C3 hört dich – antwortet in 40 ms“ als Satz statt Symbol.
    private var statusLine: some View {
        HStack(alignment: .top, spacing: 10) {
            Lamp(state: reachable == nil ? .off : (reachable! ? .ok : .fail)).padding(.top, 5)
            VStack(alignment: .leading, spacing: 2) {
                if let d = store.current {
                    Text(reachable == false ? T("pult.status.off", d.subtitle) :
                            (replyMs.map { T("pult.status.ok", d.subtitle, $0) } ?? T("pult.status.wait", d.subtitle)))
                        .font(StyleFont.text(16, bold: true))
                        .foregroundStyle(Palette.ink)
                    Text(d.host).font(StyleFont.number(13)).foregroundStyle(Palette.sub)
                } else {
                    Text(T("pult.status.none")).font(StyleFont.text(16, bold: true)).foregroundStyle(Palette.ink)
                }
            }
            Spacer()
            // Tastatur und Touchpad als kleine Symbole in der Kopfzeile (Blindtest b), mehr Luft für das Steuerkreuz.
            headerIcon("keyboard", T("key.keyboard"))
            headerIcon("hand.point.up.left", T("key.touchpad"))
        }
        .contentShape(Rectangle())
        .onTapGesture { nav.showCheck = true }
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("check.open"))
    }

    private func headerIcon(_ symbol: String, _ label: String) -> some View {
        Button { nav.showKeyboard = true } label: {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.card, in: Circle())
                .overlay(Circle().stroke(Palette.hair, lineWidth: 1))
        }
        .buttonStyle(PressDim())
        .accessibilityLabel(label)
    }

    /// Steuerkreuz als EIN runder Körper wie im App-Symbol (Blindtest a): Ring ~220 pt, grüner OK-Kern 88 pt, Pfeile ≥ 20 pt.
    private var dpad: some View {
        let ring: CGFloat = 220, core: CGFloat = 88, reach: CGFloat = 76
        return ZStack {
            Circle().fill(Palette.card)
                .overlay(Circle().stroke(Palette.hair, lineWidth: 1))
                .shadow(color: Palette.shadow, radius: 10, y: 4)
            Circle().stroke(Palette.hair, lineWidth: 1).frame(width: core + 22, height: core + 22)
            DpadArrow(symbol: "chevron.up", label: T("key.up")) { store.press(.up) }.offset(y: -reach)
            DpadArrow(symbol: "chevron.down", label: T("key.down")) { store.press(.down) }.offset(y: reach)
            DpadArrow(symbol: "chevron.left", label: T("key.left")) { store.press(.left) }.offset(x: -reach)
            DpadArrow(symbol: "chevron.right", label: T("key.right")) { store.press(.right) }.offset(x: reach)
            // Runde grüne Lampe wie im App-Symbol: die eine Hauptaktion.
            Button { store.press(.ok) } label: {
                Text("OK")
                    .font(StyleFont.label(19))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: core, height: core)
                    .background(Circle().fill(Palette.accent))
                    .contentShape(Circle())
            }
            .buttonStyle(PressDim())
            .accessibilityLabel(T("key.ok"))
        }
        .frame(width: ring, height: ring)
        .frame(maxWidth: .infinity)
    }

    private var digits: some View {
        VStack(spacing: 6) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                ForEach([1, 2, 3, 4, 5, 6, 7, 8, 9], id: \.self) { n in
                    PultKey("\(n)", height: 52) { store.press(.digit(n)) }
                }
                PultKey("", symbol: "info.circle", height: 52) { store.press(.info) }.accessibilityLabel(T("key.info"))
                PultKey("0", height: 52) { store.press(.digit(0)) }
                PultKey("", symbol: "line.3.horizontal", height: 52) { store.press(.menu) }.accessibilityLabel(T("key.menu"))
            }
            .font(StyleFont.number(20))
            if store.current?.brand != .roku { colorKeys }
        }
    }

    private struct ColorKey: Identifiable {
        let key: TVKey
        let color: Color
        let label: String
        var id: String { key.rawValue }
    }

    /// Farbtasten für Videotext und Mediatheken: schmale Farbpillen, Reihenfolge wie auf jeder Fernbedienung.
    private var colorKeys: some View {
        let keys = [ColorKey(key: .red, color: Color(red: 0.85, green: 0.20, blue: 0.18), label: "key.red"),
                    ColorKey(key: .green, color: Color(red: 0.20, green: 0.62, blue: 0.30), label: "key.green"),
                    ColorKey(key: .yellow, color: Color(red: 0.96, green: 0.76, blue: 0.10), label: "key.yellow"),
                    ColorKey(key: .blue, color: Color(red: 0.20, green: 0.42, blue: 0.80), label: "key.blue")]
        return HStack(spacing: 6) {
            ForEach(keys) { c in
                PultKey(height: 34, action: { store.press(c.key) }) {
                    Capsule().fill(c.color).frame(height: 8).padding(.horizontal, 14)
                }
                .accessibilityLabel(T(c.label))
            }
        }
    }

    private func probe() async {
        reachable = nil; replyMs = nil
        guard let d = store.current else { return }
        if d.brand == .demo { reachable = true; replyMs = 12; return }
        let start = Date()
        let open = await TVFinder.isOpen(host: d.host, port: d.brand.probePort, timeout: 1.5)
        reachable = open
        replyMs = open ? Int(Date().timeIntervalSince(start) * 1000) : nil
    }
}

/// Pfeil im runden Steuerkreuz: große Trefferfläche, Festhalten wiederholt alle 0,18 s.
struct DpadArrow: View {
    let symbol: String
    let label: String
    let action: () -> Void
    @State private var timer: Timer?
    @State private var pressed = false

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 22, weight: .semibold))
            .foregroundStyle(pressed ? Palette.accent : Palette.ink)
            .frame(width: 64, height: 64)
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: 60, maximumDistance: 40, pressing: { down in
                pressed = down
                timer?.invalidate(); timer = nil
                if down {
                    action()
                    timer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { _ in Task { @MainActor in action() } }
                }
            }, perform: {})
            .onDisappear { timer?.invalidate(); timer = nil }
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { action() }
    }
}

/// Hohes Lautstärke-Rad (Pillenform): mit dem Daumen schieben = lauter/leiser; Plus/Minus an den Enden.
/// Die echte Lautstärke liefern nicht alle Marken, darum zeigt das Feld die Änderung dieser Sitzung (ehrlich, kein Schein-Wert).
struct VolumeWheel: View {
    @Environment(TVStore.self) private var store
    @State private var delta = 0
    @State private var lastStep: CGFloat = 0
    private let step: CGFloat = 16

    var body: some View {
        VStack(spacing: 0) {
            Button { change(+1) } label: { Image(systemName: "plus").frame(maxWidth: .infinity, minHeight: 52) }
                .accessibilityLabel(T("key.volUp"))
            GeometryReader { geo in
                ZStack {
                    VStack(spacing: 9) {
                        ForEach(0..<Int(geo.size.height / 10), id: \.self) { _ in
                            Rectangle().fill(Palette.tick).frame(height: 1.5).padding(.horizontal, 14)
                        }
                    }
                    Text(delta == 0 ? "±0" : (delta > 0 ? "+\(delta)" : "\(delta)"))
                        .font(StyleFont.number(20))
                        .foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Palette.tint, in: Capsule())
                        .padding(.horizontal, 6)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 4).onChanged { v in
                    let steps = (-v.translation.height / step).rounded(.towardZero)
                    let diff = Int(steps - lastStep)
                    if diff != 0 { change(diff > 0 ? 1 : -1); lastStep += diff > 0 ? 1 : -1 }
                }.onEnded { _ in lastStep = 0 })
            }
            .frame(minHeight: 300)
            Button { change(-1) } label: { Image(systemName: "minus").frame(maxWidth: .infinity, minHeight: 52) }
                .accessibilityLabel(T("key.volDown"))
        }
        .font(.system(size: 20, weight: .semibold))
        .foregroundStyle(Palette.ink)
        .background(Palette.card, in: Capsule())
        .overlay(Capsule().stroke(Palette.hair, lineWidth: 1))
        .shadow(color: Palette.shadow, radius: 8, y: 4)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("pult.volume"))
        .accessibilityAdjustableAction { dir in
            switch dir {
            case .increment: change(+1)
            case .decrement: change(-1)
            @unknown default: break
            }
        }
    }

    private func change(_ d: Int) {
        delta += d
        store.press(d > 0 ? .volumeUp : .volumeDown)
    }
}
