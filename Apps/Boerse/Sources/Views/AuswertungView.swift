import SwiftUI
import SwiftData
import PhotoCore

/// Auswertung (zweite Ebene im Depot): Streuung als gestapelter Waagen-Balken, Kosten-Beleg, Klumpen als Feststellung.
struct AuswertungView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Environment(CoreServices.self) private var core
    @Query(sort: \Position.name) private var positionen: [Position]
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @AppStorage(DepotEinstellung.depotgebuehrKey) private var depotgebuehr = 0.0
    @State private var merkmal: Rechner.Merkmal = .land

    private var daten: [PositionsDaten] { positionen.map(\.daten) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                if Zugang.plus(core) {
                    streuung
                    roentgen
                    klumpen
                } else {
                    PlusHinweis(titel: T("analysis.locked.title"), text: T("analysis.locked.text")) {
                        core.isPaywallPresented = true
                    }
                }
                Text(T("disclaimer.short"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
            .padding(stil.rand)
        }
        .papierGrund()
        .navigationTitle(T("analysis.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Streuung

    private var streuung: some View {
        let anteile = Rechner.streuung(daten, nach: merkmal)
        return VStack(alignment: .leading, spacing: 14) {
            Marke(T("analysis.spread"))
            Picker(T("analysis.spread"), selection: $merkmal) {
                Text(T("analysis.by.country")).tag(Rechner.Merkmal.land)
                Text(T("analysis.by.sector")).tag(Rechner.Merkmal.branche)
                Text(T("analysis.by.provider")).tag(Rechner.Merkmal.anbieter)
            }
            .pickerStyle(.segmented)
            StreuungsBalken(anteile: anteile)
            VStack(spacing: 8) {
                ForEach(Array(anteile.enumerated()), id: \.offset) { eintrag in
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(farbe(eintrag.offset))
                            .frame(width: 12, height: 12)
                        Text(titel(eintrag.element.name))
                            .font(stil.text)
                            .foregroundStyle(stil.tinte)
                        Spacer()
                        Text(eintrag.element.prozent.prozent)
                            .font(stil.zahl)
                            .foregroundStyle(stil.tinte)
                    }
                }
            }
        }
        .depotKarte()
    }

    private func titel(_ name: String) -> String {
        if name.isEmpty { return T("common.unknown") }
        switch merkmal {
        case .land: return LandName.titel(name)
        case .branche: return Branche.titel(name)
        case .anbieter: return name
        }
    }

    private func farbe(_ index: Int) -> Color {
        stil.streuung[index % stil.streuung.count]
    }

    // MARK: Kosten-Beleg

    private var roentgen: some View {
        let kosten = Rechner.kostenImJahr(positionen: daten, buchungen: buchungen.map(\.daten), depotgebuehr: depotgebuehr, stichtag: .now)
        let teile = [
            KostenTeil(titel: T("costs.custody"), wert: kosten.depotgebuehr),
            KostenTeil(titel: T("costs.funds"), wert: kosten.fondskosten),
            KostenTeil(titel: T("costs.once.title"), wert: kosten.ordergebuehren)
        ]
        let groesster = max(teile.map { $0.wert }.max() ?? 0, 0.01)
        return VStack(alignment: .leading, spacing: 12) {
            Marke(T("analysis.xray"))
            ForEach(teile) { teil in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(teil.titel).font(stil.text).foregroundStyle(stil.tinte)
                        Spacer()
                        Text(teil.wert.geld).font(stil.zahl).foregroundStyle(stil.tinte)
                    }
                    GeometryReader { geo in
                        Rectangle()
                            .fill(stil.messing)
                            .frame(width: geo.size.width * CGFloat(teil.wert / groesster))
                    }
                    .frame(height: stil.streifenHoehe)
                }
            }
            Text(T("analysis.xray.funds", Rechner.fondskosten(daten).geld))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
        }
        .depotKarte()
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
}

/// Gestapelter Balken: jeder Abschnitt so breit wie sein Anteil.
struct StreuungsBalken: View {
    let anteile: [Rechner.Anteil]

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 1) {
                ForEach(Array(anteile.enumerated()), id: \.offset) { eintrag in
                    Rectangle()
                        .fill(stil.streuung[eintrag.offset % stil.streuung.count])
                        .frame(width: max(1, (geo.size.width - CGFloat(max(0, anteile.count - 1))) * CGFloat(eintrag.element.prozent / 100)))
                }
            }
        }
        .frame(height: stil.balkenHoehe)
        .clipShape(RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Ein Teil des Kosten-Belegs.
struct KostenTeil: Identifiable {
    let titel: String
    let wert: Double
    var id: String { titel }
}
