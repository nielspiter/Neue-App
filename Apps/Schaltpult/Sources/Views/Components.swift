import SwiftUI

/// Taste im leichten Stil (Projektstandard Design): hellgraue, weich gerundete Fläche, feine Linie, Systemschrift. Festhalten wiederholt (Lautstärke, Pfeile).
struct PultKey<Label: View>: View {
    var lit = false
    /// Zustand „an“ (z. B. Zahlenblock offen): nur farbiger Rahmen. Volle Akzentfarbe bleibt der einen Hauptaktion vorbehalten.
    var selected = false
    var height: CGFloat = 52
    let action: () -> Void
    var repeats = false
    let label: () -> Label
    @State private var timer: Timer?
    @State private var pressed = false
    @State private var center = CGPoint.zero
    @Environment(Spark.self) private var spark: Spark?

    init(lit: Bool = false, height: CGFloat = 52, action: @escaping () -> Void, repeats: Bool = false,
         @ViewBuilder label: @escaping () -> Label) {
        self.lit = lit; self.height = height; self.action = action; self.repeats = repeats; self.label = label
    }

    var body: some View {
        if repeats {
            // Festhalten: sofort ein Schritt, dann alle 0,18 s weiter, bis der Finger losgeht.
            face(pressed)
                .onLongPressGesture(minimumDuration: 60, maximumDistance: 40, pressing: { down in
                    pressed = down
                    timer?.invalidate(); timer = nil
                    if down {
                        fire()
                        timer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { _ in Task { @MainActor in action() } }
                    }
                }, perform: {})
                .onDisappear { timer?.invalidate(); timer = nil }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { action() }
        } else {
            Button(action: fire) { face(false) }
                .buttonStyle(PressDim())
        }
    }

    private func fire() {
        spark?.fly(from: center)
        action()
    }

    private func face(_ down: Bool) -> some View {
        label()
            .font(StyleFont.key(16))
            .foregroundStyle(lit ? Palette.onAccent : Palette.ink)
            .padding(.horizontal, 10)
            .center($center)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(lit ? Palette.accent : (down ? Palette.tint : Palette.card), in: RoundedRectangle(cornerRadius: Palette.keyRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Palette.keyRadius, style: .continuous).stroke(selected ? Palette.accent : Palette.hair,
                                lineWidth: selected ? 2 : 1))
            .contentShape(RoundedRectangle(cornerRadius: Palette.keyRadius, style: .continuous))
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Gedrückt: Fläche kurz abgeblendet.
struct PressDim: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.65 : 1)
    }
}

extension PultKey where Label == AnyView {
    /// `size`: kleiner, wenn Symbol und Wort in eine schmale Taste müssen – für alle Tasten einer Reihe gleich.
    init(_ title: String, symbol: String? = nil, size: CGFloat = 16, lit: Bool = false, selected: Bool = false, height: CGFloat = 52,
         repeats: Bool = false, action: @escaping () -> Void) {
        self.lit = lit; self.selected = selected; self.height = height; self.repeats = repeats; self.action = action
        self.label = {
            AnyView(HStack(spacing: size < 16 ? 4 : 6) {
                if let symbol { Image(systemName: symbol).font(.system(size: size - 1, weight: .semibold)) }
                if !title.isEmpty { Text(title).font(StyleFont.key(size)).lineLimit(1).minimumScaleFactor(0.6) }
            })
        }
    }
}

/// Runde Meldelampe wie im App-Symbol (grün = gut, orange = Achtung, rot = Fehler, grau = offen).
struct Lamp: View {
    enum Status { case ok, warn, fail, off }
    let state: Status
    var size: CGFloat = 12
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
    private var color: Color {
        switch state {
        case .ok: Palette.ok
        case .warn: Palette.caution
        case .fail: Palette.warn
        case .off: Palette.hair
        }
    }
}

/// Kleine graue Überschrift über einem Feld.
struct FieldTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(StyleFont.text(13))
            .foregroundStyle(Palette.sub)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seitentitel links, groß.
struct PageTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(StyleFont.label(30))
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Hauptknopf: grüne Pille (eine je Bildschirm); `filled: false` = feine Pille.
struct SignalButton: View {
    let title: String
    var symbol: String? = nil
    var filled = true
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol { Image(systemName: symbol) }
                Text(title)
            }
            .font(StyleFont.button(17))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(filled ? Palette.onAccent : Palette.ink)
            .background(filled ? Palette.accent : Palette.card, in: Capsule())
            .overlay(Capsule().stroke(filled ? Color.clear : Palette.hair, lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Hellgraue Karte mit Haarlinie.
struct Panel<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 10, content: content)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.hair, lineWidth: 1))
    }
}

/// Fehlerzeile mit Klartext und genau einem Weg weiter: neu koppeln, wenn der Fernseher Zapuno nicht mehr kennt, sonst die Prüfung.
struct ErrorBar: View {
    let error: TVError
    var onCheck: (() -> Void)?
    /// Nur bei Marken mit Kopplung.
    var onPair: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        let layout = size.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                                              : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
        layout {
            Text(T(error.messageKey)).font(StyleFont.text(15)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if error.asksPairing, let onPair {
                button("devices.repair", onPair)
            } else if let onCheck {
                button("check.open", onCheck)
            }
        }
        .padding(12)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.warn.opacity(0.5), lineWidth: 1))
    }

    private func button(_ key: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(T(key)).font(StyleFont.label(15)).foregroundStyle(Palette.accent).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Fehlerzeile der Seiten mit Umriss. Antwortet er gar nicht, sagt das schon der Umriss; dann hier nur, was darüber hinausgeht.
struct PageError: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    var also: TVError?

    /// nil, wenn der Umriss schon alles sagt.
    private var error: TVError? {
        guard let e = also ?? store.lastError else { return nil }
        return store.reachable == false && (e == .notReachable || e == .timeout) ? nil : e
    }

    private var pair: (() -> Void)? {
        guard let d = store.current, d.brand.pairing != .none else { return nil }
        return { nav.pairAgain(d) }
    }

    /// Ist er aus, steht „Prüfen“ schon im Umriss.
    private var check: (() -> Void)? {
        store.reachable == false ? nil : { nav.showCheck = true }
    }

    var body: some View {
        if let error { ErrorBar(error: error, onCheck: check, onPair: pair) }
    }
}

extension View {
    /// Hintergrund des Stils über die ganze Fläche.
    func stellwerkBackground() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }
}
