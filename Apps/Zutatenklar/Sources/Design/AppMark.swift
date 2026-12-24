import SwiftUI

/// Zeichen der App (weißes L mit Fußnoten-Stern auf Mandarine), nachgezeichnet aus `marke/symbol-gewaehlt.svg`.
/// Steht auf Prüfprofil und Bezahlseite, ohne Verlauf und ohne Schatten.
struct AppMark: View {
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            Color(red: 0xF0 / 255, green: 0x5A / 255, blue: 0x1A / 255)
            LetterShape().fill(.white)
            StarShape().stroke(.black, lineWidth: size * 76 / 1024)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.225, style: .continuous))
        .accessibilityHidden(true)
    }

    private struct LetterShape: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.addLines([
                markPoint(253, 176, in: rect), markPoint(443, 176, in: rect), markPoint(367, 658, in: rect),
                markPoint(875, 658, in: rect), markPoint(815, 844, in: rect), markPoint(150, 844, in: rect)
            ])
            path.closeSubpath()
            return path
        }
    }

    private struct StarShape: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: markPoint(680, 172, in: rect))
            path.addLine(to: markPoint(680, 532, in: rect))
            path.move(to: markPoint(524, 262, in: rect))
            path.addLine(to: markPoint(836, 442, in: rect))
            path.move(to: markPoint(524, 442, in: rect))
            path.addLine(to: markPoint(836, 262, in: rect))
            return path
        }
    }
}

/// Punkt der Vorlage (1024 × 1024) auf die gewünschte Größe umgerechnet.
private func markPoint(_ x: CGFloat, _ y: CGFloat, in rect: CGRect) -> CGPoint {
    CGPoint(x: rect.minX + rect.width * x / 1024, y: rect.minY + rect.height * y / 1024)
}
