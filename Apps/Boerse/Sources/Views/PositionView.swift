import SwiftUI
import SwiftData

/// Eine Position: Wert, Rechnung und Anteil, dann die Belege, aus denen der Bestand entstand, und was bezahlt wurde.
/// Was für ein Wertpapier das ist und die Angaben zum Nachtragen folgen am Ende.
struct PositionView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Bindable var position: Position
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Query(sort: \Buchung.datum, order: .reverse) private var alleBuchungen: [Buchung]
    @Query private var positionen: [Position]
    @State private var loeschenFragen = false
    @State private var herkunft: Herkunft?
    @State private var ganzErklaert = false
    @State private var alleBelege = false

    private var buchungsDaten: [BuchungsDaten] { alleBuchungen.map(\.daten) }

    /// Schritte des Bestands, neueste oben, und was darunter stehen darf.
    private struct Entstehung {
        let verlauf: Rechner.BestandsEntstehung
        let schritte, sichtbar: [Rechner.BestandsSchritt]
        let fehlt: Double?
        let weg: Depotblatt.Bestandsweg
    }

    private var geschichte: Entstehung {
        let verlauf = Rechner.bestandsEntstehung(buchungsDaten, isin: position.isin)
        let schritte = Array(verlauf.schritte.reversed())
        let sichtbar = alleBelege ? schritte : Self.zuerst(schritte)
        let fehlt = Rechner.fehlendeKaeufe(buchungsDaten)[position.isin.uppercased()]
        let weg = fehlt == nil ? Depotblatt.bestandsweg(schritte, sichtbar: sichtbar.count, stueck: position.stueck, einstand: position.einstand)
                               : Depotblatt.Bestandsweg()
        return Entstehung(verlauf: verlauf, schritte: schritte, sichtbar: sichtbar, fehlt: fehlt, weg: weg)
    }

    var body: some View {
        let g = geschichte
        return RollSeite {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    kopf(markiert: g.weg.summe)
                    entstehung(g).padding(.trailing, schriftgroesse.isAccessibilitySize ? 0 : Bandform.platz).padding(.top, 20)
                }
                .backgroundPreferenceValue(Bandanker.self) { anker in
                    GeometryReader { geo in
                        if let start = anker[.start], let summe = anker[.summe] {
                            Bestandsband(start: geo[start], summe: geo[summe], rand: geo.size.width, mitWeg: !schriftgroesse.isAccessibilitySize)
                        }
                    }
                }
                wasHabeIchBezahlt(g).padding(.top, 24)
                wasIstDas.padding(.top, 24)
                VStack(alignment: .leading, spacing: 0) {
                    NavigationLink {
                        PositionAngabenView(position: position, onLeer: { dismiss() })
                    } label: {
                        DepotZeile(titel: T("position.more"))
                    }
                    .buttonStyle(.plain)
                    Linie()
                    Button { loeschenFragen = true } label: {
                        Text(T("position.delete")).font(stil.reihe).foregroundStyle(stil.minus)
                            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 16)
            }
            .textGrenze()
            .padding(.horizontal, stil.rand)
            .padding(.bottom, 24)
        }
        .grundFlaeche()
        .unterseite()
        .sheet(item: $herkunft) { BelegBlatt(herkunft: $0).fotoBlatt() }
        // Nur für Bildschirmfotos: `-shotOpen positionswert` tippt die große Zahl an.
        .task { await FotoZiel.shared.oeffneBlatt("positionswert") { herkunft = $0 ? kursHerkunft : nil } }
        .confirmationDialog(T("position.delete.confirm"), isPresented: $loeschenFragen, titleVisibility: .visible) {
            Button(T("position.delete"), role: .destructive) {
                let weg = position
                dismiss()
                // Erst nach dem Zurückgehen löschen, damit die Ansicht nichts Gelöschtes mehr liest.
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    Zuruecknahme.shared.biete(T("position.deleted"), Verbuchung.loesche(weg, in: context))
                }
            }
        }
    }

    // MARK: Teile

    private func kopf(markiert: Bool) -> some View {
        let kurz = Kurzname.teile(position.name).name
        let gesamt = Rechner.depotwert(positionen.map(\.daten))
        return VStack(alignment: .leading, spacing: 0) {
            Titel(kurz.festeStriche, rang: .abschnitt)
                .accessibilityLabel(kurz)
            // Bei größter Schrift bleibt oben Platz für den Bestand; die Kennung steht dann unter „Angaben und Buchungen“.
            if !schriftgroesse.isAccessibilitySize {
                Text((Kurzname.zusatz(position.name) ?? position.art.titel) + "\u{00A0}· " + position.isin)
                    .font(stil.zeile)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 1)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(position.wert.geld)
                    .font(betraegeAus ? stil.depotwertPunkte : stil.depotwert)
                    .foregroundStyle(stil.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .markerStreifen(da: herkunft == nil)
                // Die Stückzahl steht rechts, weil dort der Marker zu den Belegen hinunterläuft. Umbrechen darf die Zeile nur nach dem Punkt.
                FlexZeile(abstand: 8) {
                    Text((T("field.price") + " " + position.letzterKurs.geld).zusammen + "\u{00A0}· "
                         + T("depot.asof", position.kursStand.local(date: .numeric, time: .omitted)).zusammen)
                        .fixedSize(horizontal: false, vertical: true)
                    if !schriftgroesse.isAccessibilitySize {
                        Spacer(minLength: 8)
                        // Vor der Rundung des Bands: 10 vor dem Ende der Liste.
                        stueckzahl(markiert).padding(.trailing, Bandform.platz + 10)
                    }
                }
                .font(stil.zeile)
                .monospacedDigit()
                .foregroundStyle(stil.gedaempft)
                .nebenbei()
            }
            .accessibilityElement(children: .combine)
            .herkunftAntippbar(hinweis: T("depot.sum.hint")) { herkunft = kursHerkunft }
            .padding(.top, 13)
            if gesamt > 0 {
                Text(T("position.share", (position.wert * 100 / gesamt).prozent))
                    .font(stil.zeile)
                    .monospacedDigit()
                    .foregroundStyle(stil.gedaempft)
                    .nebenbei()
                    .padding(.top, 2)
            }
            if schriftgroesse.isAccessibilitySize { stueckzahl(markiert).nebenbei().padding(.top, 4) }
        }
    }

    private func stueckzahl(_ markiert: Bool) -> some View {
        Text(Stueckzahl.text(position.stueck))
            .font(stil.zeileStark).monospacedDigit().foregroundStyle(stil.tinte).fixedSize()
            .anchorPreference(key: Bandanker.self, value: .bounds) { markiert ? [.start: $0] : [:] }
    }

    /// Kurz und zuletzt: zwei Zeilen, der Rest mit einem Tipp.
    private var wasIstDas: some View {
        let ausschuettend = Rechner.ausschuettend(name: position.name, art: position.art, isin: position.isin, buchungen: buchungsDaten)
        let text = position.art.erklaerung + (ausschuettend ? " " + T("position.distributing") : "")
        return VStack(alignment: .leading, spacing: 4) {
            Marke(T("position.what.title"))
            Text(text)
                .font(stil.text)
                .foregroundStyle(stil.tinte)
                .lineLimit(ganzErklaert ? nil : 2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(text)
            Button(T(ganzErklaert ? "common.less" : "common.more")) { ganzErklaert.toggle() }
                .font(stil.textStark)
                .foregroundStyle(stil.akzent)
                .frame(minHeight: 44)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Käufe, Verkäufe und Kapitalmaßnahmen als Belegliste, neueste oben. Kurs und Gebühr stehen im Beleg dahinter.
    private func entstehung(_ g: Entstehung) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Marke(T("position.history.title")).padding(.bottom, 9)
            if let fehlt = g.fehlt {
                Label(T("holding.missing", position.name, fehlt.eingabe), systemImage: "exclamationmark.circle")
                    .font(stil.text)
                    .foregroundStyle(stil.pruefen)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 10)
            }
            if g.schritte.isEmpty {
                Text(T("position.history.none")).font(stil.notiz).foregroundStyle(stil.gedaempft)
            }
            ForEach(Array(g.sichtbar.enumerated()), id: \.offset) { eintrag in
                schrittZeile(eintrag.element)
            }
            if g.weg.summe { summenZeile(g) }
            if g.sichtbar.count < g.schritte.count {
                Linie(farbe: stil.papierRand)
                Button { alleBelege = true } label: {
                    HStack(spacing: 8) {
                        Text(T("slips.all", String(g.schritte.count))).font(stil.reiheStark).foregroundStyle(stil.akzent)
                        Spacer(minLength: 0)
                        Pfeil(nach: .unten, farbe: stil.akzent)
                    }
                    .frame(minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if abs(position.stueck - g.verlauf.bestand) > 0.000_1, !g.schritte.isEmpty {
                Text(T("position.history.gap", g.verlauf.bestand.eingabe))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
        }
    }

    /// Bis vier Schritte alle, sonst die neuesten drei.
    static func zuerst<Schritt>(_ schritte: [Schritt]) -> [Schritt] { schritte.count > 4 ? Array(schritte.prefix(3)) : schritte }

    /// „= 85 Stück · 9.180,00 €“ unter den Schritten, mit demselben Marker wie die Stückzahl oben.
    private func summenZeile(_ g: Entstehung) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Linie(farbe: stil.papierRand)
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 8) {
                    FlexZeile {
                        Text("= " + Stueckzahl.text(position.stueck)).fixedSize(horizontal: false, vertical: true)
                        FlexLuecke()
                        if let betrag = g.weg.betrag { Text(betrag.geld).fixedSize() }
                    }
                    .font(stil.reiheStark)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                    .anchorPreference(key: Bandanker.self, value: .bounds) { [.summe: $0] }
                    // Direkt unter dem Betrag, was er ist: Oben steht der heutige Wert, hier das Bezahlte.
                    if g.weg.betrag != nil {
                        Text(Self.bezahlt(g.verlauf.gebuehrenImEinstand, nachVerkauf: Self.mitVerkauf(g.schritte)))
                            .font(stil.notiz).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true).nebenbei()
                            .frame(maxWidth: .infinity, alignment: schriftgroesse.isAccessibilitySize ? .leading : .trailing)
                    }
                }
                // Hält den Betrag genau unter den Beträgen der Belege; der Pfeil selbst fehlt, hier öffnet sich nichts.
                Pfeil().hidden()
            }
            .padding(.top, 15)
            .padding(.bottom, 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(["= " + Stueckzahl.text(position.stueck), g.weg.betrag?.geld,
                             g.weg.betrag == nil ? nil : Self.bezahlt(g.verlauf.gebuehrenImEinstand, nachVerkauf: Self.mitVerkauf(g.schritte))].compactMap { $0 }.joined(separator: ", "))
    }

    /// „bezahlt, mit 11,30 € Gebühren“, ohne Gebühren nur „bezahlt“. Nach einem Verkauf ist es nur noch der Teil für die Stücke, die noch da sind:
    /// „Anschaffungswert, mit 9,97 € Gebühren“.
    static func bezahlt(_ gebuehren: Double, nachVerkauf: Bool = false) -> String {
        if nachVerkauf { return gebuehren > 0 ? T("position.cost.sum", gebuehren.geld) : T("position.cost") }
        return gebuehren > 0 ? T("position.paid.sum", gebuehren.geld) : T("position.paid.only")
    }

    static func mitVerkauf(_ schritte: [Rechner.BestandsSchritt]) -> Bool { schritte.contains { $0.art == .verkauf } }

    /// Betrag eines Schritts: Was ein Verkauf einbrachte, trägt ein Plus.
    static func schrittBetrag(_ art: BuchungsArt, _ wert: Double) -> String? {
        guard wert > 0 else { return nil }
        return art == .verkauf ? VerkaufteView.mitVorzeichen(wert) : wert.geld
    }

    private func schrittZeile(_ schritt: Rechner.BestandsSchritt) -> some View {
        let stueck = Stueckzahl.text(schritt.aenderung, vorzeichen: schritt.aenderung >= 0 ? "+ " : "− ")
        let tag = schritt.datum.local(date: .numeric, time: .omitted)
        let art = Self.art(schritt)
        // Derselbe Betrag wie unter „Belege“: was laut Beleg abging oder gutgeschrieben wurde, beim Verkauf also nach Steuern.
        let wert = buchung(zu: schritt).map(Depotblatt.ausmachend) ?? schritt.betrag
        let betrag = Self.schrittBetrag(schritt.art, wert)
        return BelegListenZeile(titel: stueck, zusatz: [tag, art].compactMap { $0 }.joined(separator: "\u{00A0}· "), betrag: betrag, eingang: schritt.art == .verkauf)
            .herkunftAntippbar { zeige(schritt) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([schritt.art.titel, schritt.datum.local(date: .long, time: .omitted), stueck, betrag].compactMap { $0 }.joined(separator: ", "))
            .accessibilityHint(T("source.hint"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { zeige(schritt) }
    }

    /// `nil` beim gewöhnlichen Kauf: Das sagt schon das Plus.
    static func art(_ schritt: Rechner.BestandsSchritt) -> String? {
        switch schritt.art {
        case .kauf: return nil
        case .verkauf: return T("position.sold.received")
        default: return schritt.art.titel + "\u{00A0}· " + T("field.pieces.after") + " " + schritt.bestand.eingabe
        }
    }

    /// „Was habe ich bezahlt?“: Anschaffungswert mit Gebühren, Unterschied zu heute, Ausschüttungen.
    /// Steht der Anschaffungswert schon als Summe unter den Belegen, geht es hier nur noch darum, was daraus wurde.
    private func wasHabeIchBezahlt(_ g: Entstehung) -> some View {
        let erhalten = Rechner.erhalteneAusschuettungen(buchungsDaten, isin: position.isin)
        return VStack(alignment: .leading, spacing: 0) {
            Marke(T(g.weg.betrag == nil ? "position.paid.title" : "position.result.title")).padding(.bottom, 8)
            if position.einstandUnbekannt {
                betragsZeile(T("position.cost"), T("position.cost.unknown.note"), T("position.cost.unknown"))
            } else if g.weg.betrag == nil {
                betragsZeile(T("position.cost"),
                             g.verlauf.gebuehrenImEinstand > 0 ? T("position.paid.fees", g.verlauf.gebuehrenImEinstand.geld) : nil,
                             position.einstand.geld)
            }
            // Ohne bekannten Kaufpreis steht hier kein Gewinn.
            if !position.einstandUnbekannt {
                betragsZeile(T("position.diff"), T("position.diff.note"), VerkaufteView.mitVorzeichen(position.wert - position.einstand))
            }
            if erhalten.anzahl > 0 { betragsZeile(T("position.payouts.received"), nil, erhalten.netto.geld) }
        }
    }

    /// Genau die Buchung, aus der ein Schritt entstand, auch wenn zwei Käufe am selben Tag dieselbe Stückzahl haben.
    private func buchung(zu schritt: Rechner.BestandsSchritt) -> Buchung? { Self.buchung(zu: schritt, in: alleBuchungen) }

    static func buchung(zu schritt: Rechner.BestandsSchritt, in buchungen: [Buchung]) -> Buchung? {
        schritt.kennung.flatMap { kennung in buchungen.first { $0.persistentModelID == kennung } }
    }

    private func zeige(_ schritt: Rechner.BestandsSchritt) {
        if let b = buchung(zu: schritt) { herkunft = .von(b) }
    }

    /// Der Wert ist Stück × Kurs: gezeigt wird diese Rechnung und woher der Kurs stammt.
    private var kursHerkunft: Herkunft {
        let weg = [Herkunft.produkt(position.stueck, position.letzterKurs, position.wert)].compactMap { $0 }
        let tag = position.kursStand.local(date: .numeric, time: .omitted)
        if !position.kursVonHand, let buchung = alleBuchungen.first(where: {
            $0.isin.uppercased() == position.isin.uppercased() && $0.art.bewegtStuecke && $0.datum == position.kursStand
        }) {
            var h = Herkunft.von(buchung, wert: position.letzterKurs, feld: .kurs)
            h.rechnungen = weg
            return h
        }
        return Herkunft(titel: Kurzname.teile(position.name).name, fuss: T("source.price.hand", position.letzterKurs.geld, tag), rechnungen: weg)
    }

    private func betragsZeile(_ titel: String, _ zusatz: String?, _ wert: String) -> some View {
        VStack(spacing: 0) {
            Linie()
            FlexZeile(ausrichtung: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel).font(stil.reihe).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                    if let zusatz {
                        Text(zusatz).font(stil.notiz).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true).nebenbei()
                    }
                }
                FlexLuecke()
                Text(wert).font(stil.reiheStark).monospacedDigit().foregroundStyle(stil.tinte).fixedSize()
            }
            .padding(.vertical, 5)
            .frame(minHeight: 52)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Lage der zwei markierten Stellen: „85 Stück“ oben und die Summe unter den Belegen.
enum Bandstelle: Hashable { case start, summe }

struct Bandanker: PreferenceKey {
    static let defaultValue: [Bandstelle: Anchor<CGRect>] = [:]
    static func reduce(value: inout [Bandstelle: Anchor<CGRect>], nextValue: () -> [Bandstelle: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Der Marker von der Stückzahl am rechten Rand hinunter zur Summe: 14 breit bis zum Rand der Seite. Die Liste daneben ist 26 schmaler, so
/// verdeckt er nichts.
struct Bandform: Shape {
    static let platz: CGFloat = 26, breite: CGFloat = 14

    let start: CGRect
    let summe: CGRect
    /// Rechter Rand der Seite.
    let rand: CGFloat

    func path(in rect: CGRect) -> Path {
        let a = Markerlage.strich(start), b = Markerlage.strich(summe)
        let innen = rand - Self.breite, aussen = rand
        var p = Path()
        p.move(to: CGPoint(x: a.minX + a.height * Markerstrich.neigung, y: a.minY))
        p.addArc(tangent1End: CGPoint(x: aussen, y: a.minY), tangent2End: CGPoint(x: aussen, y: b.maxY), radius: 16)
        p.addArc(tangent1End: CGPoint(x: aussen, y: b.maxY), tangent2End: CGPoint(x: b.minX, y: b.maxY), radius: 16)
        p.addLine(to: CGPoint(x: b.minX, y: b.maxY))
        p.addLine(to: CGPoint(x: b.minX + b.height * Markerstrich.neigung, y: b.minY))
        p.addArc(tangent1End: CGPoint(x: innen, y: b.minY), tangent2End: CGPoint(x: innen, y: a.maxY), radius: 6)
        p.addArc(tangent1End: CGPoint(x: innen, y: a.maxY), tangent2End: CGPoint(x: a.minX, y: a.maxY), radius: 6)
        p.addLine(to: CGPoint(x: a.minX, y: a.maxY))
        p.closeSubpath()
        return p
    }
}

/// Mittellinie, an der sich das Band einmal entlangzieht.
private struct Bandlinie: Shape {
    let start: CGRect
    let summe: CGRect
    let rand: CGFloat

    func path(in rect: CGRect) -> Path {
        let a = Markerlage.strich(start), b = Markerlage.strich(summe)
        let x = rand - Bandform.breite / 2
        var p = Path()
        p.addLines([CGPoint(x: a.minX - 2, y: a.midY), CGPoint(x: x, y: a.midY), CGPoint(x: x, y: b.midY), CGPoint(x: b.minX - 2, y: b.midY)])
        return p
    }
}

/// Zeichnet den Weg beim Öffnen einmal in 0,6 Sekunden. Bei größter Schrift bleiben nur die zwei Markierungen.
struct Bestandsband: View {
    let start: CGRect
    let summe: CGRect
    let rand: CGFloat
    let mitWeg: Bool
    @State private var gezogen: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        ZStack(alignment: .topLeading) {
            if mitWeg {
                Bandform(start: start, summe: summe, rand: rand).fill(stil.markeBand)
                    .mask { Bandlinie(start: start, summe: summe, rand: rand).trim(from: 0, to: gezogen).stroke(style: StrokeStyle(lineWidth: 44, lineJoin: .miter)) }
            } else {
                strich(Markerlage.strich(start))
                strich(Markerlage.strich(summe))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            if ruhig || Foto.an { gezogen = 1 } else { withAnimation(.easeInOut(duration: 0.6).delay(0.15)) { gezogen = 1 } }
        }
    }

    private func strich(_ r: CGRect) -> some View {
        Markerstrich().fill(stil.markeBand).frame(width: r.width, height: r.height).offset(x: r.minX, y: r.minY)
    }
}

/// Angaben zum Nachtragen (Kurs, Art, TER, Land, Branche, Anbieter) und alle Buchungen dieser Position (löschbar).
struct PositionAngabenView: View {
    @Bindable var position: Position
    /// Wird gerufen, wenn mit der letzten Buchung auch die Position verschwindet.
    var onLeer: () -> Void = {}
    @Environment(\.modelContext) private var context
    @Query(sort: \Buchung.datum, order: .reverse) private var alleBuchungen: [Buchung]
    @State private var korrektur: Buchung?
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var gerollt = false
    @State private var kursText = ""
    /// Wie Kurs und TER beim Öffnen dastanden: Nur wer den Text ändert, ändert den Wert.
    @State private var kursVorher = ""
    @State private var terVorher = ""
    @State private var nameText = ""
    @State private var terText = ""
    @FocusState private var landAktiv: Bool
    @State private var verlassen = false
    @State private var geladen = false
    @Environment(\.dismiss) private var dismiss

    private var buchungen: [Buchung] { alleBuchungen.filter { $0.isin == position.isin } }

    var body: some View {
        List {
            Section {
                angabe(oben: false) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("field.name")).font(stil.notiz).foregroundStyle(stil.gedaempft)
                        TextField(T("field.name"), text: $nameText, axis: .vertical).autocorrectionDisabled()
                    }
                }
                .merktRollen($gerollt)
                angabe {
                    feldZeile(T("position.price")) {
                        TextField("0", text: $kursText, prompt: blass("0")).keyboardType(.decimalPad)
                    }
                }
                angabe {
                    feldZeile(T("field.isin")) { Text(position.isin).foregroundStyle(stil.gedaempft).textSelection(.enabled) }
                }
                angabe {
                    wahl(T("position.type"), Binding(get: { position.art }, set: { position.art = $0 }), PapierArt.allCases) { $0.titel }
                }
                angabe {
                    feldZeile(T("position.ter")) {
                        TextField(0.2.feld(), text: $terText, prompt: blass(0.2.feld())).keyboardType(.decimalPad)
                    }
                }
                angabe {
                    feldZeile(titel("position.country", .land)) {
                        TextField("DE", text: landText, prompt: blass("DE")).focused($landAktiv)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                    }
                }
                angabe {
                    wahl(titel("position.sector", .branche), Binding(get: { position.branche ?? "" }, set: { setze(.branche, $0) }),
                         [""] + Branche.allCases.map(\.rawValue)) { $0.isEmpty ? T("common.unknown") : Branche.titel($0) }
                }
                angabe {
                    feldZeile(titel("position.provider", .anbieter)) {
                        TextField("Vanguard", text: Binding(get: { position.anbieter ?? "" }, set: { setze(.anbieter, $0) }),
                                  prompt: blass("Vanguard"))
                            .autocorrectionDisabled()
                    }
                }
                if !position.vorschlaege.isEmpty {
                    angabe {
                        Text(T("position.suggested.note")).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei()
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !kursDeutungen.isEmpty { angabe { deutung } }
                if geaendert {
                    angabe {
                        Button { speichern() } label: {
                            Text(T("common.save")).font(stil.reiheStark).foregroundStyle(speicherbar ? stil.akzent : stil.gedaempft)
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        .disabled(!speicherbar)
                    }
                }
                angabe {
                    Text(T("position.edit.footer")).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei()
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Section {
                angabe(oben: false) { Marke(T("position.bookings")).padding(.top, 16) }
                if buchungen.isEmpty {
                    angabe { Text(T("position.bookings.none")).font(stil.reihe).foregroundStyle(stil.gedaempft) }
                }
                ForEach(buchungen) { buchung in
                    angabe(papier: true) {
                        Button { korrektur = buchung } label: { BuchungsZeile(buchung: buchung).contentShape(Rectangle()) }
                            .buttonStyle(.plain)
                            .accessibilityHint(T("position.booking.edit"))
                    }
                }
                .onDelete { indizes in
                    let liste = buchungen
                    entferne(indizes.filter { $0 < liste.count }.map { liste[$0] })
                }
                if !buchungen.isEmpty {
                    angabe(papier: true) {
                        Text(T("position.bookings.footer")).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei()
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .listStyle(.plain)
        .coordinateSpace(name: Rollraum.name)
        .environment(\.defaultMinListRowHeight, 20)
        .scrollContentBackground(.hidden)
        .textGrenze()
        .deckenderKopf(gerollt)
        .grundFlaeche()
        .navigationTitle(T("position.more"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $korrektur) { buchung in
            BuchungKorrektur(buchung: buchung, isin: position.isin, papierArt: position.art, onLeer: onLeer)
        }
        // Name, Kurs und TER gelten erst mit „Speichern“: Wer zurückgeht, wird gefragt, statt dass das Getippte still verschwindet.
        .navigationBarBackButtonHidden(geaendert)
        .toolbar {
            if geaendert {
                ToolbarItem(placement: .topBarLeading) {
                    Button { verlassen = true } label: { Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold)).foregroundStyle(stil.tinte) }
                        .accessibilityLabel(T("pay.back"))
                }
            }
        }
        .confirmationDialog(T("edit.ask.title"), isPresented: $verlassen, titleVisibility: .visible) {
            if speicherbar {
                Button(T("common.save")) { if speichern() { dismiss() } }
            }
            Button(T("capture.discard"), role: .destructive) {
                nameText = position.name
                merkeStand()
                dismiss()
            }
            Button(T("draft.keep"), role: .cancel) {}
        }
        .onAppear {
            // Nur beim ersten Mal: Nach einem Wechsel des Bereichs steht noch da, was gerade getippt wurde.
            guard !geladen else { return }
            geladen = true
            nameText = position.name
            merkeStand()
        }
        // Eine korrigierte Buchung kann Namen und Kurs ändern: Unberührte Felder gehen mit.
        .onChange(of: position.name) { alt, neu in if nameText == alt { nameText = neu } }
        .onChange(of: position.letzterKurs) { _, neu in
            guard kursText == kursVorher else { return }
            kursVorher = neu.feld(2...8)
            kursText = kursVorher
        }
    }

    // MARK: Bausteine

    /// Eine Zeile der Liste mit feiner Linie darüber, ohne Kasten, auf derselben Kante wie jede andere Seite.
    private func angabe<Inhalt: View>(oben: Bool = true, papier: Bool = false, @ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if oben { Linie(farbe: papier ? stil.papierRand : stil.linie) }
            inhalt()
                .font(stil.reihe)
                .foregroundStyle(stil.tinte)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 49, alignment: .leading)
        }
        .listRowInsets(EdgeInsets(top: 0, leading: stil.rand, bottom: 0, trailing: stil.rand))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }

    private func feldZeile<Feld: View>(_ titel: String, @ViewBuilder _ feld: () -> Feld) -> some View {
        // Vorab bauen: `FlexZeile` hebt ihren Inhalt auf, die übergebene Funktion darf das nicht.
        let eingabe = feld()
        return FlexZeile {
            Text(titel).fixedSize(horizontal: false, vertical: true)
            FlexLuecke()
            eingabe.monospacedDigit().multilineTextAlignment(schriftgroesse.isAccessibilitySize ? .leading : .trailing)
        }
    }

    private func wahl<Wert: Hashable>(_ titel: String, _ gewaehlt: Binding<Wert>, _ werte: [Wert], name: @escaping (Wert) -> String) -> some View {
        FlexZeile(ausrichtung: .center) {
            Text(titel).fixedSize(horizontal: false, vertical: true)
            FlexLuecke()
            Menu {
                Picker(titel, selection: gewaehlt) { ForEach(werte, id: \.self) { Text(name($0)).tag($0) } }
            } label: {
                HStack(spacing: 6) {
                    Text(name(gewaehlt.wrappedValue)).font(stil.reihe).multilineTextAlignment(.leading)
                    Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(stil.akzent)
                .frame(minHeight: 37)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(titel)
            .accessibilityValue(name(gewaehlt.wrappedValue))
        }
    }

    private var deutung: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("input.which")).font(stil.notiz).foregroundStyle(stil.pruefen)
            HStack(spacing: 24) {
                ForEach(kursDeutungen, id: \.self) { wert in
                    Button { kursText = wert.genau } label: {
                        Text(wert.feld(2...8)).font(stil.zeileStark).monospacedDigit().foregroundStyle(stil.akzent)
                            .frame(minWidth: 44, minHeight: 44, alignment: .leading).contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                }
            }
        }
    }

    /// Das Kürzel zum Bearbeiten; solange niemand tippt, steht für „weltweit“ das Wort statt der Kennung 001.
    private var landText: Binding<String> {
        Binding(get: { !landAktiv && position.land == LandName.welt ? LandName.titel(LandName.welt) : position.land ?? "" },
                set: { neu in
                    guard landAktiv else { return }
                    let code = neu.isEmpty ? nil : String(neu.uppercased().prefix(3))
                    guard code != position.land else { return }
                    position.land = code
                    position.bestaetige(.land)
                })
    }

    /// „Land · Vorschlag“, solange die Angabe von der App stammt.
    private func titel(_ schluessel: String, _ merkmal: Rechner.Merkmal) -> String {
        T(schluessel) + (position.istVorschlag(merkmal) ? "\u{00A0}· " + T("position.suggested") : "")
    }

    private func setze(_ merkmal: Rechner.Merkmal, _ text: String) {
        let neu = text.isEmpty ? nil : text
        switch merkmal {
        case .branche:
            guard neu != position.branche else { return }
            position.branche = neu
        case .anbieter:
            guard neu != position.anbieter else { return }
            position.anbieter = neu
        case .land: return
        }
        position.bestaetige(merkmal)
    }

    /// Name, Kurs und TER gelten erst mit „Speichern“; alles andere sofort.
    private var geaendert: Bool {
        geladen && (kursText != kursVorher || terText != terVorher || nameText.trimmingCharacters(in: .whitespacesAndNewlines) != position.name)
    }

    private var speicherbar: Bool { Eingabe.inOrdnung(kursText) && kursDeutungen.isEmpty && Eingabe.inOrdnung(terText) }

    /// Platzhalter mit genug Kontrast (der von iOS ist zu hell).
    private func blass(_ text: String) -> Text { Text(verbatim: text).foregroundStyle(stil.gedaempft) }

    private func entferne(_ weg: [Buchung]) {
        if Verbuchung.bleibtBestand(position.isin, ohne: weg, in: context) {
            Zuruecknahme.shared.biete(T("booking.deleted"), Verbuchung.loesche(weg, in: context))
        } else {
            onLeer()
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 600_000_000)
                Zuruecknahme.shared.biete(T("booking.deleted"), Verbuchung.loesche(weg, in: context))
            }
        }
    }

    /// Zwei Lesarten des getippten Kurses, wenn App und Tastatur verschieden schreiben. Dann wird erst gefragt.
    private var kursDeutungen: [Double] { kursText == kursVorher ? [] : Eingabe.deutungen(kursText) }

    private func kursUebernehmen() {
        guard kursDeutungen.isEmpty, let kurs = Self.neuerKurs(kursText, vorher: kursVorher) else { return }
        position.letzterKurs = kurs
        position.kursStand = .now
        position.kursVonHand = true
    }

    /// `nil`, wenn am Text nichts geändert wurde oder kein Kurs dasteht: „Speichern“ allein darf nie einen Kurs verändern.
    static func neuerKurs(_ text: String, vorher: String, locale: Locale = AppSprache.locale) -> Double? {
        guard text != vorher, let kurs = Eingabe.zahl(text, locale: locale), kurs > 0 else { return nil }
        return kurs
    }

    private func merkeStand() {
        kursVorher = position.letzterKurs.feld(2...8)
        kursText = kursVorher
        terVorher = position.laufendeKostenProzent?.feld(2...8) ?? ""
        terText = terVorher
    }

    /// `false`: nicht gesichert, die App hat es gesagt. Das Getippte bleibt stehen.
    @discardableResult
    private func speichern() -> Bool {
        if terText != terVorher {
            let ter = Eingabe.zahl(terText) ?? 0
            position.laufendeKostenProzent = ter > 0 ? ter : nil
        }
        kursUebernehmen()
        if nameText.trimmingCharacters(in: .whitespaces) != position.name { Verbuchung.nenne(position, nameText, in: context) }
        guard context.sichere() else { return false }
        // Ein geleerter Name wird nicht übernommen: Der bisherige steht dann wieder da.
        nameText = position.name
        merkeStand()
        return true
    }
}

/// Gespeicherte Buchung korrigieren oder löschen; der Bestand wird danach neu gerechnet.
struct BuchungKorrektur: View {
    let buchung: Buchung
    let isin: String
    let papierArt: PapierArt
    let onLeer: () -> Void
    /// Geändert oder gelöscht, und der Bestand bleibt.
    let onFertig: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var entwurf: Entwurf
    @State private var fragt = false
    @State private var nichtGesichert = false
    private let vorher: [String]

    init(buchung: Buchung, isin: String, papierArt: PapierArt, onLeer: @escaping () -> Void, onFertig: @escaping () -> Void = {}) {
        self.buchung = buchung
        self.isin = isin
        self.onLeer = onLeer
        self.onFertig = onFertig
        self.papierArt = papierArt
        let anfang = Entwurf(buchung: buchung, papierArt: papierArt)
        vorher = anfang.fingerabdruck
        _entwurf = State(initialValue: anfang)
    }

    private var geaendert: Bool { entwurf.fingerabdruck != vorher }

    var body: some View {
        NavigationStack {
            EntwurfFormular(entwurf: $entwurf, korrektur: true, onSpeichern: { fertig, _ in speichern(fertig) }, onVerwerfen: schliessen, onLoeschen: loeschen)
                .grundFlaeche()
                .navigationTitle(Text(verbatim: ""))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { SchliessenKnopf(ansage: T("common.cancel"), aktion: schliessen) } }
        }
        // Auch Wischen darf Geändertes nicht still verwerfen.
        .interactiveDismissDisabled(geaendert)
        .confirmationDialog(T("edit.ask.title"), isPresented: $fragt, titleVisibility: .visible) {
            Button(T("capture.discard"), role: .destructive) { dismiss() }
            Button(T("draft.keep"), role: .cancel) {}
        }
        .sicherungsHinweis($nichtGesichert)
    }

    private func schliessen() {
        if geaendert { fragt = true } else { dismiss() }
    }

    private func speichern(_ fertig: Entwurf) {
        if Verbuchung.bleibtBestand(isin, ohne: [buchung], dafuer: fertig.buchung, in: context) {
            guard Verbuchung.aendere(buchung, auf: fertig.buchung, name: fertig.name, papierArt: fertig.papierArt, in: context, meldet: false) else {
                nichtGesichert = true
                return
            }
            dismiss()
            onFertig()
        } else {
            dismiss()
            onLeer()
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 900_000_000)
                Verbuchung.aendere(buchung, auf: fertig.buchung, name: fertig.name, papierArt: fertig.papierArt, in: context)
            }
        }
    }

    /// Ohne Rückfrage: Danach steht „Rückgängig“ über der Leiste.
    private func loeschen() {
        let bleibt = Verbuchung.bleibtBestand(isin, ohne: [buchung], in: context)
        dismiss()
        if bleibt { onFertig() } else { onLeer() }
        // Erst nach dem Schließen löschen, damit keine Ansicht etwas Gelöschtes liest.
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 900_000_000)
            Zuruecknahme.shared.biete(T("booking.deleted"), Verbuchung.loesche([buchung], in: context))
        }
    }
}

/// Eine Buchung in „Angaben und Buchungen“: rechts der Betrag wie auf dem Kontoauszug, darunter links, was darin steckt.
struct BuchungsZeile: View {
    let buchung: Buchung

    /// „inkl. 1,50 € Gebühren“, mit Steuern dahinter; `nil`, wenn beides fehlt.
    static func enthalten(_ b: Buchung) -> String? {
        let steuern = b.steuern + b.quellensteuer
        let teile = [b.gebuehren > 0 ? T("booking.incl", b.gebuehren.geld) : nil, steuern != 0 ? T("field.taxes") + " " + steuern.geld : nil].compactMap { $0 }
        return teile.isEmpty ? nil : teile.joined(separator: "\u{00A0}· ")
    }

    var body: some View {
        HStack(spacing: 8) {
            FlexZeile(ausrichtung: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(buchung.art.titel).font(stil.reihe).foregroundStyle(stil.tinte)
                    Group {
                        Text(tag)
                        if let enthalten = Self.enthalten(buchung) { Text(enthalten) }
                    }
                    .font(stil.notiz)
                    .monospacedDigit()
                    .foregroundStyle(stil.gedaempft)
                    .nebenbei()
                }
                .fixedSize(horizontal: false, vertical: true)
                FlexLuecke()
                Text(buchung.art.nenntBestand && buchung.betrag == 0 ? "–" : Depotblatt.ausmachend(buchung).geld)
                    .font(stil.reiheStark).monospacedDigit().foregroundStyle(stil.tinte).fixedSize()
            }
            Pfeil()
        }
    }

    private var tag: String {
        let datum = buchung.datum.local(date: .numeric, time: .omitted)
        if buchung.art == .kapitalmassnahme { return datum + "\u{00A0}· " + T("field.pieces.after") + " " + buchung.stueck.eingabe }
        return buchung.stueck > 0 ? datum + "\u{00A0}· " + Stueckzahl.text(buchung.stueck) : datum
    }
}
