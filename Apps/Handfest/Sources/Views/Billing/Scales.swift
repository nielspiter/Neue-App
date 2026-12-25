import SwiftUI
import PhotoCore

/// Leitidee der App: eine feine Skala, die immer etwas Echtes misst. Ein Teilstrich ist genau eine Einheit: ein Tag
/// (Rechnungen, Auftrag, Angebote), ein Meter (kleine Skizze) oder 10 cm (Aufmaß, Bezahlseite). Limette heißt nur:
/// gemessen oder bezahlt; eine laufende Frist ist grau.
enum ScalePen {
    static func tick(_ context: GraphicsContext, x: CGFloat, y: CGFloat, length: CGFloat, color: Color) {
        context.fill(Path(CGRect(x: x - 0.5, y: y, width: 1, height: length)), with: .color(color))
    }

    /// „30.11.“ in der Schreibweise der Sprache.
    static func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.defaultDigits).locale(LanguageSettings.shared.locale))
    }

    static func width(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular) -> CGFloat {
        ceil((text as NSString).size(withAttributes: [.font: AppFont.ui(size: size, weight: weight)]).width)
    }
}

/// Ein Auftrag als Maßstab: die ganze Länge ist die Auftragssumme, ein Strich sind 5 %. Limette ist bezahlt, grau (oder rot,
/// wenn überfällig) in Rechnung gestellt, der Rest noch nicht abgerechnet.
struct JobShareScale: View {
    let share: JobShare

    var body: some View {
        Canvas { context, size in
            let width = size.width - 1
            let paid = CGRect(x: 0, y: 0, width: width * share.paid, height: 10)
            let open = CGRect(x: paid.maxX, y: 0, width: width * share.open, height: 10)
            context.fill(Path(paid), with: .color(Palette.lime))
            context.fill(Path(open), with: .color(share.isOverdue ? Palette.alert : Palette.term))
            for index in 0...20 {
                let x = 0.5 + width * CGFloat(index) / 20
                let color = x <= paid.maxX && paid.width > 0 ? Palette.tickOnLime : (x <= open.maxX && open.width > 0 ? Palette.tickOnTerm : Palette.tick)
                ScalePen.tick(context, x: x, y: 0, length: index % 10 == 0 ? 16 : 10, color: color)
            }
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }
}

/// Kleine Skala vor dem Zahlungsziel: so viele Teile wie Tage.
struct TermScale: View {
    let days: Int

    var body: some View {
        let step = min(3, 42 / CGFloat(max(1, days)))
        Canvas { context, size in
            context.fill(Path(CGRect(x: 0, y: 0, width: CGFloat(days) * step + 1, height: 10)), with: .color(Palette.term))
            for index in 0...max(1, days) where step >= 2 || index % 7 == 0 {
                context.fill(Path(CGRect(x: CGFloat(index) * step, y: 0, width: 1, height: index % 7 == 0 ? 16 : 10)), with: .color(Palette.tickOnTerm))
            }
        }
        .frame(width: CGFloat(days) * step + 1, height: 16)
        .accessibilityHidden(true)
    }
}
