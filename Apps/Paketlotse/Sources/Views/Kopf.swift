import SwiftUI

/// Das eine Bild einer Seite: ein Paket oder ein Stapel.
enum KopfMotiv: Equatable {
    case paket(PaketForm, art: PaketBild.Art = .zu, etikett: Bool = false, band: Double = 1)
    /// Zwei oder drei Pakete aufeinander; mehr werden nicht gezeichnet.
    case stapel(Int)

    init(_ s: Shipment) {
        self = .paket(PaketForm(s.uuid), etikett: s.needsPickup, band: s.status == .added && !s.needsPickup ? 0 : 1)
    }

    /// Retoure: offen, solange sie noch bei dir ist, danach zugeklebt.
    init(_ r: ReturnCase) { self = .paket(PaketForm(r.uuid), art: r.phase == .toSend ? .offen : .zu) }

    /// Eins allein ist sein Paket, mehrere sind ein Stapel.
    init(_ liste: [Shipment]) {
        if liste.count == 1, let s = liste.first { self.init(s) } else { self = .stapel(liste.count) }
    }

    /// Wechselt das Motiv, blendet es über. Ein Stapel bleibt derselbe und verliert nur sein oberstes Paket.
    var kennung: String {
        if case .stapel = self { return "stapel" }
        return String(describing: self)
    }

    @MainActor
    func groesse(breite: CGFloat, hoehe: CGFloat) -> CGSize {
        switch self {
        case .paket(let form, let art, _, _): return PaketBild(form: form, art: art, breite: breite, hoehe: hoehe).groesse
        case .stapel(let anzahl): return StapelRiss(anzahl: anzahl, breite: breite, hoehe: hoehe).groesse
        }
    }

    @MainActor
    @ViewBuilder
    func bild(breite: CGFloat, hoehe: CGFloat, abriss: Abriss) -> some View {
        switch self {
        case .paket(let form, let art, let etikett, let band):
            // Mit dem Klebeband der Frist löst sich das am Karton, dann geht er auf.
            PaketBild(form: form, art: art, etikett: etikett, breite: breite, hoehe: hoehe, band: band * Double(1 - abriss.riss), auf: abriss.auf)
        case .stapel(let anzahl):
            StapelBild(anzahl: anzahl, breite: breite, hoehe: hoehe)
        }
    }
}

/// Rechnet den Kopf einer Seite: Titel links, ein Bild rechts, genau so hoch wie der Text daneben. Nichts davon ist geraten, alles gemessen.
@MainActor
struct KopfSatz {
    static let abstand: CGFloat = 16
    static let breitestes: CGFloat = 132
    /// Schmaler wird ein Bild nur, damit Titel oder Lagezeile nicht umbrechen.
    static let schmalstes: CGFloat = 72

    /// Mit den Umbrüchen, die feststehen, und weichen Trennzeichen, wenn ein Wort sonst nicht passt.
    let titel: String
    let stil: Stil
    let titelZeilen: Int
    let lage: String
    /// Einzeiliger Titel: Die Lagezeile steht mit neben dem Bild, sonst darunter in voller Breite.
    let lageNeben: Bool
    let unterNeben: Bool
    /// Breite für den Text neben dem Bild.
    let platz: CGFloat
    /// Höchstmaße, mit denen das Bild gezeichnet wird.
    let bildBreite: CGFloat
    let bildHoehe: CGFloat
    /// Höhe des ganzen Kopfs.
    let hoehe: CGFloat

