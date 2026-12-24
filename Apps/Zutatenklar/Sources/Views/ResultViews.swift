import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Nach dem Foto: legt die Prüfung im Verlauf an und zeigt das Ergebnis.
struct ScanResultScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let reading: LabelReading
    let isDemo: Bool
    /// Angefangene Prüfung, deren Rest gerade fotografiert wurde.
    var continuing: Check? = nil
    let onRetake: () -> Void
    /// Rest der Liste zu dieser Prüfung fotografieren.
    let onRest: (Check) -> Void
    /// Schließen; `true` = danach den Verlauf zeigen.
    let onDone: (Bool) -> Void

    @State private var check: Check?
    /// Dasselbe Produkt wurde schon einmal geprüft (am Namen erkannt).
    @State private var previous: Check?

    var body: some View {
        NavigationStack {
            Group {
                if !reading.isUsable {
                    EmptyStateView(systemImage: "text.magnifyingglass", title: T("result.none.title"),
                                   message: reading.photoTip.isEmpty ? T("result.none.body") : reading.photoTip,
                                   actionTitle: T("result.none.retake"), action: onRetake)
                } else if let check {
                    CheckResultContent(check: check, isDemo: isDemo, onNext: onRetake, onRest: { onRest(check) }, previous: previous)
                } else {
                    ProgressView()
                }
            }
            .background(ZKStyle.page.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(false) }
                }
                if let check {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("shelf.keep")) {
                            check.onShelf = true
                            try? context.save()
                            Achievements.evaluate(context: context, badges: badges)
                            onDone(true)
                        }
                    }
                }
            }
        }
        .onAppear(perform: save)
    }

    private func save() {
        guard check == nil, reading.isUsable else { return }
        if let continuing {
            // Der Rest gehört zur angefangenen Prüfung: anhängen statt eine zweite anzulegen.
            continuing.reading = (continuing.reading ?? LabelReading.empty).appending(reading)
            if continuing.productName.isEmpty { continuing.productName = reading.product.name }
            if continuing.brand.isEmpty { continuing.brand = reading.product.brand }
            try? context.save()
            check = continuing
            return
        }
        let new = Check(reading: reading, photo: ImagePrep.thumbnailJPEG(image) ?? image.jpegData(compressionQuality: 0.6))
        previous = Self.earlier(than: new, in: context)
        context.insert(new)
        try? context.save()
        check = new
        Achievements.evaluate(context: context, badges: badges)
        core.notePositiveMoment()
    }

    /// Schon geprüft? Gleicher Name (und Marke, wenn gelesen), ohne Groß-/Kleinschreibung und Akzente.
    static func earlier(than new: Check, in context: ModelContext) -> Check? {
        let name = Lexicon.fold(new.productName)
        guard !name.isEmpty else { return nil }
        let brand = Lexicon.fold(new.brand)
        let all = (try? context.fetch(FetchDescriptor<Check>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        return all.first { old in
            old !== new && Lexicon.fold(old.productName) == name && (brand.isEmpty || old.brand.isEmpty || Lexicon.fold(old.brand) == brand)
        }
    }

    /// Angaben aus einer früheren Prüfung (z. B. Antwort des Herstellers), die zu Zutaten der neuen Liste gehören und dort
    /// noch fehlen. Sie werden nie still übernommen, denn Rezepturen ändern sich.
    static func reusable(from old: Check?, for check: Check) -> [String: Override] {
        guard let old, let reading = check.reading else { return [:] }
        let keys = Set(reading.ingredients.map(Rules.key))
        let own = check.overrides
        return old.overrides.filter { keys.contains($0.key) && own[$0.key] == nil }
    }
}

/// Aus dem Verlauf oder vom Start geöffnet.
struct CheckDetailView: View {
    @Environment(\.theme) private var theme
    let check: Check
    var onRest: ((Check) -> Void)? = nil
    @State private var card: Image?
    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    private var restAction: (() -> Void)? {
        guard let onRest else { return nil }
        return { onRest(check) }
    }

    var body: some View {
        CheckResultContent(check: check, isDemo: false, onNext: nil, onRest: restAction)
            .background(ZKStyle.page.ignoresSafeArea())
            .navigationTitle(check.shortName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        if let card {
                            ShareLink(item: card, preview: SharePreview(check.displayName, image: card)) {
                                Label(T("share.card"), systemImage: "photo")
                            }
                        }
                        ShareLink(item: ShelfExport.single(check, profile: profile), subject: Text(check.displayName)) {
                            Label(T("share.text"), systemImage: "text.alignleft")
                        }
                    } label: {
                        Label(T("result.share"), systemImage: "square.and.arrow.up")
                    }
                }
            }
            // Neu zeichnen, wenn sich Profil, eigene Angaben oder der gelesene Text ändern.
            .task(id: cardKey) { card = ShareCard.render(check, profile: profile, theme: theme) }
    }

    private var cardKey: String {
        "\(dietsRaw)|\(strictRaw)|\(check.displayName)|\(check.overridesData?.hashValue ?? 0)|\(check.readingData?.hashValue ?? 0)"
    }
}

