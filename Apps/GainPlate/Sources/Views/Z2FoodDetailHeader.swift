import SwiftUI

/// GP-0098 (D268, Stufe 2): Kopf des Lebensmittel-Details aus der Suche mit zwei wischbaren Karten: 1 Kopf wie im
/// Foto-Ergebnis, 2 Ballaststoffe/Zucker/Natrium als Ringe. Bei größter Schrift untereinander statt Wischen.
struct Z2FoodDetailHeader: View {
    let head: NewMealSummaryHeader
    /// Weitere Nährwerte für die gewählte Menge (`FoodProduct.micros(amount:)`).
    let micros: [String: Double]
    let grams: Double?
    let showsTargets: Bool

    @State private var page = 0
    @ScaledMetric(relativeTo: .body) private var pageHeight: CGFloat = 230
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var stacked: Bool { Z2XxlLayout.stacked(for: typeSize, stage2: SurfaceStyle.isStage2()) }

    private var ringsCard: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Z2XxlStack(alignment: .top, spacing: style.spacing.s) {
                ForEach(Z2FoodDetail.rings(from: micros, grams: grams, showsTargets: showsTargets), id: \.key) { ring in
                    Z2MicroRingView(ring: ring, style: style)
                }
            }
            Text(Z2FoodDetail.noteKeys(showsTargets: showsTargets).map { T($0) }.joined(separator: " "))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, style.spacing.xs)
        }
    }

    var body: some View {
        if stacked {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                head
                ringsCard
            }
        } else {
            VStack(spacing: style.spacing.s) {
                TabView(selection: $page) {
                    head.frame(maxHeight: .infinity, alignment: .top).tag(0)
                    ringsCard.frame(maxHeight: .infinity, alignment: .top).tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: pageHeight)
                HStack(spacing: style.spacing.s) {
                    ForEach(0..<Z2FoodDetail.pageCount, id: \.self) { index in
                        Circle()
                            .fill(index == page ? style.primaryText.color : style.cardBorder.color)
                            .frame(width: 7, height: 7)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("ns.pages.a11y", page + 1, Z2FoodDetail.pageCount))
            }
        }
    }
}
