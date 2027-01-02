import SwiftUI
import UIKit
import CoreText

/// Der ganze Grundstil von Belego an einer Stelle: Farben, Schriften, Radien, Linienstärken und Abstände.
/// Ein späterer Wechsel des Grundstils ändert nur diese Datei.
///
/// Grundstil „Lagune“ (SOLL §12, leicht und modern; blinde Abstimmung entwuerfe/abstimmung.md):
/// reines Weiß #FFFFFF, Karten zart wassergrün #F1F7F8 ohne Rahmen, Tinte #0C1A1E, ein Akzent Petrol #005C6F
/// (für „gegenüber dem Kaufpreis“ bei Gewinn und Verlust derselbe), Magenta #A3195B nur für „bitte prüfen“. Zahlen und Titel in Sora (Strichstärke 300),
/// Text in Figtree, 26-pt-Rundung. Kein Beige, keine Buch-Serifen, keine Versal-Etiketten.
/// Jede Farbe hat eine Fassung für den dunklen Modus.
struct Stil {
    // MARK: Farben

    /// Haupttext, Kennzahlen.
    var tinte: Color = Stil.farbe(0x0C1A1E, 0xEEF5F6)
    /// Hintergrund der Bildschirme (reines Weiß, kein Papierton).
    var grund: Color = Stil.farbe(0xFFFFFF, 0x0E1014)
    /// Fläche von Karten (zart wassergrün getönt).
    var karte: Color = Stil.farbe(0xF1F7F8, 0x172326)
    /// Der eine Akzent: Zählwerk-Skala, aktive Reiter, Links, Haupttaste.
    var akzent: Color = Stil.farbe(0x00596B, 0x5CC3D6)
    /// Zarte Akzent-Fläche (aktiver Reiter, Auswahl).
    var akzentHell: Color = Stil.farbe(0xDDEFF2, 0x15343B)
    /// Nur für „bitte prüfen“ (unsichere gelesene Werte).
    var pruefen: Color = Stil.farbe(0xA3195B, 0xF08DBC)
    /// Fenster der Zählwerk-Ziffern.
    var zifferFlaeche: Color = Stil.farbe(0xE6F0F2, 0x203034)
    /// Nebentext (mindestens 7:1 auf Weiß).
    var gedaempft: Color = Stil.farbe(0x43555A, 0xA3B5BA)
    /// Feine Trennlinien.
    var linie: Color = Stil.farbe(0xDAE6E8, 0x263538)
    /// Gewinn (nur in Auswertungen, nie auf dem Start: „seit Kauf“ steht in Tinte).
    var plus: Color = Stil.farbe(0x0F6A43, 0x6CCB98)
    /// Verlust und Fehler.
    var minus: Color = Stil.farbe(0xA0282D, 0xF08A8D)
    /// Haupttaste: Fläche und Schrift darauf.
    var taste: Color = Stil.farbe(0x00596B, 0x5CC3D6)
    var aufTaste: Color = Stil.farbe(0xFFFFFF, 0x0E1014)
    /// Balken auf dem Depotblatt, der Strich vor jedem Namen und die Punkte der Auswertung: größte Position zuerst, von stark nach zart, auch das zarteste Stück
    /// hebt sich vom Grund ab.
    var band: [Color] = [
        Stil.farbe(0x00596B, 0x5CC3D6),
        Stil.farbe(0x2F7D8C, 0x53AFC1),
        Stil.farbe(0x5B9DAA, 0x4B9BAB),
        Stil.farbe(0x7FB3BE, 0x428896),
        Stil.farbe(0x9CC4CD, 0x3A7480)
    ]
    /// Alles ab der sechsten Position, grau statt petrol.
    var bandRest: Color = Stil.farbe(0xA7B1B5, 0x66757B)

    /// Der Textmarker, das Markenzeichen von Belego: ein Strich hinter einer belegten Zahl, nie ein Kasten.
    var markeFlaeche: Color = Stil.farbe(0xCFEAF2, 0x164A57)
    /// Derselbe Marker hinter einer ganzen Zeile in kleiner Schrift, etwas heller.
    var markeZeile: Color = Stil.farbe(0xDDF0F6, 0x164650)
    /// Das Band vom Beleg zum gelesenen Feld, in einer Farbe von Anfang bis Ende.
    var markeBand: Color = Stil.farbe(0xCFE8F1, 0x184A55)
    /// „optional“ in einem leeren Feld (über 5:1 auf Weiß).
    var freiwillig: Color = Stil.farbe(0x5F6F75, 0x9AABB0)
    /// Leeres Formular: Wörter ohne Werte, nur Zier.
    var leerWort: Color = Stil.farbe(0x5A6970, 0xA3B5BA)
    /// Pfeil am Ende einer Zeile.
    var pfeil: Color = Stil.farbe(0x5B6B70, 0x8FA1A6)
    /// Papier: Fläche der Blätter und ihr Rand, zugleich die Linie über jedem Beleg einer Liste.
    var papier: Color = Stil.farbe(0xFFFFFF, 0x171D21)
    var papierRand: Color = Stil.farbe(0xB5CDD3, 0x45545A)
    /// Der Ausschnitt des eigenen Belegs: hell wie das Papier, im Dunkeln eine gedämpfte Fläche. Angetippt zeigt er das helle Original.
    var belegGrund: Color = Stil.farbe(0xFFFFFF, 0x1A1F26)
    /// Blatt von unten; das Papier darauf ist im Dunkeln heller, damit es sich abhebt.
    var blattGrund: Color = Stil.farbe(0xFFFFFF, 0x171D21)
    var blattPapier: Color = Stil.farbe(0xFFFFFF, 0x1F272C)
    var blattRand: Color = Stil.farbe(0xB5CDD3, 0x4B5B61)

