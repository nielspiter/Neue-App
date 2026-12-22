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
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    private var daten: [PositionsDaten] { positionen.map(\.daten) }
    private var buchungsDaten: [BuchungsDaten] { buchungen.map(\.daten) }
    private var land: Steuerland { Steuerland(rawValue: landRaw) ?? .de }
    private var jahr: Int { Calendar.current.component(.year, from: .now) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
            SeitenKopf(T("tab.depot")) { auge }
            ScrollViewReader { rolle in
            ScrollView {
                VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                    if positionen.contains(where: \.beispiel) { beispielHinweis }
                    fehlendeKaeufe
                    if positionen.isEmpty {
                        leer
                    } else {
                        kopf
                        verteilung
                        if Zugang.plus(core) {
                            SteuerUndGebuehren(freibetrag: Rechner.freibetrag(land: land, gemeinsam: gemeinsam, buchungen: buchungsDaten, jahr: jahr),
                                               jahr: jahr, bis: erfasstBis, freistellung: freistellung,
                                               gebuehren: Rechner.kostenImJahr(positionen: daten, buchungen: buchungsDaten,
                                                                               depotgebuehr: depotgebuehr, stichtag: .now).ordergebuehren)
                                .id("steuer")
                        } else {
                            PlusHinweis(titel: T("depot.locked.title"), text: T("depot.locked.text")) {
                                Kasse.shared.offen = true
                            }
                        }
                    }
                    let anzahlVerkauft = Rechner.verkaeufe(buchungsDaten).count
                    if anzahlVerkauft > 0 {
                        NavigationLink {
                            VerkaufteView()
                        } label: {
                            HStack {
                                Label(T("sold.open", String(anzahlVerkauft)), systemImage: "doc.plaintext")
                                    .font(stil.textStark)
                                    .foregroundStyle(stil.tinte)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(stil.gedaempft)
                            }
                            .depotKarte()
                        }
                        .buttonStyle(.plain)
                    }
                    Text(T("disclaimer.short"))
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
            .sheet(item: $herkunft) { BelegBlatt(herkunft: $0) }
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

    /// „Depotwert“, der Betrag groß und leicht, darunter Quelle und Stand.
    private var kopf: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("depot.value.title"))
                .font(stil.marke)
                .foregroundStyle(stil.tinte)
            Text(Rechner.depotwert(daten).geld)
                .font(stil.gesamtwert)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.bottom, 2)
                // Die Marke aus dem Beleg als Strich: Diese Zahl lässt sich antippen.
                .overlay(alignment: .bottom) { Capsule().fill(stil.markenStrich).frame(height: 3) }
                .herkunftAntippbar { herkunft = .summe(positionen) }
            if let stand = Rechner.stand(daten) {
                Text(T(positionen.contains(where: \.beispiel) ? "depot.value.demo" : "depot.value.source", stand.local(date: .long, time: .omitted)))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
        }
        .accessibilityElement(children: .contain)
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
                        Image(systemName: "chevron.right").font(.caption.weight(.semibold))
                    }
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
        VStack(alignment: .leading, spacing: 20) {
            MusterBeleg()
            Text(T("depot.empty.text"))
                .font(stil.abschnitt)
                .foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("depot.empty.capture"), action: onErfassen)
                .buttonStyle(HauptTaste())
            Button(T("depot.empty.demo")) { DemoDaten.insert(into: context) }
                .font(stil.textStark)
                .foregroundStyle(stil.akzent)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
    }
}

/// Eine Zeile der Verteilung: Name und Wert, feiner Anteilsbalken, „x Stück · y %“ (ohne „seit Kauf“).
struct PositionsZeile: View {
    let position: Position
    /// Anteil am Depotwert (0–100).
    let prozent: Double

    /// Farbe des Abschnitts im Band.
    let farbe: Color
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Circle().fill(farbe).frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 3) {
                Text(position.name)
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .lineLimit(schriftgroesse.isAccessibilitySize ? nil : 2)
                Text(T("position.pieces", position.stueck.eingabe) + " · " + prozent.prozent)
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
                            .frame(width: breiten[index], height: 56)
                            .offset(y: gewaehlt == teil.id ? -6 : 0)
                            .contentShape(Rectangle())
                            .onTapGesture { withAnimation(.snappy) { gewaehlt = gewaehlt == teil.id ? nil : teil.id } }
                            .accessibilityElement()
                            .accessibilityLabel(teil.name)
                            .accessibilityValue(teil.wert.geld)
                            .accessibilityAddTraits(.isButton)
                    }
                }
                .frame(height: 62, alignment: .bottom)
                // Oben 6 pt Luft für den angehobenen Abschnitt; die Rundung sitzt an den Enden des Bands.
                .mask(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous).frame(height: gewaehlt == nil ? 56 : 62)
                }
            }
            .frame(height: 62)
            if let teil = teile.first(where: { $0.id == gewaehlt }) {
                HStack(alignment: .firstTextBaseline) {
                    Text(teil.name).font(stil.textStark).foregroundStyle(stil.tinte).lineLimit(1)
                    Spacer(minLength: 8)
                    Text(teil.wert.geld).font(stil.textStark).monospacedDigit().foregroundStyle(stil.tinte)
                }
                .accessibilityHidden(true)
            }
        }
    }
}

