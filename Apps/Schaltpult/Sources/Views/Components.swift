import SwiftUI

/// Pult-Taste im Stil „Stellwerk“: eckig, Haarlinie, Beschriftung in Schmalschrift. Festhalten wiederholt (Lautstärke, Pfeile).
struct PultKey<Label: View>: View {
    var lit = false
    /// Zustand „an“ (z. B. Zahlenblock offen): nur gelber Rahmen. Volles Gelb bleibt der einen Hauptaktion vorbehalten.
    var selected = false
    var danger = false
    var height: CGFloat = 52
    let action: () -> Void
    var repeats = false
    let label: () -> Label
    @State private var timer: Timer?
    @State private var pressed = false

    init(lit: Bool = false, danger: Bool = false, height: CGFloat = 52, action: @escaping () -> Void, repeats: Bool = false,
         @ViewBuilder label: @escaping () -> Label) {
        self.lit = lit; self.danger = danger; self.height = height; self.action = action; self.repeats = repeats; self.label = label
    }

    var body: some View {
        if repeats {
            // Festhalten: sofort ein Schritt, dann alle 0,18 s weiter, bis der Finger losgeht.
            face(pressed)
                .onLongPressGesture(minimumDuration: 60, maximumDistance: 40, pressing: { down in
                    pressed = down
                    timer?.invalidate(); timer = nil
                    if down {
                        action()
                        timer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { _ in Task { @MainActor in action() } }
                    }
                }, perform: {})
                .onDisappear { timer?.invalidate(); timer = nil }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { action() }
        } else {
            Button(action: action) { face(false) }
                .buttonStyle(PressDim())
        }
    }

    private func face(_ down: Bool) -> some View {
        label()
            .font(StyleFont.label(15))
            .textCase(.uppercase)
            .tracking(0.6)
            .foregroundStyle(lit ? Palette.onAccent : Palette.ink)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(lit ? Palette.accent : (down ? Palette.tint : Palette.card))
            .overlay(Rectangle().stroke(danger ? Palette.warn : (selected ? Palette.accent : Palette.hair),
                                        lineWidth: danger || selected ? 2 : 1))
            .contentShape(Rectangle())
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Gedrückt: Fläche kurz abgedunkelt (statt Federn oder Schatten).
struct PressDim: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.65 : 1)
    }
}

extension PultKey where Label == AnyView {
    init(_ title: String, symbol: String? = nil, lit: Bool = false, selected: Bool = false, danger: Bool = false, height: CGFloat = 52,
         repeats: Bool = false, action: @escaping () -> Void) {
        self.lit = lit; self.selected = selected; self.danger = danger; self.height = height; self.repeats = repeats; self.action = action
        self.label = {
            AnyView(HStack(spacing: 6) {
                if let symbol { Image(systemName: symbol).font(.system(size: 15, weight: .semibold)) }
                if !title.isEmpty { Text(title) }
            })
        }
    }
}

/// Quadratische Meldelampe (grün = gut, gelb = Achtung, rot = Fehler, grau = offen).
struct Lamp: View {
    enum Status { case ok, warn, fail, off }
    let state: Status
    var size: CGFloat = 12
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: size, height: size)
            .overlay(Rectangle().stroke(Palette.ink.opacity(0.25), lineWidth: 1))
            .accessibilityHidden(true)
    }
    private var color: Color {
        switch state {
        case .ok: Palette.ok
        case .warn: Palette.accent
        case .fail: Palette.warn
        case .off: Palette.hair
        }
    }
}

/// Kleine Überschrift über einem Feld („GERÄT · SCHALTER“).
struct FieldTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(StyleFont.label(12))
            .tracking(1.2)
            .textCase(.uppercase)
            .foregroundStyle(Palette.sub)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seitentitel links, groß, in Schmalschrift.
struct PageTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(StyleFont.label(30))
            .textCase(.uppercase)
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Hauptknopf: gelbe Fläche, eckig.
struct SignalButton: View {
    let title: String
    var symbol: String? = nil
    var filled = true
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol { Image(systemName: symbol) }
                Text(title).textCase(.uppercase)
            }
            .font(StyleFont.label(16))
            .tracking(0.6)
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(filled ? Palette.onAccent : Palette.ink)
            .background(filled ? Palette.accent : Color.clear)
            .overlay(Rectangle().stroke(filled ? Palette.accent : Palette.hair, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

/// Feld mit Haarlinie (statt Schatten).
struct Panel<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 10, content: content)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card)
            .overlay(Rectangle().stroke(Palette.hair, lineWidth: 1))
    }
}

/// Fehlerzeile mit Klartext und Weg zur Prüfung (kein stilles Versagen).
struct ErrorBar: View {
    let error: TVError
    let onCheck: () -> Void
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Lamp(state: .fail).padding(.top, 4)
            Text(T(error.messageKey)).font(StyleFont.text(15)).foregroundStyle(Palette.ink)
            Spacer(minLength: 4)
            Button(T("check.open"), action: onCheck).font(StyleFont.label(13)).foregroundStyle(Palette.accent)
        }
        .padding(10)
        .background(Palette.tint)
        .overlay(Rectangle().stroke(Palette.warn, lineWidth: 1))
    }
}

extension View {
    /// Hintergrund des Stils über die ganze Fläche.
    func stellwerkBackground() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }
}