    // MARK: Schriften (Sora für Zahlen/Titel, Figtree für Text; Rangordnung: Gesamtwert groß und leicht, Titel, Abschnitt, Text, Notiz)

    /// Gesamtwert des Depots (die eine große, leichte Zahl).
    var gesamtwert: Font = Stil.schrift(.sora, .light, 32, .largeTitle)
    /// Depotwert auf dem Start: die größte Zahl der App.
    var depotwert: Font = Stil.schrift(.sora, .light, 44, .largeTitle)
    /// Dieselbe Größe für verborgene Beträge: In Sora sind die Punkte Quadrate, in Figtree rund.
    var depotwertPunkte: Font = Stil.schrift(.figtree, .regular, 44, .largeTitle)
    /// Betrag im Kopfsatz (etwas kräftiger als der Satz).
    var gesamtwertStark: Font = Stil.schrift(.sora, .semibold, 32, .largeTitle)
    /// Titel einer Ansicht.
    var titel: Font = Stil.schrift(.sora, .semibold, 28, .title)
    /// Titel und Frage der Begrüßung.
    var begruessung: Font = Stil.schrift(.sora, .semibold, 34, .largeTitle)
    var frage: Font = Stil.schrift(.sora, .semibold, 26, .title2)
    /// Überschrift einer Unterseite oder eines Blatts.
    var kopf: Font = Stil.schrift(.sora, .semibold, 22, .title2)
    /// Überschrift eines Abschnitts.
    var abschnitt: Font = Stil.schrift(.sora, .regular, 19, .headline)
    /// Fließtext.
    var text: Font = Stil.schrift(.figtree, .regular, 16, .body)
    /// Betonter Text in Zeilen.
    var textStark: Font = Stil.schrift(.figtree, .semibold, 16, .body)
    /// Zeilen in Listen und ihr Betrag.
    var reihe: Font = Stil.schrift(.figtree, .regular, 17, .body)
    var reiheStark: Font = Stil.schrift(.figtree, .semibold, 17, .body)
    /// Kleine Zusätze, Stand-Datum, Hinweise.
    var notiz: Font = Stil.schrift(.figtree, .regular, 13, .footnote)
    /// Zahlen in Zeilen (gleich breite Ziffern über .monospacedDigit()).
    var zahl: Font = Stil.schrift(.figtree, .medium, 16, .body)
    /// Zeilen im Rechenweg.
    var zeile: Font = Stil.schrift(.figtree, .regular, 15, .subheadline)
    var zeileStark: Font = Stil.schrift(.figtree, .semibold, 15, .subheadline)
    /// Ziffern des Zählwerks der Freibetrag-Uhr (leicht, groß).
    var zaehlwerk: Font = Stil.schrift(.sora, .light, 30, .title2)
    /// Überschrift über einem Abschnitt (Satzschreibung, keine Versalien).
    var marke: Font = Stil.schrift(.figtree, .semibold, 17, .headline)

    // MARK: Radien

    var radiusKarte: CGFloat = 26
    var radiusKlein: CGFloat = 12
    var radiusZiffer: CGFloat = 8
    var radiusTaste: CGFloat = 28
    var radiusPapier: CGFloat = 2

    // MARK: Linienstärken

    var linieFein: CGFloat = 1
    var linieStark: CGFloat = 2
    /// Strichelung (nur noch für „erwartet“ in den Ausschüttungen).
    var belegStrich: [CGFloat] = [3, 3]
    /// Höhe des Streuungs-Balkens und der Monatsstreifen.
    var balkenHoehe: CGFloat = 14
    var streifenHoehe: CGFloat = 8

    // MARK: Abstände (viel Weißraum)

    var rand: CGFloat = 20
    var abstandAbschnitt: CGFloat = 28
    var abstandZeile: CGFloat = 12

    /// Der Stil, den die App gerade benutzt. Standard ist „Lagune“ (Platz 1). Die zwei nächstbesten Grundstile der
    /// Abstimmung liegen fertig daneben und lassen sich ohne Umbau einschalten (Startargument oder Voreinstellung
    /// `stil.variante` = `weissraum` | `grafit`), damit ein Wechsel nach Rückmeldung des Inhabers schnell geht.
    static let aktuell: Stil = {
        switch UserDefaults.standard.string(forKey: "stil.variante") {
        case "weissraum": return .weissraum
        case "grafit": return .grafit
        default: return Stil()
        }
    }()

