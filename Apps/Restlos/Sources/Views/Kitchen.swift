import SwiftUI
import UIKit
import PhotoCore

/// Farben und Maße der App, Lauf 5 „Küchentisch“ (Sieger der Entwurfswahl 27.12.): cremiges Papier, weiße Karten mit
/// weichem Schatten, Espresso für Schrift und Knopf. Eine Farbe je Bedeutung: Grün nur „gerettet“, Rot nur „heute“,
/// Blau nur „fehlt“ (Lauf 18: Senfbraun statt Blau, `missingHex`). Dunkel: warme Brauntöne, Knopf hell und voll deckend.
enum Kitchen {
    /// Farbe, die sich hell und dunkel anpasst.
    static func uiDynamic(_ light: UInt32, _ dark: UInt32) -> UIColor {
        UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
    }

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: uiDynamic(light, dark))
    }

    // Grundflächen
    static let uiBackground = uiDynamic(0xFAF6F0, 0x17130F)
    /// Ein Grund überall: Creme (dunkel fast schwarzes Braun). Menüleiste im selben Ton (`KitchenTabBar`).
    static let background = Color(uiColor: uiBackground)
    static let surface = dynamic(0xFFFFFF, 0x241E18)
    /// Bildfläche hinter großen Zeichnungen (Gerichte, Zutaten in Zeilen).
    static let pictureGround = dynamic(0xF7ECDD, 0x33291F)
    static let uiLine = uiDynamic(0xEFE6D7, 0x3A3128)
    static let line = Color(uiColor: uiLine)
    /// Ältere Bezeichnung der feinen Linie (Lauf 1–4: „Glaslinie“).
    static let glass = line
    /// Fläche neutraler Kapseln („Alles da“, „Gekocht“).
    static let neutralFill = dynamic(0xF3EEE6, 0x2E2720)

    // Schrift
    static let uiInk = uiDynamic(0x2B2118, 0xF6EFE4)
    /// Text 1 und Symbole: Espresso (dunkel helles Creme).
    static let ink = Color(uiColor: uiInk)
    /// Lauf 14 (Dunkel): dunkel #CFC3B2 statt #C2B5A3 („noch 1 Tag“ auf den dunkelbraunen Karten wirkte grenzwertig):
    /// 9,5:1 auf der Karte #241E18, 8,2:1 auf der Bildfläche #33291F (vorher 8,2 bzw. 7,1; `darkSecondaryHex`, getestet).
    static let darkSecondaryHex: UInt32 = 0xCFC3B2
    /// Lauf 18 (V12): Nebentext hell eine Stufe dunkler, zentral für alle grauen Nebentexte („geschätzt“, „noch ca. 1 Tag“,
    /// Fußnoten): #5F564D statt #6E645A, auf Creme #FAF6F0 6,7:1 (vorher 5,4:1, im Bild ≈ 3,5–4:1 wirkend), auf
    /// Karte, Bildfläche, neutraler Kapsel und Grün-Fläche über 5,5:1. Werte getestet (`testLauf18DesignGreyContrast`).
    static let secondaryHex: (light: UInt32, dark: UInt32) = (0x5F564D, darkSecondaryHex)
    static let uiSecondary = uiDynamic(secondaryHex.light, secondaryHex.dark)
    /// Nebentext warmgrau, mindestens 4,5:1 auf Grund, Karte und Bildfläche (Verbesserung 4, getestet).
    static let secondary = Color(uiColor: uiSecondary)
    /// Lauf 17 (S10): Kennzeichnung „Beispieldaten“ eine Stufe kräftiger als Nebentext: hell #5C5249 auf Creme (7,1:1),
    /// dunkel #DDD2C2 auf Braun (12:1); vorher 11 pt Warmgrau, im Bild ≈ 3:1. Werte getestet.
    static let sampleNoteHex: (light: UInt32, dark: UInt32) = (0x5C5249, 0xDDD2C2)
    static let sampleNote = dynamic(sampleNoteHex.light, sampleNoteHex.dark)
    /// Platzhalter in Feldern, dunkler als iOS-Standard (D27: mindestens so kräftig wie #8E8E93).
    static let placeholder = dynamic(0x857A6E, 0x8C7F6E)

    // Bedeutungen
    /// Nur „heute“: Rot #C8412B (dunkel #FF7A5F).
    /// Lauf 17 (S13): dunkel helleres Korallrot #FF9078 (7,5:1 auf der Karte #241E18, 6,6:1 auf der Heute-Fläche #3D211A;
    /// vorher #FF7A5F, im Bild knapp wirkend). `darkTodayHex`, getestet.
    static let darkTodayHex: UInt32 = 0xFF9078
    static let today = dynamic(0xC8412B, darkTodayHex)
    /// Bildfläche der Heute-Karten: Rot 8 % auf Weiß.
    static let todayGround = dynamic(0xFBF0EE, 0x3D211A)
    /// Nur „fehlt“ (Einkauf). Lauf 8 (G10): Blau bleibt die eine Farbe für „fehlt“, aber gedämpft und wärmer (Schieferblau
    /// #3B5878 auf #E4E7EC, 5,9:1; dunkel #B4C6DB auf #29323D, 7,4:1) statt des kräftigen #1F4F9A, das neben Creme und
    /// Espresso fremd wirkte. Farbton 212°, weiter über 60° von Rot und Grün entfernt.
    /// Lauf 18 (V10): „fehlt“ aus der warmen Palette statt Schieferblau (das Hellblau-Grau wirkte neben Creme, Espresso,
    /// Terrakotta und Grün fremd): Senfbraun #6B4F22 auf Sandgold #F6E3BB (6,0:1; auf Karte 7,6:1, auf Creme 7,1:1),
    /// dunkel #E8C98A auf #3D3019 (8,0:1). Farbton ≈ 37°, von Rot (≈ 8°) durch Ton und Helligkeit getrennt, von Grün weit
    /// entfernt. `missingHex`, getestet.
    static let missingHex: (light: UInt32, dark: UInt32, fillLight: UInt32, fillDark: UInt32) = (0x6B4F22, 0xE8C98A, 0xF6E3BB, 0x3D3019)
    static let missing = dynamic(missingHex.light, missingHex.dark)
    /// Fläche der Kapseln und Knöpfe „fehlt“ (Lauf 18: Sandgold statt Blau-Grau).
    static let missingFill = dynamic(missingHex.fillLight, missingHex.fillDark)
    /// Nur „gerettet“: Grün #2E7D4F (dunkel #5CC98A), für große Zahl, Balken, Symbole.
    static let saved = dynamic(0x2E7D4F, 0x5CC98A)
    /// Kleine grüne Schrift auf grüner Fläche (dasselbe Grün, dunkler, damit es 4,5:1 erreicht).
    static let savedText = dynamic(0x246640, 0x5CC98A)
    /// Grün 15 % auf Weiß (Kapseln, Spur des Balkens).
    static let savedFill = dynamic(0xE0ECE5, 0x17301F)
    /// Gerettet-Block: Verlauf von oben links nach unten rechts, Schrift darauf.
    static let savedBlockTop = dynamic(0xE7F2E9, 0x1B3324)
    static let savedBlockBottom = dynamic(0xD4E9DA, 0x17301F)
    static let savedInk = dynamic(0x1F4D33, 0xCDEBD8)

    // Knopf
    /// Hauptknopf voll deckend: hell Espresso mit Creme-Schrift, dunkel Creme mit Espresso-Schrift (nie blass).
    static let buttonFill = dynamic(0x2B2118, 0xF6EFE4)
    static let buttonText = dynamic(0xFFF8EE, 0x2A2119)

    // Maße
    static let cardRadius: CGFloat = 20
    static let fridgeRadius: CGFloat = 20
    static let pictureRadius: CGFloat = 14
    static let edge: CGFloat = 20
    static let buttonHeight: CGFloat = 56
    /// Lauf 8 (G5, G9, G11): Abstand unter dem letzten Inhalt einer Seite mit Menüleiste: Leiste (rund 64 pt) + 16 + Luft,
    /// damit nichts halb unter der schwebenden Leiste liegt („Insgesamt 4 gerettet“, Abzeichen-Namen).
    /// Lauf 14: 124 = Leiste 64 + Verlauf 44 (`KitchenBarEdge.height`, vorher Streifen 16) + `endPadding` 16.
    /// Lauf 15 (P6, P7): 108 = Leiste 64 + Verlauf 28 + `endPadding` 16.
    static let barClearance: CGFloat = 108
    /// Lauf 15 (P16): zusätzliche Abdunklung hinter einem Blatt (zur leichten von iOS dazu, zusammen rund 30 %).
    static let sheetDim: Double = 0.2
    /// Lauf 8 (G8): Abstand unter dem Rezept-Inhalt über „Jetzt kochen“: Knopfhöhe + 24.
    static let buttonClearance: CGFloat = 56 + 24
    /// Lauf 10 (K1–K4): Höhe der schwebenden Menüleiste von iOS (rund).
    static let tabBarHeight: CGFloat = 64
    /// Lauf 10 (K1–K4), Grundregel: Kein Inhalt endet unter Hauptknopf oder Menüleiste. Innenabstand unten auf Seiten mit
    /// beidem = Knopf + Leiste + 16 pt.
    static let buttonBarClearance: CGFloat = buttonHeight + tabBarHeight + 16
    /// Lauf 11 (AA8): Innenabstand unten auf dem Start. Den Knopf rückt `safeAreaInset` schon hoch; der Rest der
    /// Grundregel (Leiste + 16, wie `barClearance` auf den anderen Seiten) kommt als Abstand dazu: zusammen
    /// `buttonBarClearance` (vorher fest 16 pt, die Leiste fehlte).
    static let homeBottomPadding: CGFloat = buttonBarClearance - buttonHeight
    /// Lauf 10 (K2): Der Hauptknopf sitzt 4 pt über der Menüleiste (angedockt) statt als zweite schwebende Ebene.
    static let dockGap: CGFloat = 4
    /// Lauf 12 (M1, M3, M5): Innenabstand am Ende des ScrollView-Inhalts. Leiste (safeArea von iOS) und Knopf bzw.
    /// Streifen (`safeAreaInset`) rücken das Scroll-Ende schon hoch; hier nur noch die Luft dazu. Zusammen auf Seiten nur
    /// mit Leiste: Leiste + `KitchenBarEdge.height` + `endPadding` = `barClearance` (96).
    /// Die älteren Zahlen `barClearance`, `buttonBarClearance` und `homeBottomPadding` bleiben als Gesamtmaß der
    /// Grundregel stehen, hängen aber nicht mehr als Innenabstand am Inhalt (dort zählten Leiste und Knopf doppelt).
    static let endPadding: CGFloat = 16
    /// Lauf 12 (M3): Knopf auf dem Start eine Stufe flacher (50 statt 56 pt), damit Knopf und Leiste nicht wie zwei
    /// schwere Balken übereinander liegen.
    static let homeButtonHeight: CGFloat = 50

    // Schrift: Serifen (New York) nur für die Hauptzeile und Rezepttitel, sonst SF.
    static let serifLarge = Font.system(.largeTitle, design: .serif, weight: .bold)
    static let serifTitle = Font.system(.title, design: .serif, weight: .bold)
    static let serifRecipe = Font.system(.title3, design: .serif, weight: .bold)
    /// Lauf 7 (E8): Rezepttitel auf den Karten der Ergebnis-Seite, eine Stufe kleiner (17 statt 20 pt).
    static let serifCard = Font.system(.headline, design: .serif, weight: .bold)
}

