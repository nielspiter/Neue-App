import SwiftUI
import PhotoCore

/// Farben von Menüwahl. Gelb liegt nur in den Linien des Tischtuchs, Schrift und Knöpfe sind Schwarz (dunkel: Weiß).
enum Farbe {
    static let grund = dynamisch(0xFFFFFF, 0x0B0B0F)
    static let tinte = dynamisch(0x14151A, 0xF4F5F7)
    static let aufTinte = dynamisch(0xFFFFFF, 0x0B0B0F)
    static let neben = dynamisch(0x626875, 0xA3A8B4)
    /// Eine Stufe kräftiger als `neben`: Angaben auf „Am Tisch“ (neue Gestaltung).
    static let angabe = dynamisch(0x4A4F5B, 0xC4C8D1)
    static let linie = dynamisch(0xE6E8EC, 0x2A2B32)
    /// Grundton des Tischtuchs ohne Linien.
    static let tuch = dynamisch(0xF4F5F8, 0x1F2026)
    static let ring = dynamisch(0x8A909C, 0x7C818D)
    static let flaeche = dynamisch(0xF4F5F8, 0x1D1E24)
    /// Eingeschalteter Schalter: Der weiße Knopf darauf muss auch im Dunkeln zu sehen sein.
    static let schalter = dynamisch(0x14151A, 0x7C818D)
    /// Schrift auf den Karten; sie sind auf jeder Seite weiß, auch im Dunkeln.
    static let schwarz = Color(hex: 0x14151A)
    static let grauAufWeiss = Color(hex: 0x626875)
    /// Kleine graue Schrift auf der gelesenen Karte: dunkler, Kontrast über 8 zu 1.
    static let kartengrau = Color(hex: 0x4A4F5B)
    static let schatten = Color(hex: 0x14161E)

    static func dynamisch(_ hell: UInt32, _ dunkel: UInt32) -> Color {
        let light = UIColor(Color(hex: hell)), dark = UIColor(Color(hex: dunkel))
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }
}

/// Feste Punktgröße aus dem Entwurf, die mit der Schriftgröße des iPhones mitwächst.
private struct Schrift: ViewModifier {
    @ScaledMetric private var groesse: CGFloat
    let gewicht: Font.Weight

    init(_ groesse: CGFloat, _ gewicht: Font.Weight, _ stil: Font.TextStyle) {
        _groesse = ScaledMetric(wrappedValue: groesse, relativeTo: stil)
        self.gewicht = gewicht
    }

    func body(content: Content) -> some View {
        content.font(.system(size: groesse, weight: gewicht)).tracking(groesse >= 20 ? -0.012 * groesse : 0)
    }
}

extension View {
    func schrift(_ groesse: CGFloat, _ gewicht: Font.Weight = .regular, _ stil: Font.TextStyle = .body) -> some View {
        modifier(Schrift(groesse, gewicht, stil))
    }

    /// Weiße Karte mit kleiner Ecke und weichem Schatten.
    func tischkarte() -> some View {
        background {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(.white)
                .shadow(color: Farbe.schatten.opacity(0.18), radius: 1, y: 1)
                .shadow(color: Farbe.schatten.opacity(0.24), radius: 15, y: 11)
        }
    }

    func seitengrund() -> some View { background(Farbe.grund.ignoresSafeArea()) }

    /// Text läuft weich unter eine feste Leiste, statt mitten im Buchstaben zu enden.
    func weicheOberkante() -> some View {
        overlay(alignment: .top) {
            LinearGradient(colors: [Farbe.grund.opacity(0), Farbe.grund], startPoint: .top, endPoint: .bottom)
                .frame(height: 24)
                .offset(y: -24)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Dasselbe über der Menüleiste: Der Text ist schon vor dem Balken des aktiven Reiters ausgeblendet.
    func weicheUnterkante() -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            Farbe.grund.frame(height: 6).weicheOberkante().accessibilityHidden(true)
        }
    }
}

/// Fotos und Texturen der Tischszene (`Resources/Samples`), einmal geladen.
enum Tischbild {
    static let teller = lade("plate-empty", "jpg")
    static let gabel = lade("cutlery-fork", "png")
    static let messer = lade("cutlery-knife", "png")
    static let tuchHell = lade("cloth-light", "png")
    static let tuchDunkel = lade("cloth-dark", "png")