    /// Alternative 1 „Weißraum“ (Abstimmung Platz 2): reines Weiß, kühlgraue Karten, Tannengrün als einziger Akzent,
    /// Violett nur für „bitte prüfen“, 20-pt-Rundung, Systemschrift SF Pro statt Sora/Figtree.
    static var weissraum: Stil {
        var s = Stil()
        s.tinte = farbe(0x0F1217, 0xEEF1F4); s.karte = farbe(0xF5F6F8, 0x1A1D22)
        s.akzent = farbe(0x0A6553, 0x5CC7A8); s.akzentHell = farbe(0xE0F0EB, 0x163A31)
        s.pruefen = farbe(0x6236B0, 0xB79BF0); s.zifferFlaeche = farbe(0xECEEF1, 0x22262C)
        s.gedaempft = farbe(0x4A5261, 0xA6AEBB); s.linie = farbe(0xE2E5EA, 0x2A2E35)
        s.taste = s.akzent
        s.radiusKarte = 20; s.radiusTaste = 20
        s.systemSchrift()
        return s
    }

    /// Alternative 2 „Grafit“ (Abstimmung Platz 3): kühles Hellgrau als Grund, weiße Karten, Grafit-Schwarz als Akzent,
    /// Kobaltblau nur für „bitte prüfen“, 14-pt-Rundung, Systemschrift SF Pro.
    static var grafit: Stil {
        var s = Stil()
        s.tinte = farbe(0x111317, 0xF0F1F3); s.grund = farbe(0xF5F6F7, 0x0E0F12); s.karte = farbe(0xFFFFFF, 0x1B1D22)
        s.akzent = farbe(0x17191E, 0xE6E8EC); s.akzentHell = farbe(0xE6E8EC, 0x2A2D33)
        s.pruefen = farbe(0x2A55B8, 0x8DABF2); s.zifferFlaeche = farbe(0xECEEF1, 0x24272D)
        s.gedaempft = farbe(0x4B4F57, 0xA9ADB5); s.linie = farbe(0xE1E3E7, 0x2C2F35)
        s.taste = s.akzent; s.aufTaste = farbe(0xFFFFFF, 0x0E0F12)
        s.radiusKarte = 14; s.radiusTaste = 14
        s.systemSchrift()
        return s
    }

    /// Ersetzt Sora/Figtree durch die Systemschrift in denselben Größen und Schnitten.
    private mutating func systemSchrift() {
        gesamtwert = .system(.largeTitle, weight: .light); gesamtwertStark = .system(.largeTitle, weight: .semibold)
        titel = .system(.title, weight: .semibold); abschnitt = .system(.headline, weight: .regular)
        text = .system(.body); textStark = .system(.body, weight: .semibold); notiz = .system(.footnote)
        zahl = .system(.body, weight: .medium); zaehlwerk = .system(.title2, weight: .light)
        zeile = .system(.subheadline); zeileStark = .system(.subheadline, weight: .semibold); marke = .system(.headline, weight: .semibold)
    }

