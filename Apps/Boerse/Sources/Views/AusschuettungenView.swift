import SwiftUI
import SwiftData
import PhotoCore

/// Ausschüttungen: 12 Monatsstreifen, Summe und einbehaltene Steuer im Jahr, Liste der Gutschriften.
struct AusschuettungenView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Environment(CoreServices.self) private var core
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @State private var jahr = Calendar.current.component(.year, from: .now)

    private var gutschriften: [Buchung] {
        buchungen.filter { $0.art == .ausschuettung && Calendar.current.component(.year, from: $0.datum) == jahr }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                    jahresWahl
                    if Zugang.plus(core) {
                        MonatsStreifen(monate: Rechner.ausschuettungenProMonat(buchungen.map(\.daten), jahr: jahr))
                    } else {
                        PlusHinweis(titel: T("payouts.locked.title"), text: T("payouts.locked.text")) {
                            core.isPaywallPresented = true
                        }
                    }
                    summen
                    liste
                }
                .padding(stil.rand)
            }
            .papierGrund()
            .navigationTitle(T("tab.payouts"))
        }
    }

    private var jahresWahl: some View {
        HStack {
            Button { jahr -= 1 } label: { Image(systemName: "chevron.left") }
                .accessibilityLabel(T("payouts.year.prev"))
            Spacer()
            Text(String(jahr))
                .font(stil.titel)
                .foregroundStyle(stil.tinte)
            Spacer()
            Button { jahr += 1 } label: { Image(systemName: "chevron.right") }
                .accessibilityLabel(T("payouts.year.next"))
                .disabled(jahr >= Calendar.current.component(.year, from: .now))
        }
        .font(stil.textStark)
        .foregroundStyle(stil.tinte)
    }

    private var summen: some View {
        let daten = buchungen.map(\.daten)
        let summe = Rechner.steuerpflichtigeErtraege(daten, jahr: jahr)
        let steuer = Rechner.steuernAufAusschuettungen(daten, jahr: jahr)
        return VStack(alignment: .leading, spacing: 8) {
            BelegZeile(titel: T("payouts.sum"), wert: summe, stark: true)
            BelegZeile(titel: T("payouts.tax"), wert: steuer)
            BelegZeile(titel: T("payouts.net"), wert: max(0, summe - steuer))
        }
        .depotKarte()
    }

    private var liste: some View {
        VStack(alignment: .leading, spacing: 0) {
            Marke(T("payouts.list"))
                .padding(.bottom, 8)
            if gutschriften.isEmpty {
                Text(T("payouts.none"))
                    .font(stil.text)
                    .foregroundStyle(stil.gedaempft)
            }
            ForEach(gutschriften) { buchung in
                VStack(alignment: .leading, spacing: 2) {
                    Text(buchung.name.isEmpty ? buchung.isin : buchung.name)
                        .font(stil.textStark)
                        .foregroundStyle(stil.tinte)
                        .lineLimit(1)
                    BuchungsZeile(buchung: buchung)
                }
                .padding(.vertical, 8)
                Divider().overlay(stil.linie)
            }
        }
        .depotKarte(innen: 14)
    }
}

/// 12 Monatsstreifen: je Monat ein waagerechter Streifen, so lang wie die Ausschüttungen im Monat.
struct MonatsStreifen: View {
    let monate: [Double]

    private var groesster: Double { max(monate.max() ?? 0, 0.01) }

    private func monatsName(_ index: Int) -> String {
        let symbole = DateFormatter()
        symbole.locale = AppSprache.locale
        let namen = symbole.shortStandaloneMonthSymbols ?? []
        return index < namen.count ? namen[index] : String(index + 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Marke(T("payouts.calendar"))
            ForEach(0..<12, id: \.self) { index in
                HStack(spacing: 10) {
                    Text(monatsName(index))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .frame(width: 44, alignment: .leading)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(stil.linie).frame(height: 1)
                            Rectangle()
                                .fill(stil.messing)
                                .frame(width: monate[index] > 0 ? max(3, geo.size.width * CGFloat(monate[index] / groesster)) : 0,
                                       height: stil.streifenHoehe)
                        }
                        .frame(maxHeight: .infinity)
                    }
                    .frame(height: stil.streifenHoehe + 4)
                    Text(monate[index] > 0 ? monate[index].geld : "–")
                        .font(stil.notiz)
                        .monospacedDigit()
                        .foregroundStyle(stil.tinte)
                        .frame(width: 84, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .depotKarte()
    }
}
