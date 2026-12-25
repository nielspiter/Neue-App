import SwiftUI
import SwiftData
import PhotoCore

/// Ein Gegenstand vom fertigen Inserat bis zum Verkauf: Fahrplan oben, darunter genau der Schritt, der jetzt dran ist.
struct ItemDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Bindable var item: SaleItem

    @State private var platform = ""
    @State private var images: [UIImage] = []
    @State private var toast: String?
    @State private var shareItems: [Any]?
    @State private var editing: EditedText?
    @State private var showSold = false
    @State private var celebrate = false
    @State private var confirmDelete = false

    var body: some View {
        ZStack {
            if let analysis = item.analysis {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header(analysis)
                        RoadmapView(steps: steps)
                        stageContent(analysis)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body"))
            }
            if celebrate { ConfettiView() }
        }
        .screenBackground()
        .navigationTitle(T("detail.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                SaleReminders.cancel(for: item)
                PhotoStore.delete(item.id)
                context.delete(item)
                try? context.save()
                dismiss()
            }
        }
        .sheet(isPresented: Binding(get: { shareItems != nil }, set: { if !$0 { shareItems = nil } })) {
            ActivitySheet(items: shareItems ?? [])
        }
        .sheet(item: Binding(get: { editing.map { EditDraft(platform: platform, text: $0) } }, set: { editing = $0?.text })) { draft in
            EditListingSheet(platform: draft.platform, original: item.analysis?.listing(for: draft.platform), text: draft.text) { result in
                var edits = item.edits
                edits[draft.platform] = result
                item.edits = edits
                editing = nil
                save()
            }
        }
        .sheet(isPresented: $showSold) {
            SoldSheet(item: item) { price, platform in markSold(price: price, on: platform) }
        }
        .toast($toast)
        .onAppear {
            if platform.isEmpty, let analysis = item.analysis {
                platform = item.posted.first.flatMap { _ in Planner.orderedPlatforms(analysis).first { !item.posted.contains($0) } }
                    ?? Planner.orderedPlatforms(analysis).first ?? "vinted"
            }
        }
        .task(id: item.id) { images = PhotoStore.load(item.id) }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                if item.stage > .ready && item.stage != .done {
                    Button { stepBack() } label: { Label(T("detail.stepBack"), systemImage: "arrow.uturn.backward") }
                }
                Button(role: .destructive) { confirmDelete = true } label: { Label(T("detail.delete"), systemImage: "trash") }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .accessibilityLabel(T("detail.more"))
        }
    }

    // MARK: Kopf

    private func header(_ analysis: ListingAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            PhotoStrip(images: images, height: 120, symbol: analysis.item.symbol)
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title).font(theme.heading(.title3)).lineLimit(2)
                HStack(spacing: 8) {
                    StagePill(stage: item.stage)
                    ForEach(item.posted, id: \.self) { PlatformMark(platform: $0, active: !item.removed.contains($0)) }
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: Fahrplan

    private var steps: [RoadmapStep] {
        let stage = item.stage
        func state(_ step: SaleStage) -> RoadmapStep.Status { stage > step ? .done : stage == step ? .current : .upcoming }
        let postedNames = item.posted.map(Platforms.name).formatted(.list(type: .and))
        return [
            RoadmapStep(id: "written", title: T("road.s1.title"), detail: T("road.s1.detail", item.photoCount), state: .done),
            RoadmapStep(id: "post", title: T("road.s2.title"), detail: T("road.s2.detail"), state: state(.ready)),
            RoadmapStep(id: "sell", title: T("road.s3.title"),
                        detail: item.posted.isEmpty ? T("road.s3.detail") : T("road.s3.detail.on", postedNames), state: state(.listed)),
            RoadmapStep(id: "handover", title: T("road.s4.title"), detail: T("road.s4.detail"), state: state(.sold))
        ]
    }

    @ViewBuilder
    private func stageContent(_ analysis: ListingAnalysis) -> some View {
        switch item.stage {
        case .ready:
            studio(analysis)
            PhotoCheckCard(check: analysis.photoCheck)
            faq(analysis)
        case .listed:
            sellingCard(analysis)
            studio(analysis)
            faq(analysis)
        case .sold:
            handoverCard(analysis)
        case .done:
            doneCard(analysis)
        }
    }

    // MARK: Inserat-Studio (Text je Plattform)

    private func studio(_ analysis: ListingAnalysis) -> some View {
        let text = item.text(for: platform)
        let listing = analysis.listing(for: platform)
        let limit = Platforms.titleLimit(platform)
        let isPosted = item.posted.contains(platform)
        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(item.stage == .ready ? T("studio.title") : T("studio.more"))
            platformPicker(analysis)
            if let listing, listing.fit == "poor" {
                Label(T("studio.poorFit", Platforms.name(platform)), systemImage: "exclamationmark.triangle.fill")
                    .font(theme.font(.footnote)).foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            CopyCard(label: T("studio.titleLabel"), text: text.title, onCopy: { toast = T("studio.copied.title") }) {
                Text("\(text.title.count)/\(limit)")
                    .font(theme.font(.caption2, weight: .semibold)).monospacedDigit()
                    .foregroundStyle(text.title.count > limit ? .red : .secondary)
                    .accessibilityLabel(T("studio.count.a11y", text.title.count, limit))
            }
            CopyCard(label: T("studio.textLabel"), text: text.description, onCopy: { toast = T("studio.copied.text") })
            priceEditor(analysis)
            Card(padding: 14) {
                VStack(spacing: 10) {
                    if let listing, !listing.category.isEmpty {
                        KeyValueRow(T("studio.category"), value: listing.category, systemImage: "folder")
                    }
                    if let listing, !listing.conditionLabel.isEmpty {
                        KeyValueRow(T("studio.condition"), value: listing.conditionLabel, systemImage: "sparkle")
                    }
                    if let listing, !listing.keywords.isEmpty {
                        KeyValueRow(platform == "vinted" ? T("studio.hashtags") : T("studio.keywords"),
                                    value: listing.keywords.map { platform == "vinted" ? "#\($0)" : $0 }.joined(separator: " "),
                                    systemImage: "number")
                    }
                }
            }
            HStack(spacing: 10) {
                Button { editing = text } label: { Label(T("studio.edit"), systemImage: "pencil") }
                    .buttonStyle(.secondary)
                if item.edits[platform] != nil {
                    Button {
                        var edits = item.edits
                        edits[platform] = nil
                        item.edits = edits
                        save()
                    } label: { Label(T("studio.reset"), systemImage: "arrow.counterclockwise") }
                        .buttonStyle(.secondary)
                }
            }
            Button { share(analysis, text: text) } label: {
                Label(T("studio.share"), systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.primary)
            if let url = Platforms.sellURL(platform) {
                Button { openURL(url) } label: {
                    Label(T("studio.open", Platforms.name(platform)), systemImage: "arrow.up.right.square")
                }
                .buttonStyle(.secondary)
            }
            Button { togglePosted() } label: {
                Label(isPosted ? T("studio.posted.undo", Platforms.name(platform)) : T("studio.posted", Platforms.name(platform)),
                      systemImage: isPosted ? "xmark.circle" : "checkmark.circle.fill")
            }
            .buttonStyle(.primary)
            .opacity(isPosted ? 0.7 : 1)
            Text(T("studio.how")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func platformPicker(_ analysis: ListingAnalysis) -> some View {
        HStack(spacing: 8) {
            ForEach(Planner.orderedPlatforms(analysis), id: \.self) { id in
                let selected = id == platform
                Button {
                    Haptics.tick()
                    withAnimation(.spring(response: 0.3)) { platform = id }
                } label: {
                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            if item.posted.contains(id) { Image(systemName: "checkmark.circle.fill").font(.caption) }
                            Text(Platforms.name(id)).font(theme.font(.subheadline, weight: .semibold))
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        Text(Platforms.fitTitle(analysis.listing(for: id)?.fit ?? "ok"))
                            .font(theme.font(.caption2))
                            .opacity(0.8)
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(selected ? theme.onAccent : .primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selected ? theme.actionFill : AnyShapeStyle(Color.secondary.opacity(0.1)), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    private func priceEditor(_ analysis: ListingAnalysis) -> some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("studio.price")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(Money.format(item.askingPrice, currency: analysis.currency))
                                .font(.system(size: 32, weight: .bold, design: theme.fontDesign))
                                .monospacedDigit()
                                .contentTransition(.numericText())
                                .foregroundStyle(theme.accent)
                            if platform == "kleinanzeigen" {
                                Text(T("result.vb")).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.secondary)
                            }
                        }
                    }
                    Spacer()
                    Stepper(T("studio.price"), value: Binding(get: { item.askingPrice }, set: { newValue in
                        withAnimation { item.askingPrice = max(newValue, 1) }
                        item.minPrice = min(item.minPrice, item.askingPrice)
                        save()
                    }), in: 1...100_000, step: priceStep)
                    .labelsHidden()
                }
                Text(T("studio.price.hint", Money.format(item.minPrice, currency: analysis.currency), Money.range(analysis.price)))
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var priceStep: Double { item.askingPrice < 20 ? 1 : item.askingPrice < 100 ? 5 : item.askingPrice < 500 ? 10 : 50 }

    private func faq(_ analysis: ListingAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if !analysis.buyerFaq.isEmpty {
                SectionHeader(T("faq.title"))
                Text(T("faq.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                ForEach(analysis.buyerFaq, id: \.self) { entry in
                    CopyCard(label: entry.question, text: entry.answer, onCopy: { toast = T("faq.copied") })
                }
            }
        }
    }

    // MARK: Online: warten, Preis anpassen, verkauft

    private func sellingCard(_ analysis: ListingAnalysis) -> some View {
        let days = Planner.daysWaiting(item)
        let expected = Planner.expectedDays(item)
        return VStack(alignment: .leading, spacing: 12) {
            Card(padding: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 14) {
                        ZStack {
                            ProgressRing(progress: Double(days) / Double(max(expected, 1)), lineWidth: 8)
                            Text("\(days)").font(theme.font(.headline, weight: .bold)).monospacedDigit()
                        }
                        .frame(width: 58, height: 58)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("sell.days", days)).font(theme.font(.headline, weight: .bold))
                            Text(T("sell.expected", expected)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        }
                    }
                    if let lower = Planner.suggestedPriceDrop(item) {
                        Divider()
                        Text(T("sell.slow", Money.format(lower, currency: analysis.currency)))
                            .font(theme.font(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                        Button {
                            Haptics.success()
                            withAnimation(.spring) {
                                item.askingPrice = lower
                                item.priceDrops += 1
                                item.priceChangedAt = .now
                            }
                            SaleReminders.schedule(for: item)
                            save()
                            toast = T("sell.lowered")
                        } label: {
                            Label(T("sell.lower", Money.format(lower, currency: analysis.currency)), systemImage: "arrow.down.circle.fill")
                        }
                        .buttonStyle(.secondary)
                    } else {
                        Text(T("sell.patience", Money.format(item.minPrice, currency: analysis.currency)))
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Button { showSold = true } label: { Label(T("sell.sold"), systemImage: "checkmark.seal.fill") }
                .buttonStyle(.primary)
        }
    }

    // MARK: Verkauft: übergeben und aufräumen

    private func handoverCard(_ analysis: ListingAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            cleanupCard
            Card(padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    Label(analysis.shipping.title, systemImage: analysis.shipping.symbol)
                        .font(theme.font(.headline, weight: .bold))
                    if analysis.shipping.weightKg > 0 && !analysis.shipping.isPickupOnly {
                        KeyValueRow(T("hand.weight"), value: T("hand.weight.value", analysis.shipping.weightKg.oneDecimal), systemImage: "scalemass")
                    }
                    if !analysis.shipping.packingTip.isEmpty {
                        Text(analysis.shipping.packingTip).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Divider()
                    ForEach(handoverTips(analysis), id: \.self) { tip in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.circle").foregroundStyle(theme.accent)
                            Text(tip).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            Button {
                Haptics.success()
                withAnimation(.spring) {
                    item.doneAt = .now
                    item.stage = .done
                }
                core.notePositiveMoment()
                save()
            } label: {
                Label(analysis.shipping.isPickupOnly ? T("hand.done.pickup") : T("hand.done"), systemImage: "hand.thumbsup.fill")
            }
            .buttonStyle(.primary)
        }
    }

    private func handoverTips(_ analysis: ListingAnalysis) -> [String] {
        analysis.shipping.isPickupOnly
            ? [T("hand.pickup.1"), T("hand.pickup.2"), T("hand.pickup.3")]
            : [T("hand.ship.1"), T("hand.ship.2"), T("hand.ship.3")]
    }

    @ViewBuilder
    private var cleanupCard: some View {
        let others = item.posted.filter { $0 != item.soldOn }
        if !others.isEmpty {
            Card(padding: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("clean.title"), systemImage: "trash.circle.fill")
                        .font(theme.font(.headline, weight: .bold))
                        .foregroundStyle(item.leftToRemove.isEmpty ? .green : .orange)
                    Text(T("clean.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(others, id: \.self) { id in
                        let done = item.removed.contains(id)
                        HStack {
                            Button {
                                Haptics.tick()
                                var removed = item.removed
                                if done { removed.removeAll { $0 == id } } else { removed.append(id) }
                                withAnimation { item.removed = removed }
                                save()
                            } label: {
                                HStack {
                                    Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(done ? .green : .secondary)
                                    Text(T("clean.row", Platforms.name(id)))
                                        .font(theme.font(.subheadline, weight: .semibold))
                                        .strikethrough(done)
                                    Spacer()
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(done ? .isSelected : [])
                            if let url = Platforms.sellURL(id), !done {
                                Button { openURL(url) } label: { Image(systemName: "arrow.up.right.square") }
                                    .tint(theme.accent)
                                    .accessibilityLabel(T("studio.open", Platforms.name(id)))
                            }
                        }
                    }
                }
            }
        }
    }

    private func doneCard(_ analysis: ListingAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if !item.leftToRemove.isEmpty { cleanupCard }
            Card(padding: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("done.title"), systemImage: "checkmark.seal.fill")
                        .font(theme.heading(.title3))
                        .foregroundStyle(theme.accent)
                    Text(T("done.body", Money.format(item.soldPrice, currency: analysis.currency),
                           item.soldOn.isEmpty ? T("done.elsewhere") : Platforms.name(item.soldOn)))
                        .font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        if let days = Planner.daysToSell(item) {
                            InfoPill(T("done.days", days), systemImage: "clock", tint: theme.accent)
                        }
                        if item.soldPrice >= analysis.price.normalized.typical {
                            InfoPill(T("done.above"), systemImage: "arrow.up.right", tint: .green)
                        }
                    }
                }
            }
        }
    }

    // MARK: Aktionen

    private func share(_ analysis: ListingAnalysis, text: EditedText) {
        Haptics.tap()
        UIPasteboard.general.string = Planner.clipboardText(title: text.title, description: text.description,
                                                            price: item.askingPrice, currency: analysis.currency, platform: platform)
        if images.isEmpty {
            shareItems = [UIPasteboard.general.string ?? ""]
        } else {
            shareItems = images.map { $0 as Any }
        }
        toast = T("studio.shared")
    }

    private func togglePosted() {
        var posted = item.posted
        if posted.contains(platform) {
            posted.removeAll { $0 == platform }
        } else {
            posted.append(platform)
            Haptics.success()
        }
        withAnimation(.spring) {
            item.posted = posted
            if posted.isEmpty {
                item.stage = .ready
                item.listedAt = nil
                SaleReminders.cancel(for: item)
            } else if item.stage == .ready {
                item.stage = .listed
                item.listedAt = .now
                SaleReminders.schedule(for: item)
                toast = T("studio.nowOnline")
            }
        }
        // Nächste noch freie Plattform vorschlagen.
        if let analysis = item.analysis, let next = Planner.orderedPlatforms(analysis).first(where: { !posted.contains($0) }), posted.contains(platform) {
            withAnimation(.spring(response: 0.3)) { platform = next }
        }
        save()
    }

    private func markSold(price: Double, on soldPlatform: String) {
        showSold = false
        Haptics.success()
        withAnimation(.spring) {
            item.soldPrice = price
            item.soldOn = soldPlatform
            item.soldAt = .now
            item.stage = .sold
        }
        SaleReminders.cancel(for: item)
        celebrate = true
        core.notePositiveMoment()
        save()
    }

    private func stepBack() {
        withAnimation(.spring) {
            switch item.stage {
            case .listed:
                item.stage = .ready
                item.posted = []
                item.listedAt = nil
                SaleReminders.cancel(for: item)
            case .sold:
                item.stage = .listed
                item.soldPrice = 0
                item.soldAt = nil
                item.soldOn = ""
                item.removed = []
            case .ready, .done:
                break
            }
        }
        save()
    }

    private func save() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<SaleItem>())) ?? []
        Achievements.evaluate(items: all, badges: badges)
    }
}

/// Hilfstyp für das Bearbeiten-Fenster.
private struct EditDraft: Identifiable {
    let platform: String
    let text: EditedText
    var id: String { platform }
}

/// Titel und Text eines Inserats ändern.
struct EditListingSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let platform: String
    let original: PlatformListing?
    @State var text: EditedText
    let onSave: (EditedText) -> Void

    init(platform: String, original: PlatformListing?, text: EditedText, onSave: @escaping (EditedText) -> Void) {
        self.platform = platform
        self.original = original
        self._text = State(initialValue: text)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("studio.titleLabel"), text: $text.title, axis: .vertical)
                } header: {
                    Text(T("studio.titleLabel"))
                } footer: {
                    Text("\(text.title.count)/\(Platforms.titleLimit(platform))")
                        .foregroundStyle(text.title.count > Platforms.titleLimit(platform) ? .red : .secondary)
                }
                Section(T("studio.textLabel")) {
                    TextEditor(text: $text.description).frame(minHeight: 220)
                }
            }
            .navigationTitle(Platforms.name(platform))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { onSave(text) }
                        .disabled(text.title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .environment(\.theme, theme)
    }
}