    /// Farbe mit eigener Fassung für den dunklen Modus.
    static func farbe(_ hell: UInt32, _ dunkel: UInt32) -> Color {
        Color(uiColor: UIColor { eigenschaften in
            let hex = eigenschaften.userInterfaceStyle == .dark ? dunkel : hell
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    // MARK: Schriften Sora und Figtree (SIL Open Font License, Resources/Fonts/OFL-*.txt)

    enum Familie: String { case sora = "Sora", figtree = "Figtree" }

    enum Schnitt: String {
        case light = "Light", regular = "Regular", medium = "Medium", semibold = "SemiBold"
    }

    /// Schrift in festem Schnitt, wächst mit der Textgröße des iPhones. Fehlt die Datei, nimmt iOS die Systemschrift.
    static func schrift(_ familie: Familie, _ schnitt: Schnitt, _ groesse: CGFloat, _ bezug: Font.TextStyle) -> Font {
        _ = registriereSchriften
        return .custom("\(familie.rawValue)-\(schnitt.rawValue)", size: groesse, relativeTo: bezug)
    }

    /// UIKit-Fassung (für die Navigationsleiste).
    static func uiSchrift(_ familie: Familie, _ schnitt: Schnitt, _ groesse: CGFloat) -> UIFont {
        _ = registriereSchriften
        return UIFont(name: "\(familie.rawValue)-\(schnitt.rawValue)", size: groesse) ?? .systemFont(ofSize: groesse)
    }

    /// Dieselbe Schrift mit gleich breiten Ziffern, wie `.monospacedDigit()` in SwiftUI.
    static func gleicheZiffern(_ schrift: UIFont) -> UIFont {
        let merkmal: [UIFontDescriptor.FeatureKey: Int] = [.type: kNumberSpacingType, .selector: kMonospacedNumbersSelector]
        return UIFont(descriptor: schrift.fontDescriptor.addingAttributes([.featureSettings: [merkmal]]), size: schrift.pointSize)
    }

    /// Meldet die mitgelieferten Schriftdateien einmal bei iOS an (unabhängig vom Ordner im Bundle).
    static let registriereSchriften: Void = {
        let dateien = Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        let unterordner = Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: "Fonts") ?? []
        for url in dateien + unterordner {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }()

    /// Navigationsleiste: großer Titel in Sora, kleiner Titel in Figtree halbfett.
    static func richteLeisteEin() {
        let leiste = UINavigationBar.appearance()
        leiste.largeTitleTextAttributes = [.font: uiSchrift(.sora, .regular, 30)]
        leiste.titleTextAttributes = [.font: uiSchrift(.figtree, .semibold, 17)]
    }
}

/// Kurzform für alle Ansichten.
let stil = Stil.aktuell

extension View {
    /// Karte im Stil der App: kühlgraue Fläche, große Rundung, kein Rahmen.
    func depotKarte(innen: CGFloat = 18) -> some View {
        self.padding(innen)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(stil.karte, in: RoundedRectangle(cornerRadius: stil.radiusKarte, style: .continuous))
    }

    /// Schwebende Karte: weiße Fläche mit zartem Schatten (Hauptkarte auf dem Start).
    func schwebeKarte(innen: CGFloat = 18) -> some View {
        self.padding(innen)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(stil.grund, in: RoundedRectangle(cornerRadius: stil.radiusKarte, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: stil.radiusKarte, style: .continuous).stroke(stil.linie, lineWidth: 0.5))
            .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 6)
    }

    /// Weißer Hintergrund über die ganze Fläche.
    func grundFlaeche() -> some View {
        background(stil.grund.ignoresSafeArea())
    }
}

/// Überschrift über einem Abschnitt, z. B. „Freibetrag 2026“ (Satzschreibung, keine Versal-Etiketten).
struct Marke: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(stil.marke)
            .foregroundStyle(stil.tinte)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Titel einer Hauptseite, auf allen Reitern gleich hoch direkt unter der Statusleiste.
struct SeitenKopf<Zusatz: View>: View {
    let titel: String
    /// Die große Zahl der Seite, klein neben dem Titel, sobald sie weggerollt ist.
    let summe: String?
    let zusatz: Zusatz

    init(_ titel: String, summe: String? = nil, @ViewBuilder zusatz: () -> Zusatz) {
        self.titel = titel
        self.summe = summe
        self.zusatz = zusatz()
    }

    var body: some View {
        // Passt die Zahl nicht daneben (große Schrift, lange Beträge), bleibt nur der Titel.
        ViewThatFits(in: .horizontal) {
            if let summe { reihe(summe) }
            reihe(nil)
        }
        .frame(minHeight: 44)
        .padding(.horizontal, stil.rand)
    }

    private func reihe(_ summe: String?) -> some View {
        HStack(alignment: .center) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Titel(titel)
                if let summe {
                    Text(summe).font(stil.zeileStark).monospacedDigit().foregroundStyle(stil.gedaempft).lineLimit(1).fixedSize()
                        .nebenbei()
                        .accessibilityHidden(true)
                        .transition(.opacity)
                }
            }
            // Sonst bekäme der Titel nur seinen Anteil und bräche um, obwohl Platz ist.
            .layoutPriority(summe == nil ? 0 : 1)
            Spacer(minLength: 8)
            zusatz
        }
    }
}

/// Eine der vier Hauptseiten: Der Titel steht fest, der Inhalt rollt unter einer feinen Linie weg. Nichts liegt über dem Inhalt.
struct HauptSeite<Zusatz: View, Inhalt: View>: View {
    let titel: String
    let summe: String?
    let zusatz: Zusatz
    let inhalt: Inhalt
    @State private var gerollt = false

    init(_ titel: String, summe: String? = nil, @ViewBuilder zusatz: () -> Zusatz, @ViewBuilder inhalt: () -> Inhalt) {
        self.titel = titel
        self.summe = summe
        self.zusatz = zusatz()
        self.inhalt = inhalt()
    }

    var body: some View {
        VStack(spacing: 0) {
            SeitenKopf(titel, summe: summe) { zusatz }
            ScrollView {
                inhalt.merktRollen($gerollt).kantenraum()
            }
            .coordinateSpace(name: Rollraum.name)
            .fotoUnten()
            .fuelltBisKante()
            .overlay(alignment: .top) { if gerollt { Linie().allowsHitTesting(false) } }
        }
    }
}

extension HauptSeite where Zusatz == EmptyView {
    init(_ titel: String, @ViewBuilder inhalt: () -> Inhalt) { self.init(titel, zusatz: { EmptyView() }, inhalt: inhalt) }
}

/// Eine rollende Seite unter Leiste oder Statuszeile. Sobald sie rollt, liegt oben eine deckende Fläche mit Haarlinie: Kein Text läuft hinter
/// Uhrzeit, Akku oder dem Schließen-Knopf durch, in keiner Schriftgröße.
struct RollSeite<Inhalt: View>: View {
    let inhalt: Inhalt
    /// So weit reicht die Fläche unter die Statuszeile, wo der Schließen-Knopf auf der Seite selbst liegt.
    var bis: CGFloat
    @State private var gerollt = false

    init(bis: CGFloat = 0, @ViewBuilder inhalt: () -> Inhalt) {
        self.bis = bis
        self.inhalt = inhalt()
    }

    var body: some View {
        ScrollView { inhalt.merktRollen($gerollt) }
            .coordinateSpace(name: Rollraum.name)
            .fotoUnten()
            .deckenderKopf(gerollt, bis: bis)
    }
}

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Eine `RollSeite`, die im ersten Ausschnitt nur ganze Blöcke zeigt. Der Fuß steht darunter, nicht darüber.
struct BlockSeite<Inhalt: View>: View {
    @ViewBuilder var inhalt: Inhalt

