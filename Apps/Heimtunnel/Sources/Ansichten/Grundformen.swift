import SwiftUI
import UIKit

/// Wie viel Platz ein Bildschirm hat. Kleines iPhone (Höhe unter 700) und Anzeigezoom (320 breit) bekommen eigene Größen.
struct HTPlatz: Equatable {
    var klein = false
    var schmal = false
    /// Mehr Höhe als sonst in seiner Klasse (iPhone mini, Plus und Pro Max): Die Röhre auf „Unterwegs“ darf eine Stufe größer sein.
    var hoch = false
    /// Breite des Fensters; 0 = nicht gemessen.
    var breite: CGFloat = 0

    /// Breite zwischen den Rändern der Seite, ungemessen die des schmalsten iPhones der Klasse.
    var zeile: CGFloat { (breite > 0 ? breite : (schmal ? 320 : 375)) - 2 * HTStyle.Mass.rand }

    init(klein: Bool = false, schmal: Bool = false) {
        self.klein = klein
        self.schmal = schmal
    }

    /// `raender` mitgezählt, damit eine offene Tastatur die Schrift nicht verkleinert.
    init(_ groesse: CGSize, raender: EdgeInsets) {
        klein = groesse.height + raender.top + raender.bottom < 700
        schmal = groesse.width < 360
        breite = groesse.width
    }
}

private struct HTPlatzKey: EnvironmentKey {
    static let defaultValue = HTPlatz()
}

private struct HTGrundKey: EnvironmentKey {
    static let defaultValue = HTStyle.Farbe.grund
}

extension EnvironmentValues {
    var htPlatz: HTPlatz {
        get { self[HTPlatzKey.self] }
        set { self[HTPlatzKey.self] = newValue }
    }

    /// Farbe, auf der gerade gezeichnet wird: Grund der Seite oder des Blatts (dunkel verschieden).
    var htGrund: Color {
        get { self[HTGrundKey.self] }
        set { self[HTGrundKey.self] = newValue }
    }
}

/// Misst den Platz einmal für alles darin.
struct PlatzMesser<Inhalt: View>: View {
    @ViewBuilder let inhalt: Inhalt

    var body: some View {
        GeometryReader { g in
            inhalt
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .environment(\.htPlatz, HTPlatz(g.size, raender: g.safeAreaInsets))
        }
    }
}

// MARK: - Schrift

/// Jede Schrift der App: Größe und Zeilenhöhe in pt aus dem Entwurf, dazu die Werte für kleines iPhone, 320 breit und größte Schrift.
/// Dazwischen wächst sie mit der Einstellung des iPhones.
enum HTRolle {
    case titel, zahl, ziel, preis, nummer
    case satz, zustand, verbunden, zeile, zeileStark, frage, tag
    case zusatz, kosten, wort, begriff, liste, listeStark, plus
    case knopf, textknopf, antwort, marke, kopf
    case abschnitt, aussage, wahl, eingabe
    case name, stunde

    struct Groesse: Equatable {
        var punkt: CGFloat
        var hoehe: CGFloat
        init(_ punkt: CGFloat, _ hoehe: CGFloat) {
            self.punkt = punkt
            self.hoehe = hoehe
        }
    }

    struct Mass {
        var normal: Groesse
        var klein: Groesse?
        var schmal: Groesse?
        var gross: Groesse
        var grossKlein: Groesse?
        var gewicht: Font.Weight = .regular
        var lauf: CGFloat = 0
    }

