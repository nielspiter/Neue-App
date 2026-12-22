import SwiftUI
import SwiftData
import PhotoCore

/// Ausschüttungen (Runde 3, astra-y „Monatslauf“): Jahr mit Pfeilen, netto erhalten groß und einbehaltene Steuer,
/// Monat für Monat die erfassten Gutschriften. Kommende Monate gestrichelt nach dem Vorjahr, klar als Annahme.
struct AusschuettungenView: View {
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    @Environment(CoreServices.self) private var core
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @Query private var positionen: [Position]
    @State private var herkunft: Herkunft?
    @State private var jahr = Calendar.current.component(.year, from: .now)

    private var auswertung: Rechner.AusschuettungsJahr {
        Rechner.ausschuettungsJahr(buchungen.map(\.daten), jahr: jahr)
    }

    /// „Mögliche Zahlungen nach dem Vorjahr“: nur für kommende Monate, als Annahme beschriftet.
    private var moeglich: [Double] {
        Rechner.erwartetProMonat(buchungen.map(\.daten), jahr: jahr, stichtag: .now)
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
            VStack(spacing: 0) {
            SeitenKopf(T("tab.payouts"))
            ScrollView {
                VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                    jahresWahl
                    kopf(daten)
                    JahresSaeulen(werte: daten.monate.map { $0.reduce(0) { $0 + Rechner.netto($1) } }, moeglich: moeglich,
                                  namen: (0..<12).map { monatsName($0, kurz: true) })
                    if moeglich.contains(where: { $0 > 0 }) {
                        // Jede Annahme auch als Zahl, nicht nur als Säule.
                        Text(moeglich.enumerated().filter { $0.element > 0 }.map { monatsName($0.offset, kurz: false) + " " + $0.element.geld }
                            .joined(separator: " · "))
                            .font(stil.text)
                            .monospacedDigit()
                            .foregroundStyle(stil.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("payouts.possible.note"))
                            .font(stil.notiz)
                            .foregroundStyle(stil.gedaempft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if Zugang.plus(core) {
                        monatsListe(daten, namen: namen)
                    } else {
                        PlusHinweis(titel: T("payouts.locked.title"), text: T("payouts.locked.text")) {
                            Kasse.shared.offen = true
                        }
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(daten.monate.joined().enumerated()), id: \.offset) { eintrag in
                                GutschriftZeile(buchung: eintrag.element, name: namen[eintrag.element.isin.uppercased()] ?? eintrag.element.isin)
                                    .herkunftAntippbar { zeige(eintrag.element) }
                            }
                        }
                    }
                    Text((daten.letzte.map { T("payouts.asof", $0.local(date: .numeric, time: .omitted)) + ". " } ?? "") + T("payouts.footnote"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(stil.rand)
            }
            }
            .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
            .grundFlaeche()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func zeige(_ daten: BuchungsDaten) {
        guard let buchung = buchungen.first(where: { $0.daten == daten }) else { return }
        herkunft = .von(buchung, wert: Rechner.netto(daten))
    }

    private var jahresWahl: some View {
        HStack(spacing: 4) {
            Button { jahr -= 1 } label: { pfeil("chevron.left").padding(.leading, -12) }
                .accessibilityLabel(T("payouts.year.prev"))
            Text(String(jahr))
                .font(stil.abschnitt)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
            Button { jahr += 1 } label: { pfeil("chevron.right") }
                .accessibilityLabel(T("payouts.year.next"))
                .disabled(jahr >= Calendar.current.component(.year, from: .now))
            Spacer()
        }
        .font(stil.textStark)
        .foregroundStyle(stil.akzent)
    }

    private func pfeil(_ name: String) -> some View {
        Image(systemName: name).font(.system(size: 17, weight: .semibold)).frame(width: 44, height: 44).contentShape(Rectangle())
    }

    /// Netto erhalten groß, darunter höchstens eine Zeile (sehr große Schrift: zwei); rechts die Steuer, wenn eine einbehalten wurde.
    private func kopf(_ daten: Rechner.AusschuettungsJahr) -> some View {
        let gross = schriftgroesse.isAccessibilitySize
        let anzahl = daten.anzahl == 1 ? T("payouts.count.one") : T("payouts.count", String(daten.anzahl))
        // Brutto nur, wenn es sich vom Netto unterscheidet.
        let brutto = abs(daten.brutto - daten.netto) > 0.004 ? T("payouts.gross", daten.brutto.geld) : nil
        return VStack(alignment: .leading, spacing: 4) {
            Text(daten.netto.geld)
                .font(stil.gesamtwert)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Group {
                if daten.anzahl == 0 {
                    Text(T("payouts.none"))
                } else if gross {
                    Text(T("payouts.net.low"))
                    Text(anzahl)
                } else {
                    Text(T("payouts.net.low") + " · " + anzahl)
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
        .font(stil.notiz)
        .monospacedDigit()
        .foregroundStyle(stil.gedaempft)
        .accessibilityElement(children: .combine)
    }

    /// Nur Monate mit Zahlung, darunter die Kennzahlen der letzten zwölf Monate.
    private func monatsListe(_ daten: Rechner.AusschuettungsJahr, namen: [String: String]) -> some View {
        let kennzahlen = Rechner.ausschuettungsKennzahlen(buchungen.map(\.daten), positionen: positionen.map(\.daten), stichtag: .now)
        // Bei sehr großer Schrift steht der Monat über seinen Zahlungen statt daneben.
        let reihe = schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(daten.monate.enumerated()).filter { !$0.element.isEmpty }, id: \.offset) { index, liste in
                reihe {
                    Text(monatsName(index, kurz: false))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .lineLimit(1)
                        .fixedSize()
                        .frame(minWidth: 44, alignment: .leading)
                        .padding(.top, 3)
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(liste.enumerated()), id: \.offset) { eintrag in
                            GutschriftZeile(buchung: eintrag.element,
                                            name: namen[eintrag.element.isin.uppercased()] ?? eintrag.element.isin)
                                .herkunftAntippbar { zeige(eintrag.element) }
                        }
                    }
                }
                .padding(.vertical, 9)
            }
            if kennzahlen.letzte12 > 0 {
                Marke(T("payouts.figures")).padding(.top, 18).padding(.bottom, 4)
                kennzahl(T("payouts.last12"), kennzahlen.letzte12.geld)
                kennzahl(T("payouts.permonth"), kennzahlen.proMonat.geld)
                if let quote = kennzahlen.aufEinstand { kennzahl(T("payouts.yoc"), quote.prozent) }
                Text(T("payouts.figures.note"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
        }
    }

    private func kennzahl(_ titel: String, _ wert: String) -> some View {
        let reihe = schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        return reihe {
            Text(titel).font(stil.text).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
            if !schriftgroesse.isAccessibilitySize { Spacer(minLength: 12) }
            Text(wert).font(stil.textStark).monospacedDigit().foregroundStyle(stil.tinte)
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }

    private func monatsName(_ index: Int, kurz: Bool) -> String {
        let symbole = DateFormatter()
        symbole.locale = AppSprache.locale
        let namen = (kurz ? symbole.veryShortStandaloneMonthSymbols : symbole.shortStandaloneMonthSymbols) ?? []
        return index < namen.count ? namen[index] : String(index + 1)
    }
}

/// Das Jahr als zwölf Säulen (Design-Abnahme D3): 96 pt hoch, leere Monate als feiner Strich, mögliche Zahlungen gestrichelt.
struct JahresSaeulen: View {
    let werte: [Double]
    let moeglich: [Double]
    let namen: [String]

    static let voll: CGFloat = 96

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
                            Text(groesster.geldGanz).font(Stil.schrift(.figtree, .medium, 12, .caption)).monospacedDigit()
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
        .padding(.top, 22)
        // Die Liste und die Zeile der Annahmen darunter nennen jeden Monat mit Betrag; hier zählt nur das Bild.
        .accessibilityHidden(true)
    }
}

/// Eine Gutschrift: feiner Petrol-Strich links, Wertpapier, Datum und Steuer, Nettobetrag rechts.
struct GutschriftZeile: View {
    let buchung: BuchungsDaten
    let name: String
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        let gross = schriftgroesse.isAccessibilitySize
        let reihe = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        reihe {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .lineLimit(gross ? nil : 2)
                let steuer = max(0, buchung.steuern) + max(0, buchung.quellensteuer)
                let tag = buchung.datum.local(.dateTime.day(.twoDigits).month(.twoDigits))
                Text(steuer > 0 ? T("payouts.row.tax", tag, steuer.geld) : tag)
                    .font(stil.notiz)
                    .monospacedDigit()
                    .foregroundStyle(stil.gedaempft)
            }
            if !gross { Spacer(minLength: 8) }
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
