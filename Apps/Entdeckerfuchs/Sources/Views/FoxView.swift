import SwiftUI
import PhotoCore

/// Das Maskottchen: ein einfacher Fuchskopf aus Formen (kein Bild, passt sich hell/dunkel an).
struct FoxView: View {
    var size: CGFloat = 120
    /// Augen zu (schläft), z. B. wenn die Gratis-Entdeckungen für heute verbraucht sind.
    var sleeping = false
    /// Leicht wackeln, solange der Fuchs nachdenkt.
    var thinking = false

    @State private var tilt = false

    private let orange = Color(hex: 0xE2622B)
    private let dark = Color(hex: 0x3A2A22)

    var body: some View {
        ZStack {
            // Ohren
            Ear().fill(orange)
                .frame(width: size * 0.34, height: size * 0.42)
                .rotationEffect(.degrees(-18))
                .offset(x: -size * 0.27, y: -size * 0.3)
            Ear().fill(orange)
                .frame(width: size * 0.34, height: size * 0.42)
                .rotationEffect(.degrees(18))
                .offset(x: size * 0.27, y: -size * 0.3)
            Ear().fill(dark.opacity(0.85))
                .frame(width: size * 0.16, height: size * 0.2)
                .rotationEffect(.degrees(-18))
                .offset(x: -size * 0.26, y: -size * 0.3)
            Ear().fill(dark.opacity(0.85))
                .frame(width: size * 0.16, height: size * 0.2)
                .rotationEffect(.degrees(18))
                .offset(x: size * 0.26, y: -size * 0.3)
            // Kopf
            Head().fill(orange)
                .frame(width: size * 0.9, height: size * 0.78)
            // Weiße Wangen
            Head().fill(.white)
                .frame(width: size * 0.62, height: size * 0.42)
                .offset(y: size * 0.16)
            // Augen
            HStack(spacing: size * 0.24) {
                eye
                eye
            }
            .offset(y: -size * 0.04)
            // Nase
            Ellipse().fill(dark)
                .frame(width: size * 0.13, height: size * 0.09)
                .offset(y: size * 0.27)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(thinking && tilt ? 6 : 0))
        .animation(thinking ? .easeInOut(duration: 0.6).repeatForever(autoreverses: true) : .default, value: tilt)
        .onAppear { if thinking { tilt = true } }
        .accessibilityHidden(true)
    }

    @ViewBuilder private var eye: some View {
        if sleeping {
            Capsule().fill(dark).frame(width: size * 0.13, height: size * 0.03)
        } else {
            Circle().fill(dark).frame(width: size * 0.1, height: size * 0.1)
                .overlay(alignment: .topTrailing) {
                    Circle().fill(.white).frame(width: size * 0.03).offset(x: -size * 0.01, y: size * 0.01)
                }
        }
    }

    private struct Ear: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.midX, y: r.minY))
            p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.maxY), control: CGPoint(x: r.maxX, y: r.midY))
            p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
            p.addQuadCurve(to: CGPoint(x: r.midX, y: r.minY), control: CGPoint(x: r.minX, y: r.midY))
            return p
        }
    }

    /// Breiter Kopf, unten spitz zulaufend (Fuchsschnauze).
    private struct Head: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.minY + r.height * 0.25))
            p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY + r.height * 0.25), control: CGPoint(x: r.midX, y: r.minY - r.height * 0.2))
            p.addQuadCurve(to: CGPoint(x: r.midX, y: r.maxY), control: CGPoint(x: r.maxX, y: r.maxY * 0.8))
            p.addQuadCurve(to: CGPoint(x: r.minX, y: r.minY + r.height * 0.25), control: CGPoint(x: r.minX, y: r.maxY * 0.8))
            p.closeSubpath()
            return p
        }
    }
}

/// Sprechblase des Fuchses (eigene Form dieser App).
struct FoxBubble<Content: View>: View {
    @Environment(\.theme) private var theme
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(alignment: .topLeading) {
                Triangle().fill(theme.accent.opacity(0.1))
                    .frame(width: 22, height: 14)
                    .offset(x: 28, y: -14)
            }
    }

    private struct Triangle: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.maxY))
            p.addLine(to: CGPoint(x: r.midX * 0.6, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
            p.closeSubpath()
            return p
        }
    }
}

/// Großes, rundes Symbol für Funde ohne gespeichertes Foto (Standard: Fotos bleiben nicht im Album).
struct StickerView: View {
    let category: FindCategory
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            Circle().fill(Color(hue: category.hue, saturation: 0.55, brightness: 0.95))
            Circle().strokeBorder(.white, lineWidth: size * 0.06)
            Image(systemName: category.symbol)
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
        .accessibilityHidden(true)
    }
}

/// Foto des Fundes, falls die Eltern das Speichern erlaubt haben, sonst der Sticker.
struct FindThumb: View {
    let find: Find
    var size: CGFloat = 64

    var body: some View {
        if let data = find.photo, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(.white, lineWidth: size * 0.06))
                .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
                .accessibilityHidden(true)
        } else {
            StickerView(category: find.category, size: size)
        }
    }
}
