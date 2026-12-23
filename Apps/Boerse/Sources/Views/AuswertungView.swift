import SwiftUI
import SwiftData
import PhotoCore

/// Auswertung (zweite Ebene im Depot), Platz 1 „Von je 100 €“ (Claude v4, Astra Platz 1): 100 Punkte zeigen, wie sich je 100 €
/// auf Länder, Branchen oder Anbieter verteilen; der Anteil ohne Angabe bleibt als „offen“ sichtbar. Darunter die Kosten je 100 €.
struct AuswertungView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Environment(CoreServices.self) private var core
    @Query(sort: \Position.name) private var positionen: [Position]
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @AppStorage(DepotEinstellung.depotgebuehrKey) private var depotgebuehr = 0.0
    @State private var merkmal: Rechner.Merkmal = .land
    @State private var herkunft: Herkunft?

    private var daten: [PositionsDaten] { positionen.map(\.daten) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                if Zugang.plus(core) {
                    hundert
                    kosten
                    klumpen
                    quelle
                } else {
                    PlusHinweis(titel: T("analysis.locked.title"), text: T("analysis.locked.text")) {
                        Kasse.shared.offen = true
                    }
                }
                Text(T("disclaimer.line"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
            .padding(stil.rand)
        }
        .grundFlaeche()
        .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
        .navigationTitle(T("analysis.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Von je 100 €

    private var hundert: some View {
        let teile = Rechner.jeHundert(Rechner.streuung(daten, nach: merkmal)).filter { $0.euro > 0 }
        let bekannt = teile.filter { !$0.name.isEmpty }
        let offen = teile.first { $0.name.isEmpty }?.euro ?? 0
        return VStack(alignment: .leading, spacing: 16) {
            Text(T("analysis.hundred.title", Self.hundertText))
                .font(stil.titel)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Picker(T("analysis.spread"), selection: $merkmal) {
                Text(T("analysis.by.country")).tag(Rechner.Merkmal.land)
                Text(T("analysis.by.sector")).tag(Rechner.Merkmal.branche)
                Text(T("analysis.by.provider")).tag(Rechner.Merkmal.anbieter)
            }
            .pickerStyle(.segmented)
            if teile.isEmpty {
                Text(T("analysis.hundred.empty"))
                    .font(stil.text)
                    .foregroundStyle(stil.gedaempft)
            } else {
                HundertPunkte(gruppen: (bekannt + teile.filter { $0.name.isEmpty }).map { teil in
                    (farbe: farbe(fuer: teil.name, in: bekannt), anzahl: teil.euro)
                })
                VStack(spacing: 0) {
                    ForEach(Array(bekannt.enumerated()), id: \.offset) { eintrag in
                        zeile(farbe: farbe(fuer: eintrag.element.name, in: bekannt),
                              text: satz(eintrag.element.name), euro: eintrag.element.euro)
                    }
                    if offen > 0 {
                        zeile(farbe: stil.linie, text: T("analysis.hundred.open"), euro: offen)
                    }
                }
                if offen > 0 {
                    Text(T("analysis.hundred.open.note"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func zeile(farbe: Color, text: String, euro: Int) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Capsule().fill(farbe).frame(width: 3, height: 24)
                Text(text)
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 12)
                Text(Self.euroText(Double(euro), stellen: 0))
                    .font(stil.zahl)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
            }
            .padding(.vertical, 12)
            Divider().overlay(stil.linie)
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
        case .land: return LandName.titel(name)
        case .branche: return Branche.titel(name)
        case .anbieter: return name
        }
    }

    // MARK: Kosten je 100 €

    private var kosten: some View {
        let kosten = Rechner.kostenImJahr(positionen: daten, buchungen: buchungen.map(\.daten), depotgebuehr: depotgebuehr, stichtag: .now)
        let wert = Rechner.depotwert(daten)
        let jeHundert = wert > 0 ? kosten.laufend * 100 / wert : 0
        let ter = Rechner.terFehlt(daten)
        // Ohne eine einzige bekannte Angabe gibt es keinen Betrag, auch keine 0,00 €.
        let nichtsBekannt = ter.fehlt > 0 && kosten.laufend < 0.005
        return VStack(alignment: .leading, spacing: 10) {
            Text(T("analysis.costs.hundred", Self.hundertText))
                .font(stil.titel)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            if nichtsBekannt {
                Text(T("analysis.costs.unknown")).font(stil.abschnitt).foregroundStyle(stil.pruefen)
            } else {
                Text(ter.fehlt > 0 ? T("analysis.costs.atleast", Self.euroText(jeHundert, stellen: 2)) : Self.euroText(jeHundert, stellen: 2))
                    .font(stil.gesamtwertStark)
                    .foregroundStyle(stil.tinte)
                Text(T(kosten.depotgebuehr > 0 ? "analysis.costs.line.all" : "analysis.costs.line", kosten.laufend.geld))
                    .font(stil.zeile)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if ter.fehlt > 0 {
                Text(T("analysis.costs.missing", String(ter.fehlt), String(ter.fonds)))
                    .font(stil.textStark)
                    .foregroundStyle(stil.pruefen)
                    .fixedSize(horizontal: false, vertical: true)
                if let offen = positionen.first(where: { ($0.art == .etf || $0.art == .fonds) && $0.laufendeKostenProzent == nil }) {
                    NavigationLink { PositionAngabenView(position: offen) } label: {
                        Text(T("analysis.costs.add", offen.name)).font(stil.textStark).foregroundStyle(stil.akzent)
                            .multilineTextAlignment(.leading).frame(minHeight: 44)
                    }
                }
            }
            Button {
                let saetze: [String?] = [nichtsBekannt ? nil : T("analysis.costs.sum", kosten.laufend.geld, kosten.depotgebuehr.geld, kosten.fondskosten.geld),
                              T("analysis.costs.once", kosten.ordergebuehren.geld),
                              ter.fehlt == 0 && kosten.fondskosten > 0 ? T("analysis.xray.funds", kosten.fondskosten.geld) : nil]
                herkunft = Herkunft(titel: T("analysis.costs.how"), fuss: saetze.compactMap { $0 }.joined(separator: "\n\n"))
            } label: {
                HStack(spacing: 5) {
                    Text(T("analysis.costs.how"))
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
                }
                .font(stil.textStark).foregroundStyle(stil.akzent).frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("costsHow")
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: Klumpen

    private var klumpen: some View {
        let funde = Rechner.klumpen(daten)
        return VStack(alignment: .leading, spacing: 10) {
            Marke(T("analysis.clusters"))
            if funde.isEmpty {
                Text(T("analysis.clusters.none"))
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
            }
            ForEach(Array(funde.enumerated()), id: \.offset) { eintrag in
                Text(satz(eintrag.element))
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
            }
            Text(T("analysis.clusters.note"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
        }
        .depotKarte()
    }

    private func satz(_ klumpen: Rechner.Klumpen) -> String {
        switch klumpen {
        case let .einzelwert(name, prozent):
            return T("cluster.single", name, prozent.prozent)
        case let .land(code, prozent):
            return T("cluster.country", LandName.titel(code), prozent.prozent)
        }
    }

    // MARK: Quelle und Stand

    private var quelle: some View {
        Text(T("analysis.source", (Rechner.stand(daten) ?? .now).local(date: .long, time: .omitted)))
            .font(stil.notiz)
            .foregroundStyle(stil.gedaempft)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// „100 €“ bzw. „100 CHF“ – ein Verhältnis, darum auch bei ausgeblendeten Beträgen sichtbar.
    static var hundertText: String { euroText(100, stellen: 0) }

    static func euroText(_ wert: Double, stellen: Int) -> String {
        wert.formatted(.currency(code: Steuerland.aktuell.waehrung).precision(.fractionLength(stellen)).locale(AppSprache.locale))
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