    init(titel roh: String, lage: Lage?, unter: String = "", rat: Bool = false, motiv: KopfMotiv?, breite: CGFloat, stufe: DynamicTypeSize = .large,
         sprache: String = AppLang.current, hoechstens: Int? = nil) {
        func laengstes(_ t: String, _ s: Stil) -> CGFloat {
            let woerter = t.components(separatedBy: CharacterSet(charactersIn: " \n"))
            let stuecke = woerter.flatMap { wort -> [String] in
                let teile = wort.components(separatedBy: "-")
                return teile.enumerated().map { $0.offset < teile.count - 1 ? $0.element + "-" : $0.element }
            }
            return stuecke.map { s.breite($0, stufe) }.max() ?? 0
        }
        func mass(_ b: CGFloat, _ h: CGFloat) -> CGFloat { motiv?.groesse(breite: b, hoehe: h).width ?? -Self.abstand }
        func frei(_ b: CGFloat, _ h: CGFloat) -> CGFloat { breite - Self.abstand - mass(b, h) }
        func zeilen(_ t: String, _ s: Stil, _ p: CGFloat) -> Int { s.zeilen(t, in: p, stufe) }

        let mitZahl = roh.zahlBleibt
        var text = mitZahl, s = Stil.titel, b = Self.breitestes, h: CGFloat = 80
        var p = frei(b, h)
        if laengstes(mitZahl, .titel) > p, laengstes(roh, .titel) <= p { text = roh }
        var n = zeilen(text, .titel, p)

        if laengstes(text, .titel) > p || n > 3 {
            // Langer Name: kleinerer Titel, kleineres Bild. So bleibt das Bild immer da.
            s = .titelKlein
            h = 68
            let wort = laengstes(text, .titelKlein)
            b = min(Self.schmalstes, breite - Self.abstand - wort)
            if b < 48 {
                b = Self.schmalstes
                p = frei(b, h)
                let platz = p
                text = Silben.getrennt(roh, sprache: sprache) { Stil.titelKlein.breite($0, stufe) <= platz } ?? roh
            }
            p = frei(b, h)
            n = zeilen(text, s, p)
        } else if n > 2 {
            // Ein etwas schmaleres Bild erspart manchmal die dritte Zeile.
            var schmaler = b
            while schmaler > Self.schmalstes, n > 2 {
                schmaler -= 2
                let platz = frei(schmaler, h)
                if zeilen(text, .titel, platz) <= 2 { b = schmaler; p = platz; n = 2 }
            }
        }
        if let hoechstens { n = min(n, hoechstens) }

        let zeile = s.satz(stufe).zeile, lageZeile = Stil.lage.satz(stufe).zeile, unterZeile = Stil.unterzeile.satz(stufe).zeile
        var lageText = lage?.text ?? "", daneben = n == 1 && lage != nil, unterDaneben = false
        let mitHaken: CGFloat = lage?.haken == true || lage?.pfeil == true ? 26 : 0

        if n == 1, let lage {
            h = s == .titel ? 74 : 68
            p = frei(b, h)
            let lang = Stil.lage.breite(lageText, stufe) + mitHaken
            if lang > p, breite - Self.abstand - lang >= Self.schmalstes {
                b = breite - Self.abstand - lang
                p = frei(b, h)
            }
            if lang > p {
                lageText = lage.mitUmbruch(sprache)
                h = s == .titel ? 80 : 68
                let laengste = lageText.components(separatedBy: "\n").map { Stil.lage.breite($0, stufe) }.max() ?? 0
                if laengste > frei(b, h) { b = max(Self.schmalstes, breite - Self.abstand - laengste) }
                p = frei(b, h)
            }
            // Passt der Titel wegen eines breiten Bilds jetzt nicht mehr, steht die Lagezeile wieder darunter.
            if s.breite(text, stufe) > p {
                daneben = false
                lageText = lage.text
            }
        } else if n == 1, !unter.isEmpty {
            // Ohne Lagezeile steht die Unterzeile neben dem Bild.
            unterDaneben = true
            p = frei(b, 84)
            h = min(84, zeile + CGFloat(zeilen(unter, .unterzeile, p)) * unterZeile)
            p = frei(b, h)
        }

        let lageZeilen: Int = zeilen(lageText, .lage, daneben ? p : breite), unterZeilen: Int = zeilen(unter, .unterzeile, unterDaneben ? p : breite)
        let lageHoehe: CGFloat = lage == nil ? 0 : Mass.eng + CGFloat(max(1, lageZeilen)) * lageZeile
        let unterHoehe: CGFloat = CGFloat(unterZeilen) * unterZeile
        var links: CGFloat = CGFloat(n) * zeile
        if daneben { links += lageHoehe }
        if unterDaneben { links += unterHoehe }
        var ganz: CGFloat = max(links, motiv == nil ? 0 : h)
        if !daneben { ganz += lageHoehe }
        if !unterDaneben { ganz += unterHoehe }
        if rat { ganz += unterZeile }
        self.titel = text
        stil = s
        titelZeilen = n
        self.lage = lageText
        lageNeben = daneben
        unterNeben = unterDaneben
        platz = p
        bildBreite = b
        bildHoehe = h
        hoehe = ganz
    }
}

