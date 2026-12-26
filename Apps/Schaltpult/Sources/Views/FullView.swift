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
                    if large { VStack(spacing: 0) { prices }.padding(.top, 8) }
                    VStack(alignment: .leading, spacing: narrow ? 6 : 12) {
                        benefit("plus.b1")
                        benefit("plus.b2")
                    }
                    .font(large ? .system(size: card.benefit) : StyleFont.text(17)).foregroundStyle(Palette.ink).padding(.top, large ? PriceCard.below : (tight ? 8 : 16))
                    if tight && !narrow { free.padding(.top, 10) }
                    if !large { VStack(alignment: .leading, spacing: 0) { prices }.padding(.top, tight ? 14 : 24) }
                    if !tight || narrow { free.padding(.top, narrow ? 28 : 24) }
                    if large { small.padding(.top, 24) }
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

    private var footer: some View {
        VStack(spacing: 8) {
            if large, let selected {
                // Der Preis mit seinem Zeitraum bleibt immer neben dem Kaufknopf stehen.
                let line = selected.price + " " + T(isOnce ? "plus.per.once" : "plus.per.year")
                Text(line).font(.system(size: Fit.size([line], in: Screen.size.width - 32, card.total, least: 0.6), weight: .semibold))
                    .foregroundStyle(Palette.ink).lineLimit(1)
            }
            if selected == nil && !purchases.isLoading {
                MainButton(title: T("plus.retry")) { Task { await purchases.reloadProducts() } }
            } else {
                MainButton(title: buyTitle, height: narrow ? 52 : 60) { Task { await buy() } }.disabled(isBusy || selected == nil)
            }
            if !large { small }
        }
        .frame(maxWidth: 480)
        // Dieselbe Kante wie die Preise darüber.
        .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 4)
        .frame(maxWidth: .infinity)
        .background(Palette.bg)
    }

    private var buyTitle: String {
        if isBusy { return T("plus.loading.buy") }
        return T(large ? "plus.buy.short" : (isOnce ? "plus.buy.once" : "plus.buy.year"))
    }

    private var small: some View {
        VStack(spacing: 4) {
            if let note { Text(note).font(StyleFont.text(15, .semibold)).foregroundStyle(Palette.ink) }
            if let selected {
                Text(T(isOnce ? "plus.fine.once" : "plus.fine.year", selected.price)).font(StyleFont.text(13)).foregroundStyle(Palette.sub)
            }
            // In einer Zeile; passt es nicht (große Schrift, lange Sprache), untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 24) { links }
                HStack(spacing: 10) { links }
                VStack(spacing: 0) { links }
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var links: some View {
        link(T("plus.restore")) { Task { note = T(await purchases.restore() ? "plus.restore.ok" : "plus.restore.none") } }
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        link(T("plus.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(StyleFont.text(13)).foregroundStyle(Palette.sub).lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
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
    /// Was dazukommt, und die Preiszeile über dem Knopf.
    let benefit: CGFloat
    let total: CGFloat
    let radius: CGFloat
    let edge: CGFloat
    let mark: CGFloat

    /// Größte Schrift: Beide Preise stehen mit Zeitraum und Bedingung ganz da und darunter ganz, was man zuerst dafür bekommt. Auf kleinen
    /// Bildschirmen (320 pt breit oder unter 600 hoch) wird es dafür knapper.
    init(_ screen: CGSize, large: Bool) {
        if !large {
            height = screen.width < 360 ? 84 : 104; price = 32; period = 20; note = 15; benefit = 17; total = 17
            radius = 52; edge = PriceSide.edge(screen.width); mark = 21
        } else if screen.height < 600 || screen.width < 360 {
            height = 92; price = 28; period = 18; note = 18; benefit = 24; total = 26; radius = 44; edge = 26; mark = 26
        } else {
            height = 132; price = 40; period = 26; note = 24; benefit = 28; total = 34; radius = 60; edge = 32; mark = 32
        }
    }

    /// Zwischen den Preisen und dem ersten Vorteil, größte Schrift.
    static let below: CGFloat = 16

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
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(price).font(.system(size: large ? Fit.size([price], in: room, card.price, least: 0.5) : card.price, weight: .semibold)).monospacedDigit()
                    Text(period).font(.system(size: large ? Fit.size([period], in: room, card.period, least: 0.5) : card.period, weight: .medium))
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
            .padding(.horizontal, card.edge).padding(.vertical, large ? 8 : 0)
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
