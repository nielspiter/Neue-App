import SwiftUI
import PhotoCore

// Die Karte in der neuen Gestaltung (`LookVariant.bold`), sobald der Wind bekannt ist: oben groß der Sitz und bis wann er passt, darunter frei die
// Karte, unten das Büchsenlicht und der Weg zum Sitz.

/// Die Antwort über der Karte: „Eichenkanzel / passt bis 16:59“. Beide Zeilen sind gleich groß und werden zusammen kleiner, bevor etwas umbricht.
struct MapHeadline: View {
    let title: String
    /// Grüne zweite Zeile, `nil` = nur die Aussage (es passt keiner).
    var verdict: String?
    /// Kein Büchsenlicht: Die zweite Zeile steht dann nicht in Grün.
    var isDark = false
    /// Kleines iPhone: eine Stufe kleiner, damit die Karte groß bleibt.
    var isSmall = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Hält zwei große Zeilen frei: Wird der Satz beim Ziehen am Lichtband kleiner, springt die Karte darunter nicht.
            if verdict != nil {
                VStack(spacing: 0) { Text("0").jk(largest, .semibold); Text("0").jk(largest, .semibold) }.hidden().accessibilityHidden(true)
            }
            ViewThatFits(in: .horizontal) {
                lines(largest)
                lines(isSmall ? 26 : 32)
                lines(isSmall ? 25 : 28)
                lines(24)
                wrapped
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var largest: CGFloat { isSmall ? 28 : 36 }

    private var tone: Color { isDark ? AppRecipe.caption : AppRecipe.good }

    private func lines(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).tracking(-0.5).jk(size, .semibold).foregroundStyle(AppRecipe.ink).lineLimit(1)
            if let verdict { Text(verdict).tracking(-0.5).jk(size, .semibold).foregroundStyle(tone).lineLimit(1) }
        }
        .monospacedDigit()
    }

    /// Sehr lange Namen: zwei Zeilen und mehr. Ein einzelnes langes Wort wird kleiner, statt mitten darin umzubrechen.
    private var wrapped: some View {
        VStack(alignment: .leading, spacing: 0) {
            part(title, AppRecipe.ink)
            if let verdict { part(verdict, tone) }
        }
        .monospacedDigit()
    }

    @ViewBuilder private func part(_ text: String, _ color: Color) -> some View {
        if text.contains(" ") {
            Text(text).jk(24, .semibold).foregroundStyle(color).fixedSize(horizontal: false, vertical: true)
        } else {
            Text(text).jk(24, .semibold).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.5)
        }
    }

    /// „dunkel, nur der Wind passt“, vor Tagesanbruch mit Vorhersage „dunkel, Wind passt bis 16:59“.
    static func dark(_ outlook: SeatOutlook) -> String { SeatText.until(outlook).map { T("fit.windDarkUntil", $0) } ?? T("fit.windDark") }

    /// Ist dann Büchsenlicht? Ohne bekannten Ort wird nichts behauptet.
    static func isDark(_ light: Astro.LightStatus?) -> Bool {
        switch light {
        case .some(.before), .some(.over): return true
        default: return false
        }
    }

    /// Die grüne Zeile. „passt bis …“ nur mit Vorhersage bis zum Lichtende; sonst nur, was der Wind von jetzt sagt, und bei einem älteren Wert dessen
    /// Uhrzeit. Zu einer gewählten Stunde steht sie davor: „14 Uhr, passt bis 16:59“.
    /// `isDark`: kein Büchsenlicht. Dann sagt sie das zuerst und spricht nur vom Wind.
    static func words(_ outlook: SeatOutlook, slot: WindSlot?, isDark: Bool = false) -> String {
        let isPicked = slot?.isNow == false
        let text: String
        if isDark, slot?.old == nil || isPicked {
            text = dark(outlook)
        } else if let end = SeatText.until(outlook) {
            text = T("fit.goodUntil", end)
        } else if isPicked {
            text = outlook.fit.title
        } else if slot?.old != nil {
            let past: String = SeatText.atPresent(outlook.fit, slot: slot)
            return isDark ? T("map.dark") + ", " + past : past
        } else {
            text = T("fit.windNow")
        }
        guard isPicked, let slot else { return text }
        return SeatText.hour(slot.date) + ", " + text
    }
}

/// „Büchsenlicht noch 7 Std. 18 Min. (Richtwert)“ über dem Lichtband. Uhrzeit und Wort für das Ende stehen im Band selbst.
struct LightLeft: View {
    let remaining: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            words.jk(16).lineLimit(1)
            words.jk(15).lineLimit(1)
            words.jk(15).fixedSize(horizontal: false, vertical: true)
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var words: Text {
        let title = Text(T("sit.light")).fontWeight(.semibold).foregroundStyle(AppRecipe.ink)
        let rest = Text(" " + remaining + " (" + T("sit.guide") + ")").foregroundStyle(AppRecipe.caption)
        return title + rest
    }
}