    var body: some View {
        GeometryReader { geo in
            RollSeite {
                WholeBlocks(viewport: geo.size.height) { inhalt }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}

extension View {
    /// Am rollenden Inhalt: Steht seine Oberkante nicht mehr da, wo sie anfing, ist die Seite gerollt.
    func merktRollen(_ gerollt: Binding<Bool>) -> some View {
        background {
            GeometryReader { geo in
                Color.clear.onChange(of: Rollraum.gerollt(geo.frame(in: .named(Rollraum.name)).minY), initial: true) { _, neu in gerollt.wrappedValue = neu }
            }
        }
    }

    /// Die deckende Fläche von der Oberkante des Bildschirms bis unter den Kopf.
    func deckenderKopf(_ gerollt: Bool, bis: CGFloat = 0) -> some View {
        toolbarBackground(stil.grund, for: .navigationBar).overlay(alignment: .top) {
            if gerollt {
                VStack(spacing: 0) {
                    Color.clear.frame(height: bis)
                    Rectangle().fill(stil.linie).frame(height: 0.5)
                }
                .frame(maxWidth: .infinity)
                .background(stil.grund.ignoresSafeArea(edges: .top))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
    }
}

/// Der rollende Bereich einer Hauptseite.
enum Rollraum {
    static let name = "hauptseite"

    static func gerollt(_ oben: CGFloat) -> Bool { oben < -1 }

    /// Die große Zahl rollt wie der übrige Inhalt unter den Titel. Erst wenn ihre Unterkante `unten` dort angekommen ist, nennt der Titel sie klein:
    /// Sie steht nie zweimal da, und nie bleibt ein Loch, wo sie war.
    static func verschwunden(_ unten: CGFloat) -> Bool { unten <= 0 }
}

/// Überschrift in Sora halbfett. Bricht sie um, sind beide Zeilen etwa gleich lang: nie ein einzelnes Wort in der letzten.
struct Titel: View {
    /// `gross` und `frage` nur auf der Begrüßung.
    enum Rang { case seite, abschnitt, gross, frage }

    let text: String
    let rang: Rang

    init(_ text: String, rang: Rang = .seite) {
        self.text = text
        self.rang = rang
    }

    var body: some View {
        Ausgleich {
            Text(text)
                .font(schrift)
                .tracking(rang == .seite || rang == .gross ? -0.28 : 0)
                .lineSpacing(0)
                .foregroundStyle(stil.tinte)
        }
        .nebenbei()
        .accessibilityAddTraits(.isHeader)
    }

    private var schrift: Font {
        switch rang {
        case .seite: return stil.titel
        case .abschnitt: return stil.kopf
        case .gross: return stil.begruessung
        case .frage: return stil.frage
        }
    }
}

/// Setzt einen umbrechenden Text so schmal, wie die Zahl der Zeilen gleich bleibt.
struct Ausgleich: Layout {
    /// Kleinste Breite, bei der `hoehe` nicht über die der vollen Breite wächst. Rein, damit sie sich prüfen lässt.
    static func schmalste(voll: CGFloat, hoehe: (CGFloat) -> CGFloat) -> CGFloat {
        let ziel = hoehe(voll) + 0.5
        var unten = voll / 2, oben = voll
        if hoehe(unten) <= ziel { return unten }
        for _ in 0..<9 {
            let mitte = (unten + oben) / 2
            if hoehe(mitte) <= ziel { oben = mitte } else { unten = mitte }
        }
        return oben.rounded(.up)
    }

    private func breite(_ text: LayoutSubview, _ angebot: CGFloat?) -> CGFloat? {
        guard let angebot, angebot.isFinite, angebot > 0 else { return nil }
        let eine = text.sizeThatFits(.unspecified)
        if eine.width <= angebot { return nil }
        return min(angebot, Self.schmalste(voll: angebot) { text.sizeThatFits(ProposedViewSize(width: $0, height: nil)).height })
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let text = subviews.first else { return .zero }
        guard let b = breite(text, proposal.width) else { return text.sizeThatFits(.unspecified) }
        return text.sizeThatFits(ProposedViewSize(width: b, height: nil))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let text = subviews.first else { return }
        let b = breite(text, proposal.width)
        text.place(at: bounds.origin, anchor: .topLeading, proposal: b.map { ProposedViewSize(width: $0, height: nil) } ?? .unspecified)
    }

    /// Die Grundlinie des Texts bleibt die Grundlinie der Überschrift („Stimmt das so?   Dokument 2 von 3“).
    func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGFloat? {
        guard let text = subviews.first, guide == .firstTextBaseline || guide == .lastTextBaseline else { return nil }
        let b = breite(text, proposal.width)
        return bounds.minY + text.dimensions(in: b.map { ProposedViewSize(width: $0, height: nil) } ?? .unspecified)[guide]
    }
}

/// Runder Knopf oben links, wo es keine Leiste gibt (Bezahlseite, Fragebogen); sonst setzt iOS ihn selbst.
struct Rundknopf: View {
    let symbol: String
    let ansage: String
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(stil.tinte)
                .frame(width: 44, height: 44)
                .rundglas()
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(ansage)
    }
}

/// Schließen in der Leiste eines Vollbilds oder Blatts: ein Kreuz statt des Worts.
struct SchliessenKnopf: View {
    var ansage = T("common.close")
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) { Image(systemName: "xmark").font(.system(size: 15, weight: .medium)).foregroundStyle(stil.tinte) }
            .tint(stil.tinte)
            .accessibilityLabel(ansage)
    }
}

/// Haupttaste im Stil der App (eine je Bildschirm): flache Pille im Akzent.
struct HauptTaste: ButtonStyle {
    /// Bei größter Schrift 60 statt 84 hoch, für ein kurzes Wort in einer Zeile.
    var knapp = false

    func makeBody(configuration: Configuration) -> some View { Flaeche(label: configuration.label, gedrueckt: configuration.isPressed, knapp: knapp) }

    private struct Flaeche: View {
        let label: ButtonStyleConfiguration.Label
        let gedrueckt: Bool
        let knapp: Bool
        @Environment(\.isEnabled) private var aktiv
        @Environment(\.dynamicTypeSize) private var schriftgroesse

        var body: some View {
            label
                .font(stil.reiheStark)
                .foregroundStyle(aktiv ? stil.aufTaste : stil.gedaempft)
                .multilineTextAlignment(.center)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.vertical, 8)
                .padding(.horizontal, stil.rand)
                .frame(maxWidth: .infinity, minHeight: !schriftgroesse.isAccessibilitySize ? 56 : knapp ? 60 : 84)
                .background(aktiv ? stil.taste : stil.linie, in: Capsule())
                .opacity(gedrueckt ? 0.8 : 1)
        }
    }
}

/// Zweite Taste: zarte graue Fläche, kein Rahmen.
struct NebenTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(stil.textStark)
            .foregroundStyle(stil.tinte)
            .multilineTextAlignment(.center)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, stil.rand)
            .background(stil.karte, in: RoundedRectangle(cornerRadius: stil.radiusTaste, style: .continuous))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Ein Strich mit dem Textmarker: ohne Rand, beide Enden 8° schräg.
