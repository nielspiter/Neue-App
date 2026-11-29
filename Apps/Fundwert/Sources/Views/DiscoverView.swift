import SwiftUI
import SwiftData
import PhotoCore

/// Start: Wert der Vitrine, nächste Prüfung, zwei Wege zum Foto, zuletzt Entdecktes.
struct DiscoverView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    let onScan: () -> Void
    let onFlea: () -> Void
    let onCollection: () -> Void
    var onFurniture: () -> Void = {}

    private var totals: Valuation.Totals { Valuation.totals(of: finds) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(finds.isEmpty ? T("home.lead.empty") : T("home.lead"))
                        .font(theme.font(.title3))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    cabinet
                    nextCheck
                    HStack(spacing: 12) {
                        ModeTile(title: T("home.mode.scan"), detail: T("home.mode.scan.d"), symbol: "magnifyingglass", action: onScan)
                        ModeTile(title: T("home.mode.flea"), detail: T("home.mode.flea.d"), symbol: "cart.fill", action: onFlea)
                    }
                    furnitureTile
                    if !finds.isEmpty { recent }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 96)
            }
            .screenBackground()
            .navigationTitle("Fundwert")
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "magnifyingglass", tint: theme.accent)
                    }
                }
            }
        }
    }

    /// Bereich Möbel als breite Kachel: eigene Frage „behalten, herrichten oder verkaufen?“.
    private var furnitureTile: some View {
        Button(action: onFurniture) {
            HStack(spacing: 14) {
                Image(systemName: "chair.lounge.fill")
                    .font(.title2).foregroundStyle(theme.onAccent)
                    .frame(width: 48, height: 48)
                    .background(AppRecipe.brass, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("home.mode.furniture")).font(theme.heading(.headline)).foregroundStyle(.primary)
                    Text(T("home.mode.furniture.d")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.tertiary)
            }
            .padding(16)
            .cardSurface()
        }
        .buttonStyle(.plain)
    }

    /// Vitrine: Gesamtwert als Spanne, in Messing auf Ochsenblut.
    private var cabinet: some View {
        Button(action: onCollection) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(T("home.cabinet"), systemImage: "building.columns.fill")
                        .font(theme.font(.subheadline, weight: .bold))
                    Spacer()
                    Image(systemName: "chevron.right").font(.footnote.weight(.bold))
                }
                .foregroundStyle(theme.onAccent.opacity(0.85))
                Text(totals.count == 0 ? T("home.cabinet.empty") : T("home.cabinet.pieces", totals.count))
                    .font(.system(size: 30, weight: .heavy, design: .serif))
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                    .foregroundStyle(Color(hex: 0xF3D9A4))
                if totals.count > 0 {
                    Text(T("home.cabinet.range", Money.range(totals.estimate)))
                        .font(theme.font(.subheadline))
                        .monospacedDigit()
                        .foregroundStyle(theme.onAccent.opacity(0.85))
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(colors: [theme.accent, Color(hex: 0x3A1420)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: theme.cornerRadius + 4, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: theme.cornerRadius + 4, style: .continuous)
                    .strokeBorder(AppRecipe.brass.opacity(0.7), lineWidth: 1.5)
                    .padding(5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("home.cabinet.hint"))
    }

    /// Der Nutzer weiß immer, was als Nächstes kommt.
    @ViewBuilder
    private var nextCheck: some View {
        if let find = Valuation.nextUp(finds) {
            NavigationLink { FindDetailView(find: find) } label: {
                Card {
                    HStack(spacing: 14) {
                        FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 54)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("next.label")).font(theme.font(.caption, weight: .bold)).foregroundStyle(AppRecipe.brass)
                            Text(nextTitle(find)).font(theme.font(.headline, weight: .bold)).multilineTextAlignment(.leading)
                            Text(find.title).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
                    }
                }
            }
            .buttonStyle(.plain)
        } else if finds.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Text(T("next.label")).font(theme.font(.caption, weight: .bold)).foregroundStyle(AppRecipe.brass)
                    Text(T("next.first.title")).font(theme.heading(.headline))
                    Text(T("next.first.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button(action: onScan) { Label(T("scan.button"), systemImage: "magnifyingglass") }
                        .buttonStyle(.primary)
                }
            }
        }
    }

    private func nextTitle(_ find: Find) -> String {
        switch Valuation.stage(of: find) {
        case .estimated: return Valuation.nextCheck(find).map { T("next.check", $0.title) } ?? T("next.checkAll")
        case .checked: return T("next.document")
        case .documented: return T("next.appraise")
        case .appraised: return T("next.decide")
        case .decided: return ""
        }
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            CatalogHeading(T("home.recent"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(finds.prefix(8)) { find in
                        NavigationLink { FindDetailView(find: find) } label: { RecentCard(find: find) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

/// Großer Einstieg: "Stück einschätzen" oder "Flohmarkt-Modus".
private struct ModeTile: View {
    @Environment(\.theme) private var theme
    let title: String
    let detail: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 44, height: 44)
                    .background(theme.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                Text(title).font(theme.heading(.headline)).multilineTextAlignment(.leading)
                Text(detail).font(theme.font(.footnote)).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
            .cardSurface()
        }
        .buttonStyle(.plain)
    }
}

/// Karte wie ein Etikett in der Vitrine.
private struct RecentCard: View {
    @Environment(\.theme) private var theme
    let find: Find

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 128)
            Text(find.title).font(theme.font(.subheadline, weight: .semibold)).lineLimit(2)
                .multilineTextAlignment(.leading)
            if let value = find.analysis?.value {
                Text(Money.range(value)).font(theme.font(.caption, weight: .bold)).foregroundStyle(theme.accent).monospacedDigit()
            }
        }
        .frame(width: 128, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
