import SwiftUI
import PhotoCore

/// Hauptknopf (Granat, Kapsel, gefüllt) – Variante capsule, solid.
struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = Palette.garnet

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textRole(.bodyStrong)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(color, in: Capsule())
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: Motion.release), value: configuration.isPressed)
    }
}

/// Zweiter Knopf mit Rand (z. B. „Periode endet“, „Periodentage bearbeiten“).
struct OutlineButtonStyle: ButtonStyle {
    var color: Color = Palette.garnet

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textRole(.bodyStrong)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 50)
            .overlay(Capsule().strokeBorder(color, lineWidth: 2))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Zyklus als Ring aus Tagespunkten (Entwurf Start-A1, Signatur-Moment): Periode Granat, fruchtbar Salbei, heute groß.
struct CycleRing: View {
    let length: Int
    let today: Int?
    let periodDays: Int
    /// Fruchtbare Tage im Zyklus (1-basiert), leer wenn ausgeblendet.
    let fertile: ClosedRange<Int>?
    var size: CGFloat = 240

    var body: some View {
        let n = max(length, 1)
        ZStack {
            ForEach(1...n, id: \.self) { d in
                let angle = Angle.degrees(-90 + 360 * Double(d - 1) / Double(n))
                let isToday = d == today
                Circle()
                    .fill(color(for: d))
                    .frame(width: isToday ? 16 : 10, height: isToday ? 16 : 10)
                    .overlay {
                        if isToday { Circle().stroke(Palette.plum, lineWidth: 2.5).frame(width: 28, height: 28) }
                    }
                    .offset(x: cos(angle.radians) * (size / 2 - 18), y: sin(angle.radians) * (size / 2 - 18))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func color(for d: Int) -> Color {
        if d == today { return Palette.plum }
        if d <= periodDays { return Palette.garnet }
        if let fertile, fertile.contains(d) { return Palette.sage }
        return Palette.quiet
    }
}

/// Kachel auf „Heute“ (Variante tiles).
struct Tile: View {
    let systemImage: String
    let tint: Color
    let tintSoft: Color
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(tintSoft, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            Text(title).textRole(.bodyStrong).foregroundStyle(.primary)
            Text(detail).textRole(.note).foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
        .padding(14)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.secondary.opacity(0.22)))
        .accessibilityElement(children: .combine)
    }
}

/// Auswahl-Chip im Eintragen-Blatt.
struct ToggleChip: View {
    let title: String
    let isOn: Bool
    var tint: Color = Palette.garnet
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .textRole(.body)
                .padding(.horizontal, 14)
                .frame(minHeight: 40)
                .foregroundStyle(isOn ? Color.white : Color.primary)
                .background(isOn ? tint : Color.cardBackground, in: Capsule())
                .overlay(Capsule().strokeBorder(isOn ? tint : Color.secondary.opacity(0.3), lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// Zeilen, die umbrechen (Chips).
struct FlowRows: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(.unspecified)
            if x + sz.width > width, x > 0 { x = 0; y += rowH + spacing; rowH = 0 }
            x += sz.width + spacing
            rowH = max(rowH, sz.height)
        }
        return CGSize(width: width, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(.unspecified)
            if x + sz.width > bounds.maxX, x > bounds.minX { x = bounds.minX; y += rowH + spacing; rowH = 0 }
            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(sz))
            x += sz.width + spacing
            rowH = max(rowH, sz.height)
        }
    }
}

/// „Geschätzt · nicht zur Verhütung“ (Pflichtsatz auf Heute, im Kalender und im Bericht).
struct EstimateNote: View {
    var body: some View {
        Text(T("note.estimate"))
            .textRole(.note)
            .foregroundStyle(Color.readableSecondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}

/// Punkt der Legende im Kalender.
struct LegendItem: View {
    enum Kind { case period, forecast, fertile, ovulation, entry }
    let kind: Kind
    let title: String

    var body: some View {
        HStack(spacing: 6) {
            swatch.frame(width: 14, height: 14)
            Text(title).textRole(.note).foregroundStyle(Color.readableSecondary)
        }
    }

    @ViewBuilder private var swatch: some View {
        switch kind {
        case .period: Circle().fill(Palette.garnet)
        case .forecast: Circle().strokeBorder(Palette.garnet, style: StrokeStyle(lineWidth: 2, dash: [3, 2]))
        case .fertile: Circle().fill(Palette.sageSoft).overlay(Circle().strokeBorder(Palette.sage, lineWidth: 1))
        case .ovulation: Circle().strokeBorder(Palette.sage, lineWidth: 2.5)
        case .entry: Circle().fill(Palette.plum).frame(width: 7, height: 7)
        }
    }
}
