import SwiftUI
import SwiftData
import PhotoCore

/// Auswertung (zweite Ebene im Depot): 100 Punkte zeigen, wie sich je 100 € verteilen; der Anteil ohne Angabe bleibt als „offen“
/// sichtbar. Darunter, was 100 € im Jahr kosten, die Ordergebühren und in Österreich und der Schweiz die einbehaltene Steuer.
struct AuswertungView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Environment(CoreServices.self) private var core
    @Environment(\.jetzt) private var jetzt
    @Query(sort: \Position.name) private var positionen: [Position]
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @AppStorage(Steuerland.key) private var landRaw = Steuerland.de.rawValue
    @AppStorage(DepotEinstellung.depotgebuehrKey) private var depotgebuehr = 0.0
    @State private var merkmal: Rechner.Merkmal = .land
    @State private var herkunft: Herkunft?

    private var daten: [PositionsDaten] { positionen.map(\.daten) }
    private var land: Steuerland { Steuerland(rawValue: landRaw) ?? .de }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if Zugang.plus(core, positionen) {
                    hundert
                    kosten.padding(.top, 24)
                    zeilen.padding(.top, 16)
                    Text(T("analysis.source", (Rechner.stand(daten) ?? jetzt).local(date: .numeric, time: .omitted)) + " " + T("disclaimer.line"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .fixedSize(horizontal: false, vertical: true)
                        .nebenbei()
                        .padding(.top, 12)
                } else {
                    ohnePlus
                }
            }
            .textGrenze()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, stil.rand)
            .padding(.bottom, 24)
        }
        .grundFlaeche()
        .unterseite()
        .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
        .task {
            // Nur für Bildschirmfotos: `-shotOpen kosten` tippt den Betrag je 100 € an.
            if Foto.schalter("shotAnbieter") { merkmal = .anbieter }
            guard Foto.an, UserDefaults.standard.string(forKey: "shotOpen") == "kosten" else { return }
            try? await Task.sleep(nanoseconds: 700_000_000)
            herkunft = rechnung
        }
    }

    // MARK: Ohne Plus

    /// So sieht die Auswertung aus, mit festen Zahlen und dem deutlichen Satz, dass es nicht die eigenen sind.
    static let beispiel: [(schluessel: String, euro: Int)] = [("world", 64), ("stocks", 36)]

    private var ohnePlus: some View {
        VStack(alignment: .leading, spacing: 0) {
            Titel(T("analysis.locked.title"))
            Text(T("analysis.locked.text")).font(stil.reihe).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            Text(T("analysis.locked.example")).font(stil.zeileStark).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true).padding(.top, 28)
            HundertPunkte(gruppen: Self.beispiel.enumerated().map { (farbe: stil.streuung[$0.offset], anzahl: $0.element.euro) }).padding(.top, 12)
            VStack(spacing: 0) {
                ForEach(Array(Self.beispiel.enumerated()), id: \.offset) { i, teil in
                    let text = teil.schluessel == "world" ? T("analysis.group.world") : T("analysis.group.stocks", LandName.titel("DE"))
                    zeile(farbe: stil.streuung[i], text: text, euro: teil.euro, linie: i + 1 < Self.beispiel.count)
                        .accessibilityLabel(T("common.example") + ", " + text + ", " + Self.euroText(Double(teil.euro), stellen: 0))
                }
            }
            .padding(.top, 10)
            Button(T("plus.show")) { Kasse.shared.offen = true }.buttonStyle(HauptTaste()).padding(.top, 20)
            Text(T("disclaimer.line")).font(stil.notiz).foregroundStyle(stil.gedaempft).multilineTextAlignment(.center).nebenbei()
                .frame(maxWidth: .infinity).padding(.top, 13)
        }
    }

    // MARK: Von je 100 €

    private var anteile: [Rechner.Anteil] {
        merkmal == .land ? Rechner.landgruppen(daten) : Rechner.streuung(daten, nach: merkmal)
    }

    private var hundert: some View {
        let teile = Rechner.jeHundert(anteile).filter { $0.euro > 0 }
        let bekannt = teile.filter { !$0.name.isEmpty }
        let offen = teile.first { $0.name.isEmpty }?.euro ?? 0
        return VStack(alignment: .leading, spacing: 0) {
            Titel(T("analysis.hundred.title", Self.hundertText), rang: .abschnitt)
            reiter.padding(.top, 16)
            if teile.isEmpty {
                Text(T("analysis.hundred.empty"))
                    .font(stil.text)
                    .foregroundStyle(stil.gedaempft)
                    .padding(.top, 20)
            } else {
                HundertPunkte(gruppen: (bekannt + teile.filter { $0.name.isEmpty }).map { teil in
                    (farbe: farbe(fuer: teil.name, in: bekannt), anzahl: teil.euro)
                })
                .padding(.top, 20)
                VStack(spacing: 0) {
                    ForEach(Array(bekannt.enumerated()), id: \.offset) { eintrag in
                        zeile(farbe: farbe(fuer: eintrag.element.name, in: bekannt),
                              text: satz(eintrag.element.name), euro: eintrag.element.euro)
                    }
                    if offen > 0 {
                        zeile(farbe: stil.linie, text: T("analysis.hundred.open"), euro: offen)
                    }
                }
                .padding(.top, 8)
                if offen > 0 {
                    Text(T("analysis.hundred.open.note"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .fixedSize(horizontal: false, vertical: true)
                        .nebenbei()
                        .padding(.top, 8)
                }
                Text(gewicht)
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .nebenbei()
                    .padding(.top, 13)
            }
        }
    }

    /// Reiter mit Strich darunter statt grauer Kapsel.
    private var reiter: some View {
        HStack(alignment: .bottom, spacing: 0) {
            reiter(.land, T("analysis.by.country"))
            reiter(.branche, T("analysis.by.sector"))
            reiter(.anbieter, T("analysis.by.provider"))
        }
        .overlay(alignment: .bottom) { Linie() }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func reiter(_ wahl: Rechner.Merkmal, _ titel: String) -> some View {
        let an = merkmal == wahl
        return Button { merkmal = wahl } label: {
            Text(titel)
                .font(an ? stil.zeileStark : stil.zeile)
                .foregroundStyle(an ? stil.tinte : stil.gedaempft)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay(alignment: .bottom) { Rectangle().fill(an ? stil.akzent : Color.clear).frame(height: stil.linieStark) }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(an ? .isSelected : [])
    }

    private func zeile(farbe: Color, text: String, euro: Int, linie: Bool = true) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Circle().fill(farbe).frame(width: 14, height: 14).accessibilityHidden(true)
                Text(text)
                    .font(stil.reihe)
                    .foregroundStyle(stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 12)
                Text(Self.euroText(Double(euro), stellen: 0))
                    .font(stil.reiheStark)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                    .fixedSize()
            }
            .padding(.vertical, 6)
            .frame(minHeight: 51)
            if linie { Linie() }
        }
        .accessibilityElement(children: .combine)
    }

    /// Farbe einer bekannten Gruppe nach ihrem Rang; „offen“ ist immer hellgrau.
    private func farbe(fuer name: String, in bekannt: [(name: String, euro: Int)]) -> Color {
        guard !name.isEmpty, let index = bekannt.firstIndex(where: { $0.name == name }) else { return stil.linie }
        return stil.streuung[index % stil.streuung.count]
    }

    private func satz(_ name: String) -> String {
        switch merkmal {
        case .land: return name
        case .branche: return Branche.titel(name)
        case .anbieter: return name
        }
    }

    // MARK: Kosten je 100 €

    private var jahreskosten: Rechner.Kosten {
        Rechner.kostenImJahr(positionen: daten, buchungen: buchungen.map(\.daten), depotgebuehr: depotgebuehr, stichtag: jetzt)
    }

    /// Ohne eine einzige bekannte Angabe gibt es keinen Betrag, auch keine 0,00 €.
    private var nichtsBekannt: Bool { Rechner.terFehlt(daten).fehlt > 0 && jahreskosten.laufend < 0.005 }

    private var kosten: some View {
        VStack(alignment: .leading, spacing: 0) {
            Titel(T("analysis.costs.hundred", Self.hundertText), rang: .abschnitt)
            kostenTaste.padding(.top, 3)
            if !nichtsBekannt {
                Text(T(jahreskosten.depotgebuehr > 0 ? "analysis.costs.line.all" : "analysis.costs.line", jahreskosten.laufend.geld))
                    .font(stil.zeile)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .nebenbei()
                    .padding(.top, 8)
            }
            fehlendeTER
        }
        .accessibilityElement(children: .contain)
    }

    private var kostenJeHundert: String {
        let wert = Rechner.depotwert(daten)
        return Self.euroText(wert > 0 ? jahreskosten.laufend * 100 / wert : 0, stellen: 2)
    }

    /// Die Zahl selbst ist die Taste zur Rechnung.
    private var kostenTaste: some View {
        let betrag = kostenJeHundert
        let text = nichtsBekannt ? T("analysis.costs.unknown") : Rechner.terFehlt(daten).fehlt > 0 ? T("analysis.costs.atleast", betrag) : betrag
        return Button { herkunft = rechnung } label: {
            Group {
                if nichtsBekannt {
                    Text(text).font(stil.abschnitt).foregroundStyle(stil.pruefen).fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(text).font(stil.depotwert).foregroundStyle(stil.tinte)
                        .lineLimit(1).minimumScaleFactor(0.4)
                        .markerStreifen()
                }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("analysis.costs.hint"))
        .accessibilityIdentifier("costsHow")
    }

    private var rechnung: Herkunft {
        let k = jahreskosten
        let saetze: [String?] = [
            nichtsBekannt ? nil : T("analysis.costs.sum", k.laufend.geld, k.depotgebuehr.geld, k.fondskosten.geld),
            T("analysis.costs.once", k.ordergebuehren.geld),
            Rechner.terFehlt(daten).fehlt == 0 && k.fondskosten > 0 ? T("analysis.xray.funds", k.fondskosten.geld) : nil
        ]
        // Zuerst, wie der angetippte Betrag entsteht, dann, woraus die Kosten bestehen.
        let weg: [String] = nichtsBekannt || daten.isEmpty ? [] : ["\(k.laufend.geld) ÷ \(Rechner.depotwert(daten).geld) × 100 ≈ \(kostenJeHundert)"]
        return Herkunft(titel: T("analysis.costs.how"), fuss: saetze.compactMap { $0 }.joined(separator: "\n\n"), rechnungen: weg)
    }

    @ViewBuilder
    private var fehlendeTER: some View {
        let ter = Rechner.terFehlt(daten)
        if ter.fehlt > 0 {
            Text(T("analysis.costs.missing", String(ter.fehlt), String(ter.fonds)))
                .font(stil.textStark)
                .foregroundStyle(stil.pruefen)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            if let offen = positionen.first(where: { ($0.art == .etf || $0.art == .fonds) && $0.laufendeKostenProzent == nil }) {
                NavigationLink { PositionAngabenView(position: offen) } label: {
                    Text(T("analysis.costs.add", offen.name)).font(stil.textStark).foregroundStyle(stil.akzent)
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }
            }
        }
    }

    // MARK: Gebühren und Steuer

    private var zeilen: some View {
        let gebuehren = jahreskosten.ordergebuehren
        return VStack(spacing: 0) {
            Button { herkunft = Herkunft(titel: T("depot.fees.title"), kopf: gebuehren.geld, fuss: T("depot.fees.period")) } label: {
                DepotZeile(titel: T("depot.fees.short"), wert: gebuehren.geld, leise: true, hinweis: T("depot.explain"))
            }
            .buttonStyle(.plain)
            if land != .de {
                let jahr = Calendar.current.component(.year, from: jetzt)
                let steuer = SteuerErklaerung(freibetrag: Rechner.freibetrag(land: land, gemeinsam: false, buchungen: buchungen.map(\.daten), jahr: jahr),
                                              jahr: jahr, bis: SteuerErklaerung.erfasstBis(buchungen, jahr: jahr, jetzt: jetzt, land: land))
                Button { herkunft = steuer.herkunft } label: { DepotZeile(titel: steuer.titel, wert: steuer.wert, leise: true, hinweis: T("depot.explain")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("steuer")
            }
            Linie()
        }
    }

    // MARK: Gewicht

    /// Feststellung über besonders hohe Anteile, als Satz.
    private var gewicht: String {
        let funde = Rechner.klumpen(daten)
        guard !funde.isEmpty else { return T("analysis.clusters.none") }
        return (funde.map { satz($0) } + [T("analysis.clusters.note")]).joined(separator: " ")
    }

    private func satz(_ klumpen: Rechner.Klumpen) -> String {
        switch klumpen {
        case let .einzelwert(name, prozent):
            return T("cluster.single", name, prozent.prozent)
        case let .land(code, prozent):
            return T("cluster.country", LandName.titel(code), prozent.prozent)
        }
    }

    /// „100 €“ bzw. „100 CHF“ – ein Verhältnis, darum auch bei ausgeblendeten Beträgen sichtbar.
    static var hundertText: String { euroText(100, stellen: 0) }

    static func euroText(_ wert: Double, stellen: Int) -> String {
        Tausender.trenne(wert.formatted(.currency(code: Steuerland.aktuell.waehrung).precision(.fractionLength(stellen)).locale(AppSprache.locale)))
    }
}

/// 100 Punkte (5 Reihen × 20), je Punkt 1 €; Gruppen in der übergebenen Reihenfolge („offen“ zuletzt, hellgrau).
struct HundertPunkte: View {
    let gruppen: [(farbe: Color, anzahl: Int)]

    private var farben: [Color] {
        var liste: [Color] = []
        for gruppe in gruppen {
            liste.append(contentsOf: Array(repeating: gruppe.farbe, count: max(0, gruppe.anzahl)))
        }
        while liste.count < 100 { liste.append(stil.linie) }
        return Array(liste.prefix(100))
    }

    var body: some View {
        let raster = Array(repeating: GridItem(.flexible(), spacing: 4), count: 20)
        LazyVGrid(columns: raster, spacing: 4) {
            ForEach(Array(farben.enumerated()), id: \.offset) { eintrag in
                Circle()
                    .fill(eintrag.element)
                    .aspectRatio(1, contentMode: .fit)
            }
        }
        .accessibilityHidden(true)
    }
}
