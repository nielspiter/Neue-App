import SwiftUI
import SwiftData

/// Verkaufte Positionen: jeder Verkauf als Belegzeile mit Erlös und Ergebnis (Durchschnittskosten), je Jahr summiert.
/// Ergebnis als Zahl mit Vorzeichen, nicht in Grün/Rot (SOLL §11).
struct VerkaufteView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @State private var herkunft: Herkunft?

    private var verkaeufe: [Rechner.Verkauf] { Rechner.verkaeufe(buchungen.map(\.daten)).reversed() }

    private var namen: [String: String] {
        var namen: [String: String] = [:]
        for buchung in buchungen where !buchung.name.isEmpty {
            namen[buchung.isin.uppercased()] = namen[buchung.isin.uppercased()] ?? Kurzname.teile(buchung.name).name
        }
        return namen
    }

    private var jahre: [Int] {
        Array(Set(verkaeufe.map { Calendar.app.component(.year, from: $0.datum) })).sorted(by: >)
    }

    var body: some View {
        RollSeite {
            VStack(alignment: .leading, spacing: 0) {
                Titel(T("sold.title"))
                if verkaeufe.isEmpty {
                    Text(T("sold.empty")).font(stil.text).foregroundStyle(stil.gedaempft).padding(.top, 20)
                }
                ForEach(jahre, id: \.self) { jahr in
                    jahresBlock(jahr).padding(.top, 20)
                }
                Text(T("sold.note")).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei().padding(.top, 28)
            }
            .fixedSize(horizontal: false, vertical: true)
            .textGrenze()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, stil.rand)
            .padding(.bottom, 24)
        }
        .grundFlaeche()
        .unterseite()
        .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
    }

    /// Wie in jeder anderen Belegliste: Ein Tipp öffnet den Beleg; dort lässt sich ein falscher Verkauf korrigieren.
    private func zeige(_ verkauf: Rechner.Verkauf) {
        guard let buchung = buchungen.first(where: { $0.persistentModelID == verkauf.kennung }) else { return }
        herkunft = .von(buchung)
    }

    private func jahresBlock(_ jahr: Int) -> some View {
        let liste = verkaeufe.filter { Calendar.app.component(.year, from: $0.datum) == jahr }
        let summe = Rechner.runde(liste.reduce(0.0) { $0 + $1.ergebnis })
        return VStack(alignment: .leading, spacing: 0) {
            Marke(String(jahr)).padding(.bottom, 8)
            ForEach(Array(liste.enumerated()), id: \.offset) { _, verkauf in
                zeile(verkauf).herkunftAntippbar { zeige(verkauf) }
            }
            Linie(farbe: stil.papierRand)
            FlexZeile {
                Text(T("sold.sum")).fixedSize(horizontal: false, vertical: true)
                FlexLuecke()
                Text(VerkaufteView.mitVorzeichen(summe)).monospacedDigit().fixedSize()
            }
            .font(stil.reiheStark)
            .foregroundStyle(stil.tinte)
            .background { MarkenZug() }
            .padding(.top, 16)
            .accessibilityElement(children: .combine)
        }
    }

    private func zeile(_ verkauf: Rechner.Verkauf) -> some View {
        VStack(spacing: 0) {
            Linie(farbe: stil.papierRand)
            HStack(spacing: 8) {
                FlexZeile(ausrichtung: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text((namen[verkauf.isin] ?? verkauf.isin).festeStriche).font(stil.reihe).foregroundStyle(stil.tinte)
                        Text(verkauf.datum.local(date: .numeric, time: .omitted) + "\u{00A0}· " + T("sold.proceeds", verkauf.erloes.geld))
                            .font(stil.notiz).monospacedDigit().foregroundStyle(stil.gedaempft).nebenbei()
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    FlexLuecke()
                    Text(VerkaufteView.mitVorzeichen(verkauf.ergebnis)).font(stil.reiheStark).monospacedDigit().foregroundStyle(stil.tinte).fixedSize()
                }
                Pfeil()
            }
            .padding(.vertical, 5)
            .frame(minHeight: 52)
        }
        .accessibilityElement(children: .combine)
    }

    static func mitVorzeichen(_ wert: Double) -> String {
        if BetraegeAusblenden.aktiv { return wert.geld }
        return (wert > 0 ? "+ " : wert < 0 ? "− " : "") + abs(wert).geld
    }
}