/// Hauptknopf 56 pt, Radius 28, Espresso, voll deckend; leichter warmer Schatten.
struct KitchenPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    /// Lauf 12 (M3): flachere Form für den Start (`Kitchen.homeButtonHeight`), mit leichterem Schatten.
    let compact: Bool

    /// Eigener Init: Der vom Compiler erzeugte wäre wegen der privaten Umgebungswerte nur in dieser Datei sichtbar.
    init(compact: Bool = false) {
        self.compact = compact
    }

    func makeBody(configuration: Configuration) -> some View {
        let height: CGFloat = compact ? Kitchen.homeButtonHeight : Kitchen.buttonHeight
        return configuration.label
            .font(.system(.body, weight: .semibold))
            .foregroundStyle(Kitchen.buttonText)
            .frame(maxWidth: .infinity, minHeight: height)
            .padding(.horizontal, 20)
            .background {
                RoundedRectangle(cornerRadius: height / 2, style: .continuous)
                    .fill(Kitchen.buttonFill)
                    .opacity(isEnabled ? (configuration.isPressed ? 0.88 : 1) : 0.4)
                    .shadow(color: Color(hex: 0x2A2119).opacity(isEnabled ? (compact ? 0.12 : 0.22) : 0),
                            radius: compact ? 6 : 10, x: 0, y: compact ? 3 : 6)
            }
            .contentShape(RoundedRectangle(cornerRadius: height / 2, style: .continuous))
    }
}

