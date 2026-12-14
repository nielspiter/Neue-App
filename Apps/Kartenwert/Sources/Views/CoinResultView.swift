import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis für Münzen (Entwurf Ergebnis A1, Münz-Fassung): Urteil oben, Name, Land/Jahr/Prägezeichen, Seltenheit als Regler,
/// Wert je Erhaltungsgrad als Spanne, Metall und Gewicht (kein Schmelzwert in Euro), „Echte Verkäufe ansehen“, „In die Sammlung“.
struct CoinResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context

    let image: UIImage
    let analysis: CoinAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    var canReanalyze: Bool = false
    var onCorrect: ([String: String]) -> Void = { _ in }
    let onDone: (Bool) -> Void

    @State private var saved: CollectedCoin?
    @State private var confirmed: Bool?
    @State private var showCorrection = false

    private var isConfirmed: Bool { confirmed ?? (Confidence(analysis.identificationConfidence) != .low) }
    private var price: PriceEstimate { analysis.price.normalized }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved != nil) }
                }
            }
            .sheet(isPresented: $showCorrection) {
                CorrectionSheet(title: T("coin.fix.title"), fields: [
                    CorrectionField(label: T("fix.name"), value: analysis.coin.name),
                    CorrectionField(label: T("coin.fix.country"), value: analysis.coin.country),
                    CorrectionField(label: T("coin.fix.year"), placeholder: "1972", value: analysis.coin.year),
                    CorrectionField(label: T("coin.fix.mint"), placeholder: "D", value: analysis.coin.mintMark)
                ]) { changes in
                    onCorrect(changes)
                }
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "circle.dashed").font(.system(size: 64)).foregroundStyle(.secondary)
            Text(T("coin.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("coin.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 16) {
                if isConfirmed {
                    let tier = CoinValuation.tier(of: analysis)
                    VerdictBand(tier: tier, sentence: T("coin.tier.\(tier.rawValue).tip"), presumed: true)
                }
                header
                if !isConfirmed { editionChoice }
                RarityMeter(fraction: analysis.rarityFraction, caption: Valuation.rarityWord(analysis.rarityFraction))
                if isConfirmed { valueCard }
                conditionCard
                if !analysis.coin.metalLine.isEmpty { metalCard }
                if analysis.authenticity.concerns { AuthenticityCard(authenticity: analysis.authenticity) }
                if isConfirmed { SoldItemsButton(url: CoinValuation.soldItemsURL(analysis)) }
                VStack(alignment: .leading, spacing: 8) {
                    if !analysis.note.isEmpty {
                        Label(analysis.note, systemImage: "info.circle").font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    if isDemo { DemoPill() }
                    Text(T("coin.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actionBar }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(uiImage: image)
                .resizable().scaledToFill()
                .frame(width: 92, height: 92)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.white.opacity(0.5), lineWidth: 1) }
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(T("kind.coin").uppercased())
                    .font(theme.font(.caption, weight: .bold)).tracking(1.1).foregroundStyle(theme.accent)
                Text(analysis.coin.name).font(theme.heading(.title2)).fixedSize(horizontal: false, vertical: true)
                if !analysis.coin.issueLine.isEmpty {
                    Text(analysis.coin.issueLine).font(theme.font(.subheadline, weight: .medium)).foregroundStyle(.secondary)
                }
                FlowLayout(spacing: 6) {
                    ForEach([analysis.coin.denomination, analysis.coin.series, analysis.coin.variant].filter { !$0.isEmpty }, id: \.self) { Chip($0) }
                }
                ConfidenceBadge(Confidence(analysis.identificationConfidence), reason: T("result.idConfidence"), style: .dots)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    /// Bei Unsicherheit Auswahl statt Raten (Entwurf Kernablauf B3, Münz-Fassung).
    private var editionChoice: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("coin.choose.title"), systemImage: "questionmark.circle.fill")
                    .font(theme.font(.headline, weight: .bold)).foregroundStyle(.orange)
                Text(T("coin.choose.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                EditionRow(title: analysis.coin.name, detail: analysis.coin.issueLine, price: nil) {
                    withAnimation(.spring) { confirmed = true }
                }
                let candidates = (analysis.alternatives ?? []).filter { !$0.label.isEmpty }.prefix(3)
                if canReanalyze {
                    ForEach(Array(candidates), id: \.self) { candidate in
                        EditionRow(title: candidate.name.isEmpty ? analysis.coin.name : candidate.name,
                                   detail: [candidate.year, candidate.mintMark, candidate.variant].filter { !$0.isEmpty }.joined(separator: " · "),
                                   price: nil) {
                            onCorrect([T("coin.fix.coin"): candidate.label])
                        }
                    }
                    Button { showCorrection = true } label: {
                        Label(T("choose.none"), systemImage: "pencil").font(theme.font(.subheadline, weight: .semibold))
                    }
                    .tint(theme.accent)
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    /// Wert je Erhaltungsgrad als Spanne; der geschätzte Zustand ist markiert.
    private var valueCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("coin.value"))
            Text(Valuation.coarseRangeText(price.low, price.high, currency: price.currency))
                .font(theme.heading(.largeTitle)).monospacedDigit()
            Text(T("coin.value.basis", analysis.condition.title)).font(theme.font(.footnote)).foregroundStyle(.secondary)
            let grades = analysis.gradePrices ?? []
            if !grades.isEmpty {
                VStack(spacing: 6) {
                    ForEach(grades, id: \.self) { row in
                        let isCurrent = row.grade == analysis.condition.grade
                        HStack {
                            Text(row.title).font(theme.font(.subheadline, weight: isCurrent ? .bold : .regular))
                            if isCurrent {
                                Text(T("coin.grade.yours")).font(theme.font(.caption2, weight: .bold))
                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                    .background(theme.accent.opacity(0.15), in: Capsule())
                                    .foregroundStyle(theme.accent)
                            }
                            Spacer()
                            Text(Valuation.coarseRangeText(row.low, row.high, currency: price.currency))
                                .font(theme.font(.subheadline, weight: isCurrent ? .bold : .regular)).monospacedDigit()
                        }
                    }
                }
            } else {
                Text(T("coin.faceValue")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    /// Zustand in einfachen Worten, immer „nach Foto geschätzt“.
    private var conditionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SectionHeader(T("coin.condition"))
                Spacer()
                Text(analysis.condition.title).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(theme.accent)
            }
            if !analysis.condition.wear.isEmpty {
                Label(analysis.condition.wear, systemImage: "hand.point.up.left").font(theme.font(.subheadline))
            }
            if !analysis.condition.scratches.isEmpty {
                Label(analysis.condition.scratches, systemImage: "scribble").font(theme.font(.subheadline))
            }
            if !analysis.condition.toning.isEmpty {
                Label(analysis.condition.toning, systemImage: "drop.halffull").font(theme.font(.subheadline))
            }
            Text(T("coin.condition.photo")).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private var metalCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "scalemass.fill").font(.title3).foregroundStyle(AppRecipe.gold)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("coin.metal")).font(theme.font(.subheadline, weight: .semibold))
                Text(analysis.coin.metalLine).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if analysis.coin.isPrecious {
                    Text(T("coin.metal.noMelt")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .cardSurface()
    }

    private var actionBar: some View {
        VStack(spacing: 10) {
            if saved == nil {
                Button { save() } label: {
                    Label(T("result.add"), systemImage: "plus.circle.fill")
                }
                .buttonStyle(.primary)
                .disabled(!analysis.isUsable)
            } else {
                Label(T("coin.added"), systemImage: "checkmark.circle.fill")
                    .font(theme.font(.subheadline, weight: .bold)).foregroundStyle(theme.accent)
                Button { onRetake() } label: {
                    Label(T("coin.next"), systemImage: "camera.viewfinder")
                }
                .buttonStyle(.primary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func save() {
        Haptics.success()
        let coin = CollectedCoin(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image))
        coin.identityConfirmed = isConfirmed
        context.insert(coin)
        try? context.save()
        withAnimation { saved = coin }
    }
}

/// Eine Zeile der Ausgabe-Auswahl: Name, Angaben, Preisspanne (falls bekannt), antippen wählt sie.
struct EditionRow: View {
    @Environment(\.theme) private var theme
    let title: String
    let detail: String
    let price: String?
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(theme.font(.subheadline, weight: .semibold)).multilineTextAlignment(.leading)
                    if !detail.isEmpty {
                        Text(detail).font(theme.font(.caption)).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                    }
                }
                Spacer(minLength: 4)
                if let price { Text(price).font(theme.font(.subheadline, weight: .semibold)).monospacedDigit() }
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
