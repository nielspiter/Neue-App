import SwiftUI
import PhotoCore

/// Ein Farbfeld. Antippen zeigt die Farbe groß (zum Danebenhalten im Laden).
struct SwatchView: View {
    let color: UInt32
    var name: String? = nil
    var size: CGFloat = 44
    var marked = false
    var onTap: (() -> Void)? = nil

    var body: some View {
        if let onTap {
            Button {
                Haptics.tick()
                onTap()
            } label: { face }
            .buttonStyle(.plain)
            .accessibilityLabel(name ?? ColorMath.word(color))
            .accessibilityHint(T("swatch.hint"))
        } else {
            face.accessibilityLabel(name ?? ColorMath.word(color))
        }
    }

    private var face: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
        return shape
            .fill(Color(hex: color))
            .frame(width: size, height: size)
            .overlay { shape.strokeBorder(Color.primary.opacity(0.12), lineWidth: 1) }
            .overlay {
                if marked {
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.36, weight: .bold))
                        .foregroundStyle(ColorMath.luminance(color) > 0.6 ? Color.black : Color.white)
                }
            }
    }
}

/// Mehrere Farbfelder in einer umbrechenden Reihe.
struct SwatchGrid: View {
    let colors: [UInt32]
    var size: CGFloat = 44
    var onTap: ((UInt32) -> Void)? = nil

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(Array(colors.enumerated()), id: \.offset) { _, color in
                SwatchView(color: color, size: size, onTap: onTap == nil ? nil : { onTap?(color) })
            }
        }
    }
}

/// Benannte Farben (Make-up, Haar) als Liste mit Farbfeld.
struct NamedSwatchRow: View {
    @Environment(\.theme) private var theme
    let swatch: Swatch
    var note: String? = nil
    var onTap: ((UInt32) -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            if let value = swatch.value {
                SwatchView(color: value, name: swatch.name, size: 36, onTap: onTap == nil ? nil : { onTap?(value) })
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(swatch.name).font(theme.font(.subheadline, weight: .semibold))
                if let note, !note.isEmpty {
                    Text(note).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
    }
}

/// Merkmal als Skala zwischen zwei Polen (z. B. kühl – warm) mit Markierung.
struct TraitScale: View {
    @Environment(\.theme) private var theme
    let title: String
    let left: String
    let right: String
    let position: Double
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title).font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                Text(value).font(theme.font(.subheadline)).foregroundStyle(theme.accent)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(theme.gradient).opacity(0.35).frame(height: 8)
                    Circle()
                        .fill(theme.accent)
                        .overlay(Circle().stroke(Color.cardBackground, lineWidth: 3))
                        .frame(width: 20, height: 20)
                        .offset(x: max(0, min(proxy.size.width - 20, proxy.size.width * position - 10)))
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 20)
            HStack {
                Text(left)
                Spacer()
                Text(right)
            }
            .font(theme.font(.caption))
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value)")
    }
}

/// Urteil als farbiges Abzeichen.
struct VerdictBadge: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict
    var large = false

    static func tint(_ verdict: Verdict, theme: Theme) -> Color {
        switch verdict {
        case .great: return theme.accent
        case .good: return .green
        case .careful: return .orange
        case .avoid: return .red
        }
    }

    private var tint: Color { Self.tint(verdict, theme: theme) }

    var body: some View {
        Label(verdict.title, systemImage: verdict.symbol)
            .font(theme.font(large ? .headline : .caption, weight: .semibold))
            .padding(.horizontal, large ? 14 : 8)
            .padding(.vertical, large ? 8 : 4)
            .foregroundStyle(tint)
            .background(tint.opacity(0.12), in: Capsule())
    }
}

/// Farbe bildschirmfüllend: zum Vergleichen neben Stoff im Laden. Bildschirm bleibt dafür hell.
struct ColorShowView: View {
    let color: UInt32
    let onClose: () -> Void

    var body: some View {
        let dark = ColorMath.luminance(color) < 0.6
        ZStack(alignment: .bottom) {
            Color(hex: color).ignoresSafeArea()
            VStack(spacing: 8) {
                Text(ColorMath.word(color)).font(.title2.weight(.bold))
                Text(ColorMath.hexString(color)).font(.callout.monospaced())
                Text(T("show.hint")).font(.footnote).multilineTextAlignment(.center).padding(.horizontal, 32)
                Button(T("common.close"), action: onClose)
                    .font(.headline)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.top, 8)
            }
            .foregroundStyle(dark ? Color.white : Color.black)
            .padding(.bottom, 40)
        }
        .onTapGesture(perform: onClose)
        .accessibilityAddTraits(.isModal)
    }
}