    var mass: Mass {
        let text = Groesse(17, 23), textSchmal = Groesse(16, 21), textGross = Groesse(28, 34), textGrossKlein = Groesse(25, 30)
        let zusatz = Groesse(15, 20), zusatzGross = Groesse(23, 29)
        switch self {
        case .titel:
            return Mass(normal: Groesse(34, 41), klein: Groesse(28, 34), schmal: Groesse(26, 31), gross: Groesse(38, 45), grossKlein: Groesse(34, 40), gewicht: .light, lauf: -0.7)
        case .zahl:
            return Mass(normal: Groesse(56, 62), klein: Groesse(44, 48), gross: Groesse(52, 58), gewicht: .light, lauf: -1.4)
        case .ziel:
            return Mass(normal: Groesse(40, 46), klein: Groesse(32, 38), schmal: Groesse(28, 33), gross: Groesse(40, 46), grossKlein: Groesse(32, 38), gewicht: .light, lauf: -0.9)
        case .preis:
            return Mass(normal: Groesse(48, 52), klein: Groesse(38, 42), schmal: Groesse(34, 36), gross: Groesse(52, 58), gewicht: .light, lauf: -1.4)
        case .nummer:
            return Mass(normal: Groesse(28, 26), gross: Groesse(34, 36), gewicht: .light)
        case .satz:
            return Mass(normal: text, schmal: textSchmal, gross: textGross, grossKlein: textGrossKlein)
        case .zustand:
            return Mass(normal: text, schmal: Groesse(15, 23), gross: textGross, grossKlein: textGrossKlein, gewicht: .semibold)
        case .verbunden:
            return Mass(normal: text, gross: Groesse(26, 32), gewicht: .semibold)
        case .zeile:
            return Mass(normal: text, schmal: Groesse(16, 21), gross: textGross, grossKlein: textGrossKlein, gewicht: .medium)
        case .zeileStark:
            return Mass(normal: text, schmal: Groesse(16, 21), gross: textGross, grossKlein: textGrossKlein, gewicht: .semibold)
        case .frage:
            return Mass(normal: text, schmal: Groesse(16, 23), gross: textGross, grossKlein: textGrossKlein, gewicht: .semibold)
        case .tag:
            return Mass(normal: text, gross: Groesse(26, 32), gewicht: .semibold)
        case .zusatz:
            return Mass(normal: zusatz, gross: zusatzGross)
        case .kosten:
            return Mass(normal: Groesse(15, 21), schmal: Groesse(14, 19), gross: zusatzGross)
        case .wort:
            return Mass(normal: Groesse(16, 22), gross: zusatzGross, gewicht: .medium)
        case .begriff:
            return Mass(normal: Groesse(16, 21), gross: zusatzGross, gewicht: .semibold)
        case .liste:
            return Mass(normal: Groesse(16, 21), klein: Groesse(15, 21), gross: Groesse(26, 32))
        case .listeStark:
            return Mass(normal: Groesse(16, 21), klein: Groesse(15, 21), gross: Groesse(26, 32), gewicht: .semibold)
        case .plus:
            return Mass(normal: zusatz, gross: zusatzGross, gewicht: .semibold)
        case .knopf:
            return Mass(normal: Groesse(18, 23), schmal: Groesse(16, 23), gross: Groesse(23, 28), gewicht: .semibold, lauf: -0.2)
        case .textknopf:
            return Mass(normal: Groesse(16, 21), gross: Groesse(23, 28), gewicht: .medium)
        case .antwort:
            return Mass(normal: Groesse(16, 21), gross: Groesse(23, 28), gewicht: .semibold)
        case .marke:
            return Mass(normal: Groesse(19, 24), schmal: Groesse(18, 23), gross: Groesse(23, 28), gewicht: .semibold)
        case .kopf:
            return Mass(normal: zusatz, schmal: Groesse(14, 19), gross: Groesse(20, 25))
        case .abschnitt:
            return Mass(normal: Groesse(22, 28), schmal: Groesse(17, 22), gross: Groesse(30, 36), gewicht: .semibold, lauf: -0.2)
        case .aussage:
            return Mass(normal: Groesse(20, 26), schmal: Groesse(17, 22), gross: Groesse(30, 36), gewicht: .semibold, lauf: -0.2)
        case .wahl:
            return Mass(normal: Groesse(19, 23), gross: textGross, gewicht: .semibold)
        case .eingabe:
            return Mass(normal: Groesse(20, 26), gross: Groesse(26, 32))
        case .name:
            return Mass(normal: Groesse(15, 20), schmal: Groesse(13, 17), gross: Groesse(20, 26), gewicht: .semibold)
        case .stunde:
            return Mass(normal: Groesse(13, 17), gross: Groesse(17, 21))
        }
    }

