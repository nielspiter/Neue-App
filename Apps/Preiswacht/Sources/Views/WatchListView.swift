import SwiftUI
import SwiftData
import PhotoCore

/// „Wache“: oben die Wache, die ihrem Wunschpreis am nächsten ist, darunter alle anderen. Die Liste rollt unter der Leiste durch.
struct WatchListView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.jetzt) private var now
    @Environment(\.rand) private var rand
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Mitteilungen in den iPhone-Einstellungen abgeschaltet.
    @State private var notificationsOff = false
    @State private var path: [UUID] = []
    /// Wachen, für die gerade ein Link oder ein Preis eingetragen wird.
    @State private var linkFuer: Watch?
    @State private var preisFuer: Watch?
    /// Höhen über und unter dem Bild: Es bekommt, was übrig bleibt.
    @State private var kopfHoch: CGFloat = 0
    @State private var wacheHoch: CGFloat = 0
    @State private var zeilenHoch: CGFloat = 0
    /// Neue Gestaltung: gelber Boden, jede Zeile für sich und was nach den Zeilen kommt.
    @State private var bodenHoch: CGFloat = 0
    @State private var jeZeile: [UUID: CGFloat] = [:]
    @State private var schlussHoch: CGFloat = 0
    /// Kleines iPhone: „Alle Preise“ wurde angetippt.
    @State private var alleZeilen = false
    private var mass = Mass()
    /// Neue Gestaltung zum Testen.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query(sort: \Watch.createdAt, order: .reverse) private var all: [Watch]

    private var watches: [Watch] {
        all.filter { !$0.archived && !$0.isPurchased }.sorted(by: PriceRules.closestFirst)
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if neu {
                    if watches.isEmpty { neuerAnfang } else { neueListe }
                } else {
                    if watches.isEmpty { emptyStart } else { list }
                }
            }
            .ueberLeiste()
            .navigationDestination(for: UUID.self) { id in
                if let w = all.first(where: { $0.uuid == id }) { WatchDetailView(watch: w) }
            }
            .onChange(of: path) { _, neu in if !neu.isEmpty { nav.rueck = nil } }
            .toolbar(.hidden, for: .navigationBar)
            .modifier(Mitteilungsstand(aus: $notificationsOff))
            .modifier(Behebung(linkFuer: $linkFuer, preisFuer: $preisFuer))
            .task {
                if ShotDemo.geloescht {
                    try? await Task.sleep(for: .milliseconds(900))
                    if let letzte = watches.last { delete(letzte) }
                }
                guard let gesucht = ShotDemo.detail else { return }
                // Die Beispiele kommen erst kurz nach dem Erscheinen dazu.
                for _ in 0..<20 where path.isEmpty {
                    try? await Task.sleep(for: .milliseconds(300))
                    if path.isEmpty, let w = watches.first(where: { gesucht.isEmpty || $0.title == gesucht }) { path = [w.uuid] }
                }
            }
        }
    }

    // MARK: Liste

    /// Der Titel sagt, was los ist. „Bewacht“ heißt nur, was die App selbst prüft; sonst steht dabei, wie viele es insgesamt sind.
    static func titel(_ watches: [Watch]) -> String {
        if let top = watches.first, PriceRules.status(top) == .reached { return T("hit.title") }
        return bewacht(watches)
    }

    /// Wie viele Preise die App selbst prüft.
    static func bewacht(_ watches: [Watch]) -> String {
        guard watches.contains(where: Pruefstand.hatLink) else { return T("list.title.none") }
        // Die einzige Wache wartet auf die Wahl der Ausführung: Dann fehlt etwas von Ihnen, nicht von der App.
        if watches.count == 1, Pruefstand.wartetAufWahl(watches) { return T("list.title.choice") }
        let zahl = watches.filter(Pruefstand.prueftSelbst).count
        if zahl < watches.count { return T("list.title.some", zahl, watches.count) }
        return zahl == 1 ? T("list.title.one") : T("list.title.many", zahl)
    }

    /// Ohne Plus käme bei geschlossener App ohnehin keine Meldung; dann gibt es auch nichts einzuschalten.
    private var warnt: Bool { notificationsOff && core.purchases.hasAccess && Pruefstand.hintergrundErlaubt }

    private var neu: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Neue Gestaltung: der erste Preis ohne Plus.
    private var istErster: Bool { ErsterPreis.gilt(watches, plus: core.purchases.hasAccess) }

    private func pruefeAlle() async {
        await WatchService.checkAll(watches, force: true) { try? context.save() }
        try? context.save()
    }

    private var list: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        Titel(Self.titel(watches))
                        Pruefzeile(watches: watches).padding(.top, 4)
                        if warnt { MitteilungenAus(text: T("list.notif.off")).padding(.top, 12) }
                    }
                    .hoehe($kopfHoch)
                    if let top = watches.first {
                        if PriceRules.status(top) == .reached { treffer(top) } else { alltag(top, bild: bildHoehe(geo.size.height)) }
                    }
                }
                .padding(.top, rand.titel).padding(.horizontal, 20).padding(.bottom, 16)
            }
            .refreshable { await pruefeAlle() }
        }
    }

    /// Das Bild füllt, was Kopf und Zeilen übrig lassen, mindestens 120 und höchstens 232.
    private func bildHoehe(_ sichtbar: CGFloat) -> CGFloat {
        // Unter der ersten Stufe braucht die Beschriftung mehr Platz als darüber.
        if big { return watches.first.map { TreppenLage.steigt($0.steps) } == true ? 200 : 134 }
        if warnt { return 130 }
        let hoechstens: CGFloat = watches.count == 1 ? 232 : 228
        guard zeilenHoch > 0, wacheHoch > 0 else { return watches.count > 3 ? 190 : hoechstens }
        return min(hoechstens, max(120, sichtbar - rand.titel - kopfHoch - wacheHoch - 12 - zeilenHoch - 29))
    }

    @ViewBuilder private func alltag(_ top: Watch, bild: CGFloat) -> some View {
        open(top) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    PfeilName(top.name).padding(.top, big ? 24 : 16)
                    PreisOderSatz(watch: top)
                    // Dass der Versand darin steckt, sagt die Seite der Wache; hier steht dafür im Bild, wo der Preis herkommt.
                    StatusText(watch: top)
                }
                .hoehe($wacheHoch)
                if top.current != nil {
                    StairLine(steps: top.steps, target: top.targetPrice, now: now, bleed: 20, punkte: Pruefstand.stoerung(top) != nil,
                              anfang: top.anfangText, ziel: top.zielText)
                        .frame(height: bild).padding(.horizontal, -20).padding(.top, big ? 16 : 12)
                } else {
                    // Noch nichts gemessen: gepunktet, wie es laufen soll.
                    EmptyStairs().frame(height: min(bild, big ? 160 : Screen.isSmall ? 150 : 200)).padding(.horizontal, -20).padding(.top, big ? 16 : 12)
                }
            }
            .modifier(WacheVorlesen(watch: top))
        }
        VStack(alignment: .leading, spacing: 0) {
            ausweg(top)
            if watches.count > 1 {
                zeilen(ersteLinie: top.current == nil || Pruefstand.stoerung(top) != nil).padding(.top, big ? 24 : 16)
            } else if Self.zeigtTipp(top) {
                tipp.padding(.top, 24)
            }
        }
        .hoehe($zeilenHoch)
    }

    /// Beim Treffer steht der Weg zum Shop gleich unter dem Bild, bei sehr großer Schrift schon unter dem Preis.
    @ViewBuilder private func treffer(_ top: Watch) -> some View {
        open(top) {
            VStack(alignment: .leading, spacing: 0) {
                PfeilName(top.name).padding(.top, big ? 24 : 16)
                BigPrice(top.priceText)
                // Bei sehr großer Schrift folgt gleich der Knopf: Der Versand gehört zum Preis, nicht darunter.
                if big { TrefferOrt(watch: top).padding(.bottom, 8) }
                if let unter = top.unterWunsch { satz(unter, .semibold) }
                if let weniger = top.wenigerAlsAmAnfang { satz(weniger, top.unterWunsch == nil ? .semibold : .regular) }
                if !big {
                    TrefferOrt(watch: top).padding(.top, 2)
                    trefferBild(top).padding(.top, 12)
                }
            }
            .modifier(WacheVorlesen(watch: top))
        }
        if let url = top.shopURL {
            BlockButton(title: top.shopButton, oneLine: true) { openURL(url) }
                .padding(.top, big ? 24 : 12)
                .accessibilityIdentifier("hitShop")
        }
        if big {
            trefferBild(top).padding(.top, 24)
        }
        ausweg(top)
        if watches.count > 1 { zeilen(ersteLinie: true).padding(.top, 24) } else { tipp.padding(.top, 24) }
    }

    private func satz(_ text: String, _ weight: Font.Weight) -> some View {
        Text(text).schrift(.text, weight).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    /// Prüft die App diese Wache nicht selbst: warum, und was hilft.
    @ViewBuilder private func ausweg(_ w: Watch) -> some View {
        if let stoerung = Pruefstand.stoerung(w) {
            if stoerung == .ausfuehrung {
                // Ohne sie passiert nichts: Das ist der eine nächste Schritt.
                BlockButton(title: stoerung.tat) { behebe(w, stoerung) }.padding(.top, 24).accessibilityIdentifier("fixWatch")
            } else {
                StoerungsZeile(stoerung: stoerung, name: w.name) { behebe(w, stoerung) }.padding(.top, big ? 16 : 12)
            }
        }
    }

    private func behebe(_ w: Watch, _ stoerung: Stoerung) {
        switch stoerung {
        case .link: linkFuer = w
        case .gesperrt, .keinPreis, .abPreis, .waehrung: preisFuer = w
        // Die Seite der Wache lädt den Shop noch einmal und stellt die Ausführungen zur Wahl.
        case .ausfuehrung:
            nav.waehltFuer = w.uuid
            path = [w.uuid]
        }
    }

    @ViewBuilder private func trefferBild(_ top: Watch) -> some View {
        if let target = top.targetPrice {
            RingingStairs(steps: top.steps, target: target, key: PlayedHits.key(top.uuid, price: top.steps.last?.price ?? 0), wunsch: top.zielText)
                .frame(height: (big ? 98 : Screen.isSmall ? 88 : 104) + StringGeometry.below)
                // Die Linie läuft von Bildkante zu Bildkante.
                .padding(.horizontal, -20)
        }
    }

    private func zeilen(ersteLinie: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(watches.dropFirst().enumerated()), id: \.element.uuid) { i, w in
                // Vor der ersten Zeile liegt schon die gelbe Linie.
                if i > 0 || ersteLinie { GaugeRule() }
                open(w) { WatchRow(watch: w, now: now) }
                if let stoerung = Pruefstand.stoerung(w) {
                    StoerungsZeile(stoerung: stoerung, name: w.name) { behebe(w, stoerung) }.padding(.top, big ? 0 : -6).padding(.bottom, big ? 12 : 8)
                }
            }
            GaugeRule()
        }
    }

    /// Wie es mit dem nächsten Link schneller geht, hilft erst, wenn dieser hier läuft.
    static func zeigtTipp(_ w: Watch) -> Bool {
        let stoerung = Pruefstand.stoerung(w)
        return stoerung == nil || stoerung == .link
    }

    private var tipp: some View {
        Text(T("tip.share")).schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    /// Antippen öffnet die Wache, langes Drücken bietet Löschen an.
    private func open<Label: View>(_ w: Watch, @ViewBuilder label: () -> Label) -> some View {
        NavigationLink(value: w.uuid, label: label)
            .buttonStyle(.plain)
            .contextMenu {
                Button(role: .destructive) { delete(w) } label: { SwiftUI.Label(T("action.delete"), systemImage: "trash") }
            }
    }

    // MARK: Neue Gestaltung

    /// Oben der Satz zur ersten Wache, darunter ihr Verlauf als Linie bis auf das gelbe Band (`Preisbild`), dann die übrigen als ruhige Zeilen.
    private var neueListe: some View {
        GeometryReader { geo in
            ScrollViewReader { rolle in
                ScrollView {
                    if let top = watches.first { neueWache(top, sichtbar: geo.size.height, rolle: rolle) }
                }
                .refreshable { await pruefeAlle() }
            }
        }
    }

    private func neueWache(_ top: Watch, sichtbar: CGFloat, rolle: ScrollViewProxy) -> some View {
        let trifft: Bool = PriceRules.status(top) == .reached
        let kurz: Int = zeilenzahl(top, sichtbar: sichtbar)
        let uebrige: [Watch] = Array(watches.dropFirst())
        let gezeigt: [Watch] = alleZeilen ? uebrige : Array(uebrige.prefix(kurz))
        let naechste: UUID? = gezeigt.count < uebrige.count ? uebrige[gezeigt.count].uuid : nil
        return VStack(alignment: .leading, spacing: 0) {
            neuerKopf(top, trifft: trifft).padding(.horizontal, 20).hoehe($kopfHoch)
            // Der Name darüber öffnet dieselbe Seite und liest alles vor.
            open(top) { neuesBild(top, sichtbar: sichtbar, zeilen: kurz) }.accessibilityHidden(true)
            unterDemBoden(top, trifft: trifft).padding(.horizontal, 20).hoehe($wacheHoch)
            neueZeilen(gezeigt).padding(.horizontal, 20)
            neuerSchluss(top, trifft: trifft, alle: alleKnopf(naechste, rolle)).padding(.horizontal, 20).hoehe($schlussHoch)
        }
        .padding(.top, rand.titel).padding(.bottom, Self.unten)
    }

    /// Die übrigen Zeilen erscheinen an Ort und Stelle und rücken ins Bild.
    private func alleKnopf(_ naechste: UUID?, _ rolle: ScrollViewProxy) -> (() -> Void)? {
        guard let naechste else { return nil }
        return {
            alleZeilen = true
            Task { @MainActor in withAnimation { rolle.scrollTo(naechste, anchor: .center) } }
        }
    }

    /// Weiß unter der letzten Zeile: Sie klebt nie an der Menüleiste.
    private static let unten: CGFloat = 16
    /// iPhone SE: So viel geben die Abstände um das Bild her, damit ein weiterer Preis ganz darunter steht. Das Bild bleibt so hoch wie vorher.
    private static let gespart: CGFloat = 17
    /// Weiß unter der letzten Zeile, wenn die Schlusszeile erst darunter kommt; die Zeile selbst hat schon 8 pt.
    private static let knapp: CGFloat = 2
    private var eng: Bool { Screen.isSmall && !big }

    private func neuerKopf(_ top: Watch, trifft: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Kopfsatz(watch: top)
            if warnt { MitteilungenAus(text: T("list.notif.off")).padding(.top, 12) }
            open(top) {
                VStack(alignment: .leading, spacing: 2) {
                    GanzerName(name: top.name, platz: Screen.width - 40, pfeil: true, stil: .abschnitt)
                    if trifft { neuerTreffer(top) }
                }
                .modifier(WacheVorlesen(watch: top))
            }
            .padding(.top, big ? 16 : eng ? 6 : 10)
            // Sonst steht der Weg zum Shop gleich unter dem Bild; bei sehr großer Schrift wäre er dort nicht im ersten Blick.
            if trifft, knopfOben { zumShop(top).padding(.top, 16) }
        }
        .padding(.bottom, big ? 16 : eng ? (trifft ? 8 : 4) : 14)
    }

    private var knopfOben: Bool { big }

    /// Die Ersparnis; der heutige Preis steht im Titel (`Kopfsatz`), bei den Balken groß darüber.
    @ViewBuilder private func neuerTreffer(_ top: Watch) -> some View {
        if Preisbild.hier == .balken { BigPrice(top.priceText) }
        if let weniger = top.wenigerAlsAmAnfang {
            Text(weniger).schrift(.text, .semibold).foregroundStyle(Palette.accent).fixedSize(horizontal: false, vertical: true)
        }
        if let unter = top.unterWunsch { satz(unter, top.wenigerAlsAmAnfang == nil ? .semibold : .regular) }
        // Den Laden nennt sonst der Knopf.
        if top.shopURL == nil, !top.shopName.isEmpty { satz(T("hit.at", top.shopName), .regular) }
    }

    /// Beim Treffer der Knopf zum Laden.
    @ViewBuilder private func zumShop(_ top: Watch) -> some View {
        if let url = top.shopURL {
            let knopf = knopfText(top)
            BlockButton(title: knopf.text, oneLine: knopf.einzeilig) { openURL(url) }.accessibilityIdentifier("hitShop")
        }
    }

    /// „Für 75 € zu shop-c.example“, solange der Preis von heute ist. In großer Schrift auf zwei Zeilen; nur wenn der Name des Ladens allein
    /// schon breiter ist als der Knopf, steht dort bloß der Laden.
    private func knopfText(_ top: Watch) -> (text: String, einzeilig: Bool) {
        guard Preisstand.istHeute(top, now: now), let mitPreis = top.shopButtonMitPreis else { return (top.shopButton, true) }
        let platz: CGFloat = Screen.width - 40 - 24
        func breit(_ text: String) -> CGFloat { Typo.width(text, mass.size(.knopf), .medium) * 1.06 }
        if breit(mitPreis) <= platz { return (mitPreis, true) }
        return breit(top.shopName) <= platz ? (mitPreis, false) : (top.shopButton, true)
    }

    private func stufen(_ top: Watch) -> Stufenwahl {
        Stufenwahl(top.steps, hoechstens: big ? Stufenwahl.hoechstensGross : Stufenwahl.hoechstens)
    }

    private func neuesBild(_ top: Watch, sichtbar: CGFloat, zeilen: Int) -> some View {
        let wahl = stufen(top)
        let ziel: Double? = top.targetPrice
        // Liegt jeder Preis schon im Boden, gibt es darüber nichts zu zeichnen.
        let flach: Bool = wahl.stufen.allSatisfy { $0.price - (ziel ?? -1) < 0.005 }
        let hoch: CGFloat = flach && !wahl.stufen.isEmpty ? 0 : neueBildHoehe(top, sichtbar: sichtbar, zeilen: zeilen)
        let letzter: Double = wahl.stufen.last?.price ?? 0
        // „Derzeit nicht lieferbar“ kann trotzdem heißen, dass der Preis im Boden liegt.
        let imBoden: Bool = ziel.map { letzter - $0 < 0.005 } ?? false
        // Steht ein Bild darüber, nennt es den heutigen Preis selbst.
        let zeigtPreis: Bool = top.current != nil && imBoden && hoch == 0
        let gleich: Bool = ziel.map { abs(letzter - $0) < 0.005 } ?? false
        return VStack(alignment: .leading, spacing: 0) {
            if top.current == nil {
                LeeresBild().frame(height: min(hoch, 220))
            } else if hoch > 0, Preisbild.hier == .linie {
                Preislinie(steps: top.steps, ziel: ziel, currency: top.currency, now: now, ende: Preisstand.tag(top) ?? now,
                           letzterTag: Preisstand.wort(top, now: now), breite: Screen.width, hoehe: hoch,
                           ungeprueft: Pruefstand.stoerung(top) != nil, trifft: PriceRules.status(top) == .reached,
                           zielText: top.zielText, bodenHoch: $bodenHoch)
            } else if hoch > 0 {
                Stufenbild(wahl: wahl, ziel: ziel, currency: top.currency, now: now, breite: Screen.width, hoehe: hoch,
                           letzterTag: Preisstand.wort(top, now: now), istHeute: Preisstand.istHeute(top, now: now),
                           ungeprueft: Pruefstand.stoerung(top) != nil, nurTag: PriceRules.status(top) == .reached)
            }
            // Unter der Linie gehört das Band mit dem letzten Tag zum Bild.
            if top.current == nil || hoch == 0 || Preisbild.hier == .balken {
                Preisboden(ziel: top.current == nil && ziel == nil ? T("empty.yours") : top.zielText,
                           preis: zeigtPreis && !gleich ? letzter.money(top.currency) : nil,
                           tag: zeigtPreis ? Preisstand.wort(top, now: now) : nil)
                    .hoehe($bodenHoch)
            }
        }
        .contentShape(Rectangle())
    }

    private var bildFest: CGFloat { rand.titel + kopfHoch + bodenHoch + wacheHoch }

    private var zeilenHoehen: [CGFloat] { watches.dropFirst().map { jeZeile[$0.uuid] ?? 60 } }

    private func bildMindestens(_ top: Watch) -> CGFloat {
        let wahl = stufen(top)
        let schild: CGFloat = Stufenbild.schildHoehe(wahl, mass)
        return Stufenmass.mindestens(schild: schild, block: Stufenbild.blockHoehe(mass))
    }

    /// Fehlt auf kleinen iPhones nur noch ein Preis, steht er statt der Schlusszeile da, wenn das Bild dafür nicht kleiner wird.
    private func zeilenzahl(_ top: Watch, sichtbar: CGFloat) -> Int {
        let zahl: Int = grundzahl(top, sichtbar: sichtbar)
        guard eng else { return zahl }
        // Fest gerechnet, nicht gemessen: Mit dem letzten Preis verschwindet „Alle Preise“, und die Schlusszeile wird niedriger.
        let schluss: CGFloat = 11 + mass.line(.neben) + Self.unten
        // Unter dem Knopf zum Shop bleibt der Abstand, wie er war.
        let gespart: CGFloat = PriceRules.status(top) == .reached ? Self.gespart - 4 : Self.gespart
        return Stufenmass.mitLetzter(zahl, zeilen: zeilenHoehen, frei: schluss + gespart - Self.knapp)
    }

    /// Auf kleinen iPhones zwei weitere Preise, und nur ganze Zeilen; lieber einer weniger als ein gestauchtes Bild.
    /// Bei sehr großer Schrift rollt die Seite ohnehin.
    private func grundzahl(_ top: Watch, sichtbar: CGFloat) -> Int {
        guard Screen.isSmall, !big else { return max(0, watches.count - 1) }
        let frei: CGFloat = sichtbar - bildFest - max(bildMindestens(top), Stufenmass.gut)
        return Stufenmass.zeilenzahl(frei: frei, zeilen: zeilenHoehen, schluss: schlussHoch + Self.unten, hoechstens: 2)
    }

    /// So hoch, dass darunter nur ganze Zeilen zu sehen sind.
    private func neueBildHoehe(_ top: Watch, sichtbar: CGFloat, zeilen: Int) -> CGFloat {
        var darunter: [CGFloat] = Array(zeilenHoehen.prefix(zeilen))
        let ohneSchluss: Bool = zeilen > grundzahl(top, sichtbar: sichtbar)
        darunter.append(ohneSchluss ? Self.knapp : schlussHoch + Self.unten)
        let hoechstens: CGFloat = big ? 240 : 360
        return Stufenmass.bild(sichtbar: sichtbar, fest: bildFest, zeilen: darunter, mindestens: bildMindestens(top), hoechstens: hoechstens)
    }

    private func unterDemBoden(_ top: Watch, trifft: Bool) -> some View {
        let wahl = stufen(top)
        let gezeigt: Int = wahl.stufen.count
        let netz: String? = Pruefstand.stoerung(top) == nil ? StatusText.note(top) : nil
        return VStack(alignment: .leading, spacing: 0) {
            if trifft, !knopfOben { zumShop(top).padding(.top, 6).padding(.bottom, eng ? 8 : 12) }
            neuerAusweg(top)
            BodenZeile(watch: top, plus: core.purchases.hasAccess, erster: istErster, trifft: trifft) { Task { await pruefeAlle() } }
            if let netz { nebensatz(netz) }
            // Die Linie zeigt alle Preise.
            if Preisbild.hier == .balken, gezeigt < wahl.gesamt, let erster = wahl.stufen.first {
                nebensatz(T("stair.some", gezeigt, wahl.gesamt, Preisstand.beschriftung(erster.date, now: now)))
            }
            // Bis hier gehört alles zur ersten Wache, darunter stehen die anderen.
            if watches.count > 1 { GaugeRule().padding(.top, eng ? 8 : 12) }
        }
        .padding(.top, eng ? 6 : 10).padding(.bottom, watches.count > 1 ? (eng ? 0 : 4) : 8)
    }

    private func nebensatz(_ text: String) -> some View {
        Text(text).schrift(.klein).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 2)
    }

    /// Prüft die App diese Wache nicht selbst, kommt der Ausweg vor allem anderen. Steht der Grund schon ganz oben, genügt der Knopf.
    @ViewBuilder private func neuerAusweg(_ w: Watch) -> some View {
        if let stoerung = Pruefstand.stoerung(w) {
            if stoerung == .ausfuehrung || Kopfsatz.nenntGrund(w) {
                BlockButton(title: stoerung.tat, umriss: stoerung != .ausfuehrung) { behebe(w, stoerung) }
                    .padding(.bottom, 10).accessibilityIdentifier("fixWatch")
            } else {
                StoerungsZeile(stoerung: stoerung, name: w.name) { behebe(w, stoerung) }.padding(.bottom, 6)
            }
        }
    }

    private func neueZeilen(_ gezeigt: [Watch]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(gezeigt.enumerated()), id: \.element.uuid) { i, w in
                VStack(alignment: .leading, spacing: 0) {
                    if i > 0 { GaugeRule() }
                    open(w) { Wachzeile(watch: w, now: now).modifier(WacheVorlesen(watch: w)) }
                    if let stoerung = Pruefstand.stoerung(w) {
                        StoerungsZeile(stoerung: stoerung, name: w.name) { behebe(w, stoerung) }.padding(.bottom, big ? 12 : 8)
                    }
                }
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { jeZeile[w.uuid] = $0 }
                .id(w.uuid)
            }
        }
    }

    /// Nach den Zeilen: wie viele Preise bewacht sind und, wenn welche fehlen, der Weg zu allen; bei einer einzigen Wache, wie es weitergeht.
    @ViewBuilder private func neuerSchluss(_ top: Watch, trifft: Bool, alle: (() -> Void)?) -> some View {
        if istErster {
            ErsteSchritte(watch: top).padding(.top, 8)
        } else if watches.count > 1 {
            VStack(alignment: .leading, spacing: 0) {
                GaugeRule()
                FlexRow {
                    Text(Self.bewacht(watches)).schrift(.neben).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    if let alle {
                        FlexGap()
                        Handlung(title: T("list.all"), action: alle).fixedSize().accessibilityIdentifier("allPrices")
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.top, 10)
            }
        } else if trifft || Self.zeigtTipp(top) {
            tipp.padding(.top, 8)
        }
    }

    /// Noch nichts bewacht: eine blasse Linie bis auf das gelbe Band, eine Frage und zwei Wege.
    private var neuerAnfang: some View {
        ViewThatFits(in: .vertical) {
            neuLeer(mindest: 90)
            ScrollView { neuLeer(mindest: 160) }
        }
    }

    private func neuLeer(mindest: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Titel(T("empty.title"))
                Text(T("empty.how")).schrift(.text).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            }
            .padding(.horizontal, 20)
            LeeresBild().frame(minHeight: mindest, idealHeight: mindest, maxHeight: .infinity).padding(.top, 20)
            Preisboden(ziel: T("empty.yours"))
            VStack(spacing: 4) {
                BlockButton(title: T("empty.link")) { open(byPhoto: false) }.accessibilityIdentifier("emptyLink")
                TextKnopf(title: T("empty.photo"), symbol: "camera") { open(byPhoto: true) }
            }
            .padding(.horizontal, 20).padding(.top, 20)
        }
        .padding(.top, rand.titel).padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    // MARK: Leer

    /// Leerer Anfang: die noch ungezeichnete Treppe, eine Frage und zwei Wege. Der Link steht vorn, denn nur er wird geprüft.
    private var emptyStart: some View {
        ViewThatFits(in: .vertical) {
            leer(mindest: 90)
            ScrollView { leer(mindest: 160) }
        }
    }

    private func leer(mindest: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Titel(T("empty.title"))
            Text(T("empty.how")).schrift(.text).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
            EmptyStairs().frame(minHeight: mindest, idealHeight: mindest, maxHeight: .infinity).padding(.horizontal, -20).padding(.vertical, 24)
            BlockButton(title: T("empty.link")) { open(byPhoto: false) }.accessibilityIdentifier("emptyLink")
            TextKnopf(title: T("empty.photo"), symbol: "camera") { open(byPhoto: true) }.padding(.top, 4)
        }
        .padding(.top, rand.titel).padding(.horizontal, 20).padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private func open(byPhoto: Bool) {
        nav.addByPhoto = byPhoto
        nav.showAdd = true
    }

    private func delete(_ w: Watch) {
        nav.rueck = Entfernen.loesche(w, aus: context)
        Task { await WatchService.replanDeadlines(context) }
    }
}

