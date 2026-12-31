import UIKit

/// Neue Gestaltung (`LookVariant.bold`): Maße des großen Tellers auf „Heute“, seine weiße Mitte mit der einen Zahl und die Beschriftung
/// „Zielbereich“ daneben.
/// Reine Rechnung ohne Oberfläche; gezeichnet in `Z2BoldPlate`.
enum Z2BoldPlateLayout {
    /// Mulde, in der das Essen liegt, und Lage des Zielbogens, als Anteile des Tellerradius.
    static let well: CGFloat = 0.83
    static let band: CGFloat = 0.92
    static let bandWidth: CGFloat = 0.05
    /// Weiße Mitte, auf der immer die Zahl steht, wie voll der Teller auch ist.
    static let center: CGFloat = 0.45
    /// Luft zwischen Wochenleiste und Teller, zusätzlich zum Abstand der Zeilen.
    static let topGap: CGFloat = 12
    /// Halbe weiße Fuge zwischen zwei Mahlzeiten, auf dem größeren Teller der Bezahlseite etwas breiter.
    static func joint(radius: CGFloat) -> CGFloat { min(max(radius / 120, 1.5), 2.2) }
    /// So viel enger stehen die Ziffern der großen Zahl, als Anteil ihrer Schriftgröße.
    static let tracking: CGFloat = 0.04

    /// Radius auf „Heute“: so breit wie die Seite mit 20 pt Rand, auf niedrigen Bildschirmen so klein, dass Eiweiß, Kohlenhydrate und
    /// Fett noch im ersten Bild und über der Leiste stehen. `bodySize`: Fließtext des iPhones (17 in Standardgröße); größere Schrift
    /// braucht unter dem Teller mehr Platz.
    static func radius(screen: CGSize, bodySize: CGFloat = 17) -> CGFloat {
        // Kopf, Woche, Satz, Nährwerte, Leiste und die Luft über dem Teller; mit Aussparung oben auch Uhrzeit und Balken unten.
        let hasNotch: Bool = screen.height > screen.width * 2
        let others: CGFloat = (hasNotch ? 490 : 415) + topGap + max(bodySize - 17, 0) * 7
        let wide: CGFloat = min(screen.width, 440) - 40
        return max(min(wide, screen.height - others), 200) / 2
    }

    struct NumberFit: Equatable {
        let numberSize: CGFloat
        let wordSize: CGFloat
        /// Breite, in der die Worte umbrechen.
        let wordWidth: CGFloat
    }

    /// Schriftgrößen für Zahl und Worte in der weißen Mitte: so groß wie möglich, ohne ihren Rand zu berühren. `wordSize`:
    /// gewünschte Größe der Worte (wächst mit der Schrift des iPhones).
    static func number(_ number: String, words: String, radius: CGFloat, wordSize: CGFloat) -> NumberFit {
        let room: CGFloat = radius * center - 3
        let width: CGFloat = room * 1.3
        // Die Luft über dem Teller macht ihn auf niedrigen Bildschirmen kleiner, die Zahl nicht.
        let wantedNumber: CGFloat = (radius + topGap / 2) * 0.31
        let wantedWords: CGFloat = min(wordSize, radius * 0.1)
        var fit = NumberFit(numberSize: wantedNumber * 0.5, wordSize: 11, wordWidth: width)
        for step in stride(from: CGFloat(1), through: 0.5, by: -0.05) {
            let size: CGFloat = wantedNumber * step
            let small: CGFloat = max(wantedWords * step, 11)
            let longest: CGFloat = words.split(separator: " ").map { textWidth(String($0), size: small) }.max() ?? 0
            fit = NumberFit(numberSize: size, wordSize: small, wordWidth: max(width, longest))
            let half: CGFloat = (size * 1.05 + wordsHeight(words, size: small, width: width)) / 2
            let measured: CGFloat = textWidth(number, size: size) - size * tracking * CGFloat(number.count)
            // Oben zählt die Breite in Höhe der Ziffern, unten die der letzten Zeile.
            if half <= room * 0.78, longest <= width, measured <= chord(half - size * 0.2, radius: room) { break }
        }
        return fit
    }

