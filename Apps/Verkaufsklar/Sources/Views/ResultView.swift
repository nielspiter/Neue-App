import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach den Fotos: So sieht dein fertiges Inserat aus, wie gut die Fotos sind, wo es am besten läuft.
struct ResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let images: [UIImage]
    let analysis: ListingAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn das Inserat gespeichert wurde.
    let onDone: (Bool) -> Void

    @State private var savedItem: SaleItem?
    @State private var showDetail = false

    private var best: String { Planner.orderedPlatforms(analysis).first ?? "vinted" }
    private var bestListing: PlatformListing? { analysis.listing(for: best) }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notSellable }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(savedItem != nil) }
                }
            }
            .navigationDestination(isPresented: $showDetail) {
                if let savedItem { ItemDetailView(item: savedItem) }
            }
        }
    }

    private var notSellable: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: images[0]).resizable().scaledToFill()
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .center, spacing: 6) {
                    Label(T("result.ready"), systemImage: "checkmark.seal.fill")
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(theme.accent)
                    Text(T("result.ready.sub", Platforms.name(best)))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
                previewCard
                PhotoCheckCard(check: analysis.photoCheck, onRetake: onRetake)
                priceCard
                SectionHeader(T("result.platforms"))
                ForEach(Planner.orderedPlatforms(analysis), id: \.self) { platform in
                    platformRow(platform)
                }
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if isDemo { DemoPill() }
                Text(T("result.disclaimer", Marketplaces.feesAsOf)).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: save) {
                Label(T("result.save"), systemImage: "arrow.right")
            }
            .buttonStyle(.primary)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.bar)
        }
    }

    /// Vorschau wie eine Kleinanzeige: Fotos, Titel, Preis, Zustand, Merkmale.
    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            PhotoStrip(images: images, height: 170, symbol: analysis.item.symbol)
            Text(bestListing?.title ?? analysis.item.title)
                .font(theme.heading(.title3))
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline) {
                Text(Money.format(Planner.initialAskingPrice(analysis), currency: analysis.currency))
                    .font(.system(size: 34, weight: .bold, design: theme.fontDesign))
                    .foregroundStyle(theme.accent)
                    .monospacedDigit()
                if best == "kleinanzeigen" {
                    Text(T("result.vb")).font(theme.font(.headline, weight: .semibold)).foregroundStyle(.secondary)
                }
                Spacer()
                Chip(analysis.item.conditionTitle, systemImage: "sparkle")
            }
            if !analysis.item.details.isEmpty {
                VStack(spacing: 8) {
                    ForEach(analysis.item.details.prefix(5), id: \.self) { detail in
                        KeyValueRow(detail.label, value: detail.value)
                    }
                }
            }
            if let description = bestListing?.description, !description.isEmpty {
                Divider()
                Text(description)
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .lineLimit(5)
            }
        }
        .padding(16)
        .cardSurface()
    }

    private var priceCard: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("result.price")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                PriceRangeBar(estimate: analysis.price, selected: Planner.initialAskingPrice(analysis))
                Text(T("result.price.detail",
                       Money.format(Planner.initialAskingPrice(analysis), currency: analysis.currency),
                       Money.format(Planner.initialMinPrice(analysis), currency: analysis.currency)))
                    .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func platformRow(_ platform: String) -> some View {
        let listing = analysis.listing(for: platform)
        let quote = analysis.quote(for: platform)
        return Card(padding: 14) {
            HStack(spacing: 12) {
                Image(systemName: Marketplaces.find(platform)?.systemImage ?? "tag")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Marketplaces.find(platform)?.tint ?? theme.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(Platforms.name(platform)).font(theme.font(.headline, weight: .semibold))
                        if platform == best {
                            Text(T("result.best")).font(theme.font(.caption2, weight: .bold))
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .foregroundStyle(theme.onAccent)
                                .background(theme.actionFill, in: Capsule())
                        }
                    }
                    FitLabel(fit: listing?.fit ?? "ok")
                }
                Spacer(minLength: 6)
                if let quote {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("≈ " + Money.format(quote.typical, currency: analysis.currency))
                            .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                        Text(T("result.days", quote.sellDays)).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func save() {
        Haptics.tap()
        if savedItem == nil {
            let item = SaleItem(analysis: analysis, thumbnail: ImagePrep.thumbnailJPEG(images[0]), photoCount: images.count)
            PhotoStore.save(images, for: item.id)
            context.insert(item)
            try? context.save()
            savedItem = item
            let all = (try? context.fetch(FetchDescriptor<SaleItem>())) ?? []
            Achievements.evaluate(items: all, badges: badges)
        }
        showDetail = true
    }
}

/// Foto-Check: Note für die Fotos, was gut ist, was fehlt.
struct PhotoCheckCard: View {
    @Environment(\.theme) private var theme
    let check: PhotoCheck
    var onRetake: (() -> Void)?

    var body: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 16) {
                    ScoreGauge(score: Double(check.clampedScore) / 100, label: "\(check.clampedScore)", caption: T("check.of"))
                        .frame(width: 120)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("check.title")).font(theme.heading(.headline))
                        Text(verdict).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                ForEach(check.good, id: \.self) { line in
                    Label(line, systemImage: "checkmark.circle.fill")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.green)
                }
                ForEach(check.missing, id: \.self) { line in
                    Label(line, systemImage: "camera.badge.ellipsis")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.orange)
                }
                if let onRetake, check.clampedScore < 70 {
                    Button(action: onRetake) { Label(T("check.retake"), systemImage: "camera.fill") }
                        .buttonStyle(.secondary)
                    Text(T("check.retake.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var verdict: String {
        switch check.clampedScore {
        case 85...: return T("check.great")
        case 65..<85: return T("check.good")
        default: return T("check.weak")
        }
    }
}