    /// Fertige Schrift: Größe, Zeilenhöhe und was zur Zeilenhöhe der iOS-Schrift fehlt.
    struct Schrift {
        let punkt: CGFloat
        let hoehe: CGFloat
        let gewicht: Font.Weight
        let lauf: CGFloat

        var font: Font { .system(size: punkt, weight: gewicht) }
        var zusatz: CGFloat { hoehe - UIFont.systemFont(ofSize: punkt).lineHeight }
        /// Halbe Höhe der Großbuchstaben: Auf dieser Mitte sitzen Pfeil, Haken und Punkt.
        var halbeKappe: CGFloat { UIFont.systemFont(ofSize: punkt).capHeight / 2 }
    }

    /// `faktor` = wie stark die Einstellung des iPhones die Schrift vergrößert (1 bei normaler).
    func schrift(_ platz: HTPlatz, gross: Bool, faktor: CGFloat) -> Schrift {
        let m = mass
        if gross {
            let g = platz.klein ? (m.grossKlein ?? m.gross) : m.gross
            return Schrift(punkt: g.punkt, hoehe: g.hoehe, gewicht: m.gewicht, lauf: m.lauf)
        }
        var g = m.normal
        if platz.klein, let klein = m.klein { g = klein }
        if platz.schmal, let schmal = m.schmal { g = schmal }
        let punkt = min(g.punkt * faktor, max(g.punkt, m.gross.punkt))
        return Schrift(punkt: punkt, hoehe: g.hoehe * punkt / g.punkt, gewicht: m.gewicht, lauf: m.lauf)
    }
}

/// Setzt eine Rolle auf einen Text: Schrift, Laufweite und genau die Zeilenhöhe des Entwurfs.
struct HTSchriftSatz: ViewModifier {
    let rolle: HTRolle
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var stufe
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    func body(content: Content) -> some View {
        let s = rolle.schrift(platz, gross: stufe.isAccessibilitySize, faktor: faktor)
        content
            .font(s.font)
            .tracking(s.lauf)
            .lineSpacing(max(0, s.zusatz))
            .padding(.vertical, s.zusatz / 2)
    }
}

extension View {
    func ht(_ rolle: HTRolle) -> some View { modifier(HTSchriftSatz(rolle: rolle)) }

    func ht(_ rolle: HTRolle, _ farbe: Color) -> some View { ht(rolle).foregroundStyle(farbe) }
}

extension String {
    /// Eigennamen brechen nie in sich: „Auto-Schutz“, „FRITZ!Box“, „MyFRITZ!“, „Wi-Fi“, „zu Hause“.
    var fest: String {
        var s = self
        for (alt, neu) in [("Auto-", "Auto\u{2060}-\u{2060}"), ("FRITZ!", "FRITZ!\u{2060}"), ("Wi-Fi", "Wi\u{2060}-\u{2060}Fi"), ("zu Hause", "zu\u{00A0}Hause")] {
            s = s.replacingOccurrences(of: alt, with: neu)
        }
        return s
    }

    var grossAmAnfang: String { self.prefix(1).uppercased() + self.dropFirst() }

    /// `**fett**` wird halbfett.
    var mitFett: AttributedString {
        (try? AttributedString(markdown: fest)) ?? AttributedString(fest)
    }
}

/// Abstand darüber nur, wenn darin auch etwas steht.
struct WennInhalt: Layout {
    let oben: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let inhalt = subviews.first else { return .zero }
        let g = inhalt.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: g.width, height: g.height > 0 ? g.height + oben : 0)
    }

    func placeSubviews(in rahmen: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: CGPoint(x: rahmen.minX, y: rahmen.minY + oben), anchor: .topLeading, proposal: ProposedViewSize(width: rahmen.width, height: nil))
    }
}

/// Setzt mehrzeilige Titel bei gleicher Zeilenzahl so schmal wie möglich: So bleibt kein Wort allein in der zweiten Zeile.
struct Ausgewogen: Layout {
    /// Breite des längsten Worts: schmaler darf es nie werden.
    let wort: CGFloat