/// Licht-Check vor dem Selfie: vier Punkte zum Abhaken. Nichts ist Pflicht, aber es macht das Ergebnis genauer.
struct LightCheckSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @State private var checked: Set<Int> = []
    let onStart: () -> Void

    private let items: [(String, String)] = [
        ("sun.max.fill", "light.1"),
        ("face.smiling", "light.2"),
        ("tshirt.fill", "light.3"),
        ("camera.filters", "light.4")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(T("light.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
                    VStack(spacing: 10) {
                        ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                            row(index: index, symbol: item.0, key: item.1)
                        }
                    }
                    Label(T("light.privacy"), systemImage: "lock.fill")
                        .font(theme.font(.footnote))
                        .foregroundStyle(.secondary)
                    Label(T("light.camera"), systemImage: "camera.rotate")
                        .font(theme.font(.footnote))
                        .foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 6) {
                    Button(action: onStart) {
                        Label(checked.count == items.count ? T("light.start.ready") : T("light.start"), systemImage: "camera.fill")
                    }
                    .buttonStyle(.primary)
                    Text(T("light.count", checked.count, items.count)).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.bar)
            }
            .screenBackground()
            .navigationTitle(T("light.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
    }

    private func row(index: Int, symbol: String, key: String) -> some View {
        let on = checked.contains(index)
        return Button {
            Haptics.tick()
            if on { checked.remove(index) } else { checked.insert(index) }
        } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(theme.accent)
                    .frame(width: 32)
                VStack(alignment: .leading, spacing: 3) {
                    Text(T(key)).font(theme.font(.headline, weight: .semibold))
                    Text(T("\(key).d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(on ? theme.accent : Color.secondary.opacity(0.5))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface(selected: on)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Farbpass zum Teilen oder Speichern (wird als Bild gerendert).
struct ColorPassCard: View {
    let type: SeasonType

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("pass.label")).font(.caption.weight(.semibold)).textCase(.uppercase).opacity(0.8)
            Text(type.title).font(.system(size: 30, weight: .bold))
            Text(type.season.title).font(.headline).opacity(0.85)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                ForEach(Array(type.palette.enumerated()), id: \.offset) { _, color in
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color(hex: color))
                        .frame(height: 52)
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(.white.opacity(0.6), lineWidth: 1))
                }
            }
            HStack(spacing: 6) {
                Text(T("pass.avoid")).font(.caption.weight(.semibold))
                ForEach(Array(type.avoid.enumerated()), id: \.offset) { _, color in
                    Circle().fill(Color(hex: color)).frame(width: 18, height: 18)
                        .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
                }
            }
            Text("Farbsaison").font(.caption2.weight(.semibold)).opacity(0.7)
        }
        .foregroundStyle(.white)
        .padding(22)
        .frame(width: 340)
        .background(
            LinearGradient(colors: [Color(hex: 0x3A1636), Color(hex: 0x7A2E6E)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

/// Kennung für Farben, die bildschirmfüllend gezeigt werden.
struct ShownColor: Identifiable {
    let value: UInt32
    var id: UInt32 { value }
}

/// Tücher-Probe: eine Farbe wie ein Tuch unter das eigene Gesicht legen und zwischen Palette und
/// Meide-Farben wechseln. So sieht man selbst, welche Farbe das Gesicht frischer wirken lässt.
struct DrapeView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let type: SeasonType
    @State private var showAvoid = false
    @State private var selected: UInt32?

    private var colors: [UInt32] { showAvoid ? type.avoid : type.palette }
    private var current: UInt32 { selected ?? colors[0] }

    var body: some View {
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("drape.title")).font(theme.font(.headline, weight: .semibold))
                    Text(T("drape.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                ZStack(alignment: .bottom) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 300)
                        .frame(maxWidth: .infinity)
                        .clipped()
                    DrapeShape()
                        .fill(Color(hex: current))
                        .frame(height: 110)
                        .shadow(color: .black.opacity(0.18), radius: 6, y: -2)
                        .animation(.easeInOut(duration: 0.25), value: current)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("drape.a11y", ColorMath.word(current)))
                Picker(T("drape.title"), selection: $showAvoid) {
                    Text(T("drape.palette")).tag(false)
                    Text(T("drape.avoid")).tag(true)
                }
                .pickerStyle(.segmented)
                .onChange(of: showAvoid) { _, _ in selected = nil }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(colors.enumerated()), id: \.offset) { _, color in
                            SwatchView(color: color, size: 40, marked: color == current) { selected = color }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }
}

/// Form eines umgelegten Tuchs: unten breit, oben mit Ausschnitt in der Mitte.
struct DrapeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.25))
        path.addQuadCurve(to: CGPoint(x: rect.midX - rect.width * 0.18, y: rect.minY + rect.height * 0.1),
                          control: CGPoint(x: rect.width * 0.15, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.midX + rect.width * 0.18, y: rect.minY + rect.height * 0.1),
                          control: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.75))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.25),
                          control: CGPoint(x: rect.width * 0.85, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
