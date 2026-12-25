import SwiftUI
import PhotoCore

/// Farben von Menüwahl. Gelb liegt nur im Tischtuch, Schrift und Knöpfe sind Schwarz (dunkel: Weiß).
enum Farbe {
    static let grund = dynamisch(0xFFFFFF, 0x0B0B0F)
    static let tinte = dynamisch(0x14151A, 0xF4F5F7)
    static let aufTinte = dynamisch(0xFFFFFF, 0x0B0B0F)
    static let neben = dynamisch(0x626875, 0xA3A8B4)
    static let linie = dynamisch(0xE6E8EC, 0x2A2B32)
    static let ring = dynamisch(0x8A909C, 0x7C818D)
    static let flaeche = dynamisch(0xF4F5F8, 0x1D1E24)
    /// Eingeschalteter Schalter: Der weiße Knopf darauf muss auch im Dunkeln zu sehen sein.
    static let schalter = dynamisch(0x14151A, 0x7C818D)
    /// Weiße Karte auf dem Tuch.
    static let karte = dynamisch(0xFFFFFF, 0x1D1E24)
    /// Karten, die jemand anderem gezeigt werden, bleiben auch im Dunkeln weiß.
    static let schwarz = Color(hex: 0x14151A)
    static let grauAufWeiss = Color(hex: 0x626875)
    static let schatten = Color(hex: 0x362A00)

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
    func tischkarte(_ farbe: Color = Farbe.karte) -> some View {
        background {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(farbe)
                .shadow(color: Farbe.schatten.opacity(0.18), radius: 1, y: 1)
                .shadow(color: Farbe.schatten.opacity(0.24), radius: 15, y: 11)
        }
    }

    func seitengrund() -> some View { background(Farbe.grund.ignoresSafeArea()) }
}

/// Gelb kariertes Tischtuch. Nur Schmuck.
struct Tischtuch: View {
    @Environment(\.colorScheme) private var schema
    var karo: CGFloat = 36

