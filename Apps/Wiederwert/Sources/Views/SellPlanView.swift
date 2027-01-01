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
    @FocusState private var typesSoldPrice: Bool
    /// DA-Z2-0014 (nur neue Oberfläche): Verkaufsplattform und weitere Plattformen im Verkaufs-Blatt.
    @State private var soldOn: Boerse.ID = .vinted
    /// WW-0256: vorgeschlagene Plattform für „Verkauft auf“ (`nil` = aus einer früheren Angabe des Nutzers).
    @State private var suggestedSoldOn: Boerse.ID?
    /// „Andere“ angetippt: alle Börsen der App zur Wahl.
    @State private var showsAllMarkets = false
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
            if NewSurface.isOn {
                showcasePlan
            } else if let analysis = item.analysis {
                ScrollView {
                    VStack(alignment: .leading, spacing: PlanSurface.sectionSpacing(on: NewSurface.isOn)) {
                        header(analysis)
                        RoadmapView(steps: steps(analysis))
                        stageContent(analysis)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, PlanSurface.bottomPadding(on: NewSurface.isOn))
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("plan.broken.title"), message: T("plan.broken.body"))
            }
            // Kein Konfetti (Leitfaden Abschnitt 7): Der Verkauf wird mit Haptik und dem neuen Stand bestätigt.
            // „Schaufenster“: Der Augenblick des Verkaufs deckt die Seite zu, bis der Nutzer weitergeht.
            if let soldMoment {
                SoldMoment(photo: item.showcasePhoto, title: Selling.safeTitle(of: item),
                           market: Boerse.ID(rawValue: item.soldPlatformRaw).map { Boerse.find($0).name } ?? "",
                           sold: soldMoment.price, currency: item.analysis?.price.normalized.currency ?? "EUR", total: soldMoment.total,
                           shape: ItemShape.of(item.analysis)) { WWMotion.change { self.soldMoment = nil } }
                    .transition(.opacity)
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
            if UserDefaults.standard.bool(forKey: "shotSoldMoment") || UserDefaults.standard.bool(forKey: "shotSoldLift") {
                let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
                let before = Selling.periodEarnings(all, period: .month).revenue
                soldMoment = SaleMoment(price: TaskShots.soldPrice, total: SaleTotal(before: before, after: before + TaskShots.soldPrice, currency: "EUR", month: .now))
            }
            // Gleiches Blatt wie der Knopf im Schritt „Warten“, mit demselben vorbelegten Preis.
            if asksSold, !askedSold, Self.canRecordSale(item.stage), !showSoldSheet {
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
        // Die neue Oberfläche zeichnet ihre oberste Zeile selbst.
        .toolbar(NewSurface.isOn ? .hidden : .visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Group {
                    Menu { planMenu } label: {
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
                CutoutStore.shared.forget(item.id)
                Selling.cancelStaleReminder(for: item.id)  // WW-0256
                context.delete(item)
                context.keep()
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
                    .padding(.bottom, NewSurface.isOn ? 96 : 16)
                    // „Bewegung reduzieren“ (Leitfaden Frage 24): kein Weg von unten, nur eine kurze Überblendung.
                    .transition(reduceMotion ? AnyTransition.opacity : AnyTransition.move(edge: .bottom).combined(with: .opacity))
            }
        }
        // Leitfaden Stufe C: eigener räumlicher Übergang 0,28 Sekunden, ohne Nachfedern.
        .animation(Motion.spatialAnimation(reduceMotion: reduceMotion), value: copied)
    }

    /// Handlungen im Menü „…“.
    @ViewBuilder
    private var planMenu: some View {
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
        // „Gelöscht“ nimmt die Zeile weg; hier kommt sie zurück, falls es ein Versehen war.
        if NewSurface.isOn, item.stage.isSold {
            ForEach(SoldElsewhere.others(of: item).filter { SoldElsewhere.isRemoved($0, of: item) }) { platform in
                Button {
                    item.removedPlatformsRaw = SoldElsewhere.toggled(item.removedPlatformsRaw, platform)
                    save()
                } label: { Label(T("sold.stillOnline.a11y", platform.name), systemImage: "arrow.uturn.backward") }
            }
        }
        Button(role: .destructive) {
            confirmDelete = true
        } label: {
            Label(T("plan.delete"), systemImage: "trash")
        }
    }

    // MARK: Kopf

    /// Der eben eingetragene Erlös und die Monatssumme mit ihm.
    private struct SaleMoment {
        let price: Double
        let total: SaleTotal
    }
    @State private var soldMoment: SaleMoment?

    /// „Schaufenster“: Foto mit Preis bzw. Erlös in der Ecke, Name und Stand, Schritte, der Abschnitt zum Stand; ein Knopf fest unten.
    @ViewBuilder
    private var showcasePlan: some View {
        Group {
            if let analysis = item.analysis {
                let large = dynamicTypeSize.isAccessibilitySize
                FoldPage(range: (PhoneSize.isShort ? 150 : 80)...330, ownHeight: large, top: 4) {
                    PhotoCorner(data: item.showcasePhoto, label: cornerAmount(analysis), kind: .hero, height: large ? LargePhoto.limit : nil,
                                shape: ItemShape.of(analysis), sold: item.stage.isSold)
                        .padding(.horizontal, 12)
                } fold: {
                    VStack(alignment: .leading, spacing: 0) {
                        planTitle(analysis)
                        PlanSteps(steps: steps(analysis)).padding(.top, 22)
                        planFold(analysis)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .padding(.bottom, 16)
                } rest: {
                    VStack(alignment: .leading, spacing: 0) { planRest(analysis) }
                        .environment(\.plainCards, true)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) { planButton }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("plan.broken.title"), message: T("plan.broken.body"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .pageBar(T("plan.title"), onBack: { dismiss() }) {
            Menu { planMenu } label: { RoundIcon(systemImage: "ellipsis", onPage: true) }.accessibilityLabel(T("plan.more"))
        }
        .accessibilityHidden(soldMoment != nil)
    }

    /// Verkauft: der Erlös (Orchidee), sonst der eigene Preis.
    private func cornerAmount(_ analysis: ResaleAnalysis) -> String? {
        let amount: Double? = item.stage.isSold ? (item.soldPrice > 0 ? item.soldPrice : nil) : Selling.stackPrice(of: item)?.price
        return amount.map { Money.exact($0, currency: analysis.price.normalized.currency) }
    }

    private func planTitle(_ analysis: ResaleAnalysis) -> some View {
        let sold = item.stage.isSold && item.soldPrice > 0 ? WareLine.soldShort(item) : ""
        return VStack(alignment: .leading, spacing: 2) {
            Text(Selling.safeTitle(of: item)).font(.title2.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(sold.isEmpty ? headerDetail(analysis) : sold).font(.subheadline).foregroundStyle(Color.quietText)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Was zum jetzigen Stand gehört und ohne Rollen zu sehen sein soll.
    @ViewBuilder
    private func planFold(_ analysis: ResaleAnalysis) -> some View {
        switch item.stage {
        case .listed:
            RowLine().padding(.top, 20)
            waitingLines(analysis).padding(.top, 16)
        case .sold:
            if SoldElsewhere.openCount(of: item) > 0 { removeElsewhereCard.padding(.top, 20) }
        case .done:
            RowLine().padding(.top, 20)
            doneCard(analysis).environment(\.plainCards, true).padding(.top, 16)
            // Nach „Ist verschickt“ bleiben offene Löschbitten sichtbar, bis alle abgehakt sind.
            if SoldElsewhere.openCount(of: item) > 0 { removeElsewhereCard.padding(.top, 20) }
        case .valued, .priced:
            EmptyView()
        }
    }

    @ViewBuilder
    private func planRest(_ analysis: ResaleAnalysis) -> some View {
        switch item.stage {
        case .valued: priceStep(analysis).padding(.top, 8)
        case .priced: listingStep(analysis).padding(.top, 8)
        case .listed:
            if showsDrop(analysis) {
                RowLine().padding(.bottom, 16)
                dropCard(suggestion: dropSuggestion(analysis), currency: analysis.price.normalized.currency).padding(.bottom, 20)
            }
            RowLine().padding(.bottom, 12)
            NextUpCard(current: item)
        case .sold:
            VStack(alignment: .leading, spacing: 10) {
                Text(T("ship.title")).font(.body.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                // Nummern statt Haken: Noch ist nichts davon erledigt.
                NumberedLines(lines: [T("ship.t1"), T("ship.t2"), T("ship.t3"), T("ship.t4")], small: true, spacing: 10)
                removeHint.padding(.top, 10)
            }
            .padding(.top, 4)
        case .done:
            removeHint
        }
    }

    /// Was „Öffnen“ tut und was nicht, solange noch etwas zu löschen ist.
    @ViewBuilder
    private var removeHint: some View {
        if SoldElsewhere.openCount(of: item) > 0 {
            Text(T("sold.remove.hint")).font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Der eine Knopf der Seite.
    @ViewBuilder
    private var planButton: some View {
        switch item.stage {
        case .listed:
            BottomArea {
                Button(action: askSold) { ButtonText(T("plan.s3.action"), short: T("ads.fill")) }
                    .planPrimaryButton()
            }
        case .sold:
            BottomArea {
                Button(action: markShipped) { ButtonText(T("plan.s4.action"), short: T("stack.task.ship")) }
                    .planPrimaryButton()
            }
        case .done:
            BottomArea {
                Button { dismiss() } label: { ButtonText(T("done.next")) }.planPrimaryButton()
            }
        case .valued, .priced:
            EmptyView()
        }
    }

    private func dropSuggestion(_ analysis: ResaleAnalysis) -> Double {
        Selling.priceDropSuggestion(askingPrice: item.askingPrice, floor: Selling.estimate(for: analysis, marketplace: item.marketplace).low)
    }

    private func daysOnline() -> Int { item.listedAt.map { Calendar.app.dateComponents([.day], from: $0, to: .now).day ?? 0 } ?? 0 }
    private func expectedDays(_ analysis: ResaleAnalysis) -> Int { analysis.markets.first { $0.marketplace == item.marketplace }?.sellDays ?? 14 }

    private func showsDrop(_ analysis: ResaleAnalysis) -> Bool {
        dropApplied || (daysOnline() > expectedDays(analysis) && showPrice && item.askingPrice > 1 && Selling.stackPrice(of: item) != nil)
    }

    /// „Seit heute im Verkauf“ und was das heißt, ohne Kasten.
    private func waitingLines(_ analysis: ResaleAnalysis) -> some View {
        let days = daysOnline(), expected = expectedDays(analysis)
        let estimate = Selling.estimate(for: analysis, marketplace: item.marketplace)
        let lower = Selling.priceDropTarget(askingPrice: item.askingPrice, floor: estimate.low)
        let state: String
        if analysis.isOwnEntry {
            state = T("show.waiting.own")
        } else if days > expected {
            state = showPrice && lower != nil ? T("plan.waiting.slow", Money.exact(lower ?? 0, currency: estimate.currency)) : T("plan.waiting.slow.noDrop")
        } else {
            state = T("plan.waiting.normal", expected)
        }
        var haggle: String?
        if showPrice, let own = Selling.stackPrice(of: item)?.price {
            haggle = Selling.haggleFloor(ownPrice: own).map { T("show.haggle", Money.exact($0, currency: estimate.currency)) }
        } else if showPrice {
            haggle = Selling.orientationRangeText(analysis).map { T("plan.waiting.floor", $0) }
        }
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 4) {
            Text(days <= 0 ? T("plan.waiting.today") : (days == 1 ? T("plan.waiting.day") : T("plan.waiting.days", days)))
                .font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(state).font(.subheadline).foregroundStyle(style.secondaryText.color)
            if let haggle { Text(haggle).font(.subheadline).foregroundStyle(style.primaryText.color).padding(.top, 4) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Betrag zum Tippen: in der Ecke des Fotos, ohne Foto groß links.
    private var soldEntry: CornerEntry {
        CornerEntry(field: AnyView(
            TextField("0", text: $soldPriceText)
                .keyboardType(.decimalPad)
                .focused($typesSoldPrice)
                .accessibilityLabel(T("sold.question"))
                .accessibilityIdentifier("soldPrice")
        ), symbol: Selling.symbol(for: item.analysis?.price.normalized.currency ?? "EUR"), onTap: { typesSoldPrice = true })
    }

    /// „Schaufenster“: Verkauf eintragen auf deckendem Blatt in voller Höhe, der Knopf bleibt unten sichtbar.
    private var showcaseSoldSheet: some View {
        let style = SurfaceStyle.current
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Balanced {
                        Text(T("sold.question")).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 12)
                    Button { showSoldSheet = false } label: { RoundIcon(systemImage: "xmark", onPage: true) }.buttonStyle(.plain)
                        .accessibilityLabel(T("common.cancel"))
                }
                .padding(.horizontal, 20)
                if let photo = item.showcasePhoto {
                    PhotoCorner(data: photo, label: CornerEntry.label(soldPriceText, symbol: soldEntry.symbol), kind: .sale,
                                height: dynamicTypeSize.isAccessibilitySize ? 160 : PhoneSize.isShort ? 150 : 190, shape: ItemShape.of(item.analysis),
                                note: T("result.ownPrice.change"), editable: true, entry: soldEntry)
                        .padding(.horizontal, 12).padding(.top, 12)
                } else {
                    AmountEntry(entry: soldEntry, size: 56)
                        .frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
                        .contentShape(Rectangle())
                        .onTapGesture { typesSoldPrice = true }
                        .padding(.horizontal, 20)
                }
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        // Ist der Betrag nicht lesbar, steht das statt des Hinweises da.
                        if !soldPriceText.isEmpty || PreviewFlag.after.isOn, let problem = SaleHonest.soldPriceProblem(soldPriceText) {
                            Text(problem.text).foregroundStyle(style.accentText.color)
                        } else {
                            Text(T("sold.hint")).foregroundStyle(style.secondaryText.color)
                        }
                        if ItemQuantity.sellsPerPiece(item) {
                            Text(T("sold.perPiece", ItemQuantity.units(of: item))).foregroundStyle(style.secondaryText.color)
                        }
                    }
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                    soldPlaces
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 16)
            }
            .padding(.top, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollIndicatorsFlash(onAppear: true)
        .scrollDismissesKeyboard(.interactively)
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                Button { markSold() } label: {
                    ButtonText(parsedSoldPrice.map { T("show.sold.button", Money.exact($0, currency: currency)) } ?? T("sold.confirm"),
                               short: T("ads.fill"))
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(parsedSoldPrice == nil)
                .accessibilityIdentifier("confirmSale")
            }
        }
        .task {
            // Der Betrag ist vorbelegt, der Cursor steht darin (nicht auf den Belegbildern, dort verdeckte die Tastatur die Seite).
            guard !UserDefaults.standard.bool(forKey: "seedDemo") else { return }
            try? await Task.sleep(for: .milliseconds(500))
            typesSoldPrice = true
        }
    }

    /// „Verkauft auf“ (die Börsen dieses Teils und des Profils, „Andere“ zeigt den Rest) und die Frage, wo es noch online ist.
    @ViewBuilder
    private var soldPlaces: some View {
        let style = SurfaceStyle.current
        let offered: [Boerse.ID] = SoldElsewhere.offered(for: item, chosen: BoerseSetup.load().chosen)
        let near = SoldElsewhere.near(offered, soldOn: soldOn, all: showsAllMarkets)
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("sold.soldOn")).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                // Die Vorbelegung ist ein Vorschlag, keine Angabe des Nutzers (WW-0256).
                if let suggestedSoldOn, soldOn == suggestedSoldOn, !soldOnOpen {
                    Text(T("result.tag.suggested")).font(.subheadline).foregroundStyle(style.secondaryText.color)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            ChipFlow {
                ForEach(near) { id in
                    ChoiceChip(label: id.name, on: !soldOnOpen && soldOn == id) {
                        let old = soldOn
                        soldOnUnspecified = false
                        soldOn = id
                        if old != id { soldOnChanged(from: old, to: id) }
                    }
                }
                if near.count < SoldElsewhere.all.count {
                    ChoiceChip(label: T("sold.soldOn.more")) { WWMotion.change { showsAllMarkets = true } }
                        .accessibilityIdentifier("soldOnMore")
                }
                if PreviewFlag.after.isOn {
                    ChoiceChip(label: T("sold.soldOn.other"), on: soldOnOpen) { soldOnSelection.wrappedValue = nil }
                }
            }
        }
        let others = offered.filter { soldOnOpen || $0 != soldOn }
        if !others.isEmpty, !SaleHonest.hidesStillOnline(perPiece: ItemQuantity.sellsPerPiece(item), on: PreviewFlag.after.isOn) {
            VStack(alignment: .leading, spacing: 9) {
                // Eine Frage: Ob es dort steht, sagt nur der Nutzer. Gewähltes trägt einen Haken.
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("sold.stillOnline.ask")).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color).accessibilityAddTraits(.isHeader)
                    Text(T("sold.stillOnline.tap")).font(.subheadline).foregroundStyle(style.secondaryText.color)
                }
                .fixedSize(horizontal: false, vertical: true)
                ChipFlow {
                    ForEach(others) { platform in
                        ChoiceChip(label: platform.name, on: stillOnline.contains(platform), check: true) {
                            if stillOnline.contains(platform) { stillOnline.removeAll { $0 == platform } } else { stillOnline.append(platform) }
                        }
                        .accessibilityLabel(T("sold.stillOnline.a11y", platform.name))
                    }
                }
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
            return T("plan.header.sold", Money.exact(item.soldPrice, currency: currency))
        }
        // WW-0267: im neuen Ablauf der eigene Preis auch ohne Preis-Orientierung (wie Übersicht und Zeile).
        if showPrice || NewFlow.isOn, let entry = Selling.stackPrice(of: item) {
            // „Inseriert“ steht erst da, wenn der Verkäufer das Inserat als online bestätigt hat.
            return T(item.stage >= .listed ? "plan.header.asking" : "plan.header.priced", Money.exact(entry.price, currency: currency), marketName)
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
        let days = item.listedAt.map { Calendar.app.dateComponents([.day], from: $0, to: .now).day ?? 0 } ?? 0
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
                    if showPrice, let haggle = Selling.haggleText(ownPrice: Selling.stackPrice(of: item)?.price, currency: estimate.currency) {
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
            Button(action: askSold) { Label(T("plan.s3.action"), systemImage: "banknote") }
            .planPrimaryButton()
            // Dieses Teil wartet jetzt auf einen Käufer: gleich weiter zum nächsten offenen Teil oder zur Kamera.
            NextUpCard(current: item)
        }
    }

    private func askSold() {
        // Vorbelegt wird nur ein bestätigter Inseratspreis, nie eine ungeprüfte Orientierung.
        soldPriceText = Selling.stackPrice(of: item).map { Selling.editablePrice($0.price) } ?? ""  // WW-0256: mit Cent
        showSoldSheet = true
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
            showsAllMarkets = false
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
            let style = SurfaceStyle.current
            VStack(alignment: .leading, spacing: 4) {
                Text(T("sold.remove.title")).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                ForEach(others.filter { !SoldElsewhere.isRemoved($0, of: item) }) { platform in
                    soldRemoveLayout {
                        Text(platform.name).font(.body).foregroundStyle(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                        if !SoldElsewhere.stacks(on: NewSurface.isOn, size: dynamicTypeSize) { Spacer(minLength: 0) }
                        QuietPill(label: T("sold.remove.open"), spoken: T("sold.remove.open.a11y", platform.name)) {
                            // Feste Adresse der Plattform, keine Daten darin (`Boerse.ID.sellURL`).
                            Task { await UIApplication.shared.open(platform.sellURL) }
                        }
                        .accessibilityHint(T("sold.remove.open.hint"))
                        // Gelöscht hat der Nutzer dort selbst; der Tipp nimmt nur die Zeile weg.
                        QuietPill(label: T("sold.remove.done"), spoken: T("sold.remove.done.a11y", platform.name)) {
                            WWMotion.change { item.removedPlatformsRaw = SoldElsewhere.toggled(item.removedPlatformsRaw, platform) }
                            save()
                        }
                        .accessibilityIdentifier("removed." + platform.rawValue)
                    }
                    .frame(minHeight: 44)
                }
            }
        }
    }

    private var soldRemoveLayout: AnyLayout {
        SoldElsewhere.stacks(on: NewSurface.isOn, size: dynamicTypeSize)
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
    }

    private var parsedSoldPrice: Double? {
        guard let value = Amount.parse(soldPriceText), value < SaleHonest.maxSoldPrice else { return nil }
        return value
    }

    /// Verkaufen lässt sich jedes Teil, das noch nicht verkauft ist, auch wenn es laut Nutzer nirgends online ist (P3).
    static func canRecordSale(_ stage: SaleStage) -> Bool { stage < .sold }

    private func markSold() {
        // Doppeltippen, während das Blatt schon zugeht: Sonst wäre bei zwei Stück auch das zweite verkauft.
        guard showSoldSheet, let price = parsedSoldPrice else { return }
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
        } else if NewSurface.isOn, price > 0 {
            Announce.sayAfterTransition(T("plan.header.sold", Money.exact(price, currency: item.analysis?.price.normalized.currency ?? "EUR")))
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
            Button(action: markShipped) { Label(T("plan.s4.action"), systemImage: "shippingbox.fill") }
            .planPrimaryButton()
        }
    }

    private func markShipped() {
        Haptics.success()
        WWMotion.change {
            item.shippedAt = .now
            item.stage = .done
        }
        save()
        Announce.say(T("a11y.shipped"))  // WW-0153
    }

    private func doneCard(_ analysis: ResaleAnalysis) -> some View {
        PlanCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("done.title"), systemImage: "checkmark.seal.fill")
                    .font(theme.font(.body, weight: .semibold))
                // WW-0258 (N-2, nur Vorschau): 0 € heißt „verschenkt“.
                Text(SaleHonest.isGiveaway(soldPrice: item.soldPrice, on: PreviewFlag.after.isOn) ? T("done.body.given")
                     : T("done.body", Money.exact(item.soldPrice, currency: analysis.price.normalized.currency)))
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
        guard let previous = Self.previousStage(of: item) else { return }
        // Eigene Funktion statt Rumpf im Abschluss: Swift 6.3.3 stürzt sonst beim optimierten Bauen (TestFlight) ab
        // („verification error … OwnershipModelEliminator“ in stepBack, Build 124). Verhalten unverändert.
        // Über WWMotion (dort @inline(never)), nicht withAnimation direkt: WW0055QuietMotionTests verlangt das für diese Datei.
        WWMotion.change { applyStepBack(to: previous) }
        save()
        // WW-0257 (N-1, nur Vorschau): Verkauf zurückgenommen, wieder online: Ladenhüter-Mitteilung neu planen (nur mit dem
        // Schalter im Profil, ab dem Tag „online“).
        if PreviewFlag.after.isOn, previous == .listed { scheduleStaleReminder(item) }
    }

    /// Eine Stufe zurück. Ein Verkauf ohne „online“ führt dorthin zurück, wo das Teil vorher stand, statt es online zu nennen (P3).
    static func previousStage(of item: ClosetItem) -> SaleStage? {
        guard let previous = SaleStage(rawValue: item.stage.rawValue - 1) else { return nil }
        let neverOnline = NewSurface.isOn && item.stage == .sold && item.listedAt == nil && !Video12Offer.isOnlineSomewhere(item)
        return neverOnline ? .priced : previous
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
        context.keep()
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