extension Watch {
    var name: String { title.isEmpty ? displayShop : title }

    /// Der Preis, der mit dem Wunschpreis verglichen wird, also mit Versand.
    var priceText: String { currentTotal.map { $0.money(currency) } ?? "–" }

    /// Was statt des großen Preises dasteht, solange es keinen gibt: die offene Frage oder dass er noch fehlt.
    var ohnePreis: String? {
        guard current == nil else { return nil }
        return T(Pruefstand.offeneWahl(self) == nil ? "price.none" : "variant.question")
    }

    /// „inkl. 4,90 € Versand“, nur wenn der Versand in der Zahl steckt.
    var shippingText: String? {
        guard let ship = shipping, ship > 0, current != nil else { return nil }
        return T("price.withShipping", ship.money(currency))
    }

    /// „93,90 € · 18. Nov.“: womit die Treppe beginnt.
    var anfangText: String? { steps.first.map { $0.price.money(currency) + " · " + $0.date.tag } }

    /// „Ihr Preis 75 €“ an der gelben Linie.
    var zielText: String? { targetPrice.map { T("empty.yours") + " " + $0.money(currency) } }

    /// Preis samt Versand zum Vorlesen.
    var spokenPrice: String { [ohnePreis ?? priceText, shippingText].compactMap { $0 }.joined(separator: " ") }

