import SwiftUI
import SwiftData

/// Wissen: oben ein Begriff aus dem eigenen Beleg, als Papier mit den eigenen Zahlen erklärt; darunter Suche und alle weiteren Begriffe.
/// Allgemeine Erklärungen, keine Empfehlung.
struct WissenView: View {
    struct Begriff: Identifiable {
        let titel: String
        let text: String
        var id: String { titel }
    }

    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @Query(sort: \Position.name) private var positionen: [Position]
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @State private var offen: Set<String> = []
    @State private var suche = ""
    @State private var herkunft: Herkunft?

    private var begriffe: [Begriff] {
        [
            Begriff(titel: T("glossary.orderfee.t"), text: T("glossary.orderfee.x")),
            Begriff(titel: T("glossary.ter.t"), text: T("glossary.ter.x")),
            Begriff(titel: T("glossary.etf.t"), text: T("glossary.etf.x")),
            Begriff(titel: T("glossary.acc.t"), text: T("glossary.acc.x")),
            Begriff(titel: T("glossary.dist.t"), text: T("glossary.dist.x")),
            Begriff(titel: T("glossary.prepay.t"), text: T("glossary.prepay.x")),
            Begriff(titel: T("glossary.exemption.t"), text: T("glossary.exemption.x")),
            Begriff(titel: T("glossary.isin.t"), text: T("glossary.isin.x")),
            Begriff(titel: T("glossary.spread.t"), text: T("glossary.spread.x"))
        ]
    }

