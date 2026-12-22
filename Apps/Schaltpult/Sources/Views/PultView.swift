import SwiftUI

/// Start „Fernbedienung mit Daumen-Schiene“: Kopfzeile, darunter der Fernseher als Umriss mit dem, was er zuletzt gemeldet hat,
/// großes Steuerkreuz im Daumenbereich, Lautstärke-Schiene über die volle Höhe am rechten Rand. Hell und dunkel gleich angeordnet.
struct PultView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var showDigits = ShotArgs.showsDigits
    @State private var reachable: Bool?
    @State private var spark = Spark()
    @State private var screen = CGPoint.zero
    @State private var okCenter = CGPoint.zero
    private let rail: CGFloat = 72

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 16) {
                    if let d = store.current {
                        header
                        TVFrame(device: d, isSilent: reachable == false) { nav.showCheck = true }
                            .center($screen)
                        if let e = store.lastError { ErrorBar(error: e) { nav.showCheck = true } }
                    } else {
                        SignalButton(title: T("pult.addFirst"), symbol: "plus") { nav.tab = .devices }
                    }
                    // Die Schiene ist immer genau so hoch wie die Tasten daneben.
                    keys
                        .padding(.trailing, rail + 14)
                        .overlay(alignment: .trailing) { VolumeRail().frame(width: rail) }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .frame(minHeight: geo.size.height)
                .overlay { SparkDot(spark: spark, target: screen) }
                .coordinateSpace(name: Spark.space)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .environment(spark)
        .task(id: store.currentID) { await probe() }
        .onChange(of: store.answers) { _, _ in reachable = true }
        .onChange(of: store.lastError) { _, e in if e == .notReachable || e == .powerOff { reachable = false } }
    }

    private var keys: some View {
        VStack(spacing: 10) {
            Spacer(minLength: 0)
            if showDigits { digits } else { dpad.padding(.vertical, 8) }
            Spacer(minLength: 0)
            HStack(spacing: 8) {
                PultKey(T("key.back"), symbol: "arrow.uturn.backward", size: 14) { store.press(.back) }
                PultKey(T("key.home"), symbol: "house", size: 14) { store.press(.home) }
                PultKey(height: 52, action: { store.press(.mute) }) {
                    Image(systemName: "speaker.slash.fill").font(.system(size: 22, weight: .semibold))
                }
                .accessibilityLabel(T("key.mute"))
            }
            HStack(spacing: 8) {
                PultKey(T("key.chDown"), symbol: "chevron.down", repeats: true) { store.press(.channelDown) }
                PultKey(T("key.chUp"), symbol: "chevron.up", repeats: true) { store.press(.channelUp) }
            }
            // Selten gebraucht, aber immer am selben Ort.
            HStack(spacing: 8) {
                PultKey(T("key.source")) { store.press(.source) }
                PultKey("123", selected: showDigits) { showDigits.toggle() }
                PultKey(height: 52, action: { nav.showKeyboard = true }) {
                    Image(systemName: "keyboard").font(.system(size: 20, weight: .medium))
                }
                .accessibilityLabel(T("key.keyboard"))
            }
        }
    }

    /// Eine Zeile: Lampe und Name (öffnet die Geräte-Auswahl), rechts Ein/Aus.
    private var header: some View {
        HStack(spacing: 12) {
            Menu {
                ForEach(store.devices) { d in
                    Button { store.select(d.id) } label: {
                        if d.id == store.current?.id { Label(d.name, systemImage: "checkmark") } else { Text(d.name) }
                    }
                }
                Divider()
                Button(T("check.title"), systemImage: "checklist") { nav.showCheck = true }
                Button(T("devices.add"), systemImage: "plus") { nav.addDevice = true; nav.tab = .devices }
            } label: {
                HStack(spacing: 10) {
                    Lamp(state: reachable == nil ? .off : (reachable! ? .ok : .fail))
                    Text(store.current?.name ?? "").font(StyleFont.label(22)).lineLimit(1)
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.sub)
                }
                .foregroundStyle(Palette.ink)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .accessibilityHint(T("pult.switch"))
            Spacer(minLength: 8)
            Button { store.press(.power) } label: {
                Image(systemName: "power")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Palette.power)
                    .frame(width: 48, height: 48)
                    .background(Palette.card, in: Circle())
                    .shadow(color: Palette.shadow, radius: 8, y: 4)
                    .contentShape(Circle())
            }
            .buttonStyle(PressDim())
            .accessibilityLabel(store.powerTitle)
        }
    }

    /// Steuerkreuz als EIN runder Körper wie im App-Symbol (Blindtest a): Ring 240 pt, grüner OK-Kern 92 pt, Pfeile ≥ 20 pt.
    private var dpad: some View {
        let ring: CGFloat = 240, core: CGFloat = 92, reach: CGFloat = 84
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
            Button { spark.fly(from: okCenter); store.press(.ok) } label: {
                Text("OK")
                    .font(StyleFont.key(19))
                    .foregroundStyle(Palette.onAccent)
                    .frame(width: core, height: core)
                    .background(Circle().fill(Palette.accent))
                    .contentShape(Circle())
            }
            .buttonStyle(PressDim())
            .center($okCenter)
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
        reachable = nil
        guard let d = store.current else { return }
        if d.brand == .demo { reachable = true } else {
            reachable = await TVFinder.isOpen(host: d.host, port: d.brand.probePort, timeout: 1.5)
            // Hat der Router ihm eine neue Adresse gegeben, findet Zapuno ihn von selbst wieder.
            if reachable == false, d.id == store.current?.id, await store.findAgain(d) { reachable = true }
        }
        guard let now = store.current else { return }
        // Erst nach der Kopplung fragen, sonst erschiene am Fernseher ungefragt „Zulassen?“.
        let paired = now.brand.pairing == .none || PairingStore.secret(for: now) != nil
        if reachable == true && paired { await store.refreshVolume() }
    }
}