/// Ein Fach im Kühlschrank.
struct FridgeShelf: Identifiable {
    let id: String
    let title: String
    let items: [PantryItem]
    let isToday: Bool

    /// Lauf 15 (P8): Zähler „2 Sachen“ nur bei „Morgen und übermorgen“ und „Hat Zeit“; beim Fach „Heute“ nennt ihn die
    /// Überschrift schon („Heute weg: 2 Sachen“).
    var showsCount: Bool { !isToday }

    /// Lauf 5: Heute zwei große Karten je Reihe, Morgen und übermorgen drei kleine, „Hat Zeit“ als waagerechte Kapseln
    /// (0 = keine Karten). Ein festes Raster je Fach, alle Karten einer Reihe gleich hoch.
    var columns: Int {
        switch id {
        case "today": return 2
        case "soon": return 3
        default: return 0
        }
    }

    /// Oben „Heute“ (auch schon drüber), Mitte „Morgen und übermorgen“, unten „Hat Zeit“.
    static func shelves(_ open: [PantryItem], now: Date = .now) -> [FridgeShelf] {
        func pick(_ urgencies: [Pantry.Urgency]) -> [PantryItem] {
            // Lauf 14 (N6): nach Tag (nicht nach Uhrzeit, die beim Anlegen zufällig ist), bei gleichem Tag nach Name:
            // Feta und Cherrytomaten stehen hell und dunkel in derselben Reihenfolge.
            open.filter { urgencies.contains(Pantry.urgency(daysLeft: $0.daysLeft(now: now))) }
                .sorted { FridgeShelf.comesFirst($0, $1, now: now) }
        }
        return [
            FridgeShelf(id: "today", title: T("fridge.shelf.today"), items: pick([.expired, .today]), isToday: true),
            FridgeShelf(id: "soon", title: T("fridge.shelf.soon"), items: pick([.soon]), isToday: false),
            FridgeShelf(id: "later", title: T("fridge.shelf.later"), items: pick([.fine]), isToday: false)
        ]
    }

    /// Lauf 14 (N6): feste Reihenfolge im Fach: erst der frühere Tag, dann der Name (ohne Groß/Klein), dann das Datum.
    static func comesFirst(_ a: PantryItem, _ b: PantryItem, now: Date = .now) -> Bool {
        let dayA: Int = a.daysLeft(now: now)
        let dayB: Int = b.daysLeft(now: now)
        if dayA != dayB { return dayA < dayB }
        let order: ComparisonResult = a.name.localizedStandardCompare(b.name)
        if order != .orderedSame { return order == .orderedAscending }
        return a.useBy < b.useBy
    }

    /// Reihen für das Raster (letzte Reihe kann kürzer sein).
    static func rows<Element>(_ items: [Element], columns: Int) -> [[Element]] {
        guard columns > 0 else { return [items] }
        var out: [[Element]] = []
        var index = 0
        while index < items.count {
            out.append(Array(items[index..<min(index + columns, items.count)]))
            index += columns
        }
        return out
    }
}

