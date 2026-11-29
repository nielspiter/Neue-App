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

    var body: some View {
        NavigationStack {
            Group {
                if !reading.isUsable {
                    EmptyStateView(systemImage: "text.magnifyingglass", title: T("result.none.title"),
                                   message: reading.photoTip.isEmpty ? T("result.none.body") : reading.photoTip,
                                   actionTitle: T("result.none.retake"), action: onRetake)
                } else if let check {
                    CheckResultContent(check: check, isDemo: isDemo, onRetake: onRetake)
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
        let new = Check(reading: reading, photo: image.jpegData(compressionQuality: 0.6))
        context.insert(new)
        try? context.save()
        check = new
        Achievements.evaluate(context: context, badges: badges)
        core.notePositiveMoment()
    }
}

/// Aus dem Regal oder vom Start geöffnet.
struct CheckDetailView: View {
    let check: Check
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
                    ShareLink(item: ShelfExport.single(check, profile: profile), subject: Text(check.displayName)) {
                        Label(T("result.share"), systemImage: "square.and.arrow.up")
                    }
                }
            }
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

    @State private var editing: IngredientResult?
    @State private var questioning: IngredientResult?
    @State private var editText = false
    @State private var asking = false
    @State private var reporting = false
    @State private var showAll = false
    @State private var lexiconEntry: LexiconEntry?

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var reading: LabelReading { check.reading ?? LabelReading.empty }
    private var results: [IngredientResult] { Rules.results(for: reading, overrides: check.overrides, profile: profile) }
    private var products: [ProductResult] { profile.diets.map { Rules.product($0, results: results, reading: reading) } }
    private var flagged: [IngredientResult] { results.filter { $0.worst != .fits }.sorted { $0.worst > $1.worst } }
    private var questions: [String] { MakerQuestion.uniqueQuestions(results) }

    var body: some View {
        let results = self.results
        let products = self.products
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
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
            FlowLayout(spacing: 8) {
                ReadabilityPill(readable: reading.readable)
                InfoPill(T("result.count", reading.ingredients.count), systemImage: "list.bullet", tint: .secondary)
                InfoPill(T("result.local"), systemImage: "iphone", tint: .secondary)
            }
        }
    }

    /// A14: genau ein Hauptschritt.
    @ViewBuilder private func nextStep(products: [ProductResult]) -> some View {
        let worst = products.map(\.verdict).max() ?? .unclear
        VStack(alignment: .leading, spacing: 10) {
            Text(T("result.next")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
            if reading.readable != .full, let onRetake {
                Text(T("result.next.partial")).font(theme.font(.headline, weight: .semibold))
                Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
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
            HStack(spacing: 10) {
                ForEach(diets) { diet in
                    if let v = result.perDiet[diet] { DietDot(diet: diet, verdict: v.verdict) }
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
