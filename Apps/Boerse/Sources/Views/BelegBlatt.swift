import SwiftUI
import SwiftData

/// Woher eine Zahl stammt: die Zeilen des Belegs, die Rechnung dahinter oder „Von Ihnen eingetragen“.
struct Herkunft: Identifiable {
    struct Zeile: Equatable {
        let links: String
        let rechts: String
        /// Zweite, kleine Zeile unter der Beschriftung, z. B. „85 × 128,40 €“.
        var klein: String? = nil
    }

    let id = UUID()
    var zeilen: [Zeile] = []
    /// Überschrift des Blatts, z. B. „Kauf vom 18.11.2026“.
    var titel: String? = nil
    /// Kleine Zeile darunter: Wertpapier oder Stand der Kurse.
    var kopf: String? = nil
    /// Die Zeile, in der genau diese Zahl steht.
    var markiert: Int?
    /// Weitere Zeilen, wenn die Zahl eine Summe ist (zwei Gebühren).
    var weitere: [Int] = []
    var fuss = ""
    /// Vor dieser Zeile steht eine Linie wie unter einer Rechnung.
    var summenlinie: Int? = nil
    /// Wie sich die markierte Zahl ergibt, Zeile für Zeile: „5 × 126,10 € = 630,50 €“, „630,50 € + 1,50 € = 632,00 €“. Die letzte Zeile endet
    /// mit der angetippten Zahl.
    var rechnungen: [String] = []
    /// Die Buchung dahinter, wenn das Blatt genau eine zeigt.
    var buchung: Buchung? = nil
    var rechnung: String? { rechnungen.isEmpty ? nil : rechnungen.joined(separator: "\n") }

    func istMarkiert(_ index: Int) -> Bool { index == markiert || weitere.contains(index) }

    /// Die Herkunft des Betrags, der in Listen neben einer Buchung steht: was laut Beleg vom Konto abging oder dort ankam.
    static func von(_ buchung: Buchung) -> Herkunft { von(buchung, wert: Depotblatt.ausmachend(buchung), feld: nil) }

    /// Herkunft eines Betrags aus einer Buchung. Handeingaben und alte Belege ohne gespeicherte Zeilen bekommen nie ein nachgemachtes Papier.
    /// `feld`: welcher Wert des Belegs gezeigt wird; `nil` für den Betrag, der auf dem Konto ankam.
    static func von(_ buchung: Buchung, wert: Double, feld: PruefFeld? = .betrag) -> Herkunft {
        var h = blatt(buchung, wert: wert, feld: feld)
        h.buchung = buchung
        return h
    }

    private static func blatt(_ buchung: Buchung, wert: Double, feld: PruefFeld?) -> Herkunft {
        let tag = buchung.datum.local(date: .numeric, time: .omitted)
        let name: String? = buchung.name.isEmpty ? nil : buchung.name
        guard buchung.quelle == .dokument else { return Herkunft(titel: buchung.art.titel, kopf: name, fuss: T("source.hand", tag)) }
        let texte = buchung.belegZeilen.components(separatedBy: "\n").filter { !$0.isEmpty }
        guard !texte.isEmpty else { return Herkunft(titel: buchung.art.titel, kopf: name, fuss: T("source.old", buchung.art.titel, tag)) }
        var h = Herkunft(zeilen: texte.map(teile), titel: T(buchung.beispiel ? "source.demo" : "source.from", buchung.art.titel, tag), kopf: name)
        let summanden = feld == .gebuehren ? gebuehrenzeilen(wert, in: texte) : []
        if summanden.count > 1 {
            h.markiert = summanden[0].zeile
            h.weitere = summanden.dropFirst().map(\.zeile)
            h.rechnungen = [summanden.map { $0.wert.geld }.joined(separator: " + ") + " = " + wert.geld]
        } else {
            h.markiert = index(von: wert, feld: feld, in: texte)
            h.rechnungen = rechnungen(buchung, wert: wert, umgerechnet: umgerechnet(texte))
        }
        return h
    }

