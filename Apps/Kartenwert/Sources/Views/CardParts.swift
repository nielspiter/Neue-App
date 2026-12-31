import SwiftUI
import SwiftData
import CoreMotion
import PhotoCore

/// Seitenverhältnis einer Sammelkarte (63 × 88 mm).
let cardAspect: CGFloat = 63.0 / 88.0

/// Kartenbild in Kartenform, überall gleich, ohne Kontur; ohne Foto eine ruhige Fläche mit Namen.
struct CardThumb: View {
    let data: Data?
    let name: String
    var width: CGFloat = 52

    var body: some View {
        CardShape(image: data.flatMap { UIImage(data: $0) }, name: name, width: width)
            .accessibilityHidden(true)
    }
}

/// Kartenbild, das VoiceOver beim Namen nennt.
struct CardFace: View {
    let image: UIImage?
    let name: String
    let width: CGFloat

    var body: some View {
        CardShape(image: image, name: name, width: width)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(name)
            .accessibilityAddTraits(.isImage)
    }
}

private struct CardShape: View {
    let image: UIImage?
    let name: String
    let width: CGFloat

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().interpolation(.high).scaledToFill()
            } else {
                CardPlaceholder(name: name, width: width)
            }
        }
        .frame(width: width, height: width / cardAspect)
        .clipShape(RoundedRectangle(cornerRadius: max(width * 0.05, 2), style: .continuous))
    }
}

/// Karte ohne gespeichertes Foto.
struct CardPlaceholder: View {
    let name: String
    let width: CGFloat

    var body: some View {
        ZStack {
            KWStyle.soft
            Text(width >= 80 ? name : String(name.prefix(1)))
                .font(.system(size: max(width * 0.11, 12), weight: .medium))
                .foregroundStyle(KWStyle.mute)
                .multilineTextAlignment(.center)
                .lineLimit(4)
                .minimumScaleFactor(0.7)
                .padding(width * 0.1)
        }
    }
}

/// Rückseite der erfundenen Beispielkarten: die Karte, die noch niemand umgedreht hat.
struct CardBack: View {
    let width: CGFloat

    var body: some View {
        // Etwas größer als der Rahmen: Der abgegriffene Rand des Bildes sähe auf Weiß wie ausgefranst aus.
        CardThumb(data: ScreenshotSupport.photo("sample-back"), name: "", width: width * 1.03)
            .frame(width: width, height: width / cardAspect)
            .clipShape(RoundedRectangle(cornerRadius: max(width * 0.05, 2), style: .continuous))
    }
}

/// Neigung des iPhones für den Glanz auf Holo-Karten. Braucht keine Erlaubnis; nichts davon wird gespeichert.
@MainActor
final class TiltMonitor: ObservableObject {
    static let shared = TiltMonitor()

    /// −1 (nach links gekippt) bis 1 (nach rechts).
    @Published private(set) var tilt: Double = 0
    private let motion = CMMotionManager()
    /// Sichtbare Karten, die den Glanz brauchen. Ohne sie ruht der Sensor.
    private var users = 0

    func start() {
        users += 1
        guard motion.isDeviceMotionAvailable, !motion.isDeviceMotionActive else { return }
        motion.deviceMotionUpdateInterval = 1.0 / 30.0
        motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let x = data?.gravity.x else { return }
            MainActor.assumeIsolated { self?.move(x) }
        }
    }

    func stop() {
        users = max(users - 1, 0)
        if users == 0 { motion.stopDeviceMotionUpdates() }
    }

    private func move(_ x: Double) {
        let next = min(max(x * 2, -1), 1)
        // Winziges Zittern zeichnet nichts neu.
        if abs(next - tilt) > 0.02 { tilt = next }
    }
}

