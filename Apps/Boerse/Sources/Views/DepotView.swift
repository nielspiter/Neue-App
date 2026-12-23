import SwiftUI
import SwiftData
import PhotoCore

/// Start (Runde 3, astra-y „Bestandsleiter“): Depotwert groß und leicht mit Quelle und Stand, Verteilung je Position
/// mit feinem Anteilsbalken, leichte Karte mit Freistellungsauftrag und direkt bezahlten Gebühren, dezenter Foto-Zugang.
struct DepotView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    var onErfassen: () -> Void = {}

    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \Position.name) private var positionen: [Position]
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @AppStorage(Steuerland.key) private var landRaw = Steuerland.de.rawValue
    @AppStorage(DepotEinstellung.gemeinsamKey) private var gemeinsam = false
    @AppStorage(DepotEinstellung.depotgebuehrKey) private var depotgebuehr = 0.0
    @AppStorage(DepotEinstellung.freistellungKey) private var freistellung = 1000.0

    @State private var herkunft: Herkunft?
    @Namespace private var raum
    @State private var shotAuswertung = false
    @State private var shotPosition = false
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    private var daten: [PositionsDaten] { positionen.map(\.daten) }
    private var buchungsDaten: [BuchungsDaten] { buchungen.map(\.daten) }
    private var land: Steuerland { Steuerland(rawValue: landRaw) ?? .de }
    private var jahr: Int { Calendar.current.component(.year, from: .now) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
            SeitenKopf(T("tab.depot")) { if !positionen.isEmpty { auge } }
            ScrollViewReader { rolle in
            ScrollView {
                VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                    if positionen.contains(where: \.beispiel) { beispielHinweis }
                    fehlendeKaeufe
                    offeneReihenfolge
                    if positionen.isEmpty {
                        leer
                    } else {
                        kopf
                        verteilung
                        if Zugang.plus(core) {
                            SteuerUndGebuehren(freibetrag: Rechner.freibetrag(land: land, gemeinsam: gemeinsam, buchungen: buchungsDaten, jahr: jahr),
                                               jahr: jahr, bis: erfasstBis, freistellung: freistellung,
                                               gebuehren: Rechner.kostenImJahr(positionen: daten, buchungen: buchungsDaten,
                                                                               depotgebuehr: depotgebuehr, stichtag: .now).ordergebuehren) { herkunft = $0 }
                                .id("steuer")
                        } else {
                            Button { Kasse.shared.offen = true } label: { DepotZeile(titel: T("depot.locked.title")) }.buttonStyle(.plain)
                        }
                    }
                    let anzahlVerkauft = Rechner.verkaeufe(buchungsDaten).count
                    if anzahlVerkauft > 0 {
                        NavigationLink {
                            VerkaufteView()
                        } label: {
                            DepotZeile(titel: T("sold.open", String(anzahlVerkauft)))
                        }
                        .buttonStyle(.plain)
                    }
                    Text(T("disclaimer.line"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
                .padding(stil.rand)
            }
            .task {
                // Nur für Bildschirmfotos: `-shotScroll steuer` rollt zur Steuerkarte.
                guard UserDefaults.standard.string(forKey: "shotScroll") == "steuer" else { return }
                try? await Task.sleep(nanoseconds: 600_000_000)
                rolle.scrollTo("steuer", anchor: .center)
            }
            }
            }
            .navigationDestination(isPresented: $shotAuswertung) { AuswertungView() }
            .navigationDestination(isPresented: $shotPosition) {
                if let p = positionen.max(by: { $0.wert < $1.wert }) { PositionView(position: p) }
            }
            .task {
                // Nur für Bildschirmfotos: `-shotOpen auswertung|position|summe|belegzeile` geht dieselben Wege wie ein Tipp.
                guard let ziel = UserDefaults.standard.string(forKey: "shotOpen") else { return }
                try? await Task.sleep(nanoseconds: 600_000_000)
                switch ziel {
                case "auswertung": shotAuswertung = true
                case "position", "belegzeile": shotPosition = true
                case "summe": herkunft = .summe(positionen)
                default: break
                }
            }
            .sheet(item: $herkunft) { h in
                if h.markiert != nil { BelegBlatt(herkunft: h).markenZiel("depotwert", in: raum) } else { BelegBlatt(herkunft: h) }
            }
            .grundFlaeche()
            .toolbar(.hidden, for: .navigationBar)
            .tint(stil.tinte)
        }
    }

    private var auge: some View {
        Button {
            betraegeAus.toggle()
        } label: {
            Image(systemName: betraegeAus ? "eye.slash" : "eye")
                .font(.system(size: 18))
                .foregroundStyle(stil.tinte)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel(T(betraegeAus ? "amounts.show" : "amounts.hide"))
    }

    private var beispielHinweis: some View {
        anordnung {
            Text(T("demo.note"))
                .font(stil.notiz)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            if !schriftgroesse.isAccessibilitySize { Spacer(minLength: 4) }
            Button(T("demo.remove")) { DemoDaten.entferne(aus: context) }
                .font(stil.textStark)
                .foregroundStyle(stil.akzent)
                .frame(minHeight: 44)
                .accessibilityIdentifier("removeDemo")
        }
        .depotKarte(innen: 12)
    }

    /// Datum der letzten erfassten Gutschrift oder des letzten Verkaufs im laufenden Jahr (sonst heute).
    private var erfasstBis: Date {
        buchungen.first {
            ($0.art == .ausschuettung || $0.art == .verkauf) && Calendar.current.component(.year, from: $0.datum) == jahr
        }?.datum ?? .now
    }

    // MARK: Teile

    /// Der Betrag groß und leicht auf dem Textmarker, darunter der Weg zu seiner Herleitung. Beides öffnet das Belegblatt.
    private var kopf: some View {
        Button { herkunft = .summe(positionen) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text([T("depot.value.title"), Rechner.stand(daten).map { T("depot.asof", $0.local(date: .numeric, time: .omitted)) }].compactMap { $0 }.joined(separator: " · "))
                    .font(stil.zeile).foregroundStyle(stil.gedaempft).fixedSize(horizontal: false, vertical: true)
                Text(Rechner.depotwert(daten).geld)
                    .font(stil.depotwert)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .markerStreifen(da: Self.strichGehtMit || herkunft?.markiert == nil, quelle: "depotwert", in: raum)
                if !daten.isEmpty {
                    HStack(spacing: 5) {
                        Text(quellenText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                    }
                    .font(Stil.schrift(.figtree, .semibold, 14, .footnote))
                    .foregroundStyle(stil.akzent)
                    .frame(minHeight: 44)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("source.hint"))
        .accessibilityIdentifier("depotwert")
    }

    /// Ab iOS 18 wandert der Strich selbst in den Beleg, davor wird er hier ausgeblendet.
    private static var strichGehtMit: Bool { if #available(iOS 18.0, *) { return true } else { return false } }

    private var quellenText: String {
        let q = Self.quellen(positionen: positionen, buchungen: buchungen)
        return Self.quelle(belege: q.belege, eigene: q.eigene, beispiel: positionen.contains(where: \.beispiel))
    }

    /// Was im Depotwert steckt: die Belege, aus denen der heutige Bestand entstand, und ob Eingaben von Hand dabei sind.
    /// Ausschüttungen und ganz verkaufte Papiere zählen nicht mit.
    static func quellen(positionen: [Position], buchungen: [Buchung]) -> (belege: Int, eigene: Bool) {
        let gehalten = Set(positionen.map { $0.isin.uppercased() })
        let bewegt = buchungen.filter { $0.art.bewegtStuecke && gehalten.contains($0.isin.uppercased()) }
        let belege = bewegt.filter { $0.quelle == .dokument }.count
        return (belege, belege < bewegt.count || positionen.contains(where: \.kursVonHand))
    }

    /// „Aus 9 Belegen“, mit „und eigenen Eingaben“, wenn welche dabei sind; ohne Beleg heißt es, wer eingetragen hat.
    static func quelle(belege: Int, eigene: Bool, beispiel: Bool) -> String {
        if beispiel { return T("depot.value.demo") }
        return belege == 0 ? T("depot.from.hand") : Anzahl.text(belege, eigene ? "depot.from.mixed" : "depot.from")
    }

    /// Kauf und Verkauf am selben Tag ohne Uhrzeit: einmal fragen, weil die Reihenfolge das Ergebnis ändert.
    @ViewBuilder
    private var offeneReihenfolge: some View {
        if let offen = Rechner.offeneReihenfolgen(buchungen.filter { !$0.beispiel }.map(\.daten)).first {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("order.ask", offen.tag.local(date: .abbreviated, time: .omitted),
                       buchungen.first { $0.isin.uppercased() == offen.isin && !$0.name.isEmpty }?.name ?? offen.isin))
                    .font(stil.text)
                    .foregroundStyle(stil.pruefen)
                    .fixedSize(horizontal: false, vertical: true)
                FlexZeile(ausrichtung: .center, abstand: 10) {
                    Button(T("order.buy")) { Verbuchung.ordne(offen, verkaufZuerst: false, in: context) }.buttonStyle(NebenTaste())
                    Button(T("order.sell")) { Verbuchung.ordne(offen, verkaufZuerst: true, in: context) }.buttonStyle(NebenTaste())
                }
            }
        }
    }

    /// Mehr verkauft als gekauft erfasst: sichtbar sagen, dass ein Kaufbeleg fehlt.
    @ViewBuilder
    private var fehlendeKaeufe: some View {
        let fehlt = Rechner.fehlendeKaeufe(buchungsDaten).sorted { $0.key < $1.key }
        ForEach(fehlt, id: \.key) { isin, stueck in
            Label(T("holding.missing", buchungen.first { $0.isin.uppercased() == isin && !$0.name.isEmpty }?.name ?? isin, stueck.eingabe),
                  systemImage: "exclamationmark.circle")
                .font(stil.text)
                .foregroundStyle(stil.pruefen)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „Wie sich der Wert verteilt“: je Position Name, Wert, feiner Anteilsbalken, Stück und Anteil.
    private var verteilung: some View {
        let gesamt = Rechner.depotwert(daten)
        let sortiert = positionen.sorted { $0.wert == $1.wert ? $0.name < $1.name : $0.wert > $1.wert }
        return VStack(alignment: .leading, spacing: 0) {
            anordnung {
                Text(T("depot.spread.title"))
                    .font(stil.marke)
                    .foregroundStyle(stil.tinte)
                    .accessibilityAddTraits(.isHeader)
                if !schriftgroesse.isAccessibilitySize { Spacer() }
                NavigationLink {
                    AuswertungView()
                } label: {
                    HStack(spacing: 4) {
                        Text(T("depot.analysis.link"))
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                    }
                    .frame(minHeight: 44)
                    .font(stil.textStark)
                    .foregroundStyle(stil.akzent)
                }
            }
            .padding(.bottom, 4)
            DepotBand(teile: sortiert.enumerated().map { rang, position in
                DepotBand.Teil(id: position.isin, name: position.name, wert: position.wert, farbe: Self.bandFarbe(rang))
            })
            .padding(.vertical, 10)
            ForEach(Array(sortiert.enumerated()), id: \.element.persistentModelID) { rang, position in
                NavigationLink {
                    PositionView(position: position)
                } label: {
                    PositionsZeile(position: position, prozent: gesamt > 0 ? position.wert * 100 / gesamt : 0, farbe: Self.bandFarbe(rang))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var anordnung: AnyLayout {
        schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
                                           : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
    }

    /// Ab der sechsten Position bleibt es bei der hellsten Stufe.
    static func bandFarbe(_ rang: Int) -> Color { stil.band[min(rang, stil.band.count - 1)] }

    private var leer: some View {
        VStack(alignment: .leading, spacing: 0) {
            LeererBeleg().padding(.top, 12)
            Text(T("depot.empty.line"))
                .font(Stil.schrift(.sora, .regular, 22, .title2))
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 36)
            Button(T("depot.empty.capture"), action: onErfassen)
                .buttonStyle(HauptTaste())
                .padding(.top, 20)
            Button(T("depot.empty.demo")) { DemoDaten.insert(into: context) }
                .font(stil.textStark)
                .foregroundStyle(stil.akzent)
                .frame(maxWidth: .infinity, minHeight: 48)
                .padding(.top, 8)
        }
    }
}

/// Fondsnamen in zwei Teilen: der Name ohne „UCITS ETF“ und die Anteilsklasse („Dist“, „Acc“). Der volle Name steht in der Position.
enum Kurzname {
    private static let klassen: Set<String> = ["dist", "acc", "inc", "thes", "aussch"]

    static func teile(_ name: String) -> (name: String, klasse: String?) {
        var worte = name.split(separator: " ").map(String.init), klasse: String?
        if let letztes = worte.last, letztes.hasPrefix("("), letztes.hasSuffix(")") {
            let innen = letztes.dropFirst().dropLast()
            if klassen.contains(innen.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "."))) {
                klasse = String(innen)
                worte.removeLast()
            }
        }
        let klein = worte.map { $0.lowercased() }
        if let i = klein.firstIndex(of: "ucits"), i > 0 {
            worte.removeSubrange(i..<(klein.indices.contains(i + 1) && klein[i + 1] == "etf" ? i + 2 : i + 1))
        }
        return worte.isEmpty ? (name, nil) : (worte.joined(separator: " "), klasse)
    }
}

/// Eine Zeile der Verteilung: Name und Wert, feiner Anteilsbalken, „x Stück · y %“ (ohne „seit Kauf“).
struct PositionsZeile: View {
    let position: Position
    /// Anteil am Depotwert (0–100).
    let prozent: Double

    /// Farbe des Abschnitts im Band, als Strich vor der Zeile.
    let farbe: Color
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Capsule().fill(farbe).frame(width: 3, height: 32).padding(.top, 3)
            VStack(alignment: .leading, spacing: 3) {
                Text(kurz.name)
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .lineLimit(schriftgroesse.isAccessibilitySize ? nil : 2)
                    .accessibilityLabel(position.name)
                Text([kurz.klasse, T("position.pieces", position.stueck.eingabe), prozent.prozent].compactMap { $0 }.joined(separator: " · "))
                    .font(stil.notiz)
                    .monospacedDigit()
                    .foregroundStyle(stil.gedaempft)
                if schriftgroesse.isAccessibilitySize { wert }
            }
            if !schriftgroesse.isAccessibilitySize {
                Spacer(minLength: 8)
                wert.fixedSize()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

extension PositionsZeile {
    private var kurz: (name: String, klasse: String?) { Kurzname.teile(position.name) }

    private var wert: some View {
        Text(position.wert.geld)
            .font(stil.textStark)
            .monospacedDigit()
            .foregroundStyle(stil.tinte)
    }
}

/// Das ganze Depot als EIN Band, jeder Abschnitt so breit wie sein wahrer Anteil (Design-Abnahme D1).
/// Tippen hebt einen Abschnitt an und zeigt Name und Betrag.
struct DepotBand: View {
    struct Teil: Identifiable {
        let id: String
        let name: String
        let wert: Double
        let farbe: Color
    }

    let teile: [Teil]
    @State private var gewaehlt: String?

    private static let fuge: CGFloat = 2
    private static let dicke: CGFloat = 16

    /// Breiten der Abschnitte: Die Fugen gehen anteilig ab, die Verhältnisse bleiben wahr.
    static func breiten(_ werte: [Double], gesamt: CGFloat) -> [CGFloat] {
        let summe = werte.reduce(0) { $0 + max(0, $1) }
        guard summe > 0 else { return werte.map { _ in 0 } }
        let platz = max(0, gesamt - fuge * CGFloat(max(0, werte.count - 1)))
        return werte.map { platz * CGFloat(max(0, $0) / summe) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                let breiten = Self.breiten(teile.map(\.wert), gesamt: geo.size.width)
                HStack(alignment: .bottom, spacing: Self.fuge) {
                    ForEach(Array(teile.enumerated()), id: \.element.id) { index, teil in
                        Rectangle().fill(teil.farbe)
                            .frame(width: breiten[index], height: Self.dicke)
                            .offset(y: gewaehlt == teil.id ? -6 : 0)
                            // Schmales Band, aber mit dem Daumen zu treffen.
                            .contentShape(Rectangle().inset(by: -14))
                            .onTapGesture { withAnimation(.snappy) { gewaehlt = gewaehlt == teil.id ? nil : teil.id } }
                            .accessibilityElement()
                            .accessibilityLabel(teil.name)
                            .accessibilityValue(teil.wert.geld)
                            .accessibilityAddTraits(.isButton)
                    }
                }
                .frame(height: Self.dicke + 6, alignment: .bottom)
                // Oben 6 pt Luft für den angehobenen Abschnitt; die Rundung sitzt an den Enden des Bands.
                .mask(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 5, style: .continuous).frame(height: gewaehlt == nil ? Self.dicke : Self.dicke + 6)
                }
            }
            .frame(height: Self.dicke + 6)
            if let teil = teile.first(where: { $0.id == gewaehlt }) {
                FlexZeile {
                    Text(teil.name).font(stil.textStark).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
                    FlexLuecke()
                    Text(teil.wert.geld).font(stil.textStark).monospacedDigit().foregroundStyle(stil.tinte)
                }
                .accessibilityHidden(true)
            }
        }
    }
}

/// Zeile auf dem Depot mit feiner Linie: Beschriftung, Wert und Pfeil. Erklärungen stehen erst im Blatt dahinter.
struct DepotZeile: View {
    let titel: String
    var wert: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                FlexZeile {
                    Text(titel).foregroundStyle(stil.tinte).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    FlexLuecke()
                    if let wert { Text(wert).monospacedDigit().foregroundStyle(stil.tinte) }
                }
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(stil.gedaempft)
            }
            .font(Stil.schrift(.figtree, .regular, 17, .body))
            .padding(.vertical, 8)
            .frame(minHeight: 52)
            Rectangle().fill(stil.linie).frame(height: stil.linieFein)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("depot.explain"))
    }
}

/// Zwei Zeilen: Steuer des Landes (DE: Freistellungsauftrag, AT: KESt, CH: Verrechnungssteuer) und Gebühren der letzten zwölf Monate.
/// Zeitraum, Rechnung und Hinweise öffnen sich beim Antippen.
struct SteuerUndGebuehren: View {
    let freibetrag: Rechner.Freibetrag
    let jahr: Int
    /// Letzte erfasste Buchung, die in die Rechnung eingeht.
    let bis: Date
    /// Freistellungsauftrag bei der Bank (nur DE, aus dem Profil).
    var freistellung: Double = 0
    let gebuehren: Double
    let zeige: (Herkunft) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button { zeige(steuerErklaerung) } label: { DepotZeile(titel: steuerTitel, wert: steuerWert) }.buttonStyle(.plain)
            Button { zeige(Herkunft(titel: T("depot.fees.title"), kopf: gebuehren.geld, fuss: T("depot.fees.period"))) } label: {
                DepotZeile(titel: T("depot.fees.short"), wert: gebuehren.geld)
            }
            .buttonStyle(.plain)
        }
    }

    private var mitAuftrag: Bool { freistellung > 0 }
    private var grenze: Double { mitAuftrag ? freistellung : (freibetrag.grenze ?? 0) }

    private var steuerTitel: String {
        switch freibetrag.land {
        case .de: return mitAuftrag ? T("profile.exemption") : T("allowance.title", String(jahr))
        case .at: return T("allowance.at.short")
        case .ch: return T("allowance.ch.short")
        }
    }

    private var steuerWert: String {
        freibetrag.land == .de ? freibetrag.verbraucht.geldGanz + " / " + grenze.geldGanz : freibetrag.einbehalten.geld
    }

    /// Alles, was früher als Kleintext auf dem Depot stand.
    private var steuerErklaerung: Herkunft {
        var saetze: [String] = []
        switch freibetrag.land {
        case .de:
            let rest = max(0, grenze - freibetrag.verbraucht)
            saetze.append(mitAuftrag ? T("depot.order.left", rest.geld) : T("allowance.left", rest.geld))
            if mitAuftrag, freibetrag.verbraucht > freistellung { saetze.append(T("allowance.order.over", freistellung.geld)) }
            if freibetrag.ausVerkaeufen > 0 {
                saetze.append(T("allowance.split", freibetrag.ausAusschuettungen.geld, freibetrag.ausVerkaeufen.geld))
            }
        case .at: saetze.append(T("allowance.at.text", freibetrag.verbraucht.geld))
        case .ch: saetze.append(T("allowance.ch.text", freibetrag.verbraucht.geld))
        }
        saetze.append(T("allowance.note"))
        return Herkunft(titel: steuerTitel, kopf: steuerWert + "\n" + T("depot.period", String(jahr), bis.local(date: .abbreviated, time: .omitted)),
                        fuss: saetze.joined(separator: "\n\n"))
    }
}

/// Schmale Skala 0 … 1: feine Spur, Füllung im Akzent, runde Enden.
struct Skala: View {
    let anteil: Double
    var hoehe: CGFloat = 4

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(stil.linie)
                Capsule().fill(stil.akzent).frame(width: geo.size.width * CGFloat(min(1, max(0, anteil))))
            }
        }
        .frame(height: hoehe)
        .accessibilityHidden(true)
    }
}

/// Hinweis auf einen Plus-Bereich mit Taste zur Bezahlseite.
struct PlusHinweis: View {
    let titel: String
    let text: String
    let aktion: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(titel, systemImage: "lock")
                .font(stil.textStark)
                .foregroundStyle(stil.tinte)
            Text(text)
                .font(stil.text)
                .foregroundStyle(stil.gedaempft)
            Button(T("plus.show"), action: aktion)
                .buttonStyle(NebenTaste())
        }
        .depotKarte()
    }
}