/// Kopf einer Seite. Sagt zuerst, was los ist. VoiceOver liest ihn als ein Element.
struct Kopf<Unter: View>: View {
    let titel: String
    var lage: Lage?
    var unterText: String
    /// Eine Zeile in Textfarbe ganz unten: was jetzt hilft. Leer = keine.
    var rat: String
    let motiv: KopfMotiv?
    /// Danach steht „…“.
    var hoechstens: Int?
    let unter: Unter

    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.kopfTippen) private var tippen
    @Environment(\.abriss) private var abriss
    @Environment(\.accessibilityReduceMotion) private var ruhig

    init(titel: String, lage: Lage? = nil, unterText: String = "", rat: String = "", motiv: KopfMotiv?, hoechstens: Int? = nil,
         @ViewBuilder unter: () -> Unter) {
        self.titel = titel
        self.lage = lage
        self.unterText = unterText
        self.rat = rat
        self.motiv = motiv
        self.hoechstens = hoechstens
        self.unter = unter()
    }

    var body: some View {
        Group {
            if stufe.isAccessibilitySize { gross } else { normal }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Sehr große Schrift: kein Bild, alles untereinander.
    private var gross: some View {
        VStack(alignment: .leading, spacing: 0) {
            Getrennt(titel.replacingOccurrences(of: "\n", with: " ").zahlBleibt).foregroundStyle(Palette.text)
                .modifier(Tippbar(aktion: tippen.titel))
            if let lage { LageText(lage: lage).padding(.top, Mass.eng).modifier(Tippbar(aktion: tippen.lage)) }
            unter
            if !rat.isEmpty { ratText }
        }
    }

    private var normal: some View {
        let s = KopfSatz(titel: titel, lage: lage, unter: unterText, rat: !rat.isEmpty, motiv: motiv, breite: Mass.textBreite, stufe: stufe, hoechstens: hoechstens)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(s.titel).schrift(s.stil).foregroundStyle(Palette.text).lineLimit(hoechstens)
                        .accessibilityLabel(titel.replacingOccurrences(of: "\n", with: " "))
                        .accessibilityAddTraits(.isHeader)
                        .modifier(Tippbar(aktion: tippen.titel))
                    if s.lageNeben { lageZeile(s.lage) }
                    if s.unterNeben { unter }
                }
                .frame(width: s.platz, alignment: .leading)
                Spacer(minLength: 0)
                if let motiv {
                    motiv.bild(breite: s.bildBreite, hoehe: s.bildHoehe, abriss: abriss)
                        // „Bewegung reduzieren“: Der offene Karton ist ein neues Bild und blendet nur über.
                        .id(motiv.kennung + (ruhig && abriss.auf > 0 ? " offen" : ""))
                        .transition(.opacity)
                }
            }
            if !s.lageNeben { lageZeile(s.lage) }
            if !s.unterNeben { unter }
            if !rat.isEmpty { ratText }
        }
    }

    @ViewBuilder
    private func lageZeile(_ text: String) -> some View {
        if let lage {
            LageText(lage: lage, text: text).padding(.top, Mass.eng).modifier(Tippbar(aktion: tippen.lage))
        }
    }

    private var ratText: some View { Text(rat).schrift(.unterzeile).foregroundStyle(Palette.text) }
}

extension Kopf where Unter == UnterText {
    /// Mit einer Unterzeile in Nebentextfarbe.
    init(titel: String, lage: Lage? = nil, unter: String = "", rat: String = "", motiv: KopfMotiv?, hoechstens: Int? = nil) {
        self.init(titel: titel, lage: lage, unterText: unter, rat: rat, motiv: motiv, hoechstens: hoechstens) { UnterText(text: unter) }
    }
}

