import SwiftUI
import SwiftData
import PhotoCore

/// Ausschüttungen (Runde 3, astra-y „Monatslauf“): Jahr mit Pfeilen, netto erhalten groß und einbehaltene Steuer,
/// Monat für Monat die erfassten Gutschriften. Nur erfasste Belege, keine Schätzung.
struct AusschuettungenView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Environment(CoreServices.self) private var core
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @Query private var positionen: [Position]
    @State private var jahr = Calendar.current.component(.year, from: .now)

    private var auswertung: Rechner.AusschuettungsJahr {
        Rechner.ausschuettungsJahr(buchungen.map(\.daten), jahr: jahr)
    }

    /// Name je ISIN: aus der Position, sonst aus der Buchung.
    private var namenJeISIN: [String: String] {
        var ergebnis: [String: String] = [:]
        for position in positionen where !position.name.isEmpty {
            ergebnis[position.isin.uppercased()] = position.name
        }
        for buchung in buchungen where !buchung.name.isEmpty && ergebnis[buchung.isin.uppercased()] == nil {
            ergebnis[buchung.isin.uppercased()] = buchung.name
        }
        return ergebnis
    }

    var body: some View {
        let daten = auswertung
        let namen = namenJeISIN
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                    jahresWahl
                    kopf(daten)
                    if Zugang.plus(core) {
                        monatsListe(daten, namen: namen)
                    } else {
                        PlusHinweis(titel: T("payouts.locked.title"), text: T("payouts.locked.text")) {
                            core.isPaywallPresented = true
                        }
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(daten.monate.joined().enumerated()), id: \.offset) { eintrag in
                                GutschriftZeile(buchung: eintrag.element, name: namen[eintrag.element.isin.uppercased()] ?? eintrag.element.isin)
                            }
                        }
                    }
                    Text(T("payouts.footnote"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(stil.rand)
            }
            .grundFlaeche()
            .navigationTitle(T("tab.payouts"))
        }
    }

    private var jahresWahl: some View {
        HStack(spacing: 18) {
            Button { jahr -= 1 } label: { Image(systemName: "chevron.left") }
                .accessibilityLabel(T("payouts.year.prev"))
            Text(String(jahr))
                .font(stil.abschnitt)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
            Button { jahr += 1 } label: { Image(systemName: "chevron.right") }
                .accessibilityLabel(T("payouts.year.next"))
                .disabled(jahr >= Calendar.current.component(.year, from: .now))
            Spacer()
        }
        .font(stil.textStark)
        .foregroundStyle(stil.akzent)
    }

    /// Netto erhalten groß, rechts die einbehaltene Steuer, darunter brutto, Anzahl und Stand.
    private func kopf(_ daten: Rechner.AusschuettungsJahr) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .lastTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(daten.netto.geld)
                        .font(stil.gesamtwert)
                        .monospacedDigit()
                        .foregroundStyle(stil.tinte)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(T("payouts.net.title"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(daten.steuer.geld)
                        .font(stil.zahl)
                        .monospacedDigit()
                        .foregroundStyle(stil.tinte)
                    Text(T("payouts.tax"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
            }
            if daten.anzahl > 0, let letzte = daten.letzte {
                Text(daten.anzahl == 1
                     ? T("payouts.summary.one", daten.brutto.geld, letzte.local(date: .numeric, time: .omitted))
                     : T("payouts.summary", daten.brutto.geld, String(daten.anzahl), letzte.local(date: .numeric, time: .omitted)))
                    .font(stil.notiz)
                    .monospacedDigit()
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("payouts.none"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Januar bis Dezember: leere Monate als dünne Zeile, Monate nach heute „Noch nicht im Auszug“.
    private func monatsListe(_ daten: Rechner.AusschuettungsJahr, namen: [String: String]) -> some View {
        let heute = Calendar.current.dateComponents([.year, .month], from: .now)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("payouts.months.header"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
                .padding(.bottom, 8)
            Rectangle().fill(stil.linie).frame(height: stil.linieFein)
                .padding(.bottom, 6)
            ForEach(0..<12, id: \.self) { index in
                let liste = index < daten.monate.count ? daten.monate[index] : []
                let spaeter = jahr == (heute.year ?? 0) && index + 1 > (heute.month ?? 12)
                HStack(alignment: liste.isEmpty ? .center : .top, spacing: 12) {
                    Text(monatsName(index))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .frame(width: 40, alignment: .leading)
                        .padding(.top, liste.isEmpty ? 0 : 3)
                    if liste.isEmpty {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                                .fill(stil.linie)
                                .frame(width: 3, height: 12)
                            if spaeter {
                                Text(T("payouts.future"))
                                    .font(stil.notiz)
                                    .foregroundStyle(stil.gedaempft)
                                Spacer(minLength: 0)
                            } else {
                                Rectangle().fill(stil.linie).frame(height: stil.linieFein)
                            }
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(liste.enumerated()), id: \.offset) { eintrag in
                                GutschriftZeile(buchung: eintrag.element,
                                                name: namen[eintrag.element.isin.uppercased()] ?? eintrag.element.isin)
                            }
                        }
                    }
                }
                .padding(.vertical, liste.isEmpty ? 5 : 9)
            }
        }
    }

    private func monatsName(_ index: Int) -> String {
        let symbole = DateFormatter()
        symbole.locale = AppSprache.locale
        let namen = symbole.shortStandaloneMonthSymbols ?? []
        return index < namen.count ? namen[index] : String(index + 1)
    }
}

/// Eine Gutschrift: feiner Petrol-Strich links, Wertpapier, Datum und Steuer, Nettobetrag rechts.
struct GutschriftZeile: View {
    let buchung: BuchungsDaten
    let name: String

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .lineLimit(2)
                Text(T("payouts.row.tax", buchung.datum.local(.dateTime.day(.twoDigits).month(.twoDigits)), max(0, buchung.steuern).geld))
                    .font(stil.notiz)
                    .monospacedDigit()
                    .foregroundStyle(stil.gedaempft)
            }
            Spacer(minLength: 8)
            Text(Rechner.netto(buchung).geld)
                .font(stil.textStark)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
        }
        .padding(.leading, 15)
        .background(alignment: .leading) {
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(stil.akzent)
                .frame(width: 3)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}
