import SwiftUI
import SwiftData
import PhotoCore

/// Verkaufs-Fahrplan für ein Teil: Preis festlegen → Inserat einstellen → verkauft → verschickt.
/// Kaskaden-Prinzip (Messlatte Nr. 41, ein Stammplatz je Funktion): Preis festlegen und Teilen gehören an das Teil im
/// Stapel. Solange das Inserat nicht online ist, zeigt der Fahrplan dafür nur einen Verweis zurück zum Teil. Sein eigener
/// Platz beginnt danach: warten, Preis senken, Verkauf eintragen, verschicken.
struct SellPlanView: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Bindable var item: ClosetItem
    /// WW-0008: aus dem Zeilenmenü „Als verkauft eintragen“ geöffnet: das Blatt „Für wie viel …“ gleich zeigen (einmal).
    var asksSold = false
    @State private var askedSold = false

    @State private var soldPriceText = ""
    @State private var showSoldSheet = false
    /// DA-Z2-0014 (nur neue Oberfläche): Verkaufsplattform und weitere Plattformen im Verkaufs-Blatt.
    @State private var soldOn: Boerse.ID = .vinted
    /// WW-0256: vorgeschlagene Plattform für „Verkauft auf“ (`nil` = aus einer früheren Angabe des Nutzers).
    @State private var suggestedSoldOn: Boerse.ID?
    @State private var stillOnline: [Boerse.ID] = []
    /// WW-0258 (N-2, nur Vorschau „Nach dem Übergeben“): „Andere Börse / nicht angeben“ gewählt.
    @State private var soldOnUnspecified = false
    /// WW-0259 (N-3, nur Vorschau): Rückfrage vor „Verkauf zurücknehmen“.
    @State private var confirmUnsell = false
    @State private var copied: String?
    @State private var confirmDelete = false
    /// Neuer Preis für die Nachricht an Interessenten: `nil`, bis der Verkäufer ihn selbst eingestellt hat.
    @State private var dropPrice: Double?
    @State private var dropApplied = false

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    var body: some View {
        let _ = previewWatch.signature
        ZStack {
            if let analysis = item.analysis {
                ScrollView {
                    VStack(alignment: .leading, spacing: PlanSurface.sectionSpacing(on: NewSurface.isOn)) {
                        if NewSurface.isOn {
                            showcaseHeader(analysis)
                            PlanSteps(steps: steps(analysis))
                        } else {
                            header(analysis)
                            RoadmapView(steps: steps(analysis))
                        }
                        stageContent(analysis)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, PlanSurface.bottomPadding(on: NewSurface.isOn))
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("plan.broken.title"), message: T("plan.broken.body"))
            }
            // Kein Konfetti (Leitfaden Abschnitt 7): Der Verkauf wird mit Haptik und dem neuen Stand bestätigt.
            // „Schaufenster“: Die Ware gleitet einmal kurz hinaus, der Erlös bleibt einen Augenblick stehen.
            if let soldMoment {
                SoldMoment(photo: item.showcasePhoto, title: Selling.safeTitle(of: item),
                           market: Boerse.ID(rawValue: item.soldPlatformRaw).map { Boerse.find($0).name } ?? "",
                           sold: soldMoment.price, currency: item.analysis?.price.normalized.currency ?? "EUR", total: soldMoment.total,
                           shape: ItemShape.of(item.analysis)) { self.soldMoment = nil }
            }
        }
        .pageGround()
        // W-12: Liegt noch ein kopierter Text eines anderen Teils in der Zwischenablage, wird sie beim Öffnen geleert.
        .onAppear {
            HandoverClipboard.enter(owner: clipboardOwner)
            // Nur für die Bildfolgen echter Aufgaben (`-taskShot c-sheet`): Blatt „Für wie viel hast du verkauft?“ mit Betrag.
            if TaskShots.showsSoldSheet, item.stage == .listed, !showSoldSheet {
                soldPriceText = TaskShots.soldPriceText
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showSoldSheet = true }
            }
            // Nur für Belegbilder (`-shotSoldMoment YES`): der Augenblick nach dem Eintragen bleibt stehen.
            if UserDefaults.standard.bool(forKey: "shotSoldMoment") {
                let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
                let before = Selling.periodEarnings(all, period: .month).revenue
                soldMoment = SaleMoment(price: TaskScene.soldPrice, total: SaleTotal(before: before, after: before + TaskScene.soldPrice, currency: "EUR", month: .now))
            }
            // Gleiches Blatt wie der Knopf im Schritt „Warten“, mit demselben vorbelegten Preis.
            if asksSold, !askedSold, item.stage == .listed, !showSoldSheet {
                askedSold = true
                soldPriceText = Selling.stackPrice(of: item).map { Selling.editablePrice($0.price) } ?? ""  // WW-0256: mit Cent
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { showSoldSheet = true }
            }
        }
        .navigationTitle(T("plan.title"))
        .navigationBarTitleDisplayMode(.inline)
        // Unter der Zurück-Taste darf kein Inhalt durchschimmern (Bild 10g, 3.12.).
        .toolbarBackground(.visible, for: .navigationBar)
        .solidTopEdge()
        // Der Augenblick des Verkaufs gehört dem Foto: solange keine Leiste mit Titel.
        .toolbar(soldMoment == nil ? .visible : .hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Group {
                    Menu {
                        if item.stage > .valued && item.stage != .done {
                            // WW-0259 (N-3, nur Vorschau): Bei „verkauft“ heißt der Schritt „Verkauf zurücknehmen“, mit Rückfrage.
                            // Nach „verschickt“ bleibt es wie bisher (Entscheidung 4 des Inhabers steht aus).
                            if SaleHonest.asksBeforeUnsell(stage: item.stage, on: PreviewFlag.after.isOn) {
                                Button {
                                    confirmUnsell = true
                                } label: {
                                    Label(T("plan.unsell"), systemImage: "arrow.uturn.backward")
                                }
                            } else {
                                Button {
                                    stepBack()
                                } label: {
                                    Label(T("plan.stepBack"), systemImage: "arrow.uturn.backward")
                                }
                            }
                        }
                        Button(role: .destructive) {
                            confirmDelete = true
                        } label: {
                            Label(T("plan.delete"), systemImage: "trash")
                        }
                    } label: {
                        // WW-0104: in der neuen Oberfläche mit Wort.
                        if NewSurface.isOn {
                            Label(T("plan.more"), systemImage: "ellipsis.circle").wordedSymbol()
                        } else {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                    .accessibilityLabel(T("plan.more"))
                }
                .barInk()
            }
        }
        .confirmationDialog(T("plan.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("plan.delete"), role: .destructive) {
                Selling.cancelStaleReminder(for: item.id)  // WW-0256
                context.delete(item)
                try? context.save()
                dismiss()
            }
        }
        .confirmationDialog(T("plan.unsell.confirm"), isPresented: $confirmUnsell, titleVisibility: .visible) {
            Button(T("plan.unsell"), role: .destructive) {
                stepBack()
                Announce.sayAfterTransition(T("a11y.unsold"))  // WW-0259: Zurücknehmen wird angesagt
            }
        } message: {
            Text(T("plan.unsell.note"))
        }
        .sheet(isPresented: $showSoldSheet) { soldSheet }
        .overlay(alignment: .bottom) {
            if let copied {
                Text(copied)
                    .font(theme.font(.body, weight: .semibold))
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    // Ohne Schatten (Leitfaden Frage 17): Eine feine Linie hebt die Meldung vom Inhalt ab.
                    .background(SurfaceStyle.current.floating.color, in: Capsule())
                    .overlay { Capsule().strokeBorder(Color.secondary.opacity(0.25), lineWidth: 1) }
                    .padding(.bottom, 16)
                    // „Bewegung reduzieren“ (Leitfaden Frage 24): kein Weg von unten, nur eine kurze Überblendung.
                    .transition(reduceMotion ? AnyTransition.opacity : AnyTransition.move(edge: .bottom).combined(with: .opacity))
            }
        }
        // Leitfaden Stufe C: eigener räumlicher Übergang 0,28 Sekunden, ohne Nachfedern.
        .animation(Motion.spatialAnimation(reduceMotion: reduceMotion), value: copied)
    }

    // MARK: Kopf

    /// Der eben eingetragene Erlös und die Monatssumme mit ihm.
    private struct SaleMoment {
        let price: Double
        let total: SaleTotal
    }
    @State private var soldMoment: SaleMoment?

    /// „Schaufenster“: großes Foto mit Preis bzw. Erlös in der Ecke, darunter Name und Stand.
    private func showcaseHeader(_ analysis: ResaleAnalysis) -> some View {
        let currency = analysis.price.normalized.currency
        let amount: Double? = item.stage.isSold ? (item.soldPrice > 0 ? item.soldPrice : nil) : Selling.stackPrice(of: item)?.price
        let price = amount.map { Money.format($0, currency: currency) }
        let large = dynamicTypeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return VStack(alignment: .leading, spacing: 4) {
            // Verkauft: ganzes Foto, der Erlös neben dem Namen (Regel „Ecke“ wie auf der Startseite).
            PhotoCorner(data: item.showcasePhoto, label: WareTile.cornerLabel(item, price: price), kind: .hero, height: large ? LargePhoto.limit : 260,
                        shape: ItemShape.of(analysis))
                .padding(.horizontal, -4)
            layout {
                Text(Selling.safeTitle(of: item)).font(.title2.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if item.stage.isSold, let price {
                    if !large { Spacer(minLength: 0) }
                    // Der Satz darunter nennt den Betrag schon.
                    Text(price).font(.title2.weight(.light)).lineLimit(1).layoutPriority(1).accessibilityHidden(true)
                }
            }
            .padding(.top, 10).padding(.horizontal, 6)
            Text(headerDetail(analysis)).font(.subheadline).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 6)
        }
        .padding(.horizontal, 4)
    }

    /// „Schaufenster“: Verkauf eintragen auf deckendem Blatt in voller Höhe, der Knopf bleibt unten sichtbar.
    private var showcaseSoldSheet: some View {
        let style = SurfaceStyle.current
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .top) {
                    Text(T("sold.question")).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 12)
                    Button { showSoldSheet = false } label: { RoundIcon(systemImage: "xmark", onPage: true) }.buttonStyle(.plain)
                        .accessibilityLabel(T("common.cancel"))
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        TextField("0", text: $soldPriceText)
                            .keyboardType(.decimalPad)
                            .fixedSize()
                            .accessibilityLabel(T("sold.question"))
                            .accessibilityIdentifier("soldPrice")
                        Text(Selling.symbol(for: currency))
                    }
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(style.primaryText.color)
                    Text(T("sold.hint")).font(.subheadline).foregroundStyle(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    if ItemQuantity.sellsPerPiece(item) {
                        Text(T("sold.perPiece", ItemQuantity.units(of: item))).font(.subheadline).foregroundStyle(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !soldPriceText.isEmpty || PreviewFlag.after.isOn, let problem = SaleHonest.soldPriceProblem(soldPriceText) {
                        Text(problem.text).font(.subheadline).foregroundStyle(style.accentText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("sold.soldOn")).font(.body.weight(.semibold)).accessibilityAddTraits(.isHeader)
                    soldStillOnlineLayout {
                        ForEach(SoldElsewhere.all) { id in
                            ChoiceChip(label: id.name, on: !soldOnOpen && soldOn == id) {
                                let old = soldOn
                                soldOnUnspecified = false
                                soldOn = id
                                if old != id { soldOnChanged(from: old, to: id) }
                            }
                        }
                        if PreviewFlag.after.isOn {
                            ChoiceChip(label: T("sold.soldOn.other"), on: soldOnOpen) { soldOnSelection.wrappedValue = nil }
                        }
                    }
                    if let suggestedSoldOn, soldOn == suggestedSoldOn, !soldOnOpen {
                        Text(T("sold.soldOn.suggested")).font(.subheadline).foregroundStyle(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !SaleHonest.hidesStillOnline(perPiece: ItemQuantity.sellsPerPiece(item), on: PreviewFlag.after.isOn) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("sold.stillOnline")).font(.body.weight(.semibold)).accessibilityAddTraits(.isHeader)
                        soldStillOnlineLayout {
                            let offered: [Boerse.ID] = SoldElsewhere.offered(for: item, chosen: BoerseSetup.load().chosen)
                            ForEach(offered.filter { soldOnOpen || $0 != soldOn }) { platform in
                                ChoiceChip(label: platform.name, on: stillOnline.contains(platform)) {
                                    if stillOnline.contains(platform) { stillOnline.removeAll { $0 == platform } } else { stillOnline.append(platform) }
                                }
                                .accessibilityLabel(T("sold.stillOnline.a11y", platform.name))
                            }
                        }
                        Text(T("sold.stillOnline.hint")).font(.subheadline).foregroundStyle(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .foregroundStyle(style.primaryText.color)
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollDismissesKeyboard(.interactively)
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button { markSold() } label: {
                    ButtonText(parsedSoldPrice.map { T("show.sold.button", Money.format($0, currency: currency, cents: $0 != $0.rounded())) } ?? T("sold.confirm"),
                               short: T("ads.fill"))
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(parsedSoldPrice == nil)
                .accessibilityIdentifier("confirmSale")
            }
        }
    }

    private func header(_ analysis: ResaleAnalysis) -> some View {
        HStack(spacing: 12) {
            ItemThumb(data: item.photo, size: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text(Selling.safeTitle(of: item)).font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(headerDetail(analysis))
                    .font(theme.font(.body))
                    .foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    private func headerDetail(_ analysis: ResaleAnalysis) -> String {
        let currency = analysis.price.normalized.currency
        if item.stage.isSold {
            // WW-0258 (N-2, nur Vorschau): 0 € heißt „verschenkt“, nicht „verkauft für 0 €“.
            if SaleHonest.isGiveaway(soldPrice: item.soldPrice, on: PreviewFlag.after.isOn) { return T("plan.header.given") }
            return T("plan.header.sold", Money.format(item.soldPrice, currency: currency))
        }
        // WW-0267: im neuen Ablauf der eigene Preis auch ohne Preis-Orientierung (wie Übersicht und Zeile).
        if showPrice || NewFlow.isOn, let entry = Selling.stackPrice(of: item) {
            // „Inseriert“ steht erst da, wenn der Verkäufer das Inserat als online bestätigt hat.
            return T(item.stage >= .listed ? "plan.header.asking" : "plan.header.priced", Money.format(entry.price, currency: currency), marketName)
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
        case .done:
            doneCard(analysis)
            // WW-0263 (N4, nur Vorschau „Einnahmen neu“): offene Löschbitten bleiben sichtbar, bis alle abgehakt sind, und es
            // gibt einen Weg weiter (vorher endete der Fahrplan hier ohne Knopf).
            if PreviewFlag.earnings.isOn {
                if SoldElsewhere.openCount(of: item) > 0 { removeElsewhereCard }
                Button { dismiss() } label: {
                    Label(T("done.next"), systemImage: "arrow.uturn.backward")
                }
                .planSecondaryButton()
            }
        }
    }

    // MARK: Schritt 1: Preis und Marktplatz

    /// Alle Zahlen dieses Schritts stammen aus der groben Orientierung: Sie stehen nur mit „etwa“ und mit ihrer Herkunft
    /// („nur geschätzt“) da (Nr. 38, W-A1). Festgelegt wird der Preis nicht hier, sondern am Teil im Stapel (Verweis am Ende).
    private func priceStep(_ analysis: ResaleAnalysis) -> some View {
        let estimate = Selling.estimate(for: analysis, marketplace: item.marketplace)
        let listing = estimate.listingPrice(for: item.strategy)
        func about(_ value: Double) -> String { T("result.orientation.range", Money.format(value, currency: estimate.currency)) }
        return VStack(alignment: .leading, spacing: 12) {
            // Selbst ausgefüllt: keine Schätzung, also auch kein Preis je Marktplatz.
            if !analysis.isOwnEntry {
            SectionHeader(T("plan.where"))
            // Untereinander statt nebeneinander: Name und „etwa …“ bleiben auch bei großer Schrift ganz lesbar (W-A17).
            VStack(spacing: 8) {
                ForEach(Selling.orderedMarkets(analysis)) { quote in
                    let isSelected = quote.marketplace == item.marketplace
                    Button {
                        Haptics.tick()
                        WWMotion.change { item.marketplace = quote.marketplace }
                    } label: {
                        // Auswahl ohne gefüllte Akzentfläche (Leitfaden Frage 14): Haken und Rand zeigen die Wahl,
                        // die vollflächige Farbe bleibt der Haupttaste vorbehalten.
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(isSelected ? theme.accent : Color.secondary)
                                .accessibilityHidden(true)
                            Text(Marketplaces.find(quote.marketplace)?.name ?? quote.marketplace.capitalized)
                                .font(theme.font(.body, weight: .semibold))
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 8)
                            if showPrice {
                                Text(about(quote.typical))
                                    .font(theme.font(.footnote)).monospacedDigit()
                                    .foregroundStyle(Color.quietText)
                            }
                        }
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 12).padding(.horizontal, 16)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                        .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: PlanSurface.rowRadius(on: NewSurface.isOn), style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: PlanSurface.rowRadius(on: NewSurface.isOn), style: .continuous)
                                .strokeBorder(isSelected ? theme.accent : Color.clear, lineWidth: 2)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            if showPrice {
                Text(T("plan.where.origin")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                SectionHeader(T("plan.howFast"))
                PlanCard(padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        // Nur die drei Wörter; die Zahl dazu steht einmal darunter, mit „etwa“.
                        Picker(T("plan.howFast"), selection: Binding(get: { item.strategy }, set: { item.strategy = $0 })) {
                            ForEach(PriceStrategy.allCases) { Text($0.title).tag($0) }
                        }
                        .adaptiveSegments()
                        Text(item.strategy.detail).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                        Divider()
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("plan.listFor")).font(theme.font(.body, weight: .semibold))
                            Text(about(listing))
                                .textRole(.figure)
                                .monospacedDigit()
                                // Eine geschätzte Zahl steht nie in Akzentfarbe (Leitfaden Stufe B, Messlatte Nr. 38).
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T("plan.listFor.origin")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            }
            // Ein Stammplatz: Der Preis wird am Teil im Stapel festgelegt (Karte „Preis“), nicht hier ein zweites Mal.
            referenceCard(T("plan.ref.price"), action: T("plan.ref.price.go"))
        }
    }

    /// Verweis zurück zum Teil im Stapel: Der Fahrplan wird nur von dort geöffnet, „zurück“ führt also genau dorthin.
    private func referenceCard(_ text: String, action: String) -> some View {
        PlanCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(text).font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    dismiss()
                } label: {
                    Label(action, systemImage: "arrow.uturn.backward")
                }
                .planSecondaryButton()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Wertwechsel ohne Nachfedern (Leitfaden Stufe C: Auswahl und Wertwechsel 0,18 Sekunden).
    private static let valueChange: Animation = .easeInOut(duration: 0.18)

    // MARK: Schritt 2: Inserat

    /// Plattform dieses Teils; unbekannte Kennungen fallen auf Vinted zurück.
    private var platform: ListingPlatform { ListingPlatform(rawValue: item.marketplace) ?? .vinted }
    /// Wem ein hier kopierter Text gehört: diesem Teil und seiner Plattform (W-12).
    private var clipboardOwner: String { Selling.clipboardOwner(itemID: item.id, platform: platform) }

    /// Schritt 2 ist nur noch ein Verweis: Titel und Text kopieren, Foto sichern, Plattform öffnen und „Ja, ist online“
    /// stehen am Teil im Stapel (ein Stammplatz je Funktion). Der Fahrplan rückt weiter, sobald das Inserat dort als
    /// online bestätigt ist.
    private func listingStep(_ analysis: ResaleAnalysis) -> some View {
        // W-13: Was der Plattform im Inserat fehlt, wird benannt und nicht erfunden; der Verkäufer ergänzt es dort.
        let gaps = Selling.platformGaps(of: item, platform: platform, showPrice: showPrice)
        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(T("plan.listing"))
            if !gaps.isEmpty {
                Label(T("stackitem.gap.before", platform.name, Selling.gapText(gaps)), systemImage: "exclamationmark.circle")
                    .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            referenceCard(T("plan.ref.share", platform.name), action: T("plan.ref.share.go"))
            Text(T("plan.listing.photos")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Schritt 3: Warten auf den Verkauf

    private func waitingStep(_ analysis: ResaleAnalysis) -> some View {
        let days = item.listedAt.map { Calendar.current.dateComponents([.day], from: $0, to: .now).day ?? 0 } ?? 0
        // WW-0274 (Nr. 38, ab Werk): Die Tageszahl ist eine Schätzung der Auswertung, keine Marktzahl; die Texte sagen das.
        let expected = analysis.markets.first { $0.marketplace == item.marketplace }?.sellDays ?? 14
        let estimate = Selling.estimate(for: analysis, marketplace: item.marketplace)
        let suggestion = Selling.priceDropSuggestion(askingPrice: item.askingPrice, floor: estimate.low)
        // Nur ein Betrag, der wirklich unter dem eigenen Preis liegt, darf als „senke auf etwa …“ erscheinen.
        let lower = Selling.priceDropTarget(askingPrice: item.askingPrice, floor: estimate.low)
        return VStack(alignment: .leading, spacing: 12) {
            PlanCard(padding: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Label(days <= 0 ? T("plan.waiting.today") : (days == 1 ? T("plan.waiting.day") : T("plan.waiting.days", days)), systemImage: "clock")
                        .font(theme.font(.body, weight: .semibold))
                    if analysis.isOwnEntry {
                        // Ohne Auswertung gibt es keine geschätzte Dauer.
                        Text(T("show.waiting.own"))
                            .font(theme.font(.body)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if days > expected, showPrice, let lower {
                        Text(T("plan.waiting.slow", Money.format(lower, currency: estimate.currency)))
                            .font(theme.font(.body)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if days > expected {
                        Text(T("plan.waiting.slow.noDrop"))
                            .font(theme.font(.body)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text(T("plan.waiting.normal", expected))
                            .font(theme.font(.body)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // W-A2: Einstellpreis und Spielraum zum Handeln nur aus dem eigenen Preis. Ohne eigenen Preis steht
                    // nur die grobe Spanne mit „etwa“ und Herkunft da, keine feste Untergrenze (Nr. 38).
                    if showPrice, NewSurface.isOn, let own = Selling.stackPrice(of: item)?.price, let floor = Selling.haggleFloor(ownPrice: own) {
                        Text(T("show.haggle", Money.format(floor, currency: estimate.currency)))
                            .font(theme.font(.body)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else if showPrice, let haggle = Selling.haggleText(ownPrice: Selling.stackPrice(of: item)?.price, currency: estimate.currency) {
                        Divider()
                        Label(haggle, systemImage: "info.circle")
                            .font(theme.font(.body))
                            .fixedSize(horizontal: false, vertical: true)
                    } else if showPrice, let range = Selling.orientationRangeText(analysis) {
                        Divider()
                        Label(T("plan.waiting.floor", range), systemImage: "info.circle")
                            .font(theme.font(.body))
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
                soldPriceText = Selling.stackPrice(of: item).map { Selling.editablePrice($0.price) } ?? ""  // WW-0256: mit Cent
                showSoldSheet = true
            } label: {
                if NewSurface.isOn { ButtonText(T("plan.s3.action"), short: T("ads.fill")) } else { Label(T("plan.s3.action"), systemImage: "banknote") }
            }
            .planPrimaryButton()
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
        return PlanCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(label).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    Spacer()
                    if let message {
                        Button {
                            HandoverClipboard.copy(message, owner: clipboardOwner)
                            Haptics.tick()
                            showToast(T("plan.copied", label))
                        } label: {
                            Label(T("plan.copy"), systemImage: "doc.on.doc")
                                .font(theme.font(.footnote))
                                .tapTarget()
                        }
                        .tint(theme.link)
                        .accessibilityLabel(T("plan.copy.a11y", label))
                    }
                }
                if !dropApplied {
                    Stepper(value: Binding(get: { dropPrice ?? start }, set: { dropPrice = min(max($0, 1), upper) }), in: 1...upper, step: 1) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("plan.drop.newPrice")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            Text(dropPrice.map { Money.format($0, currency: currency) } ?? T("plan.drop.suggestion", Money.format(start, currency: currency)))
                                .font(theme.font(.body, weight: .semibold)).monospacedDigit()
                                .foregroundStyle(dropPrice == nil ? AnyShapeStyle(.secondary) : AnyShapeStyle(.primary))
                        }
                    }
                }
                if let message, let price = dropPrice {
                    Divider()
                    Text(message)
                        .font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                    if dropApplied {
                        Label(T("plan.drop.applied", Money.format(price, currency: currency)), systemImage: "checkmark.circle.fill")
                            .font(theme.font(.footnote)).foregroundStyle(theme.accent)
                    } else {
                        TextButton(T("plan.drop.apply", Money.format(price, currency: currency))) {
                            Haptics.success()
                            item.askingPrice = price
                            item.priceOrigin = PriceOrigin.own.rawValue
                            dropApplied = true
                            save()
                            Announce.say(T("plan.drop.applied", Money.format(price, currency: currency)))  // WW-0153
                        }
                    }
                } else {
                    Text(T("plan.drop.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                    TextButton(T("plan.drop.take", Money.format(start, currency: currency))) {
                        Haptics.tick()
                        dropPrice = start
                    }
                }
            }
        }
    }

    /// WW-0153 (A19): Der kurze Hinweis wird auch angesagt; nach dem Schließen eines Blatts erst nach dem Wechsel.
    private func showToast(_ text: String, afterTransition: Bool = false) {
        if afterTransition { Announce.sayAfterTransition(text) } else { Announce.say(text) }
        copied = text
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            copied = nil
        }
    }

    private var soldContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("sold.question")).font(theme.heading(.largeTitle))
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline) {
                TextField("0", text: $soldPriceText)
                    .keyboardType(.decimalPad)
                    .accessibilityLabel(T("sold.question"))
                    .textRole(.figure)
                    .monospacedDigit()
                Text(Selling.symbol(for: item.analysis?.price.normalized.currency ?? "EUR"))
                    .textRole(.body).foregroundStyle(Color.quietText)
            }
            Text(T("sold.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
            if ItemQuantity.sellsPerPiece(item) {
                Text(T("sold.perPiece", ItemQuantity.units(of: item))).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if NewSurface.isOn { soldPlatformsSection }
            Spacer()
            Button(T("sold.confirm")) { markSold() }
                .planPrimaryButton()
                .disabled(parsedSoldPrice == nil)
            // WW-0258 (N-2, nur Vorschau): Warum der Knopf gesperrt ist, steht darunter.
            if NewSurface.isOn, !PreviewFlag.after.isOn, !soldPriceText.isEmpty, let problem = SaleHonest.soldPriceProblem(soldPriceText) {
                Text(problem.text).font(theme.font(.footnote)).foregroundStyle(Color.openText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if PreviewFlag.after.isOn, let problem = SaleHonest.soldPriceProblem(soldPriceText) {
                Text(problem.text).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var soldSheet: some View {
        Group {
        if NewSurface.isOn {
            showcaseSoldSheet
        } else {
        NavigationStack {
            Group {
                // WW-0063 (nur neue Oberfläche): bei größter Schrift scrollt das Blatt, nichts wird abgeschnitten.
                if NewSurface.isOn {
                    ScrollView { soldContent.padding(24) }
                } else {
                    soldContent.padding(24)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Group {
                        Button(T("common.cancel")) { showSoldSheet = false }
                    }
                    .barInk()
                }
            }
        }
        }
        }
        .presentationDetents(NewSurface.isOn ? [.large] : [.medium]).solidSheet()
        .environment(\.theme, theme)
        .onAppear {
            guard NewSurface.isOn else { return }
            soldOn = SoldElsewhere.suggested(for: item)
            soldOnUnspecified = false
            suggestedSoldOn = SoldElsewhere.isSuggestion(item) ? soldOn : nil
            stillOnline = SoldElsewhere.prefill(of: item, soldOn: soldOn)
        }
    }

    /// Wo verkauft, und auf welchen anderen Plattformen das Teil noch online ist.
    private var soldPlatformsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("sold.soldOn")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            soldOnPicker
            // WW-0256: Die Vorbelegung ist ein Vorschlag (vom Foto bzw. Vinted), keine Angabe des Nutzers; sichtbar sagen.
            if let suggestedSoldOn, soldOn == suggestedSoldOn, !soldOnOpen {
                Text(T("sold.soldOn.suggested")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !SaleHonest.hidesStillOnline(perPiece: ItemQuantity.sellsPerPiece(item), on: PreviewFlag.after.isOn) {
                Text(T("sold.stillOnline")).font(theme.font(.footnote)).foregroundStyle(Color.quietText).padding(.top, 4)
                    .accessibilityAddTraits(.isHeader)
                soldStillOnlineLayout {
                    let offered: [Boerse.ID] = SoldElsewhere.offered(for: item, chosen: BoerseSetup.load().chosen)
                    ForEach(offered.filter { soldOnOpen || $0 != soldOn }) { platform in
                        Toggle(platform.name, isOn: Binding(
                            get: { stillOnline.contains(platform) },
                            set: { on in
                                stillOnline.removeAll { $0 == platform }
                                if on { stillOnline.append(platform) }
                            }
                        ))
                        .toggleStyle(.button)
                        .controlSize(.large)  // WW-0155: Tippfläche
                        .tint(theme.link)
                        .accessibilityLabel(T("sold.stillOnline.a11y", platform.name))
                    }
                }
                if NewSurface.isOn, !SoldElsewhere.listedPlatforms(of: item).isEmpty {
                    Text(T("sold.stillOnline.fromListed")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("sold.stillOnline.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// WW-0258 (N-2): „Andere Börse / nicht angeben“ gilt nur mit der Vorschau.
    private var soldOnOpen: Bool { PreviewFlag.after.isOn && soldOnUnspecified }

    /// WW-0258 (N-2, nur Vorschau): Auswahl mit „Andere Börse / nicht angeben“ (`nil`). Wird diese gewählt, kommt die bisher
    /// gewählte Börse wieder in „Noch online auf“, wenn sie dort eingestellt oder übergeben ist; wird danach eine Börse
    /// gewählt, fällt sie aus „Noch online auf“ heraus (wie beim Umschalten zwischen Börsen).
    private var soldOnSelection: Binding<Boerse.ID?> {
        Binding(
            get: { soldOnUnspecified ? nil : soldOn },
            set: { new in
                if let new {
                    stillOnline.removeAll { $0 == new }
                    soldOnUnspecified = false
                    soldOn = new
                } else {
                    let handed = SoldElsewhere.includesHandedOver ? SoldElsewhere.handedOverPlatforms(of: item) : []
                    let listed = SoldElsewhere.listedPlatforms(of: item) + handed
                    if !soldOnUnspecified, listed.contains(soldOn), !stillOnline.contains(soldOn) { stillOnline.append(soldOn) }
                    soldOnUnspecified = true
                }
            }
        )
    }

    /// Alle Börsen der App als Auswahlmenü.
    @ViewBuilder private var soldOnPicker: some View {
        if PreviewFlag.after.isOn {
            // WW-0258 (N-2): vier Wahlen passen nicht nebeneinander, darum ein Auswahlmenü.
            Picker(T("sold.soldOn"), selection: soldOnSelection) {
                ForEach(SoldElsewhere.all) { Text(verbatim: $0.name).tag(Optional($0)) }
                Text(T("sold.soldOn.other")).tag(Boerse.ID?.none)
            }
            .pickerStyle(.menu)
            .accessibilityLabel(T("sold.soldOn"))
            .onChange(of: soldOn) { old, new in soldOnChanged(from: old, to: new) }
            if soldOnUnspecified {
                Text(T("sold.soldOn.other.note")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            // N6: sieben Börsen passen in keine Segmentleiste, darum immer ein Auswahlmenü.
            Picker(T("sold.soldOn"), selection: $soldOn) {
                ForEach(SoldElsewhere.all) { Text(verbatim: $0.name).tag($0) }
            }
            .pickerStyle(.menu)
            .accessibilityLabel(T("sold.soldOn"))
            .onChange(of: soldOn) { old, new in soldOnChanged(from: old, to: new) }
        }
    }

    /// WW-0075 (nur neue Oberfläche): Häkchen „eingestellt“ bleibt beim Umschalten der Verkaufs-Plattform erhalten.
    private func soldOnChanged(from old: Boerse.ID, to new: Boerse.ID) {
        if NewSurface.isOn {
            // WW-0228: im neuen Ablauf auch nur übergebene Börsen nicht verlieren.
            let handed = SoldElsewhere.includesHandedOver ? SoldElsewhere.handedOverPlatforms(of: item) : []
            stillOnline = SoldElsewhere.switched(online: stillOnline, from: old, to: new,
                                                 listed: SoldElsewhere.listedPlatforms(of: item) + handed)
        } else {
            stillOnline.removeAll { $0 == new }
        }
    }

    /// Knöpfe nebeneinander mit Umbruch, bei größter Schrift untereinander (kein Abschneiden).
    private var soldStillOnlineLayout: AnyLayout {
        SoldElsewhere.stacks(on: NewSurface.isOn, size: dynamicTypeSize)
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(FlowLayout(spacing: 8))
    }

    /// Nach dem Verkauf: die anderen Plattformen, bei denen die Anzeige noch zu löschen ist. Öffnet nur die feste Seite.
    @ViewBuilder private var removeElsewhereCard: some View {
        let others = SoldElsewhere.others(of: item)
        if NewSurface.isOn, !others.isEmpty {
            PlanCard(padding: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("sold.remove.title")).font(theme.font(.body, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(others) { platform in
                        let removed = SoldElsewhere.isRemoved(platform, of: item)
                        soldRemoveLayout {
                            Text(platform.name).font(theme.font(.body))
                            if !SoldElsewhere.stacks(on: NewSurface.isOn, size: dynamicTypeSize) { Spacer() }
                            Button {
                                // Feste Adresse der Plattform, keine Daten darin (`Boerse.ID.sellURL`).
                                Task { await UIApplication.shared.open(platform.sellURL) }
                            } label: {
                                // WW-0260 (N-4, nur Vorschau): ehrlich benannt; die feste Adresse ist nicht „Meine Anzeigen“.
                                Label(PreviewFlag.after.isOn ? T("sold.remove.openPage", platform.name) : T("sold.remove.open"),
                                      systemImage: "arrow.up.forward.app").tapTarget()
                            }
                            .tint(theme.link)
                            .accessibilityLabel(T("sold.remove.open.a11y", platform.name))
                            .accessibilityHint(T("sold.remove.open.hint"))
                            Toggle(T("sold.remove.done"), isOn: Binding(
                                get: { removed },
                                set: { _ in
                                    item.removedPlatformsRaw = SoldElsewhere.toggled(item.removedPlatformsRaw, platform)
                                    save()
                                }
                            ))
                            .toggleStyle(.button)
                            .controlSize(.large)  // WW-0155: Tippfläche
                            .tint(theme.link)
                            .accessibilityLabel(T("sold.remove.done.a11y", platform.name))
                        }
                    }
                    Text(T("sold.remove.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var soldRemoveLayout: AnyLayout {
        SoldElsewhere.stacks(on: NewSurface.isOn, size: dynamicTypeSize)
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout())
    }

    private var parsedSoldPrice: Double? {
        guard let value = Amount.parse(soldPriceText), value < SaleHonest.maxSoldPrice else { return nil }
        return value
    }

    private func markSold() {
        guard let price = parsedSoldPrice else { return }
        showSoldSheet = false
        Haptics.success()
        // DA-Z2-0012: Mehrere Stück, nur eines verkauft: Der Verkauf wird als eigenes Teil abgelegt, der Rest bleibt online.
        // WW-0258 (N-2, nur Vorschau): Das abgespaltene Stück behält die gewählte Börse und seinen Anteil am Einkaufspreis.
        let honest = PreviewFlag.after.isOn
        if ItemQuantity.sellsPerPiece(item), let sold = ItemQuantity.splitSold(
            from: item, price: price, soldPlatformRaw: honest ? (soldOnOpen ? "" : soldOn.rawValue) : nil, sharesPurchase: honest) {
            context.insert(sold)
            core.notePositiveMoment()
            save()
            showToast(T("sold.oneOfMany", ItemQuantity.units(of: item)), afterTransition: true)
            return
        }
        WWMotion.change {
            item.soldPrice = price
            item.soldAt = .now
            item.stage = .sold
            Selling.cancelStaleReminder(for: item.id)  // WW-0256: verkauft, keine „noch kein Käufer“-Mitteilung mehr
            if NewSurface.isOn, soldOnOpen {
                // WW-0258 (N-2): Börse nicht angegeben; alle als „noch online“ gewählten Börsen bleiben in der Löschbitte.
                item.soldPlatformRaw = ""
                item.onlinePlatformsRaw = SoldElsewhere.raw(stillOnline)
                item.removedPlatformsRaw = ""
            } else if NewSurface.isOn {
                item.soldPlatformRaw = soldOn.rawValue
                item.onlinePlatformsRaw = SoldElsewhere.raw(SoldElsewhere.others(online: stillOnline, soldOn: soldOn))
                item.removedPlatformsRaw = ""
            }
        }
        core.notePositiveMoment()
        save()
        if NewSurface.isOn, price > 0 {
            let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
            soldMoment = SaleMoment(price: price, total: SaleTotal.of(all, sold: item))
        }
        if SaleHonest.isGiveaway(soldPrice: price, on: PreviewFlag.after.isOn) {
            Announce.sayAfterTransition(T("a11y.given"))  // WW-0258 (N-2, nur Vorschau): 0 € heißt „verschenkt“
        } else {
            Announce.sayAfterTransition(T("a11y.sold"))  // WW-0153: Blatt schließt, dann die Bestätigung
        }
    }

    // MARK: Schritt 4: Versand

    private var shippingStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            removeElsewhereCard
            PlanCard(padding: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("ship.title")).font(theme.font(.body, weight: .semibold))
                    ForEach([T("ship.t1"), T("ship.t2"), T("ship.t3"), T("ship.t4")], id: \.self) { tip in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.circle").foregroundStyle(theme.accent)
                                .accessibilityHidden(true)
                            Text(tip).font(theme.font(.body))
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
            Button {
                Haptics.success()
                WWMotion.change {
                    item.shippedAt = .now
                    item.stage = .done
                }
                save()
                Announce.say(T("a11y.shipped"))  // WW-0153
            } label: {
                if NewSurface.isOn { ButtonText(T("plan.s4.action"), short: T("stack.task.ship")) } else { Label(T("plan.s4.action"), systemImage: "shippingbox.fill") }
            }
            .planPrimaryButton()
        }
    }

    private func doneCard(_ analysis: ResaleAnalysis) -> some View {
        PlanCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("done.title"), systemImage: "checkmark.seal.fill")
                    .font(theme.font(.body, weight: .semibold))
                // WW-0258 (N-2, nur Vorschau): 0 € heißt „verschenkt“.
                Text(SaleHonest.isGiveaway(soldPrice: item.soldPrice, on: PreviewFlag.after.isOn) ? T("done.body.given")
                     : T("done.body", Money.format(item.soldPrice, currency: analysis.price.normalized.currency)))
                    .font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
                let estimate = Selling.estimate(for: analysis, marketplace: item.marketplace)
                if estimate.typical > 0, item.soldPrice >= estimate.typical {
                    InfoPill(T("done.aboveEstimate"), systemImage: "arrow.up.right", tint: .goodText)
                }
            }
        }
    }

    // MARK: Speichern

    private func stepBack() {
        guard let previous = SaleStage(rawValue: item.stage.rawValue - 1) else { return }
        // Eigene Funktion statt Rumpf im Abschluss: Swift 6.3.3 stürzt sonst beim optimierten Bauen (TestFlight) ab
        // („verification error … OwnershipModelEliminator“ in stepBack, Build 124). Verhalten unverändert.
        // Über WWMotion (dort @inline(never)), nicht withAnimation direkt: WW0055QuietMotionTests verlangt das für diese Datei.
        WWMotion.change { applyStepBack(to: previous) }
        save()
        // WW-0257 (N-1, nur Vorschau): Verkauf zurückgenommen, wieder online: Ladenhüter-Mitteilung neu planen (nur mit dem
        // Schalter im Profil, ab dem Tag „online“).
        if PreviewFlag.after.isOn, previous == .listed { scheduleStaleReminder(item) }
    }

    private func applyStepBack(to previous: SaleStage) {
        item.stage = previous
        if previous < .sold {
            item.soldPrice = 0
            item.soldAt = nil
            // WW-0233 (nur neuer Ablauf): „dort gelöscht“ nach dem Verkauf gilt nicht mehr; wieder übergeben.
            if SoldElsewhere.includesHandedOver { item.reopenRemovedAfterUnsell(now: .now) }
            // WW-0259 (N-3, nur Vorschau): Börse des Verkaufs und „noch online auf“ gehören zum zurückgenommenen Verkauf.
            if PreviewFlag.after.isOn { SaleHonest.clearSale(item) }
        }
        if previous < .listed {
            item.listedAt = nil
            Selling.cancelStaleReminder(for: item.id)  // WW-0256: nicht mehr online
        }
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
    /// WW-0121: im Hintergrund verkleinertes Bild (neue Oberfläche).
    @State private var loaded: UIImage?

    private var shown: UIImage? {
        guard let data else { return nil }
        // WW-0108/0121: in der neuen Oberfläche aus dem Speicher oder im Hintergrund verkleinert, nie im Hauptfaden.
        if NewSurface.isOn { return ThumbCache.cached(for: data, points: size) ?? loaded }
        return UIImage(data: data)
    }

    var body: some View {
        Group {
            if let image = shown {
                Image(uiImage: image).resizable().scaledToFill().accessibilityHidden(true)
            } else {
                ZStack {
                    theme.accent.opacity(0.1)
                    Image(systemName: "hanger").foregroundStyle(theme.accent)
                }
            }
        }
        // Leitfaden Frage 19: ein Ausschnitt für dasselbe Teil überall.
        .frame(width: size, height: size * ItemPhoto.aspect)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        // Schmuckbild: Der Name des Teils steht daneben als Text (VoiceOver liest kein namenloses „Bild“).
        .accessibilityHidden(true)
        .task(id: data.map { ThumbCache.key($0, pixels: size) }) {
            guard NewSurface.isOn, let data else { return }
            loaded = await ThumbCache.load(for: data, points: size)
        }
    }
}