/// Verkauft: für wie viel und wo?
struct SoldSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let item: SaleItem
    let onConfirm: (Double, String) -> Void
    @State private var priceText = ""
    @State private var platform = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text(T("sold.question")).font(theme.heading(.title2))
                HStack(alignment: .firstTextBaseline) {
                    TextField("0", text: $priceText)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 52, weight: .bold, design: theme.fontDesign))
                        .monospacedDigit()
                    Text(currencySymbol).font(.system(size: 32, weight: .bold, design: theme.fontDesign)).foregroundStyle(.secondary)
                }
                if !item.posted.isEmpty {
                    Text(T("sold.where")).font(theme.font(.subheadline, weight: .semibold))
                    Picker(T("sold.where"), selection: $platform) {
                        ForEach(item.posted, id: \.self) { Text(Platforms.name($0)).tag($0) }
                        Text(T("sold.elsewhere")).tag("")
                    }
                    .pickerStyle(.segmented)
                }
                Spacer()
                Button(T("sold.confirm")) { if let price = parsedPrice { onConfirm(price, platform) } }
                    .buttonStyle(.primary)
                    .disabled(parsedPrice == nil)
            }
            .padding(24)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
        .environment(\.theme, theme)
        .onAppear {
            priceText = String(Int(item.askingPrice.rounded()))
            platform = item.posted.first ?? ""
        }
    }

    private var currencySymbol: String {
        let code = item.analysis?.currency ?? "EUR"
        return code == "EUR" ? "€" : code == "GBP" ? "£" : code == "USD" ? "$" : code
    }

    private var parsedPrice: Double? {
        let cleaned = priceText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        guard let value = Double(cleaned), value >= 0, value < 1_000_000 else { return nil }
        return value
    }
}
