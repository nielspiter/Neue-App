import SwiftUI
import PhotoCore

// Eigene Bildsprache von Stilfaden: Nähte (gestrichelte Linien), Stoff-Farbtupfer und Fäden statt Balken.

extension Color {
    /// Farbe aus "#RRGGBB"; graue Ersatzfarbe bei ungültigem Wert.
    init(hexString: String) {
        var text = hexString.trimmingCharacters(in: .whitespaces)
        if text.hasPrefix("#") { text.removeFirst() }
        self = Color(hex: UInt32(text, radix: 16) ?? 0x8E8E93)
    }
}

/// Gestrichelte Naht innen an einer Karte.
struct StitchedBorder: ViewModifier {
    @Environment(\.theme) private var theme
    var color: Color?
    var inset: CGFloat = 6

    func body(content: Content) -> some View {
        content.overlay {
            RoundedRectangle(cornerRadius: max(theme.cornerRadius - inset, 4), style: .continuous)
                .strokeBorder((color ?? theme.accent).opacity(0.35), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                .padding(inset)
                .allowsHitTesting(false)
        }
    }
}

extension View {
    func stitched(_ color: Color? = nil, inset: CGFloat = 6) -> some View {
        modifier(StitchedBorder(color: color, inset: inset))
    }
}

/// Gestrichelte Trennlinie wie eine Naht.
struct SeamDivider: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Line()
            .stroke(theme.accent.opacity(0.3), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            return path
        }
    }
}

/// Runder Stoff-Farbtupfer mit Symbol der Kategorie.
struct Swatch: View {
    let hex: String
    let category: GarmentCategory
    var size: CGFloat = 44

    var body: some View {
        let color = Color(hexString: hex)
        let light = (ColorHarmony.hsb(hex: hex)?.brightness ?? 0.5) > 0.7 && (ColorHarmony.hsb(hex: hex)?.saturation ?? 0) < 0.4
        ZStack {
            Circle().fill(color)
            Circle().strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
            Circle().strokeBorder(.white.opacity(0.55), style: StrokeStyle(lineWidth: 1, dash: [3, 3])).padding(4)
            Image(systemName: category.symbol)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(light ? Color.black.opacity(0.55) : Color.white.opacity(0.9))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Bild eines Teils: Foto, wenn vorhanden, sonst großer Farbtupfer auf Stoffgrund.
struct GarmentArt: View {
    @Environment(\.theme) private var theme
    let garment: Garment

    var body: some View {
        ZStack {
            if let data = garment.photo, let image = UIImage(data: data) {
                // Füllt die Kachel, ohne sie breiter zu machen (sonst ragt ein Querformat-Foto über den Rand).
                Color.clear.overlay { Image(uiImage: image).resizable().scaledToFill() }
            } else {
                LinearGradient(colors: [Color(hexString: garment.colorHex).opacity(0.28), Color(hexString: garment.colorHex).opacity(0.08)],
                               startPoint: .top, endPoint: .bottom)
                Swatch(hex: garment.colorHex, category: garment.category, size: 64)
            }
        }
        .clipped()
    }
}

/// Rückmeldung als Faden mit Knoten: drei Stufen, bewusst ohne Zahl.
struct ThreadMeter: View {
    @Environment(\.theme) private var theme
    let title: String
    let value: Level
    let systemImage: String
    var why: String = ""
    @State private var shown: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(title, systemImage: systemImage).font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                Text(value.title).font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(value == .improve ? theme.accentSecondary : theme.accent)
            }
            GeometryReader { geo in
                let x = geo.size.width * shown
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.15)).frame(height: 3)
                    Capsule().fill(theme.accent).frame(width: x, height: 3)
                    Circle().fill(theme.accentSecondary)
                        .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                        .frame(width: 14, height: 14)
                        .offset(x: max(x - 7, 0))
                }
                .frame(height: 14)
            }
            .frame(height: 14)
            if !why.isEmpty {
                Text(why).font(theme.font(.footnote)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value.title). \(why)")
        .onAppear { withAnimation(.spring(response: 0.9, dampingFraction: 0.8).delay(0.15)) { shown = value.position } }
    }
}

/// Kleines Etikett (Anlass, Wetter, Grund).
struct TagLabel: View {
    @Environment(\.theme) private var theme
    let text: String
    let systemImage: String
    var selected = false

    var body: some View {
        Label(text, systemImage: systemImage)
            .font(theme.font(.footnote, weight: .semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .foregroundStyle(selected ? theme.onAccent : theme.accent)
            .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.1)), in: Capsule())
            .overlay(Capsule().strokeBorder(theme.accent.opacity(selected ? 0 : 0.3), style: StrokeStyle(lineWidth: 1, dash: [4, 3])))
    }
}
