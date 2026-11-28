import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis der Anprobe: erst groß das Urteil, dann die Farben des Teils neben der eigenen Palette,
/// dann Trage-Tipp und Kombi-Farben. Ein klarer nächster Schritt: entscheiden (kaufen, liegen lassen, schon meins).
struct GarmentResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    let image: UIImage
    let analysis: ColorAnalysis
    let type: SeasonType
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: () -> Void

    @State private var check: GarmentCheck?

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsableGarment {
                    GarmentDetail(
                        image: image, garment: analysis.garment, tip: analysis.tip, type: type,
                        decision: check?.decision ?? .open, isDemo: isDemo,
                        onDecide: decide
                    )
                } else {
                    EmptyStateView(systemImage: "tshirt", title: T("garment.none.title"),
                                   message: analysis.tip.isEmpty ? T("garment.none.body") : analysis.tip,
                                   actionTitle: T("garment.none.retake"), action: onRetake)
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close"), action: onDone) }
                if analysis.isUsableGarment {
                    ToolbarItem(placement: .primaryAction) {
                        Button(action: onRetake) { Label(T("garment.next"), systemImage: "camera.fill") }
                    }
                }
            }
        }
        .onAppear(perform: save)
    }

    private func save() {
        guard check == nil, analysis.isUsableGarment else { return }
        let new = GarmentCheck(analysis: analysis, type: type, photo: ImagePrep.thumbnailJPEG(image))
        context.insert(new)
        try? context.save()
        check = new
        if analysis.garment.verdictValue.isMatch { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges)
    }

    private func decide(_ decision: Decision) {
        guard let check else { return }
        check.decisionRaw = decision.rawValue
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges)
        onDone()
    }
}

/// Inhalt einer Anprobe (im Ergebnis und im Verlauf).
struct GarmentDetail: View {
    @Environment(\.theme) private var theme
    let image: UIImage?
    let garment: GarmentReading
    let tip: String
    let type: SeasonType
    let decision: Decision
    let isDemo: Bool
    let onDecide: (Decision) -> Void

    @State private var shown: ShownColor?
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                verdictHero
                colorsCard
                if !garment.wearTip.isEmpty || !garment.pairWith.isEmpty { wearCard }
                if let better = garment.better.value, !garment.verdictValue.isMatch { betterCard(better) }
                if !tip.isEmpty {
                    Label(tip, systemImage: "lightbulb.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                if isDemo { DemoPill() }
                MedicalDisclaimer(text: T("garment.estimate"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { decisionBar }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.75)) { appeared = true } }
        .fullScreenCover(item: $shown) { color in
            ColorShowView(color: color.value) { shown = nil }
        }
    }

    // MARK: Urteil

    private var verdictHero: some View {
        HStack(alignment: .center, spacing: 16) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let image {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        ZStack { theme.accent.opacity(0.1); Image(systemName: "tshirt").font(.largeTitle).foregroundStyle(theme.accent) }
                    }
                }
                .frame(width: 118, height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .accessibilityHidden(true)
                Image(systemName: garment.verdictValue.symbol)
                    .font(.system(size: 38))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color.white, VerdictBadge.tint(garment.verdictValue, theme: theme))
                    .scaleEffect(appeared ? 1 : 0.2)
                    .offset(x: 10, y: 10)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(garment.item.isEmpty ? T("check.unknown") : garment.item).font(theme.heading(.title2))
                VerdictBadge(verdict: garment.verdictValue, large: true)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    CountUp(Double(garment.score), font: .system(size: 34, weight: .bold, design: theme.fontDesign))
                        .foregroundStyle(theme.accent)
                    Text(T("garment.score.of")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("garment.score.a11y", garment.score))
                Text(T("garment.for", type.title)).font(theme.font(.caption)).foregroundStyle(.secondary)
                InfoPill(T("label.ai"), systemImage: "sparkles", tint: .secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    // MARK: Farben des Teils gegen die eigene Palette (auf dem Gerät gerechnet)

    private var colorsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("garment.colors")).font(theme.font(.headline, weight: .semibold))
                if !garment.why.isEmpty { Text(garment.why).font(theme.font(.body)) }
                ForEach(garment.colors, id: \.self) { swatch in
                    if let value = swatch.value { matchRow(swatch: swatch, value: value) }
                }
                Label(T("garment.measured"), systemImage: "ruler")
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                if !garment.pattern.isEmpty {
                    Label(T("garment.pattern", garment.pattern), systemImage: "square.grid.3x3.fill")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private func matchRow(swatch: Swatch, value: UInt32) -> some View {
        let match = PaletteMatch.evaluate(value, type: type)
        let (text, symbol, tint): (String, String, Color) = {
            switch match {
            case .inPalette: return (T("match.in"), "checkmark.circle.fill", theme.accent)
            case .nearAvoid: return (T("match.avoid"), "exclamationmark.triangle.fill", .orange)
            case .neutral: return (T("match.neutral"), "arrow.left.and.right.circle", .secondary)
            }
        }()
        return HStack(spacing: 12) {
            SwatchView(color: value, name: swatch.name, size: 44) { shown = ShownColor(value: value) }
            Image(systemName: "arrow.right").font(.footnote).foregroundStyle(.secondary).accessibilityHidden(true)
            SwatchView(color: match.swatch, size: 44) { shown = ShownColor(value: match.swatch) }
            VStack(alignment: .leading, spacing: 2) {
                Text(swatch.name).font(theme.font(.subheadline, weight: .semibold))
                Label(text, systemImage: symbol).font(theme.font(.caption)).foregroundStyle(tint)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private var wearCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("garment.wear")).font(theme.font(.headline, weight: .semibold))
                if !garment.wearTip.isEmpty { Text(garment.wearTip).font(theme.font(.subheadline)) }
                if !garment.pairWith.isEmpty {
                    Text(T("garment.pair")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    ForEach(garment.pairWith, id: \.self) { swatch in
                        NamedSwatchRow(swatch: swatch) { shown = ShownColor(value: $0) }
                    }
                }
            }
        }
    }

    private func betterCard(_ better: UInt32) -> some View {
        Card {
            HStack(spacing: 14) {
                SwatchView(color: better, name: garment.better.name, size: 52) { shown = ShownColor(value: better) }
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("garment.better")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Text(garment.better.name.isEmpty ? ColorMath.word(better) : garment.better.name)
                        .font(theme.font(.headline, weight: .semibold))
                    Text(T("garment.better.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: Entscheidung

    private var decisionBar: some View {
        VStack(spacing: 8) {
            Text(T("garment.decide")).font(theme.font(.subheadline, weight: .semibold))
            HStack(spacing: 8) {
                ForEach([Decision.buy, .skip, .owned]) { option in
                    Button { onDecide(option) } label: {
                        VStack(spacing: 4) {
                            Image(systemName: option.symbol).font(.title3)
                            Text(option.title).font(theme.font(.caption, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .foregroundStyle(decision == option ? theme.onAccent : .primary)
                        .background(
                            Capsule().fill(decision == option ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(theme.accent.opacity(0.1)))
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(decision == option ? .isSelected : [])
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }
}