    /// Breite eines Kreises in der Höhe `y` über oder unter seiner Mitte.
    static func chord(_ y: CGFloat, radius: CGFloat) -> CGFloat {
        2 * max(radius * radius - y * y, 0).squareRoot()
    }

    private static func textWidth(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular) -> CGFloat {
        let font: UIFont = .systemFont(ofSize: size, weight: weight)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    private static func wordsHeight(_ text: String, size: CGFloat, width: CGFloat) -> CGFloat {
        let font: UIFont = .systemFont(ofSize: size, weight: .regular)
        let room = CGSize(width: width, height: .greatestFiniteMagnitude)
        let bounds: CGRect = (text as NSString).boundingRect(with: room, options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                             attributes: [.font: font], context: nil)
        return ceil(bounds.height)
    }

    // MARK: Worte auf dem sichtbaren Ring

    static let pieceWordSize: CGFloat = 13
    static let plannedWordSize: CGFloat = 15

    /// Name auf einem Stück: ganz, sonst sein erstes Wort, sonst keins. Er liegt immer ganz zwischen weißer Mitte und Rand und
    /// innerhalb seines Stücks. Lage von der linken oberen Ecke des Tellers.
    static func word(_ name: String, from start: Double, to end: Double, radius: CGFloat,
                     size: CGFloat = pieceWordSize) -> (text: String, center: CGPoint)? {
        let trimmed: String = name.trimmingCharacters(in: .whitespaces)
        let first: String = trimmed.split(separator: " ").first.map(String.init) ?? trimmed
        let inner: CGFloat = radius * center + 3
        let outer: CGFloat = radius * well - 3
        let spot: CGPoint = Z2PlateRing.point(turn: (start + end) / 2, distance: (inner + outer) / 2, middle: 0)
        for text in [trimmed, first] where !text.isEmpty {
            let box = CGSize(width: textWidth(text, size: size, weight: .semibold), height: size * 1.2)
            if fits(box, at: spot, from: start, to: end, inner: inner, outer: outer) {
                return (text, CGPoint(x: spot.x + radius, y: spot.y + radius))
            }
        }
        return nil
    }

    /// Liegt ein Rechteck um `spot` (Tellermitte = 0) ganz im Ringstück?
    static func fits(_ box: CGSize, at spot: CGPoint, from start: Double, to end: Double, inner: CGFloat, outer: CGFloat) -> Bool {
        let nearest: CGFloat = hypot(max(abs(spot.x) - box.width / 2, 0), max(abs(spot.y) - box.height / 2, 0))
        guard nearest >= inner else { return false }
        for x in [spot.x - box.width / 2, spot.x + box.width / 2] {
            for y in [spot.y - box.height / 2, spot.y + box.height / 2] {
                let place: Double = turn(x: x, y: y)
                guard hypot(x, y) <= outer, place >= start, place <= end else { return false }
            }
        }
        return true
    }

    /// Lage eines Punkts auf dem Umfang, 0 = oben, im Uhrzeigersinn.
    static func turn(x: CGFloat, y: CGFloat) -> Double {
        let angle: Double = atan2(Double(x), Double(-y)) / (2 * .pi)
        return angle < 0 ? angle + 1 : angle
    }

    // MARK: „Zielbereich“ neben dem Teller

    struct RangeLabel: Equatable {
        /// Das Wort, in zwei Zeilen, wo es in dieser Sprache zu breit ist.
        let text: String
        let size: CGFloat
        /// Ende der feinen Linie am Zielbogen, von der linken oberen Ecke des Tellers; auf seiner Höhe steht das Wort.
        let point: CGPoint
    }

    /// Das Wort steht in der freien Ecke links oben, ohne den Teller zu berühren; die Linie trifft den Bogen möglichst in seiner
    /// Mitte. `left`: freier Platz links neben dem Teller. `nil` ohne Zielbereich, über ihm (dann zeigt kein Bogen mehr auf ihn)
    /// oder ohne Platz.
    static func rangeLabel(_ word: String, plate: Z2PlateDay, radius: CGFloat, left: CGFloat) -> RangeLabel? {
        guard let start = plate.bandStart, let end = plate.bandEnd, plate.level != .over else { return nil }
        let first: Double = max((start + end) / 2, 0.76)
        let last: Double = end - 0.012
        guard first <= last else { return nil }
        // „Zakres / docelowy“, „Intervalo- / alvo“.
        let stacked: String = word.replacingOccurrences(of: " ", with: "\n").replacingOccurrences(of: "-", with: "-\n")
        // Erst eine Zeile, dann zwei, zuletzt etwas kleiner.
        let forms: [(text: String, size: CGFloat)] = [(word, 15), (stacked, 15), (word, 13), (stacked, 12)]
        for form in forms {
            let lines: [String] = form.text.split(separator: "\n").map(String.init)
            let width: CGFloat = lines.map { textWidth($0, size: form.size, weight: .semibold) }.max() ?? 0
            let half: CGFloat = form.size * 0.63 * CGFloat(lines.count)
            for step in 0...8 {
                let turn: Double = first + (last - first) * Double(step) / 8
                let point: CGPoint = Z2PlateRing.point(turn: turn, distance: radius * (band + bandWidth / 2), middle: radius)
                // Linker Rand des Tellers in Höhe der Unterkante des Worts.
                let below: CGFloat = min(point.y + half, radius)
                let edge: CGFloat = radius - chord(radius - below, radius: radius) / 2
                if width + 3 <= left + edge { return RangeLabel(text: form.text, size: form.size, point: point) }
            }
        }
        return nil
    }

    // MARK: Bezahlseite

    /// Sucherecken um das fotografierte Gericht und die Lage seines Namens über der Zahl, von der Oberkante des Bildschirms.
    struct Finder: Equatable {
        /// Halbe Breite des Rahmens, waagerecht in der Tellermitte.
        let half: CGFloat
        let top: CGFloat
        let bottom: CGFloat
        /// Sind die Ecken schmaler als die Zahl (iPhone SE), lägen sie halb unter ihr: Dann steht nur der Name da.
        let showsCorners: Bool
        /// Mitte des Namensschilds.
        let nameY: CGFloat
        /// So breit darf es werden; reicht es über die Oberkante, bleibt es zwischen den Ecken.
        let nameWidth: CGFloat
    }

    static let finderArm: CGFloat = 20
    static let heroNumberHeight: CGFloat = 52
    static let heroNameHeight: CGFloat = 26

    /// Der Rahmen liegt ganz auf dem Gericht unten in der Mitte (`Z2PaywallHero.boldMeals`). `nil`, wo zwischen Uhrzeit und
    /// Zahl kein Platz für den Namen ist; dann steht dort nur die Zahl.
    static func finder(_ hero: Hero, numberY: CGFloat, topInset: CGFloat, showsNumber: Bool = true) -> Finder? {
        let half: CGFloat = min(hero.radius * 0.4, 130)
        // Das Gericht wird nach unten breiter: Ab hier liegen beide oberen Ecken darauf.
        let top: CGFloat = max(hero.centerY + half * 1.03 + 4, topInset + 16)
        let food: CGFloat = hero.radius * well - 10
        let bottom: CGFloat = hero.centerY + chord(half, radius: food) / 2
        let above: CGFloat = numberY - heroNumberHeight / 2
        let showsCorners: Bool = half * 2 >= 224 && top <= above - 8 && bottom >= numberY + 16
        let nameY: CGFloat = showsNumber ? above - 6 - heroNameHeight / 2 : numberY
        guard nameY - heroNameHeight / 2 >= topInset + 12 else { return nil }
        // Ohne Ecken bleibt neben dem Schließen-Knopf Platz.
        guard showsCorners else {
            return Finder(half: half, top: top, bottom: bottom, showsCorners: false, nameY: nameY, nameWidth: 220)
        }
        let isInside: Bool = nameY - heroNameHeight / 2 >= top + 4
        return Finder(half: half, top: top, bottom: bottom, showsCorners: true, nameY: nameY,
                      nameWidth: half * 2 - (isInside ? 16 : finderArm * 2 + 16))
    }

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
