import SwiftUI
import SwiftData
import PhotoCore

/// Startseite (Entwurf Startseite A1, Stimmung aus Gesamtbild A2): Petrol-Kopf mit Sammlungswert, darüber eine weiße Karte
/// mit Umschalter Karte · Münze, großem Kamera-Kreis, „Bestimmen“ und „Zustand schätzen“; darunter der Sammlungs-Kurzblick.
struct StartView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query private var cards: [CollectedCard]
    @Query private var coins: [CollectedCoin]
    @AppStorage(ItemKind.storageKey) private var kindRaw = ItemKind.card.rawValue

    /// Öffnet die Kamera; `focusCondition`: Ablauf „Zustand schätzen“.
    let onScan: (ItemKind, Bool) -> Void
    let onOpenCollection: () -> Void

    private var kind: Binding<ItemKind> {
        Binding(get: { ItemKind(rawValue: kindRaw) ?? .card }, set: { kindRaw = $0.rawValue })
    }

    private var summary: Valuation.Summary { Valuation.summary(of: cards) }
    private var coinRange: (low: Double, high: Double) { CoinValuation.range(of: coins) }
    private var totalLow: Double { summary.low + coinRange.low }
    private var totalHigh: Double { summary.high + coinRange.high }
    private var pieces: Int { summary.cardCount + CoinValuation.count(of: coins) }
    private var folders: Int { Set(cards.map(\.game)).count + (coins.isEmpty ? 0 : 1) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    header
                    actionCard
                        .padding(.horizontal, 16)
                        .offset(y: -36)
                        .padding(.bottom, -36)
                    VStack(spacing: 14) {
                        collectionGlance
                        freeLine
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
                .padding(.bottom, 24)
            }
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Petrol-Kopf mit dem Sammlungswert (Spanne, ehrlich nach Messlatte Nr. 38).
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("start.title")).font(theme.heading(.largeTitle)).foregroundStyle(.white)
            if pieces > 0 {
                Text(T("start.value")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.white.opacity(0.85))
                Text(Valuation.coarseRangeText(totalLow, totalHigh))
                    .font(theme.heading(.title)).monospacedDigit().foregroundStyle(.white)
            } else {
                Text(T("start.empty")).font(theme.font(.subheadline)).foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 64)
        .padding(.bottom, 56)
        .background(
            LinearGradient(colors: [theme.accent, theme.accent.opacity(0.82)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .top)
        )
        .accessibilityElement(children: .combine)
    }

    private var actionCard: some View {
        VStack(spacing: 16) {
            KindToggle(kind: kind)
            Button {
                Haptics.tap()
                onScan(kind.wrappedValue, false)
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: theme.scanSymbol)
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 112, height: 112)
                        .background(theme.actionFill, in: Circle())
                        .shadow(color: theme.accent.opacity(0.4), radius: 14, y: 6)
                    Text(kind.wrappedValue == .card ? T("start.hint.card") : T("start.hint.coin"))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("start.identify"))
            HStack(spacing: 10) {
                Button { onScan(kind.wrappedValue, false) } label: {
                    Label(T("start.identify"), systemImage: "sparkle.magnifyingglass")
                }
                .buttonStyle(.primary)
                Button { onScan(kind.wrappedValue, true) } label: {
                    Label(T("start.condition"), systemImage: "checkmark.seal")
                }
                .buttonStyle(.secondary)
            }
        }
        .padding(18)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: theme.cornerRadius + 4, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
    }

    /// Sammlungs-Kurzblick: Wert, Stücke, Ordner; antippen öffnet die Sammlung.
    private var collectionGlance: some View {
        Button(action: onOpenCollection) {
            HStack(spacing: 0) {
                glanceCell(value: pieces > 0 ? Valuation.coarseRangeText(totalLow, totalHigh) : "–", label: T("start.glance.value"))
                Divider().frame(height: 36)
                glanceCell(value: "\(pieces)", label: T("start.glance.pieces"))
                Divider().frame(height: 36)
                glanceCell(value: "\(folders)", label: T("start.glance.folders"))
                Image(systemName: "chevron.right").foregroundStyle(.secondary).padding(.trailing, 4)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 8)
            .cardSurface()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("start.glance.a11y", pieces, folders))
    }

    private func glanceCell(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(theme.heading(.headline)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
            Text(label).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    /// Ehrlicher Gratis-Zähler (Kern zählt Gratis-Auswertungen insgesamt, nicht je Tag).
    @ViewBuilder
    private var freeLine: some View {
        if !core.purchases.hasAccess {
            let left = core.gate.freeScansLeft
            Label(left > 0 ? T("start.free", left, core.gate.freeScans) : T("start.free.none"), systemImage: "gift")
                .font(theme.font(.footnote, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
        }
    }
}
