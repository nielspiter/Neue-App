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
        all.filter { !$0.archived && !$0.isPurchased }.sorted {
            (PriceRules.fill(current: $0.currentTotal, target: $0.targetPrice)) > (PriceRules.fill(current: $1.currentTotal, target: $1.targetPrice))
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    if watches.isEmpty {
                        intro
                    } else {
                        if let top = watches.first {
                            NavigationLink(value: top.uuid) { NextHitHero(watch: top) }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) { delete(top) } label: { Label(T("action.delete"), systemImage: "trash") }
                                }
                        }
                        if watches.count > 1 {
                            Text(T("list.others").upper).font(Typo.label).foregroundStyle(Palette.muted)
                                .padding(.top, 22).padding(.bottom, 4)
                            GaugeRule()
                        }
                        ForEach(watches.dropFirst()) { w in
                            NavigationLink(value: w.uuid) { WatchRow(watch: w) }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) { delete(w) } label: { Label(T("action.delete"), systemImage: "trash") }
                                }
                            Rectangle().fill(Palette.hair).frame(height: 1)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .refreshable {
                await WatchService.checkAll(watches, force: true) { try? context.save() }
                try? context.save()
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

    @MainActor private func refreshNotificationState() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationsOff = settings.authorizationStatus == .denied
    }

    /// Warnzeile: Mitteilungen sind aus. Ein Tipp öffnet die Mitteilungs-Einstellungen dieser App.
    private var notificationWarning: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "bell.slash").font(.system(size: 17, weight: .bold)).foregroundStyle(Palette.up)
            Text(T("list.notif.off")).font(Typo.text(14, .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Button {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            } label: {
                Text(T("list.notif.open").upper).font(Typo.label).foregroundStyle(Palette.onAccent)
                    .padding(.horizontal, 10).padding(.vertical, 8).background(Palette.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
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
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(T("tab.watch")).font(Typo.head(watches.isEmpty ? 44 : 30)).foregroundStyle(Palette.ink)
            }
            let reached = watches.filter { PriceRules.gap(current: $0.currentTotal, target: $0.targetPrice) == 0 }.count
            Text(T("list.summary", watches.count, reached))
                .font(Typo.text(15, .medium)).foregroundStyle(Palette.muted)
            if notificationsOff && !watches.isEmpty { notificationWarning }
            GaugeRule().padding(.top, 10).padding(.bottom, 4)
        }
        .padding(.top, 16)
    }

    /// Kein zentrierter Leer-Zustand: drei Wege links ausgerichtet, wie eine Gebrauchsanleitung auf der Latte.
    private var intro: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(T("intro.title")).font(Typo.head(26, .title)).foregroundStyle(Palette.ink).padding(.top, 18)
            ForEach(Array(["intro.1", "intro.2", "intro.3"].enumerated()), id: \.offset) { i, key in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text("0\(i + 1)").font(Typo.price(20, .bold)).foregroundStyle(Palette.accent)
                    Text(T(key)).font(Typo.text(16)).foregroundStyle(Palette.ink)
                }
            }
            BlockButton(title: T("add.title"), symbol: "plus") { nav.showAdd = true }
                .padding(.top, 8)
        }
    }

    private func delete(_ w: Watch) {
        context.delete(w)
        try? context.save()
        Task { await WatchService.replanDeadlines(context) }
    }
}

struct WatchRow: View {
    let watch: Watch

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(watch.displayShop).font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1)
                    Text(watch.title.isEmpty ? watch.displayShop : watch.title)
                        .font(Typo.text(16, .semibold, .headline)).foregroundStyle(Palette.ink).lineLimit(2)
                }
                Spacer(minLength: 8)
                Text(watch.current.map { $0.money(watch.currency) } ?? "–")
                    .font(Typo.price(20)).foregroundStyle(Palette.ink)
            }
            HStack(alignment: .center, spacing: 12) {
                if watch.current != nil { StairLine(watch: watch).frame(width: 100, height: 32) }
                Spacer(minLength: 0)
                status.multilineTextAlignment(.trailing)
            }
            if watch.url != nil, let last = watch.lastCheck {
                Text(T("status.checked", last.ago())).font(Typo.text(12, .medium, .caption)).foregroundStyle(Palette.muted)
            }
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var status: some View {
        if watch.isSoldOut {
            Text(T("status.soldOut")).font(Typo.text(13, .medium, .caption)).foregroundStyle(Palette.up)
        } else if watch.lastError == "variants" {
            Text(T("status.error.variants")).font(Typo.text(13, .medium, .caption)).foregroundStyle(Palette.up)
        } else if let gap = PriceRules.gap(current: watch.currentTotal, target: watch.targetPrice), let target = watch.targetPrice {
            if gap == 0 {
                Text(T("status.reached")).font(Typo.text(13, .medium, .caption)).foregroundStyle(Palette.down)
            } else {
                Text(T("status.gap", gap.money(watch.currency), target.money(watch.currency)))
                    .font(Typo.text(13, .medium, .caption)).foregroundStyle(Palette.muted)
            }
        } else if !watch.lastError.isEmpty {
            Text(PriceRules.errorText(watch.lastError)).font(Typo.text(13, .medium, .caption)).foregroundStyle(Palette.up)
        }
    }
}

/// Entwurf „Nächster Treffer“: die Wache, die dem Wunschpreis am nächsten ist, riesig mit ihrer Treppe über die volle Breite;
/// alle übrigen als schmale Zeilen darunter – bewusste Ungleichheit statt gleich großer Karten.
struct NextHitHero: View {
    let watch: Watch

    private var reached: Bool { PriceRules.gap(current: watch.currentTotal, target: watch.targetPrice) == 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T(reached ? "list.next.reached" : "list.next")).font(Typo.label).foregroundStyle(reached ? Palette.down : Palette.muted)
            Text(watch.title.isEmpty ? watch.displayShop : watch.title)
                .font(Typo.text(18, .semibold, .headline)).foregroundStyle(Palette.ink).lineLimit(2)
            Text(watch.current.map { $0.money(watch.currency) } ?? "–")
                .font(Typo.price(60, .bold, .largeTitle)).foregroundStyle(Palette.ink)
                .minimumScaleFactor(0.5).lineLimit(1)
            if watch.current != nil {
                StairLine(watch: watch).frame(maxWidth: .infinity).frame(height: 96).padding(.vertical, 6)
            }
            Group {
                if let target = watch.targetPrice {
                    Text(T("list.next.target", target.money(watch.currency), watch.displayShop))
                } else {
                    Text(watch.displayShop)
                }
            }
            .font(Typo.text(14, .medium)).foregroundStyle(Palette.muted)
            if watch.isSoldOut {
                Text(T("status.soldOut")).font(Typo.text(14, .medium)).foregroundStyle(Palette.up)
            } else if let gap = PriceRules.gap(current: watch.currentTotal, target: watch.targetPrice), gap > 0 {
                Text(T("detail.gap", gap.money(watch.currency))).font(Typo.text(14, .medium)).foregroundStyle(Palette.ink)
            } else if reached, let target = watch.targetPrice, let total = watch.currentTotal, target - total > 0.004 {
                Text(T("list.next.below", (target - total).money(watch.currency))).font(Typo.text(14, .medium)).foregroundStyle(Palette.ink)
            }
        }
        .padding(.top, 18)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
