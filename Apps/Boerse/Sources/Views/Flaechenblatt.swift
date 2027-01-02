import SwiftUI

/// Hauptseite ohne großen Titel (`LookVariant.bold`): oben fest „Depot · Stand …“ und das Auge. Ist die große Zahl weggerollt, steht sie dort klein.
struct FlaechenSeite<Zusatz: View, Inhalt: View>: View {
    let titel: String
    let stand: Date?
    /// Alter in Tagen, wenn der Stand zu alt ist.
    let alt: Int?
    let summe: String?
    @ViewBuilder let zusatz: () -> Zusatz
    @ViewBuilder let inhalt: () -> Inhalt
    @State private var gerollt = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                kopf
                    .font(stil.zeile).monospacedDigit()
                    .foregroundStyle(alt == nil ? stil.gedaempft : stil.pruefen)
                    .fixedSize(horizontal: false, vertical: true)
                    .nebenbei()
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                zusatz()
            }
            .frame(minHeight: 44)
            .padding(.horizontal, stil.rand)
            ScrollView { inhalt().merktRollen($gerollt).kantenraum() }
                .coordinateSpace(name: Rollraum.name)
                .fotoUnten()
                .fuelltBisKante()
                .overlay(alignment: .top) { if gerollt { Linie().allowsHitTesting(false) } }
        }
    }

    private var kopf: Text {
        if let summe { return Text(titel + " · ") + Text(summe).font(stil.zeileStark) }
        guard let stand else { return Text(titel) }
        let anfang = Text(titel + " · " + stand.stand.zusammen)
        guard let alt else { return anfang }
        return anfang + Text(", ") + Text(T("flaeche.alter", String(alt)).zusammen).font(stil.zeileStark)
    }
}

/// Das Depot als Kacheln und die Positionen darunter. Tipp auf eine Kachel hebt ihre Zeile hervor.
struct Flaechenblatt: View {
    /// Größte zuerst.
    let sortiert: [Position]
    let namen: [String: String]
    /// Papiere (ISIN groß), zu denen ein Kaufbeleg fehlt.
    let ohne: Set<String>
    let verborgen: Bool
    /// Das eben geänderte Papier (ISIN groß) und seine Rechnung.
    var geaendert: String?
    var bestand: String?

    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @ScaledMetric(relativeTo: .body) private var massstab: CGFloat = 1
    @State private var gewaehlt: Int?
    @State private var alleOffen = false
    @Environment(\.kantenZugabe) private var zugabe

