import SwiftUI
import SwiftData
import PhotoCore

/// Verkaufs-Fahrplan für ein Teil: Preis festlegen → Inserat einstellen → verkauft → verschickt.
struct SellPlanView: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Bindable var item: ClosetItem

    @State private var soldPriceText = ""
    @State private var showSoldSheet = false
    @State private var copied: String?
    @State private var confirmDelete = false
    /// Neuer Preis für die Nachricht an Interessenten: `nil`, bis der Verkäufer ihn selbst eingestellt hat.
    @State private var dropPrice: Double?
    @State private var dropApplied = false

    var body: some View {
        ZStack {
            if let analysis = item.analysis {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        header(analysis)
                        RoadmapView(steps: steps(analysis))
                        stageContent(analysis)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("plan.broken.title"), message: T("plan.broken.body"))
            }
            // Kein Konfetti (Leitfaden Abschnitt 7): Der Verkauf wird mit Haptik und dem neuen Stand bestätigt.
        }
        .screenBackground()
        // W-12: Liegt noch ein kopierter Text eines anderen Teils in der Zwischenablage, wird sie beim Öffnen geleert.
        .onAppear { HandoverClipboard.enter(owner: clipboardOwner) }
        .navigationTitle(T("plan.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    if item.stage > .valued && item.stage != .done {
                        Button {
                            stepBack()
                        } label: {
                            Label(T("plan.stepBack"), systemImage: "arrow.uturn.backward")
                        }
                    }
                    Button(role: .destructive) {
                        confirmDelete = true
                    } label: {
                        Label(T("plan.delete"), systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel(T("plan.more"))
            }
        }
        .confirmationDialog(T("plan.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("plan.delete"), role: .destructive) {
                context.delete(item)
                try? context.save()
                dismiss()
            }
        }
        .sheet(isPresented: $showSoldSheet) { soldSheet }
        .overlay(alignment: .bottom) {
            if let copied {
                Text(copied)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(.regularMaterial, in: Capsule())
                    .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
                    .padding(.bottom, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: copied)
    }

    // MARK: Kopf

    private func header(_ analysis: ResaleAnalysis) -> some View {
        HStack(spacing: 14) {
            ItemThumb(data: item.photo, size: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text(Selling.safeTitle(of: item)).font(theme.heading(.title3))
                    .fixedSize(horizontal: false, vertical: true)
                Text(headerDetail(analysis))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    private func headerDetail(_ analysis: ResaleAnalysis) -> String {
        let currency = analysis.price.normalized.currency
        if item.stage.isSold {
            return T("plan.header.sold", Money.format(item.soldPrice, currency: currency))
        }
        if showPrice, let entry = Selling.stackPrice(of: item) {
            return T("plan.header.asking", Money.format(entry.price, currency: currency), marketName)
        }
        // Ohne bestätigten Preis: nur die grobe Spanne mit „etwa“, und nur bei eingeschalteter Preisanzeige.
        guard showPrice, analysis.price.normalized.high > 0 else { return marketName }
        return T("plan.header.estimate", Money.range(analysis.price.normalized))
    }

    private var marketName: String {
        Marketplaces.find(item.marketplace)?.name ?? item.marketplace.capitalized
    }

    // MARK: Fahrplan

    private func steps(_ analysis: ResaleAnalysis) -> [RoadmapStep] {
        let stage = item.stage
        func state(_ step: SaleStage) -> RoadmapStep.Status {
            stage > step ? .done : stage == step ? .current : .upcoming
        }
        return [
            RoadmapStep(id: "price", title: T("plan.s1.title"), detail: T("plan.s1.detail"), state: state(.valued)),
            RoadmapStep(id: "list", title: T("plan.s2.title"), detail: T("plan.s2.detail", marketName), state: state(.priced)),
            RoadmapStep(id: "sell", title: T("plan.s3.title"), detail: T("plan.s3.detail"), state: state(.listed)),
            RoadmapStep(id: "ship", title: T("plan.s4.title"), detail: T("plan.s4.detail"), state: state(.sold))
        ]
    }

    @ViewBuilder
    private func stageContent(_ analysis: ResaleAnalysis) -> some View {
        switch item.stage {
        case .valued: priceStep(analysis)
        case .priced: listingStep(analysis)
        case .listed: waitingStep(analysis)
        case .sold: shippingStep
        case .done: doneCard(analysis)
        }
    }

    // MARK: Schritt 1: Preis und Marktplatz

    /// Alle Zahlen dieses Schritts stammen aus der groben Orientierung: Sie stehen nur mit „etwa“ und mit ihrer Herkunft
    /// („nur geschätzt“) da (Nr. 38, W-A1). Zum eigenen Preis wird eine davon erst durch den Tipp auf den Knopf.
    private func priceStep(_ analysis: ResaleAnalysis) -> some View {
        let estimate = Selling.estimate(for: analysis, marketplace: item.marketplace)
        let listing = estimate.listingPrice(for: item.strategy)
        func about(_ value: Double) -> String { T("result.orientation.range", Money.format(value, currency: estimate.currency)) }
        return VStack(alignment: .leading, spacing: 14) {
            SectionHeader(T("plan.where"))
            // Untereinander statt nebeneinander: Name und „etwa …“ bleiben auch bei großer Schrift ganz lesbar (W-A17).
            VStack(spacing: 8) {
                ForEach(Selling.orderedMarkets(analysis)) { quote in
                    let isSelected = quote.marketplace == item.marketplace
                    Button {
                        Haptics.tick()
                        withAnimation(.spring(response: 0.3)) { item.marketplace = quote.marketplace }
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(Marketplaces.find(quote.marketplace)?.name ?? quote.marketplace.capitalized)
                                .font(theme.font(.subheadline, weight: .semibold))
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 8)
                            if showPrice {
                                Text(about(quote.typical))
                                    .font(theme.font(.caption)).monospacedDigit()
                                    .foregroundStyle(isSelected ? theme.onAccent.opacity(0.85) : .secondary)
                            }
                        }
                        .foregroundStyle(isSelected ? theme.onAccent : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 10).padding(.horizontal, 14)
                        .background(
                            isSelected ? theme.actionFill : AnyShapeStyle(Color.secondary.opacity(0.1)),
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            if showPrice {
                Text(T("plan.where.origin")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                SectionHeader(T("plan.howFast"))
                Card {
                    VStack(alignment: .leading, spacing: 14) {
                        // Nur die drei Wörter; die Zahl dazu steht einmal darunter, mit „etwa“.
                        Picker(T("plan.howFast"), selection: Binding(get: { item.strategy }, set: { item.strategy = $0 })) {
                            ForEach(PriceStrategy.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        Text(item.strategy.detail).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Divider()
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("plan.listFor")).font(theme.font(.subheadline, weight: .semibold))
                            Text(about(listing))
                                .font(theme.heading(.title))
                                .monospacedDigit()
                                // Eine geschätzte Zahl steht nie in Akzentfarbe (Leitfaden Stufe B, Messlatte Nr. 38).
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T("plan.listFor.origin")).font(theme.font(.caption)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                Button {
                    Haptics.success()
                    withAnimation(.spring) {
                        item.askingPrice = listing
                        // Bewusst mit einem Tipp gewählt: zählt als eigener Preis, die Herkunft bleibt sichtbar.
                        item.priceOrigin = PriceOrigin.chosen.rawValue
                        item.stage = .priced
                    }
                    save()
                } label: {
                    Text(T("price.step.useMid", Money.format(listing, currency: estimate.currency)))
                        .multilineTextAlignment(.center)
                }
                .buttonStyle(.primary)
            }
            // Eigener Preis oder bewusst ohne Preis: am Teil selbst, dort steht die ganze Preiswahl.
            Text(T("plan.s1.own")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Schritt 2: Inserat

    /// Plattform dieses Teils; unbekannte Kennungen fallen auf Vinted zurück.
    private var platform: ListingPlatform { ListingPlatform(rawValue: item.marketplace) ?? .vinted }
    /// Wem ein hier kopierter Text gehört: diesem Teil und seiner Plattform (W-12).
    private var clipboardOwner: String { Selling.clipboardOwner(itemID: item.id, platform: platform) }

    private func listingStep(_ analysis: ResaleAnalysis) -> some View {
        // Dieselbe Belegregel wie im Stapel: Titel und Text nur aus belegten oder am Teil bestätigten Angaben,
        // Preis nur, wenn er bestätigt ist und die Preisanzeige an ist.
        let draft = Selling.listing(analysis, for: platform, price: Selling.inseratPrice(of: item, showPrice: showPrice),
                                    shipping: Selling.shipping, confirmed: item.confirmedFacts,
                                    parcelLine: Selling.parcelListingLine(Selling.shippingPlan(item.shippingSelection, platform: platform), choice: Selling.shipping))
        return VStack(alignment: .leading, spacing: 14) {
            SectionHeader(T("plan.listing"))
            copyCard(label: T("plan.listing.title"), text: draft.title)
            copyCard(label: T("plan.listing.text"), text: draft.text)
            if showPrice, let entry = Selling.stackPrice(of: item) {
                copyCard(label: T("plan.listing.price"), text: Money.format(entry.price, currency: analysis.price.normalized.currency))
                // W-A2: Einstellpreis und Spielraum zum Handeln, nur aus dem eigenen Preis.
                if let haggle = Selling.haggleText(ownPrice: entry.price, currency: analysis.price.normalized.currency) {
                    Text(haggle).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else if showPrice, Selling.priceUnconfirmed(item) {
                // Nr. 37/38: übernommene Orientierung erst mit einem bewussten Tipp zum eigenen Preis machen, bis dahin nur die Spanne.
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("plan.listing.price")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Text([T("stack.task.setPrice"), Selling.orientationRangeText(of: item).map { T("price.estimated", $0) }].compactMap { $0 }.joined(separator: " · "))
                        .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(Color.openText)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("stackitem.price.choose", Money.format(item.askingPrice, currency: analysis.price.normalized.currency))) {
                        Haptics.tick()
                        item.priceOrigin = PriceOrigin.chosen.rawValue
                        save()
                    }
                    .font(theme.font(.subheadline, weight: .semibold)).tint(theme.accent)
                    Button(T("stackitem.price.none")) {
                        Haptics.tick()
                        Selling.handOverWithoutPrice(item)
                        save()
                    }
                    .font(theme.font(.subheadline, weight: .semibold)).tint(theme.accent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // W-13: Was der Plattform im Inserat fehlt, wird benannt und nicht erfunden; der Verkäufer ergänzt es dort.
            let gaps = Selling.platformGaps(of: item, platform: platform, showPrice: showPrice)
            if !gaps.isEmpty {
                Label(T("stackitem.gap.before", platform.name, Selling.gapText(gaps)), systemImage: "exclamationmark.circle")
                    .font(theme.font(.caption)).foregroundStyle(Color.openText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // W-A9: das Foto, das der Verkäufer für die Übergabe gewählt hat (Standard: das Original).
            if let photo = item.handoverPhoto.flatMap(UIImage.init(data:)), Handover.canSaveToPhotos {
                Button {
                    Task {
                        let saved = await Handover.saveToPhotos([photo])
                        if saved { Haptics.success() } else { Haptics.warning() }
                        showToast(T(saved ? "steps.photoSaved" : "steps.photoFailed"))
                    }
                } label: {
                    Label(T("steps.savePhoto"), systemImage: "square.and.arrow.down")
                }
                .buttonStyle(.secondary)
            }
            Button {
                openURL(platform.sellURL)
            } label: {
                Label(T("plan.open", platform.name), systemImage: "arrow.up.right.square")
            }
            .buttonStyle(.secondary)
            // „Ist eingestellt“ setzt nur der Verkäufer selbst.
            Button {
                Haptics.success()
                withAnimation(.spring) {
                    item.stage = .listed
                    item.listedAt = .now
                    if item.listingReadyAt == nil { item.listingReadyAt = .now }
                }
                save()
            } label: {
                Label(T("plan.s2.action"), systemImage: "checkmark")
            }
            .buttonStyle(.primary)
            Text(T("plan.listing.photos")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func copyCard(label: String, text: String) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        HandoverClipboard.copy(text, owner: clipboardOwner)
                        Haptics.tick()
                        copied = T("plan.copied", label)
                        Task {
                            try? await Task.sleep(nanoseconds: 1_800_000_000)
                            copied = nil
                        }
                    } label: {
                        Label(T("plan.copy"), systemImage: "doc.on.doc")
                            .font(theme.font(.caption, weight: .semibold))
                    }
                    .tint(theme.accent)
                    .accessibilityLabel(T("plan.copy.a11y", label))
                }
                Text(text)
                    .font(theme.font(.body))
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Schritt 3: Warten auf den Verkauf

    private func waitingStep(_ analysis: ResaleAnalysis) -> some View {
        let days = item.listedAt.map { Calendar.current.dateComponents([.day], from: $0, to: .now).day ?? 0 } ?? 0
        let expected = analysis.markets.first { $0.marketplace == item.marketplace }?.sellDays ?? 14
        let estimate = Selling.estimate(for: analysis, marketplace: item.marketplace)
        let suggestion = Selling.priceDropSuggestion(askingPrice: item.askingPrice, floor: estimate.low)
        // Nur ein Betrag, der wirklich unter dem eigenen Preis liegt, darf als „senke auf etwa …“ erscheinen.
        let lower = Selling.priceDropTarget(askingPrice: item.askingPrice, floor: estimate.low)
        return VStack(alignment: .leading, spacing: 14) {
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Label(T("plan.waiting.days", days), systemImage: "clock")
                        .font(theme.font(.headline, weight: .bold))
                    if days > expected, showPrice, let lower {
                        Text(T("plan.waiting.slow", Money.format(lower, currency: estimate.currency)))
                            .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if days > expected {
                        Text(T("plan.waiting.slow.noDrop"))
                            .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text(T("plan.waiting.normal", expected))
                            .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // W-A2: Einstellpreis und Spielraum zum Handeln nur aus dem eigenen Preis. Ohne eigenen Preis steht
                    // nur die grobe Spanne mit „etwa“ und Herkunft da, keine feste Untergrenze (Nr. 38).
                    if showPrice, let haggle = Selling.haggleText(ownPrice: Selling.stackPrice(of: item)?.price, currency: estimate.currency) {
                        Divider()
                        Label(haggle, systemImage: "info.circle")
                            .font(theme.font(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                    } else if showPrice, let range = Selling.orientationRangeText(analysis) {
                        Divider()
                        Label(T("plan.waiting.floor", range), systemImage: "info.circle")
                            .font(theme.font(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            // Fertige Nachricht an Interessenten: erst wenn es länger dauert und ein Preis zum Senken da ist.
            if dropApplied || (days > expected && showPrice && item.askingPrice > 1 && Selling.stackPrice(of: item) != nil) {
                dropCard(suggestion: suggestion, currency: estimate.currency)
            }
            Button {
                // Vorbelegt wird nur ein bestätigter Inseratspreis, nie eine ungeprüfte Orientierung.
                soldPriceText = Selling.stackPrice(of: item).map { String(Int($0.price.rounded())) } ?? ""
                showSoldSheet = true
            } label: {
                Label(T("plan.s3.action"), systemImage: "banknote")
            }
            .buttonStyle(.primary)
            // Dieses Teil wartet jetzt auf einen Käufer: gleich weiter zum nächsten offenen Teil oder zur Kamera.
            NextUpCard(current: item)
        }
    }

    /// Nachricht zur Preissenkung. Der Vorschlag steht nur als „etwa“; in die Nachricht kommt erst der Preis,
    /// den der Verkäufer selbst eingestellt hat (Nr. 37/38).
    private func dropCard(suggestion: Double, currency: String) -> some View {
        let label = T("plan.drop.title")
        let upper = max(1, (item.askingPrice - 1).rounded(.down))
        let start = min(max(suggestion.rounded(), 1), upper)
        let message = Selling.priceDropMessage(title: Selling.safeTitle(of: item), price: dropPrice, currency: currency)
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Spacer()
                    if let message {
                        Button {
                            HandoverClipboard.copy(message, owner: clipboardOwner)
                            Haptics.tick()
                            showToast(T("plan.copied", label))
                        } label: {
                            Label(T("plan.copy"), systemImage: "doc.on.doc")
                                .font(theme.font(.caption, weight: .semibold))
                        }
                        .tint(theme.accent)
                        .accessibilityLabel(T("plan.copy.a11y", label))
                    }
                }
                if !dropApplied {
                    Stepper(value: Binding(get: { dropPrice ?? start }, set: { dropPrice = min(max($0, 1), upper) }), in: 1...upper, step: 1) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("plan.drop.newPrice")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                            Text(dropPrice.map { Money.format($0, currency: currency) } ?? T("plan.drop.suggestion", Money.format(start, currency: currency)))
                                .font(theme.font(.headline, weight: .semibold)).monospacedDigit()
                                .foregroundStyle(dropPrice == nil ? AnyShapeStyle(.secondary) : AnyShapeStyle(.primary))
                        }
                    }
                }
                if let message, let price = dropPrice {
                    Divider()
                    Text(message)
                        .font(theme.font(.body))
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                    if dropApplied {
                        Label(T("plan.drop.applied", Money.format(price, currency: currency)), systemImage: "checkmark.circle.fill")
                            .font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.accent)
                    } else {
                        Button(T("plan.drop.apply", Money.format(price, currency: currency))) {
                            Haptics.success()
                            item.askingPrice = price
                            item.priceOrigin = PriceOrigin.own.rawValue
                            dropApplied = true
                            save()
                        }
                        .font(theme.font(.subheadline, weight: .semibold)).tint(theme.accent)
                    }
                } else {
                    Text(T("plan.drop.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("plan.drop.take", Money.format(start, currency: currency))) {
                        Haptics.tick()
                        dropPrice = start
                    }
                    .font(theme.font(.subheadline, weight: .semibold)).tint(theme.accent)
                }
            }
        }
    }

    private func showToast(_ text: String) {
        copied = text
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            copied = nil
        }
    }

    private var soldSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text(T("sold.question")).font(theme.heading(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(alignment: .firstTextBaseline) {
                    TextField("0", text: $soldPriceText)
                        .keyboardType(.decimalPad)
                        .accessibilityLabel(T("sold.question"))
                        .font(.system(size: 52, weight: .heavy, design: theme.fontDesign))
                        .monospacedDigit()
                    Text(Selling.symbol(for: item.analysis?.price.normalized.currency ?? "EUR"))
                        .font(.system(size: 34, weight: .bold, design: theme.fontDesign)).foregroundStyle(.secondary)
                }
                Text(T("sold.hint")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button(T("sold.confirm")) { markSold() }
                    .buttonStyle(.primary)
                    .disabled(parsedSoldPrice == nil)
            }
            .padding(24)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { showSoldSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
        .environment(\.theme, theme)
    }

    private var parsedSoldPrice: Double? {
        let cleaned = soldPriceText.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        guard let value = Double(cleaned), value >= 0, value < 100_000 else { return nil }
        return value
    }

    private func markSold() {
        guard let price = parsedSoldPrice else { return }
        showSoldSheet = false
        Haptics.success()
        withAnimation(.spring) {
            item.soldPrice = price
            item.soldAt = .now
            item.stage = .sold
        }
        core.notePositiveMoment()
        save()
    }

    // MARK: Schritt 4: Versand

    private var shippingStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("ship.title")).font(theme.font(.headline, weight: .bold))
                    ForEach([T("ship.t1"), T("ship.t2"), T("ship.t3"), T("ship.t4")], id: \.self) { tip in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.circle").foregroundStyle(theme.accent)
                            Text(tip).font(theme.font(.subheadline))
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
            Button {
                Haptics.success()
                withAnimation(.spring) {
                    item.shippedAt = .now
                    item.stage = .done
                }
                save()
            } label: {
                Label(T("plan.s4.action"), systemImage: "shippingbox.fill")
            }
            .buttonStyle(.primary)
        }
    }

    private func doneCard(_ analysis: ResaleAnalysis) -> some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("done.title"), systemImage: "checkmark.seal.fill")
                    .font(theme.heading(.title3))
                Text(T("done.body", Money.format(item.soldPrice, currency: analysis.price.normalized.currency)))
                    .font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
                let estimate = Selling.estimate(for: analysis, marketplace: item.marketplace)
                if item.soldPrice >= estimate.typical {
                    InfoPill(T("done.aboveEstimate"), systemImage: "arrow.up.right", tint: .green)
                }
            }
        }
    }

    // MARK: Speichern

    private func stepBack() {
        guard let previous = SaleStage(rawValue: item.stage.rawValue - 1) else { return }
        withAnimation(.spring) {
            item.stage = previous
            if previous < .sold { item.soldPrice = 0; item.soldAt = nil }
            if previous < .listed { item.listedAt = nil }
        }
        save()
    }

    private func save() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
        Achievements.evaluate(items: all, badges: badges)
    }
}

/// Vorschaubild eines Teils.
struct ItemThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.1)
                    Image(systemName: "hanger").foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size * 1.25)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        // Schmuckbild: Der Name des Teils steht daneben als Text (VoiceOver liest kein namenloses „Bild“).
        .accessibilityHidden(true)
    }
}
