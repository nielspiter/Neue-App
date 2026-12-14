import SwiftUI
import SwiftData
import PhotoCore

/// Start: Gesamtwert groß mit Stand-Datum, Freibetrag-Uhr (Zählwerk), Kosten-Beleg, Positionsliste.
struct DepotView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    var onErfassen: () -> Void = {}

    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Position.name) private var positionen: [Position]
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @AppStorage(Steuerland.key) private var landRaw = Steuerland.de.rawValue
    @AppStorage(DepotEinstellung.gemeinsamKey) private var gemeinsam = false
    @AppStorage(DepotEinstellung.depotgebuehrKey) private var depotgebuehr = 0.0
    @AppStorage(DepotEinstellung.freistellungKey) private var freistellung = 1000.0

    private var daten: [PositionsDaten] { positionen.map(\.daten) }
    private var buchungsDaten: [BuchungsDaten] { buchungen.map(\.daten) }
    private var land: Steuerland { Steuerland(rawValue: landRaw) ?? .de }
    private var jahr: Int { Calendar.current.component(.year, from: .now) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                    if positionen.isEmpty {
                        leer
                    } else {
                        kopf
                        if Zugang.plus(core) {
                            FreibetragUhr(freibetrag: Rechner.freibetrag(land: land, gemeinsam: gemeinsam, buchungen: buchungsDaten, jahr: jahr),
                                          jahr: jahr, freistellung: freistellung)
                            KostenBeleg(kosten: Rechner.kostenImJahr(positionen: daten, buchungen: buchungsDaten,
                                                                     depotgebuehr: depotgebuehr, stichtag: .now),
                                        depotwert: Rechner.depotwert(daten))
                        } else {
                            PlusHinweis(titel: T("depot.locked.title"), text: T("depot.locked.text")) {
                                core.isPaywallPresented = true
                            }
                        }
                        NavigationLink {
                            AuswertungView()
                        } label: {
                            HStack {
                                Label(T("analysis.open"), systemImage: "chart.bar.xaxis")
                                    .font(stil.textStark)
                                    .foregroundStyle(stil.tinte)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(stil.gedaempft)
                            }
                            .depotKarte()
                        }
                        .buttonStyle(.plain)
                        liste
                    }
                    let anzahlVerkauft = Rechner.verkaeufe(buchungsDaten).count
                    if anzahlVerkauft > 0 {
                        NavigationLink {
                            VerkaufteView()
                        } label: {
                            HStack {
                                Label(T("sold.open", String(anzahlVerkauft)), systemImage: "doc.plaintext")
                                    .font(stil.textStark)
                                    .foregroundStyle(stil.tinte)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(stil.gedaempft)
                            }
                            .depotKarte()
                        }
                        .buttonStyle(.plain)
                    }
                    Text(T("disclaimer.short"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
                .padding(stil.rand)
            }
            .papierGrund()
            .navigationTitle(T("tab.depot"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        betraegeAus.toggle()
                    } label: {
                        Image(systemName: betraegeAus ? "eye.slash" : "eye")
                    }
                    .accessibilityLabel(T(betraegeAus ? "amounts.show" : "amounts.hide"))
                }
            }
        }
    }

    // MARK: Teile

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            Marke(T("depot.total"))
            Text(Rechner.depotwert(daten).geld)
                .font(stil.gesamtwert)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            if let stand = Rechner.stand(daten) {
                Text(T("depot.asof", stand.local(date: .abbreviated, time: .omitted)))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
            gewinnZeile
        }
        .accessibilityElement(children: .combine)
    }

    private var gewinnZeile: some View {
        let gewinn = Rechner.gewinn(daten)
        let prozent = Rechner.gewinnProzent(daten)
        return HStack(spacing: 6) {
            Text(T("depot.sincebuy"))
                .foregroundStyle(stil.gedaempft)
            Text((gewinn >= 0 ? "+" : "−") + abs(gewinn).geld)
                .foregroundStyle(gewinn >= 0 ? stil.plus : stil.minus)
            if let prozent {
                Text("(" + (prozent >= 0 ? "+" : "−") + abs(prozent).prozent + ")")
                    .foregroundStyle(gewinn >= 0 ? stil.plus : stil.minus)
            }
        }
        .font(stil.zahl)
    }

    private var liste: some View {
        VStack(alignment: .leading, spacing: 0) {
            Marke(T("depot.positions"))
                .padding(.bottom, 8)
            ForEach(positionen) { position in
                NavigationLink {
                    PositionView(position: position)
                } label: {
                    PositionsZeile(position: position)
                }
                .buttonStyle(.plain)
                if position.id != positionen.last?.id {
                    Divider().overlay(stil.linie)
                }
            }
        }
        .depotKarte(innen: 14)
    }

    private var leer: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("depot.empty.title"))
                .font(stil.titel)
                .foregroundStyle(stil.tinte)
            Text(T("depot.empty.text"))
                .font(stil.text)
                .foregroundStyle(stil.gedaempft)
            Button(T("depot.empty.capture"), action: onErfassen)
                .buttonStyle(HauptTaste())
            Button(T("depot.empty.demo")) { DemoDaten.insert(into: context) }
                .buttonStyle(NebenTaste())
        }
        .depotKarte()
    }
}

