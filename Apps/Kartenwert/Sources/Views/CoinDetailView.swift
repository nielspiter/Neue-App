import SwiftUI
import SwiftData
import PhotoCore

/// Eine Münze der Sammlung: groß und frei, eigener Preis, der Zustand als Leiter aus sechs Münzen, Seltenheit und Metall. Einen Marktpreis gibt es für Münzen nicht, dafür
/// den Weg zu verkauften Stücken.
struct CoinDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Bindable var coin: CollectedCoin
    var onDeleted: () -> Void = {}

    @State private var showEdit = false
    @State private var showPrice = false

    var body: some View {
        Group {
            if let analysis = coin.analysis {
                if coin.identityConfirmed {
                    content(analysis)
                } else {
                    EditionPage(options: EditionOption.coins(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }),
                                photo: picture, isCoin: true, confidence: Confidence(analysis.identificationConfidence), onFix: { showEdit = true })
                        .navigationTitle(T("coin.choose.navTitle"))
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body")).kwScreen()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    // Ist die Ausgabe offen, steht „Selbst eintragen“ schon auf der Seite.
                    if coin.identityConfirmed, coin.analysis != nil {
                        Button { showEdit = true } label: { Label(T("coin.fix.title"), systemImage: "pencil") }
                    }
                    Button(role: .destructive) { remove() } label: { Label(T("detail.delete"), systemImage: "trash") }
                } label: {
                    KWBarSymbol(name: "ellipsis")
                }
                .accessibilityLabel(T("detail.more"))
            }
        }
        .sheet(isPresented: $showEdit) {
            if let analysis = coin.analysis {
                CoinEditSheet(analysis: analysis) { changed in
                    coin.update(to: changed)
                    save()
                }
            }
        }
        .sheet(isPresented: $showPrice) {
            CoinPriceSheet(currency: coin.currencyCode, value: coin.ownPrice) { value in
                coin.setOwnPrice(value)
                save()
            }
        }
    }

    private var picture: UIImage? { coin.photo.flatMap { UIImage(data: $0) } }

    private func content(_ analysis: CoinAnalysis) -> some View {
        KWPage(top: 0) {
            KWFirstScreen(sizes: CoinHeader.sizes, next: "more") { size in
                CoinHeader(image: picture, analysis: analysis, size: size)
                if SureLine.isUrgent(sure(analysis)) { SureLine(confidence: sure(analysis).confidence, isOwn: sure(analysis).isOwn) }
                PriceBlock(basis: coin.priceBasis, currency: coin.currencyCode, unknownText: UnknownPrice.text(analysis), size: 64).padding(.top, 12)
                PriceNotes(basis: coin.priceBasis, currency: coin.currencyCode, quantity: coin.quantity).padding(.top, coin.quantity > 1 ? 6 : 0)
                // In sehr großer Schrift rollt der Fuß mit; dort steht die Frage gleich hier.
                if isPriceOpen, typeSize.isAccessibilitySize { priceQuestion.padding(.top, 12) }
                // Ohne Preis ist der Weg zu verkauften Stücken der nächste Schritt; mit Preis steht er weiter unten.
                if !coin.priceBasis.isProven { soldLink(analysis) }
                CoinFactsSection(analysis: analysis, image: picture, checkedAt: coin.checkedAt, onChecked: setChecked)
                .padding(.top, coin.priceBasis.isProven ? 16 : 6)
            }
            VStack(alignment: .leading, spacing: 18) {
                if coin.priceBasis.isProven { soldLink(analysis).padding(.vertical, -10) }
                CoinPhotoNotes(analysis: analysis)
                if !SureLine.isUrgent(sure(analysis)) { SureLine(confidence: sure(analysis).confidence, isOwn: sure(analysis).isOwn) }
                if analysis.authenticity.concerns, !coin.hasDoubt {
                    AuthenticityState(authenticity: analysis.authenticity, coin: analysis.coin, checkedAt: coin.checkedAt, onChange: setChecked)
                }
                Stepper(value: Binding(get: { coin.quantity }, set: { coin.quantity = $0; save() }), in: 1...999) {
                    Text(T("result.quantity", coin.quantity)).font(KWStyle.body(17)).monospacedDigit().kwCounts(coin.quantity)
                }
                Text(T("detail.added", dateText(coin.createdAt)))
                    .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
            .padding(.top, 18)
            .id("more")
        } dock: {
            if !isPriceOpen {
                Button(T(coin.priceBasis.isProven ? "coin.price.change" : "coin.price.add")) { showPrice = true }.buttonStyle(.kwFilled)
            } else if !typeSize.isAccessibilitySize {
                priceQuestion
            }
        }
    }

    private func sure(_ analysis: CoinAnalysis) -> (confidence: Confidence, isOwn: Bool) {
        (Confidence(analysis.identificationConfidence), analysis.confirmedByUser == true)
    }

    private func setChecked(_ date: Date?) {
        coin.checkedAt = date
        save()
    }

    /// Ausgabe oder Zustand geändert: Gilt der eigene Preis noch?
    private var isPriceOpen: Bool { coin.own.isOpen(for: coin.priceState) }

    private var priceQuestion: some View {
        let amount = valueText(coin.ownPrice, currency: coin.currencyCode)
        return PriceQuestion(text: T("keep.own", amount), amount: amount) { answer(keeps: $0) }
    }

    @ViewBuilder
    private func soldLink(_ analysis: CoinAnalysis) -> some View {
        if let url = CoinValuation.soldItemsURL(analysis) { SoldItemsLink(title: T("sold.coins"), url: url) }
    }

    private func confirm(_ candidate: CoinCandidate?) {
        if let candidate, let analysis = coin.analysis {
            coin.update(to: analysis.choosing(candidate))
        } else {
            coin.confirmIdentity()
        }
        save()
    }

    private func answer(keeps: Bool) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            if keeps { coin.own.keep(for: coin.priceState) } else { coin.own.remove() }
        }
        save()
    }

    /// Ohne Rückfrage: Die Leiste „Rückgängig“ holt die Münze zurück (`RemovedPiece`).
    private func remove() {
        dismiss()
        onDeleted()
        context.removeAfterClosing(coin)
    }

    private func save() { SaveTrouble.save(context) }
}

