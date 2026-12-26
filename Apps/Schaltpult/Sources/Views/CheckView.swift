import SwiftUI
import Accessibility

/// Verbindung prüfen: vier Punkte. Nur der gescheiterte trägt einen Satz, und der Knopf ist der nächste richtige Schritt.
struct CheckView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @State private var result: ConnectionCheck?
    @State private var showsSteps = ShotArgs.has("open")
    @Environment(\.scenePhase) private var phase

    /// Der Fernseher kennt Zapuno nicht: Nochmal prüfen hülfe nicht. Marken ohne Kopplung koppeln nie.
    private var needsPairing: Bool { result?.needsPairing == true && store.current?.brand.pairing != TVBrand.Pairing.none }

    /// Ohne Kopplung (Roku, Philips) zeigt nur eine Taste, ob er sich steuern lässt.
    private var needsKey: Bool { result?.needsKey == true || ((result?.needsPairing == true || (isBlocked && store.refusedKey)) && !needsPairing) }
    private var isBlocked: Bool { result?.lines.contains { $0.key == "check.allow" && $0.status == .fail } == true }

    /// Erreichbar, aber aus: Dann ist das Pult nicht bereit.
    private var isOff: Bool { result?.isOff == true }

    /// Was am Fernseher einzustellen ist, wenn es am Zugriff hängt.
    private var steps: [String] {
        guard isBlocked else { return [] }
        return store.current.map { Guide.steps(for: $0.brand) } ?? []
    }

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("check.title")) { nav.close(.check) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Offene Anleitung: Sie braucht den Platz, der Fernseher weicht.
                    if steps.isEmpty || !showsSteps { picture } else { Color.clear.frame(height: 12) }
                    ForEach(result?.lines ?? Self.open, id: \.key) { CheckRow(line: $0) }
                    if !steps.isEmpty {
                        FoldRow(title: T("label.setup"), value: nil, isOpen: $showsSteps) {
                            ForEach(Array(steps.enumerated()), id: \.offset) { i, key in
                                Text("\(i + 1). " + T(key)).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.top, 8)
                    }
                    if let result, result.allGood || result.isUnsure {
                        Text(T(result.isUnsure ? "check.unsure" : "check.allGood")).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                    } else if isOff && !store.turnsOn {
                        Text(T("tafel.turnOn")).font(StyleFont.text(20, .semibold)).foregroundStyle(Palette.say)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                    }
                }
                .padding(.horizontal, 24).padding(.bottom, SoftBottom.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom()
            buttons.padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 24)
        }
        .pageBackground()
        .task { await run() }
        // Zurück aus den Einstellungen: von selbst noch einmal prüfen.
        .onChange(of: phase) { _, now in if now == .active && result?.needsSettings == true { Task { await run() } } }
    }

    /// Solange geprüft wird, sind alle vier Kreise leer.
    private static let open = ["check.wifi", "check.reach", "check.allow", "check.speed"].map { ConnectionCheck.Line(key: $0, status: .pending) }

    private var picture: some View {
        let low = Screen.isLow, bad = isOff || result?.lines.contains { $0.status == .fail } == true
        let size = low ? CGSize(width: 162, height: 99) : CGSize(width: 216, height: 132)
        return TVDrawing(size: size, line: 3, color: bad ? Palette.sub : Palette.ink) {
            if isOff { Text(T("key.power")).font(.system(size: size.height / 3, weight: .semibold)).foregroundStyle(Palette.sub).lineLimit(1).fixedSize() } else {
                RestMark(height: size.height * 0.455, still: bad)
            }
        }
            .frame(maxWidth: .infinity)
            .padding(.top, 24).padding(.bottom, low ? 28 : 44)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var buttons: some View {
        if result?.allGood == true {
            MainButton(title: T("check.done")) { nav.home() }
        } else if result?.isUnsure == true {
            MainButton(title: T("check.done")) { nav.home() }
            TextButton(title: T("check.again")) { Task { await run() } }
        } else if isOff && store.turnsOn {
            // Beispiel-Fernseher: Zapuno schaltet ihn selbst ein.
            MainButton(title: T("power.on.title")) { store.press(.power); Task { await run() } }
        } else if store.current == nil && result != nil {
            // Nichts zu prüfen: Der nächste Schritt ist ein Fernseher. Ohne einen ist die Suche die Startseite.
            MainButton(title: T("devices.add")) { nav.home() }
        } else if result?.needsSettings == true {
            SettingsButton()
            TextButton(title: T("check.again")) { Task { await run() } }
        } else if needsPairing {
            MainButton(title: T("devices.repair")) { nav.close(.check); connector.repair(store.current) }
            TextButton(title: T("check.again")) { Task { await run() } }
        } else if needsKey {
            MainButton(title: T("check.try")) { Task { result = nil; await store.tryKey(); await run() } }
        } else {
            MainButton(title: T("check.again")) { Task { await run() } }.disabled(result == nil)
        }
    }

    private func run() async {
        result = nil
        let new = await store.check()
        result = new
        if UIAccessibility.isVoiceOverRunning {
            AccessibilityNotification.Announcement(T(new.isOff && store.turnsOn ? "key.power" : new.nextStepKey ?? "check.allGood")).post()
        }
    }
}

private struct CheckRow: View {
    let line: ConnectionCheck.Line

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Image(systemName: look.symbol).font(.system(size: 20, weight: line.status == .pending ? .regular : .bold))
                .foregroundStyle(look.color).frame(width: 28)
                .accessibilityLabel(T(look.word))
            VStack(alignment: .leading, spacing: 6) {
                Text(T(line.key)).font(StyleFont.text(20, .semibold)).foregroundStyle(line.status == .pending ? Palette.sub : Palette.ink)
                if let key = line.detailKey { Text(T(key)).font(StyleFont.text(17)).foregroundStyle(Palette.ink) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if let ms = line.ms { Text(verbatim: "\(ms) ms").font(StyleFont.text(17, .medium)).monospacedDigit().foregroundStyle(Palette.sub).fixedSize() }
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }

    private var look: (symbol: String, color: Color, word: String) {
        switch line.status {
        case .ok: ("checkmark", Palette.blue, "a11y.ok")
        case .warn: ("exclamationmark", Palette.bad, "a11y.warn")
        case .fail: ("xmark", Palette.bad, "a11y.fail")
        case .pending: ("circle", Palette.rim, "a11y.pending")
        }
    }
}