    /// „5 € unter Ihrem Wunschpreis“, wenn es noch günstiger ist als gewünscht.
    var unterWunsch: String? {
        guard let targetPrice, let total = currentTotal, targetPrice - total > 0.004 else { return nil }
        return T("list.next.below", (targetPrice - total).money(currency))
    }

    /// „18,90 € weniger als am 18. Nov.“: heute gegen die erste Messung, beide mit Versand.
    var wenigerAlsAmAnfang: String? {
        guard let anfang = steps.first, let total = currentTotal, anfang.price - total > 0.004 else { return nil }
        return T("hit.less", (anfang.price - total).money(currency), anfang.date.tag)
    }
}

/// Eine Wache als ein Satz für VoiceOver.
private struct WacheVorlesen: ViewModifier {
    let watch: Watch

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([watch.name, watch.spokenPrice, StatusText.spoken(watch), watch.unterWunsch,
                                 PriceRules.status(watch) == .reached ? watch.wenigerAlsAmAnfang : nil, StatusText.note(watch)]
                .compactMap { $0 }.joined(separator: ", "))
    }
}

/// Eine Wache in zwei Reihen: Name und Preis, darunter Treppe und was bis zum Ziel fehlt.
struct WatchRow: View {
    let watch: Watch
    let now: Date
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if big {
                PfeilName(watch.name)
                price
                stairs.padding(.top, 8)
                status
            } else {
                HStack(alignment: .top, spacing: 12) {
                    PfeilName(watch.name)
                    price
                }
                HStack(alignment: .top, spacing: 12) {
                    stairs
                    Spacer(minLength: 0)
                    status.padding(.top, StatusText.meldung(watch) == nil ? 4 : 0)
                }
                .padding(.top, 8)
            }
        }
        .padding(.vertical, 11)
        .frame(minHeight: 84, alignment: .top)
        .modifier(WacheVorlesen(watch: watch))
    }

    private var price: some View {
        Text(watch.priceText).schrift(.text, .semibold).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
    }

    /// Gepunktet wie im leeren Anfang: Diese Preise liest die App nicht selbst nach.
    private var ungeprueft: Bool { Pruefstand.stoerung(watch) != nil }

    @ViewBuilder private var stairs: some View {
        if watch.current == nil {
            Color.clear.frame(width: 120, height: 1)
        } else if let target = watch.targetPrice, target > 0 {
            ScaleStairs(steps: watch.steps, target: target, now: now, punkte: ungeprueft)
        } else {
            StairLine(steps: watch.steps, target: nil, now: now, big: false, punkte: ungeprueft).frame(width: 120, height: ScaleStairs.height)
        }
    }

    private var status: some View {
        VStack(alignment: big ? .leading : .trailing, spacing: 2) {
            StatusText(watch: watch, row: true)
            ShippingNote(watch: watch)
        }
        .multilineTextAlignment(big ? .leading : .trailing)
    }
}

