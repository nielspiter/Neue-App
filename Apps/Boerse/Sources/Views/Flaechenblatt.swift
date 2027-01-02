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
            ScrollView { inhalt().merktRollen($gerollt) }
                .coordinateSpace(name: Rollraum.name)
                .fotoUnten()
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

/// Das Depot als Flächen und die Positionen darunter. Tipp auf eine Säule hebt ihre Zeile hervor.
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

    /// Hellblau „mehr als bezahlt“; im Dunkeln heller als jede Säule, damit es sich abhebt.
    static let mehrFarbe = Stil.farbe(0x55D3E6, 0xC9F1F8)

    /// Schrift auf der Säule, überall mindestens 4,5 : 1.
    static func aufSaeule(_ rang: Int) -> Color {
        switch rang {
        case 0, 1: return Stil.farbe(0xFFFFFF, 0x000000)
        case 2, 3: return Stil.farbe(0x0C1A1E, 0x000000)
        default: return Stil.farbe(0x0C1A1E, 0xFFFFFF)
        }
    }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }
    private var restZahl: Int { max(0, sortiert.count - Depotflaeche.hoechstens) }
    private var flaeche: Depotflaeche {
        Depotflaeche(sortiert.map(\.daten), namen: namen, ohne: ohne, rest: Anzahl.text(restZahl, "depot.more"))
    }

    var body: some View {
        let flaeche = self.flaeche
        return VStack(alignment: .leading, spacing: 0) {
            if flaeche.lohnt {
                diagramm(flaeche)
                Text(unterschrift(flaeche))
                    .font(stil.notiz).monospacedDigit()
                    .foregroundStyle(gewaehlt == nil ? stil.gedaempft : stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                    .nebenbei()
                    .padding(.top, eng ? 4 : 8)
                    .accessibilityHidden(true)
            } else {
                Linie()
            }
            liste.padding(.top, flaeche.lohnt && !eng ? 10 : 4)
        }
    }

    // MARK: Diagramm

    /// Niedrige iPhones: Kopf, Flächen und fünf Zeilen stehen so eng, dass auch „9 Belege …“ noch ganz über der Menüleiste steht.
    private var eng: Bool { Geraet.klein && !gross }
    private var zeilenHoehe: CGFloat { eng ? 44 : 46 }
    /// Höhe der Säulen; darunter kommt die Reihe mit ihren Nummern.
    private var hoehe: CGFloat { eng ? 112 : gross ? 150 : 206 }
    private static let nummernHoehe: CGFloat = 20
    /// „bezahlt“ steht rechts neben der Linie; mit verborgenen Beträgen gibt es keine.
    private static let wortSchrift: Font = Stil.schrift(.figtree, .semibold, 14, .subheadline)
    private var wortBreite: CGFloat {
        guard !verborgen else { return 0 }
        let weite: CGFloat = (T("flaeche.bezahlt") as NSString).size(withAttributes: [.font: Stil.uiSchrift(.figtree, .semibold, 14)]).width
        return weite.rounded(.up) + 14
    }

    private func diagramm(_ flaeche: Depotflaeche) -> some View {
        GeometryReader { geo in
            let platz = CGSize(width: geo.size.width, height: max(1, geo.size.height - Self.nummernHoehe))
            let breite: CGFloat = max(1, platz.width - wortBreite)
            let felder = flaeche.felder(breite: breite, hoehe: platz.height, verborgen: verborgen)
            ZStack(alignment: .topLeading) {
                ForEach(felder) { feld in
                    if let saeule = flaeche.saeulen.first(where: { $0.id == feld.id }) {
                        zeichne(feld, saeule)
                            .opacity(gewaehlt == nil || gewaehlt == feld.id ? 1 : 0.4)
                    }
                }
                if !verborgen, flaeche.saeulen.contains(where: { $0.bezahlt != nil }) { bezahltLinie(flaeche, felder, platz) }
                nummern(felder, breite: breite).offset(y: platz.height)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { ort in
                guard let neu = Depotflaeche.treffer(felder, x: ort.x) else { return }
                withAnimation(ruhig ? nil : .easeOut(duration: 0.2)) { gewaehlt = gewaehlt == neu ? nil : neu }
            }
        }
        .frame(height: hoehe + Self.nummernHoehe)
        // Die Zeilen darunter nennen jede Position mit Wert, Anteil und Unterschied.
        .accessibilityElement()
        .accessibilityLabel(legende(flaeche))
        .accessibilityIdentifier("depotflaeche")
        .onAppear {
            // Nur für Bildschirmfotos: `-shotSaeule 3` wählt eine Säule.
            guard Foto.an, let i = UserDefaults.standard.string(forKey: "shotSaeule").flatMap({ Int($0) }) else { return }
            gewaehlt = i
        }
    }

    @ViewBuilder
    private func zeichne(_ feld: Depotflaeche.Feld, _ saeule: Depotflaeche.Saeule) -> some View {
        let farbe = DepotView.farbe(feld.id)
        if saeule.lage == .ohneKaufpreis, !verborgen {
            Schraffur().stroke(farbe, lineWidth: 2)
                .background(stil.karte)
                .clipShape(Rectangle())
                .overlay { Rectangle().strokeBorder(farbe, lineWidth: 1.5) }
                .lage(feld.grund)
        } else {
            Rectangle().fill(farbe).lage(feld.grund)
        }
        if let mehr = feld.mehr { Rectangle().fill(Self.mehrFarbe).lage(mehr) }
        if let fehlt = feld.fehlt {
            Rectangle().fill(stil.karte)
                .overlay { Rectangle().strokeBorder(stil.pfeil, style: StrokeStyle(lineWidth: 1, dash: [3, 3])) }
                .lage(fehlt)
        }
        if let wort = Self.kurzwort(saeule.name, breite: feld.grund.width), !gross, feld.id < Depotflaeche.hoechstens,
           verborgen || saeule.lage != .ohneKaufpreis, feld.grund.height >= 30 {
            Text(wort)
                .font(Self.saeulenSchrift).foregroundStyle(Self.aufSaeule(feld.id))
                .lineLimit(1).fixedSize()
                .padding(.leading, 8).padding(.bottom, 8)
                .frame(width: feld.grund.width, height: feld.grund.height, alignment: .bottomLeading)
                .offset(x: feld.grund.minX, y: feld.grund.minY)
        }
    }

    /// Unter jeder Säule dieselbe Nummer wie vor ihrer Zeile; der gemeinsame Rest hat ein Plus.
    private func nummern(_ felder: [Depotflaeche.Feld], breite: CGFloat) -> some View {
        let mitten: [CGFloat] = Depotflaeche.nummernLagen(felder, breite: breite)
        return ZStack(alignment: .topLeading) {
            ForEach(Array(zip(felder, mitten)), id: \.0.id) { feld, mitte in
                Text(Depotflaeche.nummer(feld.id))
                    .font(Self.saeulenSchrift).foregroundStyle(gewaehlt == nil || gewaehlt == feld.id ? stil.tinte : stil.gedaempft)
                    .frame(width: Depotflaeche.nummernBreite, height: Self.nummernHoehe, alignment: .bottom)
                    .offset(x: mitte - Depotflaeche.nummernBreite / 2)
            }
        }
    }

    /// Feste Größe: Das Wort steht nur da, wo es ganz auf die Säule passt; die Liste nennt jede Position in der eingestellten Größe.
    private static let saeulenSchrift: Font = .custom("Figtree-SemiBold", fixedSize: 13)

    /// Das erste Wort des Namens, wenn es auf die Säule passt, sonst `nil`: Dann führt die Nummer zu ihrer Zeile.
    static func kurzwort(_ name: String, breite: CGFloat) -> String? {
        guard let wort = name.split(separator: " ").first.map(String.init) else { return nil }
        let weite: CGFloat = (wort as NSString).size(withAttributes: [.font: Stil.uiSchrift(.figtree, .semibold, 13)]).width
        return weite + 14 <= breite ? wort : nil
    }

    /// Die Linie „bezahlt“ überspannt nur Säulen mit bekanntem Kaufpreis.
    private func bezahltLinie(_ flaeche: Depotflaeche, _ felder: [Depotflaeche.Feld], _ g: CGSize) -> some View {
        let y: CGFloat = flaeche.linie(hoehe: g.height)
        let bekannt: Set<Int> = Set(flaeche.saeulen.filter { $0.bezahlt != nil }.map(\.id))
        let letztes: Int? = felder.last?.id
        return ZStack(alignment: .topLeading) {
            ForEach(felder.filter { bekannt.contains($0.id) }) { feld in
                Rectangle().fill(stil.tinte)
                    .frame(width: feld.grund.width + (feld.id == letztes ? 6 : Depotflaeche.fuge), height: 2.5)
                    .offset(x: feld.links, y: y - 1.25)
            }
            Text(T("flaeche.bezahlt"))
                .font(Self.wortSchrift).foregroundStyle(stil.tinte)
                .dynamicTypeSize(.large)
                .lineLimit(1).fixedSize()
                .frame(width: g.width, height: 18, alignment: .trailing)
                .offset(y: max(0, y - 9))
        }
    }

    // MARK: Text unter dem Diagramm

    private func unterschrift(_ flaeche: Depotflaeche) -> String {
        guard let s = flaeche.saeulen.first(where: { $0.id == gewaehlt }) else { return legende(flaeche) }
        if verborgen {
            let gesamt: Double = flaeche.saeulen.reduce(0) { $0 + $1.wert }
            return s.name + ": " + T("position.share", (gesamt > 0 ? s.wert * 100 / gesamt : 0).prozent)
        }
        if let bezahlt = s.bezahlt { return T("flaeche.gewaehlt", s.name, s.wert.geld, bezahlt.geld) }
        return T("flaeche.gewaehlt.ohne", s.name, s.wert.geld)
    }

    /// Erklärt nur, was wirklich zu sehen ist.
    private func legende(_ flaeche: Depotflaeche) -> String {
        guard !verborgen else { return T("flaeche.verborgen") }
        var saetze: [String] = [T("flaeche.wert")]
        if flaeche.enthaelt(.mehr) { saetze.append(T("flaeche.mehr")) }
        if flaeche.enthaelt(.weniger) { saetze.append(T("flaeche.weniger")) }
        if flaeche.enthaelt(.ohneKaufpreis) { saetze.append(T("flaeche.ohne")) }
        return saetze.joined(separator: " ")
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
        // Marke 18, dreimal 8 Abstand, Pfeil 12: 24 schmaler als die Ränder, mit denen `untereinander` rechnet.
        let unter: Bool = gross || PositionsZeile.untereinander(zeilen.map { (name: $0.name, betrag: $0.betrag) }, breite: breite + 24, mitStrich: true, massstab: massstab)
        let rest = sortiert.count - zeilen.count
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(zeilen) { zeile in
                NavigationLink { PositionView(position: zeile.position) } label: { inhalt(zeile, unter: unter, gesamt: gesamt) }
                    .buttonStyle(.plain)
            }
            if rest > 0, !alleOffen { restZeile(rest) }
        }
    }

    private func inhalt(_ zeile: Zeile, unter: Bool, gesamt: Double) -> some View {
        let neu: Bool = geaendert != nil && zeile.position.isin.uppercased() == geaendert
        let hell: Bool = neu || gewaehlt == min(zeile.id, Depotflaeche.hoechstens)
        let zusatz: String? = neu && bestand != nil ? bestand : zeile.bezahlt == nil ? T("flaeche.ohne.kurz") : nil
        let anordnung = unter ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        return HStack(spacing: 8) {
            Nummernmarke(rang: zeile.id, hohl: zeile.bezahlt == nil && !verborgen)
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
                Nummernmarke(rang: Depotflaeche.hoechstens)
                Text(Anzahl.text(rest, "depot.more")).font(stil.textStark).foregroundStyle(stil.akzent)
                Spacer(minLength: 0)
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

/// Die Nummer der Säule vor jedem Namen, in der Farbe der Säule. `hohl`: Der Kaufpreis fehlt, die Säule ist schraffiert. Ab der sechsten
/// Position ein Plus wie unter dem gemeinsamen Rest.
struct Nummernmarke: View {
    let rang: Int
    var hohl = false
    @ScaledMetric(relativeTo: .body) private var mass: CGFloat = 18

    private var rest: Bool { rang >= Depotflaeche.hoechstens }

    var body: some View {
        let form = RoundedRectangle(cornerRadius: 4, style: .continuous)
        let seite: CGFloat = min(mass, 30)
        let leer: Bool = hohl || rest
        Text(Depotflaeche.nummer(rang))
            .font(.custom("Figtree-SemiBold", fixedSize: seite * 0.68))
            .foregroundStyle(leer ? stil.tinte : Flaechenblatt.aufSaeule(rang))
            .frame(width: seite, height: seite)
            .background { form.fill(leer ? stil.karte : DepotView.farbe(rang)) }
            .overlay { if leer { form.strokeBorder(rest ? stil.pfeil : DepotView.farbe(rang), lineWidth: 1.5) } }
            .accessibilityHidden(true)
    }
}

/// Schräge Linien über die ganze Fläche.
struct Schraffur: Shape {
    var abstand: CGFloat = 8

    func path(in r: CGRect) -> Path {
        var p = Path()
        var x: CGFloat = r.minX - r.height
        while x < r.maxX {
            p.move(to: CGPoint(x: x, y: r.maxY))
            p.addLine(to: CGPoint(x: x + r.height, y: r.minY))
            x += abstand
        }
        return p
    }
}

private extension View {
    /// Setzt eine Fläche an ihre Stelle im Diagramm.
    func lage(_ r: CGRect) -> some View { frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY) }
}