/// Pfeil im runden Steuerkreuz: große Trefferfläche, Festhalten wiederholt alle 0,18 s.
struct DpadArrow: View {
    let symbol: String
    let label: String
    let action: () -> Void
    @State private var timer: Timer?
    @State private var pressed = false
    @State private var center = CGPoint.zero
    @Environment(Spark.self) private var spark: Spark?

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
                    spark?.fly(from: center)
                    action()
                    timer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { _ in Task { @MainActor in action() } }
                }
            }, perform: {})
            .onDisappear { timer?.invalidate(); timer = nil }
            .center($center)
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { action() }
    }
}

/// Lautstärke-Schiene über die volle Pulthöhe: mit dem Daumen schieben oder an den Enden tippen.
/// Verrät der Fernseher seine Lautstärke, zeigen Füllung und Griff den echten Wert; sonst trägt der Griff nur Pfeile (kein Schein-Wert).
struct VolumeRail: View {
    @Environment(TVStore.self) private var store
    @Environment(Spark.self) private var spark: Spark?
    @State private var center = CGPoint.zero
    @State private var lastStep: CGFloat = 0
    /// Verschiebung des Griffs ohne Rückmeldung; federt nach dem Loslassen zurück.
    @State private var pull: CGFloat = 0
    private let step: CGFloat = 16
    private let handle: CGFloat = 48
    private let end: CGFloat = 52

    var body: some View {
        GeometryReader { geo in
            let room = max(1, geo.size.height - 2 * end - handle)
            let share = CGFloat(store.volume?.share ?? 0.5)
            let limit = room / 2
            // Abstand des Griffs vom unteren Rand.
            let rest = end + room * share + (store.volume == nil ? min(limit, max(-limit, pull)) : 0)
            ZStack(alignment: .bottom) {
                Palette.rail
                if store.volume != nil {
                    Palette.accent.frame(height: rest + handle / 2)
                }
                VStack {
                    endButton("plus", T("key.volUp"), onFill: false) { change(+1) }
                    Spacer(minLength: 0)
                    endButton("minus", T("key.volDown"), onFill: store.volume != nil) { change(-1) }
                }
                grip.offset(y: -rest)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 4).onChanged { v in
                pull = -v.translation.height
                let steps = (-v.translation.height / step).rounded(.towardZero)
                if steps != lastStep { change(steps > lastStep ? 1 : -1); lastStep += steps > lastStep ? 1 : -1 }
            }.onEnded { _ in
                lastStep = 0
                withAnimation(.snappy) { pull = 0 }
            })
        }
        .frame(minHeight: 300)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .center($center)
        .animation(.snappy, value: store.volume)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pult.volume"))
        .accessibilityValue(store.volume.map { "\($0.level)" } ?? "")
        .accessibilityAdjustableAction { dir in
            switch dir {
            case .increment: change(+1)
            case .decrement: change(-1)
            @unknown default: break
            }
        }
    }

    private var grip: some View {
        Group {
            if let v = store.volume {
                Text("\(v.level)").font(StyleFont.keyNumber(28)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
            } else {
                VStack(spacing: 5) {
                    Image(systemName: "chevron.up")
                    Image(systemName: "chevron.down")
                }
                .font(.system(size: 14, weight: .bold))
            }
        }
        .foregroundStyle(Palette.ink)
        .frame(width: 64, height: handle)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.14), radius: 5, y: 2)
        .allowsHitTesting(false)
    }

    private func endButton(_ symbol: String, _ label: String, onFill: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(onFill ? Palette.onAccent : Palette.ink)
                .frame(maxWidth: .infinity, minHeight: end)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityLabel(label)
    }

    private func change(_ d: Int) {
        spark?.fly(from: center)
        store.press(d > 0 ? .volumeUp : .volumeDown)
    }
}