/// Das Ergebnis: oben das Urteil als großes Wort mit einem Satz Begründung, darunter die gelesene Zutatenliste, in der
/// Auffälliges wie mit dem Leuchtstift angestrichen ist. Tippen auf eine Zutat klappt ihre Erklärung auf.
struct CheckResultContent: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Bindable var check: Check
    let isDemo: Bool
    /// Im Prüf-Ablauf: nächstes Produkt fotografieren. Im Verlauf nil.
    let onNext: (() -> Void)?
    /// Rest der Liste fotografieren.
    let onRest: (() -> Void)?
    var previous: Check? = nil

    @State private var selected: Int?
    @State private var editing: IngredientResult?
    @State private var questioning: IngredientResult?
    /// Erst wenn das offene Blatt zu ist, darf das nächste aufgehen.
    @State private var editAfterClosing: IngredientResult?
    @State private var correctAfterClosing = false
    @State private var editText = false
    @State private var asking = false
    @State private var reporting = false
    @State private var showRaw = false
    @State private var lexiconEntry: LexiconEntry?
    @State private var showProfile = false
    @State private var saveFailed = false

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var reading: LabelReading { check.reading ?? LabelReading.empty }

    var body: some View {
        let reading = self.reading
        let profile = self.profile
        let results = Rules.results(for: reading, overrides: check.overrides, profile: profile)
        let products = profile.diets.map { Rules.product($0, results: results, reading: reading) }
        let questions = MakerQuestion.uniqueQuestions(results)
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ResultVerdict(check: check, reading: reading, results: results, products: products, profile: profile,
                              onRest: onRest, onConfirm: confirmComplete)
                if let previous { previousLine(previous) }
                VStack(alignment: .leading, spacing: 14) {
                    MarkedList(results: results, fades: reading.readable != .full, selected: $selected) { item in
                        IngredientDetail(result: item, diets: profile.diets,
                                         onKnowMore: { editing = item },
                                         onLexicon: lexiconAction(for: item),
                                         onAsk: isDemo ? nil : { questioning = item })
                    }
                    Text(T("result.tap")).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
                }
                actions(questions: questions)
                remarks(reading: reading, results: results, products: products)
                footer(reading: reading)
                if isDemo { DemoPill() }
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .tint(ZKStyle.ink)
        .safeAreaInset(edge: .bottom) {
            if let onNext { bottomBar(canAsk: !isDemo && !questions.isEmpty, onNext: onNext) }
        }
        .onAppear {
            // Nur für Bildschirmfotos (`-shotExpand YES`): die erste auffällige Zutat aufgeklappt.
            if UserDefaults.standard.bool(forKey: "shotExpand") { selected = results.first { $0.worst != .fits }?.index }
        }
        .sheet(item: $questioning, onDismiss: openPending) { item in
            AskIngredientSheet(result: item, reading: reading, onKnowMore: { editAfterClosing = item })
        }
        .sheet(item: $editing) { item in
            OverrideSheet(result: item, current: check.overrides[Rules.key(item.ingredient)]) { override in
                apply(override, to: item)
            }
        }
        .sheet(isPresented: $editText) {
            EditTextSheet(reading: reading, name: check.productName, brand: check.brand) { updated, name, brand in
                selected = nil
                check.reading = updated
                check.productName = name
                check.brand = brand
                persist()
            }
        }
        .sheet(isPresented: $asking) {
            AskMakerSheet(check: check, results: results)
        }
        .sheet(isPresented: $reporting, onDismiss: openPending) {
            ReportSheet(check: check, results: results, onCorrect: { correctAfterClosing = true })
        }
        .sheet(item: $lexiconEntry) { entry in
            NavigationStack {
                LexiconDetailView(entry: entry)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { lexiconEntry = nil } } }
            }
        }
        .sheet(isPresented: $showProfile) {
            // Das Profil in einem eigenen Blatt: wirkt sofort auf dieses Ergebnis, ohne den Ablauf zu verlassen.
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(T("common.close")) { showProfile = false }
                        .frame(minWidth: 44, minHeight: 44)
                        .padding(.horizontal, 12)
                }
                ProfileScreen()
            }
            .background(ZKStyle.paper.ignoresSafeArea())
        }
        .alert(T("save.failed"), isPresented: $saveFailed) {
            Button(T("common.done"), role: .cancel) {}
        } message: {
            Text(T("save.failed.d"))
        }
    }

    // MARK: Handlungen

    private func persist() {
        do { try context.save() } catch { saveFailed = true }
    }

    private func openPending() {
        if let item = editAfterClosing {
            editAfterClosing = nil
            editing = item
        } else if correctAfterClosing {
            correctAfterClosing = false
            editText = true
        }
    }

    private func apply(_ override: Override?, to item: IngredientResult) {
        var all = check.overrides
        all[Rules.key(item.ingredient)] = override
        check.overrides = all
        if override != nil, check.askedMakerAt != nil {
            check.makerAnswered = true
            AnswerReminder.cancel(for: check)
        }
        persist()
        Achievements.evaluate(context: context, badges: badges)
    }

    private func confirmComplete() {
        check.reading = reading.confirmedComplete
        persist()
    }

    private func lexiconAction(for item: IngredientResult) -> (() -> Void)? {
        guard let entry = item.entry else { return nil }
        return { lexiconEntry = entry }
    }

    // MARK: Wege unter der Liste

    private func actions(questions: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if onNext == nil, !questions.isEmpty {
                Button { asking = true } label: { Label(T("ask.button"), systemImage: "envelope") }
                    .buttonStyle(ZKBlockButtonStyle())
                if check.waitsForAnswer {
                    Text(T("ask.done.hint")).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
                }
            }
            FlowLayout(spacing: 20) {
                Button {
                    check.onShelf.toggle()
                    persist()
                    Achievements.evaluate(context: context, badges: badges)
                } label: {
                    Label(check.onShelf ? T("shelf.kept.button") : T("shelf.keep"), systemImage: check.onShelf ? "star.fill" : "star")
                }
                .buttonStyle(ZKLinkButtonStyle())
                Button(T("result.edit")) { editText = true }.buttonStyle(ZKLinkButtonStyle())
            }
        }
    }

    private func bottomBar(canAsk: Bool, onNext: @escaping () -> Void) -> some View {
        let ask = Button { asking = true } label: { Label(T("ask.button"), systemImage: "envelope") }
            .buttonStyle(ZKBlockButtonStyle(filled: true))
        let next = Button(action: onNext) { Text(T("result.nextProduct")) }
            .buttonStyle(ZKBlockButtonStyle(filled: !canAsk))
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                if canAsk { ask.fixedSize() }
                next
            }
            VStack(spacing: 8) {
                if canAsk { ask }
                next
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(ZKStyle.page)
        .overlay(alignment: .top) { ZKRule() }
    }

    // MARK: Hinweise

    private func previousLine(_ previous: Check) -> some View {
        let old = Rules.status(previous, profile: profile)
        let reusable = ScanResultScreen.reusable(from: previous, for: check)
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("result.previous", previous.date.fullDay, old.word)).font(ZKStyle.text(15))
            if !reusable.isEmpty {
                Text(T("result.reuse")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).padding(.top, 4)
                Button(T("result.reuse.button")) {
                    check.overrides = check.overrides.merging(reusable) { own, _ in own }
                    persist()
                }
                .buttonStyle(ZKLinkButtonStyle())
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private func remarks(reading: LabelReading, results: [IngredientResult], products: [ProductResult]) -> some View {
        let hints = Rules.hints(results)
        let impact = SettingsImpact.shouldShowBehindSwitch(reading: reading, overrides: check.overrides, profile: profile)
        VStack(alignment: .leading, spacing: 14) {
            if !hints.isEmpty {
                Text(T("result.hints", hints.map(\.displayName).joined(separator: ", ")))
            }
            ForEach(reading.seals, id: \.self) { SealRow(seal: $0) }
            if products.contains(where: { $0.diet == .kosher }) { Text(T("note.kosher")) }
            if !reading.mayContain.isEmpty {
                Text(T("result.traces", reading.mayContain.joined(separator: ", ")))
            }
            if impact {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("topic.applied.line"))
                    Button(T("topic.applied.line.open")) { showProfile = true }.buttonStyle(ZKLinkButtonStyle())
                }
            }
        }
        .font(ZKStyle.text(15))
        .fixedSize(horizontal: false, vertical: true)
    }

    private func footer(reading: LabelReading) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text([reading.readableTitle, T("result.local")].joined(separator: " · "))
            if !reading.rawText.isEmpty {
                Button(showRaw ? T("result.raw.hide") : T("result.raw")) { showRaw.toggle() }.buttonStyle(ZKLinkButtonStyle())
                if showRaw { Text(reading.rawText).textSelection(.enabled) }
            }
            Text(T("result.disclaimer"))
            Text(T("result.source", Lexicon.shared.version, Lexicon.shared.validUntil ?? "–"))
            Button(T("report.button")) { reporting = true }.buttonStyle(ZKLinkButtonStyle())
        }
        .font(ZKStyle.text(14))
        .foregroundStyle(ZKStyle.mute)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Das Urteil: großes Wort in Stufenfarbe, darunter ein Satz, woran es liegt. Fehlt das Ende der Liste, steht das zuerst da.
