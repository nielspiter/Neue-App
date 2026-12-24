import SwiftUI
import SwiftData
import PhotoCore

/// Start: Das Depot ist das oberste Blatt eines Stapels aus den eigenen Belegen. Auf dem Blatt stehen Stand, Wert, Unterschied zum
/// Kaufpreis, ein Balken und die Positionen; darunter, aus wie vielen Belegen es entstand.
struct DepotView: View {
    @AppStorage(BetraegeAusblenden.key) private var betraegeAus = false
    /// „Erfassen“ liegt gerade darüber: Der neue Beleg gleitet erst danach unter das Blatt.
    var verdeckt = false
    var onErfassen: () -> Void = {}

    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.jetzt) private var jetzt
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Query(sort: \Position.name) private var positionen: [Position]
    @Query(sort: \Buchung.datum, order: .reverse) private var buchungen: [Buchung]
    @AppStorage(Steuerland.key) private var landRaw = Steuerland.de.rawValue
    @AppStorage(DepotEinstellung.gemeinsamKey) private var gemeinsam = false
    @AppStorage(DepotEinstellung.freistellungKey) private var freistellung = 1000.0

    @State private var herkunft: Herkunft?
    @Namespace private var raum
    @State private var alleOffen = false
    @State private var weg: Weg?
    /// Stand vor dem Erfassen; steht noch auf dem Blatt, bis der neue Beleg angekommen ist.
    @State private var vorher: Stand?
    @State private var gleitet = false
    @State private var angekommen = false
    @State private var zug: CGFloat = 1

    private struct Stand: Equatable { var wert: Double, belege: Int }
    enum Weg: Hashable { case auswertung, position, belege }

    static let hoechstens = 5

    private var daten: [PositionsDaten] { positionen.map(\.daten) }
    private var buchungsDaten: [BuchungsDaten] { buchungen.map(\.daten) }
    private var land: Steuerland { Steuerland(rawValue: landRaw) ?? .de }
    private var mitPlus: Bool { Zugang.plus(core, positionen) }
    private var beispiel: Bool { positionen.contains(where: \.beispiel) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SeitenKopf(T("tab.depot")) { if !positionen.isEmpty { auge } }
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        hinweise
                        if positionen.isEmpty {
                            leer
                            verkauft
                        } else {
                            stapel
                            zeilen
                        }
                    }
                    .textGrenze()
                    .padding(.horizontal, stil.rand)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            }
            .navigationDestination(item: $weg) { ziel in
                Group {
                    switch ziel {
                    case .auswertung: AuswertungView()
                    case .belege: BelegeView()
                    case .position: if let p = positionen.max(by: { $0.wert < $1.wert }) { PositionView(position: p) }
                    }
                }
                .onAppear { FotoZiel.shared.erreicht = true }
            }
            .onAppear {
                // Eigene Aufgabe: Die der Seite endet, sobald sich eine Unterseite darüberschiebt.
                guard Foto.an, !FotoZiel.shared.begonnen else { return }
                FotoZiel.shared.begonnen = true
                Task { await fotoWeg() }
            }
            .sheet(item: $herkunft) { h in
                if h.markiert != nil { BelegBlatt(herkunft: h).markenZiel("depotwert", in: raum) } else { BelegBlatt(herkunft: h) }
            }
            .grundFlaeche()
            .toolbar(.hidden, for: .navigationBar)
            .tint(stil.tinte)
        }
        .onChange(of: verdeckt) { _, zu in
            if zu { vorher = positionen.isEmpty || beispiel ? nil : jetzigerStand } else { ankommen() }
        }
    }

    /// Nur für Bildschirmfotos: `-shotOpen auswertung|position|summe|belegzeile|belege` geht dieselben Wege wie ein Tipp.
    private func fotoWeg() async {
        guard let ziel = UserDefaults.standard.string(forKey: "shotOpen") else { return }
        try? await Task.sleep(nanoseconds: 600_000_000)
        switch ziel {
        case "auswertung", "kosten": await gehe(.auswertung)
        case "position", "positionswert": await gehe(.position)
        case "belege", "belegzeile": await gehe(.belege)
        case "summe": herkunft = .summe(positionen)
        default: break
        }
        FotoZiel.shared.wartet = false
    }

    /// Auf langsamen Testrechnern geht der erste Versuch manchmal verloren: dann noch einmal.
    private func gehe(_ ziel: Weg) async {
        for _ in 0..<6 {
            weg = ziel
            try? await Task.sleep(nanoseconds: 900_000_000)
            if FotoZiel.shared.erreicht { return }
            weg = nil
            try? await Task.sleep(nanoseconds: 200_000_000)
        }
    }

    private var auge: some View {
        Button {
            betraegeAus.toggle()
        } label: {
            Image(systemName: betraegeAus ? "eye.slash" : "eye")
                .font(.system(size: 20))
                .foregroundStyle(stil.tinte)
                .frame(width: 44, height: 44, alignment: .trailing)
                .contentShape(Rectangle())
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
        .padding(.horizontal, 12).padding(.vertical, 4)
        .papier()
    }

    @ViewBuilder
    private var hinweise: some View {
        VStack(alignment: .leading, spacing: 16) {
            if beispiel { beispielHinweis }
            fehlendeKaeufe
            offeneReihenfolge
        }
        .padding(.bottom, beispiel || !Rechner.fehlendeKaeufe(buchungsDaten).isEmpty || !offeneTage.isEmpty ? 16 : 0)
    }

    private var offeneTage: [Rechner.OffeneReihenfolge] {
        Rechner.offeneReihenfolgen(buchungen.filter { !$0.beispiel }.map(\.daten))
    }

    // MARK: Neuer Beleg

    private var jetzigerStand: Stand {
        Stand(wert: Rechner.depotwert(daten), belege: Self.quellen(positionen: positionen, buchungen: buchungen).belege)
    }

    /// Ein Blatt gleitet unter das Depotblatt, dann zählen Zahl und Anzahl um, und der Marker zieht sich einmal neu.
    private func ankommen() {
        guard let alt = vorher else { return }
        guard jetzigerStand.belege > alt.belege, !ruhig else {
            withAnimation(ruhig ? .easeOut(duration: 0.2) : nil) { vorher = nil }
            return
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(450))
            angekommen = false
            gleitet = true
            try? await Task.sleep(for: .milliseconds(30))
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { angekommen = true }
            try? await Task.sleep(for: .milliseconds(400))
            Haptics.tap()
            gleitet = false
            zug = 0
            withAnimation(.easeOut(duration: 0.35)) { vorher = nil }
            withAnimation(.easeOut(duration: 0.45)) { zug = 1 }
        }
    }

    // MARK: Blatt und Stapel

    private var stapel: some View {
        let belege = vorher?.belege ?? jetzigerStand.belege
        return VStack(spacing: 0) {
            depotblatt.zIndex(1)
            Blattkanten(belege: belege)
                .contentShape(Rectangle().inset(by: -4))
                .onTapGesture { weg = .belege }
        }
        .background(alignment: .bottom) {
            if gleitet {
                RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).fill(stil.papier)
                    .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1))
                    .frame(height: 120)
                    .offset(y: angekommen ? 0 : 180)
                    .opacity(angekommen ? 1 : 0)
                    .accessibilityHidden(true)
            }
        }
    }

    private var depotblatt: some View {
        let sortiert = positionen.sorted { $0.wert == $1.wert ? $0.name < $1.name : $0.wert > $1.wert }
        let gross = schriftgroesse.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            wertTaste
            // Ein Balken mit nur einem Teil sagt nichts.
            if sortiert.count > 1 {
                DepotBand(teile: Self.teile(sortiert.map(\.wert)), hoehe: gross ? 12 : 8)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 8)
            } else {
                Linie().padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 4)
            }
            positionsListe(sortiert)
        }
        .padding(.top, 16)
        .padding(.bottom, 4)
        .papier()
    }

    /// Stand, Zahl und Unterschied sind eine Taste: Sie öffnet den Rechenweg.
    private var wertTaste: some View {
        let wert = vorher?.wert ?? Rechner.depotwert(daten)
        let unterschied = vorher == nil ? Depotblatt.unterschiedZumKaufpreis(positionen: positionen, buchungen: buchungen).map { T("depot.diff", VerkaufteView.mitVorzeichen($0)) } : nil
        let stand = Rechner.stand(daten)
        return Button { herkunft = .summe(positionen) } label: {
            VStack(alignment: .leading, spacing: 0) {
                if let stand {
                    Text(stand.stand)
                        .font(stil.zeile).monospacedDigit().foregroundStyle(stil.gedaempft).nebenbei()
                        .padding(.bottom, 4)
                }
                Text(wert.geld)
                    .font(stil.depotwert)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .contentTransition(.numericText(value: wert))
                    .markerStreifen(da: Self.strichGehtMit || herkunft?.markiert == nil, zug: zug, quelle: "depotwert", in: raum)
                if let unterschied {
                    Text(unterschied)
                        .font(stil.zeileStark).monospacedDigit().foregroundStyle(stil.akzent)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .nebenbei()
                        .padding(.top, 6)
                }
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.vorgelesen(wert: wert, stand: stand, unterschied: unterschied))
        .accessibilityHint(T("depot.sum.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { herkunft = .summe(positionen) }
        .accessibilityIdentifier("depotwert")
    }

    static func vorgelesen(wert: Double, stand: Date?, unterschied: String?) -> String {
        [T("depot.value.title") + " " + wert.geld, stand.map { T("depot.asof", $0.local(date: .long, time: .omitted)) }, unterschied]
            .compactMap { $0 }.joined(separator: ", ")
    }

    private func positionsListe(_ sortiert: [Position]) -> some View {
        let namen = Depotblatt.namen(positionen)
        let gesamt = Rechner.depotwert(daten)
        let rest = max(0, sortiert.count - Self.hoechstens)
        let sichtbar = alleOffen ? sortiert : Array(sortiert.prefix(Self.hoechstens))
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(sichtbar.enumerated()), id: \.element.persistentModelID) { rang, position in
                NavigationLink {
                    PositionView(position: position)
                } label: {
                    PositionsZeile(name: namen[position.isin.uppercased()] ?? position.name, betrag: Self.zeilenWert(position, einzige: sortiert.count == 1),
                                   prozent: gesamt > 0 ? position.wert * 100 / gesamt : 0, farbe: sortiert.count > 1 ? Self.farbe(rang) : nil)
                }
                .buttonStyle(.plain)
            }
            if rest > 0, !alleOffen {
                Button { withAnimation(ruhig ? .easeOut(duration: 0.2) : .snappy) { alleOffen = true } } label: {
                    HStack(spacing: Bandstrich.abstand) {
                        Bandstrich(farbe: stil.bandRest)
                        Text(Anzahl.text(rest, "depot.more")).font(stil.textStark).foregroundStyle(stil.akzent)
                        Spacer(minLength: 0)
                        Pfeil(nach: "chevron.down", farbe: stil.akzent)
                    }
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Bei einer einzigen Position steht ihr Wert schon groß darüber: Die Zeile zeigt, woraus er entsteht.
    static func zeilenWert(_ position: Position, einzige: Bool) -> String {
        einzige && !BetraegeAusblenden.aktiv ? position.stueck.eingabe + " × " + position.letzterKurs.geld : position.wert.geld
    }

    /// Farbe einer Zeile und ihres Balkenstücks nach dem Rang; ab der sechsten Position teilen sich alle das graue Stück.
    static func farbe(_ rang: Int) -> Color { rang < min(hoechstens, stil.band.count) ? stil.band[rang] : stil.bandRest }

    /// Abschnitte des Balkens in der Reihenfolge der Zeilen; ab der sechsten Position ein gemeinsamer in Grau.
    static func teile(_ werte: [Double]) -> [DepotBand.Teil] {
        var teile = werte.prefix(hoechstens).enumerated().map { DepotBand.Teil(id: $0.offset, wert: $0.element, farbe: farbe($0.offset)) }
        let rest = werte.dropFirst(hoechstens).reduce(0, +)
        if rest > 0 { teile.append(DepotBand.Teil(id: hoechstens, wert: rest, farbe: stil.bandRest)) }
        return teile
    }

    // MARK: Zeilen darunter

    private var zeilen: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { weg = .belege } label: {
                HStack(spacing: 10) {
                    Text(quellenText).font(stil.reiheStark).foregroundStyle(stil.akzent)
                        .contentTransition(.numericText())
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Pfeil(farbe: stil.akzent)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("slips.hint"))
            .accessibilityIdentifier("belege")
            .padding(.top, 4)
            // Mit einer einzigen Position gibt es nichts zu verteilen; Gebühren und Steuern aus Plus bleiben erreichbar.
            if positionen.count > 1 || mitPlus {
                NavigationLink { AuswertungView() } label: { DepotZeile(titel: T("depot.analysis.link")) }.buttonStyle(.plain)
            }
            steuerZeile
            verkauft
            if Depotblatt.zeigtNaechsten(bewegungen: Depotblatt.bewegungen(positionen: positionen, buchungen: buchungen).count, beispiel: beispiel) {
                Button(T("depot.next"), action: onErfassen)
                    .buttonStyle(HauptTaste())
                    .accessibilityIdentifier("naechsterBeleg")
                    .padding(.top, 28)
            }
        }
    }

    /// Nur für Deutschland; Österreich und die Schweiz finden ihre Steuer in der Auswertung.
    @ViewBuilder
    private var steuerZeile: some View {
        if Self.zeigtSteuer(land) {
            let steuer = SteuerErklaerung(freibetrag: Rechner.freibetrag(land: land, gemeinsam: gemeinsam, buchungen: buchungsDaten, jahr: jahr),
                                          jahr: jahr, bis: SteuerErklaerung.erfasstBis(buchungen, jahr: jahr, jetzt: jetzt, land: land), freistellung: freistellung)
            Button { if mitPlus { herkunft = steuer.herkunft } else { Kasse.shared.offen = true } } label: {
                DepotZeile(titel: steuer.titel, wert: mitPlus ? steuer.wert : T("depot.plus"), leise: true, hinweis: mitPlus ? T("depot.explain") : "")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("steuer")
        }
    }

    static func zeigtSteuer(_ land: Steuerland) -> Bool { land == .de }

    private var jahr: Int { Calendar.current.component(.year, from: jetzt) }

    @ViewBuilder
    private var verkauft: some View {
        let anzahl = Rechner.verkaeufe(buchungsDaten).count
        if anzahl > 0 {
            NavigationLink { VerkaufteView() } label: { DepotZeile(titel: T("sold.open", String(anzahl))) }.buttonStyle(.plain)
        }
    }

    /// Ab iOS 18 wandert der Strich selbst in den Beleg, davor wird er hier ausgeblendet.
    private static var strichGehtMit: Bool { if #available(iOS 18.0, *) { return true } else { return false } }

    private var quellenText: String {
        let q = Self.quellen(positionen: positionen, buchungen: buchungen)
        return Self.quelle(belege: vorher?.belege ?? q.belege, eigene: q.eigene)
    }

    /// Was im Depotwert steckt: die Belege, aus denen der heutige Bestand entstand, und ob Eingaben von Hand dabei sind.
    /// Ausschüttungen und ganz verkaufte Papiere zählen nicht mit.
    static func quellen(positionen: [Position], buchungen: [Buchung]) -> (belege: Int, eigene: Bool) {
        let bewegt = Depotblatt.bewegungen(positionen: positionen, buchungen: buchungen)
        let belege = bewegt.filter { $0.quelle == .dokument }.count
        return (belege, belege < bewegt.count || positionen.contains(where: \.kursVonHand))
    }

    /// „9 Belege“, mit „und eigene Eingaben“, wenn welche dabei sind; ohne Beleg heißt es, wer eingetragen hat.
    static func quelle(belege: Int, eigene: Bool) -> String {
        belege == 0 ? T("depot.from.hand") : Anzahl.text(belege, eigene ? "depot.from.mixed" : "depot.from")
    }

    /// Kauf und Verkauf am selben Tag ohne Uhrzeit: einmal fragen, weil die Reihenfolge das Ergebnis ändert.
    @ViewBuilder
    private var offeneReihenfolge: some View {
        if let offen = offeneTage.first {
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

    private var anordnung: AnyLayout {
        schriftgroesse.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
                                           : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
    }

    private var leer: some View {
        VStack(alignment: .leading, spacing: 0) {
            LeererBeleg()
            Text(T("depot.empty.line"))
                .font(Stil.schrift(.sora, .regular, 22, .title2))
                .foregroundStyle(stil.tinte)
                .nebenbei()
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 32)
            Button(T("depot.empty.capture"), action: onErfassen)
                .buttonStyle(HauptTaste())
                .padding(.top, 24)
            Button { DemoDaten.insert(into: context) } label: {
                Text(T("depot.empty.demo")).font(stil.reiheStark).foregroundStyle(stil.akzent)
                    .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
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

    /// Was der kurze Name weglässt, z. B. „UCITS ETF (Dist)“; `nil`, wenn nichts fehlt.
    static func zusatz(_ name: String) -> String? {
        let kurz = teile(name)
        let worte = name.split(separator: " ").map(String.init)
        let ucits = worte.firstIndex { $0.lowercased() == "ucits" }.flatMap { i -> String? in
            guard i > 0 else { return nil }
            return worte.indices.contains(i + 1) && worte[i + 1].lowercased() == "etf" ? worte[i] + " " + worte[i + 1] : worte[i]
        }
        let zusatz = [ucits, kurz.klasse.map { "(" + $0 + ")" }].compactMap { $0 }.joined(separator: " ")
        return zusatz.isEmpty ? nil : zusatz
    }
}

/// Senkrechter Strich in der Farbe des Balkenstücks: Er sagt, welches Stück zu welcher Zeile gehört.
struct Bandstrich: View {
    static let abstand: CGFloat = 10
    let farbe: Color
    @ScaledMetric(relativeTo: .body) private var hoehe: CGFloat = 18

    var body: some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous).fill(farbe).frame(width: 4, height: hoehe).accessibilityHidden(true)
    }
}

/// Eine Position auf dem Depotblatt: Strich in der Farbe des Balkens, kurzer Name und Wert. VoiceOver nennt den Anteil dazu.
struct PositionsZeile: View {
    let name: String
    /// Fertig geschrieben, damit „Beträge ausblenden“ sofort wirkt.
    let betrag: String
    /// Anteil am Depotwert (0–100).
    let prozent: Double
    /// `nil` bei nur einer Position: Dann gibt es keinen Balken.
    var farbe: Color? = nil
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    var body: some View {
        // Bei großer Schrift steht der Betrag unter dem Namen, beide auf derselben Kante neben dem Strich.
        HStack(alignment: .top, spacing: Bandstrich.abstand) {
            if let farbe { Bandstrich(farbe: farbe).padding(.top, 1) }
            FlexZeile(abstand: 0) {
                Text(name)
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                    .multilineTextAlignment(.leading)
                    .lineLimit(schriftgroesse.isAccessibilitySize ? nil : 2)
                FlexLuecke()
                Text(betrag)
                    .font(stil.textStark)
                    .monospacedDigit()
                    .foregroundStyle(stil.tinte)
                    .fixedSize()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, schriftgroesse.isAccessibilitySize ? 8 : 6)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([name, betrag, T("position.share", prozent.prozent)].joined(separator: ", "))
    }
}

/// Der eine Balken des Depotblatts: je Position ein Abschnitt, so breit wie sein wahrer Anteil. Ein Bild, nicht antippbar, stumm.
struct DepotBand: View {
    struct Teil: Identifiable {
        let id: Int
        let wert: Double
        let farbe: Color
    }

    let teile: [Teil]
    var hoehe: CGFloat = 8

    private static let fuge: CGFloat = 2

    /// Breiten der Abschnitte: Die Fugen gehen anteilig ab, die Verhältnisse bleiben wahr.
    static func breiten(_ werte: [Double], gesamt: CGFloat) -> [CGFloat] {
        let summe = werte.reduce(0) { $0 + max(0, $1) }
        guard summe > 0 else { return werte.map { _ in 0 } }
        let platz = max(0, gesamt - fuge * CGFloat(max(0, werte.count - 1)))
        return werte.map { platz * CGFloat(max(0, $0) / summe) }
    }

    var body: some View {
        GeometryReader { geo in
            let breiten = Self.breiten(teile.map(\.wert), gesamt: geo.size.width)
            HStack(spacing: Self.fuge) {
                ForEach(teile) { teil in
                    Rectangle().fill(teil.farbe).frame(width: teil.id < breiten.count ? breiten[teil.id] : 0)
                }
            }
        }
        .frame(height: hoehe)
        .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Zeile mit feiner Linie darüber: Beschriftung, Wert und Pfeil. Erklärungen stehen erst im Blatt dahinter.
struct DepotZeile: View {
    let titel: String
    var wert: String? = nil
    var leise = false
    /// Nur wo sich eine Erklärung öffnet; Zeilen zu einer Unterseite brauchen keinen Hinweis.
    var hinweis = ""

    var body: some View {
        VStack(spacing: 0) {
            Linie()
            HStack(spacing: 10) {
                // Die Lücke hat selbst 8: Mehr Abstand ließe „Freistellungsauftrag“ auf dem kleinen iPhone umbrechen.
                FlexZeile(ausrichtung: .center, abstand: 0) {
                    Text(titel).foregroundStyle(stil.tinte).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    FlexLuecke()
                    if let wert { Text(wert).monospacedDigit().foregroundStyle(leise ? stil.gedaempft : stil.tinte).fixedSize() }
                }
                Pfeil()
            }
            .font(stil.reihe)
            .padding(.vertical, 6)
            .frame(minHeight: 51)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(hinweis)
    }
}

/// Steuer des Landes (DE: Freistellungsauftrag, AT: KESt, CH: Verrechnungssteuer): Beschriftung, Wert und die Erklärung dahinter.
struct SteuerErklaerung {
    let freibetrag: Rechner.Freibetrag
    let jahr: Int
    /// Letzte erfasste Buchung, die in die Rechnung eingeht.
    let bis: Date
    /// Freistellungsauftrag bei der Bank (nur DE, aus dem Profil).
    var freistellung: Double = 0

    /// Datum der letzten erfassten Gutschrift oder des letzten Verkaufs im Jahr (sonst heute). `buchungen`: neueste zuerst.
    static func erfasstBis(_ buchungen: [Buchung], jahr: Int, jetzt: Date, land: Steuerland) -> Date {
        buchungen.first {
            ($0.art == .ausschuettung || $0.art == .verkauf || (land == .at && $0.art == .steuer)) && Calendar.current.component(.year, from: $0.datum) == jahr
        }?.datum ?? jetzt
    }

    private var mitAuftrag: Bool { freistellung > 0 }
    private var grenze: Double { mitAuftrag ? freistellung : (freibetrag.grenze ?? 0) }

    var titel: String {
        switch freibetrag.land {
        case .de: return mitAuftrag ? T("depot.exemption") : T("allowance.title", String(jahr))
        case .at: return T("allowance.at.short")
        case .ch: return T("allowance.ch.short")
        }
    }

    var wert: String {
        freibetrag.land == .de ? T("depot.order.of", freibetrag.verbraucht.geldGanz, grenze.geldGanz) : freibetrag.einbehalten.geld
    }

    private var teile: String? {
        freibetrag.ausVerkaeufen > 0 ? T("allowance.split", freibetrag.ausAusschuettungen.geld, freibetrag.ausVerkaeufen.geld) : nil
    }

    var herkunft: Herkunft {
        var saetze: [String] = []
        switch freibetrag.land {
        case .de:
            let rest = max(0, grenze - freibetrag.verbraucht)
            saetze.append(mitAuftrag ? T("depot.order.left", rest.geld) : T("allowance.left", rest.geld))
            if mitAuftrag, freibetrag.verbraucht > freistellung { saetze.append(T("allowance.order.over", freistellung.geld)) }
            if let teile { saetze.append(teile) }
        case .at:
            saetze.append(T("allowance.at.text", freibetrag.verbraucht.geld))
            if let teile { saetze.append(teile) }
            if freibetrag.gutgeschrieben > 0 {
                saetze.append(T("allowance.at.credit", (freibetrag.einbehaltenVorGutschrift).geld, freibetrag.gutgeschrieben.geld))
            }
        case .ch: saetze.append(T("allowance.ch.text", freibetrag.verbraucht.geld))
        }
        saetze.append(T(freibetrag.land == .de ? "allowance.note.de" : "allowance.note"))
        return Herkunft(titel: titel, kopf: wert + "\n" + T("depot.period", String(jahr), bis.local(date: .abbreviated, time: .omitted)),
                        fuss: saetze.joined(separator: "\n\n"))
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
                .fixedSize(horizontal: false, vertical: true)
            Button(T("plus.show"), action: aktion)
                .buttonStyle(NebenTaste())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