/// Texte unter den Namen im Kühlschrank (getestet).
enum FridgeNote {
    /// Heute-Karte: kein zweites Rot, sondern grau „seit 3 Tagen da“ (Verbesserung 5); Abgelaufenes „drüber“.
    static func today(_ item: PantryItem, now: Date = .now, calendar: Calendar = .current) -> String {
        if item.daysLeft(now: now, calendar: calendar) < 0 { return T("days.over") }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: item.addedAt),
                                           to: calendar.startOfDay(for: now)).day ?? 0
        if days <= 0 { return T("home.since.today") }
        return days == 1 ? T("home.since.one") : T("home.since.n", days)
    }

    /// Lauf 15 (P9): Unterzeile der Heute-Karte in Rot: „Heute verbrauchen“, Abgelaufenes „drüber“. Das „seit … da“
    /// (`today`) bleibt für VoiceOver; sichtbar trug es die Dringlichkeit nicht.
    static func urgency(_ item: PantryItem, now: Date = .now, calendar: Calendar = .current) -> String {
        item.daysLeft(now: now, calendar: calendar) < 0 ? T("days.over") : T("home.useToday")
    }

    /// Lauf 17 (S9): Sichtbare Unterzeile der Heute-Karte. „Heute verbrauchen“ wiederholte nur die rote Marke „● Heute“
    /// des Fachs; jetzt steht dort, woher das Datum kommt: „geschätzt“ (grau, `isEstimate`). Abgelaufenes bleibt rot
    /// „drüber“. „Heute verbrauchen“ (`urgency`) bleibt für VoiceOver. Die anderen Fächer sagen „noch ca. 2 Tage“.
    /// Lauf 18 (V6): „geschätzt“ allein war mehrdeutig (was ist geschätzt?); jetzt an die Tagesangabe gebunden:
    /// „bis heute · geschätzt“ (`fridge.today.estimatedDay`, 8 Sprachen, kurz genug für die Kachel).
    static func todayLine(_ item: PantryItem, now: Date = .now, calendar: Calendar = .current) -> (text: String, isEstimate: Bool) {
        item.daysLeft(now: now, calendar: calendar) < 0 ? (T("days.over"), false) : (T("fridge.today.estimatedDay"), true)
    }

    /// „noch 1 Tag“, „noch 6 Tage“, „heute“, „drüber“.
    static func days(_ days: Int) -> String {
        switch Pantry.urgency(daysLeft: days) {
        case .expired: return T("days.over")
        case .today: return T("days.today")
        default: return days == 1 ? T("days.one") : T("days.n", days)
        }
    }

    /// Für VoiceOver: „Feta, noch 1 Tag“.
    static func spoken(_ item: PantryItem) -> String {
        [item.name, days(item.daysLeft())].joined(separator: ", ")
    }

    /// „1 Sache“, „3 Sachen“.
    static func count(_ n: Int) -> String {
        n == 1 ? T("home.count.one") : T("home.count.n", n)
    }
}

/// Lauf 8 (G6, G8, G10): Grund hinter einem schwebenden Hauptknopf: 24 pt weicher Verlauf über dem Knopf, darunter deckend
/// bis zum unteren Rand (auch hinter der Menüleiste). Vorher schien der Inhalt halb durch Knopf und Leiste.
/// Lauf 10 (K2–K4): Verlauf 40 statt 24 pt: Was unter dem Knopf weiterläuft, blendet sichtbar aus, statt abgeschnitten
/// auszusehen („Haferflocken“, „Fehlt: …“, „5 Schritte“).
/// Lauf 12 (M3, M5): Die Bilder zeigen die Seite ungescrollt; was dort unter dem Knopf weiterläuft, stand im langen,
/// gleichmäßigen 40-pt-Verlauf halb durchsichtig da („Geistertext“). Der Verlauf war danach steil: nach einem Achtel des
/// Weges schon fast deckend, danach voll. Ergebnis: eine klare, weiche Kante (rund 12 pt), darunter ruhiger
/// Creme-Grund bis zum Knopf (der Knopf steht „im Dock“ statt als zweite Ebene über dem Inhalt).
/// Lauf 14 (Kern-Befund): Die steile Kante (12 pt auf 92 %) sah in Ruhelage wie ein Darstellungsfehler aus: Karten und
/// Schritte waren waagerecht gekappt. Jetzt ein sanfter Verlauf über 44 pt ohne Stufe (`opacities`, je Viertel höchstens
/// 30 Prozentpunkte mehr): Der Inhalt blendet direkt über Knopf bzw. Leiste zum Grund aus, überall gleich (Start, Rezept,
/// Ergebnis über dem Knopf; Gerettet, Rezepte, Einkauf über der Leiste per `KitchenBarEdge`).
/// Lauf 15 (P6, P7): Der 44-pt-Verlauf legte in Ruhelage eine halb deckende Creme-Schicht über ganze Zeilen („Hat Zeit“
/// auf dem Start grob 2,5:1, Kennzahlen auf „Gerettet“ unlesbar). Jetzt 28 pt, oben fast durchsichtig (im oberen Fünftel
/// höchstens 8 %, dort bleibt Nebentext auf weißer Karte über 4,5:1) und erst im unteren Teil deckend: Was knapp über
/// Knopf oder Leiste endet, steht voll lesbar da; nur das letzte Stück blendet weich aus. Hell und dunkel dieselbe Kurve.
/// Lauf 17 (S3, S4): nur noch über der Menüleiste (`KitchenBarEdge`); über dem Hauptknopf steht `KitchenButtonDock`.
struct KitchenBottomFade: View {
    /// Höhe des Verlaufs über Knopf bzw. Leiste.
    static let fade: CGFloat = 28
    /// Deckkraft des Grundes an gleichmäßig verteilten Stellen des Verlaufs (oben durchsichtig, unten deckend).
    static let opacities: [Double] = [0, 0.08, 0.3, 0.6, 0.85, 1]

