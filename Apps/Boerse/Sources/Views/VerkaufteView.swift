import SwiftUI
import SwiftData

/// Verkaufte Positionen: jeder Verkauf als Belegzeile mit Erlös und Ergebnis (Durchschnittskosten), je Jahr summiert.
/// Ergebnis als Zahl mit Vorzeichen, nicht in Grün/Rot (SOLL §11).
struct VerkaufteView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]

    private var verkaeufe: [Rechner.Verkauf] { Rechner.verkaeufe(buchungen.map(\.daten)).reversed() }

    private var namen: [String: String] {
        var namen: [String: String] = [:]
        for buchung in buchungen where !buchung.name.isEmpty { namen[buchung.isin.uppercased()] = namen[buchung.isin.uppercased()] ?? buchung.name }
        return namen
    }

    private var jahre: [Int] {
        Array(Set(verkaeufe.map { Calendar.current.component(.year, from: $0.datum) })).sorted(by: >)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                if verkaeufe.isEmpty {
                    Text(T("sold.empty")).font(stil.text).foregroundStyle(stil.gedaempft).depotKarte()
                }
                ForEach(jahre, id: \.self) { jahr in
                    jahresBlock(jahr)
                }
                Text(T("sold.note")).font(stil.notiz).foregroundStyle(stil.gedaempft)
            }
            .padding(stil.rand)
        }
        .grundFlaeche()
        .navigationTitle(T("sold.title"))
    }

    private func jahresBlock(_ jahr: Int) -> some View {
        let liste = verkaeufe.filter { Calendar.current.component(.year, from: $0.datum) == jahr }
        let summe = Rechner.runde(liste.reduce(0.0) { $0 + $1.ergebnis })
        return VStack(alignment: .leading, spacing: 10) {
            Marke(String(jahr))
            ForEach(Array(liste.enumerated()), id: \.offset) { _, verkauf in
                VStack(alignment: .leading, spacing: 2) {
                    FlexZeile {
                        Text(namen[verkauf.isin] ?? verkauf.isin)
                            .font(stil.text).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                        FlexLuecke()
                        Text(VerkaufteView.mitVorzeichen(verkauf.ergebnis))
                            .font(stil.zahl).monospacedDigit().foregroundStyle(stil.tinte)
                    }
                    Text(verkauf.datum.local(.dateTime.day().month().year()) + "\u{00A0}· " + T("sold.proceeds", verkauf.erloes.geld))
                        .font(stil.notiz).foregroundStyle(stil.gedaempft)
                }
                .accessibilityElement(children: .combine)
            }
            Divider()
            FlexZeile {
                Text(T("sold.sum")).font(stil.textStark).foregroundStyle(stil.tinte)
                FlexLuecke()
                Text(VerkaufteView.mitVorzeichen(summe)).font(stil.zahl).fontWeight(.semibold).monospacedDigit().foregroundStyle(stil.tinte)
            }
        }
        .depotKarte()
    }

    static func mitVorzeichen(_ wert: Double) -> String {
        if BetraegeAusblenden.aktiv { return wert.geld }
        return (wert > 0 ? "+ " : wert < 0 ? "− " : "") + abs(wert).geld
    }
}