struct ResultVerdict: View {
    let check: Check
    let reading: LabelReading
    let results: [IngredientResult]
    let products: [ProductResult]
    let profile: DietProfile
    let onRest: (() -> Void)?
    let onConfirm: () -> Void

    var body: some View {
        let status = Rules.status(reading, overrides: check.overrides, profile: profile)
        VStack(alignment: .leading, spacing: 8) {
            Text(subtitle).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
            if status == .incomplete {
                incomplete
            } else {
                Text(status.headline)
                    .font(ZKStyle.verdict()).foregroundStyle(status.color)
                    .minimumScaleFactor(0.7)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityLabel(T("result.hero.for", profile.summary) + ": " + status.word)
                Text(ResultWording.reason(results: results, products: products, status: status))
                    .font(ZKStyle.text(17)).fixedSize(horizontal: false, vertical: true)
            }
            if products.count > 1 { perDiet }
            ForEach(extraNotes(status), id: \.self) { note in
                Text(note).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var subtitle: String {
        products.count == 1 ? "\(check.displayName) · \(profile.summary)" : check.displayName
    }

    @ViewBuilder private var incomplete: some View {
        // Ein zweites Foto ist schon angehängt: Ob die Liste jetzt ganz da ist, sieht nur, wer die Packung in der Hand hat.
        let joined = reading.joined == true
        Text(joined ? T("result.joined.title") : T("result.missing.title"))
            .font(ZKStyle.head(28)).fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
        Text(joined ? T("result.joined.d") : T("result.missing.d")).font(ZKStyle.text(17))
            .fixedSize(horizontal: false, vertical: true)
        if joined {
            Button(T("result.joined.yes"), action: onConfirm).buttonStyle(ZKBlockButtonStyle(height: 56)).padding(.top, 8)
        }
        if let onRest {
            Button(action: onRest) { Label(T("result.missing.button"), systemImage: "camera") }
                .buttonStyle(ZKBlockButtonStyle(filled: !joined, height: 56)).padding(.top, joined ? 0 : 8)
        }
    }

    private var perDiet: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(products, id: \.diet) { product in
                let open = product.incomplete && product.verdict != .conflicts
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(product.diet.title).font(ZKStyle.text(16, weight: .semibold))
                    Spacer(minLength: 8)
                    DotWord(text: open ? CheckStatus.incomplete.word : product.verdict.word,
                            color: open ? CheckStatus.incomplete.tone.dot : product.verdict.dot)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.top, 8)
    }

    /// Gründe auf Produktebene, die noch nicht im Satz stehen (Liste unvollständig, Tabelle abgelaufen, Fleisch und Milch).
    private func extraNotes(_ status: CheckStatus) -> [String] {
        var seen = Set<String>()
        let shown = ResultWording.reason(results: results, products: products, status: status)
        return products.flatMap(\.notes).filter { note in
            if note == shown || (status == .incomplete && note == T("note.partial")) { return false }
            return seen.insert(note).inserted
        }
    }
}

/// Der eine Satz unter dem Urteil. Reine Rechenlogik, getestet.
enum ResultWording {
    static func reason(results: [IngredientResult], products: [ProductResult], status: CheckStatus) -> String {
        switch status {
        case .conflicts:
            let bad = results.filter { $0.worst == .conflicts }
            // Jede Zutat für sich ist in Ordnung, nur die Mischung nicht (Fleisch und Milch).
            if bad.isEmpty { return products.flatMap(\.notes).last ?? T("status.conflicts") }
            return T("result.contains", names(bad))
        case .unclear:
            let open = results.filter { $0.worst == .unclear }
            if open.isEmpty { return products.flatMap(\.notes).first ?? T("product.unclear") }
            return T("result.open", names(open))
        case .incomplete: return T("result.missing.d")
        case .fits: return T("result.fits.d")
        }
    }

    /// Höchstens drei Namen, dann „und weitere“.
    static func names(_ items: [IngredientResult], limit: Int = 3) -> String {
        var seen = Set<String>()
        let all = items.map(\.displayName).filter { seen.insert($0).inserted }
        let first = all.prefix(limit).joined(separator: ", ")
        return all.count > limit ? "\(first) \(T("names.more"))" : first
    }
}

extension LabelReading {
    static let empty = LabelReading(isIngredientList: false, readable: .unreadable,
                                    product: ProductInfo(name: "", brand: "", labelLanguage: ""),
                                    rawText: "", ingredients: [], seals: [], mayContain: [], photoTip: "")
}

/// Erklärung zu einer Zutat, direkt unter ihrer Zeile in der Liste: Stufe, Grund, woher die Einstufung kommt, und die Wege weiter.
struct IngredientDetail: View {
    let result: IngredientResult
    let diets: [Diet]
    let onKnowMore: () -> Void
    let onLexicon: (() -> Void)?
    var onAsk: (() -> Void)? = nil

    struct ReasonLine: Hashable {
        let text: String
        let basis: String
    }

    /// Gründe je Ernährungsweise, gleiche nur einmal, der strengste zuerst.
    static func reasons(_ result: IngredientResult, diets: [Diet]) -> [ReasonLine] {
        var seen = Set<String>()
        let verdicts = diets.compactMap { result.perDiet[$0] }.sorted { $0.verdict > $1.verdict }
        return verdicts.compactMap { v in
            guard seen.insert(v.reason).inserted else { return nil }
            return ReasonLine(text: v.reason, basis: v.disputed ? "\(v.basis.title) · \(T("rule.disputed"))" : v.basis.title)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(result.displayName).font(ZKStyle.text(17, weight: .semibold)).accessibilityAddTraits(.isHeader)
            if diets.count > 1 {
                ForEach(diets) { diet in
                    if let v = result.perDiet[diet] { DietDot(diet: diet, verdict: v.verdict, showsDiet: true) }
                }
            } else {
                VerdictMark(verdict: result.worst)
            }
            ForEach(Self.reasons(result, diets: diets), id: \.self) { line in
                VStack(alignment: .leading, spacing: 2) {
                    Text(line.text).font(ZKStyle.text(15))
                    Text(line.basis).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
                }
            }
            if !result.ingredient.note.isEmpty {
                Text(result.ingredient.note).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
            }
            if result.overridden {
                Text(T("result.overridden")).font(ZKStyle.text(14, weight: .semibold))
            }
            FlowLayout(spacing: 18) {
                Button(T("result.knowmore"), action: onKnowMore).buttonStyle(ZKLinkButtonStyle())
                if let onLexicon { Button(T("result.lexicon"), action: onLexicon).buttonStyle(ZKLinkButtonStyle()) }
                if let onAsk { Button(T("result.ask"), action: onAsk).buttonStyle(ZKLinkButtonStyle()) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(ZKStyle.ink)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ZKStyle.paperTint, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}

/// Ergebnis als Bild zum Teilen: Produkt, Zustand je Ernährungsweise, Prüfdatum und Tabellenstand.
/// Nie ein Siegel, nie „halal“ als Urteil; der Hinweis steht immer mit auf der Karte.
struct ShareCard: View {
    let check: Check
    let profile: DietProfile
    let theme: Theme

    @MainActor static func render(_ check: Check, profile: DietProfile, theme: Theme) -> Image? {
        let renderer = ImageRenderer(content: ShareCard(check: check, profile: profile, theme: theme).environment(\.theme, theme))
        renderer.scale = 3
        return renderer.uiImage.map { Image(uiImage: $0) }
    }

    var body: some View {
        let reading = check.reading
        let results = reading.map { Rules.results(for: $0, overrides: check.overrides, profile: profile) } ?? []
        let status = Rules.status(check, profile: profile)
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                ProductThumb(data: check.photo, size: 64)
                VStack(alignment: .leading, spacing: 6) {
                    Text(check.displayName).font(ZKStyle.text(18, weight: .semibold)).foregroundStyle(ZKStyle.ink).lineLimit(2)
                    StatusMark(status: status)
                }
                Spacer(minLength: 0)
            }
            if let reading {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(profile.diets) { diet in
                        let product = Rules.product(diet, results: results, reading: reading)
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(diet.title).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                            Text(product.headline).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                        }
                    }
                }
            }
            let allFlagged = results.filter { $0.worst != .fits }.sorted { $0.worst > $1.worst }
            let flagged = allFlagged.prefix(5)
            if !flagged.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(flagged)) { item in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Circle().fill(item.worst.dot).frame(width: 7, height: 7)
                            Text(item.listLabel).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.ink)
                        }
                    }
                    if allFlagged.count > flagged.count {
                        Text(T("names.more")).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ZKStyle.paper, in: RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("share.card.meta", check.date.fullDay, Lexicon.shared.version))
                    .font(ZKStyle.text(12, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                Text(T("shelf.export.foot")).font(ZKStyle.text(11)).foregroundStyle(ZKStyle.mute)
            }
        }
        .padding(20)
        .background(ZKStyle.card, in: RoundedRectangle(cornerRadius: ZKStyle.corner, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: ZKStyle.corner, style: .continuous).strokeBorder(ZKStyle.line, lineWidth: 1))
        .padding(16)
        .frame(width: 392, alignment: .leading)
        .background(ZKStyle.paper)
        .environment(\.colorScheme, .light)
    }
}
