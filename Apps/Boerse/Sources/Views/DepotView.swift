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
    @AppStorage(DepotEinstellung.depotgebuehrKey) private var depotgebuehr = 0.0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    @State private var herkunft: Herkunft?
    @Namespace private var raum
    @ScaledMetric(relativeTo: .body) private var massstab: CGFloat = 1
    @State private var alleOffen = false
    @State private var weg: Weg?
    /// Stand vor dem Erfassen; steht noch auf dem Blatt, bis der neue Beleg angekommen ist.
    @State private var vorher: Stand?
    /// Welche Buchungen es vor dem Erfassen schon gab.
    @State private var bekannt: Set<PersistentIdentifier>?
    /// Der neue Beleg über dem Depotblatt, nur kurz nach dem Speichern.
    @State private var streifen: Streifen?
    @State private var ankunft: Task<Void, Never>?
    @State private var bandZug: CGFloat = 1
    @State private var bandDa = true
    /// Die große Zahl ist unter dem Titel verschwunden.
    @State private var zahlWeg = false

    private struct Stand: Equatable { var wert: Double, belege: Int }

    /// Was auf dem Streifen steht: Name und Stück, bei mehreren Belegen ihre Zahl.
    struct Streifen: Equatable {
        var links: String
        var rechts: String?
        var ansage: String
        /// Der Beleg ändert den Bestand, also auch den Depotwert.
        var imDepotwert = true
        /// Kennung der geänderten Position: Zu ihrer Zeile führt das Band. `nil` bei Belegen zu verschiedenen Papieren.
        var isin: String?
        /// Was sich an ihrem Bestand geändert hat: „80 + 5 = 85 Stück“.
        var rechnung: String?
    }
    enum Weg: Hashable { case auswertung, position, belege, angaben, verkaufte, weitere }

    static let hoechstens = 5

    private var daten: [PositionsDaten] { positionen.map(\.daten) }
    private var buchungsDaten: [BuchungsDaten] { buchungen.map(\.daten) }
    private var land: Steuerland { Steuerland(rawValue: landRaw) ?? .de }
    private var mitPlus: Bool { Zugang.plus(core, positionen) }
    private var beispiel: Bool { positionen.contains(where: \.beispiel) }

    var body: some View {
        NavigationStack {
            seite
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if naechsterFest { naechster.padding(.horizontal, stil.rand).padding(.vertical, 12).background(stil.grund).overlay(alignment: .top) { Linie() } }
            }
            .simultaneousGesture(TapGesture().onEnded { beendeAnkunft() }, including: streifen == nil ? .subviews : .all)
            .navigationDestination(item: $weg) { ziel in
                Group {
                    switch ziel {
                    case .auswertung: AuswertungView()
                    case .belege: BelegeView()
                    case .position: if let p = positionen.max(by: { $0.wert < $1.wert }) { PositionView(position: p) }
                    case .angaben: if let p = positionen.max(by: { $0.wert < $1.wert }) { PositionAngabenView(position: p) }
                    case .verkaufte: VerkaufteView()
                    case .weitere: WeitereBuchungenView()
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
        .onChange(of: buchungen.count, initial: true) { _, _ in
            // Nur für Bildschirmfotos: `-shotAnkunft YES` lässt den Moment nach dem Speichern stehen.
            guard Foto.schalter("shotAnkunft"), let neu = Depotblatt.bewegungen(positionen: positionen, buchungen: buchungen).first else { return }
            streifen = Self.streifen([neu], namen: Depotblatt.namen(positionen, buchungen), bestand: positionen.map(\.daten), alle: buchungsDaten)
        }
        .onChange(of: verdeckt) { _, zu in
            if zu {
                beendeAnkunft()
                bekannt = Set(buchungen.map(\.persistentModelID))
                vorher = positionen.isEmpty || beispiel ? nil : jetzigerStand
            } else {
                ankommen()
            }
        }
    }

    /// Neue Gestaltung zum Testen: das Depot als Flächen. Das leere Depot bleibt, wie es ist.
    private var alsFlaechen: Bool { LookVariant.shown(lookRaw) == .bold && !positionen.isEmpty }

    @ViewBuilder
    private var seite: some View {
        let summe: String? = zahlWeg && !positionen.isEmpty ? Rechner.depotwert(daten).geld : nil
        if alsFlaechen {
            FlaechenSeite(titel: T("tab.depot"), stand: Rechner.stand(daten), alt: zuAlt, summe: summe) { auge } inhalt: { inhalt }
        } else {
            HauptSeite(T("tab.depot"), summe: summe) {
                if !positionen.isEmpty { auge }
            } inhalt: {
                inhalt
            }
        }
    }

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            hinweise
            if positionen.isEmpty {
                leer
                verkauft
            } else if alsFlaechen {
                flaechen
                zeilen
                Text(T("flaeche.hinweis"))
                    .font(stil.notiz).foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                    .nebenbei()
                    .padding(.top, 14)
                    .zeilenkante()
            } else {
                VStack(spacing: 16) {
                    if let streifen { streifenBlatt(streifen).transition(.offset(y: 40).combined(with: .opacity)) }
                    stapel
                }
                .padding(.trailing, bandlage?.platz ?? 0)
                .backgroundPreferenceValue(Depotanker.self) { anker in
                    GeometryReader { geo in belegweg(anker, geo) }.accessibilityHidden(true)
                }
                zeilen
            }
        }
        .textGrenze()
        .padding(.horizontal, stil.rand)
        .padding(.top, beispiel || alsFlaechen ? 0 : Geraet.klein ? 6 : 12)
        .padding(.bottom, alsFlaechen ? 40 : 24)
        .background {
            // Rollen kürzt den Moment nach dem Speichern ab.
            GeometryReader { geo in
                Color.clear.onChange(of: geo.frame(in: .named(Rollraum.name)).minY) { alt, neu in if abs(neu - alt) > 2 { beendeAnkunft() } }
            }
        }
    }

    // MARK: Neue Gestaltung

    /// Alter in Tagen, wenn der Stand zu alt ist; beim Beispiel nie.
    private var zuAlt: Int? { beispiel ? nil : Depotflaeche.zuAlt(Rechner.stand(daten), jetzt: jetzt) }

    private var flaechen: some View {
        let sortiert = positionen.sorted { $0.wert == $1.wert ? $0.name < $1.name : $0.wert > $1.wert }
        return VStack(alignment: .leading, spacing: 0) {
            wertTaste(mitStand: false, rand: 0)
            if let streifen { neuerBeleg(streifen).padding(.top, 14).transition(.opacity) }
            Flaechenblatt(sortiert: sortiert, namen: Depotblatt.namen(positionen), ohne: Set(Rechner.fehlendeKaeufe(buchungsDaten).keys), verborgen: betraegeAus,
                          geaendert: streifen?.isin, bestand: streifen?.rechnung)
                .padding(.top, 20)
            // Bei wenigen Belegen steht unten schon „Nächsten Beleg erfassen“.
            if zuAlt != nil, !zeigtNaechsten { neuererAuszug.padding(.vertical, 8) }
            Linie().padding(.top, 6)
        }
    }

    /// Der eben gespeicherte Beleg, kurz über den Flächen; seine Zeile ist so lange hinterlegt.
    private func neuerBeleg(_ s: Streifen) -> some View {
        HStack(spacing: 12) {
            Text(s.links.festeStriche).font(stil.zeile).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if let rechts = s.rechts { Text(rechts).font(stil.zeileStark).monospacedDigit().fixedSize() }
        }
        .foregroundStyle(stil.tinte)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(minHeight: 44)
        .background(stil.akzentHell, in: RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var neuererAuszug: some View {
        Button(action: onErfassen) {
            HStack(spacing: 8) {
                Text(T("flaeche.neuer")).font(stil.reiheStark).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Pfeil(farbe: stil.pruefen)
            }
            .foregroundStyle(stil.pruefen)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(minHeight: 48)
            .background(stil.pruefen.opacity(0.1), in: RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("neuererAuszug")
    }

    /// Nur für Bildschirmfotos: `-shotOpen auswertung|position|summe|belegzeile|belege` geht dieselben Wege wie ein Tipp.
    private func fotoWeg() async {
        guard let ziel = UserDefaults.standard.string(forKey: "shotOpen") else { return }
        try? await Task.sleep(nanoseconds: 600_000_000)
        switch ziel {
        case "auswertung", "kosten": await gehe(.auswertung)
        case "position", "positionswert": await gehe(.position)
        case "belege", "belegzeile": await gehe(.belege)
        case "angaben": await gehe(.angaben)
        case "verkaufte": await gehe(.verkaufte)
        case "weitere": await gehe(.weitere)
        case "summe": herkunft = .summe(positionen)
        case "steuer": herkunft = steuer.herkunft
        default: break
        }
        // Öffnet die Unterseite noch ein Blatt, wartet das Foto darauf.
        if !FotoZiel.mitBlatt.contains(ziel) { FotoZiel.shared.wartet = false }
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
            Augenform(zu: betraegeAus)
                .stroke(stil.tinte, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                .frame(width: 24, height: 24)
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
                .contentShape(Rectangle())
                .accessibilityIdentifier("removeDemo")
        }
    }

    @ViewBuilder
    private var hinweise: some View {
        VStack(alignment: .leading, spacing: 16) {
            if beispiel { beispielHinweis }
            fehlendeKaeufe
            offeneReihenfolge
        }
        .padding(.bottom, !Rechner.fehlendeKaeufe(buchungsDaten).isEmpty || !offeneTage.isEmpty ? 16 : beispiel ? 8 : 0)
    }

    private var offeneTage: [Rechner.OffeneReihenfolge] {
        Rechner.offeneReihenfolgen(buchungen.filter { !$0.beispiel }.map(\.daten))
    }

    // MARK: Neuer Beleg

    /// Das Band nach dem Speichern läuft im Seitenrand, ganz neben den Blättern: Sie bleiben so breit wie sonst, und kein Name bricht anders um.
    struct Bandlage: Equatable {
        /// So viel schmaler sind die Blätter.
        var platz: CGFloat
        /// Vom rechten Rand der Blätter bis zur Außenkante des Bands.
        var aussen: CGFloat
        var breite: CGFloat

        /// 6 neben dem Blatt, 10 breit, 4 bis zum Rand des Bildschirms.
        static let imRand = Bandlage(platz: 0, aussen: 16, breite: 10)
    }

    private var bandlage: Bandlage? { streifen?.imDepotwert == true ? .imRand : nil }

    private var jetzigerStand: Stand {
        Stand(wert: Rechner.depotwert(daten), belege: Self.quellen(positionen: positionen, buchungen: buchungen).belege)
    }

    /// Was auf dem Streifen steht. `nil`, wenn nichts dazukam.
    static func streifen(_ neu: [Buchung], namen: [String: String], bestand: [PositionsDaten] = [], alle: [BuchungsDaten] = []) -> Streifen? {
        guard let erste = neu.first else { return nil }
        // Eine Ausschüttung oder Gebühr zählt nicht zum Depotwert: Zu ihm führt dann kein Band.
        let imDepotwert = neu.contains { $0.art.bewegtStuecke }
        guard neu.count == 1 else {
            // Ein Depotauszug ist ein Beleg mit vielen Positionen.
            let text = Anzahl.text(neu.count, neu.allSatisfy { $0.art == .bestand } ? "count.positions" : "count.slips")
            let papiere = Set(neu.filter { $0.art.bewegtStuecke }.map { $0.isin.uppercased() })
            return Streifen(links: text, rechts: nil, ansage: text, imDepotwert: imDepotwert, isin: papiere.count == 1 ? papiere.first : nil)
        }
        let name = namen[erste.isin.uppercased()] ?? (erste.name.isEmpty ? erste.art.titel : Kurzname.teile(erste.name).name)
        let rechts: String
        switch erste.art {
        case .kauf: rechts = Stueckzahl.text(erste.stueck, vorzeichen: "+ ")
        case .verkauf: rechts = Stueckzahl.text(erste.stueck, vorzeichen: "− ")
        case .kapitalmassnahme: rechts = T("field.pieces.after") + " " + erste.stueck.eingabe
        case .bestand: rechts = Stueckzahl.text(erste.stueck)
        case .ausschuettung, .gebuehr, .steuer: rechts = Depotblatt.ausmachend(erste).geld
        }
        let isin = erste.isin.uppercased()
        let rechnung = bestand.first { $0.isin.uppercased() == isin }.flatMap { bestandsRechnung(erste.daten, danach: $0.stueck, alle: alle) }
        return Streifen(links: name, rechts: rechts, ansage: [name, rechts, rechnung].compactMap { $0 }.joined(separator: ", "), imDepotwert: imDepotwert,
                        isin: imDepotwert ? isin : nil, rechnung: rechnung)
    }

    /// „80 + 5 = 85 Stück“, „85 − 10 = 75 Stück“, beim ersten Kauf nur „5 Stück“. `nil`, wenn eine Kapitalmaßnahme den Bestand anders bestimmt.
    static func bestandsRechnung(_ neu: BuchungsDaten, danach: Double, alle: [BuchungsDaten]) -> String? {
        let isin = neu.isin.uppercased()
        guard neu.art == .kauf || neu.art == .verkauf, !alle.contains(where: { $0.art.nenntBestand && $0.isin.uppercased() == isin }) else { return nil }
        let kauf = neu.art == .kauf, vorher = ((kauf ? danach - neu.stueck : danach + neu.stueck) * 1_000_000).rounded() / 1_000_000
        guard vorher > 0 else { return vorher == 0 ? Stueckzahl.text(danach) : nil }
        return vorher.eingabe + (kauf ? " + " : " − ") + neu.stueck.eingabe + " = " + Stueckzahl.text(danach)
    }

    /// Der neue Beleg gleitet über das Depotblatt, das Band führt von ihm zur geänderten Position, dabei zählt die Summe um. Nach drei Sekunden
    /// verschwindet er im Stapel. „Bewegung reduzieren“: Streifen und Band stehen drei Sekunden still da.
    private func ankommen() {
        guard let alt = bekannt else { return }
        bekannt = nil
        ankunft = Task { @MainActor in
            func warte(_ ms: Int) async -> Bool {
                try? await Task.sleep(for: .milliseconds(ms))
                return !Task.isCancelled
            }
            guard await warte(450) else { return }
            // Frisch gelesen: Die Listen dieser Ansicht kennen den eben gespeicherten Beleg hier vielleicht noch nicht.
            let alle = (try? context.fetch(FetchDescriptor<Buchung>())) ?? [], bestand = (try? context.fetch(FetchDescriptor<Position>())) ?? []
            let neu = alle.filter { !alt.contains($0.persistentModelID) && !$0.beispiel }
            guard !bestand.isEmpty, let zettel = Self.streifen(neu, namen: Depotblatt.namen(bestand, alle), bestand: bestand.map(\.daten), alle: alle.map(\.daten)) else {
                vorher = nil
                return
            }
            UIAccessibility.post(notification: .announcement, argument: zettel.ansage + (zettel.imDepotwert ? ", " + T("depot.value.title") + " " + Rechner.depotwert(bestand.map(\.daten)).geld : ""))
            bandDa = zettel.imDepotwert
            if ruhig {
                bandZug = 1
                vorher = nil
                streifen = zettel
                guard await warte(3000) else { return }
                withAnimation(.easeOut(duration: 0.2)) { streifen = nil }
                return
            }
            bandZug = 0
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { streifen = zettel }
            guard await warte(350) else { return }
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.6)) {
                bandZug = 1
                vorher = nil
            }
            guard await warte(3600) else { return }
            withAnimation(.easeOut(duration: 0.2)) { bandDa = false }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { streifen = nil }
        }
    }

    /// Tippen, Rollen oder erneutes Erfassen: sofort zurück zum gewohnten Blatt.
    private func beendeAnkunft() {
        guard !Foto.schalter("shotAnkunft") else { return }
        ankunft?.cancel()
        ankunft = nil
        guard streifen != nil || vorher != nil else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            vorher = nil
            streifen = nil
        }
    }

    /// Der neue Beleg über dem Depotblatt.
    private func streifenBlatt(_ s: Streifen) -> some View {
        HStack(spacing: 12) {
            Text(s.links.festeStriche).font(stil.zeile).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if let rechts = s.rechts { Text(rechts).font(stil.zeileStark).monospacedDigit().fixedSize() }
        }
        .foregroundStyle(stil.tinte)
        .anchorPreference(key: Depotanker.self, value: .bounds) { [.zeile: $0] }
        .padding(.horizontal, 17)
        .padding(.vertical, 8)
        .frame(minHeight: 46)
        // Ergänzen, nicht ersetzen: Sonst ginge die Lage der Zeile darin verloren.
        .transformAnchorPreference(key: Depotanker.self, value: .bounds) { $0[.streifen] = $1 }
        .accessibilityElement(children: .combine)
    }

    /// Hinter den Texten: die Blätter und das Band dazwischen, in jeder Schriftgröße dasselbe.
    private func belegweg(_ anker: [Depotstelle: Anchor<CGRect>], _ geo: GeometryProxy) -> some View {
        var band: Belegband?
        if bandDa, let zeile = anker[.zeile], let zahl = anker[.zahl], let blatt = anker[.blatt] {
            band = Self.band(zeile: geo[zeile], position: anker[.position].map { geo[$0] }, zahl: geo[zahl], rand: geo[blatt].maxX, lage: bandlage ?? .imRand)
        }
        return Blattband(blaetter: [Depotstelle.streifen, .blatt].compactMap { stelle in anker[stelle].map { geo[$0] } }, band: band, gezogen: bandZug)
    }

    /// Vom Streifen neben den Blättern an der Summe vorbei zur geänderten Position. Gehört der Beleg zu keiner einzelnen Zeile (mehrere Papiere, alles
    /// verkauft), endet es unter der Summe.
    static func band(zeile: CGRect, position: CGRect?, zahl: CGRect, rand: CGFloat, lage: Bandlage) -> Belegband {
        let summe = Markerlage.rahmen(zeile: zahl.height, breite: zahl.width).offsetBy(dx: zahl.minX, dy: zahl.minY)
        return .neben(von: Markerlage.strich(zeile), nach: position.map(Markerlage.strich) ?? summe, aussen: rand + lage.aussen, breite: lage.breite)
    }

    // MARK: Blatt und Stapel

    private var stapel: some View {
        let belege = vorher?.belege ?? jetzigerStand.belege
        return VStack(spacing: 0) {
            depotblatt
            Blattkanten(belege: belege)
                .contentShape(Rectangle().inset(by: -4))
                .onTapGesture { weg = .belege }
        }
    }

    private var depotblatt: some View {
        let sortiert = positionen.sorted { $0.wert == $1.wert ? $0.name < $1.name : $0.wert > $1.wert }
        let gross = schriftgroesse.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            wertTaste()
            // Ein Balken mit nur einem Teil sagt nichts.
            if sortiert.count > 1 {
                DepotBand(teile: Self.teile(sortiert.map(\.wert)), hoehe: gross ? 12 : 8)
                    .padding(.horizontal, 17)
                    .padding(.top, Geraet.klein ? 12 : 16)
                    .padding(.bottom, 8)
            } else {
                Linie().padding(.horizontal, 17).padding(.top, 15).padding(.bottom, 3)
            }
            positionsListe(sortiert)
        }
        .padding(.top, Geraet.klein ? 14 : 18)
        .padding(.bottom, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Fläche und Rand zeichnet `belegweg`: Dazwischen endet nach dem Speichern das Band.
        .transformAnchorPreference(key: Depotanker.self, value: .bounds) { $0[.blatt] = $1 }
    }

    /// Stand, Zahl und Unterschied sind eine Taste: Sie öffnet den Rechenweg.
    /// `mitStand: false` in der neuen Gestaltung: Dort steht der Stand schon oben fest.
    private func wertTaste(mitStand: Bool = true, rand: CGFloat = 17) -> some View {
        let wert = vorher?.wert ?? Rechner.depotwert(daten)
        let unterschied = vorher == nil ? Depotblatt.unterschiedZumKaufpreis(positionen: positionen, buchungen: buchungen).map { T("depot.diff", VerkaufteView.mitVorzeichen($0)) } : nil
        let stand = Rechner.stand(daten)
        return Button { herkunft = .summe(positionen) } label: {
            VStack(alignment: .leading, spacing: 0) {
                if mitStand, let stand {
                    Text(stand.stand)
                        .font(stil.zeile).monospacedDigit().foregroundStyle(stil.gedaempft).nebenbei()
                }
                Text(wert.geld)
                    .font(betraegeAus ? stil.depotwertPunkte : stil.depotwert)
                    .foregroundStyle(stil.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .contentTransition(.numericText(value: wert))
                    .markerStreifen(da: streifen?.imDepotwert != true && (Self.strichGehtMit || herkunft?.markiert == nil), quelle: "depotwert", in: raum)
                    .anchorPreference(key: Depotanker.self, value: .bounds) { [.zahl: $0] }
                    .rollZahl(weg: $zahlWeg)
                if let unterschied {
                    Text(unterschied)
                        .font(stil.zeileStark).monospacedDigit().foregroundStyle(stil.akzent)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .nebenbei()
                        .padding(.top, 6)
                }
            }
            .padding(.horizontal, rand)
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
        let geaendert = streifen?.isin, breite = Geraet.breite - 2 * stil.rand - (bandlage?.platz ?? 0)
        // Die eben geänderte Position ist immer zu sehen, auch wenn sie sonst unter „weitere“ stünde.
        let sichtbar = sortiert.enumerated().filter { alleOffen || $0.offset < Self.hoechstens || $0.element.isin.uppercased() == geaendert }
        let rest = sortiert.count - sichtbar.count
        let zeilen: [(name: String, betrag: String)] = sichtbar.map {
            (name: namen[$0.element.isin.uppercased()] ?? $0.element.name, betrag: Self.zeilenWert($0.element, einzige: sortiert.count == 1))
        }
        // Passt irgendwo ein Wort nicht neben den Betrag, stehen in allen Zeilen die Beträge unter den Namen.
        let unter = PositionsZeile.untereinander(zeilen, breite: breite, mitStrich: sortiert.count > 1, massstab: massstab)
        let knapp = !unter && !schriftgroesse.isAccessibilitySize && PositionsZeile.knapp(zeilen, breite: breite, mitStrich: sortiert.count > 1, massstab: massstab)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(sichtbar.enumerated()), id: \.element.element.persistentModelID) { i, eintrag in
                let position = eintrag.element, neu = geaendert != nil && position.isin.uppercased() == geaendert
                NavigationLink {
                    PositionView(position: position)
                } label: {
                    PositionsZeile(name: zeilen[i].name, betrag: zeilen[i].betrag, prozent: gesamt > 0 ? position.wert * 100 / gesamt : 0,
                                   farbe: sortiert.count > 1 ? Self.farbe(eintrag.offset) : nil, betragUnten: unter, knapp: knapp, bestand: neu ? Depotblatt.bestandsZeile(streifen?.rechnung, stueck: position.stueck, betrag: zeilen[i].betrag) : nil, geaendert: neu, breite: breite)
                }
                .buttonStyle(.plain)
            }
            if rest > 0, !alleOffen {
                Button { withAnimation(ruhig ? .easeOut(duration: 0.2) : .snappy) { alleOffen = true } } label: {
                    HStack(spacing: Bandstrich.abstand) {
                        Bandstrich(farbe: stil.bandRest)
                        Text(Anzahl.text(rest, "depot.more")).font(stil.textStark).foregroundStyle(stil.akzent)
                        Spacer(minLength: 0)
                        Pfeil(nach: .unten, farbe: stil.akzent)
                    }
                    .padding(.horizontal, 17)
                    .frame(minHeight: 46)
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
                HStack(spacing: 8) {
                    Text(quellenText).font(stil.reiheStark).foregroundStyle(stil.akzent)
                        .contentTransition(.numericText())
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Pfeil()
                }
                .frame(minHeight: Geraet.klein ? 46 : 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("slips.hint"))
            .accessibilityIdentifier("belege")
            .padding(.top, 7)
            .zeilenkante()
            // Mit einer einzigen Position gibt es nichts zu verteilen; Gebühren und Steuern aus Plus bleiben erreichbar.
            if positionen.count > 1 || mitPlus {
                NavigationLink { AuswertungView() } label: {
                    DepotZeile(titel: T("depot.analysis.link"),
                               wert: mitPlus ? Depotblatt.kostenImJahr(daten, buchungen: buchungsDaten, depotgebuehr: depotgebuehr, stichtag: jetzt) : T("depot.plus"), leise: true, hoehe: Self.zeilenHoehe)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("auswertung")
                .zeilenkante()
            }
            steuerZeile
            verkauft
            if zeigtNaechsten, !naechsterFest { naechster.padding(.top, 26) }
        }
    }

    /// Auf dem niedrigen iPhone etwas flacher: So steht auch „Freistellungsauftrag“ ganz über der Leiste.
    private static var zeilenHoehe: CGFloat { Geraet.klein ? 46 : 51 }

    private var zeigtNaechsten: Bool {
        !positionen.isEmpty && Depotblatt.zeigtNaechsten(bewegungen: Depotblatt.bewegungen(positionen: positionen, buchungen: buchungen).count, beispiel: beispiel)
    }

    /// Steht der Knopf „Nächsten Beleg erfassen“ fest über der Leiste? Wo die Seite länger als der Bildschirm werden kann (niedriges iPhone, größere Schrift), schnitte die
    /// Leiste ihn sonst mitten durch.
    static func knopfFest(klein: Bool, schrift: DynamicTypeSize) -> Bool { klein || schrift > .xLarge }

    private var naechsterFest: Bool { zeigtNaechsten && Self.knopfFest(klein: Geraet.klein, schrift: schriftgroesse) }

    /// Bei größter Schrift ein kurzes Wort in einer Zeile.
    private var naechster: some View {
        let gross = schriftgroesse.isAccessibilitySize
        return Button(action: onErfassen) { Text(T(gross ? "depot.next.short" : "depot.next")).lineLimit(gross ? 1 : nil).minimumScaleFactor(gross ? 0.6 : 1) }
            .buttonStyle(HauptTaste(knapp: true))
            .accessibilityLabel(T("depot.next"))
            .accessibilityIdentifier("naechsterBeleg")
    }

    /// Nur für Deutschland; Österreich und die Schweiz finden ihre Steuer in der Auswertung.
    @ViewBuilder
    private var steuerZeile: some View {
        if Self.zeigtSteuer(land) {
            let steuer = self.steuer
            Button { if mitPlus { herkunft = steuer.herkunft } else { Kasse.shared.offen = true } } label: {
                DepotZeile(titel: steuer.titel, wert: mitPlus ? steuer.wert : T("depot.plus"), leise: true, hinweis: mitPlus ? T("depot.explain") : "", hoehe: Self.zeilenHoehe)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("steuer")
            .zeilenkante()
        }
    }

    private var steuer: SteuerErklaerung {
        SteuerErklaerung(freibetrag: Rechner.freibetrag(land: land, gemeinsam: gemeinsam, buchungen: buchungsDaten, jahr: jahr),
                         jahr: jahr, bis: SteuerErklaerung.erfasstBis(buchungen, jahr: jahr, jetzt: jetzt, land: land), freistellung: freistellung)
    }

    static func zeigtSteuer(_ land: Steuerland) -> Bool { land == .de }

    private var jahr: Int { Calendar.app.component(.year, from: jetzt) }

    @ViewBuilder
    private var verkauft: some View {
        let anzahl = Rechner.verkaeufe(buchungsDaten).count
        if anzahl > 0 {
            NavigationLink { VerkaufteView() } label: { DepotZeile(titel: T("sold.open", String(anzahl))) }.buttonStyle(.plain).zeilenkante()
        }
        let weitere = WeitereBuchungenView.liste(positionen: positionen, buchungen: buchungen).count
        if weitere > 0 {
            NavigationLink { WeitereBuchungenView() } label: { DepotZeile(titel: T("other.open", String(weitere))) }.buttonStyle(.plain)
                .accessibilityIdentifier("weitereBuchungen")
                .zeilenkante()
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
        let gelesen = bewegt.filter { $0.quelle == .dokument }
        // Ein Depotauszug ist ein Beleg, auch wenn er viele Positionen nennt.
        let auszuege = Set(gelesen.filter { $0.art == .bestand }.map(\.datum)).count
        let belege = gelesen.filter { $0.art != .bestand }.count + auszuege
        return (belege, gelesen.count < bewegt.count || positionen.contains(where: \.kursVonHand))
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
                                           : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
    }

    private var leer: some View {
        VStack(alignment: .leading, spacing: 0) {
            LeererBeleg()
            Titel(T("depot.empty.line"), rang: .abschnitt)
                .padding(.top, Geraet.klein ? 24 : 32)
            Button(T("depot.empty.capture"), action: onErfassen)
                .buttonStyle(HauptTaste())
                .padding(.top, Geraet.klein ? 16 : 24)
            Button { DemoDaten.insert(into: context) } label: {
                Text(T("depot.empty.demo")).font(stil.reiheStark).foregroundStyle(stil.akzent)
                    .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
    }
}

/// Stellen auf dem Depot, an denen Papier und Band liegen.
private enum Depotstelle: Hashable { case streifen, zeile, blatt, zahl, position }

private struct Depotanker: PreferenceKey {
    static let defaultValue: [Depotstelle: Anchor<CGRect>] = [:]
    static func reduce(value: inout [Depotstelle: Anchor<CGRect>], nextValue: () -> [Depotstelle: Anchor<CGRect>]) {
        value.merge(nextValue()) { $1 }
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

    /// Der volle Name zum Anzeigen: Umgebrochen wird vor „UCITS ETF (Dist)“, nie mitten darin und nie in „All-World“.
    static func voll(_ name: String) -> String {
        let kurz = teile(name).name
        guard let zusatz = zusatz(name), name == kurz + " " + zusatz else { return name.festeStriche }
        return kurz.festeStriche + " " + zusatz.zusammen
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

/// Auge in dünnem Strich wie die Zeichen der Leiste; durchgestrichen, solange Beträge verborgen sind. Feld 24, bündig am rechten Rand.
struct Augenform: Shape {
    let zu: Bool

    func path(in r: CGRect) -> Path {
        let s = r.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
        var p = Path()
        p.move(to: pt(2.1, 12))
        p.addCurve(to: pt(22.9, 12), control1: pt(6.5, 3.6), control2: pt(18.5, 3.6))
        p.addCurve(to: pt(2.1, 12), control1: pt(18.5, 20.4), control2: pt(6.5, 20.4))
        p.closeSubpath()
        p.addEllipse(in: CGRect(x: r.minX + 9.4 * s, y: r.minY + 8.9 * s, width: 6.2 * s, height: 6.2 * s))
        if zu {
            p.move(to: pt(4.5, 20.5))
            p.addLine(to: pt(20.5, 3.5))
        }
        return p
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

/// Eine Position auf dem Depotblatt: Strich in der Farbe des Balkens, kurzer Name, Wert und der Pfeil zur Position. VoiceOver nennt den Anteil
/// dazu.
struct PositionsZeile: View {
    let name: String
    /// Fertig geschrieben, damit „Beträge ausblenden“ sofort wirkt.
    let betrag: String
    /// Anteil am Depotwert (0–100).
    let prozent: Double
    /// `nil` bei nur einer Position: Dann gibt es keinen Balken.
    var farbe: Color? = nil
    /// Betrag unter dem Namen statt daneben (große Beträge auf schmalen iPhones).
    var betragUnten = false
    /// Einen Punkt kleiner und enger, wenn dadurch weniger Namen umbrechen (siehe `knapp(_:breite:mitStrich:massstab:)`).
    var knapp = false
    /// Gleich nach dem Speichern: „80 + 5 = 85 Stück“ unter dem Namen, und das Band endet an dieser Zeile.
    var bestand: String? = nil
    var geaendert = false
    /// Breite des Blatts.
    var breite = Geraet.breite - 2 * stil.rand
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    /// Auf sehr schmalen iPhones rückt der Pfeil näher, damit der Name in zwei Zeilen passt. `breite`: die des Blatts.
    static func pfeilAbstand(_ breite: CGFloat) -> CGFloat { breite < 275 ? 2 : breite < 330 ? 4 : 8 }
    static let rand: CGFloat = 17
    /// Auf einem noch schmaleren Blatt holen Rand, Lücke und Pfeil den Platz für Name und Betrag wieder herein.
    static func rechterRand(_ breite: CGFloat) -> CGFloat { breite < 275 ? 11 : rand }
    static func luecke(_ breite: CGFloat) -> CGFloat { breite < 275 ? 3 : 8 }

    /// `true`, sobald in einer Zeile ein einzelnes Wort des Namens nicht neben den Betrag passt oder der Name dort mehr als zwei Zeilen
    /// bräuchte. `massstab`: Vergrößerung der Schrift.
    static func untereinander(_ zeilen: [(name: String, betrag: String)], breite: CGFloat, mitStrich: Bool, massstab: CGFloat = 1) -> Bool {
        let text = Stil.uiSchrift(.figtree, .regular, 16 * massstab), stark = Stil.gleicheZiffern(Stil.uiSchrift(.figtree, .semibold, 16 * massstab))
        func weite(_ t: String, _ s: UIFont) -> CGFloat { (t as NSString).size(withAttributes: [.font: s]).width }
        // Ränder, Strich, Lücke, Abstand zum Pfeil und Pfeil.
        let fest: CGFloat = rand + rechterRand(breite) + (mitStrich ? 14 : 0) + luecke(breite) + pfeilAbstand(breite) + 12
        return zeilen.contains { zeile in
            // Gemessen mit denselben gleich breiten Ziffern, die in der Zeile stehen; die normale 0 ist breiter als sie.
            let frei = breite - fest - weite(zeile.betrag, stark)
            let luecke = weite(" ", text)
            var reihen = 1
            var belegt: CGFloat = 0
            for wort in zeile.name.split(separator: " ") {
                let lang = weite(String(wort), text)
                if lang > frei { return true }
                if belegt > 0, belegt + luecke + lang > frei {
                    reihen += 1
                    belegt = lang
                } else {
                    belegt += (belegt > 0 ? luecke : 0) + lang
                }
            }
            return reihen > 2
        }
    }

    static let knappeLuecke: CGFloat = 6, knapperPfeil: CGFloat = 4

    /// Brechen in Schriftgröße 15 mit engeren Lücken weniger Namen um als in 16? Gilt für die ganze Liste, damit alle Zeilen gleich aussehen.
    static func knapp(_ zeilen: [(name: String, betrag: String)], breite: CGFloat, mitStrich: Bool, massstab: CGFloat = 1) -> Bool {
        func umbrueche(_ groesse: CGFloat, _ abstaende: CGFloat, _ anteil: CGFloat) -> Int {
            let text = Stil.uiSchrift(.figtree, .regular, groesse * massstab), stark = Stil.gleicheZiffern(Stil.uiSchrift(.figtree, .semibold, groesse * massstab))
            func weite(_ t: String, _ s: UIFont) -> CGFloat { (t as NSString).size(withAttributes: [.font: s]).width }
            let fest: CGFloat = rand + rechterRand(breite) + (mitStrich ? 14 : 0) + abstaende + 12
            return zeilen.filter { weite($0.name, text) > (breite - fest - weite($0.betrag, stark)) * anteil }.count
        }
        let normal = umbrueche(16, luecke(breite) + pfeilAbstand(breite), 1)
        // Mit etwas Luft, damit eine andere Schriftglättung den Namen nicht doch umbricht.
        return normal > 0 && umbrueche(15, min(knappeLuecke, luecke(breite)) + min(knapperPfeil, pfeilAbstand(breite)), 0.96) < normal
    }

    var body: some View {
        // Bei großer Schrift steht der Betrag unter dem Namen, beide auf derselben Kante neben dem Strich.
        let gross = schriftgroesse.isAccessibilitySize
        HStack(spacing: knapp ? min(Self.knapperPfeil, Self.pfeilAbstand(breite)) : Self.pfeilAbstand(breite)) {
            HStack(alignment: gross ? .top : .center, spacing: Bandstrich.abstand) {
                if let farbe { Bandstrich(farbe: farbe).padding(.top, gross ? 1 : 0) }
                if betragUnten || gross {
                    VStack(alignment: .leading, spacing: 2) { nameText; betragText }.frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    HStack(spacing: 0) { nameText; Spacer(minLength: knapp ? min(Self.knappeLuecke, Self.luecke(breite)) : Self.luecke(breite)); betragText }
                }
            }
            Pfeil()
        }
        .anchorPreference(key: Depotanker.self, value: .bounds) { geaendert ? [.position: $0] : [:] }
        .padding(.leading, Self.rand)
        .padding(.trailing, Self.rechterRand(breite))
        // Der Marker steht 3 über den Text hinaus: So bleiben 8 bis zum Balken darüber und zur Zeile darunter.
        .padding(.vertical, (gross ? 8 : 4) + (geaendert ? 7 : 0))
        .frame(minHeight: Geraet.klein ? 44 : 46)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([name, bestand, betrag, T("position.share", prozent.prozent)].compactMap { $0 }.joined(separator: ", "))
    }

    private var nameText: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(name.festeStriche).font(knapp ? Self.knappeSchrift : stil.text).foregroundStyle(stil.tinte)
            if let bestand { Text(bestand).font(stil.notiz).monospacedDigit().foregroundStyle(stil.gedaempft) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var betragText: some View { Text(betrag).font(knapp ? Self.knappStark : stil.textStark).monospacedDigit().foregroundStyle(stil.tinte).fixedSize() }

    // Wächst wie `stil.text`, damit die Messung in jeder Schriftgröße stimmt.
    private static let knappeSchrift: Font = Stil.schrift(.figtree, .regular, 15, .body)
    private static let knappStark: Font = Stil.schrift(.figtree, .semibold, 15, .body)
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
    var hoehe: CGFloat = 51

    var body: some View {
        VStack(spacing: 0) {
            Linie()
            HStack(spacing: 8) {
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
            .frame(minHeight: hoehe)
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
            ($0.art == .ausschuettung || $0.art == .verkauf || (land == .at && $0.art == .steuer)) && Calendar.app.component(.year, from: $0.datum) == jahr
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

    /// Deutschland: die Rechnung vom Auftrag bis zu dem, was noch frei ist, Zeile für Zeile.
    private var rechnung: Herkunft {
        func minus(_ betrag: Double) -> String { BetraegeAusblenden.aktiv ? betrag.geld : "− " + betrag.geld }
        var zeilen = [Herkunft.Zeile(links: titel, rechts: grenze.geld),
                      Herkunft.Zeile(links: T("allowance.payouts", String(jahr)), rechts: minus(freibetrag.ausAusschuettungen))]
        if freibetrag.ausVerkaeufen > 0 { zeilen.append(Herkunft.Zeile(links: T("allowance.sales", String(jahr)), rechts: minus(freibetrag.ausVerkaeufen))) }
        zeilen.append(Herkunft.Zeile(links: T("allowance.free"), rechts: max(0, grenze - freibetrag.verbraucht).geld))
        let ueber = mitAuftrag && freibetrag.verbraucht > freistellung ? T("allowance.order.over", freistellung.geld) + "\n\n" : ""
        return Herkunft(zeilen: zeilen, titel: titel, kopf: zeitraum, markiert: zeilen.count - 1, fuss: ueber + T("allowance.note.de"), summenlinie: zeilen.count - 1)
    }

    private var zeitraum: String { T("depot.period", String(jahr), bis.local(date: .numeric, time: .omitted)) }

    private var teile: String? {
        freibetrag.ausVerkaeufen > 0 ? T("allowance.split", freibetrag.ausAusschuettungen.geld, freibetrag.ausVerkaeufen.geld) : nil
    }

    var herkunft: Herkunft {
        var saetze: [String] = []
        switch freibetrag.land {
        case .de: return rechnung
        case .at:
            saetze.append(T("allowance.at.text", freibetrag.verbraucht.geld))
            if let teile { saetze.append(teile) }
            if freibetrag.gutgeschrieben > 0 {
                saetze.append(T("allowance.at.credit", (freibetrag.einbehaltenVorGutschrift).geld, freibetrag.gutgeschrieben.geld))
            }
        case .ch: saetze.append(T("allowance.ch.text", freibetrag.verbraucht.geld))
        }
        saetze.append(T("allowance.note"))
        return Herkunft(titel: titel, kopf: wert + "\n" + zeitraum, fuss: saetze.joined(separator: "\n\n"))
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
            Button(action: aktion) {
                HStack(spacing: 8) {
                    Text(T("plus.show")).font(stil.textStark).foregroundStyle(stil.akzent)
                    Pfeil(farbe: stil.akzent)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
