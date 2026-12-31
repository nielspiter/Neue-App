import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Bezahlseite (`LookVariant.bold`): das Feld verdeckter Karten und die Tage bis zur Abbuchung.

/// Kleine, abgerundete Kartenbilder, einmal gerechnet statt bei jedem Zeichnen.
@MainActor
enum CardTile {
    static let back: UIImage? = ScreenshotSupport.photo("sample-back").flatMap { make($0, width: 94, bleed: 1.03) }

    /// `bleed`: So viel größer als der Umriss wird das Bild gezeichnet; der abgegriffene Rand der Rückseite fällt dann weg.
    static func make(_ data: Data, width: CGFloat, bleed: CGFloat = 1) -> UIImage? {
        guard let image = ImagePrep.downsampled(data: data, maxSide: 480), image.size.width > 0, image.size.height > 0 else { return nil }
        let size = CGSize(width: width, height: width / cardAspect)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: width * 0.05).addClip()
            // Füllt den Umriss, ohne das Foto zu verzerren.
            let scale = max(size.width / image.size.width, size.height / image.size.height) * bleed
            let drawn = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            image.draw(in: CGRect(x: (size.width - drawn.width) / 2, y: (size.height - drawn.height) / 2, width: drawn.width, height: drawn.height))
        }
    }
}

/// Ein Tisch voller verdeckter Karten, schräg von oben. Offen liegen nur eigene Karten; ohne eigene ist alles verdeckt.
/// Unten geht das Feld ganz in den Grund über, bevor der Titel beginnt.
struct CardField: View {
    /// Eigene Karten, die neueste zuerst; höchstens vier sind zu sehen.
    let photos: [Data]
    /// Höhe von Uhr und Kopfleiste, die über dem Feld liegen.
    var inset: CGFloat = 0
    @State private var open: [UIImage] = []

    static let card = CGSize(width: 94, height: 131)
    static let gap: CGFloat = 9
    static let columns = 8, rows = 8
    static let plane = CGSize(width: CGFloat(columns) * (card.width + gap), height: CGFloat(rows) * (card.height + gap))
    /// Plätze der offenen Karten (Spalte, Reihe); alle liegen im sichtbaren Teil, keiner unter dem Kreuz links oben.
    static let places: [(column: Int, row: Int)] = [(3, 4), (5, 4), (4, 3), (4, 2)]

    static func rect(column: Int, row: Int) -> CGRect {
        CGRect(x: CGFloat(column) * (card.width + gap) + gap / 2, y: CGFloat(row) * (card.height + gap) + gap / 2, width: card.width, height: card.height)
    }

    /// Höhe der Kopfleiste mit dem Kreuz; der Rest von `inset` gehört Uhr und Batterie.
    static let bar: CGFloat = 44

    /// Abdunkeln von oben nach unten.
    static func shade(inset: CGFloat, height: CGFloat) -> [Gradient.Stop] {
        let dark = Color(red: 0.03, green: 0.04, blue: 0.2)
        let whole = max(height, 1), top = max(inset, bar)
        func stop(_ y: CGFloat, _ strength: Double) -> Gradient.Stop {
            Gradient.Stop(color: dark.opacity(strength), location: min(y / whole, 1))
        }
        return [stop(0, 0.97), stop(top - bar, 0.95), stop(top, 0.55), stop(top + 90, 0)]
    }

    static func scale(height: CGFloat) -> CGFloat { min(max(height / 300, 0.72), 1.15) }

