import SwiftUI
import PhotoCore

/// Hinweis an der Stelle des späteren Inhalts, statt eines zentrierten Leer-Zustands mit Symbol, Satz und Knopf
/// (SOLL.md 6a „Kein KI-Look“). Linksbündig, links eine Kante wie Absperrband der Drückjagd, Titel in Anton.
struct JKHint: View {
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            BarrierTape()
                .frame(width: 8)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(JKFont.heading(22))
                Text(message).jkRole(.note).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}

/// Schräge Streifen Orange/Schwarz (Absperrband); Farben aus dem Rezept, damit ein anderer Grundstil sie mitnimmt.
struct BarrierTape: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(AppRecipe.ink))
            let step: CGFloat = 10
            var y: CGFloat = -size.width
            while y < size.height + size.width {
                var p = Path()
                p.move(to: CGPoint(x: 0, y: y))
                p.addLine(to: CGPoint(x: size.width, y: y - size.width))
                p.addLine(to: CGPoint(x: size.width, y: y - size.width + step / 2))
                p.addLine(to: CGPoint(x: 0, y: y + step / 2))
                p.closeSubpath()
                context.fill(p, with: .color(AppRecipe.signal))
                y += step
            }
        }
    }
}
