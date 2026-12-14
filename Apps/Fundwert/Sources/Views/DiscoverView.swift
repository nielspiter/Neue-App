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
    var onMark: () -> Void = {}
    @State private var showGuides = false
    /// Werkzeug „Zustand prüfen“: öffnet die Merkmal-Checkliste des nächsten Stücks.
    @State private var conditionFind: Find?

    private var totals: Valuation.Totals { Valuation.totals(of: finds) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(finds.isEmpty ? T("home.lead.empty") : T("home.lead"))
                        .font(theme.font(.title3))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    // Genau ein Aufnahme-Knopf, fest im Inhalt (kein schwebender Knopf über Kacheln).
                    Button(action: onScan) {
                        Label(T("scan.button"), systemImage: "camera.fill")
                    }
                    .buttonStyle(.primary)
                    // Gratis-Rest als ruhige Zeile unter der Taste (ein Symbol oben rechts sah wie eine Suche aus).
                    if !core.purchases.hasAccess {
                        Text(T("home.free.line", core.gate.freeScansLeft))
                            .font(theme.font(.footnote))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, -8)
                    }
                    // Leitbild: Werkzeugkasten direkt unter der Bestimmen-Taste, vier Werkzeuge.
                    CatalogHeading(T("home.tools"))
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ModeTile(title: T("home.mode.flea"), detail: T("home.mode.flea.d"), symbol: "tag.fill", action: onFlea)
                        ModeTile(title: T("collection.furniture"), detail: T("home.mode.furniture.short"), symbol: "chair.lounge.fill", action: onFurniture)
                        ModeTile(title: T("home.mode.mark"), detail: T("home.mode.mark.d"), symbol: "seal.fill", action: onMark)
                        ModeTile(title: T("home.tool.condition"), detail: T("home.tool.condition.d"), symbol: "checklist") {
                            if let find = Valuation.nextUp(finds) ?? finds.first(where: \.inCollection) { conditionFind = find } else { onScan() }
                        }
                    }
                    cabinet
                    nextCheck
                    NavigationLink { AntiqueGuidesView() } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "book.closed").foregroundStyle(theme.accent).frame(width: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("guide.row")).font(theme.font(.body, weight: .semibold)).foregroundStyle(.primary)
                                Text(T("guide.row.d")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 4)
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                        }
                        .padding(16)
                        .frame(minHeight: 44)
                        .cardSurface()
                    }
                    .buttonStyle(.plain)
                    if !finds.isEmpty { recent }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle("Fundwert")
            .solidHeader()
            .navigationDestination(isPresented: $showGuides) { AntiqueGuidesView() }
            .navigationDestination(item: $conditionFind) { FindDetailView(find: $0) }
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotGuides YES` öffnet die Leitfäden.
                if UserDefaults.standard.bool(forKey: "shotGuides") { showGuides = true }
            }
        }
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
                .foregroundStyle(.secondary)
                Text(totals.count == 0 ? T("home.cabinet.empty") : T("home.cabinet.pieces", totals.count))
                    .font(.system(.title2, design: .serif, weight: .bold))
                    .minimumScaleFactor(0.7)
                    .lineLimit(2)
                    .foregroundStyle(.primary)
                if totals.count > 0 {
                    Text(T("home.cabinet.range", Money.range(totals.estimate)))
                        .font(theme.font(.subheadline))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            // Ruhige Vitrine: neutrale Fläche mit feinem Messing-Rahmen (Leitfaden: eine Akzentfarbe nur für die Hauptaktion).
            .cardSurface()
            .overlay(
                RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                    .strokeBorder(AppRecipe.brass.opacity(0.55), lineWidth: 1)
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
                    .foregroundStyle(theme.accent)
                    .frame(width: 44, height: 44, alignment: .leading)
                Text(title).font(theme.heading(.headline)).multilineTextAlignment(.leading)
                Text(detail).font(theme.font(.footnote)).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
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
