import SwiftUI
import SwiftData

/// Wissen, Platz 1 „Wörter am eigenen Beleg“ (Astra 3X, Claude blind Platz 1): oben ein Begriff aus der eigenen Abrechnung,
/// mit den eigenen Zahlen erklärt; darunter Suche und alle Begriffe. Allgemeine Erklärungen, keine Empfehlung.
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
        guard !s.isEmpty else { return begriffe }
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
                            .padding(.top, stil.abstandAbschnitt)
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
                    Text(T("disclaimer.line"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .padding(.top, stil.abstandAbschnitt)
                }
                .padding(stil.rand)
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
                .font(stil.text)
                .foregroundStyle(stil.tinte)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(stil.karte, in: RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous))
    }

    private func zeile(_ begriff: Begriff) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                if offen.contains(begriff.id) { offen.remove(begriff.id) } else { offen.insert(begriff.id) }
            } label: {
                HStack(alignment: .firstTextBaseline) {
                    Text(begriff.titel)
                        .font(stil.text)
                        .foregroundStyle(stil.tinte)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: offen.contains(begriff.id) ? "chevron.down" : "chevron.right")
                        .font(stil.notiz)
                        .foregroundStyle(stil.akzent)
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
        .padding(.vertical, 13)
        .overlay(alignment: .bottom) { Rectangle().fill(stil.linie).frame(height: 1) }
    }

    // MARK: Begriff am eigenen Beleg

    /// Ein Begriff, erklärt mit den eigenen Zahlen.
    struct Beispiel {
        let herkunft: String
        let wort: String
        let wert: String
        let frage: String
        let erklaerung: String
        let rechnungTitel: String?
        let rechnung: String?
        /// Buchung und Betrag dahinter, für die Belegzeile.
        var buchung: Buchung?
        var betrag = 0.0
    }

    /// Zuerst die Gebühr der neuesten Kauf- oder Verkaufsabrechnung, sonst die laufenden Kosten eines Fonds im Depot.
    private var eigenesBeispiel: Beispiel? {
        if let b = buchungen.first(where: { ($0.art == .kauf || $0.art == .verkauf) && $0.gebuehren > 0 && $0.betrag > 0 }) {
            let kauf = b.art == .kauf
            let summe = kauf ? b.betrag + b.gebuehren : b.betrag - b.gebuehren
            let rechnung = b.betrag.geld + (kauf ? " + " : " − ") + b.gebuehren.geld + " = " + summe.geld
            return Beispiel(herkunft: T("glossary.own.from", b.art.titel, b.datum.local(date: .numeric, time: .omitted)),
                            wort: T("glossary.orderfee.t"),
                            wert: b.gebuehren.geld,
                            frage: T("glossary.own.fee.q", b.gebuehren.geld),
                            erklaerung: kauf ? T("glossary.own.fee.buy") : T("glossary.own.fee.sell"),
                            rechnungTitel: b.stueck > 0 ? T("glossary.own.fee.example", b.art.titel, b.stueck.eingabe) : nil,
                            rechnung: rechnung, buchung: b, betrag: b.gebuehren)
        }
        if let p = positionen.filter({ ($0.laufendeKostenProzent ?? 0) > 0 && $0.wert > 0 }).max(by: { $0.wert < $1.wert }),
           let ter = p.laufendeKostenProzent {
            let prozent = (ter / 100).formatted(.percent.precision(.fractionLength(2)).locale(AppSprache.locale))
            let kosten = p.wert * ter / 100
            return Beispiel(herkunft: T("glossary.own.position", p.name),
                            wort: T("glossary.ter.t"),
                            wert: prozent,
                            frage: T("glossary.own.ter.q", prozent),
                            erklaerung: T("glossary.own.ter.x"),
                            rechnungTitel: T("glossary.own.ter.example"),
                            rechnung: p.wert.geld + " × " + prozent + " ≈ " + kosten.geld)
        }
        return nil
    }

    private func beispielKarte(_ b: Beispiel) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(b.herkunft)
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
            PapierZeile(links: b.wort, rechts: b.wert, markiert: true)
                // Ohne Papier darunter: Der Text steht auf der Kante der Seite.
                .padding(.horizontal, -16)
                .herkunftAntippbar { if let buchung = b.buchung { herkunft = .von(buchung, wert: b.betrag) } }
                .disabled(b.buchung == nil)
            Text(b.frage)
                .font(stil.titel)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
            Text(b.erklaerung)
                .font(stil.text)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            if let rechnung = b.rechnung {
                VStack(alignment: .leading, spacing: 4) {
                    if let titel = b.rechnungTitel {
                        Text(titel).font(stil.notiz).foregroundStyle(stil.gedaempft)
                    }
                    Text(rechnung).font(stil.zahl).monospacedDigit().foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.leading, 12)
                .overlay(alignment: .leading) { Rectangle().fill(stil.akzent).frame(width: 2) }
                .padding(.top, 6)
            }
        }
        .accessibilityElement(children: .contain)
    }
}
