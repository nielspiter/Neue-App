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
            let paid = CGRect(x: 0, y: 0, width: width * share.paid, height: size.height)
            let open = CGRect(x: paid.maxX, y: 0, width: width * share.open, height: size.height)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band))
            context.fill(Path(paid), with: .color(Palette.lime))
            context.fill(Path(open), with: .color(share.isOverdue ? Palette.alert : Palette.term))
            for index in 0...20 {
                let x = 0.5 + width * CGFloat(index) / 20
                let color = x <= paid.maxX && paid.width > 0 ? Palette.tickOnLime : (x <= open.maxX && open.width > 0 ? Palette.tickOnTerm : Palette.bandTick)
                ScalePen.tick(context, x: x, y: 0, length: index % 10 == 0 ? size.height : (index % 5 == 0 ? 14 : 8), color: color)
            }
        }
        .frame(height: 24)
        .accessibilityHidden(true)
    }
}

/// Eine Frist als liegendes Maßband (Senden, Rechnung schreiben): links der erste, rechts der letzte Tag, dazwischen ein Strich
/// je Tag, Montage länger. Die Worte dazu setzt die Seite darüber.
struct TermRuler: View {
    let start: Date
    let end: Date
    static let height: CGFloat = 18

    /// „14 Tage“; bei einem Tag steht nichts da.
    static func text(_ days: Int) -> String { days > 1 ? T("more.grid.days", days).unbroken : "" }

    /// Die Tage mit Strich: alle, bei sehr langen Fristen nur die Montage.
    nonisolated static func ticks(_ start: Date, days: Int, width: CGFloat) -> [Int] {
        guard days > 1 else { return [] }
        let step = width / CGFloat(days)
        if step >= 3 { return Array(1..<days) }
        return step * 7 >= 3 ? (1..<days).filter { TapePen.isMonday(start, plus: $0) } : []
    }

    var body: some View {
        let days = start.days(to: end)
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band))
            for day in Self.ticks(start, days: days, width: size.width) {
                ScalePen.tick(context, x: size.width * CGFloat(day) / CGFloat(days), y: 0, length: TapePen.isMonday(start, plus: day) ? 13 : 8,
                              color: Palette.bandTick)
            }
            for x in [CGFloat(0), size.width - 1.5] {
                context.fill(Path(CGRect(x: x, y: 0, width: 1.5, height: size.height)), with: .color(Palette.ink))
            }
        }
        .frame(height: Self.height)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Tage an der gemeinsamen Linie „Heute“ der Kundenliste, im selben Maß für jeden Kunden: ein Teil je Tag. Verzug reicht rot nach links
/// und endet rechts an der Linie, die Zeit bis zur Fälligkeit reicht grau nach rechts. Mehr als `longest` Tage sind sichtbar durchtrennt.
struct DayStrip: View {
    /// Tage bis zur Fälligkeit, negativ danach.
    let days: Int
    static let longest = 20
    static let pace: CGFloat = 4

    static func width(_ days: Int) -> CGFloat { CGFloat(min(abs(days), longest)) * pace }

    var body: some View {
        let isLate = days < 0
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(isLate ? Palette.alert : Palette.term))
            let tick = isLate ? Palette.canvas.opacity(0.85) : Palette.tickOnTerm
            for x in stride(from: Self.pace, to: size.width - 1, by: Self.pace) {
                ScalePen.tick(context, x: x, y: 0, length: 6, color: tick)
            }
            if abs(days) > Self.longest { cut(context, size: size) }
        }
        .frame(width: Self.width(days), height: 12)
        .accessibilityHidden(true)
    }

    /// Die Lücke mit drei Punkten sitzt im äußeren Drittel, damit an der Linie „Heute“ das Maß stimmt.
    private func cut(_ context: GraphicsContext, size: CGSize) {
        let middle = days < 0 ? size.width / 3 : size.width * 2 / 3
        context.fill(Path(CGRect(x: middle - 9, y: 0, width: 18, height: size.height)), with: .color(Palette.canvas))
        for offset in [CGFloat(-5), 0, 5] {
            let dot = CGRect(x: middle + offset - 1.5, y: size.height / 2 - 1.5, width: 3, height: 3)
            context.fill(Path(ellipseIn: dot), with: .color(Palette.muted))
        }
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