    static func lade(_ name: String, _ endung: String) -> UIImage? {
        Bundle.main.url(forResource: name, withExtension: endung).flatMap { UIImage(contentsOfFile: $0.path) }
    }
}

/// Helles Leinentuch mit feinen gelben Linien, dunkel Anthrazit. Nur Schmuck.
/// Nicht verkleinern (`scaleEffect`): Zwischen den Kacheln entstünden Nähte.
struct Tischtuch: View {
    @Environment(\.colorScheme) private var schema
    /// Blassere Linien, wenn das Tuch groß ist („Am Tisch“, neue Gestaltung).
    var zart = false
    /// Eine Kachel ist doppelt so breit; alle 48 pt liegt eine Linie, eine davon genau in der Mitte.
    private static let halbeKachel: CGFloat = 72

    var body: some View {
        let dunkel = schema == .dark
        let staerke: Double = zart ? 0.45 : 1
        Canvas { zeichnung, groesse in
            Self.zeichne(zeichnung, groesse, dunkel: dunkel, staerke: staerke)
        }
        .overlay {
            LinearGradient(colors: [.black.opacity(0), .black.opacity(dunkel ? 0.2 : 0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private static func zeichne(_ zeichnung: GraphicsContext, _ groesse: CGSize, dunkel: Bool, staerke: Double) {
        zeichnung.fill(Path(CGRect(origin: .zero, size: groesse)), with: .color(Color(hex: dunkel ? 0x1F2026 : 0xF4F5F8)))
        guard let kachel = dunkel ? Tischbild.tuchDunkel : Tischbild.tuchHell else { return }
        let bild = zeichnung.resolve(Image(uiImage: kachel))
        var stoff = zeichnung
        stoff.opacity = staerke
        let seite = 2 * halbeKachel
        for x in anfaenge(laenge: groesse.width, karo: halbeKachel) {
            var y: CGFloat = 0
            while y < groesse.height {
                // Auf ganze Punkte gerundet, damit zwischen den Kacheln keine Naht entsteht.
                stoff.draw(bild, in: CGRect(x: x.rounded(), y: y, width: seite, height: seite))
                y += seite
            }
        }
    }

    /// Linke Kanten der Kacheln (je `2 * karo` breit); die erste Hälfte einer Kachel liegt genau in der Mitte.
    static func anfaenge(laenge: CGFloat, karo: CGFloat) -> [CGFloat] {
        guard laenge > 0, karo > 0 else { return [] }
        var x = laenge / 2 - karo / 2
        while x > 0 { x -= 2 * karo }
        var ergebnis: [CGFloat] = []
        while x < laenge {
            ergebnis.append(x)
            x += 2 * karo
        }
        return ergebnis
    }
}

/// Der gedeckte Tisch ist auf Restaurants, Bilanz und Ich gleich hoch.
enum Tischmass { static let hoehe: CGFloat = 196 }

/// Foto eines runden Tellers von oben mit weichem Schatten. Alle Teller der App haben denselben.
struct Tellerfoto: View {
    let foto: UIImage?
    let durchmesser: CGFloat

    var body: some View {
        Group {
            if let foto {
                Image(uiImage: foto).resizable().interpolation(.high)
            } else {
                Color.white
            }
        }
        .frame(width: durchmesser, height: durchmesser)
        .clipShape(Circle())
        .background {
            Circle()
                .fill(.white)
                .padding(1)
                .shadow(color: Farbe.schatten.opacity(0.26), radius: durchmesser * 0.01 + 0.5, y: durchmesser * 0.008)
                .shadow(color: Farbe.schatten.opacity(0.24), radius: durchmesser * 0.055, y: durchmesser * 0.045)
        }
    }
}

/// Leerer Teller, auf dem etwas steht. Er ist auch im Dunkeln weiß, die Schrift darauf also immer dunkel.
struct Teller<Inhalt: View>: View {
    let durchmesser: CGFloat
    let gewaehlt: Bool
    let inhalt: Inhalt

    init(durchmesser: CGFloat, gewaehlt: Bool = false, @ViewBuilder inhalt: () -> Inhalt) {
        self.durchmesser = durchmesser
        self.gewaehlt = gewaehlt
        self.inhalt = inhalt()
    }

    var body: some View {
        ZStack {
            Tellerfoto(foto: Tischbild.teller, durchmesser: durchmesser)
            inhalt
                .foregroundStyle(Farbe.schwarz)
                .frame(width: durchmesser * 0.78)
                .environment(\.colorScheme, .light)
        }
        .frame(width: durchmesser, height: durchmesser)
        // Mit Abstand zum Teller, damit der Ring auch im Dunkeln (weiß auf weiß) zu sehen ist.
        .overlay { if gewaehlt { Circle().stroke(Farbe.tinte, lineWidth: 3).padding(-5) } }
        .overlay {
            if gewaehlt { Tellerhaken(groesse: 26).offset(x: durchmesser * 0.354, y: -durchmesser * 0.354) }
        }
        .contentShape(Circle())
    }
}

/// Haken am Tellerrand, immer schwarz mit weißem Rand, weil auch der Teller immer weiß ist.
struct Tellerhaken: View {
    let groesse: CGFloat

    var body: some View {
        Haken(groesse: groesse)
            .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
            .environment(\.colorScheme, .light)
    }
}

/// Schrift auf einem Teller oder im Titel: so klein, dass kein Wort mitten durchbricht („Hähnchensa-lat“).
struct Tellertext: View {
    let text: String
    let groesse: CGFloat
    let breite: CGFloat
    var zeilen = 2

    var body: some View {
        Text(text)
            .font(.system(size: Self.passend(text, groesse: groesse, breite: breite), weight: .semibold))
            .multilineTextAlignment(.center)
            .lineLimit(zeilen)
            .minimumScaleFactor(0.6)
    }

    /// Größte Schrift bis `groesse`, bei der das längste Wort in die Breite passt.
    static func passend(_ text: String, groesse: CGFloat, breite: CGFloat) -> CGFloat {
        guard groesse > 0, breite > 0 else { return max(groesse, 1) }
        let worte = text.components(separatedBy: .whitespacesAndNewlines)
        var ergebnis = groesse
        // Kleine Systemschrift läuft weiter als große: nach dem Verkleinern noch einmal messen.
        for _ in 0..<4 {
            let schrift = UIFont.systemFont(ofSize: ergebnis, weight: .semibold)
            let laengstes = worte.map { ($0 as NSString).size(withAttributes: [.font: schrift]).width }.max() ?? 0
            guard laengstes > breite else { break }
            ergebnis *= breite / laengstes * 0.98
        }
        return ergebnis
    }
}

/// Gefüllter Kreis mit Haken: „gewählt“.
struct Haken: View {
    var groesse: CGFloat = 24

    var body: some View {
        Image(systemName: "checkmark")
            .font(.system(size: groesse * 0.46, weight: .bold))
            .foregroundStyle(Farbe.aufTinte)
            .frame(width: groesse, height: groesse)
            .background(Farbe.tinte, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Leerer oder gefüllter Kreis vor einer Zeile, aus der man eine auswählt.
struct Wahlkreis: View {
    let an: Bool

    var body: some View {
        if an {
            Haken()
        } else {
            Circle().strokeBorder(Farbe.ring, lineWidth: 1.5).frame(width: 24, height: 24).accessibilityHidden(true)
        }
    }
}

// MARK: - Besteck

/// Gabel links und Messer rechts neben einem Teller, in natürlicher Größe dazu.
struct Besteck: View {
    let durchmesser: CGFloat

    private var hoehe: CGFloat { durchmesser * 0.86 }
    /// Neben dem Ring des gewählten Tellers bleibt Luft.
    private var abstand: CGFloat { max(durchmesser * 0.045, 9) }
    /// Der schmale Gabelstiel steht weiter vom Teller weg als das gerade Messer. Beides etwas nach rechts gerückt,
    /// ist die engste Stelle auf beiden Seiten gleich weit vom Auswahlring entfernt (an den Bildern gemessen).
    private var ausgleich: CGFloat { hoehe * 0.015 }

    var body: some View {
        ZStack {
            teil(Tischbild.gabel, seite: -1)
            teil(Tischbild.messer, seite: 1)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func teil(_ foto: UIImage?, seite: CGFloat) -> some View {
        if let foto {
            let breite = hoehe * foto.size.width / max(foto.size.height, 1)
            Image(uiImage: foto)
                .resizable()
                .interpolation(.high)
                .frame(width: breite, height: hoehe)
                .shadow(color: Farbe.schatten.opacity(0.3), radius: 1, y: 1)
                .shadow(color: Farbe.schatten.opacity(0.24), radius: hoehe * 0.025, y: hoehe * 0.02)
                .offset(x: seite * (durchmesser / 2 + abstand + breite / 2) + ausgleich)
        }
    }
}

// MARK: - Zeilen

/// Punktlinie zwischen Name und Preis; jeder Punkt ist ganz zu sehen.
private struct Punktlinie: View {
    var body: some View {
        Canvas { zeichnung, groesse in
            var punkte = Path()
            var x = groesse.width - 2
            while x >= 0 {
                punkte.addEllipse(in: CGRect(x: x, y: 0, width: 2, height: 2))
                x -= 6
            }
            zeichnung.fill(punkte, with: .color(Farbe.ring.opacity(0.8)))
        }
        .frame(height: 2)
        .frame(minWidth: 8)
        .accessibilityHidden(true)
    }
}

/// Zeile wie auf einer Speisekarte: Name, Punktlinie, Preis. Bei Bedienungshilfen-Schrift untereinander.
struct Speisezeile: View {
    @Environment(\.dynamicTypeSize) private var schriftgrad
    let name: String
    var zusatz: String?
    let wert: String?
    var gewicht: Font.Weight = .regular
    var leise = false

    private var nameText: Text {
        let text = Text(name).fontWeight(gewicht)
        guard let zusatz else { return text }
        return text + Text("  " + zusatz).foregroundColor(Farbe.neben)
    }

    var body: some View {
        Group {
            if schriftgrad.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    nameText
                    if let wert { Text(wert).fontWeight(.medium) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    nameText.layoutPriority(1)
                    if let wert {
                        Punktlinie()
                        Text(wert).fontWeight(.medium).monospacedDigit().fixedSize().layoutPriority(2)
                    } else {
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .font(.body)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(leise ? Farbe.neben : Farbe.tinte)
        .accessibilityElement(children: .combine)
    }
}

/// Feine Trennlinie.
struct Haarlinie: View {
    var body: some View { Rectangle().fill(Farbe.linie).frame(height: 1).accessibilityHidden(true) }
}

/// Zeile zum Antippen: Text, rechts ein Wert und ein Pfeil.
struct Zeile: View {
    @Environment(\.dynamicTypeSize) private var schriftgrad
    let titel: String
    var wert: String?
    var wertIstAktion = false
    var pfeil = true
    var hoehe: CGFloat = 52

    var body: some View {
        HStack(spacing: 8) {
            if schriftgrad.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) { titelText; wertText }
                Spacer(minLength: 0)
            } else {
                titelText
                Spacer(minLength: 8)
                wertText
            }
            if pfeil { Pfeil() }
        }
        .font(.body)
        .multilineTextAlignment(.leading)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: hoehe)
        .contentShape(Rectangle())
    }

    private var titelText: some View {
        Text(titel).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var wertText: some View {
        if let wert {
            Text(wert)
                .fontWeight(wertIstAktion ? .semibold : .regular)
                .foregroundStyle(wertIstAktion ? Farbe.tinte : Farbe.neben)
        }
    }
}

struct Pfeil: View {
    var symbol = "chevron.right"

    var body: some View {
        Image(systemName: symbol)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Farbe.neben)
            .accessibilityHidden(true)
    }
}

/// Runder Knopf zum Schließen, 44 pt.
struct SchliessenKnopf: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Farbe.tinte)
                .frame(width: 44, height: 44)
                .knopfkreis()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}

extension View {
    /// Runde Fläche für Schließen und Zurück, dieselbe wie beim Zurück-Knopf des Systems (ab iOS 26 aus Glas).
    @ViewBuilder func knopfkreis() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            contentShape(Circle()).glassEffect(.regular.interactive(), in: Circle())
        } else {
            background(Farbe.flaeche, in: Circle())
        }
        #else
        background(Farbe.flaeche, in: Circle())
        #endif
    }
}

/// Seitentitel mit einem Satz darunter.
struct Seitentitel: View {
    let titel: String
    var satz: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titel)
                .schrift(34, .semibold, .largeTitle)
                .foregroundStyle(Farbe.tinte)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            if let satz { Text(satz).font(.body).foregroundStyle(Farbe.neben) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Hinweis mit Warnzeichen in Textfarbe, z. B. zur Allergie.
struct Warnzeile: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Image(systemName: "exclamationmark.triangle").accessibilityHidden(true)
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .font(.body.weight(.semibold))
        .foregroundStyle(Farbe.tinte)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Beispiel im Einstieg und auf der Bezahlseite

/// Gezeichnete Beispielkarte, der Teller dazu und davor der Satz daraus. Trägt immer das Wort „Beispiel“.
struct Beispieltisch: View {
    enum Seite { case einstieg, bezahlen }
    let seite: Seite

    private static let karte: UIImage? = Bundle.main.url(forResource: "menu-1", withExtension: "jpg")
        .flatMap { UIImage(contentsOfFile: $0.path) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            switch seite {
            case .einstieg:
                // Der Satz liegt unter der letzten Zeile der Karte, damit kein Wort angeschnitten ist.
                bild(breite: 204).offset(x: 24, y: 76)
                Speiseteller(bild: .bruschetta, durchmesser: 250).offset(x: 129, y: 106)
                satz("La bruschetta, per favore.", T("welcome.example"), groesse: 25)
                    .frame(width: 312, height: 108, alignment: .leading)
                    .tischkarte()
                    .offset(x: 40, y: 394)
                Bildschild(text: T("example.label")).offset(x: 300, y: 76)
            case .bezahlen:
                // Die Karte endet hinter dem Satz, damit darunter kein angeschnittener Preis hervorschaut.
                bild(breite: 120).offset(x: 34, y: 14)
                Speiseteller(bild: .hackfleisch, durchmesser: 164).offset(x: 192, y: 16)
                satz("Gli spaghetti, per favore.", T("paywall.example"), groesse: 21)
                    .frame(width: 270, height: 80, alignment: .leading)
                    .tischkarte()
                    .offset(x: 99, y: 138)
                Bildschild(text: T("example.label")).offset(x: 304, y: 12)
            }
        }
        .frame(width: 393, height: seite == .einstieg ? 520 : 232)
        .dynamicTypeSize(.large)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("example.a11y"))
    }

    @ViewBuilder private func bild(breite: CGFloat) -> some View {
        if let karte = Self.karte {
            Image(uiImage: karte)
                .resizable()
                .frame(width: breite, height: breite * 1.56)
                .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
                .background { RoundedRectangle(cornerRadius: 3).fill(.white).shadow(color: Farbe.schatten.opacity(0.26), radius: 14, y: 11) }
                .rotationEffect(.degrees(-5))
        }
    }

    private func satz(_ italienisch: String, _ deutsch: String, groesse: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: italienisch).font(.system(size: groesse, weight: .semibold)).tracking(-0.4).foregroundStyle(Farbe.schwarz).lineLimit(1)
            Text(deutsch).font(.system(size: 16)).foregroundStyle(Farbe.grauAufWeiss)
        }
        .minimumScaleFactor(0.8)
        .padding(.horizontal, 22)
    }
}

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe. `below`: so viel ist unter dem Ausschnitt noch zu sehen und bleibt leer.
    static func tops(_ heights: [CGFloat], viewport: CGFloat, below: CGFloat = 0) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport + below && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport + below }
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

/// Rollt nur, wenn nicht alles passt, und zeigt im ersten Ausschnitt nur ganze Blöcke.
struct WholeBlocksScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                WholeBlocks(viewport: geo.size.height) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}
