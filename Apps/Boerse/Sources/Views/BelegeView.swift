import SwiftUI
import SwiftData

/// Der Stapel aufgefächert: alle Belege, aus denen der heutige Bestand entstand, neueste zuerst, je Beleg genau eine Linie.
struct BelegeView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Query(sort: \Position.name) private var positionen: [Position]
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @State private var herkunft: Herkunft?

    var body: some View {
        let bewegt = Depotblatt.bewegungen(positionen: positionen, buchungen: buchungen)
        let belege = bewegt.filter { $0.quelle == .dokument }
        let eigene = bewegt.filter { $0.quelle != .dokument }
        let namen = Depotblatt.namen(positionen, buchungen)
        RollSeite {
            VStack(alignment: .leading, spacing: 0) {
                Titel(belege.isEmpty ? T("depot.from.hand") : Anzahl.text(belege.count, "count.slips"))
                if let kurse = Self.kurssatz(positionen) {
                    Text(kurse).font(stil.zeile).monospacedDigit().foregroundStyle(stil.gedaempft).nebenbei().padding(.top, 5)
                }
                ForEach(Array(Self.jahre(belege).enumerated()), id: \.element.jahr) { rang, gruppe in
                    abschnitt(String(gruppe.jahr), gruppe.belege, namen, mitJahr: false).padding(.top, rang == 0 ? 20 : 26)
                }
                if !eigene.isEmpty {
                    abschnitt(belege.isEmpty ? nil : T("depot.from.hand"), eigene, namen, mitJahr: true).padding(.top, 24)
                }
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
        .task {
            // Nur für Bildschirmfotos: `-shotOpen belegzeile` tippt den neuesten Beleg an.
            guard UserDefaults.standard.string(forKey: "shotOpen") == "belegzeile" else { return }
            try? await Task.sleep(nanoseconds: 400_000_000)
            if let erster = Depotblatt.bewegungen(positionen: positionen, buchungen: buchungen).first { herkunft = .von(erster) }
        }
    }

    private func abschnitt(_ titel: String?, _ liste: [Buchung], _ namen: [String: String], mitJahr: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let titel { Marke(titel).padding(.bottom, 7) }
            ForEach(liste) { b in
                BelegListenZeile(titel: namen[b.isin.uppercased()] ?? b.isin, zusatz: Self.zusatz(b, mitJahr: mitJahr),
                                 betrag: b.art.nenntBestand && b.betrag == 0 ? nil : Depotblatt.ausmachend(b).geld)
                    .herkunftAntippbar { herkunft = .von(b) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Self.vorgelesen(b, name: namen[b.isin.uppercased()] ?? b.isin))
                    .accessibilityHint(T("source.hint"))
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { herkunft = .von(b) }
            }
        }
    }

    static func jahre(_ belege: [Buchung], calendar: Calendar = .app) -> [(jahr: Int, belege: [Buchung])] {
        Dictionary(grouping: belege) { calendar.component(.year, from: $0.datum) }
            .map { (jahr: $0.key, belege: $0.value.sorted { $0.datum > $1.datum }) }
            .sorted { $0.jahr > $1.jahr }
    }

    /// „Kauf 18.11. · 5 Stück“; das Jahr steht über der Gruppe, sonst im Datum.
    static func zusatz(_ b: Buchung, mitJahr: Bool) -> String {
        let tag = mitJahr ? b.datum.local(date: .numeric, time: .omitted) : b.datum.tagMonat
        return b.art.titel + " " + tag + (b.art.bewegtStuecke ? "\u{00A0}· " + stueck(b) : "")
    }

    static func vorgelesen(_ b: Buchung, name: String) -> String {
        [name, b.art.titel, b.datum.local(date: .long, time: .omitted), stueck(b), b.art == .bestand ? nil : Depotblatt.ausmachend(b).geld].compactMap { $0 }.joined(separator: ", ")
    }

    private static func stueck(_ b: Buchung) -> String {
        b.art == .kapitalmassnahme ? T("field.pieces.after") + " " + b.stueck.eingabe : Stueckzahl.text(b.stueck)
    }

    /// Nur wenn Kurse von Hand sind; der Tag steht nur da, wenn er für alle gilt.
    static func kurssatz(_ positionen: [Position]) -> String? {
        let vonHand = positionen.filter(\.kursVonHand)
        guard let erste = vonHand.first else { return nil }
        let tag = erste.kursStand.local(date: .numeric, time: .omitted)
        let einheitlich = vonHand.count == positionen.count && vonHand.allSatisfy { $0.kursStand.local(date: .numeric, time: .omitted) == tag }
        return einheitlich ? T("slips.prices", tag) : T("slips.prices.mixed")
    }
}

/// Buchungen, zu denen kein Bestand gehört: Gebühren, Steuern und Käufe oder Verkäufe von Papieren, die nicht (mehr) im Depot liegen. Sie zählen in
/// Kosten und Steuern mit; ohne diese Seite ließe sich ein Fehler darin nie finden. Ausschüttungen stehen unter „Erträge“.
struct WeitereBuchungenView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Query private var positionen: [Position]
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @State private var herkunft: Herkunft?

    static func liste(positionen: [Position], buchungen: [Buchung]) -> [Buchung] {
        let gehalten = Set(positionen.map { $0.isin.uppercased() })
        return buchungen.filter { b in
            guard !b.beispiel, b.art != .ausschuettung else { return false }
            return !b.art.bewegtStuecke || !gehalten.contains(b.isin.uppercased())
        }
    }

    var body: some View {
        let namen = Depotblatt.namen(positionen, buchungen)
        RollSeite {
            VStack(alignment: .leading, spacing: 0) {
                Titel(T("other.title"))
                Text(T("other.note")).font(stil.reihe).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8).padding(.bottom, 20)
                ForEach(Self.liste(positionen: positionen, buchungen: buchungen)) { b in
                    BelegListenZeile(titel: Self.titel(b, namen), zusatz: BelegeView.zusatz(b, mitJahr: true),
                                     betrag: b.art.nenntBestand && b.betrag == 0 ? nil : Depotblatt.ausmachend(b).geld)
                        .herkunftAntippbar { herkunft = .von(b) }
                }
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

    /// Eine Gebühr trägt oft keine Kennung: dann ihr Name, sonst die Art.
    private static func titel(_ b: Buchung, _ namen: [String: String]) -> String {
        if let name = namen[b.isin.uppercased()], !b.isin.isEmpty { return name }
        if !b.name.isEmpty { return b.name }
        return b.isin.isEmpty ? b.art.titel : b.isin
    }
}

extension View {
    /// Unterseite: Die Überschrift steht auf der Seite, in der Leiste nur der Pfeil zurück.
    func unterseite() -> some View {
        navigationTitle(Text(verbatim: ""))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarRole(.editor)
    }
}