struct Markerstrich: Shape {
    static let neigung = CGFloat(tan(8 * Double.pi / 180))

    func path(in rect: CGRect) -> Path {
        let s = min(rect.height * Self.neigung, rect.width / 2, 5)
        var p = Path()
        p.addLines([CGPoint(x: rect.minX + s, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                    CGPoint(x: rect.maxX - s, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY)])
        p.closeSubpath()
        return p
    }
}

/// Lage des Markers hinter einer einzeiligen Zahl in Sora (Zeile 1,26 der Schriftgröße, Ziffern 0,73, unter der Grundlinie 0,29):
/// 45 % der Ziffern hoch, Unterkante 1 unter der Grundlinie, je Seite 6 länger als der Text.
enum Markerlage {
    static let ueberstand: CGFloat = 6
    /// Zeilen in kleiner Schrift sind ganz hinterlegt: je Seite 6, oben und unten 3 mehr als der Text, also 24 hoch.
    static let zeile = CGSize(width: 6, height: 3)
    static let hoehe: CGFloat = 24

    /// Marker hinter einer Zeile: einzeilig immer 24 hoch, bricht sie um, so hoch wie ihr Text und 6 mehr.
    static func strich(_ r: CGRect) -> CGRect {
        let hoehe = r.height < Self.hoehe ? Self.hoehe : r.height + 2 * zeile.height
        return CGRect(x: r.minX - zeile.width, y: r.midY - hoehe / 2, width: r.width + 2 * zeile.width, height: hoehe)
    }

    static func rahmen(zeile hoehe: CGFloat, breite: CGFloat) -> CGRect {
        let schrift = hoehe / 1.26, dicke = schrift * 0.73 * 0.45, unten = hoehe - schrift * 0.29 + 1
        return CGRect(x: -ueberstand, y: unten - dicke, width: breite + 2 * ueberstand, height: dicke)
    }
}

extension View {
    /// Der Marker hinter einer großen Zahl. Nur auf Zahlen, die beim Antippen ihre Rechnung zeigen, höchstens einer je Ansicht.
    /// Mit `quelle` wächst der Beleg genau aus diesem Strich (iOS 18) und iOS nimmt ihn hier so lange weg; sonst blendet er aus.
    /// `zug`: wie weit der Strich gezogen ist (0 bis 1).
    func markerStreifen(da: Bool = true, zug: CGFloat = 1, quelle: String? = nil, in raum: Namespace.ID? = nil) -> some View {
        background {
            GeometryReader { geo in
                let r = Markerlage.rahmen(zeile: geo.size.height, breite: geo.size.width)
                Markerstrich().fill(stil.markeFlaeche)
                    .markenQuelle(quelle, in: raum)
                    .frame(width: r.width, height: r.height)
                    .scaleEffect(x: max(0.001, zug), anchor: .leading)
                    .offset(x: r.minX, y: r.minY)
            }
            .opacity(da ? 1 : 0)
            .animation(.easeOut(duration: 0.2), value: da)
            .accessibilityHidden(true)
        }
    }

    /// Die große Zahl einer Hauptseite; `weg` sagt dem Kopf, dass sie ganz unter ihm verschwunden ist und er sie nennen soll.
    func rollZahl(weg: Binding<Bool>) -> some View {
        background {
            GeometryReader { geo in
                Color.clear.onChange(of: Rollraum.verschwunden(geo.frame(in: .named(Rollraum.name)).maxY), initial: true) { _, neu in
                    withAnimation(.easeOut(duration: 0.15)) { weg.wrappedValue = neu }
                }
            }
        }
    }