    private func breite(_ text: LayoutSubview, _ platz: CGFloat) -> CGFloat {
        let hoehe = text.sizeThatFits(ProposedViewSize(width: platz, height: nil)).height
        let eine = text.sizeThatFits(ProposedViewSize(width: nil, height: nil)).height
        guard hoehe > eine + 1, wort < platz else { return platz }
        var zuSchmal = wort, passt = platz
        for _ in 0..<8 {
            let mitte = (zuSchmal + passt) / 2
            if text.sizeThatFits(ProposedViewSize(width: mitte, height: nil)).height > hoehe + 1 { zuSchmal = mitte } else { passt = mitte }
        }
        return min(platz, passt.rounded(.up))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let text = subviews.first else { return .zero }
        guard let platz = proposal.width, platz.isFinite else { return text.sizeThatFits(proposal) }
        let g = text.sizeThatFits(ProposedViewSize(width: breite(text, platz), height: nil))
        return CGSize(width: min(platz, g.width), height: g.height)
    }

    func placeSubviews(in rahmen: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let text = subviews.first else { return }
        let platz = proposal.width ?? rahmen.width
        text.place(at: rahmen.origin, anchor: .topLeading, proposal: ProposedViewSize(width: breite(text, max(platz, rahmen.width)), height: nil))
    }
}

/// Großer leichter Titel einer Seite.
struct HTTitel: View {
    let text: String
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var stufe
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    init(_ text: String) { self.text = text }

    var body: some View {
        Ausgewogen(wort: laengstesWort) {
            Text(text.fest).ht(.titel, HTStyle.Farbe.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(text))
        .accessibilityAddTraits(.isHeader)
    }

    private var laengstesWort: CGFloat {
        let s = HTRolle.titel.schrift(platz, gross: stufe.isAccessibilitySize, faktor: faktor)
        return HTMessung.laengstesWort(text.fest, punkt: s.punkt, gewicht: .light) + 2
    }
}

enum HTMessung {
    static func breite(_ text: String, punkt: CGFloat, gewicht: UIFont.Weight) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: punkt, weight: gewicht)]).width
    }

    static func laengstesWort(_ text: String, punkt: CGFloat, gewicht: UIFont.Weight, trenner: CharacterSet = CharacterSet(charactersIn: " \u{200B}")) -> CGFloat {
        text.components(separatedBy: trenner).map { breite($0, punkt: punkt, gewicht: gewicht) }.max() ?? 0
    }
}

// MARK: - Zeichen

/// Alle kleinen Zeichen in einem Raster von 24 × 24, überall mit runden Enden.
struct HTZeichen: Shape {
    enum Art { case links, rechts, unten, kreuz, haken, plus, strich, ausruf, auge, augeZu }
    let art: Art

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.midX + (x - 12) * s, y: rect.midY + (y - 12) * s) }
        var p = Path()
        switch art {
        case .links: p.addLines([pt(14.5, 5.5), pt(8, 12), pt(14.5, 18.5)])
        case .rechts: p.addLines([pt(9.5, 6), pt(15.5, 12), pt(9.5, 18)])
        case .unten: p.addLines([pt(6, 9.5), pt(12, 15.5), pt(18, 9.5)])
        case .kreuz:
            p.addLines([pt(6, 6), pt(18, 18)])
            p.addLines([pt(18, 6), pt(6, 18)])
        case .haken: p.addLines([pt(5, 12.5), pt(9.5, 17), pt(19, 7.5)])
        case .plus:
            p.addLines([pt(12, 4.5), pt(12, 19.5)])
            p.addLines([pt(4.5, 12), pt(19.5, 12)])
        case .strich: p.addLines([pt(6, 12), pt(18, 12)])
        case .ausruf:
            p.addLines([pt(12, 5), pt(12, 14)])
            p.addLines([pt(12, 18.8), pt(12, 19)])
        case .auge, .augeZu:
            p.move(to: pt(2.5, 12))
            p.addQuadCurve(to: pt(21.5, 12), control: pt(12, 1.5))
            p.addQuadCurve(to: pt(2.5, 12), control: pt(12, 22.5))
            p.addEllipse(in: CGRect(origin: pt(9, 9), size: CGSize(width: 6 * s, height: 6 * s)))
            if art == .augeZu { p.addLines([pt(4.5, 20), pt(19.5, 4)]) }
        }
        return p
    }
}