    /// Stück × Kurs = Betrag, dann Gebühren und Steuern mit ihrem Vorzeichen bis zu `wert`. Jede Zeile geht auf den Cent auf, sonst steht sie
    /// nicht da; führt keine zu `wert`, bleibt die Liste leer. `umgerechnet`: Stück × Kurs stünde in einer Währung da, die der Beleg so nicht nennt.
    static func rechnungen(_ b: Buchung, wert: Double, umgerechnet: Bool = false) -> [String] {
        var zeilen: [String] = []
        if !umgerechnet, let erste = produkt(b.stueck, b.kurs, b.betrag) { zeilen.append(erste) }
        if abs(b.betrag - wert) < 0.005 { return zeilen }
        let abzuege: [Double]
        switch b.art {
        case .kauf: abzuege = [-b.gebuehren]
        case .verkauf: abzuege = [b.gebuehren, b.steuern, b.quellensteuer]
        case .ausschuettung: abzuege = [b.steuern, b.quellensteuer, b.gebuehren]
        case .gebuehr, .steuer, .kapitalmassnahme, .bestand: return []
        }
        guard let summe = kette(b.betrag, abzuege, wert: wert, { $0.geld }) else { return [] }
        return zeilen + [summe]
    }

    /// „630,50 € + 1,50 € = 632,00 €“: der Betrag und seine Abzüge bis zu `wert`, nur wenn es auf den Cent stimmt und wirklich etwas dazukommt.
    static func kette(_ betrag: Double, _ abzuege: [Double], wert: Double, _ geld: (Double) -> String) -> String? {
        let posten = ([betrag] + abzuege.map { -$0 }).filter { abs($0) >= 0.000_1 }
        guard posten.count > 1, posten.allSatisfy({ abs($0 - Rechner.runde($0)) < 0.000_1 }), abs(posten.reduce(0, +) - wert) < 0.000_1 else { return nil }
        let rest = posten.dropFirst().map { ($0 < 0 ? " − " : " + ") + geld(abs($0)) }.joined()
        return geld(posten[0]) + rest + " = " + geld(wert)
    }

    /// „5 × 126,10 € = 630,50 €“, nur wenn es ohne Runden stimmt und der Kurs ganz dasteht.
    static func produkt(_ stueck: Double, _ kurs: Double, _ betrag: Double) -> String? {
        let ganz = (kurs * 10_000).rounded() / 10_000
        guard stueck > 0, kurs > 0, abs(ganz - kurs) < 0.000_000_1, abs((stueck * 10_000).rounded() / 10_000 - stueck) < 0.000_000_1,
              abs(stueck * kurs - betrag) < 0.000_1 else { return nil }
        let text = abs(kurs - Rechner.runde(kurs)) < 0.000_01 ? kurs.geld : Tausender.trenne(kurs.kursGenau)
        return stueck.eingabe + " × " + text + " = " + betrag.geld
    }

    private static func umgerechnet(_ zeilen: [String]) -> Bool {
        zeilen.contains { DokumentLeser.waehrungen(in: $0).contains { $0 != Steuerland.aktuell.waehrung } }
    }

    /// Die Zeilen, aus denen eine Gebührensumme besteht. Leer, wenn der Leser sie nicht kennt oder die Beträge sie nicht ergeben.
    private static func gebuehrenzeilen(_ summe: Double, in zeilen: [String]) -> [(zeile: Int, wert: Double)] {
        let stellen = DokumentLeser.parse(text: zeilen.joined(separator: "\n")).fundstelle(.gebuehren)
        let deutsch = DokumentLeser.einheitlich(zeilen: zeilen)
        let teile: [(zeile: Int, wert: Double)] = stellen.compactMap { i in
            guard deutsch.indices.contains(i), let z = DokumentLeser.zahlen(in: deutsch[i]).last else { return nil }
            return (zeile: i, wert: z)
        }
        return teile.count == stellen.count && abs(teile.reduce(0) { $0 + $1.wert } - summe) < 0.005 ? teile : []
    }