/// Leichte Karte: Freistellungsauftrag bzw. Freibetrag (AT: KESt, CH: Verrechnungssteuer) mit Quelle und Zeitraum,
/// darunter die direkt bezahlten Gebühren der letzten 12 Monate.
struct SteuerUndGebuehren: View {
    let freibetrag: Rechner.Freibetrag
    let jahr: Int
    /// Letzte erfasste Buchung, die in die Rechnung eingeht.
    let bis: Date
    /// Freistellungsauftrag bei der Bank (nur DE, aus dem Profil).
    var freistellung: Double = 0
    let gebuehren: Double

    private var zeitraum: String {
        T("depot.period", String(jahr), bis.local(date: .abbreviated, time: .omitted))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(zeitraum)
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
            switch freibetrag.land {
            case .de:
                deutschland
            case .at:
                kopfZeile(T("allowance.at.title", String(jahr)), freibetrag.einbehalten.geld)
                Text(T("allowance.at.text", freibetrag.verbraucht.geld))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            case .ch:
                kopfZeile(T("allowance.ch.title", String(jahr)), freibetrag.einbehalten.geld)
                Text(T("allowance.ch.text", freibetrag.verbraucht.geld))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
            }
            Text(T("allowance.note"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
            Rectangle().fill(stil.linie).frame(height: stil.linieFein)
                .padding(.vertical, 4)
            kopfZeile(T("depot.fees.title"), gebuehren.geld)
            Text(T("depot.fees.period"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
        }
        .depotKarte()
    }

    /// DE: Freistellungsauftrag aus dem Profil (sonst Sparer-Pauschbetrag) als feine Segmentleiste.
    @ViewBuilder
    private var deutschland: some View {
        let mitAuftrag = freistellung > 0
        let grenze = mitAuftrag ? freistellung : (freibetrag.grenze ?? 0)
        let rest = max(0, grenze - freibetrag.verbraucht)
        kopfZeile(mitAuftrag ? T("profile.exemption") : T("allowance.title", String(jahr)),
                  freibetrag.verbraucht.geldGanz + " / " + grenze.geldGanz)
        SegmentLeiste(anteil: grenze > 0 ? min(1, freibetrag.verbraucht / grenze) : 0)
        Text(mitAuftrag ? T("depot.order.left", rest.geld) : T("allowance.left", rest.geld))
            .font(stil.text)
            .monospacedDigit()
            .foregroundStyle(stil.tinte)
        if mitAuftrag, freibetrag.verbraucht > freistellung {
            Text(T("allowance.order.over", freistellung.geld))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
        }
        if freibetrag.ausVerkaeufen > 0 {
            Text(T("allowance.split", freibetrag.ausAusschuettungen.geld, freibetrag.ausVerkaeufen.geld))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
        }
    }

    private func kopfZeile(_ titel: String, _ wert: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                Text(titel)
                Spacer(minLength: 12)
                Text(wert).monospacedDigit().fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(titel).fixedSize(horizontal: false, vertical: true)
                Text(wert).monospacedDigit()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(stil.textStark)
        .foregroundStyle(stil.tinte)
        .accessibilityElement(children: .combine)
    }
}

/// Feine Segmentleiste 0 … Grenze (20 schmale Felder, gefüllt im Akzent).
struct SegmentLeiste: View {
    let anteil: Double
    var anzahl: Int = 20

    var body: some View {
        let voll = anteil > 0 ? max(1, Int((min(1, anteil) * Double(anzahl)).rounded())) : 0
        HStack(spacing: 3) {
            ForEach(0..<anzahl, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(index < voll ? stil.akzent : stil.linie)
                    .frame(height: 6)
            }
        }
        .accessibilityHidden(true)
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

/// Ruhige Buchungszeile: Titel links, Betrag rechts.
struct BelegZeile: View {
    let titel: String
    let wert: Double
    var stark = false

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(titel)
                .font(stark ? stil.textStark : stil.text)
                .foregroundStyle(stil.tinte)
            Spacer(minLength: 12)
            Text(wert.geld)
                .font(stark ? stil.textStark : stil.zahl)
                .monospacedDigit()
                .foregroundStyle(stil.tinte)
        }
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
