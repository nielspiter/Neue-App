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
                try? await Task.sleep(for: .milliseconds(800))
                if path.isEmpty, let w = watches.first { path = [w.uuid] }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Task { await refreshNotificationState() } }
            }
        }
    }

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                if let top = watches.first {
                    NavigationLink(value: top.uuid) { NextHitHero(watch: top) }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) { delete(top) } label: { Label(T("action.delete"), systemImage: "trash") }
                        }
                }
                if let top = watches.first, PriceRules.status(top) == .reached, let url = top.url {
                    BlockButton(title: T("hit.shop")) { openURL(url) }
                        .padding(.top, 8)
                        .accessibilityIdentifier("hitShop")
                }
                if watches.count == 1 {
                    Text(T("tip.share")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                }
                if watches.count > 1 {
                    Spacer(minLength: 0).frame(height: 18)
                    GaugeRule()
                }
                ForEach(watches.dropFirst()) { w in
                    NavigationLink(value: w.uuid) { WatchRow(watch: w) }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) { delete(w) } label: { Label(T("action.delete"), systemImage: "trash") }
                        }
                    GaugeRule()
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 24)
        }
        .refreshable {
            await WatchService.checkAll(watches, force: true) { try? context.save() }
            try? context.save()
        }
    }

    @MainActor private func refreshNotificationState() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationsOff = settings.authorizationStatus == .denied
    }

    /// Warnzeile: Mitteilungen sind aus. Ein Tipp öffnet die Mitteilungs-Einstellungen dieser App.
    private var notificationWarning: some View {
        FlexRow {
            Image(systemName: "bell.slash").font(.system(size: 17, weight: .bold)).foregroundStyle(Palette.up)
            Text(T("list.notif.off")).font(Typo.text(14, .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            FlexGap()
            Button {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            } label: {
                Text(T("list.notif.open").upper).font(Typo.label).foregroundStyle(Palette.onAccent)
                    .padding(.horizontal, 12).padding(.vertical, 8).frame(minHeight: 44).background(Palette.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("openNotificationSettings")
        }
        .padding(12)
        .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)).overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.up, lineWidth: 1))
        .padding(.top, 10)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            ScreenTitle(T("tab.watch"))
            if notificationsOff && !watches.isEmpty { notificationWarning }
        }
        .padding(.top, 16)
    }

    /// Leerer Anfang: die noch ungezeichnete Treppe, eine Frage und ein Knopf in Daumennähe.
    private var emptyStart: some View {
        VStack(alignment: .leading, spacing: 20) {
            header.padding(.horizontal, 20)
            EmptyStairs().frame(maxWidth: .infinity, minHeight: 100, maxHeight: 320)
            VStack(alignment: .leading, spacing: 12) {
                Text(T("empty.title")).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                BlockButton(title: T("empty.photo"), symbol: "camera") { open(byLink: false) }
                Button { open(byLink: true) } label: {
                    Text(T("empty.link")).font(Typo.text(16, .medium)).foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.horizontal, 20).padding(.bottom, 12)
            Spacer(minLength: 0)
        }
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

/// Eine Wache: links Name und Treppe, rechts zuerst der Abstand zum Ziel, darunter klein der Preis. Den Shop nennt die Wache selbst.
struct WatchRow: View {
    let watch: Watch
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Der Preis, der mit dem Wunschpreis verglichen wird; steckt Versand darin, steht das dabei.
    static func priceText(_ watch: Watch) -> String {
        guard let total = watch.currentTotal else { return "–" }
        let text = total.money(watch.currency)
        return (watch.shipping ?? 0) > 0 ? T("list.inclShipping", text) : text
    }

    var body: some View {
        FlexRow(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(watch.title.isEmpty ? watch.displayShop : watch.title)
                    .font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink).lineLimit(big ? nil : 2)
                if watch.current != nil {
                    if let target = watch.targetPrice, target > 0 {
                        ScaleStairs(prices: watch.sortedMarks.suffix(10).map { $0.price + max(0, watch.shipping ?? 0) }, target: target)
                    } else {
                        StairLine(watch: watch).frame(width: 120, height: ScaleStairs.height)
                    }
                }
            }
            FlexGap()
            VStack(alignment: big ? .leading : .trailing, spacing: 4) {
                StatusText(watch: watch, size: 17, weight: .semibold)
                Text(Self.priceText(watch)).font(Typo.text(14).monospacedDigit()).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(big ? .leading : .trailing)
        }
        .padding(.vertical, 11)
        .frame(minHeight: 84)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Die eine Aussage zu einer Wache: Abstand, erreicht oder was fehlt.
struct StatusText: View {
    let watch: Watch
    let size: CGFloat
    var weight: Font.Weight = .medium

    var body: some View {
        if let (text, color) = content {
            Text(text).font(Typo.text(size, weight).monospacedDigit()).foregroundStyle(color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var content: (String, Color)? {
        switch PriceRules.status(watch) {
        case .soldOut: return (T("status.soldOut"), Palette.up)
        case .hint(let code): return (PriceRules.errorText(code), Palette.up)
        case .currency(let code): return (T("status.currency", code), Palette.up)
        case .reached: return (T("status.reached"), Palette.down)
        case .left(let gap): return (T("status.left", gap.money(watch.currency)), Palette.ink)
        case .none: return nil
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

/// Entwurf „Nächster Treffer“: die Wache, die dem Wunschpreis am nächsten ist, riesig mit ihrer Treppe über die volle Breite;
/// alle übrigen als schmale Zeilen darunter – bewusste Ungleichheit statt gleich großer Karten.
/// Ist der Wunschpreis erreicht, wird daraus der Treffer: Preis, ein Satz und die angeschlagene Goldlinie.
struct NextHitHero: View {
    let watch: Watch
    @Environment(\.dynamicTypeSize) private var typeSize

    private var hit: Bool { PriceRules.status(watch) == .reached }
    private var price: String { watch.currentTotal.map { $0.money(watch.currency) } ?? "–" }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !hit, !typeSize.isAccessibilitySize {
                Text(T("list.next")).font(Typo.label).foregroundStyle(Palette.muted)
            }
            Text(watch.title.isEmpty ? watch.displayShop : watch.title)
                .font(Typo.text(18, .semibold, .headline)).foregroundStyle(Palette.ink)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
            if hit { hitPart } else if typeSize.isAccessibilitySize {
                bigPrice
                StatusText(watch: watch, size: 17)
                stairs
                targetLabel(named: true)
                ShippingNote(watch: watch)
            } else {
                bigPrice
                ShippingNote(watch: watch)
                stairs
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    StatusText(watch: watch, size: 17)
                    Spacer(minLength: 0)
                    targetLabel(named: false)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 18)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var bigPrice: some View {
        Text(price).font(Typo.price(60, .bold, .largeTitle)).foregroundStyle(Palette.ink)
            .minimumScaleFactor(0.5).lineLimit(1)
            .numberEdge(price, size: 60)
    }

    /// Der Wunschpreis steht direkt unter seiner gelben Linie.
    @ViewBuilder private func targetLabel(named: Bool) -> some View {
        if let target = watch.targetPrice, watch.current != nil {
            Text((named ? T("detail.target") + " " : "") + target.money(watch.currency))
                .font(Typo.text(named ? 17 : 15, .semibold).monospacedDigit()).foregroundStyle(Palette.markInk)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(T("detail.target") + " " + target.money(watch.currency))
        }
    }

    @ViewBuilder private var stairs: some View {
        if watch.current != nil {
            StairLine(watch: watch).frame(maxWidth: .infinity).frame(height: 96).padding(.vertical, 6)
        }
    }

    @ViewBuilder private var hitPart: some View {
        bigPrice
        Text(T("hit.title")).font(Typo.text(22, .semibold, .title2)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
        if let target = watch.targetPrice, let total = watch.currentTotal {
            if target - total > 0.004 {
                Text(T("list.next.below", (target - total).money(watch.currency))).font(Typo.text(15, .medium)).foregroundStyle(Palette.down)
            }
            ShippingNote(watch: watch)
            HitStairs(id: watch.uuid, prices: watch.sortedMarks.suffix(10).map { $0.price + max(0, watch.shipping ?? 0) }, target: target)
                .frame(maxWidth: .infinity).frame(height: typeSize.isAccessibilitySize ? 120 : 170).padding(.top, 10)
                // Die Linie läuft von Bildkante zu Bildkante.
                .padding(.horizontal, -20)
        }
    }
}
