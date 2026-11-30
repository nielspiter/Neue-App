import SwiftUI
import SwiftData
import PhotoCore

/// Start: Was steckt im Schrank, was ist als Nächstes zu tun, was läuft gerade.
struct HomeView: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \ClosetItem.createdAt, order: .reverse) private var items: [ClosetItem]
    let onScan: () -> Void
    let onShowItems: () -> Void

    private var summary: Selling.Summary { Selling.summary(of: items) }
    private var open: [ClosetItem] { items.filter { $0.stage != .done } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    valueHero
                    nextStep
                    if !open.isEmpty {
                        HStack(alignment: .firstTextBaseline) {
                            SectionHeader(T("home.open"))
                            Button(T("home.all"), action: onShowItems)
                                .font(theme.font(.subheadline, weight: .semibold))
                                .tint(theme.accent)
                        }
                        ForEach(open.prefix(4)) { item in
                            NavigationLink { SellPlanView(item: item) } label: { ItemRow(item: item) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle("Wiederwert")
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "tag", tint: theme.accent)
                    }
                }
            }
        }
    }

    private var valueHero: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(items.isEmpty ? T("home.hero.empty") : (showPrice ? T("stack.total") : T("home.hero.count")))
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(theme.onAccent.opacity(0.85))
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                if showPrice {
                    CountUp(summary.openValue, font: .system(size: 58, weight: .heavy, design: theme.fontDesign))
                    Text("€").font(.system(size: 32, weight: .bold, design: theme.fontDesign))
                } else {
                    Text("\(summary.openCount)").font(.system(size: 58, weight: .heavy, design: theme.fontDesign)).monospacedDigit()
                }
            }
            .foregroundStyle(theme.onAccent)
            HStack(spacing: 0) {
                heroStat(value: "\(summary.openCount)", label: T("home.stat.open"))
                heroStat(value: "\(summary.listedCount)", label: T("home.stat.listed"))
                heroStat(value: Money.format(summary.earned), label: T("home.stat.earned"))
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.gradient, in: RoundedRectangle(cornerRadius: theme.cornerRadius + 8, style: .continuous))
        .shadow(color: theme.accent.opacity(0.3), radius: 18, y: 10)
        .accessibilityElement(children: .combine)
    }

    private func heroStat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(theme.font(.headline, weight: .bold)).monospacedDigit()
            Text(label).font(theme.font(.caption)).opacity(0.85)
        }
        .foregroundStyle(theme.onAccent)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Der Nutzer soll immer wissen, was als Nächstes kommt.
    @ViewBuilder
    private var nextStep: some View {
        if let item = Selling.nextUp(items) {
            NavigationLink { SellPlanView(item: item) } label: {
                Card {
                    HStack(spacing: 14) {
                        ItemThumb(data: item.photo, size: 52)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("next.label")).font(theme.font(.caption, weight: .bold)).foregroundStyle(theme.accent)
                            Text(nextTitle(item)).font(theme.font(.headline, weight: .bold)).multilineTextAlignment(.leading)
                            Text(Selling.safeTitle(of: item)).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
                    }
                }
            }
            .buttonStyle(.plain)
        } else {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Text(T("next.label")).font(theme.font(.caption, weight: .bold)).foregroundStyle(theme.accent)
                    Text(items.isEmpty ? T("next.first.title") : T("next.more.title")).font(theme.font(.headline, weight: .bold))
                    Text(T("next.first.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button(action: onScan) { Label(T("scan.button"), systemImage: "tag.fill") }
                        .buttonStyle(.primary)
                }
            }
        }
    }

    private func nextTitle(_ item: ClosetItem) -> String {
        switch item.stage {
        case .valued: return T("next.price")
        case .priced: return T("next.list")
        case .listed: return T("next.sold")
        case .sold: return T("next.ship")
        case .done: return ""
        }
    }
}

/// Zeile eines Teils mit Stand des Verkaufs.
struct ItemRow: View {
    @Environment(\.theme) private var theme
    let item: ClosetItem

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                ItemThumb(data: item.photo, size: 48)
                VStack(alignment: .leading, spacing: 5) {
                    Text(Selling.safeTitle(of: item)).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    StagePill(stage: item.stage)
                }
                Spacer(minLength: 4)
                Text(priceText).font(theme.font(.headline, weight: .bold)).monospacedDigit()
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var priceText: String {
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        if item.stage.isSold { return Money.format(item.soldPrice, currency: currency) }
        // Nr. 38: nur ein bestätigter Preis als einzelne Zahl, sonst die Spanne mit „etwa“.
        if let entry = Selling.stackPrice(of: item) { return Money.format(entry.price, currency: currency) }
        return Selling.orientationRangeText(of: item) ?? ""
    }
}

struct StagePill: View {
    @Environment(\.theme) private var theme
    let stage: SaleStage

    var body: some View {
        let (text, icon, tint): (String, String, Color) = {
            switch stage {
            case .valued: return (T("stage.valued"), "tag", .secondary)
            case .priced: return (T("stage.priced"), "pencil.line", .orange)
            case .listed: return (T("stage.listed"), "megaphone.fill", theme.accent)
            case .sold: return (T("stage.sold"), "shippingbox.fill", .blue)
            case .done: return (T("stage.done"), "checkmark.circle.fill", .green)
            }
        }()
        Label(text, systemImage: icon)
            .font(theme.font(.caption, weight: .semibold))
            .foregroundStyle(tint)
    }
}