/// Eigenen Preis je Münze eintragen; leer lassen löscht ihn.
struct CoinPriceSheet: View {
    @Environment(\.dismiss) private var dismiss
    let currency: String
    let onSave: (Double) -> Void
    @State private var value: Double
    /// Was gerade im Feld steht, ist kein Betrag.
    @State private var isUnreadable = false
    private let start: Double

    private var hasChanges: Bool { isUnreadable || abs(value - start) > 0.001 }

    init(currency: String, value: Double, onSave: @escaping (Double) -> Void) {
        self.currency = currency
        start = value
        self.onSave = onSave
        _value = State(initialValue: value)
    }

    var body: some View {
        NavigationStack {
            KWPage(top: 12) {
                AmountField(label: T("coin.own.label"), currency: currency, value: value, isUnreadable: $isUnreadable) { value = $0 }
                Text(T("own.hint")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            } dock: {
                Button(T("common.save")) {
                    onSave(value)
                    dismiss()
                }
                .buttonStyle(.kwFilled)
                .disabled(isUnreadable)
            }
            .navigationTitle(T("coin.own.label"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { DraftCancel(hasChanges: hasChanges, isCross: true) { dismiss() } } }
        }
        .interactiveDismissDisabled(hasChanges)
        .presentationDetents([.medium, .large])
    }
}

/// Münze groß und frei, darunter Name, Land, Jahr, Prägezeichen. In sehr großer Schrift klein neben dem Namen.
struct CoinHeader: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage?
    let analysis: CoinAnalysis
    /// Durchmesser der Münze in normaler Schrift.
    var size: CGFloat = 236
    var onEdit: (() -> Void)?

    static let sizes: [CGFloat] = [236, 218, 200, 182, 164, 146, 128]

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 14) {
                face(130)
                texts
                if let onEdit { Button(T("coin.fix.title"), action: onEdit).buttonStyle(.kwLink) }
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                face(size)
                    .shadow(color: KWStyle.shade.opacity(0.34), radius: 13, y: 20)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 14)
                    .padding(.bottom, 36)
                HStack(alignment: .top, spacing: 12) {
                    texts
                    Spacer(minLength: 0)
                    if let onEdit {
                        Button(T("fix.short"), action: onEdit).buttonStyle(.kwLink).accessibilityLabel(T("coin.fix.title"))
                    }
                }
            }
        }
    }

    private func face(_ size: CGFloat) -> some View {
        CoinFace(image: image, size: size)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(analysis.coin.name)
            .accessibilityAddTraits(.isImage)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(analysis.coin.name).font(KWStyle.head(30)).tracking(-0.6).minimumScaleFactor(0.6).accessibilityAddTraits(.isHeader)
            Text(analysis.coin.issueLine).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Zustand als Leiter, darunter Seltenheit und Metall nebeneinander, ohne Beträge. In sehr großer Schrift als Zeilen.
struct CoinFactsSection: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let analysis: CoinAnalysis
    var image: UIImage?
    var checkedAt: Date?
    /// Nur bei Münzen der Sammlung: Der Besitzer trägt ein, wann er sie hat prüfen lassen.
    var onChecked: ((Date?) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Nach der Prüfung steht der Eintrag des Besitzers weiter unten.
            if analysis.authenticity.concerns, checkedAt == nil {
                AuthenticityState(authenticity: analysis.authenticity, coin: analysis.coin, checkedAt: checkedAt, onChange: onChecked).padding(.bottom, 16)
            }
            KWHairline()
            if typeSize.isAccessibilitySize {
                rows
            } else {
                if !analysis.condition.title.isEmpty { CoinGradeLadder(grade: analysis.condition.grade, image: image).padding(.top, 14) }
                HStack(alignment: .top, spacing: 16) {
                    fact(T("rarity.title"), CoinValuation.rarityWord(analysis.rarity))
                    if !analysis.coin.metalLine.isEmpty { fact(T("coin.metal"), analysis.coin.metalLine) }
                }
                .padding(.top, 14)
            }
        }
        .foregroundStyle(KWStyle.fg)
    }

    @ViewBuilder
    private var rows: some View {
        if !analysis.condition.title.isEmpty {
            FactRow(title: T("coin.condition"), value: analysis.condition.title)
            KWHairline()
        }
        FactRow(title: T("rarity.title"), value: CoinValuation.rarityWord(analysis.rarity))
        if !analysis.coin.metalLine.isEmpty {
            KWHairline()
            FactRow(title: T("coin.metal"), value: analysis.coin.metalLine)
        }
    }

    private func fact(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            Text(value).font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline))
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Die sechs Stufen der Erhaltung als dieselbe Münze, von abgegriffen bis prägefrisch; die eingeschätzte Stufe ist eingekreist.
struct CoinGradeLadder: View {
    let grade: String
    let image: UIImage?

