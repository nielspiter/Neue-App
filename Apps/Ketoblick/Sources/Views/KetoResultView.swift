import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Die Mahlzeit liegt im Maßstab in der Dose des Tages. Ragt sie hinaus, folgt der eine Schritt,
/// mit dem sie passt; Fragen zu Soße und Portion kommen erst nach dieser Entscheidung. Alle Einzelheiten stehen beim Weiterrollen.
struct KetoResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
    @State private var loaded = false
    /// Einträge von heute beim Öffnen. Nach dem Speichern läge die neue Mahlzeit sonst doppelt in der Dose.
    @State private var eatenBefore: [KetoMeal]?

    private static let portions: [Double] = [0.5, 1, 1.5]
    private static let extras: [Double] = [0, 5, 10, 20]

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    // MARK: Rechnung

    private var budget: Double { planStore.budget }
    private var today: [KetoMeal] { eatenBefore ?? meals.on(.now) }
    private var before: Double { today.totals.netCarbs }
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
    private var range: (low: Double, high: Double) { estimate(net: total.netCarbs, itemCount: eatenItems.count) }
    private var advice: KetoAdvice {
        KetoAdvice.best(for: analysis, applied: applied, excluded: excluded, portion: portion, extra: extraCarbs,
                        before: before, budget: budget)
    }
    private var dayLight: CarbLight { CarbLight.forDay(netCarbs: before + total.netCarbs, budget: budget) }
    /// Tagesstand nach dieser Mahlzeit als Spanne: bisherige Einträge (mit ihren Spannen) plus diese Schätzung.
    private var dayLow: Double { today.netRange.low + range.low }
    private var dayHigh: Double { today.netRange.high + range.high }
    private var fits: Bool { dayLight == .green }
    /// Auch am oberen Ende der Schätzung im Budget.
    private var fitsSurely: Bool { CarbLight.forDay(netCarbs: dayHigh, budget: budget) == .green }
    private var isChanged: Bool { !applied.isEmpty || !excluded.isEmpty || portion != 1 }
    private var remaining: Double { budget - before - total.netCarbs }

    private func estimate(net: Double, itemCount: Int) -> (low: Double, high: Double) {
        KetoAnalysis.range(netCarbs: net, confidence: analysis.confidence, itemCount: itemCount, fromLabel: analysis.fromLabel)
    }

    /// Nur Tausche, deren Bestandteil im Ergebnis vorkommt (sonst ließe sich nichts umrechnen).
    private var usableSwaps: [IndexedSwap] {
        analysis.swaps.indices
            .filter { analysis.itemIndex(for: analysis.swaps[$0]) != nil }
            .map { IndexedSwap(id: $0, swap: analysis.swaps[$0]) }
    }

    // MARK: Aufbau

    var body: some View {
        Group {
            if analysis.isFood { content } else { notFood }
        }
        .pageGround()
        .onAppear(perform: load)
        // Das getauschte Gericht bekommt seinen eigenen Namen, solange der Nutzer keinen eingegeben hat.
        .onChange(of: applied) { old, new in
            if name == dishName(old) { name = dishName(new) }
        }
        .sheet(isPresented: $showCorrection) { correction }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        name = analysis.mealName
        eatenBefore = meals.on(.now)
        if ScreenshotSupport.showsSwap, case .swap(let index) = advice { applied.insert(index) }
    }

    private func newNames(_ swaps: Set<Int>) -> String {
        swaps.sorted().filter { analysis.swaps.indices.contains($0) }.map { analysis.swaps[$0].newName }.joined(separator: ", ")
    }

    /// „Falafel-Bowl, mit Halloumi“. Besteht die Mahlzeit nur aus einem Teil, ersetzt der Tausch sie ganz: „Grünkohlsalat mit Ei“.
    private func dishName(_ swaps: Set<Int>) -> String {
        if analysis.items.count == 1, let index = swaps.min(), analysis.swaps.indices.contains(index) { return analysis.swaps[index].swapTo }
        return swaps.isEmpty ? analysis.mealName : T("result.swapped", analysis.mealName, newNames(swaps))
    }

    private var correction: some View {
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

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                box.padding(.top, isLarge ? 14 : 20)
                if isLarge { largeAnswer } else { answer }
                if !isPending { questions.padding(.top, 28) }
                details.padding(.top, 32)
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .bottomActions(isFixed: !isLarge) { actions }
    }

    @ViewBuilder
    private var answer: some View {
        underBox.padding(.top, isPending ? 6 : 14)
        if !fits {
            VStack(alignment: .leading, spacing: 4) {
                SectionTitle(fixTitle)
                fixNote
            }
            .padding(.top, 14)
        }
    }

    /// Größte Schrift: Der eine Schritt und sein Knopf stehen direkt unter der Dose, die Zeilen dazu danach.
    @ViewBuilder
    private var largeAnswer: some View {
        if !fits {
            SectionTitle(fixTitle)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.top, 12)
        }
        actions.padding(.top, 16)
        if !fits { fixNote.padding(.top, 20) }
        underBox.padding(.top, 20)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                PageTitle(title)
                if let subtitle { Text(subtitle).font(.body).foregroundStyle(Tone.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            Button(action: onDone) { RoundGlyph(systemImage: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
    }

    private var title: String {
        switch dayLight {
        case .green:
            if !fitsSurely { return T("result.yes.maybe") }
            return isChanged ? T("result.yes") : T("result.yes.first")
        case .yellow: return T("result.tight")
        case .red: return T("result.no")
        }
    }

    private var subtitle: String? {
        if fits, fitsSurely { return analysis.fromLabel ? T("result.netCarbs.label") : T("result.yes.sure") }
        if fits || dayLight == .yellow { return T("result.day.range", dayLow.whole, dayHigh.whole, budget.whole) }
        return nil
    }

    // MARK: Dose

    private var tiles: [BoxTile] {
        let photo: UIImage? = applied.isEmpty ? (isDescribed ? nil : image) : swapPhoto
        let new = BoxTile(id: "new", name: name, net: total.netCarbs, image: photo,
                          parts: eatenItems.map { FoodPart(name: $0.name, weight: $0.grams) }, captionHeight: 80)
        return today.tiles + [new]
    }

    /// Der Tausch ersetzt die ganze Mahlzeit.
    private var isWholeSwap: Bool { !applied.isEmpty && analysis.items.count == 1 }

    /// Foto des getauschten Gerichts: nur im mitgelieferten Beispiel. Sonst zeigt das Fach die Bestandteile.
    private var swapPhoto: UIImage? {
        guard isDemo, isWholeSwap, applied.count == 1, let index = applied.first, analysis.swaps.indices.contains(index),
              let photo = analysis.swaps[index].samplePhoto else { return nil }
        return MealPhotos.sample(photo)
    }

    private var isOver: Bool { before + total.netCarbs > budget + 0.5 }

    private var box: some View {
        LunchBox(tiles: tiles, budget: budget, style: BoxStyle(rim: 10, radius: 38, tileRadius: 16)) { tile, size in
            if tile.id == "new" { caption(size, onPhoto: tile.image != nil) }
        } free: { size in
            if size.width >= 60 { freeLabel }
        }
        // „Bewegung reduzieren“: überblenden statt schrumpfen.
        .id(reduceMotion ? total.netCarbs : 0)
        .transition(.opacity)
        .frame(height: isLarge ? 180 : 306)
        // Beschriftung auf dem Bild bleibt klein; dieselben Werte stehen bei großer Schrift darunter.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.bottom, 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .overlay(alignment: .topTrailing) {
            if showsPhotoButton { photoButton.padding(.top, 15).padding(.trailing, 13) }
        }
    }

    /// „Korrigieren“ gehört zum Foto. Nur solange der Tausch offen ist und das neue Fach breit genug ist; sonst steht es unten.
    private var showsPhotoButton: Bool {
        isPending && !isLarge && !saved && total.netCarbs / max(before + total.netCarbs, 1) >= 0.45
    }

    private var photoButton: some View {
        Button {
            if onCorrect != nil { showCorrection = true } else { onRetake() }
        } label: {
            Label(onCorrect != nil ? T("result.correct") : T("result.retake"), systemImage: onCorrect != nil ? "pencil" : "camera")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .frame(height: 32)
                .background(Color(hex: 0x0F060E, opacity: 0.66), in: Capsule())
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var spoken: String {
        [name, T("result.range.a11y", range.low.whole, range.high.whole), T("box.a11y", (before + total.netCarbs).whole, budget.whole)]
            .joined(separator: ", ")
    }

    private var freeLabel: some View {
        VStack(spacing: 1) {
            Text(T("unit.g.approx", max(remaining, 0).whole)).font(.title3.weight(.semibold))
            Text(T("box.free.word")).font(.subheadline).foregroundStyle(Tone.mute)
        }
        .foregroundStyle(Tone.text)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    private var rangeText: String { range.low == range.high ? range.low.whole : "\(range.low.whole)–\(range.high.whole)" }

    @ViewBuilder
    private func caption(_ size: CGSize, onPhoto: Bool) -> some View {
        if size.width >= 80, size.height >= 90 {
            let isWide = size.width >= 210
            TileCaption(padding: isWide ? 16 : 12, onPhoto: onPhoto) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(rangeText)
                        .font(.system(size: isWide ? 68 : 44))
                        .tracking(isWide ? -1.5 : -0.8)
                        .monospacedDigit()
                    Text("g").font(.title3.weight(.semibold))
                }
                .lineLimit(1)
                if isWide, applied.isEmpty {
                    Text(analysis.fromLabel ? T("result.on.label", name) : T("result.on.estimate", name)).font(.body).lineLimit(1)
                }
            }
            .minimumScaleFactor(0.4)
        }
    }

    /// „statt Spaghetti“ als Zeile unter dem Namen; das Foto im Beispiel ist als Beispielfoto benannt.
    private var swapLine: String? {
        guard let index = applied.min(), analysis.swaps.indices.contains(index) else { return nil }
        let line = applied.count == 1 ? T("result.insteadOf", analysis.swaps[index].oldName) : T("result.instead.many", applied.count)
        return swapPhoto == nil ? line : T("result.samplePhoto", line)
    }

    // MARK: Unter der Dose

    /// Nach einem Tausch, bei zu schmalem Fach oder großer Schrift: Name und Spanne als Zeile.
    private var needsLine: Bool { isLarge || !applied.isEmpty || total.netCarbs / max(budget, before + total.netCarbs, 1) < 0.28 }

    private var underBox: some View {
        VStack(alignment: .leading, spacing: 0) {
            if needsLine {
                ValueRow(name, detail: swapLine) { Text(T("unit.g", rangeText)).font(.body.monospacedDigit()) }
            }
            if fits {
                if needsLine || remaining / max(budget, 1) < 0.21 {
                    ValueRow(T("result.left.after")) { Text(T("unit.g.approx", max(remaining, 0).whole)).font(.body.monospacedDigit()) }
                }
            } else {
                let free = budget - before
                ValueRow(free >= 0 ? T("result.left.before") : T("result.over.before")) {
                    Text(today.containsEstimate ? T("unit.g.approx", abs(free).whole) : T("unit.g", abs(free).whole))
                        .font(.body.monospacedDigit())
                }
            }
        }
        .foregroundStyle(Tone.text)
    }

    // MARK: Der eine nächste Schritt (rechnet das Gerät)

    /// Was der Schritt ändern würde.
    private struct Fix {
        var applied: Set<Int>
        var excluded: Set<Int>
        var portion: Double
    }

    /// Es passt nicht, und ein Schritt steht zur Wahl.
    private var isPending: Bool { !fits && fix != nil }

    private var fix: Fix? {
        switch advice {
        case .swap(let index): return Fix(applied: applied.union([index]), excluded: excluded, portion: portion)
        case .leaveOut(let index): return Fix(applied: applied, excluded: excluded.union([index]), portion: portion)
        case .halfPortion: return Fix(applied: applied, excluded: excluded, portion: 0.5)
        case .fits, .over: return nil
        }
    }

    /// Nur behaupten „passt es“, wenn es auch am oberen Ende der Schätzung passt, sonst „wahrscheinlich“.
    private func isSure(_ fix: Fix) -> Bool {
        let net = analysis.adjustedTotal(applying: fix.applied, excluding: fix.excluded, portion: fix.portion).netCarbs + extraCarbs
        let count = analysis.adjustedItems(applying: fix.applied, excluding: fix.excluded, portion: fix.portion).count
        let high = today.netRange.high + estimate(net: net, itemCount: count).high
        return CarbLight.forDay(netCarbs: high, budget: budget) == .green
    }

    private var fixTitle: String {
        guard let fix else { return T("step.over") }
        let sure = isSure(fix)
        switch advice {
        case .swap(let index):
            let swap = analysis.swaps[index]
            return T(sure ? "step.swap" : "step.swap.maybe", swap.newName, swap.oldName)
        case .leaveOut(let index): return T(sure ? "step.leaveOut" : "step.leaveOut.maybe", displayItems[index].name)
        default: return T(sure ? "step.half" : "step.half.maybe")
        }
    }

    private var fixDetail: String {
        guard let fix else { return T("step.over.d") }
        let after = analysis.adjustedTotal(applying: fix.applied, excluding: fix.excluded, portion: fix.portion).netCarbs + extraCarbs
        let less = T("step.less", max(total.netCarbs - after, 0).whole)
        if case .swap(let index) = advice, !analysis.swaps[index].reason.isEmpty { return less + " " + analysis.swaps[index].reason }
        return less
    }

    private var fixNote: some View {
        Text(fixDetail).font(.body).foregroundStyle(Tone.mute).fixedSize(horizontal: false, vertical: true)
    }

    private var fixButton: String {
        switch advice {
        case .swap: return T("step.swap.do")
        case .leaveOut: return T("step.leaveOut.do")
        default: return T("step.half.do")
        }
    }

    private func change(_ action: @escaping () -> Void) {
        let couldNot = !fits
        withAnimation(.easeInOut(duration: reduceMotion ? 0.25 : 0.45)) { action() }
        if couldNot, fits { Haptics.success() } else { Haptics.tick() }
    }

    // MARK: Knöpfe

    @ViewBuilder
    private var actions: some View {
        VStack(spacing: 10) {
            if saved {
                Button {} label: { Label(T("result.saved"), systemImage: "checkmark") }
                    .buttonStyle(MainButtonStyle())
                    .disabled(true)
            } else if let fix, !fits {
                Button(fixButton) {
                    change {
                        applied = fix.applied
                        excluded = fix.excluded
                        portion = fix.portion
                    }
                }
                .buttonStyle(MainButtonStyle())
                if showsPhotoButton {
                    Button(T("result.asIs"), action: save).buttonStyle(SoftButtonStyle())
                } else {
                    pair {
                        if onCorrect != nil { correctButton } else { retakeButton }
                        Button(T("result.asIs"), action: save).buttonStyle(SoftButtonStyle())
                    }
                }
            } else {
                Button(fits ? T("result.save") : T("result.asIs"), action: save).buttonStyle(MainButtonStyle())
                if !applied.isEmpty {
                    Button(T("result.undo")) { change { applied = [] } }.buttonStyle(TextButtonStyle())
                } else {
                    pair {
                        if onCorrect != nil { correctButton }
                        retakeButton
                    }
                }
            }
        }
    }

    /// Zwei gleich breite Knöpfe, bei großer Schrift untereinander.
    @ViewBuilder
    private func pair<Buttons: View>(@ViewBuilder _ buttons: () -> Buttons) -> some View {
        if isLarge { VStack(spacing: 10) { buttons() } } else { HStack(spacing: 10) { buttons() } }
    }

    private var correctButton: some View {
        Button(T("result.correct")) { showCorrection = true }.buttonStyle(SoftButtonStyle())
    }

    private var retakeButton: some View {
        Button(T("result.retake"), action: onRetake).buttonStyle(SoftButtonStyle())
    }

    // MARK: Fragen: Soße und Portion

    private var questions: some View {
        VStack(alignment: .leading, spacing: 24) {
            if !analysis.fromLabel {
                question(isWholeSwap || analysis.hiddenQuestion.isEmpty ? T("result.hidden.ask") : analysis.hiddenQuestion) {
                    ChoiceBar(options: Self.extras, selection: Binding(get: { extraCarbs }, set: { new in change { extraCarbs = new } })) { value in
                        value == 0 ? T("result.hidden.none") : T("result.swap.plus", value.whole)
                    }
                }
            }
            question(T("result.portion")) {
                ChoiceBar(options: Self.portions, selection: Binding(get: { portion }, set: { new in change { portion = new } })) { value in
                    value == 0.5 ? T("portion.half") : value == 1.5 ? T("portion.oneHalf") : T("portion.normal")
                }
            }
        }
        .disabled(saved)
    }

    private func question<Choice: View>(_ text: String, @ViewBuilder choice: () -> Choice) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text).font(.body).foregroundStyle(Tone.text).fixedSize(horizontal: false, vertical: true)
            choice()
        }
    }

    // MARK: Einzelheiten

    private var details: some View {
        VStack(alignment: .leading, spacing: 28) {
            if showsSwapList { swapList }
            if !analysis.hiddenCarbs.isEmpty, !isWholeSwap { hiddenList }
            if !displayItems.isEmpty { itemList }
            // Solange der Tausch offen ist, stehen Soße und Portion hier; danach direkt unter der Dose.
            if isPending { questions }
            nutrients
            nameField
            origin
            if !applied.isEmpty || fix != nil { moreButtons }
            MedicalDisclaimer(text: T("disclaimer"))
        }
        .disabled(saved)
    }

    /// Der einzige Tausch steht schon oben und unten als Knopf: dann keine zweite Liste.
    private var showsSwapList: Bool {
        guard usableSwaps.count == 1 else { return !usableSwaps.isEmpty }
        if case .swap = advice { return false }
        return !(fits && !applied.isEmpty)
    }

    private var swapList: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("result.swaps"))
            Text(T("result.swaps.hint")).font(.footnote).foregroundStyle(Tone.mute).padding(.bottom, 4)
            ForEach(usableSwaps) { entry in
                if entry.id != usableSwaps.first?.id { Hairline() }
                swapRow(entry)
            }
        }
    }

    private func swapRow(_ entry: IndexedSwap) -> some View {
        let isOn = applied.contains(entry.id)
        let original = analysis.itemIndex(for: entry.swap).map { analysis.items[$0].netCarbs * portion } ?? 0
        let saving = max(original - entry.swap.newNetCarbs * portion, 0)
        return Button {
            change { if isOn { applied.remove(entry.id) } else { applied.insert(entry.id) } }
        } label: {
            HStack(spacing: 12) {
                CheckMark(isOn: isOn)
                ValueRow(T("result.instead", entry.swap.swapTo, entry.swap.item), detail: entry.swap.reason.isEmpty ? nil : entry.swap.reason) {
                    Text(T("result.swap.saving", saving.whole)).font(.subheadline.monospacedDigit()).foregroundStyle(Tone.text)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOn ? T("result.swap.on") : T("result.swap.off"))
    }

    private var hiddenList: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionTitle(T("result.hidden"))
            ForEach(analysis.hiddenCarbs, id: \.self) { hint in
                Text(hint).font(.body).foregroundStyle(Tone.text).fixedSize(horizontal: false, vertical: true)
            }
            Text(T("result.hidden.extra")).font(.footnote).foregroundStyle(Tone.mute)
        }
    }

    private var itemList: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("result.items"))
            Text(T("result.items.hint")).font(.footnote).foregroundStyle(Tone.mute).padding(.bottom, 4)
            ForEach(Array(displayItems.enumerated()), id: \.offset) { index, item in
                if index > 0 { Hairline() }
                itemRow(index, item)
            }
        }
    }

    private func itemRow(_ index: Int, _ item: KetoItem) -> some View {
        let isOut = excluded.contains(index)
        return Button {
            change { if isOut { excluded.remove(index) } else { excluded.insert(index) } }
        } label: {
            HStack(spacing: 12) {
                CheckMark(isOn: !isOut)
                ValueRow(item.name, detail: itemDetail(item)) {
                    Text(analysis.fromLabel ? T("unit.g", item.netCarbs.whole) : T("unit.g.approx", item.netCarbs.whole))
                        .font(.body.monospacedDigit())
                        .foregroundStyle(Tone.text)
                }
            }
            .opacity(isOut ? 0.5 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOut ? T("result.item.out") : T("result.item.in"))
    }

    private func itemDetail(_ item: KetoItem) -> String {
        var lines = [T("result.item.detail", item.grams.whole, item.fiber.whole)]
        if item.mainCarbSource { lines.insert(T("result.mainSource"), at: 0) }
        if !item.basis.isEmpty { lines.append(T("result.item.basis", item.basis)) }
        return lines.joined(separator: "\n")
    }

    private var nutrients: some View {
        VStack(spacing: 0) {
            value(T("macro.protein"), T("unit.g", total.protein.whole))
            Hairline()
            value(T("macro.fat"), T("unit.g", total.fat.whole))
            Hairline()
            value(T("macro.fiber"), T("unit.g", total.fiber.whole))
            // Bei Hinweis auf eine Essstörung keine Kalorien.
            if planStore.plan?.showsCalories ?? true {
                Hairline()
                value(T("macro.kcal"), total.kcal.whole)
            }
            Hairline()
            value(T("result.day"), T("result.day.range", dayLow.whole, dayHigh.whole, budget.whole))
        }
    }

    private func value(_ title: String, _ text: String) -> some View {
        ValueRow(title) { Text(text).font(.body.monospacedDigit()).foregroundStyle(Tone.text).multilineTextAlignment(.trailing) }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("result.name")).font(.body).foregroundStyle(Tone.text)
            TextField(T("result.name"), text: $name, axis: .vertical)
                .font(.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Tone.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    /// Herkunft und Sicherheit der Werte und der Hinweis der KI zur Unsicherheit.
    private var origin: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(confidenceText).font(.body.weight(.semibold)).foregroundStyle(Tone.text)
            Text(originText)
            if !analysis.note.isEmpty { Text(analysis.note) }
            if isDemo { DemoPill() }
        }
        .font(.footnote)
        .foregroundStyle(Tone.mute)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var confidenceText: String {
        if analysis.fromLabel { return T("result.source.label") }
        switch analysis.confidence {
        case "high": return T("result.conf.high")
        case "low": return T("result.conf.low")
        default: return T("result.conf.medium")
        }
    }

    private var originText: String {
        if isDescribed, !analysis.fromLabel { return T("result.source.described.d") }
        guard analysis.fromLabel else { return T("result.source.estimate.d") }
        return analysis.labelKind == "total" ? T("result.source.label.us") : T("result.source.label.eu")
    }

    /// Korrigieren und neues Foto bleiben auch nach einem Tausch erreichbar.
    private var moreButtons: some View {
        pair {
            if onCorrect != nil { correctButton }
            retakeButton
        }
    }

    // MARK: Nichts erkannt

    private var notFood: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Spacer()
                    Button(action: onDone) { RoundGlyph(systemImage: "xmark") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("common.close"))
                }
                if !isDescribed {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: isLarge ? 160 : 280)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .accessibilityHidden(true)
                }
                PageTitle(T("result.notFood.title"))
                Text(analysis.note.isEmpty ? T("result.notFood.body") : analysis.note).foregroundStyle(Tone.text)
                Text(T("result.notFood.free")).foregroundStyle(Tone.mute)
                if isLarge { notFoodActions }
            }
            .font(.body)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Metric.margin)
            .padding(.vertical, 8)
        }
        .bottomActions(isFixed: !isLarge) { notFoodActions }
    }

    private var notFoodActions: some View {
        VStack(spacing: 10) {
            Button(T("result.retake"), action: onRetake).buttonStyle(MainButtonStyle())
            Button(T("common.close"), action: onDone).buttonStyle(SoftButtonStyle())
        }
    }

    // MARK: Speichern

    private func save() {
        guard !saved else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let meal = KetoMeal(
            name: trimmed.isEmpty ? analysis.mealName : trimmed,
            macros: total,
            confidence: analysis.fromLabel ? "label" : analysis.confidence,
            swapsUsed: applied.count,
            carbsSaved: analysis.carbsSaved(applying: applied, excluding: excluded, portion: portion),
            photo: swapPhoto.flatMap { ImagePrep.thumbnailJPEG($0) } ?? (isDescribed ? nil : ImagePrep.thumbnailJPEG(image)),
            photoIsOutdated: !applied.isEmpty && swapPhoto == nil,
            photoShowsSwap: swapPhoto != nil,
            items: eatenItems
        )
        let isGood = fits
        context.insert(meal)
        try? context.save()
        Haptics.success()
        withAnimation { saved = true }
        if isGood { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, budget: budget)
        Task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            onDone()
        }
    }
}

/// Haken in der Akzentfarbe oder leerer Ring.
struct CheckMark: View {
    let isOn: Bool

    var body: some View {
        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
            .font(.title3)
            .foregroundStyle(isOn ? Tone.ink : Tone.ring)
            .accessibilityHidden(true)
    }
}

struct IndexedSwap: Identifiable {
    let id: Int
    let swap: KetoSwap
}