/// Der Kopf in einem Satz für VoiceOver: „Laufschuhe, Kommt heute, DPD“.
enum KopfWorte {
    static func satz(titel: String, lage: Lage? = nil, unter: String = "", rat: String = "") -> String {
        let name = titel.replacingOccurrences(of: "\n", with: " ")
        return [name, lage?.text ?? "", unter.replacingOccurrences(of: "\n", with: ", "), rat]
            .filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

struct UnterText: View {
    let text: String

    var body: some View {
        if !text.isEmpty { Text(text).schrift(.unterzeile).foregroundStyle(Palette.neben) }
    }
}

/// Lagezeile in ihrer Farbe.
struct LageText: View {
    let lage: Lage
    var text: String? = nil
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        zeile.schrift(.lage).foregroundStyle(Self.farbe(lage.ton))
    }

    /// Bei sehr großer Schrift reicht eine Zeile oft nicht: Dann beginnt die zweite mit „bis“ oder „seit“.
    private var satz: String {
        if let text { return text }
        return stufe.isAccessibilitySize && Stil.lage.breite(lage.text, stufe) > Mass.textBreite ? lage.mitUmbruch() : lage.text
    }

    private var zeile: Text {
        let worte = Text(satz)
        if lage.haken { return worte + Text(verbatim: " ") + Text(Image(systemName: "checkmark")) }
        guard lage.pfeil else { return worte }
        return worte + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).font(.system(size: Zeichen.punkte(15, stufe))).foregroundStyle(Palette.neben)
    }

    static func farbe(_ ton: Lage.Ton) -> Color {
        switch ton {
        case .normal: return Palette.text
        case .knapp: return Palette.knapp
        case .warnt: return Palette.problem
        }
    }
}

/// Was beim Tippen auf Titel und Lagezeile geschieht. Leer, wenn der ganze Kopf ein Knopf ist.
struct KopfTippen {
    var titel: (() -> Void)?
    var lage: (() -> Void)?
}

private struct KopfTippenKey: EnvironmentKey {
    static let defaultValue = KopfTippen()
}

extension EnvironmentValues {
    var kopfTippen: KopfTippen {
        get { self[KopfTippenKey.self] }
        set { self[KopfTippenKey.self] = newValue }
    }
}

private struct AbrissKey: EnvironmentKey {
    static let defaultValue = Abriss()
}

extension EnvironmentValues {
    /// Wie weit Klebeband und Karton der Abholung im Kopf gerade offen sind.
    var abriss: Abriss {
        get { self[AbrissKey.self] }
        set { self[AbrissKey.self] = newValue }
    }
}

extension Abriss {
    /// Startargument für Bildschirmfotos: `-shotTear halb` hält das Band in der Mitte an, `-shotTear offen` danach mit offenem Karton.
    static var start: Abriss {
        switch UserDefaults.standard.string(forKey: "shotTear") {
        case "halb": return Abriss(riss: 0.5)
        case "offen": return Abriss(riss: 1, auf: 1)
        default: return Abriss()
        }
    }

    /// Abgeholt: Das Band reißt von links nach rechts, dann klappt der Karton auf. Bei „Bewegung reduzieren“ wechselt nur das Bild.
    /// `bild`: Bei sehr großer Schrift gibt es keinen Karton, dann entfällt der zweite Teil.
    @MainActor
    static func spiele(_ abriss: Binding<Abriss>, ruhig: Bool, bild: Bool) async {
        if ruhig {
            withAnimation(.easeInOut(duration: 0.2)) { abriss.wrappedValue = Abriss(riss: 1, auf: 1) }
            try? await Task.sleep(for: .milliseconds(300))
            return
        }
        withAnimation(.easeIn(duration: 0.45)) { abriss.wrappedValue.riss = 1 }
        try? await Task.sleep(for: .milliseconds(450))
        guard bild else { return }
        withAnimation(.easeOut(duration: 0.25)) { abriss.wrappedValue.auf = 1 }
        try? await Task.sleep(for: .milliseconds(350))
    }
}

private struct Tippbar: ViewModifier {
    let aktion: (() -> Void)?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let aktion {
            content.contentShape(Rectangle().inset(by: -9)).onTapGesture(perform: aktion)
        } else {
            content
        }
    }
}