    /// Lauf 15 (P6): Deckkraft an einer Stelle `y` (0 = Oberkante des Verlaufs, `fade` = Unterkante), linear zwischen
    /// den Stellen von `opacities`. Für den Test „Nebentext im oberen Teil noch lesbar“.
    static func opacity(at y: CGFloat) -> Double {
        let last: Int = opacities.count - 1
        let position: Double = Double(min(max(y / fade, 0), 1)) * Double(last)
        let lower: Int = min(Int(position.rounded(.down)), last)
        let upper: Int = min(lower + 1, last)
        let part: Double = position - Double(lower)
        return opacities[lower] + (opacities[upper] - opacities[lower]) * part
    }
    /// Größter Sprung zwischen zwei Stellen (Test: keine harte Kante).
    static var maxStep: Double {
        var step: Double = 0
        for index in 1..<opacities.count { step = max(step, opacities[index] - opacities[index - 1]) }
        return (step * 1000).rounded() / 1000
    }

    /// Höhe des Verlaufs; Standard `fade`.
    var height: CGFloat?

    private var stops: [Gradient.Stop] {
        let last: CGFloat = CGFloat(Self.opacities.count - 1)
        return Self.opacities.enumerated().map { index, opacity in
            Gradient.Stop(color: Kitchen.background.opacity(opacity), location: CGFloat(index) / last)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
                .frame(height: height ?? Self.fade)
            Kitchen.background
        }
        .ignoresSafeArea(edges: .bottom)
        .allowsHitTesting(false)
    }
}

/// Lauf 17 (S3, S4): Grund hinter einem Hauptknopf (Start, Ergebnis, Rezept) als „Dock“: deckend ab 16 pt über der
/// Knopfoberkante, oben eine feine Linie. Der sanfte 28-pt-Verlauf (`KitchenBottomFade`) ließ in Ruhelage die nächste
/// Karte halb durchsichtig unter dem Knopf stehen („20 Min. · Einfach …“, Schritt 1 „Zucchini in dünne Scheiben“): Das
/// las sich wie ausgewaschen. Jetzt ist alles über der Linie voll lesbar, darunter nichts; die Linie macht die Kante zur
/// gewollten Leiste (wie eine Werkzeugleiste von iOS) statt zu einem Darstellungsfehler (Lauf 14). Ganz unten beim
/// Scrollen endet der letzte Inhalt über der Linie (`safeAreaInset` + `Kitchen.endPadding`). Die Seiten nur mit
/// Menüleiste behalten den sanften Verlauf (`KitchenBarEdge`): Dort liegt in Ruhelage nichts mehr darunter.
struct KitchenButtonDock: View {
    /// Abstand von der Linie bis zur Oberkante des Knopfs.
    static let gap: CGFloat = 16
    /// Stärke der Linie.
    static let lineHeight: CGFloat = 1

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Kitchen.line)
                .frame(height: Self.lineHeight)
            Kitchen.background
        }
        .ignoresSafeArea(edges: .bottom)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Lauf 12 (M1): Ursache, warum frühere Abstände (`barClearance` 96) nichts änderten: Ein Innenabstand am Ende des
/// ScrollView-Inhalts wirkt nur ganz unten beim Scrollen. Die Bildschirmfotos zeigen die Seite oben; ist sie länger als
/// der Bildschirm, läuft der Inhalt dort zwingend unter der schwebenden Menüleiste von iOS weiter (die Leiste rückt den
/// Inhalt über die safeArea schon selbst hoch, der Abstand kam doppelt dazu, aber nur am Ende). Lösung: über der
/// Leiste ein 16-pt-Streifen per `safeAreaInset` am ScrollView (rückt das Scroll-Ende hoch) mit deckendem Creme-Grund,
/// der bis unter die Leiste reicht: kein Inhalt scheint mehr unter oder neben der Leiste durch, das Ende liegt
/// Leiste + 16 + `Kitchen.endPadding` über dem Rand.
/// Lauf 14 (Kern-Befund, N2): Der 16-pt-Streifen gab eine harte Kante (Abzeichen-Namen auf „Gerettet“ waagerecht gekappt).
/// Jetzt derselbe sanfte 44-pt-Verlauf wie über dem Knopf (`KitchenBottomFade.fade`). Weil der Bereich per `safeAreaInset`
/// so hoch ist wie der Verlauf, steht ganz unten beim Scrollen der letzte Inhalt vollständig darüber (nie im Verlauf):
/// Leiste + 44 + `Kitchen.endPadding` = `Kitchen.barClearance` (124).
struct KitchenBarEdge: ViewModifier {
    /// Verlauf über der Menüleiste, gleich hoch wie `KitchenBottomFade.fade` (Test).
    /// Lauf 15 (P6, P7): 28 pt wie `KitchenBottomFade.fade`.
    static let height: CGFloat = 28

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear
                .frame(height: Self.height)
                .frame(maxWidth: .infinity)
                .background { KitchenBottomFade(height: Self.height) }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    /// Lauf 12 (M1): an jedes ScrollView einer Seite mit Menüleiste, aber ohne eigenen Hauptknopf (Gerettet, Rezepte,
    /// Einkauf). Seiten mit Knopf (Start, Rezept) tragen den Knopf selbst per `safeAreaInset` mit `KitchenBottomFade`.
    func kitchenBarEdge() -> some View {
        modifier(KitchenBarEdge())
    }
}

