import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite „Zapuno Voll“: was wirklich dazukommt, zwei Preise mit ihrem Zeitraum, ein Knopf.
/// Kauf und Zugang laufen über den Kern (`Purchases`).
struct FullView: View {
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var size
    @State private var once = true
    @State private var isBusy = false
    @State private var note: String?
    /// Eigener Weg hinaus (Typenschild-Foto); sonst schließt die Seite sich selbst.
    var onClose: (() -> Void)?

    private var purchases: Purchases { core.purchases }
    private var offers: Offers { Offers(purchases) }
    private var isOnce: Bool { offers.lifetime != nil && (once || offers.year == nil) }
    private var selected: Offers.Offer? { isOnce ? offers.lifetime : offers.year }
    private var large: Bool { size.isAccessibilitySize }
    /// Kleines iPhone: Der Gratis-Satz steht über den Preisen, sonst schnitte ihn der Fuß mitten durch.
    private var tight: Bool { Screen.isLow && !large }
    /// 320 pt: Die Preise gehen vor, der Gratis-Satz steht darunter.
    private var narrow: Bool { Screen.isNarrow && !large }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        CloseButton(action: close).padding(.leading, -10)
                        // Größte Schrift: Der Titel steht neben dem Kreuz, damit darunter alles Wichtige ohne Rollen Platz hat.
                        if large { Self.headline(StyleFont.titlePoints()) }
                        // Kleines iPhone: neben dem Kreuz, damit beide Preise ohne Rollen zu sehen bleiben.
                        if tight && !narrow { Spacer(minLength: 0); Trio(height: 36) }
                    }
                    if !tight && !large { Trio(height: Trio.height(in: min(Screen.size.width, 480) - 50)).padding(.leading, 1).padding(.top, 6) }
                    if !large {
                        Text(Fit.name(T("paywall.headline"), StyleFont.titlePoints(), in: Screen.size.width - 48)).font(StyleFont.title()).foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader).padding(.top, tight ? 0 : 14)
                    }
                    // Bei sehr großer Schrift zählt zuerst der Preis; was dazukommt, steht dann darunter.
                    if large {
                        freeShort.padding(.top, 4)
                        VStack(spacing: 0) { prices }.padding(.top, 8)
                    }
                    VStack(alignment: .leading, spacing: narrow ? 6 : (large ? PriceCard.between : 12)) {
                        benefit("plus.b1")
                        benefit("plus.b2")
                    }
                    .font(large ? .system(size: card.benefit) : StyleFont.text(17)).foregroundStyle(Palette.ink).padding(.top, large ? PriceCard.below : (tight ? 8 : 16))
                    if tight && !narrow { free.padding(.top, 10) }
                    if !large { VStack(alignment: .leading, spacing: 0) { prices }.padding(.top, tight ? 14 : 24) }
                    // Größte Schrift: „Wiederherstellen“ gleich darunter, damit es ohne Rollen zu erkennen ist.
                    if large { legal.padding(.top, PriceCard.toRestore) }
                    if !tight || narrow { free.padding(.top, narrow ? 28 : 24) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 480)
                .padding(.horizontal, 24).padding(.top, 4).padding(.bottom, large ? SoftBottom.height : 16)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .softBottom(large || narrow)
            footer
        }
        .pageBackground()
        .task { await purchases.loadProducts() }
        .onChange(of: purchases.hasAccess) { _, on in if on && onClose == nil { close() } }
    }

    private func close() { if let onClose { onClose() } else { nav.close(.full) } }

    private var card: PriceCard { PriceCard(Screen.size, large: large) }

    /// Titel neben dem Kreuz, in einer Zeile.
    private static func headline(_ base: CGFloat) -> some View {
        let title = T("paywall.headline")
        return Text(title).font(.system(size: Fit.size([title], in: headlineRoom(Screen.size.width), base, least: 0.5), weight: .semibold)).foregroundStyle(Palette.ink)
            .lineLimit(1).accessibilityAddTraits(.isHeader).padding(.leading, 4)
    }

    static func headlineRoom(_ screen: CGFloat) -> CGFloat { min(screen, 480) - 48 - 34 - 4 }

    private func benefit(_ key: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "checkmark").font(.system(size: large ? 20 : 16, weight: .bold)).foregroundStyle(Palette.blue).accessibilityHidden(true)
            Text(T(key))
        }
    }

    private var free: some View { Text(T("plus.free")).font(StyleFont.text(15)).foregroundStyle(Palette.sub) }

    /// Größte Schrift: „Ein Fernseher bleibt gratis.“ in einer Zeile; der ganze Satz steht weiter unten.
    private var freeShort: some View {
        let words = T("plus.free.short"), points = Fit.size([words], in: min(Screen.size.width, 480) - 48, card.free, least: 0.7)
        return Text(words).font(.system(size: points, weight: .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
    }

    // MARK: Preise

    @ViewBuilder private var prices: some View {
        if let lifetime = offers.lifetime {
            PricePill(price: lifetime.price, period: T("plus.per.once"), side: T("plus.once.note"), on: isOnce) { once = true }
                .padding(.horizontal, -8)
        }
        if let year = offers.year {
            PricePill(price: year.price, period: T("plus.per.year"), side: T("plus.year.note"), on: !isOnce) { once = false }
                .padding(.horizontal, -8).padding(.top, PriceCard.gap(large: large))
        }
        if offers.lifetime == nil && offers.year == nil {
            Text(T(purchases.isLoading ? "plus.loading" : "plus.unavailable")).font(StyleFont.text(17)).foregroundStyle(Palette.ink)
            if !purchases.isLoading && purchases.canUseDeveloperUnlock {
                TextButton(title: T("plus.test")) { purchases.setDeveloperUnlock(true) }
            }
        }
    }

    // MARK: Fuß

    /// Größte Schrift auf niedrigen iPhones: Unter dem Knopf steht nichts mehr, er hält 12 pt Abstand zum Rand.
    private var endsLow: Bool { large && Screen.isLow }
    /// Der ganze Fuß bleibt dort 74 pt hoch.
    static func foot(narrow: Bool, endsLow: Bool) -> (button: CGFloat, below: CGFloat) { (narrow || endsLow ? 52 : 60, endsLow ? 12 : 4) }

    private var footer: some View {
        let foot = Self.foot(narrow: narrow, endsLow: endsLow)
        return VStack(spacing: 8) {
            // Größte Schrift: Die Antwort des App Store steht am Knopf, sonst läge sie außerhalb des Bilds.
            if large, let note {
                Text(note).font(.system(size: card.free, weight: .semibold)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            if selected == nil && !purchases.isLoading {
                MainButton(title: T("plus.retry")) { Task { await purchases.reloadProducts() } }
            } else {
                MainButton(title: buyTitle, height: foot.button, most: large ? card.buy : nil) { Task { await buy() } }.disabled(isBusy || selected == nil)
            }
            // Größte Schrift: Betrag und Verlängerung des Jahresabos bleiben fest am Knopf.
            if large, !isOnce, let selected {
                Text(Self.renewalLine(price: selected.price))
                    .font(.system(size: smallPoints))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("paywall.renewal")
            }
            if !large { small }
        }
        .frame(maxWidth: 480)
        // Dieselbe Kante wie die Preise darüber.
        .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, foot.below)
        .frame(maxWidth: .infinity)
        .background(Palette.bg)
    }

    /// „29,99 € pro Jahr, verlängert sich“
    static func renewalLine(price: String) -> String {
        let amount: String = String(format: CoreText.current("paywall.cta.price"), price, CoreText.current("period.year"))
        return T("paywall.renewsLine", amount)
    }

    private var buyTitle: String {
        if isBusy { return T("plus.loading.buy") }
        guard large else { return T(isOnce ? "plus.buy.once" : "plus.buy.year") }
        // Größte Schrift: Der Preis steht im Knopf, dafür bleibt darüber Platz für alles, was man dafür bekommt.
        return selected.map { T(isOnce ? "plus.buy.once.price" : "plus.buy.year.price", $0.price) } ?? T("plus.buy.short")
    }

    private var small: some View {
        VStack(spacing: 4) {
            if let note { Text(note).font(StyleFont.text(15, .semibold)).foregroundStyle(Palette.ink) }
            fine
            // In einer Zeile; passt es nicht (große Schrift, lange Sprache), untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 24) { restore; terms }
                HStack(spacing: 10) { restore; terms }
                VStack(spacing: 0) { restore; terms }
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    /// Dasselbe bei größter Schrift, untereinander.
    private var legal: some View {
        VStack(spacing: 0) {
            restore
            fine.padding(.vertical, 4)
            terms
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var fine: some View {
        if let selected {
            Text(T(isOnce ? "plus.fine.once" : "plus.fine.year", selected.price)).font(.system(size: smallPoints)).foregroundStyle(Palette.sub)
        }
    }

    private var smallPoints: CGFloat { large ? min(StyleFont.points(13), card.small) : StyleFont.points(13) }

    private var restore: some View {
        link(T("plus.restore")) { Task { note = await purchases.restorePurchases().noteKey.map { T($0) } } }
    }

    @ViewBuilder private var terms: some View {
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        link(T("plus.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: smallPoints)).foregroundStyle(Palette.sub).lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func buy() async {
        guard let product = selected?.product else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            switch try await purchases.purchase(product) {
            case .active: if onClose == nil { close() }
            case .pending: note = T("plus.pending")
            case .cancelled: break
            }
        } catch {
            note = error.localizedDescription
        }
    }
}

/// Maße eines Preisfelds.
struct PriceCard {
    let height: CGFloat
    let price: CGFloat
    let period: CGFloat
    /// „Kein Abo“, „Jederzeit kündbar“: bei größter Schrift in einer eigenen Zeile unter dem Zeitraum.
    let note: CGFloat
    /// Was dazukommt.
    let benefit: CGFloat
    /// Größte Schrift: der Satz unter dem Titel, die Aufschrift des Knopfs, Wiederherstellen und Bedingungen.
    let free: CGFloat
    let buy: CGFloat
    let small: CGFloat
    let radius: CGFloat
    let edge: CGFloat
    let mark: CGFloat
    /// Der Zeitraum steht neben dem Betrag statt darunter.
    let isShort: Bool

    /// Größte Schrift: Beide Preise stehen mit Zeitraum und Bedingung ganz da und darunter ganz, was man dafür bekommt. Auf kleinen
    /// Bildschirmen (320 pt breit oder unter 750 hoch) wird es dafür knapper.
    init(_ screen: CGSize, large: Bool) {
        isShort = large && (screen.height < 750 || screen.width < 360)
        if !large {
            height = screen.width < 360 ? 84 : 104; price = 32; period = 20; note = 15; benefit = 17; free = 15; buy = 17; small = 13
            radius = 52; edge = PriceSide.edge(screen.width); mark = 21
        } else if isShort {
            height = 76; price = 26; period = 18; note = 18; benefit = 21; free = 20; buy = 24; small = 21; radius = 38; edge = 24; mark = 24
        } else {
            height = 132; price = 40; period = 26; note = 24; benefit = 28; free = 26; buy = 32; small = 26; radius = 60; edge = 32; mark = 32
        }
    }

    /// Größte Schrift: zwischen den Preisen und dem ersten Vorteil, zwischen den Vorteilen, bis „Wiederherstellen“.
    static let below: CGFloat = 14, between: CGFloat = 10, toRestore: CGFloat = 6

    /// Steht der Zeitraum neben diesem Betrag? Nur, wo er dafür höchstens ein Fünftel kleiner wird. Dazu seine Größe.
    func periodLook(_ price: String, _ period: String, screen: CGFloat) -> (beside: Bool, size: CGFloat) {
        let rest = room(screen) - Fit.width(price, self.price) - 8, size = Fit.size([period], in: rest, self.period, least: 0.1, weight: .medium)
        if isShort && size >= 0.8 * self.period { return (true, size) }
        return (false, Fit.size([period], in: room(screen), self.period, least: 0.5, weight: .medium))
    }

    /// Platz für die Zeilen neben dem Haken.
    func room(_ screen: CGFloat) -> CGFloat { min(screen, 480) - 32 - 2 * edge - mark - 10 }

    /// Der Hinweis bei größter Schrift: eine Zeile, höchstens ein Viertel kleiner, sonst zwei.
    func noteLines(_ text: String, screen: CGFloat) -> (lines: [String], size: CGFloat) {
        let one = Fit.size([text], in: room(screen), note, least: 0.1, weight: .regular)
        return one >= 0.75 * note ? ([text], one) : PriceSide.fit(text, in: room(screen), note)
    }

    static func gap(large: Bool) -> CGFloat { large ? 8 : (Screen.isNarrow ? 10 : 14) }
}

/// Mehrere Fernseher, jeder in einer Farbe des Pults und in seinem Zimmer: was „Voll“ dazugibt.
struct Trio: View {
    let height: CGFloat

    static let rooms = ["plus.room.1", "plus.room.2", "plus.room.3"]

    /// Alle drei Namen gleich groß, je in einer Zeile mit 8 pt Rand. nil: In den kleinen Fernsehern neben dem Kreuz ist kein Platz.
    static func points(_ names: [String], height: CGFloat) -> CGFloat? {
        height < 60 ? nil : Fit.size(names, in: height * 4 / 3 - 16, 17, least: 0.5)
    }

    /// So hoch, dass die drei von Rand zu Rand reichen: dreimal 4 : 3 und zwei Lücken.
    static func height(in width: CGFloat) -> CGFloat { width / (4 + 4 / 9) }

    var body: some View {
        let names = Self.rooms.map { T($0) }, points = Self.points(names, height: height)
        let looks = [(Palette.markChannel, Palette.onEchoChannel), (Palette.blue, Palette.onBlue), (Palette.markTone, Palette.onMute)]
        HStack(spacing: height * 2 / 9) {
            ForEach(looks.indices, id: \.self) { i in
                TVDrawing(size: CGSize(width: height * 4 / 3, height: height), line: 2, color: Palette.tvEdge) {
                    ZStack {
                        RoundedRectangle(cornerRadius: height * 0.19, style: .continuous).fill(looks[i].0)
                        if let points { Text(names[i]).font(.system(size: points, weight: .semibold)).foregroundStyle(looks[i].1).lineLimit(1).fixedSize() }
                    }
                }
            }
        }
        .padding(.bottom, height * 0.1 + 1)
        .accessibilityHidden(true)
    }
}

/// „Kein Abo“, „Jederzeit kündbar“ neben dem Preis: eine Zeile, sonst zwei möglichst gleich lange. Kein Wort wird abgeschnitten.
enum PriceSide {
    /// Rand der Pille links und rechts.
    static func edge(_ screen: CGFloat) -> CGFloat { screen < 360 ? 24 : 34 }

    static func room(_ price: String, _ period: String, screen: CGFloat) -> CGFloat {
        let left = max(Fit.width(price, 32), Fit.width(period, 20, .medium))
        // Zwischen Preis und Hinweis liegen zweimal 10 pt Luft.
        return min(screen, 512) - 32 - 2 * edge(screen) - 22 - left
    }

    static func fit(_ text: String, in room: CGFloat, _ size: CGFloat) -> (lines: [String], size: CGFloat) {
        if Fit.width(text, size, .regular) <= room { return ([text], size) }
        let two = EchoText(text, size: 40).lines
        return (two, Fit.size(two, in: room, size, least: 0.1, weight: .regular))
    }
}

/// Ein Preis als Pille: Betrag, direkt darunter sein Zeitraum. Gewählt = Fläche, Rand und Haken.
private struct PricePill: View {
    @Environment(\.dynamicTypeSize) private var size
    let price: String
    let period: String
    let side: String
    let on: Bool
    let action: () -> Void

    var body: some View {
        // Der Betrag bleibt auf 320 pt Breite einzeilig neben seinem Haken.
        let large = size.isAccessibilitySize, card = PriceCard(Screen.size, large: large)
        let room = card.room(Screen.size.width), below = card.noteLines(side, screen: Screen.size.width), shape = RoundedRectangle(cornerRadius: card.radius, style: .circular)
        let look = PriceSide.fit(side, in: PriceSide.room(price, period, screen: Screen.size.width), StyleFont.points(15))
        let span = card.periodLook(price, period, screen: Screen.size.width)
        let line = span.beside ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    line {
                        Text(price).font(.system(size: large ? Fit.size([price], in: room, card.price, least: 0.5) : card.price, weight: .semibold)).monospacedDigit()
                        Text(period).font(.system(size: large ? span.size : card.period, weight: .medium))
                    }
                    if large { Text(below.lines.joined(separator: "\n")).font(.system(size: below.size)) }
                }
                .foregroundStyle(Palette.ink)
                .fixedSize()
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 8) {
                    Image(systemName: on ? "checkmark" : "circle").font(.system(size: card.mark, weight: on ? .bold : .regular))
                        .foregroundStyle(on ? Palette.blue : Palette.rim)
                    if !large { Text(look.lines.joined(separator: "\n")).font(.system(size: look.size)).foregroundStyle(Palette.sub).multilineTextAlignment(.trailing).fixedSize() }
                }
            }
            .padding(.horizontal, card.edge).padding(.vertical, large ? 6 : 0)
            .frame(maxWidth: .infinity, minHeight: card.height)
            .background(on ? Palette.steer : Palette.bg, in: shape)
            .overlay(shape.strokeBorder(on ? Palette.blue : Palette.rim, lineWidth: on ? 2.5 : 1.5))
            .contentShape(shape)
        }
        .buttonStyle(PressShrink())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(price + " " + period + ", " + side)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { action() }
    }
}
