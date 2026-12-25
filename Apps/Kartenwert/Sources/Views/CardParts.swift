import SwiftUI
import SwiftData
import CoreMotion
import PhotoCore

/// Seitenverhältnis einer Sammelkarte (63 × 88 mm).
let cardAspect: CGFloat = 63.0 / 88.0

/// Kartenbild in Kartenform, überall gleich; ohne Foto eine ruhige Fläche mit Namen.
struct CardThumb: View {
    let data: Data?
    let name: String
    var width: CGFloat = 52

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                CardPlaceholder(name: name, width: width)
            }
        }
        .frame(width: width, height: width / cardAspect)
        .clipShape(RoundedRectangle(cornerRadius: max(width * 0.05, 3), style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: max(width * 0.05, 3), style: .continuous).strokeBorder(KWStyle.pocket, lineWidth: 0.5) }
        .accessibilityHidden(true)
    }
}

/// Karte ohne gespeichertes Foto.
struct CardPlaceholder: View {
    let name: String
    let width: CGFloat

    var body: some View {
        ZStack {
            KWStyle.soft
            RoundedRectangle(cornerRadius: width * 0.03, style: .continuous)
                .strokeBorder(KWStyle.pocket, lineWidth: 1)
                .padding(width * 0.06)
            Text(width >= 80 ? name : String(name.prefix(1)))
                .font(.system(size: max(width * 0.11, 12), weight: .medium))
                .foregroundStyle(KWStyle.mute)
                .multilineTextAlignment(.center)
                .lineLimit(4)
                .minimumScaleFactor(0.7)
                .padding(width * 0.12)
        }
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
    /// Höchstens einmal am Tag je Karte; auch eine erfolglose Abfrage wird gemerkt.
    static func refresh(_ card: CollectedCard, context: ModelContext) async -> Bool {
        guard Valuation.canAskMarket(card), let analysis = card.analysis else { return false }
        let quote = await LivePrices.fetch(for: analysis.card, currency: card.currencyCode)
        // Während der Abfrage gelöscht oder korrigiert: Der Preis gehört nicht mehr zu dieser Karte.
        guard !card.isDeleted, card.modelContext != nil, card.analysis?.card == analysis.card else { return false }
        if let quote { card.apply(quote) } else { card.marketTriedAt = .now }
        try? context.save()
        return quote != nil
    }

    /// Mehrere Karten nacheinander, mit kleiner Pause (die Datenbanken bitten darum).
    static func refreshAll(_ cards: [CollectedCard], context: ModelContext) async -> Int {
        var updated = 0
        for card in cards {
            if Task.isCancelled { break }
            if await refresh(card, context: context) { updated += 1 }
            try? await Task.sleep(nanoseconds: 150_000_000)
        }
        return updated
    }
}

/// Zeile für Listen: Bild, Name, Angaben, rechts der Preis. In sehr großer Schrift steht der Preis unter dem Namen.
struct PieceRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: Data?
    let isCoin: Bool
    let title: String
    let detail: String
    let price: String
    let hasPrice: Bool

    init(card: CollectedCard) {
        let basis = card.priceBasis
        photo = card.photo
        isCoin = false
        title = card.name
        detail = [card.setName, card.number].filter { !$0.isEmpty }.joined(separator: " · ")
        price = Valuation.priceText(basis, currency: card.currencyCode)
        hasPrice = basis.isProven
    }

    init(coin: CollectedCoin) {
        let basis = coin.priceBasis
        photo = coin.photo
        isCoin = true
        title = coin.name
        detail = coin.analysis?.coin.issueLine ?? coin.country
        price = Valuation.priceText(basis, currency: coin.currencyCode)
        hasPrice = basis.isProven
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            if isCoin {
                CoinPicture(data: photo, size: 48).frame(width: 48)
            } else {
                CardThumb(data: photo, name: title, width: 48)
            }
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) { texts; priceView }
                Spacer(minLength: 0)
            } else {
                VStack(alignment: .leading, spacing: 3) { texts }
                Spacer(minLength: 8)
                priceView
            }
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var texts: some View {
        Text(title)
            .font(KWStyle.body(16, weight: .semibold, relativeTo: .headline))
            .lineLimit(2)
            .multilineTextAlignment(.leading)
        if !detail.isEmpty {
            Text(detail)
                .font(KWStyle.body(13, relativeTo: .footnote))
                .foregroundStyle(KWStyle.mute)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
    }

    private var priceView: some View {
        Text(price)
            .font(hasPrice ? KWStyle.price(16, relativeTo: .headline) : KWStyle.body(14, relativeTo: .subheadline))
            .foregroundStyle(hasPrice ? KWStyle.fg : KWStyle.mute)
            .lineLimit(1)
            .layoutPriority(1)
    }
}

/// Münzfoto rund; ohne Foto ein schlichter Rand.
struct CoinPicture: View {
    let data: Data?
    let size: CGFloat

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                KWStyle.soft
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay { Circle().strokeBorder(KWStyle.pocket, lineWidth: 1) }
        .accessibilityHidden(true)
    }
}

extension View {
    /// Messring um eine Münze, das runde Gegenstück zum Messrahmen der Karten.
    func coinRing() -> some View {
        padding(16).background {
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let outer = min(size.width, size.height) / 2 - 1
                var ticks = Path()
                for index in 0..<72 {
                    let angle = CGFloat(index) * 5 * .pi / 180
                    let inner = outer - (index % 9 == 0 ? 9 : 4)
                    ticks.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner))
                    ticks.addLine(to: CGPoint(x: center.x + cos(angle) * outer, y: center.y + sin(angle) * outer))
                }
                context.stroke(ticks, with: .color(KWStyle.tick), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
            }
            .accessibilityHidden(true)
        }
    }
}