    var body: some View {
        let grades = CoinCondition.grades, current = grades.firstIndex(of: grade)
        VStack(alignment: .leading, spacing: 0) {
            Text(T("coin.grade.\(grade)")).font(KWStyle.head(22, relativeTo: .title2))
            Text(T("cond.byPhoto")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            HStack(spacing: 0) {
                ForEach(grades.indices, id: \.self) { index in
                    step(index, of: grades.count, isOn: index == current)
                    if index < grades.count - 1 { Spacer(minLength: 2) }
                }
            }
            .frame(height: 62)
            .padding(.top, 8)
            HStack(spacing: 12) {
                Text(T("coin.grade.\(grades.first ?? "")"))
                Spacer(minLength: 0)
                Text(T("coin.grade.\(grades.last ?? "")"))
            }
            .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            .lineLimit(1).minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("coin.condition") + ": " + T("coin.grade.\(grade)"))
    }

    /// Es ist immer das eigene Foto, kein Vergleichsstück: Schlechtere Stufen werden flacher, bessere heller und glänzender.
    private func step(_ index: Int, of count: Int, isOn: Bool) -> some View {
        let current = CoinCondition.grades.firstIndex(of: grade) ?? count - 1
        return WornCoin(image: image, size: isOn ? 50 : 42, relief: Self.relief(index, current: current))
            .modifier(MintShine(strength: Self.shine(index, current: current, count: count)))
            .padding(5)
            .overlay { if isOn { Circle().strokeBorder(KWStyle.fg, lineWidth: 2) } }
    }

    /// Wie viel vom Relief noch steht: die eigene Stufe ganz, jede schlechtere deutlich weniger, die schlechteste fast nichts.
    static func relief(_ index: Int, current: Int) -> Double {
        guard index < current else { return 1 }
        return 0.1 + 0.65 * Double(index) / Double(current)
    }

    /// Wie viel Prägeglanz dazukommt: bei der eigenen Stufe keiner, bei jeder besseren gleich viel mehr, prägefrisch voll.
    static func shine(_ index: Int, current: Int, count: Int) -> Double {
        guard index > current, count - 1 > current else { return 0 }
        return Double(index - current) / Double(count - 1 - current)
    }
}

/// Prägeglanz: das Metall heller und härter gezeichnet, darüber zwei Lichtbahnen, die wie auf frischen Münzen zur Mitte laufen.
private struct MintShine: ViewModifier {
    /// 0 = wie auf dem Foto, 1 = prägefrisch.
    let strength: Double

