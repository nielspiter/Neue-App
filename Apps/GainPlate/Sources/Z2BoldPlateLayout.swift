import UIKit

/// Neue Gestaltung (`LookVariant.bold`): Maße des großen Tellers auf „Heute“ und der Platz der einen Zahl darauf.
/// Reine Rechnung ohne Oberfläche; gezeichnet in `Z2BoldPlate`.
enum Z2BoldPlateLayout {
    /// Mulde, in der das Essen liegt, und Lage des Zielbogens, als Anteile des Tellerradius.
    static let well: CGFloat = 0.83
    static let band: CGFloat = 0.92
    static let bandWidth: CGFloat = 0.05
    static let smallestRadius: CGFloat = 130
    /// So viel enger stehen die Ziffern der großen Zahl, als Anteil ihrer Schriftgröße.
    static let tracking: CGFloat = 0.04

    /// Radius auf „Heute“: etwas breiter als der Bildschirm, auf niedrigen Bildschirmen so klein, dass Eiweiß, Kohlenhydrate und
    /// Fett noch im ersten Bild stehen. `numberAbove`: Zahl und Satz stehen über dem Teller und brauchen ihre Höhe.
    static func radius(screen: CGSize, numberAbove: Bool = false) -> CGFloat {
        // Kopf, Woche, Nährwerte und Leiste, dazu die Ränder für Uhrzeit und Balken unten.
        let others: CGFloat = (screen.height >= 780 ? 430 : 330) + (numberAbove ? 100 : 0)
        let wide: CGFloat = min(screen.width, 440) * 1.076
        return max(min(wide, screen.height - others) / 2, smallestRadius)
    }

    /// Wo die Zahl steht: mittig auf dem leeren Teller, groß in der freien linken Hälfte, kleiner im freien Viertel links oben.
    enum Place: Equatable, CaseIterable { case middle, left, corner }

    struct NumberFit: Equatable {
        let place: Place
        let numberSize: CGFloat
        let wordSize: CGFloat
    }

    /// Feld für Zahl und Worte, von der Tellermitte aus, als Anteile des Radius (y nach unten). Alle Ecken liegen in der Mulde.
    static func box(_ place: Place) -> CGRect {
        switch place {
        case .middle: return CGRect(x: -0.55, y: -0.3, width: 1.1, height: 0.6)
        case .left: return CGRect(x: -0.725, y: -0.31, width: 0.66, height: 0.56)
        case .corner: return CGRect(x: -0.63, y: -0.475, width: 0.575, height: 0.445)
        }
    }

    /// Bis hierher ist der Teller belegt: Gegessenes und Geplantes (0 = leer, 1 = einmal herum).
    static func occupied(_ plate: Z2PlateDay) -> Double {
        min(max(plate.eatenEnd, plate.planned.last?.end ?? 0), 1)
    }

    /// Lage eines Punkts auf dem Umfang, 0 = oben, im Uhrzeigersinn.
    static func turn(x: CGFloat, y: CGFloat) -> Double {
        let angle: Double = atan2(Double(x), Double(-y)) / (2 * .pi)
        return angle < 0 ? angle + 1 : angle
    }

    /// Liegt das Feld ganz im freien Teil des Tellers? Das Essen beginnt oben und geht im Uhrzeigersinn.
    static func isFree(_ place: Place, occupied: Double) -> Bool {
        if place == .middle { return occupied <= 0 }
        let field: CGRect = box(place)
        let corners: [CGPoint] = [CGPoint(x: field.minX, y: field.minY), CGPoint(x: field.maxX, y: field.minY),
                                  CGPoint(x: field.minX, y: field.maxY), CGPoint(x: field.maxX, y: field.maxY)]
        return corners.allSatisfy { turn(x: $0.x, y: $0.y) >= occupied + 0.01 }
    }

    /// Größter Platz, auf dem Zahl und Worte ganz lesbar stehen. `nil`: Der Teller ist zu voll oder der Text zu lang; dann steht
    /// die Zahl über dem Teller. `wordSize`: gewünschte Schriftgröße der Worte (wächst mit der Schrift des iPhones).
    static func number(_ number: String, words: String, occupied: Double, radius: CGFloat, wordSize: CGFloat) -> NumberFit? {
        for place in Place.allCases where isFree(place, occupied: occupied) {
            let isSmall: Bool = place == .corner
            let field: CGRect = box(place)
            let width: CGFloat = field.width * radius
            let wanted: CGFloat = radius * (isSmall ? 0.2 : 0.274)
            let measured: CGFloat = textWidth(number, size: wanted) - wanted * tracking * CGFloat(number.count)
            guard measured > 0 else { continue }
            let size: CGFloat = min(wanted, wanted * width / measured)
            // Kleiner als drei Viertel wäre es nicht mehr die eine große Zahl.
            guard size >= wanted * 0.75 else { continue }
            let small: CGFloat = max(isSmall ? wordSize * 0.88 : min(wordSize, max(radius * 0.09, 15)), 13)
            let longest: CGFloat = words.split(separator: " ").map { textWidth(String($0), size: small) }.max() ?? 0
            guard longest <= width else { continue }
            let height: CGFloat = size * 1.1 + wordsHeight(words, size: small, width: width)
            if height <= field.height * radius { return NumberFit(place: place, numberSize: size, wordSize: small) }
        }
        return nil
    }

    private static func textWidth(_ text: String, size: CGFloat) -> CGFloat {
        let font: UIFont = .systemFont(ofSize: size, weight: .regular)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    private static func wordsHeight(_ text: String, size: CGFloat, width: CGFloat) -> CGFloat {
        let font: UIFont = .systemFont(ofSize: size, weight: .regular)
        let room = CGSize(width: width, height: .greatestFiniteMagnitude)
        let bounds: CGRect = (text as NSString).boundingRect(with: room, options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                             attributes: [.font: font], context: nil)
        return ceil(bounds.height)
    }

    // MARK: Bezahlseite

    struct Hero: Equatable {
        let radius: CGFloat
        /// Tellermitte, von der Oberkante des Bildschirms.
        let centerY: CGFloat
    }

    /// Der Teller ragt oben und an den Seiten hinaus; `bottom` ist seine Unterkante. Hohe Bildschirme zeigen ihn größer.
    static func hero(bottom: CGFloat) -> Hero {
        let share: CGFloat = min(max((bottom - 212) / (400 - 212), 0), 1)
        let radius: CGFloat = 232 + (372 - 232) * share
        return Hero(radius: radius, centerY: bottom - radius)
    }
}
