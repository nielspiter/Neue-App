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
                        MonatsStreifen(monate: Rechner.ausschuettungenProMonat(buchungen.map(\.daten), jahr: jahr),
                                       erwartet: Rechner.erwartetProMonat(buchungen.map(\.daten), jahr: jahr, stichtag: .now),
                                       gutschriften: gutschriften)
                        kennzahlen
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

    @Query private var positionen: [Position]

    private var kennzahlen: some View {
        let zahlen = Rechner.ausschuettungsKennzahlen(buchungen.map(\.daten), positionen: positionen.map(\.daten), stichtag: .now)
        return VStack(alignment: .leading, spacing: 8) {
            Marke(T("payouts.figures"))
            BelegZeile(titel: T("payouts.last12"), wert: zahlen.letzte12)
            BelegZeile(titel: T("payouts.permonth"), wert: zahlen.proMonat)
            if let prozent = zahlen.aufEinstand {
                HStack {
                    Text(T("payouts.yoc")).font(stil.text).foregroundStyle(stil.tinte)
                    Spacer()
                    Text(prozent.prozent).font(stil.zahl).monospacedDigit().foregroundStyle(stil.tinte)
                }
            }
            Text(T("payouts.figures.note")).font(stil.notiz).foregroundStyle(stil.gedaempft)
        }
        .depotKarte()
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
    var erwartet: [Double] = Array(repeating: 0, count: 12)
    var gutschriften: [Buchung] = []
    @State private var gewaehlt: Int?

    private var groesster: Double { max(monate.max() ?? 0, erwartet.max() ?? 0, 0.01) }

    private func zahler(_ index: Int) -> [Buchung] {
        gutschriften.filter { Calendar.current.component(.month, from: $0.datum) == index + 1 }
    }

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
                VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    Text(monatsName(index))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .frame(width: 44, alignment: .leading)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(stil.linie).frame(height: 1)
                            if erwartet[index] > 0 {
                                Rectangle()
                                    .stroke(stil.messing, style: StrokeStyle(lineWidth: stil.linieFein, dash: [3, 2]))
                                    .frame(width: max(3, geo.size.width * CGFloat(erwartet[index] / groesster)), height: stil.streifenHoehe)
                            }
                            Rectangle()
                                .fill(stil.messing)
                                .frame(width: monate[index] > 0 ? max(3, geo.size.width * CGFloat(monate[index] / groesster)) : 0,
                                       height: stil.streifenHoehe)
                        }
                        .frame(maxHeight: .infinity)
                    }
                    .frame(height: stil.streifenHoehe + 4)
                    Text(monate[index] > 0 ? monate[index].geld : (erwartet[index] > 0 ? "≈ " + erwartet[index].geld : "–"))
                        .font(stil.notiz)
                        .monospacedDigit()
                        .foregroundStyle(monate[index] > 0 ? stil.tinte : stil.gedaempft)
                        .frame(width: 84, alignment: .trailing)
                }
                .contentShape(Rectangle())
                .onTapGesture { gewaehlt = gewaehlt == index ? nil : index }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                if gewaehlt == index {
                    let liste = zahler(index)
                    if liste.isEmpty {
                        Text(erwartet[index] > 0 ? T("payouts.month.expected") : T("payouts.month.none"))
                            .font(stil.notiz).foregroundStyle(stil.gedaempft)
                            .padding(.leading, 54)
                    }
                    ForEach(liste) { buchung in
                        HStack {
                            Text(buchung.name.isEmpty ? buchung.isin : buchung.name)
                                .font(stil.notiz).foregroundStyle(stil.tinte).lineLimit(1)
                            Spacer()
                            Text(buchung.betrag.geld).font(stil.notiz).monospacedDigit().foregroundStyle(stil.tinte)
                        }
                        .padding(.leading, 54)
                    }
                }
                }
            }
            if erwartet.contains(where: { $0 > 0 }) {
                Text(T("payouts.expected.note")).font(stil.notiz).foregroundStyle(stil.gedaempft)
            }
        }
        .depotKarte()
    }
}
