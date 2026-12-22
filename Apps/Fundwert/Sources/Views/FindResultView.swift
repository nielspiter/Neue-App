import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto (D3, D4, D6). Auf dem ersten Bild stehen Foto, Preis, Skala und der Regler „Zustand“.
/// Darunter höchstens drei aufklappbare Zeilen und ein Hinweis; alles Weitere liegt in der ganzen Einschätzung (Menü oben rechts).
struct FindResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let analysis: AntiqueAnalysis
    let isDemo: Bool
    /// Preis am Flohmarkt-Stand (0 = normale Einschätzung).
    let askingPrice: Double
    /// Kurzer Weg „Marke zeigen“: Marke zuerst, alles als Ähnlichkeit.
    let markLookup: Bool
    let onRetake: () -> Void
    /// Schließen; optional mit dem Menüpunkt, der danach gezeigt werden soll.
    let onDone: (String?) -> Void

    @State private var savedFind: Find?
    @State private var showDetail = false
    @State private var showBuyPrice = false
    @State private var paidText = ""
    @State private var showRefine = false
    @State private var showAsk = false
    @State private var showCatalog = false
    @State private var page: WebPage?
    @State private var limitMessage: String?
    /// Raste des Reglers „Zustand“; Start ist der Zustand vom Foto.
    @State private var stage: String

    init(image: UIImage, analysis: AntiqueAnalysis, isDemo: Bool, askingPrice: Double, markLookup: Bool = false,
         onRetake: @escaping () -> Void, onDone: @escaping (String?) -> Void) {
        self.image = image
        self.analysis = analysis
        self.isDemo = isDemo
        self.askingPrice = askingPrice
        self.markLookup = markLookup
        self.onRetake = onRetake
        self.onDone = onDone
        // Nur für automatische Bildschirmfotos: `-shotCondition damaged` zeigt den Regler auf einer anderen Raste.
        let shot = UserDefaults.standard.string(forKey: "shotCondition") ?? ""
        _stage = State(initialValue: Valuation.stages.contains(shot) ? shot : Valuation.conditionStage(analysis.condition))
    }

    private var isFlea: Bool { askingPrice > 0 }
    private var undetermined: Bool { Valuation.isUndetermined(analysis) }
    private var priceCall: Valuation.PriceCall { Valuation.priceCall(for: analysis, price: askingPrice) }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isShowable { content } else { notRecognised }
            }
            .background(Inv.paper.ignoresSafeArea())
            .solidHeader()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(savedFind == nil ? nil : (isFlea ? "flea" : "collection")) }
                }
                if analysis.isShowable {
                    ToolbarItem(placement: .primaryAction) { menu }
                }
            }
            .sheet(isPresented: $showRefine) {
                if let savedFind {
                    RefineSheet(find: savedFind) {
                        try? context.save()
                        showDetail = true
                    }
                }
            }
            .sheet(isPresented: $showAsk, onDismiss: { try? context.save() }) {
                if let savedFind { AskSheet(find: savedFind) }
            }
            .sheet(isPresented: $showCatalog) {
                NavigationStack {
                    CatalogSheet(analysis: analysis)
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showCatalog = false } } }
                }
            }
            .sheet(item: $page) { SafariSheet(url: $0.url).ignoresSafeArea() }
            .navigationDestination(isPresented: $showDetail) {
                if let savedFind { FindDetailView(find: savedFind) }
            }
            .alert(T("flea.bought.title"), isPresented: $showBuyPrice) {
                TextField(T("flea.bought.field"), text: $paidText).keyboardType(.decimalPad)
                Button(T("flea.bought.save")) { saveFlea(bought: true) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("flea.bought.message"))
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
            Button(T("result.ask")) { keep(); showAsk = true }
            Button(T("refine.card.title")) { keep(); showRefine = true }
            if let url = SoldItems.url(for: analysis) {
                Button(T("sold.button")) { page = WebPage(url: url) }
            }
        } label: {
            Image(systemName: "ellipsis.circle")
        }
        .accessibilityLabel(T("detail.more"))
    }

    /// Neues Foto; mit Abo gilt auch hier die faire Grenze.
    private func retake() {
        if let message = FairUse.blockedMessage(core) { limitMessage = message } else { onRetake() }
    }

    private var notRecognised: some View {
        VStack(alignment: .leading, spacing: 16) {
            StueckFoto(image: image, height: 280)
            Text(T("result.none.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(InvFont.text(17)).foregroundStyle(Inv.blue).fixedSize(horizontal: false, vertical: true)
            Text(T("result.none.free")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Inv.edge)
        .frame(maxWidth: .infinity, alignment: .leading)
        .safeAreaInset(edge: .bottom) {
            KnopfLeiste { Button(T("result.none.retake"), action: retake).buttonStyle(.primary) }
        }
    }

    private var content: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Foto, Preis, Skala und Regler passen zusammen auf das erste Bild.
                        StueckFoto(image: image, height: isFlea ? 220 : min(340, max(220, geo.size.height - 322)),
                                   spots: analysis.visibleSpots, showsSpots: stage == "damaged" && !isFlea)
                        if isFlea { fleaBlock } else if undetermined { openBlock } else { valueBlock }
                        rows.id("rows")
                        Text(T("result.hint.short")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                            .fixedSize(horizontal: false, vertical: true)
                        if isDemo {
                            Text(CoreText.current("demo.pill")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                        }
                    }
                    .padding(.horizontal, Inv.edge)
                    .padding(.bottom, 24)
                }
                .onAppear {
                    // Nur für automatische Bildschirmfotos: `-shotScroll rows` zeigt den unteren Teil des Ergebnisses.
                    if UserDefaults.standard.string(forKey: "shotScroll") == "rows" {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { proxy.scrollTo("rows", anchor: .top) }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) { KnopfLeiste { actions } }
    }

    // MARK: Wert mit Regler (D3)

    private var valueBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(analysis.object.title).font(InvFont.head(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            WertVitrine(analysis: analysis, stage: $stage)
            StatusPunkt(text: T("flea.repro.\(risk)"), color: riskColor).padding(.top, 2)
        }
    }

    /// Nicht sicher bestimmt: keine Zahl, erst ein weiteres Foto. Bei „Marke zeigen“ steht hier die erkannte Marke.
    private var openBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let mark = analysis.marks.first, analysis.isMarkOnly || markLookup {
                Text(mark.name).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                Text(mark.meaning).font(InvFont.text(17)).foregroundStyle(Inv.ink).fixedSize(horizontal: false, vertical: true)
                StatusPunkt(text: T("mark.result.note"), color: Inv.warn)
                Text(T("mark.novalue")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("result.undetermined")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                Text(analysis.object.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("result.undetermined.d")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Flohmarkt (D6)

    private var fleaBlock: some View {
        VStack(alignment: .leading, spacing: 20) {
            FleaVerdict(analysis: analysis, asking: askingPrice, call: priceCall)
            if !undetermined {
                WertVitrine(analysis: analysis, stage: $stage, asking: askingPrice, showsPrice: false, showsControl: false)
            }
            if priceCall != .leave, let check = analysis.checklist.first(where: { $0.status != "found" }) {
                VStack(alignment: .leading, spacing: 6) {
                    Button(check.title, action: retake).buttonStyle(.primary)
                    Text(T("flea.task.hint")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var risk: String { ["low", "medium", "high"].contains(analysis.reproductionRisk) ? analysis.reproductionRisk : "medium" }
    private var riskColor: Color { risk == "low" ? Inv.good : risk == "high" ? Inv.bad : Inv.warn }

    // MARK: Drei Zeilen (D4)

    private var rows: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Inv.line).frame(height: 1)
            InvAbschnitt(title: T("short.why"), startsOpen: ScreenshotSupport.opensRows) {
                line(Valuation.whyText(analysis))
                if let extra = facts { line(extra, secondary: true) }
                InvLink(title: T("detail.catalog")) { showCatalog = true }
            }
            InvAbschnitt(title: T("short.missing")) {
                line(Valuation.missingText(analysis))
                InvLink(title: T("refine.card.title")) { keep(); showRefine = true }
            }
            if !undetermined {
                InvAbschnitt(title: T("short.sell")) {
                    line(Valuation.sellText(analysis))
                    if let url = SoldItems.url(for: analysis) {
                        InvLink(title: T("sold.button")) { page = WebPage(url: url) }
                    }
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
            HStack(spacing: 12) {
                Button(T("flea.skip.short")) { saveFlea(bought: false) }.buttonStyle(.secondary)
                Button(T("flea.bought")) {
                    paidText = Money.plain(askingPrice)
                    showBuyPrice = true
                }
                .buttonStyle(.secondary)
            }
        } else if undetermined {
            Button(T("result.undetermined.retake"), action: retake).buttonStyle(.primary)
            Button(savedFind == nil ? T("result.save") : T("result.open")) { saveToCollection() }.buttonStyle(.secondary)
        } else {
            Button(savedFind == nil ? T("result.save") : T("result.open")) { saveToCollection() }.buttonStyle(.primary)
        }
    }

    private func insertFind() -> Find {
        if let savedFind { return savedFind }
        // Volle Größe wie beim Verschicken: Das Foto wird groß gezeigt und für Fragen und neue Einschätzungen gebraucht.
        let find = Find(analysis: analysis, photo: ImagePrep.uploadJPEG(image) ?? ImagePrep.thumbnailJPEG(image), askingPrice: askingPrice)
        context.insert(find)
        savedFind = find
        return find
    }

    /// Speichern, bevor eine Frage oder eigene Angaben dazukommen.
    private func keep() {
        _ = insertFind()
        evaluate()
    }

    private func evaluate() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        Achievements.evaluate(finds: all, badges: badges)
    }

    /// Speichert das Stück in der Sammlung und öffnet es dort.
    private func saveToCollection() {
        Haptics.tap()
        keep()
        showDetail = true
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
        evaluate()
        onDone("flea")
    }
}

/// Stand eines Merkmals laut Foto als Punkt.
struct CheckStatusIcon: View {
    let status: String

    var body: some View {
        let (color, label): (Color, String) = {
            switch status {
            case "found": return (Inv.good, T("check.found"))
            case "unclear": return (Inv.warn, T("check.unclear"))
            default: return (Inv.line, T("check.not_visible"))
            }
        }()
        Circle().fill(color).frame(width: 9, height: 9).accessibilityLabel(label)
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
