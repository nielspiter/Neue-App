import SwiftUI
import SwiftData
import PhotoCore

/// Start "Werkbank": was die Stücke zusammen wert sind, was noch zu entscheiden ist, der eine nächste Schritt.
struct BenchView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Piece.createdAt, order: .reverse) private var pieces: [Piece]
    let onScan: (String) -> Void
    let onShowPieces: () -> Void

    private var summary: Selling.Summary { Selling.summary(of: pieces) }
    private var open: [Piece] { pieces.filter { $0.decision == .open } }

    /// Wichtigstes offenes Stück: das wertvollste ohne Entscheidung, sonst ein Verkauf ohne Maße.
    private var focus: Piece? {
        open.max { ($0.analysis?.value.asIs.typical ?? 0) < ($1.analysis?.value.asIs.typical ?? 0) }
            ?? pieces.first { $0.decision == .sell && !$0.hasMeasurements }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if pieces.isEmpty { emptyHero } else { ledger }
                    if let focus { nextStep(focus) }
                    if !pieces.isEmpty {
                        HStack(alignment: .firstTextBaseline) {
                            SectionHeader(T("bench.recent"))
                            Button(T("bench.all"), action: onShowPieces)
                                .font(theme.font(.subheadline, weight: .semibold)).tint(theme.accent)
                        }
                        ForEach(pieces.prefix(3)) { piece in
                            NavigationLink { PieceDetailView(piece: piece) } label: { PieceRow(piece: piece) }
                                .buttonStyle(.plain)
                        }
                    }
                    tipOfTheDay
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("bench.title"))
            .toolbar {
                if !core.purchases.hasAccess {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text(T("bench.free", core.gate.freeScansLeft))
                            .font(theme.font(.footnote, weight: .semibold))
                            .foregroundStyle(theme.accent)
                    }
                }
            }
        }
    }

    private var emptyHero: some View {
        Card(padding: 22) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "chair.lounge.fill").font(.system(size: 40)).foregroundStyle(theme.gradient)
                Text(T("bench.empty.title")).font(theme.heading(.title2)).fixedSize(horizontal: false, vertical: true)
                Text(T("bench.empty.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("privacy.sentence")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button { onScan("") } label: { Label(T("scan.button"), systemImage: "camera.fill") }
                    .buttonStyle(.primary)
            }
        }
    }

    /// Kassenbuch-artige Übersicht: Summe als Spanne, darunter die Entscheidungen als Zähler.
    private var ledger: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("bench.total", summary.count - summary.sold)).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                Text(Money.range(PriceEstimate(low: summary.low, typical: summary.typical, high: summary.high)))
                    .font(.system(size: 40, weight: .heavy, design: theme.fontDesign))
                    .foregroundStyle(theme.gradient)
                    .minimumScaleFactor(0.6).lineLimit(1)
                Text(T("bench.total.note")).font(theme.font(.caption)).foregroundStyle(.secondary)
                Divider()
                HStack(spacing: 0) {
                    counter(summary.open, T("decision.open"))
                    counter(pieces.filter { [.keep, .refresh, .restore].contains($0.decision) }.count, T("bench.kept"))
                    counter(summary.forSale, T("decision.sell"))
                    counter(summary.sold, T("decision.sold"))
                }
                if summary.earned > 0 {
                    Label(T("bench.earned", Money.format(summary.earned)), systemImage: "banknote")
                        .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(theme.accentSecondary)
                }
            }
        }
    }

    private func counter(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)").font(theme.heading(.title3)).monospacedDigit()
            Text(label).font(theme.font(.caption2)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func nextStep(_ piece: Piece) -> some View {
        NavigationLink { PieceDetailView(piece: piece) } label: {
            HStack(spacing: 14) {
                PieceThumb(data: piece.photo, size: 56)
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("bench.next")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(theme.onAccent.opacity(0.85))
                    Text(piece.decision == .open ? T("bench.next.decide", piece.title) : T("bench.next.measure", piece.title))
                        .font(theme.font(.headline, weight: .bold)).foregroundStyle(theme.onAccent)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(theme.onAccent)
            }
            .padding(16)
            .background(theme.gradient, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var tipOfTheDay: some View {
        let entry = GuideEntry.ofTheDay()
        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("bench.tip"))
            NavigationLink { GuideDetail(entry: entry) } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: entry.symbol).font(.title3).foregroundStyle(theme.accent).frame(width: 34)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.title).font(theme.font(.headline, weight: .semibold))
                        Text(entry.short).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(14)
                .cardSurface()
            }
            .buttonStyle(.plain)
        }
    }
}
