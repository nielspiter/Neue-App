import SwiftUI
import SwiftData
import PhotoCore
import UIKit
import UserNotifications

/// „Wache“ (SOLL.md P5): Abstand zum Wunschpreis ist die Hauptinfo, der Preis steht groß rechts.
struct WatchListView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    /// Mitteilungen in den iPhone-Einstellungen abgeschaltet: ohne Mitteilung kein Nutzen, deshalb sichtbar warnen.
    @State private var notificationsOff = false
    @Environment(\.jetzt) private var now
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var path: [UUID] = []
    @Query(sort: \Watch.createdAt, order: .reverse) private var all: [Watch]

    private var watches: [Watch] {
        all.filter { !$0.archived && !$0.isPurchased }.sorted(by: PriceRules.closestFirst)
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if watches.isEmpty { emptyStart } else { list }
            }
            .background(Palette.paper)
            .navigationDestination(for: UUID.self) { id in
                if let w = all.first(where: { $0.uuid == id }) { WatchDetailView(watch: w) }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task { await refreshNotificationState() }
            .task {
                guard ShotDemo.openDetail else { return }
                // Die Beispiele kommen erst kurz nach dem Erscheinen dazu.
                for _ in 0..<20 where path.isEmpty {
                    try? await Task.sleep(for: .milliseconds(300))
                    if path.isEmpty, let w = watches.first { path = [w.uuid] }
                }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Task { await refreshNotificationState() } }
            }
        }
    }

    private var list: some View {
        let top = watches.first, hit = top.map { PriceRules.status($0) == .reached } ?? false
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hat die App etwas zu sagen, ersetzt dieser Satz den Titel.
                if !hit { ScreenTitle(T("tab.watch")).padding(.top, 4) }
                if notificationsOff { notificationWarning }
                if let top { hero(top, hit: hit) }
                if watches.count == 1 {
                    Text(T("tip.share")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                }
                if watches.count > 1 {
                    // Vor der ersten Zeile liegt schon die gelbe Linie; nach dem Knopf trennt eine Haarlinie.
                    Spacer(minLength: 0).frame(height: 16)
                    if hit { GaugeRule() }
                }
                ForEach(watches.dropFirst()) { w in
                    open(w) { WatchRow(watch: w, now: now) }
                    GaugeRule()
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 16)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .refreshable {
            await WatchService.checkAll(watches, force: true) { try? context.save() }
            try? context.save()
        }
    }

    /// Oben die Wache, die dem Ziel am nächsten ist. Beim Treffer steht der Weg zum Shop gleich darunter, bei sehr großer Schrift vor dem Bild.
    @ViewBuilder private func hero(_ top: Watch, hit: Bool) -> some View {
        let big = typeSize.isAccessibilitySize
        open(top) { NextHitHero(watch: top, now: now, part: hit && big ? .head : .all) }
        if hit, let url = top.shopURL {
            BlockButton(title: top.shopButton, oneLine: true) { openURL(url) }
                .padding(.top, big ? 20 : 12)
                .accessibilityIdentifier("hitShop")
        }
        if hit, big { NextHitHero(watch: top, now: now, part: .rest).padding(.top, 20).accessibilityHidden(true) }
    }

    /// Antippen öffnet die Wache, langes Drücken bietet Löschen an.
    private func open<Label: View>(_ w: Watch, @ViewBuilder label: () -> Label) -> some View {
        NavigationLink(value: w.uuid, label: label)
            .buttonStyle(.plain)
            .contextMenu {
                Button(role: .destructive) { delete(w) } label: { SwiftUI.Label(T("action.delete"), systemImage: "trash") }
            }
    }

    @MainActor private func refreshNotificationState() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationsOff = settings.authorizationStatus == .denied
    }

    /// Warnzeile: Mitteilungen sind aus. Ein Tipp öffnet die Mitteilungs-Einstellungen dieser App.
    private var notificationWarning: some View {
        VStack(spacing: 0) {
            FlexRow {
                Image(systemName: "bell.slash").font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.up)
                Text(T("list.notif.off")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                FlexGap()
                Button {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("list.notif.open")).font(Typo.text(15, .medium)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("openNotificationSettings")
            }
            .padding(.vertical, 8)
            GaugeRule()
        }
        .padding(.top, 8)
    }

    /// Leerer Anfang: die noch ungezeichnete Treppe, eine Frage und zwei Wege. Die Treppe nimmt nur, was an Höhe übrig bleibt.
    private var emptyStart: some View {
        VStack(alignment: .leading, spacing: 0) {
            EmptyStairs().frame(maxWidth: .infinity, minHeight: 120, maxHeight: 380).layoutPriority(-1)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("empty.title")).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityAddTraits(.isHeader)
                BlockButton(title: T("empty.photo"), symbol: "camera") { open(byLink: false) }.padding(.top, 24)
                Button { open(byLink: true) } label: {
                    Text(T("empty.link")).font(Typo.text(17, .medium)).foregroundStyle(Palette.accent)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, 8)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 12)
            Spacer(minLength: 0).layoutPriority(-2)
        }
        .padding(.top, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func open(byLink: Bool) {
        nav.addByLink = byLink
        nav.showAdd = true
    }

    private func delete(_ w: Watch) {
        context.delete(w)
        try? context.save()
        Task { await WatchService.replanDeadlines(context) }
    }
}