/// Markenzeichen: der Kühlschrank als drei Fächer. Heute große Karten mit Rot-8-%-Bildfläche, Morgen und übermorgen
/// kleine Karten, „Hat Zeit“ als Kapseln (Lauf 8, G6: umbrechend statt zum Wischen, keine halbe dritte Kapsel mehr).
/// Tippen öffnet die Auswahl (verbraucht, weggeworfen, …), langes Drücken und VoiceOver bieten dieselben Aktionen.
struct FridgeView: View {
    let items: [PantryItem]
    var onSelect: (PantryItem) -> Void = { _ in }
    var onUsed: (PantryItem) -> Void = { _ in }
    var onWasted: (PantryItem) -> Void = { _ in }
    var onExtend: (PantryItem) -> Void = { _ in }
    /// Lauf 7 (E4): Hinweis „Die Tage sind Schätzungen …“ hinter einem ⓘ am Fach „Hat Zeit“ statt als Text unter der
    /// Menüleiste.
    var info: String?

    /// Lauf 15 (P9): 18 statt 22 pt zwischen den Fächern; gleicht die größere Bildfläche der Heute-Karten aus, damit der
    /// Kühlschrank in Ruhelage nicht tiefer in den Verlauf über dem Knopf rutscht.
    /// Lauf 18 (V1): 14 statt 18 pt (zwei Lücken, 8 pt), damit die Karte „Gemerkt“ in Ruhelage ganz über dem Dock steht
    /// (`HomeLayout`, nachgerechnet).
    static let shelfSpacing: CGFloat = HomeLayout.shelfSpacing

    var body: some View {
        VStack(alignment: .leading, spacing: Self.shelfSpacing) {
            ForEach(FridgeShelf.shelves(items)) { shelf in
                shelfView(shelf)
            }
        }
    }

