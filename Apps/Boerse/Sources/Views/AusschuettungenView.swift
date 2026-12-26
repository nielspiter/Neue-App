import SwiftUI
import SwiftData
import PhotoCore

/// Erträge: Jahr mit Pfeilen in der Titelzeile, netto erhalten groß, das Jahr als zwölf Säulen, darunter jede Gutschrift, neueste zuerst.
/// Kommende Monate gestrichelt nach dem Vorjahr, klar als Annahme.
struct AusschuettungenView: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Environment(CoreServices.self) private var core
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @Query private var positionen: [Position]
    @State private var herkunft: Herkunft?
    @Environment(\.jetzt) private var jetzt
    /// `nil` = das laufende Jahr; so wechselt die Seite an Neujahr von selbst.
    @State private var gewaehlt: Int?
    /// Die große Zahl ist unter dem Titel verschwunden.
    @State private var zahlWeg = false

    private var heuer: Int { Calendar.current.component(.year, from: jetzt) }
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
                    JahresSaeulen(werte: daten.monate.map { $0.reduce(0) { $0 + Rechner.netto($1) } }, moeglich: moeglich,
                                  namen: (0..<12).map { monatsName($0, kurz: true) })
                        .padding(.top, 20)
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

    /// Jede Annahme auch als Zahl, nicht nur als Säule.
    @ViewBuilder
    private var annahmen: some View {
        if moeglich.contains(where: { $0 > 0 }) {
            VStack(alignment: .leading, spacing: 8) {
                Text(moeglich.enumerated().filter { $0.element > 0 }.map { monatsName($0.offset, kurz: false) + " " + $0.element.geld }
                    .joined(separator: "\u{00A0}· "))
                    .font(stil.text)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                Text(T("payouts.possible.note"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .nebenbei()
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 16)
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
        // Zahl und Unterzeile gehen zusammen: Nie steht „netto erhalten“ ohne seine Zahl da.
        .rollZahl(weg: $zahlWeg)
    }

    /// Alle Gutschriften des Jahres, neueste zuerst; zusammen ergeben sie die große Zahl.
    private func gutschriften(_ daten: Rechner.AusschuettungsJahr, namen: [String: String]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(daten.neuesteZuerst.enumerated()), id: \.offset) { eintrag in
                GutschriftZeile(tag: eintrag.element.datum.tagMonat, name: namen[eintrag.element.isin.uppercased()] ?? eintrag.element.isin,
                                betrag: Rechner.netto(eintrag.element).geld)
                    .herkunftAntippbar { zeige(eintrag.element) }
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

    static func ohneAbzug(_ buchungen: [BuchungsDaten], stichtag: Date, calendar: Calendar = .current) -> Bool {
        let beginn = calendar.date(byAdding: .month, value: -12, to: stichtag) ?? stichtag
        return buchungen.filter { $0.art == .ausschuettung && $0.datum > beginn && $0.datum <= stichtag }.allSatisfy { abs(Rechner.netto($0) - $0.betrag) < 0.005 }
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
    }

    private func monatsName(_ index: Int, kurz: Bool) -> String {
        let symbole = DateFormatter()
        symbole.locale = AppSprache.locale
        let namen = (kurz ? symbole.veryShortStandaloneMonthSymbols : symbole.shortStandaloneMonthSymbols) ?? []
        return index < namen.count ? namen[index] : String(index + 1)
    }
}

/// Das Jahr als zwölf Säulen (Design-Abnahme D3): das Bild 124 hoch, leere Monate als feiner Strich, mögliche Zahlungen gestrichelt.
struct JahresSaeulen: View {
    let werte: [Double]
    let moeglich: [Double]
    let namen: [String]

    static let voll: CGFloat = 80

    /// Höhe einer Säule; der größte Monat (auch ein möglicher) füllt die ganze Höhe.
    static func hoehe(_ wert: Double, groesster: Double) -> CGFloat {
        wert > 0 && groesster > 0 ? max(4, voll * CGFloat(wert / groesster)) : 2
    }

    var body: some View {
        let groesster = max(werte.max() ?? 0, moeglich.max() ?? 0)
        let hoechster = groesster > 0 ? werte.firstIndex(of: groesster) : nil
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(0..<12, id: \.self) { index in
                let wert = index < werte.count ? werte[index] : 0
                let annahme = index < moeglich.count ? moeglich[index] : 0
                VStack(spacing: 6) {
                    Group {
                        if wert > 0 {
                            RoundedRectangle(cornerRadius: 4, style: .continuous).fill(stil.akzent)
                                .frame(height: Self.hoehe(wert, groesster: groesster))
                        } else if annahme > 0 {
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .stroke(stil.akzent, style: StrokeStyle(lineWidth: 1, dash: stil.belegStrich))
                                .frame(height: Self.hoehe(annahme, groesster: groesster))
                        } else {
                            Rectangle().fill(stil.linie).frame(height: 2)
                        }
                    }
                    .frame(height: Self.voll, alignment: .bottom)
                    // Der höchste Monat nennt seinen Betrag, daran lassen sich die anderen ablesen.
                    .overlay(alignment: .top) {
                        if index == hoechster {
                            Text(groesster.geldGanz).font(Stil.schrift(.figtree, .semibold, 13, .footnote)).monospacedDigit()
                                .foregroundStyle(stil.tinte).lineLimit(1).fixedSize()
                                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                                // An den Rändern nach innen, damit nichts aus dem Bild läuft.
                                .offset(x: index < 1 ? 14 : index > 10 ? -14 : 0, y: -20)
                        }
                    }
                    Text(index < namen.count ? namen[index] : "").font(stil.notiz).foregroundStyle(stil.gedaempft).lineLimit(1).fixedSize()
                        // Zwölf Buchstaben nebeneinander: größer passt nicht, die Liste darunter wächst voll mit.
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 20)
        // Die Liste und die Zeile der Annahmen darunter nennen jeden Monat mit Betrag; hier zählt nur das Bild.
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
                    HStack(spacing: 8) {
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
        Text(name.festeStriche).font(stil.reihe).foregroundStyle(stil.tinte).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
    }

    private var betragText: some View { Text(betrag).font(stil.reiheStark).foregroundStyle(stil.tinte).fixedSize() }
}