/// Lichtreflex einer Holo-Karte: ein schmaler heller Streifen, der beim Kippen über das Bild wandert.
struct HoloShine: View {
    @ObservedObject private var monitor = TiltMonitor.shared

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            Rectangle()
                .fill(.white.opacity(0.28))
                .frame(width: width * 0.32, height: proxy.size.height * 1.6)
                .blur(radius: width * 0.09)
                .rotationEffect(.degrees(24))
                .position(x: width * (0.5 + 0.75 * monitor.tilt), y: proxy.size.height / 2)
        }
        .blendMode(.overlay)
        .allowsHitTesting(false)
        .onAppear { monitor.start() }
        .onDisappear { monitor.stop() }
        .accessibilityHidden(true)
    }
}

/// Fragt Marktpreise für gespeicherte Karten ab und speichert sie.
@MainActor
enum PriceRefresher {
    typealias Ask = (CardFacts, String) async -> LiveAnswer

    /// Höchstens einmal am Tag je Karte; auch eine Suche ohne Treffer wird gemerkt, eine Abfrage ohne Verbindung nicht. `nil` = nicht gefragt.
    static func refresh(_ card: CollectedCard, context: ModelContext, ask: Ask = { await LivePrices.fetch(for: $0, currency: $1) }) async -> LiveAnswer? {
        guard Valuation.canAskMarket(card), let analysis = card.analysis else { return nil }
        let answer = await ask(analysis.card, card.currencyCode)
        // Während der Abfrage gelöscht oder korrigiert: Der Preis gehört nicht mehr zu dieser Karte.
        guard !card.isDeleted, card.modelContext != nil, card.analysis?.card == analysis.card else { return nil }
        card.note(answer)
        try? context.save()
        return answer
    }

    /// Wie `refresh`. Ändert der Nutzer die Karte, während die Datenbank noch antwortet, wird gleich nach den neuen Angaben gefragt.
    static func refreshUntilCurrent(_ card: CollectedCard, context: ModelContext,
                                    ask: Ask = { await LivePrices.fetch(for: $0, currency: $1) }) async -> LiveAnswer? {
        while !Task.isCancelled {
            guard !card.isDeleted, card.modelContext != nil else { return nil }
            let asked = card.analysis?.card
            if let answer = await refresh(card, context: context, ask: ask) { return answer }
            // Nicht gefragt oder gelöscht: fertig. Nur geänderte Angaben sind ein Grund, noch einmal zu fragen.
            guard !card.isDeleted, card.modelContext != nil, card.analysis?.card != asked else { return nil }
        }
        return nil
    }

    /// Mehrere Karten nacheinander, mit kleiner Pause (die Datenbanken bitten darum).
    static func refreshAll(_ cards: [CollectedCard], context: ModelContext) async -> (updated: Int, isOffline: Bool) {
        var updated = 0
        // Antwortet eine Datenbank nicht, wird sie für die übrigen Karten desselben Spiels nicht weiter gefragt.
        var silent: Set<CardGame> = []
        for card in cards {
            if Task.isCancelled { break }
            // Während der langen Runde gelöscht: nicht mehr lesen und nicht mehr abfragen.
            guard !card.isDeleted, card.modelContext != nil else { continue }
            guard !silent.contains(card.gameKind) else { continue }
            switch await refresh(card, context: context) {
            case .found: updated += 1
            case .offline: silent.insert(card.gameKind)
            case .nothing, .shared, nil: break
            }
            try? await Task.sleep(nanoseconds: 150_000_000)
        }
        return (updated, !silent.isEmpty)
    }
}