    func body(content: Content) -> some View {
        content
            .brightness(0.12 * strength)
            .contrast(1 + 0.3 * strength)
            .overlay {
                if strength > 0 {
                    AngularGradient(stops: Self.light, center: .center, angle: .degrees(-70))
                        .clipShape(Circle())
                        .opacity(0.6 * strength)
                        .blendMode(.screen)
                }
            }
            .compositingGroup()
    }

    private static let light: [Gradient.Stop] = [
        .init(color: .white, location: 0), .init(color: .white.opacity(0), location: 0.12), .init(color: .white.opacity(0), location: 0.38),
        .init(color: .white, location: 0.5), .init(color: .white.opacity(0), location: 0.62), .init(color: .white.opacity(0), location: 0.88),
        .init(color: .white, location: 1)
    ]
}

/// Dieselbe Münze mit abgeflachtem Relief: Zeichnung und Schrift werden blasser und bleiben scharf, der Rand bleibt stehen.
private struct WornCoin: View {
    let image: UIImage?
    let size: CGFloat
    /// 1 = wie auf dem Foto, 0 = ganz glatt.
    let relief: Double

    var body: some View {
        if relief >= 1 {
            CoinFace(image: image, size: size)
        } else {
            ZStack {
                // Der glatte Grund: nur noch Farbe und Licht des Metalls. Etwas größer, damit der weiche Rand außerhalb liegt.
                CoinFace(image: image, size: size * 1.25).blur(radius: size * 0.14)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                CoinFace(image: image, size: size).opacity(relief)
                CoinFace(image: image, size: size)
                    .mask { Circle().strokeBorder(.black, lineWidth: size * 0.06) }
            }
            .frame(width: size, height: size)
        }
    }
}

/// Was auf dem Münzfoto auffällt, und dass es nur nach dem Foto eingeschätzt ist.
struct CoinPhotoNotes: View {
    let analysis: CoinAnalysis

    var body: some View {
        let notes = [analysis.condition.wear, analysis.condition.scratches, analysis.condition.toning].map { Valuation.remark($0, of: analysis.coin) }.filter { !$0.isEmpty }
        VStack(alignment: .leading, spacing: 6) {
            ForEach(notes, id: \.self) { Text(ConditionText.sentence($0)) }
            Text(T("coin.photoNote"))
        }
        .font(KWStyle.body(15, relativeTo: .subheadline))
        .foregroundStyle(KWStyle.mute)
        .fixedSize(horizontal: false, vertical: true)
    }
}

extension UnknownPrice {
    static func text(_ analysis: CoinAnalysis) -> String {
        let reason = T("price.unknown.coin")
        return CoinValuation.deservesLook(analysis) ? reason + " " + T("price.unknown.look") : reason
    }
}
