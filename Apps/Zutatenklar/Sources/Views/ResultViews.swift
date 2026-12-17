import SwiftUI
import SwiftData
import UIKit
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
                } else {
                    ProgressView()
                }
            }
            .background(ZKStyle.paper.ignoresSafeArea())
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
            .background(ZKStyle.paper.ignoresSafeArea())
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

/// Das Ergebnis (Platz 1 der Entwürfe Fassung 2: „Angestrichene Zutatenliste“, Stil „Zutatenverzeichnis“, SOLL.md Abschnitt 16):
/// oben das große Urteilswort in Stufenfarbe und je Ernährungsweise ein Wort, darunter die ganze gelesene Liste mit Textmarker
/// und Fußnoten 1–n, dann die Fußnoten mit Grund und Wegen („Ich weiß mehr“, Lexikon, Nachfragen), dann der nächste Schritt.
/// Im Prüf-Ablauf unten zwei Knöpfe „Hersteller fragen“ (Rahmen) und „Nächstes Produkt“ (schwarz).
struct CheckResultContent: View {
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
    /// Angestrichene Zutaten in Lese-Reihenfolge; ihre Position ergibt die Fußnoten-Nummer.
    private var flagged: [IngredientResult] { results.filter { $0.worst != .fits } }
    /// Zweite Gruppe (Leitbild F4): Zutaten ohne Fragliches für das eigene Profil.
    private var unremarkable: [IngredientResult] { results.filter { $0.worst == .fits } }
    @State private var showUnremarkable = false
    private var questions: [String] { MakerQuestion.uniqueQuestions(results) }