    /// Der Depotwert steht auf keinem Beleg: gezeigt wird die Rechnung Stück × Kurs je Position.
    static func summe(_ positionen: [Position]) -> Herkunft {
        let sortiert = positionen.sorted { $0.wert > $1.wert }
        // Der Stand steht einmal oben; nur wo er abweicht, noch einmal in der Zeile.
        let tage = sortiert.map { $0.kursStand.local(date: .numeric, time: .omitted) }
        let stand = Dictionary(grouping: tage) { $0 }.max { ($0.value.count, $0.key) < ($1.value.count, $1.key) }?.key ?? ""
        let namen = Depotblatt.namen(sortiert)
        var zeilen = zip(sortiert, tage).map { p, tag in
            Zeile(links: namen[p.isin.uppercased()] ?? p.name, rechts: p.wert.geld, klein: p.stueck.eingabe + " × " + p.letzterKurs.geld + (tag == stand ? "" : "\u{00A0}· " + tag))
        }
        zeilen.append(Zeile(links: T("depot.value.title"), rechts: positionen.reduce(0) { $0 + $1.wert }.geld))
        return Herkunft(zeilen: zeilen, titel: T("depot.value.title"), kopf: stand.isEmpty ? nil : T("source.asof", stand), markiert: zeilen.count - 1,
                        summenlinie: zeilen.count - 1)
    }

    /// Zeile, aus der die Zahl stammt. Der Leser nennt sie: der Reihe nach das gesuchte Feld, der Betrag der Buchung, der ausmachende Betrag,
    /// dann Kurs, Gebühr und Steuer, immer nur, wenn der Wert übereinstimmt (auch nach einer Umrechnung). Kennt er sie nicht, gilt eine
    /// Zeile nur, wenn genau eine diese Zahl enthält. Sonst gibt es keinen Marker statt eines falschen.
    static func index(von wert: Double, feld: PruefFeld? = .betrag, in zeilen: [String]) -> Int? {
        guard wert > 0 else { return nil }
        let e = DokumentLeser.parse(text: zeilen.joined(separator: "\n"))
        func stelle(_ zahl: Double?, _ zeile: Int?) -> Int? {
            guard let zahl, let zeile, abs(zahl - wert) < 0.005, zeilen.indices.contains(zeile) else { return nil }
            return zeile
        }
        func einzige(_ f: PruefFeld) -> Int? { e.fundstelle(f).count == 1 ? e.fundstelle(f).first : nil }
        let kurs = stelle(e.kurs, einzige(.kurs)), ausmachend = stelle(e.ausmachenderBetrag, e.zeileAusmachend)
        let betrag = stelle(e.kurswert, e.zeileKurswert) ?? stelle(e.bruttobetrag, e.zeileBrutto)
        let gebuehr = stelle(e.gebuehren, einzige(.gebuehren))
        let zuerst: [Int?]
        switch feld {
        case .gebuehren?: zuerst = [gebuehr, betrag, ausmachend, kurs]
        case .kurs?: zuerst = [kurs, betrag, ausmachend]
        case nil: zuerst = [ausmachend, betrag, kurs]
        default: zuerst = [betrag, ausmachend, kurs]
        }
        let rest = [gebuehr, stelle(abs(e.steuern), einzige(.steuern)), stelle(e.quellensteuer, einzige(.quellensteuer))]
        if let gefunden = (zuerst + rest).compactMap({ $0 }).first { return gefunden }
        let genau = DokumentLeser.einheitlich(zeilen: zeilen).enumerated().filter { eintrag in
            DokumentLeser.zahlen(in: eintrag.element).contains { abs($0 - wert) < 0.005 }
        }
        return genau.count == 1 ? genau[0].offset : nil
    }

    /// Beschriftung links, Zahl mit Währung rechts.
    static func teile(_ zeile: String) -> Zeile {
        guard let schnitt = zeile.range(of: "(?:\\b(?:EUR|USD|CHF|GBP)\\b|[€$£]|\\b[A-Z]{2}[A-Z0-9]{9}[0-9]\\b|(?<=\\s)[-+–−]\\d|\\d)", options: .regularExpression),
              schnitt.lowerBound > zeile.startIndex else { return Zeile(links: zeile, rechts: "") }
        return Zeile(links: zeile[..<schnitt.lowerBound].trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: ":"))),
                     rechts: String(zeile[schnitt.lowerBound...]))
    }
}