    private func shelfView(_ shelf: FridgeShelf) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                if shelf.isToday {
                    Circle().fill(Kitchen.today).frame(width: 8, height: 8).alignmentGuide(.firstTextBaseline) { $0[.bottom] - 1 }
                }
                Text(shelf.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(shelf.isToday ? Kitchen.today : (shelf.columns == 0 ? Kitchen.secondary : Kitchen.ink))
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                if !shelf.items.isEmpty && shelf.showsCount {
                    Text(FridgeNote.count(shelf.items.count)).font(.footnote).foregroundStyle(Kitchen.secondary)
                }
                if shelf.columns == 0, let info {
                    InfoButton(text: info)
                        .padding(.vertical, -6)
                }
            }
            if shelf.items.isEmpty {
                Text(T("fridge.shelf.empty"))
                    .font(.footnote)
                    .foregroundStyle(Kitchen.secondary)
            } else if shelf.columns == 0 {
                // Lauf 8 (G6): Kapseln brechen um, statt zur Seite zu laufen. Lauf 10 (K2): in zwei gleich breiten Spalten
                // (`LaterCapsule.columns`), damit „Hat Zeit“ geordnet und vollständig zweispaltig steht.
                Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                    ForEach(Array(FridgeShelf.rows(shelf.items, columns: LaterCapsule.columns).enumerated()), id: \.offset) { _, row in
                        GridRow {
                            ForEach(row) { item in
                                itemButton(item) { LaterCapsule(item: item, fills: true) }
                            }
                            ForEach(row.count..<LaterCapsule.columns, id: \.self) { _ in
                                Color.clear.gridCellUnsizedAxes(.vertical)
                            }
                        }
                    }
                }
            } else {
                let spacing: CGFloat = shelf.isToday ? 12 : 10
                Grid(horizontalSpacing: spacing, verticalSpacing: spacing) {
                    ForEach(Array(FridgeShelf.rows(shelf.items, columns: shelf.columns).enumerated()), id: \.offset) { _, row in
                        GridRow {
                            ForEach(row) { item in
                                itemButton(item) {
                                    if shelf.isToday { TodayCard(item: item) } else { SoonCard(item: item) }
                                }
                            }
                            ForEach(row.count..<shelf.columns, id: \.self) { _ in
                                Color.clear.gridCellUnsizedAxes(.vertical)
                            }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func itemButton<Content: View>(_ item: PantryItem, @ViewBuilder label: () -> Content) -> some View {
        let content: Content = label()
        return Button { onSelect(item) } label: { content }
            .buttonStyle(.plain)
            .accessibilityHint(T("fridge.item.hint"))
            .accessibilityAction(named: T("pantry.used")) { onUsed(item) }
            .accessibilityAction(named: T("pantry.wasted")) { onWasted(item) }
            .accessibilityAction(named: T("pantry.extend")) { onExtend(item) }
            .contextMenu {
                Button { onUsed(item) } label: { SwiftUI.Label(T("pantry.used"), systemImage: "checkmark") }
                Button { onExtend(item) } label: { SwiftUI.Label(T("pantry.extend"), systemImage: "calendar.badge.plus") }
                Button(role: .destructive) { onWasted(item) } label: { SwiftUI.Label(T("pantry.wasted"), systemImage: "trash") }
            }
            .transition(.opacity.combined(with: .move(edge: .top)))
    }
}

/// Lauf 7 (E4): ⓘ mit kleinem Fenster (auf dem iPhone als Sprechblase, nicht als Blatt).
struct InfoButton: View {
    let text: String
    @State private var shown = false

    init(text: String) {
        self.text = text
    }

    var body: some View {
        Button { shown = true } label: {
            Image(systemName: "info.circle")
                .font(.footnote)
                .foregroundStyle(Kitchen.secondary)
                .frame(width: 32, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("pantry.info"))
        .popover(isPresented: $shown) {
            ScrollView {
                Text(text)
                    .font(.footnote)
                    .foregroundStyle(Kitchen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(16)
            }
            .frame(idealWidth: 320, maxHeight: 360)
            .presentationCompactAdaptation(.popover)
        }
    }
}

/// Heute-Karte: Bildfläche Rot 8 % mit Zeichnung, Name 16 halbfett (höchstens zwei Zeilen), darunter rot „Heute verbrauchen“.
/// Lauf 15 (P9): Zeichnung 78 statt 62 pt auf 88 statt 78 pt Fläche (vorher ≈ 50 px Bild in 150 px rosa Feld), die
/// Unterzeile trägt die Dringlichkeit in Rot (#C8412B auf Weiß 4,9:1, dunkel #FF7A5F auf #241E18 6,4:1; getestet).
struct TodayCard: View {
    let item: PantryItem

    static let pictureSize: CGFloat = 78
    static let pictureHeight: CGFloat = 88

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FoodPicture(name: item.name, category: item.category, size: Self.pictureSize)
                .frame(maxWidth: .infinity)
                .frame(height: Self.pictureHeight)
                .background(Kitchen.todayGround, in: RoundedRectangle(cornerRadius: Kitchen.pictureRadius, style: .continuous))
            BalancedName(name: item.name, font: .callout.weight(.semibold))
                .foregroundStyle(Kitchen.ink)
                .padding(.top, 11)
            // Lauf 17 (S9): „geschätzt“ grau statt „Heute verbrauchen“ (doppelt zur Marke „● Heute“); drüber bleibt rot.
            let line: (text: String, isEstimate: Bool) = FridgeNote.todayLine(item)
            Text(line.text)
                .font(line.isEstimate ? Font.footnote : Font.footnote.weight(.semibold))
                .foregroundStyle(line.isEstimate ? Kitchen.secondary : Kitchen.today)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.top, 3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .kitchenCard()
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var spoken: String {
        [item.name, FridgeNote.urgency(item), FridgeNote.today(item)].joined(separator: ", ")
    }
}

/// Morgen-und-übermorgen-Karte: Zeichnung 50 pt frei auf Weiß, Name 15 halbfett, „noch 1 Tag“.
struct SoonCard: View {
    let item: PantryItem

    var body: some View {
        VStack(spacing: 0) {
            FoodPicture(name: item.name, category: item.category, size: 48)
            BalancedName(name: item.name, font: .subheadline.weight(.semibold), alignment: .center)
                .foregroundStyle(Kitchen.ink)
                .padding(.top, 8)
            Text(FridgeNote.days(item.daysLeft()))
                .font(.footnote)
                .foregroundStyle(Kitchen.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.top, 2)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .kitchenCard()
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FridgeNote.spoken(item))
    }
}

/// „Hat Zeit“: Kapsel 44 pt hoch, Bild 24, Name 15, Tage 13 (Verbesserung 3).
struct LaterCapsule: View {
    let item: PantryItem
    /// Lauf 10 (K2): in der Spalte volle Breite; der Name wird eher etwas kleiner als abgeschnitten.
    var fills: Bool = false

    /// Lauf 10 (K2): „Hat Zeit“ in zwei Spalten.
    static let columns: Int = 2
    /// Lauf 12 (M12): Zeichnung mindestens 24 pt (jetzt 30) auf einem 36-pt-Kreis.
    /// Lauf 19 (X4): 28 pt, also 4 pt Innenabstand im Kreis (die Eier liefen über die Kreiskante; dazu im Bild eine
    /// dunklere Seite je Ei, `warm_art.py`).
    static let pictureSize: CGFloat = 28
    static let pictureGround: CGFloat = 36
    static var pictureInset: CGFloat { (pictureGround - pictureSize) / 2 }

    var body: some View {
        HStack(spacing: 8) {
            // Lauf 12 (M12): Bild 30 pt (vorher 26, im Bild nur rund 16 px und blass) auf einem warmen Kreis 36 pt, damit
            // helle Zeichnungen (Joghurt, Eier) auf der weißen Kapsel in voller Farbe stehen.
            FoodPicture(name: item.name, category: item.category, size: Self.pictureSize)
                .frame(width: Self.pictureGround, height: Self.pictureGround)
                .background(Kitchen.pictureGround, in: Circle())
            VStack(alignment: .leading, spacing: 0) {
                // Lauf 7 (Rest): Name nie abgeschnitten („Naturjoghu…“); die Kapsel wird breiter, die Reihe lässt sich wischen.
                Text(item.name).font(.subheadline.weight(.semibold)).foregroundStyle(Kitchen.ink).lineLimit(1)
                    .minimumScaleFactor(fills ? 0.7 : 1)
                    .fixedSize(horizontal: !fills, vertical: false)
                Text(FridgeNote.days(item.daysLeft())).font(.footnote).foregroundStyle(Kitchen.secondary).lineLimit(1)
                    .minimumScaleFactor(fills ? 0.8 : 1)
                    .fixedSize(horizontal: !fills, vertical: false)
            }
            if fills { Spacer(minLength: 0) }
        }
        // Lauf 12 (M12): Kreis innen konzentrisch zur Kapsel (4 pt Rand).
        .padding(.leading, 4)
        .padding(.trailing, 14)
        .padding(.vertical, 4)
        .frame(minHeight: 44)
        .frame(maxWidth: fills ? .infinity : nil, alignment: .leading)
        .background {
            Capsule().fill(Kitchen.surface).shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .contentShape(Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FridgeNote.spoken(item))
    }
}

/// Leerer Kühlschrank (D19): echte Zeichnung (Regal mit Bodenleiste, Vektor-Bild `scene_fridge`) statt grauer Linien,
/// darunter der Satz und auf Wunsch der Knopf zum Foto. Karte 220 pt statt 320.
struct EmptyFridgeView: View {
    var height: CGFloat = EmptyFridgeView.cardHeight
    var message: String = T("fridge.empty")
    var onScan: (() -> Void)?

    static let cardHeight: CGFloat = 220
    /// Lauf 12 (M6): Bild des leeren Kühlschranks (offen, 350 x 176, hell und dunkel).
    static let sceneAsset: String = "scene_fridge_open"
    /// Höhe der Zeichnung in der Karte (Rest: Satz und Rand).
    static let sceneHeight: CGFloat = 118
    /// Lauf 7 (E9): Kamera-Symbol (gut 22 pt hoch) um 17 pt nach oben, damit es auf der Regallinie in der Mitte steht.
    static let cameraLift: CGFloat = -17

    var body: some View {
        VStack(spacing: 14) {
            // Lauf 12 (M6): echte Zeichnung „offener, leerer Kühlschrank“ (Tür auf, drei Fächer, Licht, Sucher-Ecken als
            // Kamera-Hinweis; `warm_art.py`, Bild `scene_fridge_open`) statt des beigen Regal-Ausschnitts, der wie ein nicht
            // geladenes Bild wirkte. Ganz sichtbar (`fit`) auf der warmen Bildfläche.
            Image(Self.sceneAsset)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: Self.sceneHeight)
                .frame(maxWidth: .infinity)
                .background(Kitchen.pictureGround, in: RoundedRectangle(cornerRadius: Kitchen.pictureRadius, style: .continuous))
                // Lauf 10 (K8): kein Kamera-Symbol mehr auf dem Regal; es wiederholte nur den Kamera-Knopf darunter.
                .accessibilityHidden(true)
            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Kitchen.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
            if let onScan {
                Button(T("scan.title"), action: onScan)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Kitchen.ink)
            }
        }
        // Lauf 10 (K8): innen oben und unten je 16 pt, Höhe nach Inhalt (vorher 12 oben, 55–65 leer unten).
        .padding(Self.innerPadding)
        .frame(maxWidth: .infinity)
        .kitchenCard()
    }

    /// Lauf 10 (K8): gleicher Innenrand oben und unten.
    static let innerPadding: CGFloat = 16
}

/// Namen als Satz in der Sprache des iPhones („Reis und Spinat“), höchstens drei.
/// Lauf 17 (S7): Mit Rest mit Kommas und „+1“ („Zucchini, Eier, Feta +1“) statt „Eier und Feta und 1 weitere“ (das
/// „und“ des Satzes und das „und“ des Rests standen doppelt).
enum NameList {
    static func joined(_ names: [String], limit: Int = 3) -> String {
        let shown = Array(names.prefix(limit))
        guard names.count > limit else { return ListFormatter.localizedString(byJoining: shown) }
        return T("names.more", shown.joined(separator: ", "), names.count - limit)
    }
}

/// Lauf 17 (S8): eigenes Symbol für „gerettet“ (Reiter, Kapsel oben auf dem Start, „Rettet 3“, „2 gerettet“, Tageskreise):
/// der Rettungsring. Vorher dasselbe Blatt, das im Fragebogen „vegan“ heißt. Getestet (Symbol vorhanden).
/// Lauf 18 (V7): Der Rettungsring las sich als „Hilfe/Support“. Jetzt das Kreislauf-Zeichen `arrow.3.trianglepath`
/// (SF Symbols ab iOS 13): „wieder verwertet statt weggeworfen“, passend zu „Reste“. Es hat keine gefüllte Fassung,
/// darum steht auf den grünen Tageskreisen und Abzeichen dasselbe Zeichen. Getestet (Symbol vorhanden, nicht Ring/Blatt).
enum KitchenSymbols {
    static let saved: String = "arrow.3.trianglepath"
    static let savedFill: String = "arrow.3.trianglepath"
}

/// Kennzeichnung „Beispieldaten“ für die automatischen Bildschirmfotos (einmal je Seite, nicht in jedem Titel).
/// Lauf 10 (K11): bleibt sichtbar (ehrlich: es sind Beispieldaten), aber dezent als kleine Kopfzeile unter dem Titel statt
/// mitten in der Seite.
struct SampleDataNote: View {
    static var isShown: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Lauf 17 (S10): 13 pt (vorher 11) in `Kitchen.sampleNote` (über 7:1).
    static let font: Font = .footnote

    var body: some View {
        if Self.isShown {
            Label(T("demo.note"), systemImage: "info.circle")
                .font(Self.font)
                .foregroundStyle(Kitchen.sampleNote)
        }
    }
}