    private var gefiltert: [Begriff] {
        let s = suche.trimmingCharacters(in: .whitespaces)
        guard !s.isEmpty else {
            // Der Begriff, der oben am eigenen Beleg erklärt wird, steht nicht noch einmal in der Liste.
            return begriffe.filter { $0.titel != eigenesBeispiel?.wort }
        }
        return begriffe.filter { $0.titel.localizedCaseInsensitiveContains(s) || $0.text.localizedCaseInsensitiveContains(s) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
            SeitenKopf(T("tab.knowledge"))
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    suchfeld
                    if suche.isEmpty, let beispiel = eigenesBeispiel {
                        beispielKarte(beispiel)
                            .padding(.top, 24)
                    }
                    Marke(suche.isEmpty && eigenesBeispiel != nil ? T("glossary.more") : T("glossary.intro"))
                        .padding(.top, stil.abstandAbschnitt)
                        .padding(.bottom, 4)
                    if gefiltert.isEmpty {
                        Text(T("glossary.none"))
                            .font(stil.text)
                            .foregroundStyle(stil.gedaempft)
                            .padding(.vertical, 14)
                    }
                    ForEach(gefiltert) { begriff in
                        zeile(begriff)
                    }
                }
                .textGrenze()
                .padding(.horizontal, stil.rand)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            }
            .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
            .grundFlaeche()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var suchfeld: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(stil.gedaempft)
                .accessibilityHidden(true)
            TextField(T("glossary.search"), text: $suche, prompt: Text(T("glossary.search")).foregroundStyle(stil.gedaempft))
                .font(stil.reihe)
                .foregroundStyle(stil.tinte)
                .autocorrectionDisabled()
        }
        .frame(minHeight: 48)
        .overlay(alignment: .bottom) { Linie(farbe: stil.papierRand) }
    }

    private func zeile(_ begriff: Begriff) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                if offen.contains(begriff.id) { offen.remove(begriff.id) } else { offen.insert(begriff.id) }
            } label: {
                HStack(alignment: .center, spacing: 8) {
                    Text(begriff.titel)
                        .font(stil.reihe)
                        .foregroundStyle(stil.tinte)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Pfeil(nach: offen.contains(begriff.id) ? "chevron.up" : "chevron.down")
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("glossary.hint"))
            if offen.contains(begriff.id) {
                Text(begriff.text)
                    .font(stil.text)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .overlay(alignment: .top) { Linie() }
    }

    // MARK: Begriff am eigenen Beleg

    /// Ein Begriff, erklärt mit den eigenen Zahlen.
    struct Beispiel {
        let herkunft: String
        let wort: String
        let frage: String
        let erklaerung: String
        /// Zeilen des Papiers; `markiert` ist der erklärte Begriff.
        let zeilen: [Herkunft.Zeile]
        let markiert: Int
        /// Nur, wo kein Beleg die Rechnung zeigt.
        var rechnung: String? = nil
        /// Buchung und Betrag dahinter, für die Belegzeile.
        var buchung: Buchung?
        var betrag = 0.0
    }

    /// Zuerst die Gebühr der neuesten Kauf- oder Verkaufsabrechnung, sonst die laufenden Kosten eines Fonds im Depot.
    private var eigenesBeispiel: Beispiel? {
        if let b = buchungen.first(where: { ($0.art == .kauf || $0.art == .verkauf) && $0.gebuehren > 0 && $0.betrag > 0 }) {
            let kauf = b.art == .kauf
            return Beispiel(herkunft: T("glossary.own.from", b.art.titel, b.datum.local(date: .numeric, time: .omitted)),
                            wort: T("glossary.orderfee.t"),
                            frage: T("glossary.own.fee.q", b.gebuehren.geld),
                            erklaerung: kauf ? T("glossary.own.fee.buy") : T("glossary.own.fee.sell"),
                            zeilen: [Herkunft.Zeile(links: T("field.amount"), rechts: b.betrag.geld),
                                     Herkunft.Zeile(links: T("glossary.orderfee.t"), rechts: b.gebuehren.geld),
                                     Herkunft.Zeile(links: T("field.total"), rechts: Depotblatt.ausmachend(b).geld)],
                            markiert: 1, buchung: b, betrag: b.gebuehren)
        }
        if let p = positionen.filter({ ($0.laufendeKostenProzent ?? 0) > 0 && $0.wert > 0 }).max(by: { $0.wert < $1.wert }),
           let ter = p.laufendeKostenProzent {
            let prozent = (ter / 100).formatted(.percent.precision(.fractionLength(2)).locale(AppSprache.locale))
            let kosten = p.wert * ter / 100
            return Beispiel(herkunft: T("glossary.own.position", p.name),
                            wort: T("glossary.ter.t"),
                            frage: T("glossary.own.ter.q", prozent),
                            erklaerung: T("glossary.own.ter.x"),
                            zeilen: [Herkunft.Zeile(links: T("glossary.ter.t"), rechts: prozent)], markiert: 0,
                            rechnung: p.wert.geld + " × " + prozent + " ≈ " + kosten.geld)
        }
        return nil
    }

    private func beispielKarte(_ b: Beispiel) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(b.herkunft)
                .font(stil.notiz)
                .monospacedDigit()
                .foregroundStyle(stil.gedaempft)
                .fixedSize(horizontal: false, vertical: true)
                .nebenbei()
            VStack(spacing: 0) {
                ForEach(Array(b.zeilen.enumerated()), id: \.offset) { i, zeile in
                    PapierZeile(links: zeile.links, rechts: zeile.rechts, markiert: i == b.markiert, blass: i != b.markiert)
                }
            }
            .padding(.vertical, 8)
            .papier()
            .herkunftAntippbar { if let buchung = b.buchung { herkunft = .von(buchung, wert: b.betrag, feld: .gebuehren) } }
            .disabled(b.buchung == nil)
            .padding(.top, 12)
            Text(b.frage)
                .font(stil.kopf)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .nebenbei()
                .padding(.top, 24)
                .accessibilityAddTraits(.isHeader)
            Text(b.erklaerung)
                .font(stil.reihe)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            if let rechnung = b.rechnung {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("glossary.own.ter.example")).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei()
                    Text(rechnung).font(stil.zahl).monospacedDigit().foregroundStyle(stil.tinte)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            }
        }
        .accessibilityElement(children: .contain)
    }
}