/// „Dein Geruch“ an der Spitze der Fahne des empfohlenen Sitzes.
enum ScentTag {
    static let size: CGFloat = 15
    static var box: CGSize {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let text = (T("welcome.scent") as NSString).size(withAttributes: [.font: font])
        return CGSize(width: ceil(text.width * 1.06), height: ceil(text.height))
    }

    /// Mitte des Worts auf der Karte: neben der Spitze, sonst darüber oder darunter. `nil`, wo es ein Zeichen, einen Namen, eine Fahne oder die Grenze
    /// berührte. Das Wort erklärt nur; lieber fehlt es, als dass es etwas verdeckt.
    static func spot(tip: CGPoint, size: CGSize, around boxes: [CGRect], in bounds: CGRect, avoiding borders: [[CGPoint]], plumes: [[CGPoint]]) -> CGPoint? {
        let beside: CGFloat = size.width / 2 + 9
        let above: CGFloat = size.height / 2 + 9
        let tries: [CGPoint] = [
            CGPoint(x: tip.x + beside, y: tip.y), CGPoint(x: tip.x - beside, y: tip.y), CGPoint(x: tip.x + beside, y: tip.y + above),
            CGPoint(x: tip.x - beside, y: tip.y + above), CGPoint(x: tip.x, y: tip.y - above), CGPoint(x: tip.x, y: tip.y + above)
        ]
        return tries.first { (middle: CGPoint) -> Bool in
            let box = CGRect(x: middle.x - size.width / 2, y: middle.y - size.height / 2, width: size.width, height: size.height)
            let wide = box.insetBy(dx: -4, dy: -3)
            guard bounds.contains(box), !boxes.contains(where: { $0.intersects(wide) }) else { return false }
            return !borders.contains { NameLayout.crosses($0, wide) } && !plumes.contains { NameLayout.covers($0, box) }
        }
    }
}

/// Das freie Kartenfeld zwischen Kopf und Blatt (neue Gestaltung): Nur dort stehen Namen.
enum MapField {
    /// Abstand der Namen zum Kopf: Erst hier ist sein Auslauf zu Ende.
    static let headGap: CGFloat = 20
    /// So viel Karte bleibt mindestens über dem Revier frei, damit die Grenze nicht am Titel klebt.
    static let topRoom: CGFloat = 16
    /// Kleines iPhone: beides knapper, damit das Revier die Höhe füllt.
    static let smallHeadGap: CGFloat = 14
    static let smallTopRoom: CGFloat = 8

    /// Um so viel liegt die Umrechnung der Karte neben dem Bild: Sie zählt nicht verlässlich ab der Bildschirmecke, sondern um die Ränder versetzt.
    /// `middle`: wo sie die Kartenmitte sieht. Wirklich liegt die in der Mitte zwischen den Rändern `top` und `bottom`.
    static func shift(middle: CGPoint?, size: CGSize, top: CGFloat, bottom: CGFloat) -> CGVector {
        guard let middle else { return .zero }
        return CGVector(dx: middle.x - size.width / 2, dy: middle.y - (top + size.height - bottom) / 2)
    }

    /// Das Feld in der Umrechnung der Karte. `top`, `bottom`: was oben und unten verdeckt oder für Apples Angaben frei bleibt.
    static func open(size: CGSize, top: CGFloat, bottom: CGFloat, shift: CGVector = .zero) -> CGRect {
        CGRect(x: 8 + shift.dx, y: top + shift.dy, width: max(size.width - 16, 1), height: max(size.height - top - bottom, 1))
    }

    /// Rand über dem Revier als Anteil seiner Höhe, sodass mindestens `top` Punkte frei bleiben. `room`: Platz darunter (`CreditRoom`).
    static func above(map: CGFloat, room: CGFloat, least: Double, top: CGFloat = topRoom) -> Double {
        guard map > 0 else { return least }
        return max(least, Double(top / max(map - top - room, room * 2)))
    }
}

/// Platz über dem Blatt für Apples „Rechtliche Informationen“ und die Wetterquelle.
enum CreditRoom {
    /// Eine Zeile mit Luft nach oben und unten.
    static let least: CGFloat = 34

    /// `credit`: gemessene Höhe unserer Zeile; in langen Sprachen steht sie über Apples Angabe, dann braucht es mehr.
    static func height(credit: CGFloat) -> CGFloat { max(least, credit + 16) }

    /// Rand unter dem Revier als Anteil seiner Höhe, sodass zwischen Grenze und Blatt mindestens `room` Punkte frei bleiben.
    /// `map`: freie Höhe der Karte, `above`: Rand darüber als Anteil.
    static func below(map: CGFloat, room: CGFloat, above: Double, least: Double) -> Double {
        guard map > 0 else { return least }
        let whole = max(map, room * 3)
        return max(least, Double(room / (whole - room)) * (1 + above))
    }
}