/// Ein Zeichen neben Text: Seine Mitte liegt auf der Mitte der Großbuchstaben der Rolle `zu`.
struct Zeichen: View {
    let art: HTZeichen.Art
    var groesse: CGFloat = 22
    var strich: CGFloat = 2
    var farbe: Color = HTStyle.Farbe.text
    var zu: HTRolle = .zeile
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var stufe
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    var body: some View {
        let kappe = zu.schrift(platz, gross: stufe.isAccessibilitySize, faktor: faktor).halbeKappe
        HTZeichen(art: art)
            .stroke(farbe, style: StrokeStyle(lineWidth: strich, lineCap: .round, lineJoin: .round))
            .frame(width: groesse, height: groesse)
            .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + kappe }
            .accessibilityHidden(true)
    }
}

/// Pfeil „hier geht es weiter“: Die Spitze sitzt am Rand.
struct WeiterPfeil: View {
    var zu: HTRolle = .zeile

    var body: some View {
        Zeichen(art: .rechts, groesse: 16, strich: 2, farbe: HTStyle.Farbe.leise, zu: zu)
            .padding(.leading, 4)
            .padding(.trailing, -4)
    }
}

/// Punkt vor einem Zustand, mittig zur Schrift daneben.
struct ZustandsPunkt: View {
    let farbe: Color
    var groesse: CGFloat = 9
    var zu: HTRolle = .zustand
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var stufe
    @ScaledMetric(relativeTo: .body) private var faktor: CGFloat = 1

    var body: some View {
        let gross = stufe.isAccessibilitySize
        let kappe = zu.schrift(platz, gross: gross, faktor: faktor).halbeKappe, seite = gross && groesse > 8 ? groesse + 3 : groesse
        Circle()
            .fill(farbe)
            .frame(width: seite, height: seite)
            .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + kappe }
            .accessibilityHidden(true)
    }
}

// MARK: - Zeile

/// Eine Zeile mit Haarlinie darüber: links ein Wort, rechts Wert und Pfeil auf derselben Grundlinie. Bei größter Schrift steht der Wert darunter.
struct HTZeile: View {
    let titel: String
    var wert = ""
    var unter: String?
    var punkt: Color?
    var pfeil = true
    var hoehe: CGFloat = 52
    var rolle: HTRolle = .zeile
    /// Zahlen und kurze Wörter bleiben auch bei größter Schrift rechts.
    var kurz = false
    /// Luft über und unter dem Text, falls er zwei Zeilen braucht.
    var rand: CGFloat = 8
    @Environment(\.htPlatz) private var platz
    @Environment(\.dynamicTypeSize) private var stufe

    private var stapelt: Bool { stufe.isAccessibilitySize && !kurz && !wert.isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            Haarlinie()
            HStack(alignment: unter == nil ? .firstTextBaseline : .center, spacing: 0) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(titel.fest)
                        .ht(rolle, HTStyle.Farbe.text)
                    if let unter {
                        Text(unter.fest).ht(.zusatz, HTStyle.Farbe.leise)
                    }
                    if stapelt { rechts }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
                Spacer(minLength: platz.schmal ? 8 : 12)
                if !stapelt, !wert.isEmpty { rechts.multilineTextAlignment(.trailing) }
                if pfeil { WeiterPfeil(zu: rolle) }
            }
            .padding(.vertical, stufe.isAccessibilitySize ? 10 : rand)
            .frame(minHeight: hoehe - HTStyle.Mass.linie)
        }
        .contentShape(Rectangle())
    }

    private var rechts: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            if let punkt { ZustandsPunkt(farbe: punkt, groesse: 8, zu: .zusatz) }
            Text(wert)
                .ht(platz.schmal && !stufe.isAccessibilitySize ? .kopf : .zusatz, HTStyle.Farbe.leise)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Seite mit festem Knopf