/// Eine Zeile des Papiers; die gesuchte trägt den Marker, das Markenzeichen von Belego. Beträge stehen immer rechts untereinander.
struct PapierZeile: View {
    let links: String
    let rechts: String
    var klein: String? = nil
    var markiert = false
    /// Der Marker kommt von außen (das Band liegt schon hinter der Zeile): nur die kräftige Schrift.
    var ohneMarke = false
    var blass = false
    /// Formular ohne Werte.
    var leer = false
    /// Größer für die Begrüßung: Schrift 17, Zeile 44 hoch.
    var weit = false
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    /// Luft über und unter dem Text.
    static func luft(weit: Bool) -> CGFloat { weit ? 11.5 : 9 }
    private var normal: Font { weit ? stil.reihe : stil.zeile }
    private var stark: Font { weit ? stil.reiheStark : stil.zeileStark }

    var body: some View {
        Group {
            if schriftgroesse.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) { beschriftung; betrag.fixedSize(horizontal: false, vertical: true) }
                    .background { if markiert, !ohneMarke { MarkenZug() } }
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else if rechts.count <= 18 {
                // Bricht die Beschriftung der markierten Zeile um, steht der Betrag mit ihrer letzten Zeile auf dem Strich.
                HStack(alignment: markiert ? .lastTextBaseline : .firstTextBaseline, spacing: 12) { beschriftung; Spacer(minLength: 0); betrag.lineLimit(1).fixedSize() }
            } else {
                // Lange Angaben vom Beleg (Kennung, ganzer Satz): darunter, wenn sie daneben nicht passen.
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) { beschriftung; Spacer(minLength: 0); betrag.fixedSize() }
                    VStack(alignment: .leading, spacing: 2) { beschriftung; betrag.fixedSize(horizontal: false, vertical: true) }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .foregroundStyle(leer ? stil.leerWort : blass ? stil.gedaempft : stil.tinte)
        // Der Marker liegt hinter der ganzen Zeile, auch wenn sie umbricht: Keine Farbkante schneidet einen Buchstaben.
        .background { if markiert, !ohneMarke, !schriftgroesse.isAccessibilitySize { MarkenZug() } }
        .padding(.horizontal, 17)
        .padding(.vertical, Self.luft(weit: weit))
    }

    private var beschriftung: some View {
        VStack(alignment: .leading, spacing: 2) {
            // Lange Fondsnamen brechen um, damit die Anteilsklasse am Ende lesbar bleibt.
            Text(links.festeStriche).fixedSize(horizontal: false, vertical: true)
            if let klein { Text(klein).font(stil.notiz).monospacedDigit().foregroundStyle(stil.gedaempft).nebenbei() }
        }
        .font(markiert && !leer ? stark : normal)
    }

    private var betrag: some View { Text(rechts).font(markiert ? stark : normal).monospacedDigit() }
}

/// Der Marker einer Zeile, etwas größer als ihr Text, von links nach rechts gezogen. „Bewegung reduzieren“: steht sofort da.
struct MarkenZug: View {
    @State private var da = false
    @Environment(\.accessibilityReduceMotion) private var ruhig

    /// Bei „Bewegung reduzieren“ und auf Bildschirmfotos steht der Marker vom ersten Bild an fertig da.
    static func sichtbar(gezogen: Bool, ruhig: Bool, foto: Bool = Foto.an) -> Bool { gezogen || ruhig || foto }

    var body: some View {
        let da = Self.sichtbar(gezogen: self.da, ruhig: ruhig)
        return Markerstrich().fill(stil.markeZeile)
            .padding(.horizontal, -Markerlage.zeile.width).padding(.vertical, -Markerlage.zeile.height)
            .scaleEffect(x: da ? 1 : 0.02, anchor: .leading)
            .opacity(da ? 1 : 0)
            .onAppear { withAnimation(.easeOut(duration: 0.45).delay(0.15)) { self.da = true } }
            .accessibilityHidden(true)
    }
}

/// „Belegzeile“: Tipp auf einen Betrag öffnet von unten den Ausschnitt, aus dem er stammt.
/// Das Blatt ist so hoch wie sein Inhalt, damit nichts angeschnitten beginnt.
struct BelegBlatt: View {
    let herkunft: Herkunft
    @State private var hoehe: CGFloat
    @State private var korrektur: Buchung?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    init(herkunft: Herkunft) {
        self.herkunft = herkunft
        _hoehe = State(initialValue: herkunft.zeilen.isEmpty ? 220 : 200 + CGFloat(herkunft.zeilen.count) * 40 + CGFloat(herkunft.rechnungen.count) * 30)
    }

