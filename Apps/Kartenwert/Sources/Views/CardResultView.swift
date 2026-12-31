import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Die Karte dreht sich um. Darunter Name, Preis mit der Spanne daneben oder „Preis unbekannt“, unter einer
/// Linie der Zustand mit dem Weg zur Nahansicht. Nach dem Ablegen rutscht sie sichtbar in ihre Tasche, darunter ihr Platz nach Wert.
struct CardResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn die Karte abgelegt wurde.
    let onDone: (Bool) -> Void

    @State private var analysis: CardAnalysis
    @State private var confirmed: Bool
    @State private var quantity = 1
    @State private var live: LiveQuote?
    @State private var triedAt: Date?
    @State private var isOffline = false
    @State private var retries = 0
    @State private var isShared = false
    @State private var isLoading = false
    @State private var cut: CardCut?
    @State private var guides: CenteringGuides?
    /// Kleines Bild der neuen Karte für die Reihe „Platz nach Wert“.
    @State private var thumb: Data?
    @Query private var allCards: [CollectedCard]
    @Query private var allCoins: [CollectedCoin]
    /// Umdrehen der Karte: erst die Rückseite bis 90 Grad, dann die Vorderseite.
    @State private var angle: Double = 0
    @State private var isTurned = false
    @State private var saved: CollectedCard?
    @State private var steps = CardSteps()
    @State private var showEdit = false
    @State private var confirmDiscard = false
    @State private var inspected: InspectionPart?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Farbe der Karte für die neue Gestaltung; bis das Bild gerechnet ist, ein ruhiger dunkler Ton.
    @State private var room = CardRoom.plain
    @State private var isRolled = false
    /// Neue Gestaltung: der eigene Preis, wenn es keinen Marktpreis gibt. Er bleibt stehen, bis die Karte abgelegt ist.
    @State private var ownText = ""
    @FocusState private var isPricing: Bool

    init(image: UIImage, analysis: CardAnalysis, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        self.image = image
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _analysis = State(initialValue: isDemo ? ScreenshotSupport.localized(analysis) : analysis)
        _confirmed = State(initialValue: analysis.isSure)
    }

    private var currency: String { analysis.price.normalized.currency }
    /// Solange kein Marktpreis da ist, steht der eigene Preis im Feld. Kommt danach doch einer, geht der eigene vor, wie überall.
    private var basis: Valuation.PriceBasis {
        Valuation.basis(live: live, currency: currency, ownPrice: live == nil ? 0 : ownPrice, ownPriceAt: .now, confirmed: confirmed)
    }
    private var ownPrice: Double { AmountText.parse(ownText) ?? 0 }
    /// Etwas steht im Feld, ist aber kein Betrag: Ablegen ginge damit still ohne Preis.
    private var isPriceWrong: Bool { AmountField.isNoAmount(ownText) }
    private var picture: UIImage { cut?.card ?? image }
    private var showsFront: Bool { isTurned || reduceMotion || ScreenshotSupport.isShotScan }

    /// Platz der abgelegten Karte unter den eigenen Stücken; `nil` ohne Preis oder ohne Vergleich.
    private func rank(_ card: CollectedCard) -> ValueRank? {
        guard let unit = card.priceBasis.unit else { return nil }
        let own = ValuePiece.all(cards: allCards.filter { $0.id != card.id }, coins: allCoins, currency: card.currencyCode)
        let new = ValuePiece(id: card.id, name: card.name, photo: card.photo, isCoin: false, count: card.pieces, unit: unit, isOwnPrice: false)
        return ValueRank.of(new, among: own)
    }

    /// Derselbe Platz vor dem Ablegen, unter „Mehr“.
    private var expectedRank: ValueRank? {
        guard let unit = basis.unit else { return nil }
        // Auf Bildschirmfotos liegt dieselbe Beispielkarte schon in der Sammlung.
        let others = ScreenshotSupport.isShotScan ? allCards.filter { $0.name != analysis.card.name } : allCards
        let own = ValuePiece.all(cards: others, coins: allCoins, currency: currency)
        let new = ValuePiece(id: Self.newID, name: analysis.card.name, photo: thumb, isCoin: false, count: quantity, unit: unit, isOwnPrice: false)
        return ValueRank.of(new, among: own)
    }

    private static let newID = UUID()

    /// Neue Gestaltung: Das Ergebnis steht in der Farbe der Karte. Wahl der Ausgabe und Ablegen bleiben, wie sie sind.
    private var showsRoom: Bool { isBoldResult && !showsOwnPrice }
    private var isBoldResult: Bool { LookVariant.shown(lookRaw) == .bold && analysis.isUsable && confirmed && saved == nil }

    /// Neue Gestaltung ohne Marktpreis: Die zwei Wege zum eigenen Preis stehen offen da. Nicht, solange noch gefragt wird, und nicht, wenn
    /// etwas an der Echtheit auffällt: Dann gibt es hier keinen Rat zum Preis.
    private var showsOwnPrice: Bool {
        guard isBoldResult, live == nil, !isLoading, !analysis.authenticity.concerns else { return false }
        if isDemo { return ScreenshotSupport.showsNoPrice }
        return !Self.isWaiting(for: analysis.card, currency: currency, triedAt: triedAt, isOffline: isOffline)
    }

    /// Die Abfrage steht noch aus; bis dahin heißt es nicht „Preis unbekannt“ (getestet).
    nonisolated static func isWaiting(for card: CardFacts, currency: String, triedAt: Date?, isOffline: Bool) -> Bool {
        LivePrices.isSupported(card, currency: currency) && triedAt == nil && !isOffline
    }
    private var barColor: Color { showsRoom ? .white : KWStyle.fg }

    var body: some View {
        NavigationStack(path: $steps.path) {
            page
                .navigationTitle(analysis.isUsable && !confirmed ? T("choose.navTitle") : "")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        KWBarButton(symbol: "xmark", label: T("common.close"), color: barColor) {
                            if saved == nil, analysis.isUsable, !isDemo { confirmDiscard = true } else { onDone(saved != nil) }
                        }
                    }
                    if analysis.isUsable, confirmed, saved == nil {
                        ToolbarItem(placement: .topBarTrailing) {
                            KWBarButton(symbol: "pencil", label: T("fix.title"), color: barColor) { showEdit = true }
                        }
                    }
                }
                .confirmationDialog(T("result.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                    if !isPriceWrong {
                        Button(T("result.add")) {
                            if save() {
                                Haptics.success()
                                onDone(true)
                            }
                        }
                    }
                    Button(T("result.discard"), role: .destructive) { onDone(false) }
                }
                .cardSteps {
                    // Aus der Ansicht heraus entfernt: Dieses Ergebnis ist damit erledigt.
                    saved = nil
                    onDone(false)
                }
                .navigationDestination(item: $inspected) { part in
                    InspectionPage(image: picture, name: analysis.card.name, isCut: cut != nil, corners: cut?.corners ?? [],
                                   condition: analysis.condition, guides: guides, part: part, onMeasure: { guides = $0 },
                                   analysis: analysis, onEdit: { apply($0) }) { EmptyView() }
                }
                .sheet(isPresented: $showEdit) {
                    CardEditSheet(analysis: analysis) { apply($0) }
                }
        }
        .environment(steps)
        .tint(KWStyle.fg)
        .task { await prepare() }
        .task(id: confirmed) { await turnOver() }
        .task(id: LookupKey(card: analysis.card, confirmed: confirmed, retries: retries)) { await loadLive() }
    }

    private struct LookupKey: Equatable {
        var card: CardFacts
        var confirmed: Bool
        /// „Nochmal versuchen“ nach einer Abfrage ohne Verbindung.
        var retries: Int
    }

    @ViewBuilder
    private var page: some View {
        if !analysis.isUsable {
            NothingFound(title: T("result.none.title"), message: Valuation.remark(analysis.note).isEmpty ? T("result.none.body") : analysis.note, onRetake: onRetake)
        } else if let saved {
            filed(saved)
        } else if confirmed {
            if showsOwnPrice { ownPriceResult } else if showsRoom { roomResult } else { result }
        } else {
            EditionPage(options: EditionOption.cards(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }),
                        photo: picture, confidence: Confidence(analysis.identificationConfidence), onFix: { showEdit = true })
        }
    }

    private func prepare() async {
        #if DEBUG
        if ScreenshotSupport.isShotScan {
            // Bildschirmfotos zeigen immer dieselbe Beispielkarte, auch wenn der Simulator keine Kanten findet.
            cut = ScreenshotSupport.demoCut
            thumb = ImagePrep.thumbnailJPEG(picture)
            colorRoom()
            if ScreenshotSupport.showsCorrection { showEdit = true }
            if ScreenshotSupport.showsFiled {
                saved = (try? context.fetch(FetchDescriptor<CollectedCard>()))?.first { $0.name == analysis.card.name }
            }
            return
        }
        #endif
        cut = await CardCutout.cut(image)
        thumb = ImagePrep.thumbnailJPEG(picture)
        colorRoom()
    }

    /// Die Farbe kommt aus dem kleinen Bild, das ohnehin gerade entstanden ist.
    private func colorRoom() {
        guard let small = thumb.flatMap({ UIImage(data: $0) }), let found = CardRoom.of(small) else { return }
        room = found
    }

    /// Die Karte dreht sich einmal um, zusammen knapp eine halbe Sekunde.
    private func turnOver() async {
        guard confirmed, !showsFront else { return }
        try? await Task.sleep(nanoseconds: 250_000_000)
        withAnimation(.easeIn(duration: 0.2)) { angle = 90 }
        try? await Task.sleep(nanoseconds: 210_000_000)
        isTurned = true
        angle = -90
        // Ein Bild Pause, damit die Vorderseite wirklich bei −90 Grad beginnt.
        try? await Task.sleep(nanoseconds: 30_000_000)
        withAnimation(.easeOut(duration: 0.25)) { angle = 0 }
        Haptics.tick()
    }

    private var result: some View {
        // Die Karte beginnt zwischen den beiden Knöpfen der Kopfleiste.
        KWPage(top: 0, pinsAlways: true, lift: 27) {
            KWFirstScreen(sizes: [212, 204, 196, 188, 176, 164, 150, 140, 128, 116, 104, 92, 80], next: "more") { width in first(width) }
            more.id("more")
        } dock: {
            Button(T("result.add")) { save() }.buttonStyle(.kwFilled)
        }
    }

    // MARK: Neue Gestaltung

    /// Dieselben Angaben und Wege wie `result`, die Karte größer, geneigt und in ihrer eigenen Farbe.
    private var roomResult: some View {
        RoomPage(isRolled: $isRolled, bar: room.floor, isOnColor: true, lift: 27) {
            CardRoomView(room: room, isFlat: typeSize.isAccessibilitySize)
        } content: {
            KWFirstScreen(sizes: Self.roomSizes, end: 4) { width in roomFirst(width) }
            more.id("more").padding(.top, 12)
        } dock: {
            Button(T("result.add")) { save() }.buttonStyle(.kwFilled)
        }
    }

    // MARK: Neue Gestaltung ohne Marktpreis

    /// Zuerst nachsehen, was andere bezahlt haben, dann den eigenen Preis eintragen. Ablegen geht auch ohne.
    private var ownPriceResult: some View {
        KWPage(top: 0, pinsAlways: true, lift: 27) {
            KWFirstScreen(sizes: Self.ownSizes, next: "more") { width in ownFirst(width) }
            more.id("more")
        } dock: {
            VStack(spacing: 6) {
                Button(T("result.add")) { save() }.buttonStyle(.kwFilled).disabled(isPriceWrong)
                if isPriceWrong {
                    Text(T("amount.unreadable", AmountText.string(12.5)))
                        .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.red)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                } else if !typeSize.isAccessibilitySize {
                    withoutPrice.opacity(ownPrice > 0 ? 0 : 1).accessibilityHidden(ownPrice > 0)
                }
            }
        }
    }

    private var withoutPrice: some View {
        Text(T("own.step.optional")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Unter dieser Breite steht die Karte links neben Name und Zustand statt darüber.
    private static let besideBelow: CGFloat = 150
    private static let ownSizes: [CGFloat] = [194, 184, 174, 164, 154, 138, 126, 114, 102, 90]

    @ViewBuilder
    private func ownFirst(_ width: CGFloat) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let isBeside = !isLarge && width < Self.besideBelow
        if isLarge {
            CardHeader(image: picture, name: analysis.card.name, parts: analysis.card.parts, width: width,
                       onPicture: { inspected = .surface })
        } else if isBeside {
            // Unter den runden Knöpfen der Kopfleiste, denn die Karte steht am Rand.
            SideCard(image: picture, analysis: analysis, width: width, angle: angle, showsFront: showsFront,
                     onPicture: { inspected = .surface }, onCondition: { inspected = InspectionPart.weakest(analysis.condition) })
                .padding(.top, 35)
        } else {
            RevealedCard(image: picture, name: analysis.card.name, parts: analysis.card.parts, width: width, angle: angle,
                         showsFront: showsFront, onPicture: { inspected = .surface })
        }
        if SureLine.isUrgent(sure) { SureLine(confidence: sure.confidence, isOwn: sure.isOwn) }
        PriceBlock(basis: basis, currency: currency,
                   unknownText: UnknownPrice.text(analysis, currency: currency, search: UnknownPrice.Search(triedAt: triedAt, isOffline: isOffline, isShared: isShared)),
                   onRetry: isOffline ? { retries += 1 } : nil)
            .padding(.top, isLarge ? 24 : isBeside ? 16 : 10)
        ownSteps
        if !isBeside {
            KWHairline().padding(.bottom, 8)
            conditionRow
        }
    }

    @ViewBuilder
    private var ownSteps: some View {
        let url = Valuation.soldItemsURL(analysis)
        if let url {
            PriceStep(number: 1, title: T("own.step.look")) {
                SoldItemsLink(title: T("sold.cards"), url: url, isPill: true)
            }
            KWHairline()
        }
        PriceStep(number: url == nil ? 1 : 2, title: T("own.step.enter")) {
            BigEntry(label: T("own.label"), text: $ownText, suffix: currency == "EUR" ? "€" : currency, keyboard: .decimalPad, focus: $isPricing)
            if typeSize.isAccessibilitySize { withoutPrice }
        }
    }

    private static let roomSizes: [CGFloat] = Array(stride(from: CGFloat(260), through: 84, by: -8))

    @ViewBuilder
    private func roomFirst(_ width: CGFloat) -> some View {
        if typeSize.isAccessibilitySize {
            CardHeader(image: picture, name: analysis.card.name, parts: analysis.card.parts, width: width,
                       onPicture: { inspected = .surface })
        } else {
            TiltedCard(image: picture, name: analysis.card.name, width: width, angle: angle, showsFront: showsFront,
                       isFoil: analysis.card.isFoil, onPicture: { inspected = .surface })
                .zIndex(1)
        }
        VStack(alignment: .leading, spacing: 0) {
            if !typeSize.isAccessibilitySize { roomName }
            if SureLine.isUrgent(sure) { SureLine(confidence: sure.confidence, isOwn: sure.isOwn) }
            // Vor dem Preis: Ist die Karte nicht echt, gilt er nicht.
            if analysis.authenticity.concerns { AuthenticityNote(authenticity: analysis.authenticity).padding(.top, 12) }
            PriceBlock(basis: basis, currency: currency, isLoading: isLoading, isWorn: !analysis.condition.isLikeNew,
                       unknownText: UnknownPrice.text(analysis, currency: currency, search: UnknownPrice.Search(triedAt: triedAt, isOffline: isOffline, isShared: isShared)),
                       soldURL: Valuation.soldItemsURL(analysis), isOtherLanguage: Valuation.languageCaveat(analysis.card) != nil,
                       onRetry: isOffline ? { retries += 1 } : nil)
                .padding(.top, typeSize.isAccessibilitySize ? 24 : 10)
            KWHairline().padding(.bottom, 8)
            conditionRow
            KWJump(title: T("detail.more"), target: "more")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // In sehr großer Schrift ist schon der ganze Hintergrund tief; der Übergang würde dort Bild und Namen darüber verdecken.
        .background { if !typeSize.isAccessibilitySize { RoomFloor(room: room) } }
    }

    /// Name und Ausgabe in einer Zeile; passt das nicht, untereinander.
    private var roomName: some View {
        let name = Text(analysis.card.name).font(KWStyle.head(24, relativeTo: .title2)).tracking(-0.4)
        let parts = Text(analysis.card.parts.joined(separator: ", ")).font(KWStyle.body(15, relativeTo: .subheadline))
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                name.lineLimit(1).fixedSize().accessibilityAddTraits(.isHeader)
                parts.lineLimit(1).fixedSize().opacity(0.85)
            }
            VStack(alignment: .leading, spacing: 1) {
                name.accessibilityAddTraits(.isHeader)
                parts.opacity(0.85)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Karte, Preis und Zustand: alles, was ohne Rollen zu sehen ist.
    @ViewBuilder
    private func first(_ width: CGFloat) -> some View {
        if typeSize.isAccessibilitySize {
            CardHeader(image: picture, name: analysis.card.name, parts: analysis.card.parts, width: width,
                       onPicture: { inspected = .surface })
        } else {
            RevealedCard(image: picture, name: analysis.card.name, parts: analysis.card.parts, width: width, angle: angle,
                         showsFront: showsFront, onPicture: { inspected = .surface })
        }
        if SureLine.isUrgent(sure) { SureLine(confidence: sure.confidence, isOwn: sure.isOwn) }
        // Vor dem Preis: Ist die Karte nicht echt, gilt er nicht.
        if analysis.authenticity.concerns { AuthenticityNote(authenticity: analysis.authenticity).padding(.top, 12) }
        PriceBlock(basis: basis, currency: currency, isLoading: isLoading, isWorn: !analysis.condition.isLikeNew,
                   unknownText: UnknownPrice.text(analysis, currency: currency, search: UnknownPrice.Search(triedAt: triedAt, isOffline: isOffline, isShared: isShared)),
                   soldURL: Valuation.soldItemsURL(analysis), isOtherLanguage: Valuation.languageCaveat(analysis.card) != nil,
                   onRetry: isOffline ? { retries += 1 } : nil)
            // Sehr große Schrift: Die Zahl hält Abstand vom Schatten der Karte.
            .padding(.top, typeSize.isAccessibilitySize ? 24 : analysis.authenticity.concerns ? 22 : basis.isProven ? 18 : 12)
        KWHairline().padding(.top, 8).padding(.bottom, 10)
        conditionRow
    }

    private var sure: (confidence: Confidence, isOwn: Bool) {
        (Confidence(analysis.identificationConfidence), analysis.confirmedByUser == true)
    }

    private var conditionRow: some View {
        ConditionRow(condition: analysis.condition,
                     onInspect: { inspected = InspectionPart.weakest(analysis.condition) }, onEdit: { showEdit = true })
    }

    /// Alles Weitere folgt beim Rollen.
    @ViewBuilder
    private var more: some View {
        VStack(alignment: .leading, spacing: 18) {
            if analysis.condition.isOwn == true {
                PhotoScores(condition: analysis.condition, guides: guides) { inspected = $0 }
            } else {
                InspectionScores(condition: analysis.condition, guides: guides) { inspected = $0 }
            }
            ConditionNotes(condition: analysis.condition)
            if !SureLine.isUrgent(sure) { SureLine(confidence: sure.confidence, isOwn: sure.isOwn) }
            if let rank = expectedRank {
                KWHairline()
                RankRow(rank: rank)
            }
            KWHairline()
            PriceNotes(basis: basis, currency: currency, quantity: quantity, languageCaveat: Valuation.languageCaveat(analysis.card))
            // Mit Marktpreis steht der Weg zu den Verkäufen schon beim Preis.
            if !basis.isProven, !showsOwnPrice, let url = Valuation.soldItemsURL(analysis) {
                SoldItemsLink(title: T("sold.cards"), url: url, isPill: showsRoom).padding(.vertical, showsRoom ? 0 : -10)
            }
            Stepper(value: $quantity, in: 1...99) {
                Text(T("result.quantity", quantity)).font(KWStyle.body(17)).monospacedDigit().kwCounts(quantity)
            }
            CareTips(tips: Valuation.careTips(analysis))
            let others = Valuation.otherCards(analysis)
            if !others.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    KWSectionTitle(TN("pile.title", others.count))
                    ForEach(Array(others.enumerated()), id: \.offset) { _, card in
                        Text(card.label).font(KWStyle.body(15, relativeTo: .subheadline))
                    }
                    Text(T("pile.hint")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            if !Valuation.remark(analysis.note).isEmpty { small(Valuation.remark(analysis.note)) }
            if isDemo { small(T("result.demo")) }
        }
        .padding(.top, 18)
    }

    private func small(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline, fitting: text)).foregroundStyle(KWStyle.quiet(showsRoom)).fixedSize(horizontal: false, vertical: true)
    }

    private func filed(_ card: CollectedCard) -> some View {
        KWPage(top: 8) {
            FiledMoment(card: card, cards: allCards.contains { $0.id == card.id } ? allCards : allCards + [card], rank: rank(card))
        } dock: {
            KWButtonPair {
                Button(T("result.open")) { steps.open(.card(card)) }.buttonStyle(.kwSoft)
            } second: {
                Button(T("result.next"), action: onRetake).buttonStyle(.kwFilled)
            }
        }
    }

    private func confirm(_ candidate: CardCandidate?) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            analysis = candidate.map { analysis.choosing($0) } ?? analysis.confirmed()
            confirmed = true
        }
    }

    private func apply(_ changed: CardAnalysis) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            analysis = confirmed ? changed : changed.confirmed()
            confirmed = true
        }
    }

    private func loadLive() async {
        guard confirmed, saved == nil else { return }
        live = nil
        triedAt = nil
        isOffline = false
        isShared = false
        // Eine abgebrochene Abfrage (Angaben geändert) lässt keinen Ladekreis stehen.
        isLoading = false
        if isDemo {
            live = ScreenshotSupport.showsNoPrice ? nil : ScreenshotSupport.demoQuote
            return
        }
        guard LivePrices.isSupported(analysis.card, currency: currency) else { return }
        isLoading = true
        let asked = analysis.card
        let answer = await LivePrices.fetch(for: asked, currency: currency)
        guard !Task.isCancelled else { return }
        isLoading = false
        if case .found(let quote) = answer { live = quote }
        // Ohne Verbindung wurde nicht gesucht.
        isOffline = answer == .offline
        isShared = answer == .shared
        triedAt = isOffline ? nil : .now
        // Schon abgelegt, während die Antwort unterwegs war.
        // Inzwischen auf der Kartenseite geändert: Dann gehört die Antwort zu einer anderen Ausgabe.
        if let saved, saved.modelContext != nil, saved.analysis?.card == asked {
            saved.note(answer)
            try? context.save()
        }
    }

    /// `false`: nicht abgelegt. Dann bleibt die Seite stehen, Foto und Eingaben sind nicht verloren.
    @discardableResult
    private func save() -> Bool {
        // Das Beispiel der Bildschirmfotos lässt sich nicht ablegen.
        guard saved == nil, !isDemo, !(showsOwnPrice && isPriceWrong) else { return false }
        let card = CollectedCard(analysis: analysis, photo: ImagePrep.thumbnailJPEG(picture))
        card.quantity = quantity
        card.identityConfirmed = confirmed
        card.largePhoto = (cut?.card).flatMap { ImagePrep.resized($0, maxSide: 1_400).jpegData(compressionQuality: 0.8) }
        card.cornerPhotos = (cut?.corners ?? []).compactMap { $0.jpegData(compressionQuality: 0.85) }
        card.centering = guides
        if let live, confirmed { card.apply(live) } else {
            card.marketTriedAt = triedAt
            card.marketIsShared = isShared ? true : nil
        }
        if ownPrice > 0 { card.setOwnPrice(ownPrice) }
        guard SaveTrouble.insert(card, into: context) else { return false }
        withAnimation { saved = card }
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
        return true
    }
}

/// Auf dem Foto war keine Karte oder Münze zu erkennen.
struct NothingFound: View {
    let title: String
    let message: String
    let onRetake: () -> Void

    var body: some View {
        KWPage(top: 120) {
            VStack(spacing: 12) {
                Text(title).font(KWStyle.head(30)).tracking(-0.6).accessibilityAddTraits(.isHeader)
                Text(message).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
                Text(T("result.none.free")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        } dock: {
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.kwFilled)
        }
    }
}