/// Schlägt dem Inhalt mindestens diese Höhe vor. `frame(minHeight:)` tut das in einer rollenden Seite nicht: Dort bleiben `Spacer` leer.
struct Fuellend: Layout {
    let hoehe: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let inhalt = subviews.first else { return .zero }
        let g = inhalt.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: proposal.width ?? g.width, height: max(g.height, hoehe))
    }

    func placeSubviews(in rahmen: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: rahmen.origin, anchor: .topLeading, proposal: ProposedViewSize(rahmen.size))
    }
}

/// Inhalt, der rollt, wenn er nicht passt, und darunter ein fester Bereich. Der weiche Auslauf steht nur, solange unten noch etwas folgt.
struct HTSeite<Inhalt: View, Fuss: View>: View {
    /// Leerer Rand am Ende des Inhalts: Ragt nur er hinaus, folgt nichts mehr.
    var luft: CGFloat = HTStyle.Mass.eng
    /// Kennung des Felds, in dem gerade geschrieben wird: Es rollt samt seiner Linie über die Tastatur.
    var feld: String?
    /// Der Inhalt bekommt die ganze freie Höhe: Seine `Spacer` teilen sich, was übrig ist.
    var fuellt = false
    @ViewBuilder let inhalt: Inhalt
    @ViewBuilder let fuss: Fuss
    @State private var gehtWeiter = false
    /// Der ganze Inhalt ist auf einmal zu sehen.
    @State private var passt = false
    @Environment(\.htGrund) private var grund