    /// Papier: Fläche mit feinem Rand, Ecke 2, kein Schatten.
    func papier(imBlatt: Bool = false) -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .background(imBlatt ? stil.blattPapier : stil.papier, in: RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous)
                .strokeBorder(imBlatt ? stil.blattRand : stil.papierRand, lineWidth: 1))
    }

    /// Text wächst bis höchstens 36 pt, damit auch bei größter Schrift ganze Zeilen aufs iPhone passen.
    func textGrenze() -> some View { lineSpacing(2).dynamicTypeSize(...DynamicTypeSize.accessibility2) }

    /// Fester Fuß einer Seite: feine Linie, 12 Abstand, Inhalt; unten der Rand von iOS, auf Geräten ohne diesen Rand 12.
    /// `weich`: Der Inhalt läuft darüber aus, statt an einer Linie halbiert zu werden.
    func seitenFuss(linie: Bool = true, weich: Bool = false) -> some View {
        frame(maxWidth: .infinity)
            .padding(.horizontal, stil.rand)
            .padding(.top, 12)
            .padding(.bottom, Geraet.klein ? 12 : 0)
            // Wie auf der Bezahlseite: Der Fuß wächst nur so weit, dass über ihm Platz zum Lesen bleibt.
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .background(stil.grund.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { if linie, !weich { Linie() } }
            .overlay(alignment: .top) {
                if weich {
                    LinearGradient(colors: [stil.grund.opacity(0), stil.grund], startPoint: .top, endPoint: .bottom)
                        .frame(height: 24).offset(y: -24).allowsHitTesting(false).accessibilityHidden(true)
                }
            }
    }

    /// Glaskreis ab iOS 26, davor ein Kreis in der Grundfarbe mit weichem Schatten.
    @ViewBuilder func rundglas() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            glassEffect(.regular.interactive(), in: .circle)
        } else {
            rundflaeche()
        }
        #else
        rundflaeche()
        #endif
    }

    private func rundflaeche() -> some View {
        background { Circle().fill(stil.grund).shadow(color: .black.opacity(0.1), radius: 16, x: 0, y: 4) }
    }

    /// Nebenangaben (Stand, Datum, Zusatz) wachsen bis höchstens 28 pt.
    func nebenbei() -> some View { dynamicTypeSize(...DynamicTypeSize.accessibility1) }
}

/// Die Blätter unter dem obersten: je Blatt nur der sichtbare Streifen (Seiten und Unterkante), 5 hoch, seitlich versetzt.
struct Blattkanten: View {
    /// Belege insgesamt, das oberste Blatt mitgezählt.
    let belege: Int

    static let streifen: CGFloat = 5
    static let versatz: [CGFloat] = [0, 2, -2]

    /// 1 Beleg: nichts darunter, 2: ein Blatt, 3: zwei, ab 4: drei.
    static func blaetter(_ belege: Int) -> Int { min(3, max(0, belege - 1)) }

    var body: some View {
        let anzahl = Self.blaetter(belege)
        Canvas { bild, groesse in
            let breite = groesse.width - 6
            for i in 0..<anzahl {
                // Linienmitte auf halben Punkten: Der Strich deckt ganze Bildpunkte.
                let links = 3 + Self.versatz[i], oben = CGFloat(i) * Self.streifen, unten = oben + Self.streifen - 0.5
                let rechts = links + breite
                bild.fill(Path(CGRect(x: links, y: oben, width: breite, height: Self.streifen)), with: .color(stil.papier))
                var kante = Path()
                kante.move(to: CGPoint(x: links + 0.5, y: oben))
                kante.addLine(to: CGPoint(x: links + 0.5, y: unten - 1.5))
                kante.addQuadCurve(to: CGPoint(x: links + 2, y: unten), control: CGPoint(x: links + 0.5, y: unten))
                kante.addLine(to: CGPoint(x: rechts - 2, y: unten))
                kante.addQuadCurve(to: CGPoint(x: rechts - 0.5, y: unten - 1.5), control: CGPoint(x: rechts - 0.5, y: unten))
                kante.addLine(to: CGPoint(x: rechts - 0.5, y: oben))
                bild.stroke(kante, with: .color(stil.papierRand), lineWidth: 1)
            }
        }
        .frame(height: CGFloat(anzahl) * Self.streifen)
        .padding(.horizontal, -3)
        .accessibilityHidden(true)
    }
}

/// Pfeil am Ende einer Zeile: 6 breit und 10 hoch, die Spitze liegt genau am rechten Rand. `nach`: rechts, unten oder oben.
struct Pfeil: View {
    enum Richtung { case rechts, unten, oben }

    var nach: Richtung = .rechts
    var farbe: Color = stil.pfeil
    @ScaledMetric(relativeTo: .body) private var mass: CGFloat = 12

    var body: some View {
        Winkel(nach: nach)
            .stroke(farbe, style: StrokeStyle(lineWidth: 1.6 * mass / 12, lineCap: .round, lineJoin: .round))
            .frame(width: mass, height: mass)
            .accessibilityHidden(true)
    }
}

/// Der Winkel des Pfeils im Feld 12 x 12, samt Strich rechtsbündig.
struct Winkel: Shape {
    let nach: Pfeil.Richtung

