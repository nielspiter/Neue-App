import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Netto-Carbs groß, was das für den Tag bedeutet, Low-Carb-Tausch, Bestandteile.
struct KetoResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]

    let image: UIImage
    let analysis: KetoAnalysis
    let isDemo: Bool
    let onDone: () -> Void
    let onRetake: () -> Void

    @State private var portion: Double = 1
    @State private var applied: Set<Int> = []
    /// Bestandteile, die der Nutzer nicht isst (Indizes in `analysis.items`).
    @State private var excluded: Set<Int> = []
    /// Zuschlag für Soße, Panade oder Dressing, die das Foto nicht zeigt.
    @State private var extraCarbs: Double = 0
    @State private var name = ""
    @State private var saved = false

    private static let portions: [Double] = [0.5, 0.75, 1, 1.25, 1.5, 2]
    private static let extras: [Double] = [0, 5, 10, 20]

    private var budget: Double { planStore.budget }
    private var before: Double { meals.on(.now).totals.netCarbs }
    private var total: KetoMacros {
        var sum = analysis.adjustedTotal(applying: applied, excluding: excluded, portion: portion)
        sum.netCarbs += extraCarbs
        sum.kcal += extraCarbs * 4
        return sum
    }
    /// Alle Bestandteile (gleiche Reihenfolge wie `analysis.items`), mit Tausch und Portion.
    private var displayItems: [KetoItem] { analysis.adjustedItems(applying: applied, portion: portion) }
    /// Was gespeichert wird: ohne weggelassene Bestandteile.
    private var eatenItems: [KetoItem] { analysis.adjustedItems(applying: applied, excluding: excluded, portion: portion) }
    private var range: (low: Double, high: Double) {
        KetoAnalysis.range(netCarbs: total.netCarbs, confidence: analysis.confidence, itemCount: eatenItems.count)
    }
    private var dayLight: CarbLight { CarbLight.forDay(netCarbs: before + total.netCarbs, budget: budget) }
    /// Nur Tausche, deren Bestandteil im Ergebnis vorkommt (sonst ließe sich nichts umrechnen).
    private var usableSwaps: [IndexedSwap] {
        analysis.swaps.indices
            .filter { analysis.itemIndex(for: analysis.swaps[$0]) != nil }
            .map { IndexedSwap(id: $0, swap: analysis.swaps[$0]) }
    }

    var body: some View {
        Group {
            if analysis.isFood {
                content
            } else {
                notFood
            }
        }
        .screenBackground()
        .onAppear { name = analysis.mealName }
    }

    private var notFood: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 150, height: 150)
                .clipShape(Circle())
            Text(T("result.notFood.title")).font(theme.heading(.title2))
            Text(analysis.note.isEmpty ? T("result.notFood.body") : analysis.note)
                .foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.notFood.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.retake"), action: onRetake).buttonStyle(.primary)
            Button(T("common.close"), action: onDone).buttonStyle(.secondary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                dayImpact
                if !usableSwaps.isEmpty { swapCard }
                hiddenCard
                portionCard
                itemsCard
                Card { MacroSplitBar(macros: total) }
                confidence
                if isDemo { DemoPill() }
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    // MARK: Kopf: Foto klein links, Zahl groß rechts

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 112, height: 140)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                ratingPill
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    CountUp(total.netCarbs, font: .system(size: 58, weight: .heavy, design: theme.fontDesign))
                        .foregroundStyle(theme.gradient)
                        .id(total.netCarbs)
                    Text("g").font(theme.heading(.title2)).foregroundStyle(.secondary)
                }
                Text(T("result.netCarbs")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                Text(T("result.range", range.low.whole, range.high.whole))
                    .font(.footnote.weight(.semibold))
                Text(T("result.share", (budget > 0 ? total.netCarbs / budget : 0).formatted(.percent.precision(.fractionLength(0)))))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 12)
        .overlay(alignment: .topTrailing) {
            Button(action: onDone) {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .frame(width: 36, height: 36)
                    .background(Color.secondary.opacity(0.15), in: Circle())
            }
            .foregroundStyle(.primary)
            .accessibilityLabel(T("common.close"))
        }
    }

    private var ratingPill: some View {
        let rating = analysis.ketoRating
        let tint: Color = rating == "keto" ? CarbLight.green.color : rating == "low_carb" ? CarbLight.yellow.color : CarbLight.red.color
        return InfoPill(T("rating.\(rating)"), systemImage: "leaf.fill", tint: tint)
    }

    // MARK: Was das für heute bedeutet

    private var dayImpact: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("result.after")).font(theme.heading(.headline))
                        Text(T("result.after.sub", (before + total.netCarbs).whole, budget.whole))
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Spacer()
                    TrafficLight(light: dayLight, lampSize: 18)
                }
                CarbBudgetBar(parts: meals.on(.now).map(\.netCarbs), highlight: total.netCarbs, budget: budget)
                Text(dayLight == .green ? T("result.after.green", max(budget - before - total.netCarbs, 0).whole) : dayLight.detail)
                    .font(theme.font(.subheadline))
            }
        }
    }

    // MARK: Low-Carb-Tausch

    private var swapCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("result.swaps"), systemImage: "arrow.triangle.swap")
                    .font(theme.heading(.headline))
                    .foregroundStyle(theme.accent)
                ForEach(usableSwaps) { entry in
                    swapRow(index: entry.id, swap: entry.swap)
                }
                Text(T("result.swaps.hint")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func swapRow(index: Int, swap: KetoSwap) -> some View {
        let original = analysis.itemIndex(for: swap).map { analysis.items[$0].netCarbs * portion } ?? 0
        let saving = max(original - swap.newNetCarbs * portion, 0)
        let isOn = applied.contains(index)
        return Button {
            Haptics.tick()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                if isOn { applied.remove(index) } else { applied.insert(index) }
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? CarbLight.green.color : .secondary)
                VStack(alignment: .leading, spacing: 3) {
                    Text(swap.item + " → " + swap.swapTo)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .multilineTextAlignment(.leading)
                    if !swap.reason.isEmpty {
                        Text(swap.reason).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                    }
                }
                Spacer(minLength: 6)
                Text(T("result.swap.saving", saving.whole))
                    .font(.subheadline.weight(.heavy).monospacedDigit())
                    .foregroundStyle(CarbLight.green.color)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOn ? T("result.swap.on") : T("result.swap.off"))
    }

    private var hiddenCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("result.hidden"), systemImage: "eye.trianglebadge.exclamationmark")
                    .font(theme.heading(.headline))
                ForEach(analysis.hiddenCarbs, id: \.self) { hint in
                    HStack(alignment: .top, spacing: 8) {
                        Text("•")
                        Text(hint).font(theme.font(.subheadline))
                    }
                }
                Text(T("result.hidden.ask")).font(theme.font(.subheadline, weight: .semibold))
                Picker(T("result.hidden.ask"), selection: $extraCarbs) {
                    ForEach(Self.extras, id: \.self) { value in
                        Text(value == 0 ? T("result.hidden.none") : T("result.swap.plus", value.whole)).tag(value)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: extraCarbs) { _, _ in Haptics.tick() }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Portion und Bestandteile

    private var portionCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.portion")).font(theme.font(.subheadline, weight: .semibold))
                Picker(T("result.portion"), selection: $portion) {
                    ForEach(Self.portions, id: \.self) { value in
                        Text(Self.portionLabel(value)).tag(value)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: portion) { _, _ in Haptics.tick() }
            }
        }
    }

    static func portionLabel(_ value: Double) -> String {
        switch value {
        case 0.5: return "½"
        case 0.75: return "¾"
        case 1.25: return "1¼"
        case 1.5: return "1½"
        default: return value.whole + "×"
        }
    }

    private var itemsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.items")).font(theme.heading(.headline))
                Text(T("result.items.hint")).font(.caption).foregroundStyle(.secondary)
                ForEach(Array(displayItems.enumerated()), id: \.offset) { index, item in
                    let isOut = excluded.contains(index)
                    Button {
                        Haptics.tick()
                        withAnimation(.snappy) {
                            if isOut { excluded.remove(index) } else { excluded.insert(index) }
                        }
                    } label: {
                    HStack(spacing: 10) {
                        Image(systemName: isOut ? "circle" : "checkmark.circle.fill")
                            .foregroundStyle(isOut ? Color.secondary : theme.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(item.name).font(theme.font(.subheadline)).strikethrough(isOut)
                                if item.mainCarbSource {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.caption)
                                        .foregroundStyle(CarbLight.yellow.color)
                                        .accessibilityLabel(T("result.mainSource"))
                                }
                            }
                            Text(T("result.item.detail", item.grams.whole, item.fiber.whole))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        CarbBadge(netCarbs: item.netCarbs, budget: budget)
                            .opacity(isOut ? 0.35 : 1)
                    }
                    .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(isOut ? T("result.item.out") : T("result.item.in"))
                    Divider()
                }
                HStack(spacing: 10) {
                    KeyValueRow(T("macro.protein"), value: "\(total.protein.whole) g")
                    KeyValueRow(T("macro.fat"), value: "\(total.fat.whole) g")
                }
                if planStore.plan?.showsCalories ?? true {
                    KeyValueRow(T("macro.kcal"), value: "\(total.kcal.whole) kcal")
                }
            }
        }
    }

    private var confidence: some View {
        let (text, icon, tint): (String, String, Color) = {
            switch analysis.confidence {
            case "high": return (T("result.conf.high"), "checkmark.seal.fill", .green)
            case "low": return (T("result.conf.low"), "questionmark.circle.fill", .orange)
            default: return (T("result.conf.medium"), "seal.fill", .blue)
            }
        }()
        return VStack(spacing: 6) {
            InfoPill(text, systemImage: icon, tint: tint)
            if !analysis.note.isEmpty {
                Text(analysis.note).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
        }
    }

    // MARK: Aktionen

    private var actions: some View {
        VStack(spacing: 10) {
            TextField(T("result.name"), text: $name)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.secondary.opacity(0.1), in: Capsule())
                .disabled(saved)
            Button {
                save()
            } label: {
                Label(saved ? T("result.saved") : T("result.save"), systemImage: saved ? "checkmark" : "plus")
            }
            .buttonStyle(.primary)
            .disabled(saved)
            if !saved {
                Button(T("result.retake"), action: onRetake).buttonStyle(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func save() {
        let finalName = name.trimmingCharacters(in: .whitespaces).isEmpty ? analysis.mealName : name
        let meal = KetoMeal(
            name: finalName,
            macros: total,
            confidence: analysis.confidence,
            swapsUsed: applied.count,
            carbsSaved: analysis.carbsSaved(applying: applied, excluding: excluded, portion: portion),
            photo: ImagePrep.thumbnailJPEG(image),
            items: eatenItems
        )
        context.insert(meal)
        try? context.save()
        Haptics.success()
        withAnimation(.spring) { saved = true }
        if dayLight == .green { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, budget: budget)
        Task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            onDone()
        }
    }
}

struct IndexedSwap: Identifiable {
    let id: Int
    let swap: KetoSwap
}