    /// Liegt das Wertpapier noch im Depot, stehen seine Buchungen unter „Angaben und Buchungen“. Ganz verkaufte Papiere, Gebühren und Steuern haben
    /// keine solche Seite: Sie lassen sich hier korrigieren und löschen.
    private var korrigierbar: Buchung? {
        guard let b = herkunft.buchung, !b.beispiel, !b.isDeleted, !Verbuchung.hatBestand(b.isin, in: context) else { return nil }
        return b
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if herkunft.titel != nil || herkunft.kopf != nil {
                    VStack(alignment: .leading, spacing: 4) {
                        if let titel = herkunft.titel {
                            Titel(titel, rang: .abschnitt)
                        }
                        if let kopf = herkunft.kopf { Text(kopf.festeStriche).font(stil.zeile).foregroundStyle(stil.gedaempft).nebenbei() }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                if !herkunft.zeilen.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(herkunft.zeilen.enumerated()), id: \.offset) { index, zeile in
                            if index == herkunft.summenlinie { Linie(farbe: stil.blattRand).padding(.horizontal, 17).padding(.vertical, 4) }
                            PapierZeile(links: zeile.links,
                                        // „Beträge ausblenden“ gilt auch hier.
                                        rechts: BetraegeAusblenden.aktiv && !zeile.rechts.isEmpty ? BetraegeAusblenden.platzhalter : zeile.rechts,
                                        klein: zeile.klein,
                                        markiert: herkunft.istMarkiert(index),
                                        blass: zeile.klein == nil && herkunft.markiert != nil && !herkunft.istMarkiert(index))
                        }
                    }
                    .padding(.vertical, 9)
                    .papier(imBlatt: true)
                }
                if !herkunft.rechnungen.isEmpty, !BetraegeAusblenden.aktiv {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(herkunft.rechnungen.enumerated()), id: \.offset) { _, zeile in
                            Text(zeile).font(stil.abschnitt).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                if !herkunft.fuss.isEmpty {
                    Text(herkunft.fuss).font(stil.text).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                }
                if let b = korrigierbar {
                    Button { korrektur = b } label: {
                        Text(T("position.booking.edit")).font(stil.reiheStark).foregroundStyle(stil.akzent)
                            .frame(minHeight: 44, alignment: .leading).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("buchungKorrigieren")
                }
            }
            .textGrenze()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, stil.rand)
            .padding(.top, 34)
            .padding(.bottom, 16)
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, neu in hoehe = max(180, neu) }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(stil.blattGrund.ignoresSafeArea())
        .sheet(item: $korrektur) { b in
            BuchungKorrektur(buchung: b, isin: b.isin, papierArt: Verbuchung.papierArt(zu: b, in: context), onLeer: { dismiss() }, onFertig: { dismiss() })
        }
        .presentationDetents([.height(hoehe), .large])
        .presentationDragIndicator(.visible)
    }
}

/// Der Strich wächst zum Blatt (Übergang von iOS ab 18, davor das gewöhnliche Blatt; „Bewegung reduzieren“ beachtet iOS selbst).
extension View {
    @ViewBuilder func markenQuelle(_ name: String?, in raum: Namespace.ID?) -> some View {
        if #available(iOS 18.0, *), let name, let raum { matchedTransitionSource(id: name, in: raum) } else { self }
    }

    @ViewBuilder func markenZiel(_ name: String, in raum: Namespace.ID) -> some View {
        if #available(iOS 18.0, *) { navigationTransition(.zoom(sourceID: name, in: raum)) } else { self }
    }
}

extension View {
    /// Macht einen Betrag antippbar: zeigt, aus welchem Beleg er stammt.
    func herkunftAntippbar(hinweis: String = T("source.hint"), _ aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) { contentShape(Rectangle()) }
            .buttonStyle(.plain)
            .accessibilityHint(hinweis)
    }
}
