import SwiftUI
import SwiftData
import PhotoCore

/// Nach dem Foto: legt die Prüfung im Verlauf an und zeigt das Ergebnis.
struct ScanResultScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme

    let image: UIImage
    let reading: LabelReading
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true` = danach das Regal zeigen.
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
                    CheckResultContent(check: check, isDemo: isDemo, onRetake: onRetake, previous: previous)
                        .safeAreaInset(edge: .bottom) {
                            // Tempo im Laden: gleich das nächste Produkt, die Kamera öffnet sofort wieder.
                            Button { onRetake() } label: {
                                Label(T("result.nextProduct"), systemImage: "camera.fill").frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.primary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(.bar)
                        }
                } else {
                    ProgressView()
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(false) }
                }
                if check != nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("result.toShelf")) {
                            check?.onShelf = true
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
}

/// Aus dem Regal oder vom Start geöffnet.
struct CheckDetailView: View {
    @Environment(\.theme) private var theme
    let check: Check
    @State private var card: Image?
    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    var body: some View {
        CheckResultContent(check: check, isDemo: false, onRetake: nil)
            .screenBackground()
            .navigationTitle(check.productName.isEmpty ? T("product.unknown") : check.productName)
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
            .task(id: "\(dietsRaw)|\(strictRaw)") { card = ShareCard.render(check, profile: profile, theme: theme) }
    }
}

/// Das Ergebnis: je Ernährungsweise eine Stufe, darunter die Zutaten, auf die es ankommt, mit Grund
/// und fertiger Frage an den Hersteller, dann der gelesene Text zum Vergleich mit der Packung.
struct CheckResultContent: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Bindable var check: Check
    let isDemo: Bool
    let onRetake: (() -> Void)?
    var previous: Check? = nil

    @State private var editing: IngredientResult?
    @State private var questioning: IngredientResult?
    @State private var editText = false
    @State private var asking = false
    @State private var reporting = false
    @State private var showAll = false
    @State private var lexiconEntry: LexiconEntry?
    @State private var showProfile = false

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var reading: LabelReading { check.reading ?? LabelReading.empty }
    private var results: [IngredientResult] { Rules.results(for: reading, overrides: check.overrides, profile: profile) }
    private var products: [ProductResult] { profile.diets.map { Rules.product($0, results: results, reading: reading) } }
    private var flagged: [IngredientResult] { results.filter { $0.worst != .fits }.sorted { $0.worst > $1.worst } }
    /// Zweite Gruppe (Leitbild F4): Zutaten ohne Fragliches für das eigene Profil.
    private var unremarkable: [IngredientResult] { results.filter { $0.worst == .fits } }
    @State private var showUnremarkable = false
    private var questions: [String] { MakerQuestion.uniqueQuestions(results) }

    var body: some View {
        let results = self.results
        let products = self.products
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                VerdictHero(status: Rules.status(reading, overrides: check.overrides, profile: profile), diets: profile.diets)
                if SettingsImpact.shouldShowBehindSwitch(reading: reading, overrides: check.overrides, profile: profile) {
                    settingsLine
                }
                ForEach(products, id: \.diet) { product in DietVerdictCard(product: product) }
                if !reading.seals.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(reading.seals, id: \.self) { SealRow(seal: $0) }
                    }
                    .padding(14)
                    .cardSurface()
                }
                nextStep(products: products)
                if !flagged.isEmpty {
                    SectionHeader(T("result.flagged"), trailing: "\(flagged.count)")
                    ForEach(flagged) { item in
                        IngredientCard(result: item, diets: profile.diets,
                                       onKnowMore: { editing = item },
                                       onLexicon: lexiconAction(for: item),
                                       onAsk: isDemo ? nil : { questioning = item })
                    }
                }
                if !unremarkable.isEmpty { unremarkableGroup }
                readText(results: results)
                if !reading.mayContain.isEmpty {
                    Label(T("result.traces", reading.mayContain.joined(separator: ", ")), systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                footer
                if isDemo { DemoPill() }
            }
            .padding(20)
        }
        .sheet(item: $questioning) { item in
            AskIngredientSheet(result: item, reading: reading, onKnowMore: { editing = item })
        }
        .sheet(item: $editing) { item in
            OverrideSheet(result: item, current: check.overrides[Rules.key(item.ingredient)]) { override in
                var all = check.overrides
                all[Rules.key(item.ingredient)] = override
                check.overrides = all
                if override != nil, check.askedMakerAt != nil { check.makerAnswered = true }
                try? context.save()
                Achievements.evaluate(context: context, badges: badges)
            }
        }
        .sheet(isPresented: $editText) {
            EditTextSheet(reading: reading) { updated in
                check.reading = updated
                try? context.save()
            }
        }
        .sheet(isPresented: $asking) {
            AskMakerSheet(check: check, questions: questions, results: results)
        }
        .sheet(isPresented: $reporting) {
            ReportSheet(check: check, results: results, onCorrect: { reporting = false; editText = true })
        }
        .sheet(item: $lexiconEntry) { entry in
            NavigationStack { LexiconDetailView(entry: entry) }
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
        }
    }

    /// ZK-0006 (nur hinter dem Schalter): ruhige Zeile mit Weg ins Profil.
    private var settingsLine: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(T("topic.applied.line"), systemImage: "slider.horizontal.3")
                .font(theme.font(.footnote, weight: .semibold))
                .foregroundStyle(.secondary)
            Button { showProfile = true } label: {
                Text(T("topic.applied.line.open"))
                    .font(theme.font(.footnote, weight: .semibold))
                    .frame(minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(theme.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func lexiconAction(for item: IngredientResult) -> (() -> Void)? {
        guard let entry = item.entry else { return nil }
        return { lexiconEntry = entry }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(check.productName.isEmpty ? T("product.unknown") : check.productName).font(theme.heading(.title))
            if !check.brand.isEmpty {
                Text(check.brand).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            if let previous {
                let status = Rules.status(previous, profile: profile)
                Label(T("result.previous", previous.date.formatted(.dateTime.day().month().year()), status.word),
                      systemImage: "clock.arrow.circlepath")
                    .font(theme.font(.footnote, weight: .semibold))
                    .foregroundStyle(status.color)
            }
            FlowLayout(spacing: 8) {
                ReadabilityPill(readable: reading.readable)
                InfoPill(reading.ingredients.count == 1 ? T("result.count.one") : T("result.count", reading.ingredients.count), systemImage: "list.bullet", tint: .secondary)
                InfoPill(T("result.local"), systemImage: "iphone", tint: .secondary)
            }
        }
    }

    /// A14: genau ein Hauptschritt.
    @ViewBuilder private func nextStep(products: [ProductResult]) -> some View {
        let worst = products.map(\.verdict).max() ?? .unclear
        VStack(alignment: .leading, spacing: 10) {
            Text(T("result.next")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
            if reading.readable != .full, worst != .conflicts {
                // Nr. 37: auch im Regal nie „keine fragliche Zutat“, solange die Liste nicht ganz gelesen ist.
                Text(T("result.next.partial")).font(theme.font(.headline, weight: .semibold))
                Text(T("result.next.partial.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if let onRetake {
                    Button { onRetake() } label: { Label(T("result.next.partial.button"), systemImage: "camera.viewfinder") }
                        .buttonStyle(.primary)
                } else {
                    Toggle(T("result.shelf"), isOn: $check.onShelf).font(theme.font(.subheadline))
                }
            } else if worst == .unclear, !questions.isEmpty {
                Text(T("result.next.ask", questions.count)).font(theme.font(.headline, weight: .semibold))
                Button { asking = true } label: { Label(T("ask.button"), systemImage: "envelope") }
                    .buttonStyle(.primary)
                if check.askedMakerAt != nil {
                    Text(T("ask.done.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            } else if worst == .conflicts {
                Text(T("result.next.conflicts")).font(theme.font(.headline, weight: .semibold))
                Text(T("result.next.conflicts.d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            } else {
                Text(T("result.next.fits")).font(theme.font(.headline, weight: .semibold))
                Toggle(T("result.shelf"), isOn: $check.onShelf)
                    .font(theme.font(.subheadline))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(selected: true)
    }

    /// Zweite Gruppe unter „Darauf achten“: eingeklappt, je Zutat grüner Punkt; Tippen öffnet „Ich weiß mehr“.
    private var unremarkableGroup: some View {
        DisclosureGroup(isExpanded: $showUnremarkable) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(unremarkable) { item in
                    Button { editing = item } label: {
                        HStack(spacing: 10) {
                            Circle().fill(Verdict.fits.color).frame(width: 9, height: 9)
                            Text(item.displayName).font(theme.font(.subheadline))
                            Spacer(minLength: 0)
                        }
                        .frame(minHeight: 32)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(item.displayName): \(item.worst.word)")
                }
            }
            .padding(.top, 8)
        } label: {
            HStack {
                Text(T("result.okGroup")).font(theme.font(.headline, weight: .semibold))
                Spacer()
                Text("\(unremarkable.count)").font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .cardSurface()
    }

    /// B2.1 / P2: gelesener Text, jede Zutat farbig markiert, zum Vergleich mit der Packung; berichtigbar.
    private func readText(results: [IngredientResult]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("result.read"))
            FlowLayout(spacing: 6) {
                ForEach(results) { item in
                    Button { editing = item } label: {
                        HStack(spacing: 4) {
                            Image(systemName: item.worst.symbol).font(.caption2)
                            Text(item.ingredient.printed).font(theme.font(.footnote))
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .foregroundStyle(item.worst == .fits ? Color.primary : item.worst.color)
                        .background(item.worst.color.opacity(item.worst == .fits ? 0.08 : 0.16), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(item.ingredient.printed): \(item.worst.word)")
                }
            }
            DisclosureGroup(isExpanded: $showAll) {
                Text(reading.rawText).font(theme.font(.footnote)).textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 6)
            } label: {
                Text(T("result.raw")).font(theme.font(.subheadline))
            }
            Button { editText = true } label: { Label(T("result.edit"), systemImage: "pencil") }
                .buttonStyle(.secondary)
        }
        .padding(16)
        .cardSurface()
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("result.disclaimer")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Text(T("result.source", Lexicon.shared.version, Lexicon.shared.validUntil ?? "–")).font(theme.font(.caption)).foregroundStyle(.secondary)
            Button { reporting = true } label: { Label(T("report.button"), systemImage: "exclamationmark.bubble") }
                .font(theme.font(.subheadline, weight: .semibold))
        }
    }
}

extension LabelReading {
    static let empty = LabelReading(isIngredientList: false, readable: .unreadable,
                                    product: ProductInfo(name: "", brand: "", labelLanguage: ""),
                                    rawText: "", ingredients: [], seals: [], mayContain: [], photoTip: "")
}

/// Ein großes Urteil oben (Leitbild F3): Zeichen und Wort in der Stufenfarbe, darunter, wofür geprüft wurde.
/// Eigene Wörter, keine Punktzahl, nie „ist halal“ (Stufe „nichts Fragliches gefunden“).
struct VerdictHero: View {
    @Environment(\.theme) private var theme
    let status: CheckStatus
    let diets: [Diet]

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: status.symbol)
                .font(.system(size: 46, weight: .semibold))
                .foregroundStyle(status.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(status.word.prefix(1).uppercased() + status.word.dropFirst())
                    .font(theme.heading(.title2))
                    .foregroundStyle(status.color)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("result.hero.for", diets.map(\.title).joined(separator: " · ")))
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(status.color.opacity(0.13), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).strokeBorder(status.color.opacity(0.45), lineWidth: 1.5)
        )
        .accessibilityElement(children: .combine)
    }
}

/// Stufe für eine Ernährungsweise mit Überschrift und Hinweisen.
struct DietVerdictCard: View {
    @Environment(\.theme) private var theme
    let product: ProductResult

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: product.incomplete && product.verdict != .conflicts ? "text.badge.xmark" : product.verdict.symbol)
                .font(.title)
                .foregroundStyle(product.verdict.color)
                .frame(width: 34)
            VStack(alignment: .leading, spacing: 4) {
                Text(product.diet.title.uppercased()).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                Text(product.headline).font(theme.font(.headline, weight: .semibold))
                ForEach(product.notes, id: \.self) { note in
                    Text(note).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if product.diet == .kosher {
                    Text(T("note.kosher")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .leading) {
            UnevenRoundedRectangle(topLeadingRadius: theme.cornerRadius, bottomLeadingRadius: theme.cornerRadius)
                .fill(product.verdict.color)
                .frame(width: 5)
        }
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}

/// Eine auffällige Zutat: Stufe je Ernährungsweise, Grund, woher die Einstufung kommt, und was man tun kann.
struct IngredientCard: View {
    @Environment(\.theme) private var theme
    let result: IngredientResult
    let diets: [Diet]
    let onKnowMore: () -> Void
    let onLexicon: (() -> Void)?
    var onAsk: (() -> Void)? = nil

    private struct ReasonLine: Hashable {
        let text: String
        let basis: String
        let disputed: Bool
    }

    private var reasons: [ReasonLine] {
        // Gleiche Gründe nur einmal zeigen.
        var seen = Set<String>()
        return diets.compactMap { diet in
            guard let v = result.perDiet[diet], v.verdict != .fits || v.disputed else { return nil }
            guard seen.insert(v.reason).inserted else { return nil }
            return ReasonLine(text: v.reason, basis: v.basis.title, disputed: v.disputed)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(result.displayName).font(theme.font(.headline, weight: .semibold))
                Spacer(minLength: 8)
                VerdictMark(verdict: result.worst, compact: true)
            }
            if diets.count > 1 {
                FlowLayout(spacing: 6) {
                    ForEach(diets) { diet in
                        if let v = result.perDiet[diet] { DietDot(diet: diet, verdict: v.verdict, showsDiet: true) }
                    }
                }
            }
            ForEach(reasons, id: \.self) { line in
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("result.because", line.text)).font(theme.font(.subheadline))
                    HStack(spacing: 8) {
                        Text(line.basis)
                        if line.disputed { Text("· " + T("rule.disputed")) }
                    }
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            if !result.ingredient.note.isEmpty {
                Text(result.ingredient.note).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            if result.overridden {
                Label(T("result.overridden"), systemImage: "person.fill.checkmark").font(theme.font(.caption)).foregroundStyle(theme.accent)
            }
            HStack(spacing: 16) {
                Button(T("result.knowmore"), action: onKnowMore)
                if let onLexicon { Button(T("result.lexicon"), action: onLexicon) }
                if let onAsk { Button(T("result.ask"), action: onAsk) }
            }
            .font(theme.font(.subheadline, weight: .semibold))
        }
        .padding(16)
        .cardSurface()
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
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ProductThumb(data: check.photo, status: status, size: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text(check.displayName).font(theme.font(.headline, weight: .bold)).lineLimit(2)
                    StatusMark(status: status)
                }
                Spacer(minLength: 0)
            }
            if let reading {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(profile.diets) { diet in
                        let product = Rules.product(diet, results: results, reading: reading)
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Image(systemName: product.incomplete && product.verdict != .conflicts ? CheckStatus.incomplete.symbol : product.verdict.symbol)
                                .foregroundStyle(product.incomplete && product.verdict != .conflicts ? CheckStatus.incomplete.color : product.verdict.color)
                            Text("\(diet.title): \(product.headline)").font(theme.font(.subheadline, weight: .semibold))
                        }
                    }
                }
            }
            let flagged = results.filter { $0.worst != .fits }.sorted { $0.worst > $1.worst }.prefix(5)
            if !flagged.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(Array(flagged)) { item in
                        Text("• \(item.listLabel)").font(theme.font(.footnote))
                    }
                }
            }
            Divider()
            Text(T("share.card.meta", check.date.formatted(.dateTime.day().month().year()), Lexicon.shared.version))
                .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
            Text(T("shelf.export.foot")).font(theme.font(.caption2)).foregroundStyle(.secondary)
        }
        .padding(20)
        .frame(width: 360, alignment: .leading)
        .background(Color(uiColor: .systemBackground))
        .environment(\.colorScheme, .light)
    }
}