    var body: some View {
        GeometryReader { platz in
            ScrollViewReader { rolle in
                ScrollView {
                    gefasst(max(0, platz.size.height))
                        .background { ende(sichtbar: platz.size.height) }
                }
                .coordinateSpace(name: "htSeite")
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
                // Die Höhe ändert sich, wenn die Tastatur kommt: dann noch einmal, sobald sie steht.
                .task(id: Sicht(feld: feld, hoehe: platz.size.height, passt: passt)) {
                    // Passt alles hin, hält der `RollWaechter` die Seite oben.
                    guard let feld, !passt else { return }
                    try? await Task.sleep(nanoseconds: 250_000_000)
                    guard !Task.isCancelled else { return }
                    withAnimation(.easeOut(duration: 0.2)) { rolle.scrollTo(feld, anchor: UnitPoint(x: 0.5, y: 0.9)) }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            fuss
                .frame(maxWidth: .infinity)
                .background(grund)
                .overlay(alignment: .top) { auslauf }
        }
        .background(grund)
    }

    @ViewBuilder private func gefasst(_ hoehe: CGFloat) -> some View {
        if fuellt {
            Fuellend(hoehe: hoehe) { inhalt }
        } else {
            inhalt.frame(maxWidth: .infinity, minHeight: hoehe, alignment: .topLeading)
        }
    }

    private struct Sicht: Equatable {
        let feld: String?
        let hoehe: CGFloat
        let passt: Bool
    }

    private func ende(sichtbar: CGFloat) -> some View {
        GeometryReader { g in
            let weiter = g.frame(in: .named("htSeite")).maxY > sichtbar + luft + 1, ganz = g.size.height <= sichtbar + 1
            RollWaechter(stelle: g.frame(in: .named("htSeite")).minY, hoehe: sichtbar, feld: feld)
                // `initial`: Getrennt über `onAppear` gesetzt, konnte der erste Stand veraltet stehen bleiben.
                .onChange(of: weiter, initial: true) { _, neu in gehtWeiter = neu }
                .onChange(of: ganz, initial: true) { _, neu in passt = neu }
        }
    }

    @ViewBuilder private var auslauf: some View {
        if gehtWeiter {
            LinearGradient(colors: [grund.opacity(0), grund], startPoint: .top, endPoint: .bottom)
                .frame(height: 24)
                .offset(y: -24)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Passt die Seite ganz hin, steht sie am Anfang. iOS rollt zum Feld, in das man tippt, bevor die Seite wegen der Tastatur kürzer geworden ist,
/// und lässt sie danach dort stehen: Der Titel wäre verdeckt, obwohl darunter Platz frei ist. Der Wächter sitzt im Inhalt, misst selbst an der
/// rollenden Ansicht darum herum und stellt sie bei jeder Bewegung zurück, gleich wer sie ausgelöst hat.
struct RollWaechter: UIViewRepresentable {
    /// Wo der Inhalt gerade steht und wie viel davon zu sehen ist. Ändert sich eines davon, sieht er noch einmal nach.
    let stelle: CGFloat
    let hoehe: CGFloat
    let feld: String?

    func makeUIView(context: Context) -> Fuehler { Fuehler() }

    func updateUIView(_ v: Fuehler, context: Context) { v.pruefen() }

    /// Wohin die Seite muss. nil: Sie steht richtig, oder sie ist zu lang und darf rollen.
    static func ziel(inhalt: CGFloat, sichtbar: CGFloat, stelle: CGFloat, anfang: CGFloat) -> CGFloat? {
        inhalt <= sichtbar + 1 && abs(stelle - anfang) > 0.5 ? anfang : nil
    }

    final class Fuehler: UIView {
        private weak var rolle: UIScrollView?
        private var beobachter: NSKeyValueObservation?
        private var siehtNach = false

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            pruefen()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            pruefen()
        }

        /// Sofort und noch einmal, wenn iOS mit seiner eigenen Bewegung fertig ist: Mitten darin gesetzt, gälte sonst am Ende wieder deren Stelle.
        func pruefen() {
            zuruecksetzen()
            guard !siehtNach else { return }
            siehtNach = true
            DispatchQueue.main.async { [weak self] in
                self?.siehtNach = false
                self?.zuruecksetzen()
            }
        }

        private func zuruecksetzen() {
            suchen()
            guard let rolle, !rolle.isTracking, rolle.bounds.height > 0 else { return }
            let rand = rolle.adjustedContentInset, sichtbar = rolle.bounds.height - rand.top - rand.bottom
            guard let y = RollWaechter.ziel(inhalt: rolle.contentSize.height, sichtbar: sichtbar, stelle: rolle.contentOffset.y, anfang: -rand.top) else { return }
            rolle.setContentOffset(CGPoint(x: rolle.contentOffset.x, y: y), animated: false)
        }

        private func suchen() {
            if let rolle, isDescendant(of: rolle) { return }
            beobachter = nil
            var oben = superview
            while let v = oben, !(v is UIScrollView) { oben = v.superview }
            rolle = oben as? UIScrollView
            beobachter = rolle?.observe(\.contentOffset) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.pruefen() }
            }
        }
    }
}

/// Schaltet bei dem Feld, hinter dem es liegt, die Ersetzungen von iOS ab: Aus " wird sonst „ und aus -- ein Gedankenstrich, und gespeichert
/// wäre ein anderes Kennwort. SwiftUI hat dafür keinen eigenen Schalter.
struct OhneErsetzung: UIViewRepresentable {
    /// Beim Antippen noch einmal: Dann gibt es das Feld sicher.
    let aktiv: Bool

    func makeUIView(context: Context) -> Fuehler { Fuehler() }

    func updateUIView(_ v: Fuehler, context: Context) {
        v.anwenden()
        DispatchQueue.main.async { [weak v] in v?.anwenden() }
    }

    static func abschalten(_ v: UIView) {
        if let t = v as? UITextView {
            guard t.smartQuotesType != .no || t.smartDashesType != .no || t.smartInsertDeleteType != .no || t.spellCheckingType != .no else { return }
            t.smartQuotesType = .no
            t.smartDashesType = .no
            t.smartInsertDeleteType = .no
            t.spellCheckingType = .no
        } else if let t = v as? UITextField {
            guard t.smartQuotesType != .no || t.smartDashesType != .no || t.smartInsertDeleteType != .no || t.spellCheckingType != .no else { return }
            t.smartQuotesType = .no
            t.smartDashesType = .no
            t.smartInsertDeleteType = .no
            t.spellCheckingType = .no
        }
        // Die Tastatur kennt die neuen Regeln erst nach dem Neuladen.
        if v.isFirstResponder { v.reloadInputViews() }
    }

    final class Fuehler: UIView {
        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            anwenden()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            anwenden()
        }

        /// Das nächste Textfeld, das an derselben Stelle liegt.
        func anwenden() {
            guard window != nil else { return }
            let hier = convert(bounds, to: nil)
            var ebene = superview
            while let v = ebene {
                let treffer = Self.felder(in: v).filter { $0.convert($0.bounds, to: nil).intersects(hier) }
                if !treffer.isEmpty {
                    treffer.forEach(OhneErsetzung.abschalten)
                    return
                }
                ebene = v.superview
            }
        }

        static func felder(in v: UIView) -> [UIView] {
            if v is UITextView || v is UITextField { return [v] }
            return v.subviews.flatMap { felder(in: $0) }
        }
    }
}

// MARK: - Kopf eines Blatts

/// Runder Knopf 44 pt mit einem Zeichen, ragt optisch 4 pt über den Rand.
struct Rundknopf: View {
    let art: HTZeichen.Art
    let name: String
    let tun: () -> Void

