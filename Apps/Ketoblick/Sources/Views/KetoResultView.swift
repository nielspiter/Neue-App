import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Netto-Carbs groß, was das für den Tag bedeutet, Low-Carb-Tausch, Bestandteile.
struct KetoResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]

    let image: UIImage
    let analysis: KetoAnalysis
    let isDemo: Bool
    /// Mahlzeit wurde mit Worten beschrieben, nicht fotografiert: kein Foto zeigen oder speichern.
    var isDescribed = false
    let onDone: () -> Void
    let onRetake: () -> Void
    /// Dasselbe Foto mit Angaben des Nutzers neu auswerten (`nil` = nicht mehr möglich).
    var onCorrect: (([String: String]) -> Void)? = nil
    @State private var showCorrection = false

    @State private var portion: Double = 1
    @State private var applied: Set<Int> = []
    /// Bestandteile, die der Nutzer nicht isst (Indizes in `analysis.items`).
    @State private var excluded: Set<Int> = []
    /// Zuschlag für Soße, Panade oder Dressing, die das Foto nicht zeigt.
    @State private var extraCarbs: Double = 0
    @State private var name = ""
    @State private var saved = false

    /// Drei klare Knöpfe statt vieler Stufen: weniger, normal, mehr.
    private static let portions: [Double] = [0.5, 1, 1.5]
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
        KetoAnalysis.range(netCarbs: total.netCarbs, confidence: analysis.confidence, itemCount: eatenItems.count,
                           fromLabel: analysis.fromLabel)
    }
    private var advice: KetoAdvice {
        KetoAdvice.best(for: analysis, applied: applied, excluded: excluded, portion: portion, extra: extraCarbs,
                        before: before, budget: budget)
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
        .sheet(isPresented: $showCorrection) {
            CorrectionSheet(
                title: T("correct.title"),
                fields: [
                    CorrectionField(label: T("correct.what"), placeholder: analysis.mealName),
                    CorrectionField(label: T("correct.amount"), placeholder: T("correct.amount.placeholder")),
                    CorrectionField(label: T("correct.sauce"), placeholder: T("correct.sauce.placeholder"))
                ]
            ) { changes in
                showCorrection = false
                if !changes.isEmpty { onCorrect?(changes) }
            }
        }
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
                nextStep
                dayImpact
                if !usableSwaps.isEmpty { swapCard }
                if !analysis.fromLabel { hiddenCard }
                portionCard
                itemsCard
                Card { MacroSplitBar(macros: total) }
                confidence
                if isDemo { DemoPill() }
                MedicalDisclaimer(text: T("disclaimer"))
                // Bei sehr großer Schrift würden feste Knöpfe unten den halben Bildschirm verdecken: dann mitscrollen.
                if typeSize.isAccessibilitySize { actions }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { if !typeSize.isAccessibilitySize { actions } }
    }

    // MARK: Kopf: Foto klein links, Zahl groß rechts

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            Group {
                if isDescribed {
                    Image(systemName: "text.bubble.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(theme.accent)
                        .frame(width: 112, height: 140)
                        .background(theme.accent.opacity(0.12))
                        .accessibilityLabel(T("describe.badge"))
                } else {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 112, height: 140)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                sourcePill
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(range.low == range.high ? range.low.whole : "\(range.low.whole)–\(range.high.whole)")
                        .font(.system(size: 50, weight: .heavy, design: theme.fontDesign))
                        .monospacedDigit()
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .foregroundStyle(theme.gradient)
                        .contentTransition(.numericText(value: total.netCarbs))
                        .animation(.snappy, value: total.netCarbs)
                    Text("g").font(theme.heading(.title2)).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("result.range.a11y", range.low.whole, range.high.whole))
                Text(analysis.fromLabel ? T("result.netCarbs.label") : T("result.netCarbs"))
                    .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                Text(shareText)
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

    /// Herkunft und Sicherheit der Werte: vom Etikett, sicher, mittel, unsicher.
    private var sourcePill: some View {
        if analysis.fromLabel {
            return InfoPill(T("result.source.label"), systemImage: "doc.text.magnifyingglass", tint: CarbLight.green.color)
        }
        switch analysis.confidence {
        case "high": return InfoPill(T("result.conf.high"), systemImage: "checkmark.seal.fill", tint: .green)
        case "low": return InfoPill(T("result.conf.low"), systemImage: "questionmark.circle.fill", tint: .orange)
        default: return InfoPill(T("result.conf.medium"), systemImage: "seal.fill", tint: .blue)
        }
    }

    // MARK: Der eine nächste Schritt (rechnet das Gerät)

    private var nextStep: some View {
        let (text, button, action): (String, String?, (() -> Void)?) = {
            switch advice {
            case .fits:
                return (T("step.fits", max(budget - before - total.netCarbs, 0).whole), nil, nil)
            case .swap(let index):
                let swap = analysis.swaps[index]
                return (T("step.swap", swap.item, swap.swapTo), T("step.apply"), { _ = applied.insert(index) })
            case .leaveOut(let index):
                return (T("step.leaveOut", displayItems[index].name), T("step.apply"), { _ = excluded.insert(index) })
            case .halfPortion:
                return (T("step.half"), T("step.apply"), { portion = 0.5 })
            case .over:
                return (T("step.over"), nil, nil)
            }
        }()
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: advice == .fits ? "checkmark.circle.fill" : "arrow.turn.down.right")
                        .font(.title2)
                        .foregroundStyle(advice == .fits ? CarbLight.green.color : theme.accent)
                    Text(text).font(theme.font(.subheadline, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                if let button, let action {
                    Button(button) {
                        Haptics.tick()
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { action() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.accent)
                    .padding(.leading, 40)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Was das für heute bedeutet

    /// Tagesstand nach dieser Mahlzeit als Spanne: bisherige Einträge (mit ihren Spannen) plus diese Schätzung.
    private var dayLow: Double { meals.on(.now).netRange.low + range.low }
    private var dayHigh: Double { meals.on(.now).netRange.high + range.high }
    private var lightLow: CarbLight { CarbLight.forDay(netCarbs: dayLow, budget: budget) }
    private var lightHigh: CarbLight { CarbLight.forDay(netCarbs: dayHigh, budget: budget) }

    private var shareText: String {
        func percent(_ value: Double) -> String {
            (budget > 0 ? value / budget : 0).formatted(.percent.precision(.fractionLength(0)))
        }
        return range.low == range.high ? T("result.share", percent(range.low))
                                       : T("result.shareRange", percent(range.low), percent(range.high))
    }

    private var dayImpact: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("result.after")).font(theme.heading(.headline))
                        Text(dayLow == dayHigh ? T("result.after.sub", dayLow.whole, budget.whole)
                                                : T("result.after.subRange", dayLow.whole, dayHigh.whole, budget.whole))
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Spacer()
                    TrafficLight(light: dayLight, lampSize: 18)
                }
                CarbBudgetBar(parts: meals.on(.now).map(\.netCarbs), highlight: total.netCarbs, budget: budget)
                Text(dayLight == .green ? T("result.after.green", max(budget - before - total.netCarbs, 0).whole) : dayLight.detail)
                    .font(theme.font(.subheadline))
                // Nr. 37: Wenn die Spanne über eine Ampel-Grenze reicht, sagen, dass es auch anders ausgehen kann.
                if lightLow != lightHigh {
                    Text(T("result.after.uncertain", lightLow.title, lightHigh.title))
                        .font(.footnote).foregroundStyle(.secondary)
                }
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
        let savingLow = (saving * 0.8).rounded(), savingHigh = (saving * 1.2).rounded()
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
                Text(savingLow == savingHigh ? T("result.swap.saving", saving.whole) : T("result.swap.savingRange", savingLow.whole, savingHigh.whole))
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
                Text(analysis.hiddenQuestion.isEmpty ? T("result.hidden.ask") : analysis.hiddenQuestion)
                    .font(theme.font(.subheadline, weight: .semibold))
                Text(T("result.hidden.extra")).font(.caption).foregroundStyle(.secondary)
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
                HStack(spacing: 10) {
                    ForEach(Self.portions, id: \.self) { value in
                        let selected = portion == value
                        Button {
                            portion = value
                            Haptics.tick()
                        } label: {
                            VStack(spacing: 2) {
                                Text(Self.portionLabel(value)).font(theme.heading(.title3))
                                Text(Self.portionCaption(value)).font(theme.font(.caption))
                            }
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .foregroundStyle(selected ? Color.white : theme.accent)
                            .background(selected ? theme.accent : theme.accent.opacity(0.12),
                                        in: RoundedRectangle(cornerRadius: theme.cornerRadius * 0.6, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Self.portionCaption(value))
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
    }

    static func portionLabel(_ value: Double) -> String {
        switch value {
        case 0.5: return "½"
        case 1.5: return "1½"
        default: return value.whole + "×"
        }
    }

    static func portionCaption(_ value: Double) -> String {
        switch value {
        case 0.5: return T("portion.less")
        case 1.5: return T("portion.more")
        default: return T("portion.normal")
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
                            if !item.basis.isEmpty {
                                Text(T("result.item.basis", item.basis)).font(.caption2).foregroundStyle(.secondary)
                            }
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

    /// Herkunft der Werte (A13) und der Hinweis der KI zur Unsicherheit.
    private var confidence: some View {
        VStack(spacing: 6) {
            Text(analysis.fromLabel ? T("result.source.label.d") : T("result.source.estimate.d"))
                .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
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
                HStack(spacing: 10) {
                    if onCorrect != nil {
                        Button { showCorrection = true } label: {
                            Label(T("result.correct"), systemImage: "pencil")
                        }
                        .buttonStyle(.secondary)
                    }
                    Button(T("result.retake"), action: onRetake).buttonStyle(.secondary)
                }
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
            confidence: analysis.fromLabel ? "label" : analysis.confidence,
            swapsUsed: applied.count,
            carbsSaved: analysis.carbsSaved(applying: applied, excluding: excluded, portion: portion),
            photo: isDescribed ? nil : ImagePrep.thumbnailJPEG(image),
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