    var body: some View {
        let dunkel = schema == .dark
        Canvas { zeichnung, groesse in
            Self.zeichne(zeichnung, groesse, karo: karo, dunkel: dunkel)
        }
        .overlay {
            LinearGradient(
                stops: [
                    .init(color: .white.opacity(dunkel ? 0.05 : 0.24), location: 0),
                    .init(color: .white.opacity(0), location: 0.55),
                    .init(color: .black.opacity(dunkel ? 0.25 : 0.07), location: 1)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private static func zeichne(_ zeichnung: GraphicsContext, _ groesse: CGSize, karo: CGFloat, dunkel: Bool) {
        let grund = Color(hex: dunkel ? 0x17181D : 0xFFFFFF)
        let faden = Color(hex: dunkel ? 0x2C2A20 : 0xFFF1A6)
        let voll = Color(hex: dunkel ? 0x5C5220 : 0xFFDC14)
        zeichnung.fill(Path(CGRect(origin: .zero, size: groesse)), with: .color(grund))
        // Mittig ausgerichtet, damit links und rechts gleiche Reststreifen bleiben.
        let spalten = anfaenge(laenge: groesse.width, karo: karo)
        let zeilen = anfaenge(laenge: groesse.height, karo: karo)
        var streifen = Path(), kreuzungen = Path()
        for x in spalten { streifen.addRect(CGRect(x: x, y: 0, width: karo, height: groesse.height)) }
        for y in zeilen { streifen.addRect(CGRect(x: 0, y: y, width: groesse.width, height: karo)) }
        for x in spalten {
            for y in zeilen { kreuzungen.addRect(CGRect(x: x, y: y, width: karo, height: karo)) }
        }
        zeichnung.fill(streifen, with: .color(faden))
        zeichnung.fill(kreuzungen, with: .color(voll))
        // Gewebe: feine Diagonalen.
        var gewebe = Path()
        var start = -groesse.height
        while start < groesse.width {
            gewebe.move(to: CGPoint(x: start, y: groesse.height))
            gewebe.addLine(to: CGPoint(x: start + groesse.height, y: 0))
            start += 4.25
        }
        zeichnung.stroke(gewebe, with: .color(dunkel ? .black.opacity(0.16) : .white.opacity(0.2)), lineWidth: 1)
    }

    /// Linke bzw. obere Kanten der farbigen Streifen; einer davon liegt genau in der Mitte.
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

/// Teller von oben. Der Inhalt liegt im Spiegel (71 % des Durchmessers).
struct Teller<Inhalt: View>: View {
    @Environment(\.colorScheme) private var schema
    let durchmesser: CGFloat
    let gewaehlt: Bool
    let inhalt: Inhalt

    init(durchmesser: CGFloat, gewaehlt: Bool = false, @ViewBuilder inhalt: () -> Inhalt) {
        self.durchmesser = durchmesser
        self.gewaehlt = gewaehlt
        self.inhalt = inhalt()
    }

    private func verlauf(_ von: UInt32, _ bis: UInt32) -> LinearGradient {
        LinearGradient(colors: [Color(hex: von), Color(hex: bis)], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    var body: some View {
        let dunkel = schema == .dark
        ZStack {
            Circle()
                .fill(dunkel ? verlauf(0x3A3B43, 0x23242A) : verlauf(0xFFFFFF, 0xECEEF2))
                .shadow(color: Farbe.schatten.opacity(dunkel ? 0.5 : 0.26), radius: durchmesser * 0.065, y: durchmesser * 0.055)
            Circle().strokeBorder(Color(hex: dunkel ? 0x5A5B66 : 0xFFFFFF), lineWidth: 1)
            Circle().fill(dunkel ? verlauf(0x1B1C21, 0x4A4B55) : verlauf(0xDDE0E6, 0xFFFFFF)).padding(durchmesser * 0.13)
            Circle().fill(Color(hex: dunkel ? 0x2B2C33 : 0xF7F8FA)).padding(durchmesser * 0.145)
            inhalt
                .foregroundStyle(Farbe.tinte)
                .frame(width: durchmesser * 0.68)
        }
        .frame(width: durchmesser, height: durchmesser)
        .overlay { if gewaehlt { Circle().stroke(Farbe.tinte, lineWidth: 3).padding(-1.5) } }
        .overlay {
            if gewaehlt {
                Haken(groesse: 26)
                    .overlay { Circle().strokeBorder(Farbe.grund, lineWidth: 2) }
                    .offset(x: durchmesser * 0.354, y: -durchmesser * 0.354)
            }
        }
        .contentShape(Circle())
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

/// Kleiner leerer Teller vor einem Gericht, das man nach oben holen kann.
struct Beiteller: View {
    var body: some View {
        Teller(durchmesser: 30) { EmptyView() }
            .overlay { Circle().strokeBorder(Farbe.ring, lineWidth: 1) }
            .accessibilityHidden(true)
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

private struct Gabel: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 2, y: 3.2))
        for links in [CGFloat(2), 7, 12, 17] {
            if links > 2 {
                p.addLine(to: CGPoint(x: links, y: 34))
                p.addLine(to: CGPoint(x: links, y: 3.2))
            }
            p.addQuadCurve(to: CGPoint(x: links + 1.5, y: 1.7), control: CGPoint(x: links, y: 1.7))
            p.addQuadCurve(to: CGPoint(x: links + 3, y: 3.2), control: CGPoint(x: links + 3, y: 1.7))
            if links < 17 { p.addLine(to: CGPoint(x: links + 3, y: 34)) }
        }
        p.addLine(to: CGPoint(x: 20, y: 42))
        p.addCurve(to: CGPoint(x: 13.4, y: 65), control1: CGPoint(x: 20, y: 53), control2: CGPoint(x: 13.7, y: 56))
        p.addLine(to: CGPoint(x: 14.9, y: 147))
        p.addCurve(to: CGPoint(x: 11, y: 155), control1: CGPoint(x: 15, y: 152), control2: CGPoint(x: 13.2, y: 155))
        p.addCurve(to: CGPoint(x: 7.1, y: 147), control1: CGPoint(x: 8.8, y: 155), control2: CGPoint(x: 7, y: 152))
        p.addLine(to: CGPoint(x: 8.6, y: 65))
        p.addCurve(to: CGPoint(x: 2, y: 42), control1: CGPoint(x: 8.3, y: 56), control2: CGPoint(x: 2, y: 53))
        p.closeSubpath()
        let faktor = rect.height / 157
        return p.applying(CGAffineTransform(scaleX: faktor, y: faktor).concatenating(CGAffineTransform(translationX: rect.minX, y: rect.minY)))
    }
}

private struct Messer: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 6, y: 2))
        p.addCurve(to: CGPoint(x: 14.5, y: 46), control1: CGPoint(x: 12, y: 8), control2: CGPoint(x: 14.5, y: 26))
        p.addCurve(to: CGPoint(x: 13, y: 78), control1: CGPoint(x: 14.5, y: 60), control2: CGPoint(x: 13.9, y: 70))
        p.addLine(to: CGPoint(x: 14, y: 148))
        p.addCurve(to: CGPoint(x: 10, y: 155), control1: CGPoint(x: 14, y: 152.5), control2: CGPoint(x: 12.2, y: 155))
        p.addCurve(to: CGPoint(x: 6, y: 148), control1: CGPoint(x: 7.8, y: 155), control2: CGPoint(x: 6, y: 152.5))
        p.closeSubpath()
        let faktor = rect.height / 157
        return p.applying(CGAffineTransform(scaleX: faktor, y: faktor).concatenating(CGAffineTransform(translationX: rect.minX, y: rect.minY)))
    }
}

/// Gabel links und Messer rechts neben einem Teller; die Höhe ist sein Durchmesser.
struct Besteck: View {
    let durchmesser: CGFloat

    private var metall: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(hex: 0x8D929C), location: 0), .init(color: Color(hex: 0xF4F5F8), location: 0.28),
                .init(color: Color(hex: 0xC3C7CF), location: 0.6), .init(color: Color(hex: 0x7F848E), location: 1)
            ],
            startPoint: .leading, endPoint: .trailing
        )
    }

    var body: some View {
        HStack(spacing: 0) {
            Gabel().fill(metall).frame(width: durchmesser * 0.14, height: durchmesser)
            Spacer(minLength: 0)
            Messer().fill(metall).frame(width: durchmesser * 0.12, height: durchmesser)
        }
        .frame(width: durchmesser + 54)
        .shadow(color: Farbe.schatten.opacity(0.3), radius: 2, y: 2)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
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
        .frame(maxWidth: .infinity, minHeight: 52)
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
                .background(Farbe.flaeche, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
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

/// Gezeichnete Beispielkarte und davor der Satz daraus. Trägt immer das Wort „Beispiel“.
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
                bild(breite: 262).offset(x: 34, y: 74)
                satz("Il branzino,\nper favore.", T("welcome.example"), groesse: 25)
                    .frame(width: 254, height: 146, alignment: .leading)
                    .tischkarte(.white)
                    .rotationEffect(.degrees(3))
                    .offset(x: 112, y: 350)
                schild.offset(x: 306, y: 74)
            case .bezahlen:
                bild(breite: 158).offset(x: 24, y: 18)
                satz("Il branzino alla griglia, per favore.", T("paywall.example"), groesse: 22)
                    .frame(width: 251, height: 146, alignment: .leading)
                    .tischkarte(.white)
                    .offset(x: 118, y: 58)
                schild.offset(x: 300, y: 18)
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
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: italienisch).font(.system(size: groesse, weight: .semibold)).tracking(-0.4).foregroundStyle(Farbe.schwarz)
            Text(deutsch).font(.system(size: 16)).foregroundStyle(Farbe.grauAufWeiss)
        }
        .minimumScaleFactor(0.8)
        .padding(.horizontal, 22)
    }

    private var schild: some View {
        Text(T("example.label"))
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Farbe.schwarz)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background { Capsule().fill(.white).shadow(color: Farbe.schatten.opacity(0.28), radius: 4, y: 2) }
    }
}
