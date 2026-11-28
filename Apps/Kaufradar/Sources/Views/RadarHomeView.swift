import SwiftUI
import SwiftData
import PhotoCore

/// Start: Radar mit allen offenen Funden, nächster Schritt, Ersparnis.
struct RadarHomeView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    let onScan: () -> Void
    let onShowList: () -> Void

    private var summary: Deal.Summary { Deal.summary(of: finds) }
    private var open: [Find] { finds.filter { $0.status.isOpen } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    radarHero
                    nextStep
                    screenshotCard
                    if !open.isEmpty {
                        HStack(alignment: .firstTextBaseline) {
                            SectionHeader(T("home.open"))
                            Button(T("home.all"), action: onShowList)
                                .font(theme.font(.subheadline, weight: .semibold))
                                .tint(theme.accent)
                        }
                        ForEach(open.prefix(4)) { find in
                            NavigationLink { FindDetailView(find: find) } label: { FindRow(find: find) }
                                .buttonStyle(.plain)
                        }
                    }
                    tipCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle("Kaufradar")
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "scope", tint: theme.accent)
                    }
                }
            }
        }
    }

    private var radarHero: some View {
        VStack(spacing: 14) {
            RadarScope(blips: open.compactMap { (find: Find) -> RadarScope.Blip? in
                guard let analysis = find.analysis else { return nil }
                return RadarScope.Blip(id: find.id, score: Deal.score(asking: find.askingPrice, market: analysis.market), color: find.verdict.color)
            })
            .frame(height: 190)
            .padding(.top, 6)
            VStack(spacing: 4) {
                Text(summary.boughtCount == 0 ? T("home.hero.empty") : T("home.hero.saved"))
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.onAccent.opacity(0.9))
                    .multilineTextAlignment(.center)
                if summary.boughtCount > 0 {
                    Text(Money.format(max(summary.saved, 0)))
                        .font(.system(size: 46, weight: .heavy, design: theme.fontDesign))
                        .monospacedDigit()
                        .foregroundStyle(theme.onAccent)
                }
            }
            HStack(spacing: 0) {
                heroStat(value: "\(summary.openCount)", label: T("home.stat.open"))
                heroStat(value: "\(summary.boughtCount)", label: T("home.stat.bought"))
                heroStat(value: summary.averageDiscount.formatted(.percent.precision(.fractionLength(0))), label: T("home.stat.discount"))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(colors: [theme.accent, Color(hex: 0x24400A)], startPoint: .top, endPoint: .bottom),
            in: RoundedRectangle(cornerRadius: theme.cornerRadius + 8, style: .continuous)
        )
        .accessibilityElement(children: .combine)
    }

    private func heroStat(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(theme.font(.headline, weight: .bold)).monospacedDigit()
            Text(label).font(theme.font(.caption)).opacity(0.85)
        }
        .foregroundStyle(theme.onAccent)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var nextStep: some View {
        if let find = Deal.nextUp(finds) {
            NavigationLink { FindDetailView(find: find) } label: {
                Card {
                    HStack(spacing: 14) {
                        FindThumb(data: find.photo, size: 52)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("next.label")).font(theme.font(.caption, weight: .bold)).foregroundStyle(theme.accent)
                            Text(nextTitle(find)).font(theme.font(.headline, weight: .bold)).multilineTextAlignment(.leading)
                            Text(find.title).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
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
                    Text(finds.isEmpty ? T("next.first.title") : T("next.more.title")).font(theme.font(.headline, weight: .bold))
                    Text(T("next.first.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    Button(action: onScan) { Label(T("scan.button"), systemImage: "scope") }
                        .buttonStyle(.primary)
                }
            }
        }
    }

    private func nextTitle(_ find: Find) -> String {
        switch find.status {
        case .watching: return T("next.haggle")
        case .negotiating: return T("next.buy")
        case .bought: return T("next.after")
        default: return ""
        }
    }

    /// Zweiter Eingang: Bildschirmfoto einer Online-Anzeige.
    private var screenshotCard: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "rectangle.and.text.magnifyingglass")
                    .font(.title2).foregroundStyle(theme.accent)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("home.screenshot.title")).font(theme.font(.headline, weight: .bold))
                    Text(T("home.screenshot.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: onScan) { Label(T("home.screenshot.action"), systemImage: "photo.on.rectangle") }
                        .font(theme.font(.subheadline, weight: .semibold))
                        .tint(theme.accent)
                }
            }
        }
    }

    /// Ein fester Spar-Tipp pro Tag.
    private var tipCard: some View {
        let tips = [T("tip.1"), T("tip.2"), T("tip.3"), T("tip.4"), T("tip.5")]
        let day = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 0
        return Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lightbulb.fill").foregroundStyle(theme.accentSecondary).font(.title3)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("tip.title")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                    Text(tips[day % tips.count]).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