/// Eine Wache: links Name und Treppe, rechts der heutige Preis und was bis zum Ziel fehlt. Den Shop nennt die Wache selbst.
struct WatchRow: View {
    let watch: Watch
    let now: Date
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }
    private var name: String { watch.title.isEmpty ? watch.displayShop : watch.title }

    /// Der Preis, der mit dem Wunschpreis verglichen wird; steckt Versand darin, wird das dazu gesagt.
    static func priceText(_ watch: Watch) -> String {
        guard let total = watch.currentTotal else { return "–" }
        let text = total.money(watch.currency)
        return (watch.shipping ?? 0) > 0 ? T("list.inclShipping", text) : text
    }

    var body: some View {
        layout
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .leading)
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([name, Self.priceText(watch), StatusText.spoken(watch)].compactMap { $0 }.joined(separator: ", "))
    }

    @ViewBuilder private var layout: some View {
        if big {
            VStack(alignment: .leading, spacing: 8) { left; right }
        } else {
            HStack(alignment: .center, spacing: 12) {
                left.frame(maxWidth: .infinity, alignment: .leading)
                right
            }
        }
    }

    private var left: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink).lineLimit(big ? nil : 2)
                .fixedSize(horizontal: false, vertical: true)
            if watch.current != nil {
                if let target = watch.targetPrice, target > 0 {
                    ScaleStairs(steps: watch.steps, target: target, now: now)
                } else {
                    StairLine(steps: watch.steps, target: nil, now: now, big: false).frame(width: 120, height: ScaleStairs.height)
                }
            }
        }
    }

    private var right: some View {
        VStack(alignment: big ? .leading : .trailing, spacing: 4) {
            Text(watch.currentTotal.map { $0.money(watch.currency) } ?? "–")
                .font(Typo.text(17, .semibold).monospacedDigit()).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
            StatusText(watch: watch, small: true)
            ShippingNote(watch: watch)
        }
        .multilineTextAlignment(big ? .leading : .trailing)
        // Preis und Ziel brechen nie um; dafür darf der Name es.
        .fixedSize(horizontal: !big, vertical: false)
    }
}

/// Die eine Aussage zu einer Wache: was bis zum Ziel fehlt, erreicht oder was nicht stimmt.
struct StatusText: View {
    let watch: Watch
    var small = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let problem = Self.problem(watch) {
            Text(problem).font(small ? Typo.label : Typo.text(15, .semibold)).foregroundStyle(Palette.up)
                .frame(width: small && !typeSize.isAccessibilitySize ? 170 : nil, alignment: small ? .trailing : .leading)
                .fixedSize(horizontal: false, vertical: true)
        } else if watch.current != nil {
            GapLine(current: watch.currentTotal, target: watch.targetPrice, currency: watch.currency, small: small)
        }
    }

    /// Nicht lieferbar, Fehler oder andere Währung stehen statt des Abstands.
    static func problem(_ watch: Watch) -> String? {
        switch PriceRules.status(watch) {
        case .soldOut: return T("status.soldOut")
        case .hint(let code): return PriceRules.errorText(code)
        case .currency(let code): return T("status.currency", code)
        case .reached, .left, .none: return nil
        }
    }

    static func spoken(_ watch: Watch) -> String? {
        if let problem = problem(watch) { return problem }
        switch PriceRules.status(watch) {
        case .reached: return T("status.reached")
        case .left(let gap): return watch.targetPrice.map { GapLine.sentence(gap: gap, target: $0, currency: watch.currency) }
        default: return watch.current != nil && watch.targetPrice == nil ? T("target.none") : nil
        }
    }
}

/// „mit 4,90 € Versand“, nur wenn der Versand in der großen Zahl steckt.
struct ShippingNote: View {
    let watch: Watch