    var body: some View {
        Button(action: tun) {
            Zeichen(art: art, groesse: 22, strich: 2.1)
                .frame(width: HTStyle.Mass.minZiel, height: HTStyle.Mass.minZiel)
                .background(HTStyle.Farbe.flaeche)
                .clipShape(Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(name))
    }
}

/// Ein Wort als Knopf („Abbrechen“, „Erneut prüfen“, „Bearbeiten“), 44 pt hoch zu treffen.
struct WortKnopf: View {
    let text: String
    var farbe: Color = HTStyle.Farbe.text
    var pfeil = false
    let tun: () -> Void

    var body: some View {
        Button(action: tun) { WortKnopfBild(text: text, farbe: farbe, pfeil: pfeil) }
            .buttonStyle(.plain)
    }
}

struct WortKnopfBild: View {
    let text: String
    var farbe: Color = HTStyle.Farbe.text
    var pfeil = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(text.fest)
                .ht(.wort, farbe)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            if pfeil { WeiterPfeil(zu: .wort).padding(.leading, -4) }
        }
        .frame(minHeight: HTStyle.Mass.minZiel)
        .contentShape(Rectangle())
    }
}

/// Oben in jedem Blatt: links zurück, rechts „Abbrechen“ oder ein Kreuz.
struct BlattKopf<Rechts: View>: View {
    var zurueck: (() -> Void)?
    @ViewBuilder let rechts: Rechts
    @Environment(\.htPlatz) private var platz

    var body: some View {
        HStack(spacing: 0) {
            if let zurueck { Rundknopf(art: .links, name: T("common.back"), tun: zurueck).padding(.leading, -4) }
            Spacer(minLength: HTStyle.Mass.eng)
            rechts
        }
        .frame(height: HTStyle.Mass.minZiel)
        .padding(.horizontal, HTStyle.Mass.rand)
        .padding(.top, platz.klein ? 8 : 12)
        .padding(.bottom, platz.klein ? 4 : 10)
    }
}

extension View {
    /// Seite ohne Kopfleiste von iOS: Was nach oben rollt, verschwindet hinter der Statusleiste statt unter der Uhrzeit zu stehen.
    func htStatusleiste() -> some View {
        overlay(alignment: .top) {
            Color.clear
                .frame(height: 0)
                .background(HTStyle.Farbe.grund, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Blatt: eigene Grundfarbe im Dunkeln und eigener Platz.
    func htBlatt() -> some View {
        PlatzMesser { self }
            .environment(\.htGrund, HTStyle.Farbe.blatt)
            .background(HTStyle.Farbe.blatt)
            .presentationBackground(HTStyle.Farbe.blatt)
            .tint(HTStyle.Farbe.text)
    }
}