/// Zeile für Listen: Bild, Name, Angaben mit Stückzahl, rechts der Preis; ohne Preis der nächste Schritt. In sehr großer Schrift steht der Preis unter dem Namen.
struct PieceRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: Data?
    let isCoin: Bool
    let title: String
    let detail: String
    let price: String
    /// Alle gleichen Karten zusammen, wenn darüber der Preis je Stück steht.
    var sum: String?
    let hasPrice: Bool

    /// `asLot`: alle Stücke zusammen („4 Stück“, „8,80 €“) statt Ausgabe und Preis je Stück.
    init(card: CollectedCard, asLot: Bool = false) {
        let basis = card.priceBasis
        photo = card.photo
        isCoin = false
        title = card.name
        let count = asLot || card.pieces > 1 ? TN("count.pieces", card.pieces) : ""
        detail = (asLot ? [count] : [card.setName, card.number, count]).filter { !$0.isEmpty }.joined(separator: ", ")
        let amount = Self.price(basis, currency: card.currencyCode, quantity: asLot ? card.pieces : 1)
        // Bei mehreren gleichen Karten sagt „je“, dass der Preis für eine gilt.
        let isEach = !asLot && card.pieces > 1 && basis.isProven
        price = isEach ? T("price.each", amount) : amount
        sum = isEach ? T("price.sum", Valuation.priceText(basis, currency: card.currencyCode, quantity: card.pieces)) : nil
        hasPrice = basis.isProven
    }

    init(coin: CollectedCoin) {
        let basis = coin.priceBasis
        photo = coin.photo
        isCoin = true
        title = coin.name
        // Wie bei Karten: Mehrere gleiche Münzen nennen Stückzahl, Preis je Stück und die Summe.
        let count = coin.pieces > 1 ? TN("count.pieces", coin.pieces) : ""
        detail = [coin.analysis?.coin.issueLine ?? coin.country, count].filter { !$0.isEmpty }.joined(separator: ", ")
        let amount = Self.price(basis, currency: coin.currencyCode)
        let isEach = coin.pieces > 1 && basis.isProven
        price = isEach ? T("price.each", amount) : amount
        sum = isEach ? T("price.sum", Valuation.priceText(basis, currency: coin.currencyCode, quantity: coin.pieces)) : nil
        hasPrice = basis.isProven
    }

    /// Betrag; fehlt er, steht dort, was zu tun ist, statt „unbekannt“.
    static func price(_ basis: Valuation.PriceBasis, currency: String, quantity: Int = 1) -> String {
        switch basis {
        case .market, .own: return Valuation.priceText(basis, currency: currency, quantity: quantity)
        case .unknown: return T("coin.price.add")
        case .open: return T("choose.navTitle")
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            if isCoin {
                CoinPicture(data: photo, size: 41)
            } else {
                CardThumb(data: photo, name: title, width: 41)
            }
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) { texts; priceView }
                Spacer(minLength: 0)
            } else {
                VStack(alignment: .leading, spacing: 1) { texts }
                Spacer(minLength: 8)
                priceView
            }
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.vertical, 9)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var texts: some View {
        Text(title)
            .font(KWStyle.body(17, weight: .medium, relativeTo: .headline))
            .lineLimit(2)
            .multilineTextAlignment(.leading)
        if !detail.isEmpty {
            Text(detail)
                .font(KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.mute)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
    }

    private var priceView: some View {
        VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 1) {
            Text(price)
                .font(hasPrice ? KWStyle.price(17, relativeTo: .headline) : KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.fg)
            if let sum {
                Text(sum).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .layoutPriority(1)
    }
}

/// Münzfoto rund und freigestellt; ohne Foto eine ruhige Scheibe.
struct CoinPicture: View {
    let data: Data?
    let size: CGFloat

    var body: some View {
        CoinFace(image: data.flatMap { UIImage(data: $0) }, size: size)
            .accessibilityHidden(true)
    }
}

struct CoinFace: View {
    let image: UIImage?
    let size: CGFloat

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image).resizable().interpolation(.high).scaledToFill()
            } else {
                KWStyle.soft
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

/// Pflegetipps der Auswertung zu dieser Karte, als ruhiger Abschnitt; ohne Tipps nichts.
struct CareTips: View {
    @Environment(\.kwOnColor) private var isOnColor
    let tips: [String]

    var body: some View {
        if !tips.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                KWSectionTitle(T("result.care"))
                ForEach(tips, id: \.self) { tip in
                    Text(ConditionText.sentence(tip)).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.quiet(isOnColor))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