/// Eine Zeile der Positionsliste: Name, Stück, Wert, seit Kauf.
struct PositionsZeile: View {
    let position: Position

    var body: some View {
        let gewinn = position.wert - position.einstand
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(position.name)
                    .font(stil.textStark)
                    .foregroundStyle(stil.tinte)
                    .lineLimit(2)
                Text(T("position.pieces", position.stueck.eingabe) + " · " + position.art.titel)
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 3) {
                Text(position.wert.geld)
                    .font(stil.zahl)
                    .foregroundStyle(stil.tinte)
                Text((gewinn >= 0 ? "+" : "−") + abs(gewinn).geld)
                    .font(stil.notiz)
                    .monospacedDigit()
                    .foregroundStyle(gewinn >= 0 ? stil.plus : stil.minus)
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

/// Freibetrag-Uhr als Rollzählwerk: verbrauchte Euro als Ziffernrollen, darunter eine schmale Skala bis zur Grenze.
struct FreibetragUhr: View {
    let freibetrag: Rechner.Freibetrag
    let jahr: Int
    /// Freistellungsauftrag bei der Bank (nur DE, aus dem Profil).
    var freistellung: Double = 0

    private var titel: String {
        switch freibetrag.land {
        case .de: return T("allowance.title", String(jahr))
        case .at: return T("allowance.at.title", String(jahr))
        case .ch: return T("allowance.ch.title", String(jahr))
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Marke(titel)
            HStack(alignment: .lastTextBaseline, spacing: 10) {
                Zaehlwerk(wert: Int(freibetrag.zaehlerWert.rounded()), stellen: 4)
                    .layoutPriority(1)
                switch freibetrag.land {
                case .de:
                    Text(T("allowance.of", (freibetrag.grenze ?? 0).geldGanz))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                case .at:
                    Text(T("allowance.at.kest"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                case .ch:
                    Text(T("allowance.ch.vst"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
            }
            switch freibetrag.land {
            case .de:
                Skala(anteil: freibetrag.anteil ?? 0)
                Text(T("allowance.left", (freibetrag.rest ?? 0).geld))
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                if freibetrag.ausVerkaeufen > 0 {
                    Text(T("allowance.split", freibetrag.ausAusschuettungen.geld, freibetrag.ausVerkaeufen.geld))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
                if freistellung > 0 {
                    Text(freibetrag.verbraucht > freistellung ? T("allowance.order.over", freistellung.geld) : T("allowance.order", freistellung.geld))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
            case .at:
                Text(T("allowance.at.text", freibetrag.verbraucht.geld))
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
            case .ch:
                Text(T("allowance.ch.text", freibetrag.verbraucht.geld))
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
            }
            Text(T("allowance.note"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
        }
        .depotKarte()
    }
}

/// Ziffern in einzelnen Fenstern wie bei einem mechanischen Zählwerk.
struct Zaehlwerk: View {
    let wert: Int
    var stellen: Int = 4
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false

    private var ziffern: [String] {
        if betraegeAus { return Array(repeating: "•", count: stellen) }
        let text = String(max(0, wert))
        let auffuellen = max(0, stellen - text.count)
        return Array(repeating: "0", count: auffuellen) + text.map { String($0) }
    }

    var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(ziffern.enumerated()), id: \.offset) { eintrag in
                Text(eintrag.element)
                    .font(stil.zaehlwerk)
                    .foregroundStyle(stil.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(ziffern.count >= 5 ? 0.55 : 0.8)
                    .contentTransition(.numericText())
                    .frame(minWidth: ziffern.count >= 5 ? 18 : 26, minHeight: ziffern.count >= 5 ? 30 : 38)
                    .background(stil.messingHell, in: RoundedRectangle(cornerRadius: stil.radiusZiffer, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: stil.radiusZiffer, style: .continuous)
                        .stroke(stil.messing, lineWidth: stil.linieFein))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(wert))
    }
}

/// Schmale Skala 0 … Grenze mit Messing-Füllung und Teilstrichen.
struct Skala: View {
    let anteil: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(stil.linie)
                Rectangle().fill(stil.messing).frame(width: geo.size.width * CGFloat(min(1, max(0, anteil))))
                HStack(spacing: 0) {
                    ForEach(1..<4) { _ in
                        Spacer()
                        Rectangle().fill(stil.karte).frame(width: stil.linieFein)
                    }
                    Spacer()
                }
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}

/// Kosten im Jahr als Beleg-Streifen mit gestrichelter Kante.
struct KostenBeleg: View {
    let kosten: Rechner.Kosten
    let depotwert: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Marke(T("costs.title"))
            BelegZeile(titel: T("costs.custody"), wert: kosten.depotgebuehr)
            BelegZeile(titel: T("costs.funds"), wert: kosten.fondskosten)
            Rectangle()
                .stroke(style: StrokeStyle(lineWidth: stil.linieFein, dash: stil.belegStrich))
                .frame(height: 1)
                .foregroundStyle(stil.gedaempft)
            BelegZeile(titel: T("costs.sum"), wert: kosten.laufend, stark: true)
            if let anteil = kosten.anteil(am: depotwert) {
                Text(T("costs.share", anteil.prozent))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
            Marke(T("costs.once.title"))
                .padding(.top, 8)
            BelegZeile(titel: T("costs.order"), wert: kosten.ordergebuehren)
            Text(T("costs.once.note"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(stil.karte)
        .overlay(Rectangle().stroke(style: StrokeStyle(lineWidth: stil.linieFein, dash: stil.belegStrich)).foregroundStyle(stil.linie))
    }
}

struct BelegZeile: View {
    let titel: String
    let wert: Double
    var stark = false

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(titel)
                .font(stark ? stil.textStark : stil.text)
                .foregroundStyle(stil.tinte)
            Spacer(minLength: 12)
            Text(wert.geld)
                .font(stil.zahl)
                .fontWeight(stark ? .semibold : .regular)
                .foregroundStyle(stil.tinte)
        }
    }
}

/// Hinweis auf einen Plus-Bereich mit Taste zur Bezahlseite.
struct PlusHinweis: View {
    let titel: String
    let text: String
    let aktion: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(titel, systemImage: "lock")
                .font(stil.textStark)
                .foregroundStyle(stil.tinte)
            Text(text)
                .font(stil.text)
                .foregroundStyle(stil.gedaempft)
            Button(T("plus.show"), action: aktion)
                .buttonStyle(NebenTaste())
        }
        .depotKarte()
    }
}