    func path(in r: CGRect) -> Path {
        let s = r.width / 12
        let punkte: [(CGFloat, CGFloat)]
        switch nach {
        case .rechts: punkte = [(6.8, 1.8), (11.2, 6), (6.8, 10.2)]
        case .unten: punkte = [(2.8, 3.8), (7, 8.2), (11.2, 3.8)]
        case .oben: punkte = [(2.8, 8.2), (7, 3.8), (11.2, 8.2)]
        }
        var p = Path()
        p.addLines(punkte.map { CGPoint(x: r.minX + $0.0 * s, y: r.minY + $0.1 * s) })
        return p
    }
}

struct Linie: View {
    var farbe: Color = stil.linie
    var body: some View { Rectangle().fill(farbe).frame(height: stil.linieFein) }
}

/// Eine Zeile der Belegliste: genau eine Linie darüber, links Name und Zusatz, rechts der Betrag und der Pfeil zum Beleg.
struct BelegListenZeile: View {
    let titel: String
    let zusatz: String
    let betrag: String?
    /// Geld, das hereinkam, steht im Akzent.
    var eingang = false

    var body: some View {
        VStack(spacing: 0) {
            Linie(farbe: stil.papierRand)
            HStack(spacing: 8) {
                FlexZeile(ausrichtung: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(titel.festeStriche).font(stil.reihe).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                        Text(zusatz).font(stil.notiz).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true).nebenbei()
                    }
                    FlexLuecke()
                    if let betrag { Text(betrag).font(stil.reiheStark).foregroundStyle(eingang ? stil.akzent : stil.tinte).fixedSize() }
                }
                Pfeil()
            }
            .monospacedDigit()
            .multilineTextAlignment(.leading)
            .padding(.vertical, 5)
            .frame(minHeight: 52)
        }
        .contentShape(Rectangle())
    }
}

/// Zeile, deren Teile bei sehr großer Schrift untereinander stehen statt sich zu quetschen.
struct FlexZeile<Inhalt: View>: View {
    var ausrichtung: VerticalAlignment = .firstTextBaseline
    var abstand: CGFloat = 12
    /// Bezeichnung und Wert gehören eng zusammen: bei sehr großer Schrift nebeneinander, solange beide in eine Zeile passen.
    var knapp = false
    @ViewBuilder let inhalt: () -> Inhalt
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        let gross = schriftgroesse.isAccessibilitySize
        let anordnung = !gross ? AnyLayout(HStackLayout(alignment: ausrichtung, spacing: abstand))
            : knapp ? AnyLayout(PaarLayout()) : AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
        anordnung(inhalt).frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Bezeichnung links, Wert rechts, wenn beide ungekürzt in eine Zeile passen, sonst der Wert dicht darunter. Eine eigene Anordnung statt zweier
/// Fassungen, damit ein Textfeld beim Tippen dasselbe bleibt und die Tastatur offen.
struct PaarLayout: Layout {
    static let luft: CGFloat = 16, darunter: CGFloat = 2

    static func passt(_ breiten: [CGFloat], in breite: CGFloat) -> Bool {
        breiten.count == 2 && breiten[0] + luft + breiten[1] <= breite
    }

    private func nebeneinander(_ teile: Subviews, _ breite: CGFloat) -> Bool {
        Self.passt(teile.map { $0.sizeThatFits(.unspecified).width }, in: breite)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal = subviews.map { $0.sizeThatFits(.unspecified) }
        let breite = proposal.width ?? ideal.reduce(Self.luft) { $0 + $1.width }
        if nebeneinander(subviews, breite) {
            let grund = subviews.map { $0.dimensions(in: .unspecified)[.firstTextBaseline] }.max() ?? 0
            let unten = subviews.map { teil in
                let d = teil.dimensions(in: .unspecified)
                return d.height - d[.firstTextBaseline]
            }.max() ?? 0
            return CGSize(width: breite, height: grund + unten)
        }
        let hoehen = subviews.map { $0.sizeThatFits(ProposedViewSize(width: breite, height: nil)).height }
        return CGSize(width: breite, height: hoehen.reduce(0, +) + Self.darunter * CGFloat(max(0, hoehen.count - 1)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        if nebeneinander(subviews, bounds.width) {
            let grund = subviews.map { $0.dimensions(in: .unspecified)[.firstTextBaseline] }.max() ?? 0
            for (i, teil) in subviews.enumerated() {
                let d = teil.dimensions(in: .unspecified)
                teil.place(at: CGPoint(x: i == 0 ? bounds.minX : bounds.maxX - d.width, y: bounds.minY + grund - d[.firstTextBaseline]), proposal: .unspecified)
            }
            return
        }
        var y = bounds.minY
        for teil in subviews {
            let vorschlag = ProposedViewSize(width: bounds.width, height: nil)
            teil.place(at: CGPoint(x: bounds.minX, y: y), proposal: vorschlag)
            y += teil.sizeThatFits(vorschlag).height + Self.darunter
        }
    }
}

/// Dehnt sich nur nebeneinander aus, untereinander verschwindet es.
struct FlexLuecke: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        if !schriftgroesse.isAccessibilitySize { Spacer(minLength: 8) }
    }
}
