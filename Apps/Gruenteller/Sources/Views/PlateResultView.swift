import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Nährstoff-Blüte, stärkste Quelle und größte Lücke, Tausch-Ideen, Vegan-Check.
struct PlateResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Query private var shopping: [ShoppingItem]

    let image: UIImage
    let analysis: PlateAnalysis
    let isDemo: Bool
    let onDone: () -> Void
    let onRetake: () -> Void

    @State private var portion: Double = 1
    @State private var name = ""
    @State private var saved = false
    @State private var addedSwaps: Set<String> = []
    @State private var showItems = false
    @State private var extras: Set<PlateExtra> = []
    /// Zutaten, die der Nutzer als „nicht auf dem Teller“ markiert hat (die KI hat sich geirrt).
    @State private var removedItems: Set<String> = []
    @State private var showNumbers = false

    private var targets: NutrientTargets { targetsStore.current }
    private var scaled: NutrientAmounts {
        PlateMath.total(analysis: analysis, removing: removedItems).scaled(portion) + PlateExtra.total(extras)
    }
    private var ratios: [Nutrient: Double] {
        Dictionary(uniqueKeysWithValues: Nutrient.allCases.map { ($0, scaled[$0] / max(targets.daily[$0], 0.0001)) })
    }
    /// Nährstoffe nach Anteil am Tagesziel, der stärkste zuerst.
    private var ranked: [Nutrient] { Nutrient.allCases.sorted { (ratios[$0] ?? 0) > (ratios[$1] ?? 0) } }
    private var strong: [Nutrient] { ranked.filter { (ratios[$0] ?? 0) >= 0.3 }.prefix(2).map { $0 } }
    private var weak: [Nutrient] {
        ranked.reversed().filter { n in (ratios[n] ?? 0) < 0.1 && !targets.supplements.contains { $0.covers == n } }.prefix(2).map { $0 }
    }

    var body: some View {
        Group {
            if analysis.isFood { content } else { notFood }
        }
        .screenBackground()
        .onAppear {
            name = analysis.mealName
            if analysis.isFood { extras = targets.defaultExtras }
        }
    }

    private var notFood: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 170, height: 170)
                .clipShape(Circle())
            Text(T("result.notFood.title")).font(theme.font(.title2, weight: .bold))
            Text(T("result.notFood.body")).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.notFood.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.notFood.retake"), action: onRetake).buttonStyle(.primary)
            Button(T("common.close"), action: onDone).buttonStyle(.secondary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                topBar
                NutrientFlower(ratios: ratios, image: image, size: 250)
                    .padding(.top, 4)
                headline
                veganCard
                extrasCard
                sharesCard
                if !analysis.swaps.isEmpty { swapsSection }
                if !analysis.absorptionTip.isEmpty { absorptionCard }
                portionCard
                itemsCard
                if isDemo { DemoPill() }
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var topBar: some View {
        HStack {
            Button(action: onDone) {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .frame(width: 40, height: 40)
                    .background(Color.cardBackground, in: Circle())
            }
            .accessibilityLabel(T("common.close"))
            Spacer()
            confidencePill
        }
        .padding(.top, 8)
    }

    private var confidencePill: some View {
        let (text, icon, tint): (String, String, Color) = {
            switch analysis.confidence {
            case "high": return (T("result.conf.high"), "checkmark.shield.fill", .green)
            case "low": return (T("result.conf.low"), "questionmark.circle.fill", .orange)
            default: return (T("result.conf.medium"), "shield.lefthalf.filled", .blue)
            }
        }()
        return InfoPill(text, systemImage: icon, tint: tint)
    }

    private var headline: some View {
        VStack(spacing: 8) {
            TextField(T("result.name"), text: $name)
                .font(theme.font(.title3, weight: .bold))
                .multilineTextAlignment(.center)
            if let best = strong.first {
                Text(strong.count > 1 ? T("result.strong.two", strong[0].title, strong[1].title) : T("result.strong.one", best.title))
                    .font(theme.font(.title2, weight: .heavy))
                    .foregroundStyle(theme.gradient)
                    .multilineTextAlignment(.center)
            } else {
                Text(T("result.strong.none")).font(theme.font(.title3, weight: .bold)).multilineTextAlignment(.center)
            }
            if !weak.isEmpty {
                Text(T("result.weak", weak.map(\.title).formatted(.list(type: .and))))
                    .font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
            if !analysis.note.isEmpty {
                Text(analysis.note).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
        }
    }

    @ViewBuilder
    private var veganCard: some View {
        if analysis.veganStatus != "vegan" {
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    Label(analysis.veganStatus == "not_vegan" ? T("vegan.not") : T("vegan.unsure"),
                          systemImage: "exclamationmark.triangle.fill")
                        .font(theme.font(.headline, weight: .bold))
                        .foregroundStyle(.orange)
                    ForEach(analysis.veganFlags, id: \.self) { flag in
                        Text("• \(flag.item): \(flag.reason)").font(theme.font(.subheadline))
                    }
                    Text(T("vegan.check")).font(.caption).foregroundStyle(.secondary)
                }
            }
        } else {
            InfoPill(T("vegan.ok"), systemImage: "leaf.fill", tint: theme.accent)
        }
    }

    private var insights: [NutrientInsight] {
        NutrientInsight.make(
            total: scaled,
            items: analysis.items.filter { !removedItems.contains($0.id) },
            portion: portion, extras: extras, confidence: analysis.confidence, targets: targets
        )
    }

    /// Je Nährstoff: Stufe in Worten, Grund und Sicherheit; Zahlen erst auf Wunsch und nur als Spanne.
    private var sharesCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(T("result.shares")).font(theme.font(.subheadline, weight: .semibold))
                    Spacer()
                    Button(showNumbers ? T("result.numbers.hide") : T("result.numbers.show")) {
                        withAnimation(.snappy) { showNumbers.toggle() }
                    }
                    .font(.caption.weight(.semibold))
                }
                ForEach(insights, id: \.nutrient) { insight in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(alignment: .firstTextBaseline) {
                            Label(insight.nutrient.title, systemImage: insight.nutrient.systemImage)
                                .font(theme.font(.subheadline, weight: .semibold))
                                .foregroundStyle(insight.nutrient.tint)
                            Spacer()
                            Text(insight.levelLabel).font(theme.font(.subheadline, weight: .bold))
                        }
                        if insight.nutrient.photoEstimable {
                            ShareBar(ratio: insight.ratio, tint: insight.nutrient.tint)
                        }
                        HStack(spacing: 6) {
                            Text(insight.sources.isEmpty ? T("result.reason.none") : T("result.reason", insight.sources.formatted(.list(type: .and))))
                            Spacer(minLength: 4)
                            Text(insight.certainty.label).foregroundStyle(insight.certainty == .low ? Color.orange : Color.secondary)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        if showNumbers {
                            Text(numbersText(insight))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
                if showNumbers {
                    Text(T("result.kcal", Int(scaled.kcal.rounded()))).font(.caption2).foregroundStyle(.secondary)
                }
                Text(T("result.shares.hint")).font(.caption2).foregroundStyle(.secondary)
            }
        }
    }

    /// Zahlen nur, wo ein Foto sie hergibt (Eiweiß, Eisen) oder der Nutzer selbst etwas angehakt hat.
    private func numbersText(_ insight: NutrientInsight) -> String {
        if insight.nutrient.photoEstimable { return T("result.range", insight.rangeText) }
        let ticked = PlateExtra.total(extras)[insight.nutrient]
        return ticked > 0 ? T("result.range.ticked", insight.nutrient.estimate(ticked)) : T("result.range.none")
    }

    /// Angereichertes sieht kein Foto: mit einem Tipp ergänzen, die App rechnet es auf dem Gerät dazu.
    private var extrasCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("extra.title")).font(theme.font(.subheadline, weight: .semibold))
                ForEach(PlateExtra.allCases) { extra in
                    let on = extras.contains(extra)
                    Button {
                        Haptics.tick()
                        withAnimation(.snappy) {
                            if on { extras.remove(extra) } else { extras.insert(extra) }
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: on ? "checkmark.circle.fill" : "plus.circle")
                                .font(.title3)
                                .foregroundStyle(on ? theme.accent : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(extra.title).font(theme.font(.subheadline, weight: .semibold))
                                Text(extra.detail).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    private var swapsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("result.swaps"))
            ForEach(analysis.swaps) { swap in
                let added = addedSwaps.contains(swap.id) || shopping.contains { $0.source == "swap" && $0.title == swap.to }
                Card(padding: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
                                if !swap.from.isEmpty {
                                    Text(T("result.swap.from", swap.from)).font(theme.font(.caption)).foregroundStyle(.secondary)
                                }
                                Label(swap.to, systemImage: "arrow.turn.down.right")
                                    .font(theme.font(.subheadline, weight: .semibold))
                            }
                            Spacer()
                            if let n = swap.nutrientValue {
                                Text(swap.gain)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(n.tint, in: Capsule())
                            }
                        }
                        Button {
                            addSwap(swap)
                        } label: {
                            Label(added ? T("result.swap.added") : T("result.swap.add"), systemImage: added ? "checkmark" : "cart.badge.plus")
                        }
                        .buttonStyle(.secondary)
                        .disabled(added)
                    }
                }
            }
        }
    }

    private var absorptionCard: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "drop.triangle.fill")
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 36, height: 36)
                    .background(theme.gradient, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("result.absorption")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                    Text(analysis.absorptionTip).font(theme.font(.subheadline))
                }
            }
        }
    }

    private var portionCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(T("result.portion")).font(theme.font(.subheadline, weight: .semibold))
                    Spacer()
                    Text(portion.formatted(.percent.precision(.fractionLength(0))))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(theme.accent)
                }
                Slider(value: $portion, in: 0.25...2.5, step: 0.25, onEditingChanged: { _ in Haptics.tick() })
                    .tint(theme.accent)
                Text(T("result.portion.hint")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var itemsCard: some View {
        Card {
            DisclosureGroup(isExpanded: $showItems) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("result.items.hint")).font(.caption).foregroundStyle(.secondary)
                    ForEach(analysis.items) { item in
                        let removed = removedItems.contains(item.id)
                        HStack {
                            Text(item.name).font(.subheadline).strikethrough(removed)
                                .foregroundStyle(removed ? Color.secondary : Color.primary)
                            Spacer()
                            Text(T("amount.span", Certainty.medium.roughSpan(item.grams * portion, step: 5), "g"))
                                .font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
                            Button {
                                Haptics.tick()
                                withAnimation(.snappy) {
                                    if removed { removedItems.remove(item.id) } else { removedItems.insert(item.id) }
                                }
                            } label: {
                                Image(systemName: removed ? "arrow.uturn.backward.circle" : "minus.circle")
                                    .font(.title3)
                                    .foregroundStyle(removed ? theme.accent : Color.secondary)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(removed ? T("result.item.restore") : T("result.item.remove"))
                        }
                        Divider()
                    }
                }
                .padding(.top, 8)
            } label: {
                Text(T("result.items", analysis.items.count)).font(theme.font(.subheadline, weight: .semibold))
            }
            .tint(theme.accent)
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button {
                save()
            } label: {
                Label(saved ? T("result.saved") : T("result.save"), systemImage: saved ? "checkmark" : "plus")
            }
            .buttonStyle(.primary)
            .disabled(saved)
            if saved {
                Button(T("result.done"), action: onDone).buttonStyle(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func addSwap(_ swap: Swap) {
        context.insert(ShoppingItem(title: swap.to, detail: swap.gain, nutrient: swap.nutrientValue, source: "swap"))
        try? context.save()
        Haptics.success()
        addedSwaps.insert(swap.id)
        Achievements.evaluate(context: context, badges: badges, targets: targets)
    }

    private func save() {
        let plate = Plate(
            name: name.isEmpty ? analysis.mealName : name,
            amounts: scaled,
            confidence: analysis.confidence,
            veganStatus: analysis.veganStatus,
            photo: ImagePrep.thumbnailJPEG(image),
            swaps: analysis.swaps,
            plantNames: analysis.items.filter { !removedItems.contains($0.id) }.map(\.name)
        )
        context.insert(plate)
        try? context.save()
        Haptics.success()
        withAnimation(.spring) { saved = true }
        Achievements.evaluate(context: context, badges: badges, targets: targets)
        Task {
            try? await Task.sleep(nanoseconds: 1_100_000_000)
            onDone()
        }
    }
}

/// Gespeicherter Teller: Blüte, Anteile, Tausch-Ideen.
struct PlateDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    let plate: Plate

    @State private var again = false

    /// Gleichen Teller noch einmal eintragen, ohne neues Foto und ohne neue Auswertung (spart eine Gratis-Analyse).
    private func eatAgain() {
        context.insert(Plate(name: plate.name, amounts: plate.amounts, confidence: plate.confidence,
                             veganStatus: plate.veganStatus, photo: plate.photo, swaps: plate.swaps,
                             plantNames: plate.plantNames, source: plate.source))
        try? context.save()
        Haptics.success()
        withAnimation(.spring) { again = true }
        Achievements.evaluate(context: context, badges: badges, targets: targetsStore.current)
    }

    private var ratios: [Nutrient: Double] {
        Dictionary(uniqueKeysWithValues: Nutrient.allCases.map { ($0, plate.amounts[$0] / max(targetsStore.current.daily[$0], 0.0001)) })
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                NutrientFlower(ratios: ratios, image: plate.photo.flatMap(UIImage.init(data:)), size: 220)
                Text(plate.date.formatted(date: .complete, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                Card {
                    VStack(spacing: 10) {
                        ForEach(Nutrient.allCases) { nutrient in
                            HStack {
                                Label(nutrient.title, systemImage: nutrient.systemImage).foregroundStyle(nutrient.tint)
                                Spacer()
                                if nutrient.photoEstimable {
                                    Text(nutrient.shown(plate.amounts[nutrient], source: plate.source, confidence: plate.confidence)).monospacedDigit().foregroundStyle(.secondary)
                                }
                                Text(T("level.\(NutrientInsight.level(for: ratios[nutrient] ?? 0).rawValue)"))
                                    .fontWeight(.semibold)
                            }
                            .font(theme.font(.subheadline))
                        }
                    }
                }
                Button {
                    eatAgain()
                } label: {
                    Label(again ? T("detail.again.done") : T("detail.again"), systemImage: again ? "checkmark" : "arrow.counterclockwise")
                }
                .buttonStyle(.primary)
                .disabled(again)
                Text(T("detail.again.hint")).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                if !plate.swaps.isEmpty {
                    SectionHeader(T("result.swaps"))
                    ForEach(plate.swaps) { swap in
                        KeyValueRow(swap.to, value: swap.gain, systemImage: "arrow.triangle.swap")
                    }
                }
                Button(role: .destructive) {
                    context.delete(plate)
                    try? context.save()
                    dismiss()
                } label: {
                    Label(T("common.delete"), systemImage: "trash")
                }
                .buttonStyle(.secondary)
            }
            .padding(20)
        }
        .screenBackground()
        .navigationTitle(plate.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
