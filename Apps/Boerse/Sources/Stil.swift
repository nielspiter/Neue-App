import SwiftUI
import UIKit
import CoreText

/// Der ganze Grundstil von Belego an einer Stelle: Farben, Schriften, Radien, Linienstärken und Abstände.
/// Ein späterer Wechsel des Grundstils ändert nur diese Datei.
///
/// Grundstil „Lagune“ (SOLL §12, leicht und modern; blinde Abstimmung entwuerfe/abstimmung.md):
/// reines Weiß #FFFFFF, Karten zart wassergrün #F1F7F8 ohne Rahmen, Tinte #0C1A1E, ein Akzent Petrol #005C6F
/// (nicht für Gewinne), Magenta #9C2C63 nur für „bitte prüfen“. Zahlen und Titel in Sora (Strichstärke 300),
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
    var pruefen: Color = Stil.farbe(0x9C2C63, 0xF08DBC)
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
    /// Farben der Abschnitte im Streuungs-Balken (kühl, gut unterscheidbar, Reihenfolge fest).
    var streuung: [Color] = [
        // Nachbarn wechseln zwischen dunkel und hell, damit jede Grenze auf Armlänge zu sehen ist.
        Stil.farbe(0x005C6F, 0x5CC3D6),
        Stil.farbe(0x8FC1CC, 0x2F6B77),
        Stil.farbe(0x3F6EA6, 0x8FB4EA),
        Stil.farbe(0xA9B4C6, 0x55627A),
        Stil.farbe(0x2E8A9C, 0x3FA3B5),
        Stil.farbe(0xCDD3DC, 0x454C58)
    ]

    /// Das Depot als ein Band: fünf klar unterscheidbare kühle Töne, größte Position zuerst, keiner heller als #8DBECB.
    var band: [Color] = [
        Stil.farbe(0x00596B, 0x5CC3D6),
        Stil.farbe(0x2E8A9C, 0x3A93A6),
        Stil.farbe(0x8DBECB, 0xB9D3DC),
        Stil.farbe(0x3C6E9F, 0x7FA9DE),
        Stil.farbe(0x7A8FA6, 0x8894A8)
    ]

    /// Der Textmarker, das Markenzeichen von Belego: ein Strich hinter einer belegten Zahl, nie ein Kasten.
    var markeFlaeche: Color = Stil.farbe(0xCFEAF2, 0x164A57)
    /// Leeres Formular: Wörter ohne Werte, nur Zier.
    var leerWort: Color = Stil.farbe(0x7C8994, 0x7E9096)
    /// Kante des gezeigten Belegs.
    var papierRand: Color = Stil.farbe(0xC9D8DB, 0x35484D)

    // MARK: Schriften (Sora für Zahlen/Titel, Figtree für Text; Rangordnung: Gesamtwert groß und leicht, Titel, Abschnitt, Text, Notiz)

    /// Gesamtwert des Depots (die eine große, leichte Zahl).
    var gesamtwert: Font = Stil.schrift(.sora, .light, 32, .largeTitle)
    /// Depotwert auf dem Start: die größte Zahl der App.
    var depotwert: Font = Stil.schrift(.sora, .light, 44, .largeTitle)
    /// Betrag im Kopfsatz (etwas kräftiger als der Satz).
    var gesamtwertStark: Font = Stil.schrift(.sora, .semibold, 32, .largeTitle)
    /// Titel einer Ansicht.
    var titel: Font = Stil.schrift(.sora, .semibold, 24, .title)
    /// Überschrift eines Abschnitts.
    var abschnitt: Font = Stil.schrift(.sora, .regular, 19, .headline)
    /// Fließtext.
    var text: Font = Stil.schrift(.figtree, .regular, 16, .body)
    /// Betonter Text in Zeilen.
    var textStark: Font = Stil.schrift(.figtree, .semibold, 16, .body)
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
    var radiusTaste: CGFloat = 25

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
        s.taste = s.akzent; s.streuung = [farbe(0x0A6553, 0x5CC7A8), farbe(0x3F8F7C, 0x3FA88C), farbe(0x8DBFB2, 0x4F8C7E),
                                          farbe(0x4A5A8C, 0x8B9BD0), farbe(0x9AA3AF, 0x6E7682), farbe(0xD0D5DC, 0x474C55)]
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
        s.streuung = [farbe(0x17191E, 0xE6E8EC), farbe(0x4B4F57, 0xA9ADB5), farbe(0x8A8F98, 0x7A7F88),
                      farbe(0x2A55B8, 0x8DABF2), farbe(0xB4B8BF, 0x555960), farbe(0xD9DBDF, 0x3A3D43)]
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

    /// Meldet die mitgelieferten Schriftdateien einmal bei iOS an (unabhängig vom Ordner im Bundle).
    static let registriereSchriften: Void = {
        let dateien = Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? []
        let unterordner = Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: "Fonts") ?? []
        for url in dateien + unterordner {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }()

    /// Navigationsleiste in Sora: großer Titel normal, kleiner Titel halbfett.
    static func richteLeisteEin() {
        let leiste = UINavigationBar.appearance()
        leiste.largeTitleTextAttributes = [.font: uiSchrift(.sora, .regular, 30)]
        leiste.titleTextAttributes = [.font: uiSchrift(.sora, .semibold, 17)]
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

/// Titel einer Hauptseite, auf allen Reitern gleich hoch: 16 pt unter der Statusleiste (Design-Abnahme D5).
struct SeitenKopf<Zusatz: View>: View {
    let titel: String
    let zusatz: Zusatz

    init(_ titel: String, @ViewBuilder zusatz: () -> Zusatz) {
        self.titel = titel
        self.zusatz = zusatz()
    }

    var body: some View {
        HStack(alignment: .center) {
            Text(titel)
                .font(stil.titel)
                .foregroundStyle(stil.tinte)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            zusatz
        }
        .frame(minHeight: 44)
        .padding(.top, 8)
        .padding(.horizontal, stil.rand)
    }
}

extension SeitenKopf where Zusatz == EmptyView {
    init(_ titel: String) { self.init(titel) { EmptyView() } }
}

/// Kleine Hinweis-Pille, z. B. „Stand 30.11.2026 · Depotauszug“.
struct StandPille: View {
    let text: String
    var symbol = "doc.text"

    var body: some View {
        Label(text, systemImage: symbol)
            .font(stil.notiz)
            .foregroundStyle(stil.gedaempft)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(stil.karte, in: Capsule())
    }
}

/// Haupttaste im Stil der App (eine je Bildschirm): flache Pille im Akzent.
struct HauptTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(stil.textStark)
            .foregroundStyle(stil.aufTaste)
            .multilineTextAlignment(.center)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, stil.rand)
            .background(stil.taste, in: RoundedRectangle(cornerRadius: stil.radiusTaste, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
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

/// Ein Strich mit dem Textmarker: ohne Rand, linke und rechte Kante leicht schräg.
struct Markerstrich: Shape {
    static let schraege: CGFloat = 3

    func path(in rect: CGRect) -> Path {
        let s = min(Self.schraege, rect.width / 2)
        var p = Path()
        p.addLines([CGPoint(x: rect.minX + s, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                    CGPoint(x: rect.maxX - s, y: rect.maxY), CGPoint(x: rect.minX, y: rect.maxY)])
        p.closeSubpath()
        return p
    }
}

extension View {
    /// Der Marker hinter einer großen Zahl: untere 60 % der Zeile, 6 pt über den Text hinaus. Höchstens einer je Bildschirm.
    /// Mit `quelle` wächst der Beleg genau aus diesem Strich (iOS 18) und iOS nimmt ihn hier so lange weg; sonst blendet er aus.
    func markerStreifen(da: Bool = true, quelle: String? = nil, in raum: Namespace.ID? = nil) -> some View {
        background {
            GeometryReader { geo in
                Markerstrich().fill(stil.markeFlaeche)
                    .markenQuelle(quelle, in: raum)
                    .frame(height: geo.size.height * 0.6)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .offset(y: -geo.size.height * 0.06)
            }
            .padding(.horizontal, -6)
            .opacity(da ? 1 : 0)
            .animation(.easeOut(duration: 0.2), value: da)
            .accessibilityHidden(true)
        }
    }

    /// Papier eines Belegs: weiße Fläche mit feiner Kante, fast ohne Rundung.
    func papier() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 4, style: .continuous).fill(stil.grund)
                    .shadow(color: .black.opacity(0.07), radius: 9, x: 0, y: 5)
            }
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1))
    }
}

/// Zeile, deren Teile bei sehr großer Schrift untereinander stehen statt sich zu quetschen.
struct FlexZeile<Inhalt: View>: View {
    var ausrichtung: VerticalAlignment = .firstTextBaseline
    var abstand: CGFloat = 12
    @ViewBuilder let inhalt: () -> Inhalt
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        let anordnung = schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                           : AnyLayout(HStackLayout(alignment: ausrichtung, spacing: abstand))
        anordnung(inhalt).frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Dehnt sich nur nebeneinander aus, untereinander verschwindet es.
struct FlexLuecke: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        if !schriftgroesse.isAccessibilitySize { Spacer(minLength: 8) }
    }
}
