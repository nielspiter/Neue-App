import SwiftUI
import SwiftData
import PhotoCore

/// Eine Karte der Sammlung: groß das Bild, darunter Ausgabe und Preis mit Quelle, dann Zustand und die vier Noten; beim Rollen das
/// eigene Exemplar und Grading. Bild und Noten führen zur Nahansicht, nur dort stehen die vier Randmaße.
struct CardDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(BadgeStore.self) private var badges
    @Bindable var card: CollectedCard
    /// Karte entfernt; wer sie noch in der Hand hat, räumt auf.
    var onDeleted: () -> Void = {}

    @State private var loadingLive = false
    /// Eine Abfrage läuft schon; sie fragt von selbst noch einmal, wenn sich die Angaben währenddessen ändern.
    @State private var isAsking = false
    @State private var isOffline = false
    @State private var image: UIImage?
    @State private var corners: [UIImage] = []
    @State private var inspected: InspectionPart?
    @State private var showListing = false
    @State private var showEdit = false
    @State private var showDoubt = false

    static let storages = ["binder", "sleeve", "toploader", "graded"]

    var body: some View {
        Group {
            if let analysis = card.analysis {
                if card.identityConfirmed {
                    content(analysis)
                } else {
                    EditionPage(options: EditionOption.cards(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }),
                                photo: image, confidence: Confidence(analysis.identificationConfidence), onFix: { showEdit = true })
                        .navigationTitle(T("choose.navTitle"))
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body")).kwScreen()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Solange die Ausgabe offen ist, gibt es nur diese eine Frage; im Menü steht dann nur das Entfernen.
            if card.identityConfirmed || card.analysis == nil {
                ToolbarItem(placement: .topBarTrailing) { star }
                // Zwei einzelne runde Knöpfe statt einer gemeinsamen Kapsel.
                if #available(iOS 26.0, *) { ToolbarSpacer(.fixed, placement: .topBarTrailing) }
            }
            ToolbarItem(placement: .topBarTrailing) { menu }
        }
        .navigationDestination(item: $inspected) { part in
            if let analysis = card.analysis {
                InspectionPage(image: image, name: card.name, isCut: card.largePhoto != nil, corners: corners, condition: analysis.condition,
                               guides: card.centering, part: part, onMeasure: { measured in
                    card.centering = measured
                    save()
                }, analysis: analysis, onEdit: { apply($0) }) { menu }
            }
        }
        .sheet(isPresented: $showListing) { SingleListingSheet(card: card) }
        .sheet(isPresented: $showDoubt) {
            DoubtSheet { date in
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { card.checkedAt = date }
                save()
            }
        }
        .sheet(isPresented: $showEdit) {
            if let analysis = card.analysis {
                CardEditSheet(analysis: analysis) { apply($0) }
            }
        }
        .task {
            image = (card.largePhoto ?? card.photo).flatMap { UIImage(data: $0) }
            corners = card.cornerPhotos.compactMap { UIImage(data: $0) }
            if inspected == nil, let part = ScreenshotSupport.inspectionPart { inspected = part }
            if Valuation.isStale(card.marketTriedAt ?? card.marketCheckedAt) { await refresh() }
        }
    }

    private var star: some View {
        KWBarButton(symbol: starSymbol, label: starLabel, action: toggleFavorite)
    }

    private var starSymbol: String { card.isFavorite ? "star.fill" : "star" }
    private var starLabel: String { T(card.isFavorite ? "detail.unfavorite" : "detail.favorite") }

    private func toggleFavorite() {
        Haptics.tick()
        card.isFavorite.toggle()
        save()
    }

    private func apply(_ changed: CardAnalysis) {
        card.update(to: changed)
        save()
        Task { await refresh() }
    }

    private var menu: some View {
        Menu {
            // In der Nahansicht steht der Stern hier, damit der Titel mittig sitzt.
            if inspected != nil {
                Button(action: toggleFavorite) { Label(starLabel, systemImage: starSymbol) }
            }
            if card.identityConfirmed, card.analysis != nil {
                Button { fromHere { showEdit = true } } label: { Label(T("fix.title"), systemImage: "pencil") }
            }
            Button(role: .destructive) { fromHere { remove() } } label: { Label(T("detail.delete"), systemImage: "trash") }
        } label: {
            KWBarSymbol(name: "ellipsis")
        }
        .accessibilityLabel(T("detail.more"))
    }

    /// Blätter gehören zu dieser Seite: Ist die Nahansicht offen, schließt sie sich zuerst.
    private func fromHere(_ action: @escaping () -> Void) {
        guard inspected != nil else {
            action()
            return
        }
        inspected = nil
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            action()
        }
    }

    private func content(_ analysis: CardAnalysis) -> some View {
        KWPage(top: 0) {
            KWFirstScreen(sizes: [240, 228, 216, 204, 192, 180, 162, 148, 134, 118, 102, 88, 74], next: "more", isNextQuiet: true) { width in
                first(analysis, width: width)
            }
            more(analysis).id("more")
        } dock: {
            // Solange ein eigener Preis fraglich ist, geht es nur darum; danach steht hier wieder „Karte verkaufen“. Ist die Echtheit offen,
            // führt der Hauptknopf zur Prüfung, Verkaufen bleibt leise darunter.
            if openPrice == nil {
                if !card.hasDoubt {
                    Button(T("listing.button")) { showListing = true }.buttonStyle(.kwFilled)
                } else if typeSize.isAccessibilitySize {
                    Button(T("listing.button")) { showListing = true }.buttonStyle(.kwSoft)
                } else {
                    VStack(spacing: 0) {
                        Button(T("doubt.how")) { showDoubt = true }.buttonStyle(.kwFilled)
                        Button(T("listing.button")) { showListing = true }.buttonStyle(.kwCenteredLink)
                    }
                }
            } else if !typeSize.isAccessibilitySize {
                priceQuestion
            }
        }
    }

    /// Karte, Preis und Zustand: alles, was ohne Rollen zu sehen ist.
    @ViewBuilder
    private func first(_ analysis: CardAnalysis, width: CGFloat) -> some View {
        CardHeader(image: image, name: card.name, parts: analysis.card.parts, width: width,
                   gap: 14, onPicture: closerLook(analysis))
        if SureLine.isUrgent(sure(analysis)) { SureLine(confidence: sure(analysis).confidence, isOwn: sure(analysis).isOwn) }
        // Vor dem Preis: Ist die Karte nicht echt, gilt er nicht.
        if card.hasDoubt { doubt(analysis).padding(.top, 14) }
        PriceBlock(basis: card.priceBasis, currency: card.currencyCode, isLoading: loadingLive, isWorn: !analysis.condition.isLikeNew,
                   unknownText: UnknownPrice.text(analysis, currency: card.currencyCode, search: search), size: card.hasDoubt ? 44 : 64,
                   soldURL: card.hasDoubt ? nil : Valuation.soldItemsURL(analysis),
                   isOtherLanguage: Valuation.languageCaveat(analysis.card) != nil,
                   onRetry: isOffline ? { Task { await refresh() } } : nil)
            .padding(.top, card.hasDoubt ? 22 : card.priceBasis.isProven ? 18 : 12)
        // Beim Marktpreis steht der Weg zu den Verkäufen unter der Quelle, ohne Preis ist er hier der nächste Schritt.
        if !card.priceBasis.isProven, !loadingLive {
            if let url = Valuation.soldItemsURL(analysis) { SoldItemsLink(title: T("sold.cards"), url: url) }
            KWJump(title: T("coin.price.add"), target: "own")
        }
        // In sehr großer Schrift rollt der Fuß mit; dort steht die Frage gleich hier.
        if typeSize.isAccessibilitySize { priceQuestion.padding(.top, 12) }
        // Oben der Preis mit seiner Quelle, unter der Linie der eigene Zustand. Mit Warnung folgt er unter „Mehr“, sonst bliebe die Karte winzig.
        if !card.hasDoubt {
            KWHairline().padding(.top, 6).padding(.bottom, 8)
            conditionBlock(analysis)
        }
    }

    /// Die Warnung. Der Knopf zur Prüfung steht im festen Fuß; rollt der mit oder fragt er gerade nach dem Preis, steht der Weg gleich hier.
    private func doubt(_ analysis: CardAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            AuthenticityNote(authenticity: analysis.authenticity, isShort: true)
            if openPrice != nil {
                Button(T("doubt.how")) { showDoubt = true }.buttonStyle(.kwSoft)
            } else if typeSize.isAccessibilitySize {
                Button(T("doubt.how")) { showDoubt = true }.buttonStyle(.kwFilled)
            }
        }
    }

    private var search: UnknownPrice.Search { UnknownPrice.Search(triedAt: card.marketTriedAt ?? card.marketCheckedAt, isOffline: isOffline, isShared: card.marketIsShared == true) }

    private func sure(_ analysis: CardAnalysis) -> (confidence: Confidence, isOwn: Bool) {
        (Confidence(analysis.identificationConfidence), analysis.confirmedByUser == true)
    }

    /// „Laut Besitzer geprüft am …“ unter „Mehr“; solange die Echtheit offen ist, steht oben `doubt`.
    private func authenticity(_ analysis: CardAnalysis) -> some View {
        AuthenticityState(authenticity: analysis.authenticity, checkedAt: card.checkedAt) { date in
            card.checkedAt = date
            save()
        }
    }

    /// Nach einer Änderung von Ausgabe oder Zustand: Gilt der eigene Preis noch? Bis zur Antwort bleibt er stehen. Eine Frage nach der anderen.
    private var openPrice: ReferenceWritableKeyPath<CollectedCard, UserPrice>? {
        let state = card.priceState
        if card.own.isOpen(for: state) { return \CollectedCard.own }
        // Den Preis mit Note gibt es auf dieser Seite nur bei Karten, die noch keine Note haben.
        if card.storage != "graded", card.graded.isOpen(for: state) { return \CollectedCard.graded }
        return nil
    }

    @ViewBuilder
    private var priceQuestion: some View {
        if let price = openPrice {
            let amount = valueText(card[keyPath: price].value, currency: card.currencyCode)
            PriceQuestion(text: T(price == \CollectedCard.own ? "keep.own" : "keep.graded", amount), amount: amount) { answer(price, keeps: $0) }
        }
    }

    private func answer(_ price: ReferenceWritableKeyPath<CollectedCard, UserPrice>, keeps: Bool) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            if keeps { card[keyPath: price].keep(for: card.priceState) } else { card[keyPath: price].remove() }
        }
        save()
    }

    /// Zustand, darunter die vier Noten („8 von 10“). Dass er nicht im Preis steckt, steht oben direkt an der Zahl.
    private func conditionBlock(_ analysis: CardAnalysis) -> some View {
        let showsScores = Self.scoresOnTop(analysis.condition, hasDoubt: card.hasDoubt)
        // Das selbst gemessene Verhältnis steht in der Zeile über den Noten, nicht als fünfte Angabe darunter.
        let measured = showsScores && !typeSize.isAccessibilitySize ? InspectionScores.ratio(.centering, card.centering) : nil
        return VStack(alignment: .leading, spacing: 0) {
            // In großer Schrift stehen die Noten als Satz da: Vier Zeilen schöben alles andere weg.
            ConditionRow(condition: analysis.condition, showsScores: showsScores || typeSize.isAccessibilitySize,
                         measured: measured.map { InspectionPart.centering.title + "\u{00A0}" + $0 },
                         onInspect: { inspect(analysis) }, onEdit: { showEdit = true })
            if showsScores, !typeSize.isAccessibilitySize {
                InspectionScores(condition: analysis.condition, guides: card.centering, isLeading: true, showsRatio: false) { inspected = $0 }
                    .padding(.top, 6)
            }
        }
    }

    /// Die vier Noten stammen vom Foto. Hat der Nutzer den Zustand selbst eingestellt oder ist die Echtheit offen, stehen sie unter „Mehr“.
    static func scoresOnTop(_ condition: CardCondition, hasDoubt: Bool) -> Bool { condition.hasScores && condition.isOwn != true && !hasDoubt }

    /// Nahansicht und Noten gibt es nur mit Foto; sonst führt die Zustandszeile zum Ändern.
    private func inspect(_ analysis: CardAnalysis) {
        if analysis.condition.hasScores { inspected = InspectionPart.weakest(analysis.condition) } else { showEdit = true }
    }

    private func closerLook(_ analysis: CardAnalysis) -> (() -> Void)? {
        guard analysis.condition.hasScores else { return nil }
        return { inspected = .surface }
    }

    static func isMarket(_ basis: Valuation.PriceBasis) -> Bool {
        if case .market = basis { return true }
        return false
    }

    /// Alles Weitere folgt beim Rollen.
    private func more(_ analysis: CardAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            if card.hasDoubt { conditionBlock(analysis) }
            if analysis.condition.hasScores {
                if !Self.scoresOnTop(analysis.condition, hasDoubt: card.hasDoubt) {
                    PhotoScores(condition: analysis.condition, guides: card.centering) { inspected = $0 }
                }
                ConditionNotes(condition: analysis.condition)
            }
            if !SureLine.isUrgent(sure(analysis)) { SureLine(confidence: sure(analysis).confidence, isOwn: sure(analysis).isOwn) }
            if analysis.authenticity.concerns, !card.hasDoubt { authenticity(analysis) }
            PriceNotes(basis: card.priceBasis, currency: card.currencyCode, quantity: card.quantity,
                       languageCaveat: Valuation.languageCaveat(analysis.card), alsoMarket: card.liveQuote,
                       tip: Valuation.tip(for: card))
            // Beim Marktpreis steht der Weg zu den Verkäufen schon oben, außer über ihm steht die Warnung.
            if card.priceBasis.isProven, card.hasDoubt || !Self.isMarket(card.priceBasis), let url = Valuation.soldItemsURL(analysis) {
                SoldItemsLink(title: T("sold.cards"), url: url).padding(.vertical, -10)
            }
            VStack(alignment: .leading, spacing: 8) {
                KWSectionTitle(T("detail.mine"))
                myCopy
            }
            .id("own")
            .padding(.top, 10)
            if card.storage != "graded" {
                VStack(alignment: .leading, spacing: 8) {
                    KWSectionTitle(T("grading.title"))
                    GradingSection(card: card, analysis: analysis, onChange: save)
                }
                .padding(.top, 10)
            }
            CareTips(tips: Valuation.careTips(analysis))
            Text([card.gameKind.title, T("detail.added", dateText(card.createdAt))].joined(separator: ", "))
                .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 18)
    }

    /// Anzahl, Kaufpreis, Aufbewahrung, zum Verkaufen vorgemerkt.
    private var myCopy: some View {
        VStack(alignment: .leading, spacing: 10) {
            Stepper(value: Binding(get: { card.quantity }, set: { card.quantity = $0; save() }), in: 1...999) {
                Text(T("result.quantity", card.quantity)).monospacedDigit().kwCounts(card.quantity)
            }
            KWHairline()
            VStack(alignment: .leading, spacing: 4) {
                AmountField(label: T("own.label"), currency: card.currencyCode, value: card.ownPrice) { value in
                    card.setOwnPrice(value)
                    save()
                }
                Text(T("own.hint")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            KWHairline()
            AmountField(label: T("detail.paid"), currency: card.currencyCode, value: card.purchasePrice) { value in
                card.purchasePrice = value
                save()
            }
            if card.purchasePrice > 0, let unit = card.priceBasis.unit {
                let gain = shownAmount(unit) - shownAmount(card.purchasePrice)
                Text(T(gain >= 0 ? "detail.gain" : "detail.loss", valueText(abs(gain), currency: card.currencyCode)))
                    .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline))
                    .foregroundStyle(gain > 0 ? KWStyle.gain : KWStyle.mute)
            }
            KWHairline()
            KWMenuRow(title: T("detail.storage"), value: T("storage.\(card.storage)")) {
                Picker(T("detail.storage"), selection: Binding(get: { card.storage }, set: { card.storage = $0; save() })) {
                    ForEach(Self.storages, id: \.self) { Text(T("storage.\($0)")).tag($0) }
                }
            }
            KWHairline()
            Toggle(T("detail.forTrade"), isOn: Binding(get: { card.forTrade }, set: { card.forTrade = $0; save() }))
                .tint(KWStyle.gain)
        }
        .font(KWStyle.body(17))
    }

    private func confirm(_ candidate: CardCandidate?) {
        if let candidate { card.choose(candidate) } else { card.confirmIdentity() }
        save()
        Task { await refresh() }
    }

    /// Ohne Rückfrage: Die Leiste „Rückgängig“ holt die Karte samt Fotos und Preisen zurück (`RemovedPiece`).
    private func remove() {
        dismiss()
        onDeleted()
        context.removeAfterClosing(card)
    }

    private func save() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
    }

    private func refresh() async {
        guard !isAsking, Valuation.canAskMarket(card) else { return }
        isAsking = true
        // Einen vorhandenen Preis nicht gegen einen Ladekreis tauschen.
        loadingLive = !card.priceBasis.isProven
        isOffline = await PriceRefresher.refreshUntilCurrent(card, context: context) == .offline
        loadingLive = false
        isAsking = false
    }
}