    var body: some View {
        GeometryReader { proxy in
            let scale = Self.scale(height: proxy.size.height)
            table
                .frame(width: Self.plane.width, height: Self.plane.height)
                .rotationEffect(.degrees(-17))
                .rotation3DEffect(.degrees(44), axis: (x: 1, y: 0, z: 0), perspective: 0.9)
                .scaleEffect(scale)
                .position(x: proxy.size.width / 2 - 35 * scale, y: proxy.size.height / 2 - 20 * scale)
        }
        .background {
            LinearGradient(colors: [Color(red: 0.05, green: 0.06, blue: 0.25), Color(red: 0.14, green: 0.15, blue: 0.6), Color(red: 0.29, green: 0.31, blue: 0.91)],
                           startPoint: .top, endPoint: .bottom)
        }
        .overlay {
            // Hinter Uhr und Batterie fast deckend, damit dort kein heller Punkt einer Karte steht; hinter dem Kreuz noch dunkel.
            GeometryReader { proxy in
                LinearGradient(stops: Self.shade(inset: inset, height: proxy.size.height), startPoint: .top, endPoint: .bottom)
            }
        }
        .overlay {
            LinearGradient(stops: [
                Gradient.Stop(color: KWStyle.bg.opacity(0), location: 0.68),
                Gradient.Stop(color: KWStyle.bg, location: 0.95)
            ], startPoint: .top, endPoint: .bottom)
        }
        .clipped()
        .onChange(of: photos, initial: true) { _, new in
            open = new.prefix(Self.places.count).compactMap { CardTile.make($0, width: 104) }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var table: some View {
        let shown = open
        let back = CardTile.back
        return Canvas { context, _ in
            for row in 0..<Self.rows {
                for column in 0..<Self.columns {
                    let isOpen = Self.places.prefix(shown.count).contains { $0.column == column && $0.row == row }
                    if !isOpen, let back { context.draw(Image(uiImage: back), in: Self.rect(column: column, row: row)) }
                }
            }
            for (index, picture) in shown.enumerated() {
                let place = Self.places[index]
                // Offene Karten liegen etwas höher und werfen einen weicheren Schatten.
                let rect = Self.rect(column: place.column, row: place.row).insetBy(dx: -4, dy: -5.5).offsetBy(dx: 0, dy: -5)
                context.drawLayer { layer in
                    layer.addFilter(.shadow(color: Color(red: 0.01, green: 0.01, blue: 0.11).opacity(0.75), radius: 10, x: -3, y: 12))
                    layer.draw(Image(uiImage: picture), in: rect)
                }
            }
        }
    }
}

/// Je Tag bis zur ersten Abbuchung eine verdeckte Karte, zuletzt der Zahltag mit dem Zeichen der Währung. Ohne Gratis-Tage steht nur der
/// heutige Zahltag da. Heute liegt etwas abseits: Von dort gezählt ist die fünfte Karte der fünfte Tag danach und die letzte der Zahltag.
/// Der Tag der Erinnerung trägt eine Glocke, wenn sie möglich ist; sein Datum steht neben derselben Glocke über dem Knopf.
struct PayDays: View {
    let trialDays: Int
    /// Abgebuchter Betrag, wie ihn Apple nennt.
    let price: String
    let charge: Date
    /// `nil`, wenn keine Erinnerung möglich ist.
    let reminderDay: Int?
    /// Zusätzliche Lücke zwischen heute und den Tagen danach.
    static let apart: CGFloat = 10

    static let most = 14
    private static let tile = CGSize(width: 26, height: 36)

    /// Sehr lange Probezeiten passen nicht als einzelne Karten in die Zeile.
    static func isShown(trialDays: Int) -> Bool { (0...most).contains(trialDays) }

    /// Breite einer Karte: höchstens 26, sonst so, dass alle mit kleiner Lücke in die Zeile passen.
    static func tileWidth(count: Int, available: CGFloat) -> CGFloat {
        guard count > 1 else { return tile.width }
        return max(min(tile.width, (available - apart - CGFloat(count - 1) * 4) / CGFloat(count)), 4)
    }

    /// Mitte der Karte eines Tages; 0 = heute, der letzte = Zahltag.
    static func center(day: Int, count: Int, available: CGFloat) -> CGFloat {
        let width = tileWidth(count: count, available: available)
        guard count > 1 else { return width / 2 }
        guard day > 0 else { return width / 2 }
        return width / 2 + apart + CGFloat(day) * (available - apart - width) / CGFloat(count - 1)
    }

    /// „€“, „US$“ oder „zł“ aus dem Preis.
    static func sign(_ price: String) -> String {
        price.filter { $0.isLetter || $0.isCurrencySymbol }
    }

    var body: some View {
        let count = max(trialDays, 0) + 1
        VStack(spacing: 5) {
            GeometryReader { proxy in
                let width = Self.tileWidth(count: count, available: proxy.size.width)
                ForEach(0..<count, id: \.self) { day in
                    card(isPayday: day == count - 1, isReminder: day == reminderDay, width: width)
                        .position(x: Self.center(day: day, count: count, available: proxy.size.width), y: Self.tile.height / 2)
                }
            }
            .frame(height: Self.tile.height)
            labels
        }
        .padding(.top, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var labels: some View {
        HStack(spacing: 8) {
            Text(today)
            Spacer(minLength: 0)
            if trialDays > 0 { Text(day) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .font(.system(size: min(KWStyle.scaled(13, .footnote), 17), weight: .semibold))
        .foregroundStyle(KWStyle.fg)
    }

    private var today: String { trialDays > 0 ? T("paywall.day.free") : T("paywall.day.pay", price) }
    private var day: String { charge.text(Date.FormatStyle().day().month(.abbreviated)) }
    private var spoken: String { trialDays > 0 ? today + ", " + longDateText(charge) + ": " + price : today }

    @ViewBuilder
    private func card(isPayday: Bool, isReminder: Bool, width: CGFloat) -> some View {
        if isPayday {
            Text(Self.sign(price))
                .font(.system(size: 15, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(KWStyle.onFg)
                .padding(.horizontal, 2)
                .frame(width: width, height: Self.tile.height)
                .background(KWStyle.fg, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        } else if isReminder {
            let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)
            Image(systemName: "bell.fill")
                .font(.system(size: min(width * 0.55, 14)))
                .foregroundStyle(KWStyle.fg)
                .frame(width: width, height: Self.tile.height)
                .background(KWStyle.bg, in: shape)
                .overlay { shape.strokeBorder(KWStyle.fg, lineWidth: 1.5) }
        } else if let back = CardTile.back {
            Image(uiImage: back).resizable().interpolation(.high).frame(width: width, height: Self.tile.height)
        } else {
            RoundedRectangle(cornerRadius: 4, style: .continuous).fill(KWStyle.ac).frame(width: width, height: Self.tile.height)
        }
    }
}
