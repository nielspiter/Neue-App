import SwiftUI
import SwiftData
import PhotoCore

/// Erträge: Jahr mit Pfeilen in der Titelzeile, netto erhalten groß, je Monat mit Zahlung ein Balken, darunter jede Gutschrift, neueste zuerst.
/// Kommende Monate gestrichelt nach dem Vorjahr, klar als Annahme.
struct AusschuettungenView: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    /// Neue Gestaltung zum Testen: zwölf Säulen statt einer Zeile je Monat.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(CoreServices.self) private var core
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @Query private var positionen: [Position]
    @State private var herkunft: Herkunft?
    @Environment(\.jetzt) private var jetzt
    /// `nil` = das laufende Jahr; so wechselt die Seite an Neujahr von selbst.
    @State private var gewaehlt: Int?
    /// Die große Zahl ist unter dem Titel verschwunden.
    @State private var zahlWeg = false

    private var heuer: Int { Calendar.app.component(.year, from: jetzt) }
    private var jahr: Int { min(gewaehlt ?? heuer, heuer) }

    private var auswertung: Rechner.AusschuettungsJahr {
        Rechner.ausschuettungsJahr(buchungen.map(\.daten), jahr: jahr)
    }

    /// „Mögliche Zahlungen nach dem Vorjahr“: nur für kommende Monate, als Annahme beschriftet.
    private var moeglich: [Double] {
        Rechner.erwartetProMonat(buchungen.map(\.daten), jahr: jahr, stichtag: jetzt)
    }

    var body: some View {
        let daten = auswertung
        let namen = Depotblatt.namen(positionen, buchungen)
        NavigationStack {
            HauptSeite(T("tab.payouts"), summe: zahlWeg ? daten.netto.geld : nil) { jahresWahl } inhalt: {
                VStack(alignment: .leading, spacing: 0) {
                    kopf(daten)
                    balken(daten)
                    annahmen
                    gutschriften(daten, namen: namen).padding(.top, 18)
                    if Zugang.plus(core, positionen) {
                        kennzahlen
                    } else {
                        PlusHinweis(titel: T("payouts.locked.title"), text: T("payouts.locked.text")) {
                            Kasse.shared.offen = true
                        }
                        .padding(.top, 24)
                    }
                    Text((daten.letzte.map { T("payouts.asof", $0.local(date: .numeric, time: .omitted)) + ". " } ?? "") + T("payouts.footnote"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .fixedSize(horizontal: false, vertical: true)
                        .nebenbei()
                        .padding(.top, 16)
                }
                .textGrenze()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, stil.rand)
                .padding(.top, 11)
                .padding(.bottom, 24)
            }
            .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
            .task {
                // Nur für Bildschirmfotos: `-shotOpen ertragszeile` tippt die neueste Gutschrift an.
                guard Foto.an, UserDefaults.standard.string(forKey: "shotOpen") == "ertragszeile" else { return }
                try? await Task.sleep(nanoseconds: 700_000_000)
                if let erste = auswertung.neuesteZuerst.first { zeige(erste) }
            }
            .grundFlaeche()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func zeige(_ daten: BuchungsDaten) {
        guard let buchung = buchungen.first(where: { $0.daten == daten }) else { return }
        herkunft = .von(buchung)
    }

    /// Was die gestrichelten Balken sind; Monat und Betrag stehen an ihnen.
    @ViewBuilder
    private var annahmen: some View {
        if moeglich.contains(where: { $0 > 0 }) {
            Text(T("payouts.possible.note"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
                .nebenbei()
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
    }

    private var jahresWahl: some View {
        HStack(spacing: 0) {
            Button { gewaehlt = jahr - 1 } label: { pfeil("chevron.left") }
                .accessibilityLabel(T("payouts.year.prev"))
            Text(String(jahr))
                .font(stil.reiheStark)
                .monospacedDigit()
                .fixedSize()
            Button { gewaehlt = jahr + 1 >= heuer ? nil : jahr + 1 } label: { pfeil("chevron.right").padding(.trailing, -14).opacity(jahr >= heuer ? 0.35 : 1) }
                .accessibilityLabel(T("payouts.year.next"))
                .disabled(jahr >= heuer)
        }
        .buttonStyle(.plain)
        .foregroundStyle(stil.akzent)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func pfeil(_ name: String) -> some View {
        Image(systemName: name).font(.system(size: 15, weight: .semibold)).frame(width: 44, height: 44).contentShape(Rectangle())
    }

    /// Netto erhalten groß, darunter höchstens eine Zeile (sehr große Schrift: zwei); rechts die Steuer, wenn eine einbehalten wurde.
    private func kopf(_ daten: Rechner.AusschuettungsJahr) -> some View {
        let gross = schriftgroesse.isAccessibilitySize
        let anzahl = daten.anzahl == 1 ? T("payouts.count.one") : T("payouts.count", String(daten.anzahl))
        // Brutto nur, wenn es sich vom Netto unterscheidet.
        let brutto = abs(daten.brutto - daten.netto) > 0.004 ? T("payouts.gross", daten.brutto.geld) : nil
        // Wurde nichts abgezogen, ist es dieselbe Zahl wie vor Steuern: Dann heißt sie auch nicht „netto“.
        let erhalten = T(brutto == nil ? "payouts.net.full" : "payouts.net.low")
        return VStack(alignment: .leading, spacing: 4) {
            Text(daten.netto.geld)
                .font(betraegeAus ? stil.depotwertPunkte : stil.depotwert)
                .foregroundStyle(stil.tinte)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .rollZahl(weg: $zahlWeg)
            Group {
                if daten.anzahl == 0 {
                    Text(T("payouts.none"))
                } else if gross {
                    Text(erhalten)
                    Text(anzahl)
                } else {
                    Text(erhalten + "\u{00A0}· " + anzahl)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            if let brutto, daten.anzahl > 0 {
                FlexZeile {
                    Text(brutto)
                    FlexLuecke()
                    if daten.steuer > 0 { Text(T("payouts.tax") + " " + daten.steuer.geld) }
                }
            }
        }
        .font(stil.zeile)
        .monospacedDigit()
        .foregroundStyle(stil.gedaempft)
        .nebenbei()
        .accessibilityElement(children: .combine)
    }

    /// Alle Gutschriften des Jahres, neueste zuerst; zusammen ergeben sie die große Zahl.
    private func gutschriften(_ daten: Rechner.AusschuettungsJahr, namen: [String: String]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(daten.neuesteZuerst.enumerated()), id: \.offset) { eintrag in
                GutschriftZeile(tag: eintrag.element.datum.tagMonat, name: namen[eintrag.element.isin.uppercased()] ?? eintrag.element.isin,
                                betrag: Rechner.netto(eintrag.element).geld)
                    .herkunftAntippbar { zeige(eintrag.element) }
                    .zeilenkante()
            }
            if daten.anzahl > 0 { Linie() }
        }
    }

    /// Kennzahlen der letzten zwölf Monate.
    @ViewBuilder
    private var kennzahlen: some View {
        let k = Rechner.ausschuettungsKennzahlen(buchungen.map(\.daten), positionen: positionen.map(\.daten), stichtag: jetzt)
        if k.letzte12 > 0 {
            VStack(alignment: .leading, spacing: 0) {
                Marke(T(ohneAbzug ? "payouts.figures" : "payouts.figures.before")).padding(.bottom, 10)
                kennzahl(T("payouts.last12"), k.letzte12.geld)
                kennzahl(T("payouts.permonth"), k.proMonat.geld)
                if let quote = k.aufEinstand { kennzahl(T("payouts.yoc"), quote.prozent) }
                Linie()
                // Oben steht, was ankam, hier der Betrag vor Steuern: Ein Satz sagt, warum beides gleich oder verschieden ist.
                Text(T("payouts.figures.note") + " " + T(ohneAbzug ? "payouts.figures.same" : "payouts.figures.differ"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .nebenbei()
                    .padding(.top, 12)
            }
            .padding(.top, 36)
        }
    }

    /// Wurde von keiner Gutschrift der letzten zwölf Monate etwas abgezogen?
    private var ohneAbzug: Bool {
        Self.ohneAbzug(buchungen.map(\.daten), stichtag: jetzt)
    }

    static func ohneAbzug(_ buchungen: [BuchungsDaten], stichtag: Date, calendar: Calendar = .app) -> Bool {
        let gutschriften = buchungen.filter { $0.art == .ausschuettung && Rechner.inLetzten12Monaten($0.datum, stichtag: stichtag, calendar: calendar) }
        return gutschriften.allSatisfy { abs(Rechner.netto($0) - $0.betrag) < 0.005 }
    }

    private func kennzahl(_ titel: String, _ wert: String) -> some View {
        let reihe = schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .center))
        return VStack(spacing: 0) {
            Linie()
            reihe {
                Text(titel).font(stil.reihe).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                if !schriftgroesse.isAccessibilitySize { Spacer(minLength: 12) }
                Text(wert).font(stil.reiheStark).monospacedDigit().foregroundStyle(stil.tinte).fixedSize()
            }
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, minHeight: 51, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .zeilenkante()
    }

    @ViewBuilder
    private func balken(_ daten: Rechner.AusschuettungsJahr) -> some View {
        let werte: [Double] = daten.monate.map { monat in monat.reduce(0) { $0 + Rechner.netto($1) } }
        let namen: [String] = (0..<12).map { monatsName($0) }
        if LookVariant.shown(lookRaw) == .bold {
            JahresSaeulen(werte: werte, moeglich: moeglich, namen: namen, kuerzel: kuerzel)
        } else {
            MonatsBalken(werte: werte, moeglich: moeglich, namen: namen)
        }
    }

    private var kuerzel: [String] {
        let symbole = DateFormatter()
        symbole.calendar = .app
        symbole.locale = AppSprache.locale
        return symbole.veryShortStandaloneMonthSymbols ?? []
    }

    private func monatsName(_ index: Int) -> String {
        let symbole = DateFormatter()
        symbole.calendar = .app
        symbole.locale = AppSprache.locale
        let namen = symbole.standaloneMonthSymbols ?? []
        return index < namen.count ? namen[index].satzanfang : String(index + 1)
    }
}

/// Die Monate mit Zahlung von Januar bis Dezember: Name, Balken, Betrag. Alle Balken haben denselben Maßstab, der größte Monat füllt die ganze Breite.
/// Mögliche Zahlungen sind gestrichelt.
struct MonatsBalken: View {
    struct Zeile: Identifiable, Equatable {
        /// Monat, 0 = Januar.
        let id: Int
        let betrag: Double
        let moeglich: Bool
    }

    let werte: [Double]
    let moeglich: [Double]
    let namen: [String]
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    /// Nur Monate, zu denen es einen Betrag gibt; was ankam, geht vor der Annahme.
    static func zeilen(werte: [Double], moeglich: [Double]) -> [Zeile] {
        (0..<12).compactMap { monat -> Zeile? in
            if werte.indices.contains(monat), werte[monat] > 0 { return Zeile(id: monat, betrag: werte[monat], moeglich: false) }
            if moeglich.indices.contains(monat), moeglich[monat] > 0 { return Zeile(id: monat, betrag: moeglich[monat], moeglich: true) }
            return nil
        }
    }

    /// Anteil am größten Monat (0 bis 1), ohne Stauchung.
    static func anteil(_ betrag: Double, groesster: Double) -> Double {
        betrag > 0 && groesster > 0 ? min(1, betrag / groesster) : 0
    }

    var body: some View {
        let zeilen = Self.zeilen(werte: werte, moeglich: moeglich)
        let groesster: Double = zeilen.map(\.betrag).max() ?? 0
        if !zeilen.isEmpty {
            Group {
                if schriftgroesse.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(zeilen) { zeile in
                            VStack(alignment: .leading, spacing: 6) {
                                FlexZeile(knapp: true) {
                                    monat(zeile)
                                    betrag(zeile)
                                }
                                balken(zeile, groesster)
                            }
                        }
                    }
                } else {
                    Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 12) {
                        ForEach(zeilen) { zeile in
                            GridRow {
                                monat(zeile)
                                balken(zeile, groesster)
                                betrag(zeile).gridColumnAlignment(.trailing)
                            }
                        }
                    }
                }
            }
            .padding(.top, 20)
        }
    }

    /// Vorgelesen wird je Monat eine Angabe: Name, Betrag und bei einer Annahme, dass es eine ist.
    private func monat(_ zeile: Zeile) -> some View {
        let name: String = namen.indices.contains(zeile.id) ? namen[zeile.id] : ""
        let teile: [String?] = [name, zeile.betrag.geld, zeile.moeglich ? T("payouts.possible.note") : nil]
        return Text(name).font(stil.zeile).foregroundStyle(stil.tinte).lineLimit(1).fixedSize()
            .accessibilityLabel(teile.compactMap { $0 }.joined(separator: ", "))
    }

    private func betrag(_ zeile: Zeile) -> some View {
        Text(zeile.betrag.geld).font(zeile.moeglich ? stil.zeile : stil.zeileStark).monospacedDigit()
            .foregroundStyle(zeile.moeglich ? stil.gedaempft : stil.tinte).lineLimit(1).fixedSize()
            .accessibilityHidden(true)
    }

    private func balken(_ zeile: Zeile, _ groesster: Double) -> some View {
        let form = RoundedRectangle(cornerRadius: 3, style: .continuous)
        return GeometryReader { geo in
            let breite: CGFloat = max(4, geo.size.width * CGFloat(Self.anteil(zeile.betrag, groesster: groesster)))
            Group {
                if zeile.moeglich {
                    form.strokeBorder(stil.akzent, style: StrokeStyle(lineWidth: 1, dash: stil.belegStrich))
                } else {
                    form.fill(stil.akzent)
                }
            }
            .frame(width: breite, height: geo.size.height)
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}

extension Rechner.AusschuettungsJahr {
    var neuesteZuerst: [BuchungsDaten] { monate.joined().sorted { $0.datum > $1.datum } }
}

/// Eine Gutschrift: Tag, Wertpapier, Nettobetrag. Bei sehr großer Schrift untereinander.
struct GutschriftZeile: View {
    let tag: String
    let name: String
    let betrag: String
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @ScaledMetric(relativeTo: .subheadline) private var tagBreite: CGFloat = 50
    /// Auf schmalen iPhones einen Punkt kleiner: So bleibt „Vanguard FTSE All-World“ in einer Zeile.
    private var schmal: Bool { Geraet.breite < 390 }

    var body: some View {
        VStack(spacing: 0) {
            Linie()
            // Der Pfeil wie in jeder anderen Belegliste: Ein Tipp öffnet den Beleg.
            Group {
                if schriftgroesse.isAccessibilitySize {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 4) {
                            tagText
                            nameText
                            betragText
                        }
                        Spacer(minLength: 0)
                        Pfeil()
                    }
                } else {
                    HStack(spacing: schmal ? 4 : 8) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            tagText.frame(width: tagBreite, alignment: .leading)
                            nameText
                            Spacer(minLength: 8)
                            betragText
                        }
                        Pfeil()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .monospacedDigit()
            .padding(.vertical, 3)
            .frame(minHeight: 45)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var tagText: some View { Text(tag).font(stil.zeile).foregroundStyle(stil.gedaempft).nebenbei() }

    private var nameText: some View {
        Text(name.festeStriche).font(schmal ? stil.text : stil.reihe).foregroundStyle(stil.tinte).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
    }

    private var betragText: some View { Text(betrag).font(schmal ? stil.textStark : stil.reiheStark).foregroundStyle(stil.tinte).fixedSize() }
}