/// Zeile mit Auswahl-Menü: rechts am Rand steht, was gewählt ist; in großer Schrift darunter.
struct KWMenuRow<Content: View>: View {
    let title: String
    let value: String
    @ViewBuilder var menu: Content

    var body: some View {
        Menu { menu } label: { KWListLabel(title: title, value: value, symbol: "chevron.up.chevron.down") }
            .buttonStyle(.plain)
            .foregroundStyle(KWStyle.fg)
    }
}

/// Warum es keinen Preis gibt, in einem Satz.
enum UnknownPrice {
    /// „Nicht gefunden“ steht nur da, wenn wirklich gesucht wurde.
    enum Search {
        case done, offline, notYet
        /// Gefunden, aber nur ein gemeinsamer Preis für mehrere Ausgaben.
        case shared

        init(triedAt: Date?, isOffline: Bool, isShared: Bool = false) {
            self = isOffline ? .offline : triedAt == nil ? .notYet : isShared ? .shared : .done
        }
    }

    static func text(_ analysis: CardAnalysis, currency: String = "EUR", search: Search = .done) -> String {
        let reason = why(analysis.card, currency: currency, search: search)
        return Valuation.deservesLook(analysis) ? reason + " " + T("price.unknown.look") : reason
    }

    private static func why(_ card: CardFacts, currency: String, search: Search) -> String {
        guard [.magic, .pokemon, .yugioh].contains(card.gameKind), LivePrices.isSupported(card, currency: "EUR") else { return T("price.unknown.detail") }
        guard currency == "EUR" else { return T("price.unknown.currency") }
        switch search {
        case .offline: return T("price.unknown.offline")
        case .notYet: return T("price.unknown.notAsked")
        case .shared: return T("price.unknown.yugioh")
        case .done: return T("price.unknown.database")
        }
    }
}