    var body: some View {
        let results = self.results
        let products = self.products
        let flagged = self.flagged
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                verdictBlock(products: products)
                if SettingsImpact.shouldShowBehindSwitch(reading: reading, overrides: check.overrides, profile: profile) {
                    settingsLine
                }
                if !reading.seals.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(reading.seals, id: \.self) { SealRow(seal: $0) }
                    }
                }
                markedList(results: results, flagged: flagged)
                if !flagged.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(flagged.enumerated()), id: \.element.id) { number, item in
                            FootnoteRow(number: number + 1, result: item, diets: profile.diets,
                                        onKnowMore: { editing = item },
                                        onLexicon: lexiconAction(for: item),
                                        onAsk: isDemo ? nil : { questioning = item })
                        }
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(T("result.flagged"))
                }
                if !unremarkable.isEmpty { unremarkableGroup }
                nextStep(products: products)
                if !reading.mayContain.isEmpty {
                    Text(T("result.traces", reading.mayContain.joined(separator: ", ")))
                        .font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                }
                footer
                if isDemo { DemoPill() }
            }
            .foregroundStyle(ZKStyle.ink)
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 20)
        }
        .tint(ZKStyle.ink)
        .safeAreaInset(edge: .bottom) {
            if let onRetake {
                // Bei Fraglichem ist „Hersteller fragen“ der Hauptknopf, sonst „Nächstes Produkt“; bei großer Schrift untereinander.
                let canAsk = !isDemo && !questions.isEmpty
                let ask = Button { asking = true } label: { Label(T("ask.button"), systemImage: "envelope") }
                    .buttonStyle(ZKBlockButtonStyle(filled: true))
                let next = Button { onRetake() } label: { Text(T("result.nextProduct")) }
                    .buttonStyle(ZKBlockButtonStyle(filled: !canAsk))
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        if canAsk { ask }
                        next
                    }
                    VStack(spacing: 8) {
                        if canAsk { ask }
                        next
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(ZKStyle.paper)
                .overlay(alignment: .top) { ZKRule(weight: ZKStyle.ruleHair) }
            }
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

    // MARK: Urteil oben

    private static func word(for product: ProductResult) -> (String, Color) {
        if product.incomplete && product.verdict != .conflicts { return (CheckStatus.incomplete.word, CheckStatus.incomplete.color) }
        return (product.verdict.word, product.verdict.color)
    }

    @ViewBuilder private func verdictBlock(products: [ProductResult]) -> some View {
        let status = Rules.status(reading, overrides: check.overrides, profile: profile)
        let name = check.productName.isEmpty ? T("product.unknown") : check.productName
        let notes = products.flatMap(\.notes) + (products.contains(where: { $0.diet == .kosher }) ? [T("note.kosher")] : [])
        VStack(alignment: .leading, spacing: 8) {
            // Blindtest v2 Nr. 2: bei nur einer Ernährungsweise steht sie als graue Pille beim Namen (keine doppelte Zeile).
            HStack(alignment: .center, spacing: 8) {
                Text(check.brand.isEmpty ? name : "\(name) · \(check.brand)")
                    .font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)
                if products.count == 1, let only = products.first {
                    Text(only.diet.title)
                        .font(ZKStyle.text(13, weight: .semibold, relativeTo: .footnote)).foregroundStyle(ZKStyle.mute)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(ZKStyle.line, in: Capsule())
                        .fixedSize()
                }
            }
            .padding(.top, 4)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: status.symbol)
                    .font(.system(size: UIFontMetrics(forTextStyle: .largeTitle).scaledValue(for: 28), weight: .semibold))
                    .accessibilityHidden(true)
                Text(status.word)
                    .font(.system(size: UIFontMetrics(forTextStyle: .largeTitle).scaledValue(for: 34), weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(status.color)
            // Blindtest v3 Nr. 1 (17.12.2026): das Urteil als ruhige, getönte Fläche über die volle Breite – der eine Blickfang.
            .padding(.vertical, 18)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(status.color.opacity(0.10), in: RoundedRectangle(cornerRadius: ZKStyle.corner, style: .continuous))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("result.hero.for", profile.diets.map(\.title).joined(separator: " · ")) + ": " + status.word)
            // Astra Runde 1: bei mehreren Ernährungsweisen je eine Zeile untereinander (auch mit großer Schrift lesbar).
            if products.count > 1 {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(products, id: \.diet) { product in
                        let shown = Self.word(for: product)
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(product.diet.title).font(ZKStyle.text(17, weight: .semibold))
                            Spacer(minLength: 8)
                            VerdictWord(text: shown.0, color: shown.1, size: 16)
                        }
                        .padding(.vertical, 2)
                        .accessibilityElement(children: .combine)
                        ZKRule(weight: ZKStyle.ruleHair)
                    }
                }
            }
            // Blindtest v2 Nr. 5: Hinweise in einer ruhigen Zeile, ein Grau.
            if !notes.isEmpty {
                Text(notes.joined(separator: " · ")).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text([reading.readable.title,
                  reading.ingredients.count == 1 ? T("result.count.one") : T("result.count", reading.ingredients.count),
                  T("result.local")].joined(separator: " · "))
                .font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
            // Blindtest v2 Nr. 2: „früher geprüft“ als graue Infokarte statt fett-farbigem Text.
            if let previous {
                let old = Rules.status(previous, profile: profile)
                Label {
                    Text(T("result.previous", previous.date.formatted(.dateTime.day().month().year()), old.word))
                        .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "clock.arrow.circlepath").foregroundStyle(ZKStyle.mute)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ZKStyle.line.opacity(0.6), in: RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous))
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// ZK-0006 (nur hinter dem Schalter): ruhige Zeile mit Weg ins Profil.
    private var settingsLine: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("topic.applied.line")).font(ZKStyle.text(13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
            Button { showProfile = true } label: { Text(T("topic.applied.line.open")) }
                .buttonStyle(ZKLinkButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func lexiconAction(for item: IngredientResult) -> (() -> Void)? {
        guard let entry = item.entry else { return nil }
        return { lexiconEntry = entry }
    }

    // MARK: Angestrichene Zutatenliste (Markenzeichen)

    /// B2.1 / P2: die ganze gelesene Liste als Fließtext; fragliche und unpassende Zutaten mit Textmarker
    /// und hochgestellter Fußnoten-Nummer. Tippen auf eine Zutat öffnet „Ich weiß mehr“.
    static func markedText(_ results: [IngredientResult], flagged: [IngredientResult]) -> Text {
        var numbers: [Int: Int] = [:]
        for (n, item) in flagged.enumerated() { numbers[item.index] = n + 1 }
        var out = Text(verbatim: "")
        for (i, item) in results.enumerated() {
            if i > 0 { out = out + Text(verbatim: ", ") }
            var word = AttributedString(item.ingredient.printed.isEmpty ? item.ingredient.name : item.ingredient.printed)
            word.link = URL(string: "zutatenklar-zutat://\(item.index)")
            let marked = item.worst != .fits
            if marked {
                let marker: Color = ZKStyle.marker
                word[AttributeScopes.SwiftUIAttributes.BackgroundColorAttribute.self] = marker
            }
            out = out + (marked ? Text(word).fontWeight(.semibold) : Text(word))
            if let n = numbers[item.index] {
                out = out + Text(verbatim: "\(n)").font(ZKStyle.label(11)).baselineOffset(6).foregroundStyle(item.worst.color)
            }
        }
        if !results.isEmpty { out = out + Text(verbatim: ".") }
        return out
    }

    private func markedList(results: [IngredientResult], flagged: [IngredientResult]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("result.read.marked")).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                .accessibilityAddTraits(.isHeader)
            Self.markedText(results, flagged: flagged)
                .font(ZKStyle.text(16))
                .lineSpacing(6)
                .foregroundStyle(ZKStyle.ink)
                .tint(ZKStyle.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.openURL, OpenURLAction { url in
                    if url.scheme == "zutatenklar-zutat", let index = Int(url.host() ?? ""),
                       let item = results.first(where: { $0.index == index }) {
                        editing = item
                        return .handled
                    }
                    return .systemAction
                })
                .accessibilityLabel(results.map { "\($0.ingredient.printed): \($0.worst.word)" }.joined(separator: ", "))
            // Blindtest v2 Nr. 6: Originaltext und Berichtigen in einer gemeinsamen Karte.
            VStack(alignment: .leading, spacing: 0) {
                DisclosureGroup(isExpanded: $showAll) {
                    Text(reading.rawText).font(ZKStyle.text(13)).textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 6)
                } label: {
                    Text(T("result.raw")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
                }
                .tint(ZKStyle.mute)
                .frame(minHeight: 44)
                ZKRule(weight: ZKStyle.ruleHair)
                Button { editText = true } label: {
                    HStack {
                        Text(T("result.edit")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .zkCard(radius: 16)
            .padding(.top, 4)
        }
    }

    /// Zweite Gruppe: eingeklappt, Zutaten ohne Fragliches; Tippen öffnet „Ich weiß mehr“.
    private var unremarkableGroup: some View {
        DisclosureGroup(isExpanded: $showUnremarkable) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(unremarkable) { item in
                    Button { editing = item } label: {
                        HStack {
                            Text(item.displayName).font(ZKStyle.text(15))
                            Spacer(minLength: 0)
                        }
                        .frame(minHeight: 40)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(item.displayName): \(item.worst.word)")
                    ZKRule(weight: ZKStyle.ruleHair)
                }
            }
            .padding(.top, 6)
        } label: {
            HStack(alignment: .firstTextBaseline) {
                Text(T("result.okGroup")).font(ZKStyle.text(15, weight: .semibold))
                Spacer()
                Text("\(unremarkable.count)").font(ZKStyle.head(18))
            }
        }
    }

    // MARK: Nächster Schritt (A14: genau ein Hauptschritt)

    @ViewBuilder private func nextStep(products: [ProductResult]) -> some View {
        let worst = products.map(\.verdict).max() ?? .unclear
        VStack(alignment: .leading, spacing: 10) {
            ZKLabel(T("result.next"))
            if reading.readable != .full, worst != .conflicts {
                // Nr. 37: auch im Regal nie „keine fragliche Zutat“, solange die Liste nicht ganz gelesen ist.
                Text(T("result.next.partial")).font(ZKStyle.text(17, weight: .semibold))
                Text(T("result.next.partial.d")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                if let onRetake {
                    Button { onRetake() } label: { Label(T("result.next.partial.button"), systemImage: "camera.viewfinder") }
                        .buttonStyle(ZKBlockButtonStyle())
                } else {
                    Toggle(T("result.shelf"), isOn: $check.onShelf).font(ZKStyle.text(15))
                }
            } else if worst == .unclear, !questions.isEmpty {
                Text(T("result.next.ask", questions.count)).font(ZKStyle.text(17, weight: .semibold))
                if onRetake == nil {
                    // Im Prüf-Ablauf steht der Knopf unten; hier im Verlauf direkt im Kasten.
                    Button { asking = true } label: { Label(T("ask.button"), systemImage: "envelope") }
                        .buttonStyle(ZKBlockButtonStyle())
                }
                if check.askedMakerAt != nil {
                    Text(T("ask.done.hint")).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                }
            } else if worst == .conflicts {
                Text(T("result.next.conflicts")).font(ZKStyle.text(17, weight: .semibold))
                Text(T("result.next.conflicts.d")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
            } else {
                Text(T("result.next.fits")).font(ZKStyle.text(17, weight: .semibold))
                Toggle(T("result.shelf"), isOn: $check.onShelf).font(ZKStyle.text(15))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .zkCard()
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("result.disclaimer")).font(ZKStyle.text(13))
            Text(T("result.source", Lexicon.shared.version, Lexicon.shared.validUntil ?? "–")).font(ZKStyle.text(12)).foregroundStyle(ZKStyle.mute)
            Button { reporting = true } label: { Text(T("report.button")) }
                .buttonStyle(ZKLinkButtonStyle())
        }
    }
}

extension LabelReading {
    static let empty = LabelReading(isIngredientList: false, readable: .unreadable,
                                    product: ProductInfo(name: "", brand: "", labelLanguage: ""),
                                    rawText: "", ingredients: [], seals: [], mayContain: [], photoTip: "")
}

/// Eine Fußnote zur angestrichenen Liste: Nummer in Stufenfarbe, Zutat fett, Stufenwort (zusätzlich zur Farbe), Grund,
/// woher die Einstufung kommt, und die Wege „Ich weiß mehr“, „Im Lexikon“, „Nachfragen“.
struct FootnoteRow: View {
    let number: Int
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
        // Blindtest v2 Nr. 6: jede Fußnote als weiße Karte, Nummer im runden Abzeichen in Markierungsfarbe, Wege als Pillen.
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(ZKStyle.text(14, weight: .bold, relativeTo: .footnote)).foregroundStyle(result.worst.color)
                .frame(minWidth: 26, minHeight: 26)
                .background(ZKStyle.marker, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(result.displayName).font(ZKStyle.text(17, weight: .semibold))
                    VerdictWord(text: result.worst.word, color: result.worst.color, size: 13)
                }
                if diets.count > 1 {
                    Text(diets.compactMap { diet in result.perDiet[diet].map { "\(diet.title): \($0.verdict.word)" } }.joined(separator: " · "))
                        .font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                }
                ForEach(reasons, id: \.self) { line in
                    Text(line.text).font(ZKStyle.text(15)).fixedSize(horizontal: false, vertical: true)
                    Text(line.disputed ? "\(line.basis) · \(T("rule.disputed"))" : line.basis)
                        .font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                }
                if !result.ingredient.note.isEmpty {
                    Text(result.ingredient.note).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                }
                if result.overridden {
                    Text(T("result.overridden")).font(ZKStyle.text(13, weight: .semibold))
                }
                // Blindtest v3 Nr. 2: eine Hauptaktion als Pille, die übrigen Wege als ruhige Textlinks daneben.
                // Bildschirmfoto 17.12.: untereinander gestapelte Textlinks machten jede Zutat hoch → Hauptknopf, darunter die Links nebeneinander.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 14) { actions }
                    VStack(alignment: .leading, spacing: 2) {
                        Button(T("result.knowmore"), action: onKnowMore).buttonStyle(ZKPillButtonStyle())
                        HStack(spacing: 18) { secondaryLinks }
                    }
                }
                .padding(.top, 2)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(ZKStyle.ink)
        .padding(16)
        .zkCard(radius: 16)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(number). \(result.displayName): \(result.worst.word)")
    }

    @ViewBuilder private var actions: some View {
        Button(T("result.knowmore"), action: onKnowMore).buttonStyle(ZKPillButtonStyle())
        secondaryLinks
    }

    @ViewBuilder private var secondaryLinks: some View {
        if let onLexicon { secondary(T("result.lexicon"), action: onLexicon) }
        if let onAsk { secondary(T("result.ask"), action: onAsk) }
    }

    private func secondary(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.accent)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
        // Grundstil „Leicht“ (16.12.2026): weiße Karte auf kühlem Hellgrau, Systemschrift, Urteil als Pille, Zutaten mit Farbpunkt.
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                ProductThumb(data: check.photo, status: status, size: 64)
                VStack(alignment: .leading, spacing: 6) {
                    Text(check.displayName).font(ZKStyle.text(18, weight: .semibold)).foregroundStyle(ZKStyle.ink).lineLimit(2)
                    StatusPill(status: status)
                }
                Spacer(minLength: 0)
            }
            if let reading {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(profile.diets) { diet in
                        let product = Rules.product(diet, results: results, reading: reading)
                        let incomplete = product.incomplete && product.verdict != .conflicts
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Image(systemName: incomplete ? CheckStatus.incomplete.symbol : product.verdict.symbol)
                                .foregroundStyle(incomplete ? CheckStatus.incomplete.color : product.verdict.color)
                            Text(diet.title).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                            Text(product.headline).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                        }
                    }
                }
            }
            let flagged = results.filter { $0.worst != .fits }.sorted { $0.worst > $1.worst }.prefix(5)
            if !flagged.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(flagged)) { item in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Circle().fill(item.worst.color).frame(width: 7, height: 7)
                            Text(item.listLabel).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.ink)
                        }
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ZKStyle.paper, in: RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T("share.card.meta", check.date.formatted(.dateTime.day().month().year()), Lexicon.shared.version))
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