/// Die eine Aussage zu einer Wache: was bis zum Ziel fehlt, erreicht oder was nicht stimmt. Prüft die App nicht selbst, sagt das die Zeile darunter.
struct StatusText: View {
    let watch: Watch
    /// In den Zeilen der Liste.
    var row = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let schmal = row && !typeSize.isAccessibilitySize
        VStack(alignment: schmal ? .trailing : .leading, spacing: 2) {
            if let meldung = Self.meldung(watch) {
                zeile(meldung, Palette.up, schmal: schmal)
            } else if watch.current != nil {
                GapLine(current: watch.currentTotal, target: watch.targetPrice, currency: watch.currency, small: row)
            }
            if Pruefstand.stoerung(watch) == nil, let note = Self.note(watch) { zeile(note, Palette.muted, schmal: schmal) }
        }
    }

    private func zeile(_ text: String, _ color: Color, schmal: Bool) -> some View {
        Text(text).schrift(row ? .neben : .text, row ? .regular : .semibold).foregroundStyle(color)
            .frame(maxWidth: schmal ? 180 : nil, alignment: .trailing)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Was sichtbar statt des Abstands steht: alles außer dem, was schon die Zeile mit dem Ausweg sagt.
    static func meldung(_ watch: Watch) -> String? {
        if case .hint = PriceRules.status(watch), Pruefstand.stoerung(watch) != nil { return nil }
        return problem(watch)
    }

    /// Nicht lieferbar, Fehler oder andere Währung zählen mehr als der Abstand. Vorgelesen wird der ganze Satz.
    static func problem(_ watch: Watch) -> String? {
        switch PriceRules.status(watch) {
        case .soldOut: return T("status.soldOut")
        case .hint(let code): return PriceRules.errorText(code)
        case .currency(let code): return T("status.currency", code)
        case .reached, .left, .none: return nil
        }
    }

    /// Unter dem Abstand: Der Preis ist bekannt, aber nicht frisch geprüft. Vorgelesen immer; sichtbar sagt es sonst die Zeile mit dem Ausweg.
    static func note(_ watch: Watch) -> String? {
        guard problem(watch) == nil else { return nil }
        if !Pruefstand.hatLink(watch) { return T("check.noLink") }
        return watch.befund.isEmpty ? nil : PriceRules.errorText(watch.befund)
    }

    static func spoken(_ watch: Watch) -> String? {
        if let problem = problem(watch) { return problem }
        switch PriceRules.status(watch) {
        case .reached: return T("status.reached")
        case .left(let gap): return watch.targetPrice.map { GapLine.sentence(gap: gap, target: $0, currency: watch.currency) }
        default: return watch.current != nil && watch.targetPrice == nil ? T("target.none") : nil
        }
    }
}

/// „inkl. 4,90 € Versand“.
struct ShippingNote: View {
    let watch: Watch
    var stil: Stil = .neben

    var body: some View {
        if let text = watch.shippingText {
            Text(text).schrift(stil).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Unter dem Preis eines Treffers: Den Laden nennt schon der Knopf; ohne Link steht er hier vor dem Versand. Darunter, wenn das Netz fehlte.
struct TrefferOrt: View {
    let watch: Watch
    @Environment(\.dynamicTypeSize) private var typeSize

    static func teile(_ watch: Watch) -> [String] {
        [watch.shopURL == nil && !watch.shopName.isEmpty ? T("hit.at", watch.shopName) : nil, watch.shippingText].compactMap { $0 }
    }

    var body: some View {
        let teile = Self.teile(watch), big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 2) {
            if big {
                ForEach(teile, id: \.self) { Text($0).schrift(.text).fixedSize(horizontal: false, vertical: true) }
            } else if !teile.isEmpty {
                Text(teile.joined(separator: " · ")).schrift(.neben).fixedSize(horizontal: false, vertical: true)
            }
            if Pruefstand.stoerung(watch) == nil, let note = StatusText.note(watch) {
                Text(note).schrift(.neben).fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(Palette.muted)
    }
}