    /// Schrift auf der Kachel, überall mindestens 4,5 : 1.
    static func aufKachel(_ rang: Int) -> Color {
        switch rang {
        case 0, 1: return Stil.farbe(0xFFFFFF, 0x000000)
        case 2, 3: return Stil.farbe(0x0C1A1E, 0x000000)
        default: return Stil.farbe(0x0C1A1E, 0xFFFFFF)
        }
    }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }
    private var restZahl: Int { max(0, sortiert.count - Depotflaeche.hoechstens) }
    private var flaeche: Depotflaeche {
        Depotflaeche(sortiert.map(\.daten), namen: namen, rest: Anzahl.text(restZahl, "depot.more"))
    }

    var body: some View {
        let flaeche = self.flaeche
        return VStack(alignment: .leading, spacing: 0) {
            if flaeche.lohnt { bild(flaeche) } else { Linie() }
            liste.padding(.top, flaeche.lohnt ? (eng ? 6 : 12) : 4)
        }
    }

    // MARK: Bild

    /// Niedrige iPhones: Kopf, Kacheln und fünf Zeilen stehen so eng, dass auch „9 Belege …“ noch ganz über der Menüleiste steht.
    private var eng: Bool { Geraet.klein && !gross }
    private var zeilenHoehe: CGFloat { eng ? 44 : 46 }
    /// Höhe der Kacheln; dazu kommt, was bis zur nächsten ganzen Zeile über der Menüleiste frei ist (`Kantenlage`).
    private var hoehe: CGFloat { eng ? 150 : gross ? 200 : 240 }

    private func bild(_ flaeche: Depotflaeche) -> some View {
        GeometryReader { geo in
            let plan: Kachelplan = Kachelplan.bester(flaeche, geo.size)
            ZStack(alignment: .topLeading) {
                ForEach(plan.kacheln) { kachel in
                    if let teil = flaeche.teile.first(where: { $0.id == kachel.id }) {
                        zeichne(teil, plan.schriften[kachel.id]).lage(kachel.feld)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { ort in
                guard let neu = Depotflaeche.treffer(plan.kacheln, ort) else { return }
                withAnimation(ruhig ? nil : .easeOut(duration: 0.2)) { gewaehlt = gewaehlt == neu ? nil : neu }
            }
        }
        .frame(height: hoehe + zugabe)
        .bildkante(grundhoehe: hoehe)
        // Die Zeilen darunter nennen jede Position mit Wert, Anteil und Unterschied.
        .accessibilityElement()
        .accessibilityLabel(T("flaeche.anteile"))
        .accessibilityIdentifier("depotflaeche")
        .onAppear {
            // Nur für Bildschirmfotos: `-shotSaeule 3` wählt eine Kachel.
            guard Foto.an, let i = UserDefaults.standard.string(forKey: "shotSaeule").flatMap({ Int($0) }) else { return }
            gewaehlt = i
        }
    }

    /// Name und Anteil stehen auf der Kachel, gemessen und nie verkleinert (`Kachelschrift`). Nur wo sie zu klein ist, führt ihre Farbe zur Zeile.
    private func zeichne(_ teil: Depotflaeche.Teil, _ schrift: Kachelschrift?) -> some View {
        let form = RoundedRectangle(cornerRadius: 4, style: .continuous)
        return form.fill(DepotView.farbe(teil.id))
            .overlay(alignment: .topLeading) {
                if let schrift {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(schrift.text.festeStriche).font(.custom("Figtree-SemiBold", fixedSize: schrift.punkt))
                            .fixedSize(horizontal: false, vertical: true)
                        if schrift.mitAnteil { Text(teil.anteil.prozent).font(.custom("Figtree-Medium", fixedSize: schrift.punkt)).monospacedDigit().fixedSize() }
                    }
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(Self.aufKachel(teil.id))
                    .padding(.horizontal, Kachelschrift.seite).padding(.vertical, Kachelschrift.oben)
                }
            }
            .overlay { if gewaehlt == teil.id { form.strokeBorder(stil.tinte, lineWidth: 3) } }
    }

    // MARK: Liste

    private struct Zeile: Identifiable {
        let id: Int
        let position: Position
        let name: String
        let betrag: String
        let bezahlt: Double?
    }

    private var zeilen: [Zeile] {
        var liste: [Zeile] = []
        for (rang, p) in sortiert.enumerated() {
            let isin = p.isin.uppercased()
            guard alleOffen || rang < Depotflaeche.hoechstens || isin == geaendert else { continue }
            liste.append(Zeile(id: rang, position: p, name: namen[isin] ?? p.name, betrag: DepotView.zeilenWert(p, einzige: sortiert.count == 1),
                               bezahlt: Depotflaeche.bezahlt(p.daten, ohne: ohne)))
        }
        return liste
    }

    private var liste: some View {
        let zeilen = self.zeilen
        let gesamt: Double = sortiert.reduce(0) { $0 + $1.wert }
        let breite: CGFloat = Geraet.breite - 2 * stil.rand
        // Farbmarke 18, dreimal 8 Abstand, Pfeil 12: 24 schmaler als die Ränder, mit denen `untereinander` rechnet.
        let unter: Bool = gross || PositionsZeile.untereinander(zeilen.map { (name: $0.name, betrag: $0.betrag) }, breite: breite + 24, mitStrich: true, massstab: massstab)
        let rest = sortiert.count - zeilen.count
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(zeilen) { zeile in
                NavigationLink { PositionView(position: zeile.position) } label: { inhalt(zeile, unter: unter, gesamt: gesamt) }
                    .buttonStyle(.plain)
                    .zeilenkante()
            }
            if rest > 0, !alleOffen { restZeile(rest).zeilenkante() }
        }
    }

    private func inhalt(_ zeile: Zeile, unter: Bool, gesamt: Double) -> some View {
        let neu: Bool = geaendert != nil && zeile.position.isin.uppercased() == geaendert
        let hell: Bool = neu || gewaehlt == min(zeile.id, Depotflaeche.hoechstens)
        let zusatz: String? = neu && bestand != nil ? bestand : zeile.bezahlt == nil ? T("flaeche.ohne.kurz") : nil
        let anordnung = unter ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        return HStack(spacing: 8) {
            if sortiert.count > 1 { Farbmarke(rang: zeile.id) }
            anordnung {
                VStack(alignment: .leading, spacing: 1) {
                    Text(zeile.name.festeStriche).font(stil.text).foregroundStyle(stil.tinte)
                    if let zusatz { Text(zusatz).font(stil.notiz).monospacedDigit().foregroundStyle(stil.gedaempft) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(zeile.betrag).font(stil.textStark).monospacedDigit().foregroundStyle(stil.tinte).fixedSize()
            }
            Pfeil()
        }
        .padding(.vertical, eng ? 4 : 5)
        .frame(minHeight: zeilenHoehe)
        // Hinterlegt bis in den Seitenrand, damit der Text auf seiner Kante bleibt.
        .background { RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous).fill(stil.akzentHell).padding(.horizontal, -8).opacity(hell ? 1 : 0) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(vorgelesen(zeile, zusatz: zusatz, gesamt: gesamt))
    }

    private func vorgelesen(_ zeile: Zeile, zusatz: String?, gesamt: Double) -> String {
        let anteil: Double = gesamt > 0 ? zeile.position.wert * 100 / gesamt : 0
        var teile: [String] = [zeile.name, zeile.betrag, T("position.share", anteil.prozent)]
        if let zusatz { teile.append(zusatz) }
        if !verborgen, let bezahlt = zeile.bezahlt { teile.append(T("depot.diff", VerkaufteView.mitVorzeichen(zeile.position.wert - bezahlt))) }
        return teile.joined(separator: ", ")
    }

    private func restZeile(_ rest: Int) -> some View {
        let hell: Bool = gewaehlt == Depotflaeche.hoechstens
        return Button { withAnimation(ruhig ? .easeOut(duration: 0.2) : .snappy) { alleOffen = true } } label: {
            HStack(spacing: 8) {
                Farbmarke(rang: Depotflaeche.hoechstens)
                Text(Anzahl.text(rest, "depot.more")).font(stil.textStark).foregroundStyle(stil.akzent)
                Spacer(minLength: 0)
                Text(sortiert.suffix(rest).reduce(0) { $0 + $1.wert }.geld).font(stil.textStark).monospacedDigit().foregroundStyle(stil.tinte)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Pfeil(nach: .unten, farbe: stil.akzent)
            }
            .frame(minHeight: zeilenHoehe)
            .background { RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous).fill(stil.akzentHell).padding(.horizontal, -8).opacity(hell ? 1 : 0) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("weiterePositionen")
    }
}

/// Die Farbe der Kachel vor jedem Namen; ab der sechsten Position das Grau des gemeinsamen Rests.
struct Farbmarke: View {
    let rang: Int
    @ScaledMetric(relativeTo: .body) private var mass: CGFloat = 18

    var body: some View {
        let seite: CGFloat = min(mass, 30)
        RoundedRectangle(cornerRadius: 4, style: .continuous).fill(DepotView.farbe(rang))
            .frame(width: seite, height: seite)
            .accessibilityHidden(true)
    }
}

/// Was auf einer Kachel steht: am liebsten der ganze Name mit dem Anteil, sonst ein Kurzname, den man versteht (`Kachelname`), sonst nichts.
/// Nie unter 12 Punkt, nie abgeschnitten, nie mitten im Wort oder am Bindestrich geteilt.
struct Kachelschrift: Equatable {
    static let seite: CGFloat = 9
    static let oben: CGFloat = 7
    static let kleinste: CGFloat = 12
    /// Luft beim Messen: iOS setzt manchmal etwas breiter, als es misst.
    static let luft: CGFloat = 1.06

    let text: String
    let punkt: CGFloat
    let mitAnteil: Bool

    /// `ganz`: nur der ganze Name gilt („7 weitere“). `nil`: Auf der Kachel hat nichts Platz.
    static func passend(_ name: String, _ kachel: CGSize, ganz: Bool = false) -> Kachelschrift? {
        let namen: [String] = ganz ? [name] : Kachelname.auswahl(name)
        for (rang, text) in namen.enumerated() {
            let groessen: [CGFloat] = rang == 0 ? [17, 15, 13] : [15, 13, kleinste]
            if let schrift = mitZahl(text, groessen, kachel) { return schrift }
        }
        let breite: CGFloat = kachel.width - 2 * seite, platz: CGFloat = kachel.height - 2 * oben
        for text in namen {
            for punkt in [13, kleinste] as [CGFloat] {
                guard let mass = umbruch(text, punkt, breite), mass.hoehe <= platz else { continue }
                return Kachelschrift(text: text, punkt: punkt, mitAnteil: false)
            }
        }
        return nil
    }

    /// Lieber etwas kleiner in zwei Zeilen als groß in dreien.
    private static func mitZahl(_ text: String, _ groessen: [CGFloat], _ kachel: CGSize) -> Kachelschrift? {
        let breite: CGFloat = kachel.width - 2 * seite, platz: CGFloat = kachel.height - 2 * oben
        for hoechstens in [2, 9] {
            for punkt in groessen {
                guard weite("88,8 %", punkt) <= breite, let mass = umbruch(text, punkt, breite), mass.zeilen <= hoechstens else { continue }
                if mass.hoehe + punkt * 1.25 + 1 <= platz { return Kachelschrift(text: text, punkt: punkt, mitAnteil: true) }
            }
        }
        return nil
    }

    /// Breite in einer Zeile, mit Luft.
    static func weite(_ text: String, _ punkt: CGFloat) -> CGFloat {
        let schrift: UIFont = Stil.gleicheZiffern(Stil.uiSchrift(.figtree, .semibold, punkt))
        return (text as NSString).size(withAttributes: [.font: schrift]).width * luft
    }

    /// Zeilen und Höhe des umbrochenen Texts; `nil`, wenn ein Wort nicht in die Breite passt. Umgebrochen wird nur an Leerzeichen.
    private static func umbruch(_ text: String, _ punkt: CGFloat, _ breite: CGFloat) -> (zeilen: Int, hoehe: CGFloat)? {
        guard breite > 0, !text.isEmpty else { return nil }
        var zeilen = 1
        var zeile = ""
        for teil in text.split(separator: " ") {
            let wort = String(teil)
            if weite(wort, punkt) > breite { return nil }
            let laenger: String = zeile.isEmpty ? wort : zeile + " " + wort
            if weite(laenger, punkt) > breite {
                zeilen += 1
                zeile = wort
            } else {
                zeile = laenger
            }
        }
        let zeilenHoehe: CGFloat = Stil.uiSchrift(.figtree, .semibold, punkt).lineHeight
        return (zeilen, (zeilenHoehe * CGFloat(zeilen)).rounded(.up))
    }
}

/// Namen für eine Kachel, der beste zuerst: „Münchener Rück AG“, „Münchener Rück“, „Munich Re“. Nie nur das erste Wort („Münchener“, „iShares“).
enum Kachelname {
    private static let rechtsformen: Set<String> = [
        "ag", "se", "kg", "kgaa", "gmbh", "co", "inc", "corp", "corporation", "plc", "ltd", "nv", "sa", "spa", "ab", "asa", "oyj", "&"
    ]
    /// Hier beginnt bei Fonds der Index, nach dem man sie kennt; davor steht nur der Anbieter.
    private static let indizes: Set<String> = ["msci", "ftse", "s&p", "euro", "stoxx", "dax", "mdax", "tecdax", "nasdaq", "nasdaq-100", "dow"]
    /// Wie sich das Unternehmen selbst kurz nennt.
    private static let marken: [String: String] = ["münchener rück": "Munich Re", "deutsche telekom": "Telekom"]

    private static func form(_ wort: String) -> String { wort.lowercased().replacingOccurrences(of: ".", with: "") }

    static func auswahl(_ name: String) -> [String] {
        let worte: [String] = name.split(separator: " ").map(String.init)
        guard !worte.isEmpty else { return [] }
        var kern = worte
        while kern.count > 1, let letztes = kern.last, rechtsformen.contains(form(letztes)) { kern.removeLast() }
        // Die Rechtsform steht nie allein in einer Zeile.
        let zusatz: [String] = Array(worte.dropFirst(kern.count))
        let kurz: String = kern.joined(separator: " ")
        var namen: [String] = [kurz]
        if !zusatz.isEmpty { namen.insert(kurz + "\u{00A0}" + zusatz.joined(separator: "\u{00A0}"), at: 0) }
        if let i = kern.firstIndex(where: { indizes.contains($0.lowercased()) }), i > 0, i < kern.count - 1 {
            namen.append(kern[i...].joined(separator: " "))
        }
        if let marke = marken[kurz.lowercased()] { namen.append(marke) }
        return namen
    }
}

/// Die Anordnung, bei der die meisten Kacheln ihren Namen tragen.
struct Kachelplan {
    let kacheln: [Depotflaeche.Kachel]
    let schriften: [Int: Kachelschrift]

    /// Jeder Name zählt zehnfach, der Anteil daneben einfach.
    private var punkte: Int { schriften.values.reduce(0) { $0 + ($1.mitAnteil ? 11 : 10) } }

    static func bester(_ flaeche: Depotflaeche, _ groesse: CGSize) -> Kachelplan {
        var bester = Kachelplan(kacheln: [], schriften: [:])
        for streckung in [1.6, 2, 1.3, 2.6, 1] as [CGFloat] {
            let kacheln: [Depotflaeche.Kachel] = flaeche.kacheln(groesse, streckung: streckung)
            var schriften: [Int: Kachelschrift] = [:]
            for (teil, kachel) in zip(flaeche.teile, kacheln) {
                schriften[teil.id] = Kachelschrift.passend(teil.name, kachel.feld.size, ganz: teil.id == Depotflaeche.hoechstens)
            }
            let plan = Kachelplan(kacheln: kacheln, schriften: schriften)
            if bester.kacheln.isEmpty || plan.punkte > bester.punkte { bester = plan }
            if schriften.count == kacheln.count, schriften.values.allSatisfy(\.mitAnteil) { break }
        }
        return bester
    }
}

private extension View {
    /// Setzt eine Kachel an ihre Stelle im Bild.
    func lage(_ r: CGRect) -> some View { frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY) }
}