    var body: some View {
        if let ship = watch.shipping, ship > 0, watch.current != nil {
            Text(T("price.withShipping", ship.money(watch.currency))).font(Typo.label).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Name des Bereichs oben, in jeder Schriftgröße höchstens 40 pt.
struct ScreenTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(Typo.head(30)).foregroundStyle(Palette.ink)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Die Wache, die dem Wunschpreis am nächsten ist: Preis, was noch fehlt, Treppe über die volle Breite.
/// Ist der Wunschpreis erreicht, wird daraus der Treffer: ein Satz, der Preis und die angeschlagene Goldlinie.
struct NextHitHero: View {
    /// Beim Treffer in sehr großer Schrift steht der Knopf zwischen Kopf und Rest.
    enum Part { case all, head, rest }

    let watch: Watch
    let now: Date
    var part: Part = .all
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }
    private var hit: Bool { PriceRules.status(watch) == .reached }
    private var price: String { watch.currentTotal.map { $0.money(watch.currency) } ?? "–" }
    private var name: String { watch.title.isEmpty ? watch.displayShop : watch.title }
    /// Höhe der Treppe bis zur Linie.
    private var hitHeight: CGFloat { big ? 110 : Screen.isSmall ? 104 : 138 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            switch part {
            case .all: if hit { hitHead; hitRest } else { everyday }
            case .head: hitHead
            case .rest: hitRest
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(hit ? .isHeader : [])
    }

    private var spoken: String {
        let ship = shippingText.isEmpty ? "" : " " + shippingText
        if hit { return [T("hit.title"), name, price + ship, shopText, below ?? ""].filter { !$0.isEmpty }.joined(separator: ". ") }
        return [name, price + ship, StatusText.spoken(watch)].compactMap { $0 }.joined(separator: ", ")
    }

    @ViewBuilder private var everyday: some View {
        nameText(.semibold).padding(.top, 20)
        BigPrice(price)
        StatusText(watch: watch)
        ShippingNote(watch: watch).padding(.top, 4)
        if watch.current != nil {
            StairLine(steps: watch.steps, target: watch.targetPrice, now: now, bleed: 20)
                .frame(height: 128).padding(.horizontal, -20).padding(.top, 12)
        }
    }

    @ViewBuilder private var hitHead: some View {
        Text(T("hit.title")).font(Typo.text(28, .semibold, .title)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.top, 8)
        BigPrice(price).padding(.top, 8)
        nameText(.regular).padding(.top, 4)
    }

    /// „5,00 € unter Ihrem Wunschpreis“, wenn es noch günstiger ist als gewünscht.
    private var below: String? {
        guard let target = watch.targetPrice, let total = watch.currentTotal, target - total > 0.004 else { return nil }
        return T("list.next.below", (target - total).money(watch.currency))
    }

    private var shippingText: String {
        guard let ship = watch.shipping, ship > 0 else { return "" }
        return T("price.withShipping", ship.money(watch.currency))
    }

    /// „bei shop-c.example“.
    private var shopText: String { watch.shopName.isEmpty ? "" : T("hit.at", watch.shopName) }

    @ViewBuilder private var hitRest: some View {
        if let below {
            Text(below).font(Typo.label).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
        placeLine
        if let target = watch.targetPrice {
            RingingStairs(steps: watch.steps, target: target, key: PlayedHits.key(watch.uuid, price: watch.steps.last?.price ?? 0))
                .frame(height: hitHeight + StringGeometry.below).padding(.top, 12)
                // Die Linie läuft von Bildkante zu Bildkante.
                .padding(.horizontal, -20)
        }
    }

    /// Bei wem es diesen Preis gibt, steht hier ohne Tippen: in einer Zeile oder in zweien, nie mit einem Punkt am Ende.
    /// Bei sehr großer Schrift nennt der Knopf direkt darüber den Laden schon.
    @ViewBuilder private var placeLine: some View {
        let parts = Self.placeParts(shop: big && watch.shopURL != nil ? "" : shopText, shipping: shippingText)
        if !parts.isEmpty {
            Group {
                if big {
                    placeColumn(parts)
                } else {
                    ViewThatFits(in: .horizontal) {
                        Text(parts.joined(separator: " · ")).lineLimit(1)
                        placeColumn(parts)
                    }
                }
            }
            .font(Typo.label).foregroundStyle(Palette.muted)
        }
    }

    static func placeParts(shop: String, shipping: String) -> [String] { [shop, shipping].filter { !$0.isEmpty } }

    private func placeColumn(_ parts: [String]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(parts, id: \.self) { Text($0).fixedSize(horizontal: false, vertical: true) }
        }
    }

    private func nameText(_ weight: Font.Weight) -> some View {
        Text(name).font(Typo.text(17, weight, .headline)).foregroundStyle(Palette.ink)
            .lineLimit(big ? nil : 2).fixedSize(horizontal: false, vertical: true)
    }
}

/// Kleine iPhones (unter 700 pt hoch) bekommen niedrigere Treppen.
@MainActor
enum Screen {
    static var isSmall: Bool { UIScreen.main.bounds.height < 700 }
}
