import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: große Spanne, was es ist, das Stück auf seinem Brett im Vergleich mit den anderen Zuständen, darunter wenige
/// Zeilen. Am Stand steht statt der Spanne das Urteil zum verlangten Preis. Alles Weitere liegt in der ganzen Einschätzung (Menü).
struct FindResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Alle Fotos der Einschätzung; das erste ist das Hauptfoto.
    let images: [UIImage]
    let analysis: AntiqueAnalysis
    let isDemo: Bool
    /// Preis am Flohmarkt-Stand (0 = normale Einschätzung).
    let askingPrice: Double
    /// Kurzer Weg „Marke zeigen“: Marke zuerst, alles als Ähnlichkeit.
    let markLookup: Bool
    let onRetake: () -> Void
    /// Schließen; optional mit dem Menüpunkt, der danach gezeigt werden soll.
    let onDone: (String?) -> Void

    @State private var gemerkt: UUID?
    @State private var nichtGesichert = false
    @State private var showDetail = false
    /// Dasselbe Stück liegt wahrscheinlich schon in der Sammlung.
    @State private var bekannt: Bekannt?
    @State private var showBekannt = false
    @State private var showBuyPrice = false
    @State private var paidText = ""
    @State private var showRefine = false
    @State private var showAsk = false
    @State private var showCatalog = false
    @State private var page: WebPage?
    @State private var limitMessage: String?
    @State private var freigabe = ""
    /// Gewählter Zustand; Start ist der vom Foto.
    @State private var stage: String
    /// Untere Kante des freien Platzes über den Knöpfen (Bildschirm-Koordinaten); 0 = noch nicht gemessen.
    @State private var unten: CGFloat = 0
    @Environment(\.accessibilityVoiceOverEnabled) private var liestVor
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    init(images: [UIImage], analysis: AntiqueAnalysis, isDemo: Bool, askingPrice: Double, markLookup: Bool = false,
         onRetake: @escaping () -> Void, onDone: @escaping (String?) -> Void) {
        self.images = images
        self.analysis = analysis
        self.isDemo = isDemo
        self.askingPrice = askingPrice
        self.markLookup = markLookup
        self.onRetake = onRetake
        self.onDone = onDone
        // Nur für automatische Bildschirmfotos: `-shotCondition damaged` wählt einen anderen Zustand.
        let shot = UserDefaults.standard.string(forKey: "shotCondition") ?? ""
        _stage = State(initialValue: Valuation.stages.contains(shot) ? shot : Valuation.conditionStage(analysis.condition))
    }

    private var image: UIImage { images[0] }
    /// Das hier gesicherte Stück; `nil`, wenn es inzwischen auf seiner Seite gelöscht wurde (es zu lesen beendete die App).
    private var savedFind: Find? { Find.mit(gemerkt, in: context) }
    /// Was vor einem Verkauf mit einer Behörde zu klären ist; dann gibt es keinen Verkaufsrat.
    private var klaerung: [Klaerung] { Klaerung.offen(gefunden, savedFind?.klaerungRaw ?? freigabe) }
    private var gefunden: [Klaerung.Befund] { savedFind.map { Klaerung.gefunden($0) } ?? Klaerung.gefunden(analysis) }
    /// Aufheben geht schon vor dem Sichern; beim Sichern wandert die Antwort mit.
    private var aufheben: Binding<String> {
        Binding(get: { savedFind?.klaerungRaw ?? freigabe }, set: { neu in
            freigabe = neu
            if let savedFind {
                savedFind.klaerungRaw = neu
                context.sichernOderMelden()
            }
        })
    }
    private var eigenerWert: Double { savedFind?.checkedValue ?? 0 }
    private var isFlea: Bool { askingPrice > 0 }
    private var undetermined: Bool { Valuation.isUndetermined(analysis) }
    /// Neue Gestaltung: Das Brett ist der Preis (`brettSeite`). Am Stand und ohne Bestimmung gibt es keinen geschätzten Preis als
    /// Hauptsache; dort bleiben die eigenen Seiten (`fleaBlock`, `OffenerKopf`).
    private var istNeu: Bool { LookVariant.shown(lookRaw) == .bold && !isFlea && !undetermined }
    /// Neue Gestaltung ohne Bestimmung: sagt, welches Foto fehlt, und dass beide zusammengehören. Bei „Marke“ bleibt die bisherige Seite.
    private var offenNeu: Bool {
        LookVariant.shown(lookRaw) == .bold && undetermined && !isFlea && !markLookup && !analysis.isMarkOnly
    }
    private var priceCall: Valuation.PriceCall {
        savedFind.flatMap { Valuation.priceCall(for: $0) } ?? Valuation.priceCall(for: analysis, price: askingPrice, klaerung: klaerung)
    }

    var body: some View {
        NavigationStack {
            Group {
                if !analysis.isShowable { notRecognised } else if istNeu { brettSeite } else { content }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                Kopfzeile(onClose: { onDone(savedFind == nil ? nil : (isFlea ? "flea" : "collection")) }) {
                    if analysis.isShowable { menu }
                }
            }
            .background(Inv.paper.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showRefine) {
                if let savedFind {
                    RefineSheet(find: savedFind) {
                        if context.sichernOderMelden(behalten: true) { showDetail = true }
                    }
                }
            }
            .sheet(isPresented: $showAsk, onDismiss: { context.sichernOderMelden(behalten: true) }) {
                if let savedFind { AskSheet(find: savedFind) }
            }
            .sheet(isPresented: $showCatalog) {
                NavigationStack {
                    CatalogSheet(analysis: analysis, klaerung: klaerung)
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showCatalog = false } } }
                }
            }
            .sheet(item: $page) { SafariSheet(url: $0.url).ignoresSafeArea() }
            .navigationDestination(isPresented: $showDetail) {
                if let savedFind { FindDetailView(find: savedFind) }
            }
            .navigationDestination(isPresented: $showBekannt) {
                if let find = bekanntesStueck { FindDetailView(find: find) }
            }
            .task { await sucheBekanntes() }
            // Dort gelöscht: Dann gibt es nichts mehr zu zeigen.
            .onChange(of: showBekannt) { _, offen in if !offen, bekanntesStueck == nil { bekannt = nil } }
            .alert(T("flea.bought.title"), isPresented: $showBuyPrice) {
                TextField(T("flea.bought.field"), text: $paidText).keyboardType(.decimalPad)
                Button(T("flea.bought.save")) { saveFlea(bought: true) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("flea.bought.message"))
            }
            .alert(T("save.failed.title"), isPresented: $nichtGesichert) {
                Button(T("common.ok")) {}
            } message: {
                Text(T("save.failed.text"))
            }
            .alert(T("fair.title"), isPresented: Binding(get: { limitMessage != nil }, set: { if !$0 { limitMessage = nil } })) {
                Button(T("fair.ok"), role: .cancel) {}
            } message: {
                Text(limitMessage ?? "")
            }
        }
    }

    private var menu: some View {
        Menu {
            Button(T("detail.catalog")) { showCatalog = true }
            Button(T("result.ask")) { if keep() { showAsk = true } }
            Button(T("refine.card.title")) { if keep() { showRefine = true } }
            if klaerung.isEmpty, let url = SoldItems.url(for: analysis) {
                Button(T("sold.button")) { page = WebPage(url: url) }
            }
        } label: {
            Kopfkreis(symbol: "ellipsis")
        }
        .accessibilityLabel(T("detail.more"))
    }

    /// Neues Foto; mit Abo gilt auch hier die faire Grenze.
    private func retake() {
        if let message = FairUse.blockedMessage(core) { limitMessage = message } else { onRetake() }
    }

    private var gross: Bool { typeSize.isAccessibilitySize }

    private var notRecognised: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                StueckAufBrett(foto: StueckFoto(image: image), hoehe: 260)
                Text(T("result.none.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                    .accessibilityAddTraits(.isHeader).padding(.top, 8)
                Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                Text(T("result.none.free")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                if gross { Button(T("result.none.retake"), action: retake).buttonStyle(.haupt).padding(.top, 12) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !gross { KnopfLeiste(linie: false) { Button(T("result.none.retake"), action: retake).buttonStyle(.haupt) } }
        }
    }

    private var content: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isFlea { fleaBlock } else if offenNeu {
                        OffenerKopf(foto: StueckFoto(image: image), stueck: analysis.object.title, offen: OffenesErgebnis(analysis))
                    } else if undetermined { openBlock } else {
                        Wertblock(analysis: analysis, foto: StueckFoto(image: image),
                                  titel: analysis.object.title, stage: $stage, waechst: true, zeigtSchaeden: false,
                                  empfehlung: Valuation.headline(for: analysis, klaerung: klaerung)) {
                            if gross { actions.padding(.vertical, 12) }
                        }
                    }
                    if gross, isFlea || undetermined { VStack(spacing: 12) { actions }.padding(.top, 24) }
                    if !gefunden.isEmpty, !(isFlea && !klaerung.isEmpty) {
                        KlaerungBlock(gefunden: gefunden, freigabe: aufheben, startsOpen: gross).padding(.top, 12).id("klaerung")
                    }
                    if let bekannt {
                        bekanntZeile(bekannt)
                    }
                    Group {
                        if offenNeu {
                            // Welches Foto fehlt, steht schon oben: Die Zeile zum Nachbau sagte es noch einmal.
                            warumZeile.nurGanz(bis: gross || liestVor ? 0 : unten)
                        } else { rows }
                    }
                        .padding(.top, klaerung.isEmpty ? 12 : 0).id("rows")
                    if let metall = Valuation.metalHint(analysis) { StatusPunkt(text: metall, color: Inv.stamp).padding(.top, 16) }
                    if isDemo {
                        Text(CoreText.current("demo.pill")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                            .padding(.top, 16)
                    }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.bottom, 24)
            }
            .onAppear { rolleFuersFoto(proxy) }
        }
        .background {
            GeometryReader { geo in
                Color.clear.onChange(of: geo.frame(in: .global).maxY, initial: true) { _, neu in unten = neu }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { if !gross { KnopfLeiste(linie: false) { actions } } }
    }

    /// Nur für automatische Bildschirmfotos: `-shotScroll rows` zeigt den unteren Teil des Ergebnisses, `klaerung` den Hinweis.
    private func rolleFuersFoto(_ proxy: ScrollViewProxy) {
        guard let ziel = UserDefaults.standard.string(forKey: "shotScroll"), ["rows", "klaerung"].contains(ziel) else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { proxy.scrollTo(ziel, anchor: .top) }
    }

    // MARK: Neue Gestaltung: Das Brett ist der Preis

    /// Im ersten Bild Spanne, Stück auf dem Brett, Schalter für den Zustand und Nachbau; der KI-Hinweis steht fest über dem Knopf.
    /// Ist vor dem Verkauf etwas mit einer Behörde zu klären, fehlen Spanne, Skala und Schalter: Der Kopf bleibt an seiner Stelle und sagt
    /// „Preis offen“, darunter der Hinweis mit beiden Antworten, dann das Stück. Nach der Antwort erscheint der Preis.
    /// Fehlendes Foto, Verkaufen und Gründe beginnen genau darunter. In größter Schrift ist die Reihenfolge dieselbe, das Stück kleiner.
    private var brettSeite: some View {
        GeometryReader { geo in
            let kante: CGFloat = gross || liestVor ? 0 : geo.frame(in: .global).maxY
            ScrollViewReader { proxy in
                ScrollView {
                    Brettaufteilung(ausschnitt: geo.size.height, unten: gross || erstKlaeren ? Brettaufteilung.mindestensGross : Brettaufteilung.mindestens) {
                        VStack(alignment: .leading, spacing: 0) {
                            behoerdenHinweis(offen: false)
                            ersteZeilen(muster: true, kante: 0)
                        }
                        .hidden().accessibilityHidden(true)
                        Brettkopf(analysis: analysis, stage: stage, erstKlaeren: erstKlaeren)
                        VStack(alignment: .leading, spacing: 0) { behoerdenHinweis(offen: gross) }.id("klaerung")
                        Brettbuehne(foto: StueckFoto(image: image), analysis: analysis, stage: stage, erstKlaeren: erstKlaeren).padding(.top, 8)
                        VStack(alignment: .leading, spacing: 0) {
                            ersteZeilen(muster: false, kante: kante)
                            weitereZeilen(kante: kante)
                        }
                    }
                    .padding(.horizontal, Inv.edge)
                    .padding(.bottom, 24)
                }
                .scrollIndicatorsFlash(onAppear: true)
                .onAppear { rolleFuersFoto(proxy) }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            KnopfLeiste(linie: false, auslauf: 10) {
                kiHinweis
                actions
            }
        }
    }

    private var erstKlaeren: Bool { !klaerung.isEmpty }

    /// Der Hinweis zur Behörde wird nie ausgeblendet. Aufgehoben steht dort nur noch klein, dass er aufgehoben ist.
    @ViewBuilder
    private func behoerdenHinweis(offen: Bool) -> some View {
        if !gefunden.isEmpty {
            KlaerungBlock(gefunden: gefunden, freigabe: aufheben, startsOpen: offen, gegliedert: true).padding(.top, 10)
        }
    }

    private var kiHinweis: some View {
        let satz: String = T("result.hint.short") + "."
        return Text(isDemo ? T("sample.word") + ". " + satz : satz)
            .font(InvFont.begrenzt(15, bis: 20, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Den Schalter gibt es nur, wenn die Auswertung für jeden Zustand eine Spanne nennt.
    private var skalaUndSchalter: some View {
        let stufen: [Brettstufe] = Valuation.stufen(analysis)
        let eigene: String = Valuation.conditionStage(analysis.condition)
        // Preis und Zustand sind zwei Gruppen: dazwischen mehr Luft als in ihnen.
        return VStack(spacing: 6) {
            Brettskala(analysis: analysis, stage: stage)
            if analysis.valueConfidence != nil { Blaulegende(sicherheit: Certainty(analysis.valueConfidence)) }
            if stufen.count > 1 {
                Zustandstitel(wieFoto: stage == eigene).padding(.top, Bildschirm.hoehe < 750 ? 6 : 12)
                Zustandsschalter(stufen: stufen, eigene: eigene, auswahl: $stage)
            }
        }
        .padding(.top, Brettskala.luft)
    }

    /// Was im ersten Bild unter dem Brett steht. `muster` = dieselben Zeilen zugeklappt und unsichtbar, nur zum Messen.
    private func ersteZeilen(muster: Bool, kante: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if !erstKlaeren { skalaUndSchalter }
            if let bekannt { bekanntZeile(bekannt).nurGanz(bis: kante) }
            Group {
                if muster, gross || (erstKlaeren && Bildschirm.hoehe < 750) {
                    // In größter Schrift und mit dem Hinweis auf dem kleinsten iPhone beginnt der Nachbau unter dem ersten Bild; der Platz
                    // gehört dem Stück.
                    EmptyView()
                } else if muster {
                    InvAbschnitt(title: T("flea.repro.\(risk)"), dot: riskColor) { EmptyView() }
                } else {
                    nachbauZeile.nurGanz(bis: kante)
                }
            }
            .padding(.top, 8)
            // Platz für den weichen Auslauf über dem Knopf; aufgeklappt oder weitergerollt ist er nur etwas Luft.
            Color.clear.frame(height: 10)
        }
    }

    /// Fehlendes Foto, Verkaufen (darin die verkauften Stücke), Gründe mit der ganzen Einschätzung und Hinweise zum Metall.
    private func weitereZeilen(kante: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            empfehlungZeile.nurGanz(bis: kante, kopf: .infinity).id("rows")
            verkaufZeile.nurGanz(bis: kante)
            warumZeile.nurGanz(bis: kante)
            if let metall = Valuation.metalHint(analysis) { StatusPunkt(text: metall, color: Inv.stamp).padding(.top, 16) }
        }
    }

    private func bekanntZeile(_ stueck: Bekannt) -> some View {
        Button { showBekannt = true } label: { InvZeile(title: T("known.row", stueck.titel), detail: istNeu && erstKlaeren ? "" : stueck.wert) }
            .buttonStyle(.plain).padding(.top, 12)
    }

    /// Nicht sicher bestimmt: keine Zahl und kein Brett, erst ein weiteres Foto. Bei „Marke“ steht hier die erkannte Marke.
    private var openBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            StueckAufBrett(foto: StueckFoto(image: image), hoehe: 240).padding(.bottom, 8)
            if let mark = analysis.marks.first, analysis.isMarkOnly || markLookup {
                Text(mark.name).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink).accessibilityAddTraits(.isHeader)
                Text(mark.meaning).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                StatusPunkt(text: T("mark.result.note"), color: Inv.offen)
                Text(T("mark.novalue")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            } else {
                Text(T("result.undetermined")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink).accessibilityAddTraits(.isHeader)
                Text(analysis.object.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                Text(T("result.undetermined.d")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Preis am Stand

    /// Was jetzt am Stand zu prüfen ist; bei zu hohem Preis nichts mehr.
    private var pruefung: CheckItem? { priceCall == .leave ? nil : analysis.checklist.first { $0.status != "found" } }

    private var fleaBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            FleaVerdict(analysis: analysis, asking: askingPrice, call: priceCall, checkedValue: eigenerWert, klaeren: !klaerung.isEmpty).padding(.top, 6)
            Group {
                if undetermined {
                    StueckAufBrett(foto: StueckFoto(image: image), hoehe: 200)
                } else {
                    Standvergleich(foto: StueckFoto(image: image), wert: analysis.value, verlangt: askingPrice, unklar: Valuation.isValueUnclear(analysis))
                }
            }
            .padding(.top, 20)
            // Ist etwas mit einer Behörde zu klären, ist das der eine Hinweis; sonst die Prüfung am Stück.
            if klaerung.isEmpty { fleaRat } else {
                KlaerungBlock(gefunden: gefunden, freigabe: aufheben, startsOpen: gross).padding(.top, 16).id("klaerung")
            }
        }
    }

    /// Höchstens drei Zeilen: was zu prüfen ist, was dann gilt, und klein, was Gebot und Foto bedeuten.
    private var fleaRat: some View {
        VStack(alignment: .leading, spacing: 3) {
            if let pruefung {
                Text(pruefung.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
            }
            let text = Valuation.fleaSatz(for: analysis, asking: askingPrice, call: priceCall, checkedValue: eigenerWert, pruefung: pruefung)
            if !text.satz.isEmpty {
                Text(text.satz).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            }
            if !text.klein.isEmpty {
                Text(text.klein).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 16)
    }

    private var risk: String { ["low", "medium", "high"].contains(analysis.reproductionRisk) ? analysis.reproductionRisk : "medium" }
    private var riskColor: Color { risk == "low" ? Inv.good : risk == "high" ? Inv.bad : Inv.warn }

    // MARK: Zeilen

    /// Am Stand sagt schon „Nur, wenn es echt ist“ mit der Prüfung darunter, worum es geht; dort steht der Nachbau nicht noch einmal.
    private var zeigtNachbau: Bool { !isFlea || (pruefung == nil && priceCall != .leave) }
    private var verkauf: Bool { !undetermined && klaerung.isEmpty }

    /// Zuerst Nachbau und Verkaufsweg, die beiden Zeilen des ersten Bilds. Eine Zeile, die über den Knöpfen nicht ganz zu sehen ist, fehlt
    /// dort ganz, bis man schiebt.
    private var rows: some View {
        let kante = gross || liestVor ? 0 : unten
        return VStack(spacing: 0) {
            if klaerung.isEmpty { Rectangle().fill(Inv.line).frame(height: 1) }
            if zeigtNachbau { nachbauZeile.nurGanz(bis: kante) }
            if verkauf {
                InvAbschnitt(title: T("short.sell")) {
                    VerkaufHinweis()
                    line(Valuation.sellText(analysis, klaerung: klaerung))
                }
                .nurGanz(bis: kante)
            }
            if verkauf, let url = SoldItems.url(for: analysis) {
                // Der Satz gehört zum Verweis: beide sind zusammen zu sehen oder zusammen nicht.
                VStack(spacing: 0) {
                    Button { page = WebPage(url: url) } label: { InvZeile(title: T("sold.button")) }.buttonStyle(.plain)
                    SuchHinweis(analysis: analysis).padding(.top, 8)
                    VerkaufHinweis().padding(.top, 10)
                    Rectangle().fill(Inv.line).frame(height: 1)
                }
                .nurGanz(bis: kante, kopf: .infinity)
            }
            warumZeile.nurGanz(bis: kante)
        }
    }

    private var nachbauZeile: some View {
        InvAbschnitt(title: T("flea.repro.\(risk)"), dot: riskColor) {
            CatalogHeading(T("short.missing"))
            line(Valuation.missingText(analysis))
            InvLink(title: T("refine.card.title")) { if keep() { showRefine = true } }
            InvLink(title: T("result.none.retake"), action: retake)
            line(T("flea.task.hint"), secondary: true)
        }
    }

    private var warumZeile: some View {
        InvAbschnitt(title: T("short.why"), startsOpen: ScreenshotSupport.opensRows) {
            line(Valuation.whyText(analysis))
            // Neue Gestaltung: die Grundlage der Spanne im Wortlaut der Auswertung; ohne Preis auch keine Grundlage.
            if istNeu, !erstKlaeren, let grundlage = analysis.valueBasis, !grundlage.isEmpty { line(T("certainty.value") + ": " + grundlage) }
            if !analysis.schaeden.isEmpty { StatusPunkt(text: T("vitrine.spot", analysis.schaeden), color: Inv.warn) }
            if let extra = facts { line(extra, secondary: true) }
            InvLink(title: T("detail.catalog")) { showCatalog = true }
        }
    }

    // MARK: Zeilen der neuen Gestaltung

    /// Fehlt ein Foto, führt die Zeile zur Kamera. Sonst steht die Empfehlung ohne Pfeil da; den Verkaufsweg nennt schon „So verkaufen“.
    @ViewBuilder
    private var empfehlungZeile: some View {
        if let empfehlung = Valuation.headline(for: analysis, klaerung: klaerung) {
            switch empfehlung {
            case .takePhoto:
                Button(action: retake) { Fotozeile(wunsch: Valuation.fotowunsch(for: analysis)) }.buttonStyle(.plain)
            case .sell:
                EmptyView()
            default:
                InvZeile(title: empfehlung.title, showsChevron: false).accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder
    private var verkaufZeile: some View {
        if verkauf {
            InvAbschnitt(title: T("short.sell")) {
                VerkaufHinweis()
                line(Valuation.sellText(analysis, klaerung: klaerung))
                if let url = SoldItems.url(for: analysis) {
                    InvLink(title: T("sold.button")) { page = WebPage(url: url) }
                    SuchHinweis(analysis: analysis)
                }
            }
        }
    }

    /// Zeit und Seltenheit in einer Zeile, soweit bekannt.
    private var facts: String? {
        let parts = [analysis.period.label, analysis.rarityTitle ?? ""].filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private func line(_ text: String, secondary: Bool = false) -> some View {
        Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(secondary ? Inv.blue : Inv.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Knöpfe

    @ViewBuilder
    private var actions: some View {
        if isFlea {
            if pruefung != nil {
                Button(action: retake) { Label(T("flea.retake"), systemImage: "camera") }.buttonStyle(.haupt)
            }
            KnopfPaar {
                Button(T("flea.skip.short")) { saveFlea(bought: false) }.buttonStyle(.leise)
                Button(T("flea.bought")) {
                    paidText = Money.plain(askingPrice)
                    showBuyPrice = true
                }
                .buttonStyle(.leise)
            }
        } else if undetermined {
            if offenNeu {
                Button(action: retake) { Label(T("open.button"), systemImage: "camera") }.buttonStyle(.haupt)
            } else {
                Button(T("result.undetermined.retake"), action: retake).buttonStyle(.haupt)
            }
            Button(savedFind == nil ? T("result.save") : T("result.open")) { saveToCollection() }.buttonStyle(.leise)
        } else {
            // Neue Gestaltung, solange etwas zu klären ist: Sichern geht, führt aber nicht.
            Button(savedFind == nil ? T("result.save") : T("result.open")) { saveToCollection() }
                .buttonStyle(InvKnopf(art: istNeu && erstKlaeren ? .leise : .haupt))
        }
    }

    private func insertFind() -> Find {
        if let savedFind { return savedFind }
        // Volle Größe wie beim Verschicken: Das Foto wird groß gezeigt und für Fragen und neue Einschätzungen gebraucht.
        let find = Find(analysis: analysis, photo: ImagePrep.uploadJPEG(image) ?? ImagePrep.thumbnailJPEG(image), askingPrice: askingPrice)
        find.morePhotos = images.dropFirst().compactMap { ImagePrep.uploadJPEG($0) }
        find.beispiel = isDemo
        find.klaerungRaw = freigabe
        context.insert(find)
        gemerkt = find.id
        return find
    }

    /// Speichern, bevor eine Frage oder eigene Angaben dazukommen.
    private func keep() -> Bool {
        _ = insertFind()
        return evaluate()
    }

    private var bekanntesStueck: Find? {
        guard let id = bekannt?.id else { return nil }
        return try? context.fetch(FetchDescriptor<Find>(predicate: #Predicate<Find> { $0.id == id })).first
    }

    /// Vergleicht das neue Foto auf dem iPhone mit den eigenen Stücken. Eine Nahaufnahme der Marke zeigt das Stück nicht, ein Beispiel keins von hier.
    private func sucheBekanntes() async {
        guard analysis.isShowable, !isDemo, !markLookup, savedFind == nil, bekannt == nil, let foto = ImagePrep.uploadJPEG(image) else { return }
        let finds = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        let kandidaten = Bekannt.kandidaten(finds, fuer: analysis)
        guard !kandidaten.isEmpty else { return }
        let id = await Task.detached(priority: .userInitiated) { Bekannt.suche(foto, in: kandidaten) }.value
        guard let find = finds.first(where: { $0.id == id }), !find.isDeleted, find.modelContext != nil else { return }
        bekannt = Bekannt(id: find.id, titel: find.title, wert: Stueckwert.von(find).text)
    }

    /// Sichert; geht es nicht, sagt die Seite es und der Knopf bleibt „sichern“.
    private func evaluate() -> Bool {
        guard context.sichern() else {
            nichtGesichert = true
            return false
        }
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
        return true
    }

    /// Speichert das Stück in der Sammlung und öffnet es dort.
    private func saveToCollection() {
        Haptics.tap()
        if keep() { showDetail = true }
    }

    /// Flohmarkt: gekauft (kommt in die Sammlung) oder nur gemerkt.
    private func saveFlea(bought: Bool) {
        let find = insertFind()
        if bought {
            // Leeres Feld heißt: zum verlangten Preis gekauft.
            find.paidPrice = paidText.trimmingCharacters(in: .whitespaces).isEmpty ? askingPrice : SoldItems.parse(paidText)
            find.inCollection = true
            Haptics.success()
        } else {
            find.inCollection = false
        }
        if evaluate() { onDone("flea") }
    }
}

/// „Marke fotografieren“ als Zeile zum Antippen, darunter grau, wo man sie findet; mit Pfeil wie die anderen Zeilen.
struct Fotozeile: View {
    let wunsch: Valuation.Fotowunsch

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "camera").font(.system(size: 18, weight: .medium)).foregroundStyle(Inv.ink).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(wunsch.titel).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                if !wunsch.ort.isEmpty {
                    Text(wunsch.ort).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                        .lineLimit(2)
                        .accessibilityLabel(wunsch.ganzerOrt)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue).accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}

/// Wert eines Fundstücks: große Spanne, Name, Zeit und Herkunft der Zahl, darunter der Vergleich der Zustände. Gleich im Ergebnis und im Stück.
struct Wertblock<Knopf: View>: View {
    let analysis: AntiqueAnalysis
    let foto: StueckFoto
    let titel: String
    /// Gewählter Zustand: `damaged`, `used` oder `very_good`.
    @Binding var stage: String
    var waechst = false
    /// Im Ergebnis stehen die Schäden unter „Woran erkannt“, damit die wichtigen Zeilen ins erste Bild passen.
    var zeigtSchaeden = true
    /// Die eine Empfehlung unter Name und Datierung (nur im Ergebnis); die Gründe stehen aufklappbar darunter.
    var empfehlung: Valuation.Recommendation? = nil
    /// Steht gleich unter Name und Datierung, damit der Hauptknopf bei größter Schrift im ersten Bild ist.
    @ViewBuilder let knopf: () -> Knopf

    private var eigene: String { Valuation.conditionStage(analysis.condition) }
    private var unklar: Bool { Valuation.isValueUnclear(analysis) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            WertZahl(estimate: Valuation.range(for: analysis, stage: stage), size: 60, color: unklar ? Inv.blue : Inv.ink)
            VStack(alignment: .leading, spacing: 2) {
                Text(titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).accessibilityAddTraits(.isHeader)
                if unklar { StatusPunkt(text: T("row.unclear"), color: Inv.offen) }
                Text(zeile).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                if let empfehlung {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Image(systemName: empfehlung.symbol).accessibilityHidden(true)
                        Text(empfehlung.title)
                    }
                    .font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold))
                    .foregroundStyle(Inv.ink)
                    .padding(.vertical, 4)
                    .accessibilityElement(children: .combine)
                }
                knopf()
                Text(T("result.hint.short")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
            Brettvergleich(foto: foto, stufen: Valuation.stufen(analysis), eigene: eigene,
                           skala: Preisskala(ende: Valuation.scaleMax(for: analysis), currency: analysis.value.normalized.currency), auswahl: $stage, unklar: unklar, waechst: waechst)
                .padding(.top, 12)
            // Gehört zum Foto, nicht zum gewählten Zustand: steht deshalb immer da.
            if zeigtSchaeden, !analysis.schaeden.isEmpty {
                StatusPunkt(text: T("vitrine.spot", analysis.schaeden), color: Inv.warn).padding(.top, 12)
            }
        }
    }

    /// Gilt der große Preis nicht für das Foto, steht dabei, für welchen Zustand er gilt.
    private var zeile: String { Valuation.zustandszeile(analysis, stage: stage) }
}

extension Valuation {
    /// „Vermutlich um 1950 bis 1970“; für einen anderen Zustand als den auf dem Foto steht, für welchen der große Preis gilt.
    static func zustandszeile(_ analysis: AntiqueAnalysis, stage: String) -> String {
        if stage != conditionStage(analysis.condition) { return T("vitrine.if", stufentitel(stage, analysis.condition)) }
        return analysis.period.label.isEmpty ? T("era.unknown") : T("inv.result.period", analysis.period.label)
    }
}

extension Wertblock where Knopf == EmptyView {
    init(analysis: AntiqueAnalysis, foto: StueckFoto, titel: String, stage: Binding<String>) {
        self.init(analysis: analysis, foto: foto, titel: titel, stage: stage) { EmptyView() }
    }
}

private extension AntiqueAnalysis {
    /// Was auf dem Foto beschädigt ist, in Worten.
    /// Festes Leerzeichen vor dem Punkt: Er bleibt am Zeilenende und beginnt nie eine Zeile.
    var schaeden: String { visibleSpots.map(\.label).filter { !$0.isEmpty }.joined(separator: "\u{00A0}· ") }
}

extension View {
    /// Zeigt eine Zeile erst, wenn sie über `kante` ganz zu sehen ist, bei aufgeklapptem Inhalt ihr Kopf (`FindDetailView.zeileDa`).
    func nurGanz(bis kante: CGFloat, kopf: CGFloat = 60) -> some View {
        visualEffect { inhalt, geo in inhalt.opacity(FindDetailView.zeileDa(geo.frame(in: .global), bis: kante, kopf: kopf)) }
    }
}

/// Kopf eines Stücks, dessen Wert nicht geschätzt oder noch offen ist: Betrag als schwarzer Teil des Bretts (Gutachten, selbst
/// nachgesehen, verkauft); ohne Betrag bleibt das Brett weiß und der Grund steht an der Stelle der Zahl.
struct Festwert: View {
    let titel: String
    let wert: Stueckwert
    let foto: StueckFoto

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let spanne = wert.spanne {
                WertZahl(estimate: spanne, size: 60)
            } else {
                Text(wert.hinweis).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).accessibilityAddTraits(.isHeader)
                if wert.betrag { Text(wert.hinweis).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
            let skala = wert.spanne.map { Preisskala.einzeln($0) }
            StueckAufBrett(foto: foto, teil: skala.flatMap { wert.teil($0) }, hoehe: 200, tiefe: 28, kante: 11).padding(.top, 20)
            if let skala { SkalaAchse(skala: skala, wert: wert.spanne, unklar: wert.unklar).padding(.top, 8) }
        }
    }
}

/// Hinweis auf einen Gutachter, wenn sich der Blick vom Fachmann lohnt.
struct AppraisalNote: View {
    let appraisal: Appraisal

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            CatalogHeading(T("appraisal.title"))
            if !appraisal.reason.isEmpty {
                Text(appraisal.reason).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if appraisal.expert != "none" {
                Text(T("appraisal.who", appraisal.expertTitle)).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold))
                    .foregroundStyle(Inv.ink)
            }
            Text(T("appraisal.note")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Erkannte Marken, Signaturen und Stempel.
struct MarksSection: View {
    let marks: [Mark]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CatalogHeading(T("result.marks"))
            if marks.isEmpty {
                Text(T("result.marks.none")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(marks, id: \.self) { mark in
                VStack(alignment: .leading, spacing: 2) {
                    Text(mark.name).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    Text([mark.location, mark.meaning].filter { !$0.isEmpty }.joined(separator: ". "))
                        .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Wie wahrscheinlich eine Nachbildung ist, mit Beobachtungen.
struct AuthenticityNote: View {
    let risk: String
    let signals: [String]

    private var level: String { ["low", "medium", "high"].contains(risk) ? risk : "medium" }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CatalogHeading(T("auth.title"))
            StatusPunkt(text: T("auth.risk.\(level)"), color: level == "low" ? Inv.good : level == "high" ? Inv.bad : Inv.warn)
            ForEach(signals, id: \.self) { signal in
                Text(signal).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("auth.disclaimer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Zustand in Worten mit den sichtbaren Schäden.
struct ConditionNote: View {
    let condition: ObjectCondition

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CatalogHeading(T("result.condition"))
            Text(condition.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
            if !condition.summary.isEmpty {
                Text(condition.summary).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(condition.damages, id: \.self) { damage in
                StatusPunkt(text: damage, color: Inv.warn)
            }
        }
    }
}
