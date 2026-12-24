import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Kochmodus (Safranfaden, Runde 2, hell): Kopf mit Schließen, kleinem Gericht (34 pt), Rezeptname und Zutaten-Knopf;
/// feine Segmente; „Schritt 3 von 5“ und „Bildschirm bleibt an“ als normale Zeile (keine große Zahl). Schritttext groß,
/// Zutaten des Schritts zwischen zwei Linien mit Safran-Punkt, Timer als Kapsel mit Rand (mehrere zugleich, siehe `CookTimers`). Unten auf dem hellen Grund:
/// „Danach: …“, runder Zurück-Knopf (64 pt) und die schwarze Kapsel „Weiter →“. Wischen geht weiterhin.
/// Der aktuelle Schritt wird je Rezept gemerkt (UserDefaults) und beim nächsten Öffnen fortgesetzt.
struct CookModeView: View {
    let recipe: SavedRecipe
    let servings: Int
    let units: UnitSystem
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var step: Int
    /// Beim Öffnen fortgesetzt bei diesem Schritt (Hinweis mit „Von vorn“), bis weitergeblättert wird.
    @State private var resumedAt: Int?
    @State private var showIngredients = false
    @State private var timers = CookTimers.shared

    /// `startStep`: gleich bei diesem Schritt öffnen (ab 0), sonst beim gemerkten.
    init(recipe: SavedRecipe, servings: Int, units: UnitSystem = Prefs.units, startStep: Int? = nil) {
        self.recipe = recipe
        self.servings = servings
        self.units = units
        let count = Self.stepList(recipe).count
        let saved = CookProgress.load(recipe.id, stepCount: count)
        _step = State(initialValue: startStep.map { min(max(0, $0), count - 1) } ?? saved)
        _resumedAt = State(initialValue: startStep == nil && saved > 0 ? saved : nil)
    }

    private static func stepList(_ recipe: SavedRecipe) -> [String] {
        let list = recipe.steps.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        return list.isEmpty ? [T("cook.noSteps")] : list
    }

    private var steps: [String] { Self.stepList(recipe) }

    private var lines: [IngredientLine] {
        let factor = Double(servings) / Double(max(1, recipe.servings))
        return recipe.parsedIngredients.map { IngredientFormat.display($0, factor: factor, units: units) }
    }

    /// Zutaten, die in einem Schritt vorkommen.
    private func ingredients(inStep index: Int) -> [IngredientLine] {
        guard index >= 0, index < steps.count else { return [] }
        return StepIngredients.find(lines, in: steps[index])
    }

    private var isLast: Bool { step >= steps.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            progressSegments
            stepLine
            if !timers.items.isEmpty { timerList }
            if showIngredients { ingredientPanel }
            if let resumedAt, resumedAt == step { resumeNote(resumedAt) }
            TabView(selection: $step) {
                ForEach(0..<steps.count, id: \.self) { index in
                    ScrollView {
                        stepPage(index)
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                            .padding(.bottom, 16)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: step)
            bottomBar
        }
        .screenBg()
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: step) { _, newValue in
            CookProgress.save(recipe.id, step: newValue)
            if resumedAt != nil && resumedAt != newValue { resumedAt = nil }
        }
    }

    // MARK: Kopf

    /// Schließen rund, kleines Gericht und Rezeptname; rechts Zutaten ein/aus.
    private var topBar: some View {
        HStack(alignment: .center, spacing: 10) {
            RoundIconButton(symbol: "xmark", label: T("cook.exit")) {
                dismiss()
            }
            .accessibilityValue(recipe.title)
            if !typeSize.isAccessibilitySize {
                DishThumb(style: recipe.dishStyle, photo: recipe.imageData, size: 34, radius: 17)
            }
            Text(recipe.title)
                .font(Typo.rowTitle())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 6)
            RoundIconButton(symbol: showIngredients ? "list.bullet.rectangle.fill" : "list.bullet.rectangle",
                            label: T("detail.ingredients")) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { showIngredients.toggle() }
            }
            .accessibilityAddTraits(showIngredients ? .isSelected : [])
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// „Schritt 3 von 5“ links, „Bildschirm bleibt an“ rechts (normale Zeile, keine große Zahl).
    private var stepLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(T("cook.step", step + 1, steps.count))
                .font(Typo.note().weight(.semibold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 6)
            HStack(spacing: 4) {
                Image(systemName: "sun.max")
                    .font(.system(size: 12, weight: .regular))
                Text(T("cook.screenOn"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .font(Typo.small())
            .foregroundStyle(Palette.sub)
            .accessibilityElement(children: .combine)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Feine Segmente: erledigt schwarz, aktuell Safran, offen hellgrau.
    private var progressSegments: some View {
        HStack(spacing: 4) {
            ForEach(0..<steps.count, id: \.self) { index in
                Capsule()
                    .fill(index < step ? Palette.ink : (index == step ? Palette.accent : Palette.line2))
                    .frame(height: 4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
        .accessibilityHidden(true)
    }

    /// „Bei Schritt 3 weitergemacht · Von vorn“ (nur direkt nach dem Öffnen).
    private func resumeNote(_ index: Int) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Text(T("cook.resumed", index + 1))
                .font(Typo.note())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 6)
            Button {
                Haptics.tick()
                resumedAt = nil
                step = 0
            } label: {
                Text(T("cook.restart"))
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .softFill(Palette.soft, radius: 16)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    // MARK: Timer

    private func startTimer(_ time: StepTime) {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.2)) {
            timers.start(time, recipe: recipe, servings: servings)
        }
    }

    /// Alle laufenden Timer in einer Karte. Sind es mehr als zwei, rollt die Liste, damit der Schritt sichtbar bleibt.
    private var timerList: some View {
        let rows = VStack(spacing: 0) {
            ForEach(timers.items) { item in
                if item.id != timers.items.first?.id { Hairline().padding(.vertical, 8) }
                timerRow(item)
            }
        }
        return VStack(alignment: .leading, spacing: 8) {
            if timers.items.count > 2 {
                ScrollView { rows }
                    .frame(height: 132)
            } else {
                rows
            }
            if timers.silent {
                Text(T("cook.timer.silent"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .panel(padding: 12)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    /// Ein Timer: Safran-Ring mit Restzeit, Anhalten/Weiter, +1 Min, Beenden. Gehört er zu einem anderen Rezept, steht dessen Name dabei.
    private func timerRow(_ item: CookTimers.Item) -> some View {
        let left = item.remaining(at: timers.now)
        let finished = item.isFinished(at: timers.now)
        let progress = Double(left) / Double(max(1, item.total))
        let label = item.recipeID == recipe.id ? item.label : item.recipeTitle
        return HStack(alignment: .center, spacing: 8) {
            ZStack {
                Circle().stroke(Palette.line, lineWidth: 4)
                Circle()
                    .trim(from: 0, to: finished ? 1 : progress)
                    .stroke(Palette.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: finished ? "bell.fill" : "timer")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Palette.ink)
            }
            .frame(width: 38, height: 38)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(finished ? T("cook.timer.done") : StepTimes.clock(left))
                    .font(.system(.title3, design: .default, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Palette.ink)
                Text(label)
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(finished ? T("cook.timer.done") + ", " + label : T("cook.timer.left", label, StepTimes.clock(left)))
            Spacer(minLength: 4)
            if !finished {
                timerButton(symbol: item.end == nil ? "play.fill" : "pause.fill",
                            label: item.end == nil ? T("cook.timer.resume") : T("cook.timer.pause")) {
                    Haptics.tick()
                    timers.toggle(item.id)
                }
            }
            timerButton(symbol: "goforward.60", label: T("cook.timer.plus")) {
                Haptics.tick()
                timers.addMinute(item.id)
            }
            timerButton(symbol: finished ? "checkmark" : "xmark", label: T("cook.timer.stop")) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { timers.stop(item.id) }
            }
        }
    }

    private func timerButton(symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Palette.soft))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: Schritt

    /// Schritttext groß, Zutaten des Schritts zwischen zwei Linien (Safran-Punkt, Menge halbfett), Timer-Kapseln.
    private func stepPage(_ index: Int) -> some View {
        let used = ingredients(inStep: index)
        let times = StepTimes.find(in: steps[index])
        let otherAmounts = servings != recipe.servings && StepAmounts.contains(steps[index])
        return VStack(alignment: .leading, spacing: 22) {
            Text(steps[index])
                .font(Typo.stepText())
                .foregroundStyle(Palette.ink)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            if otherAmounts {
                Text(TN("cook.textAmounts", recipe.servings))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !used.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    Hairline()
                    ForEach(Array(used.enumerated()), id: \.offset) { position, line in
                        if position > 0 { Hairline().padding(.leading, 20) }
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Circle()
                                .fill(Palette.accent)
                                .frame(width: 8, height: 8)
                                .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + 5 }
                            if !IngredientFormat.amount(line).isEmpty {
                                Text(IngredientFormat.amount(line))
                                    .font(.system(.title3, design: .default, weight: .semibold).monospacedDigit())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                            }
                            Text(IngredientFormat.name(line))
                                .font(.system(.title3, design: .default, weight: .regular))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .foregroundStyle(Palette.ink)
                        .padding(.vertical, 14)
                        .accessibilityElement(children: .combine)
                    }
                    Hairline()
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(T("cook.forStep"))
            }
            if !times.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(times.enumerated()), id: \.offset) { _, time in
                        timerStart(time)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Kapsel mit Rand „Timer 18 Min starten“ (ungefähre Garzeit aus dem Text).
    private func timerStart(_ time: StepTime) -> some View {
        Button {
            startTimer(time)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "clock")
                    .font(.system(size: 16, weight: .regular))
                Text(T("cook.timer.start", time.text))
                    .font(Typo.bodyBold())
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 6)
            .frame(minHeight: 48)
            .overlay(Capsule().strokeBorder(Palette.ink, lineWidth: 1.2))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("cook.timer.approx"))
    }

    private var ingredientPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Kicker(TN("detail.ingredients.for", servings))
                    .padding(.bottom, 6)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Hairline()
                    AmountColumn(amount: IngredientFormat.amount(line)) {
                        Text(IngredientFormat.name(line))
                            .font(Typo.body())
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(Palette.ink)
                    .padding(.vertical, 8)
                }
            }
        }
        .frame(maxHeight: 240)
        .panel(padding: 16)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    /// Unten auf dem hellen Grund: „Danach: …“, runder Zurück-Knopf (64 pt, Rand) und die schwarze Kapsel „Weiter →“ (64 pt).
    /// Letzter Schritt: „Fertig gekocht“ (vergisst den gemerkten Stand).
    private var bottomBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !isLast, step + 1 < steps.count {
                Text(T("cook.after") + ": " + steps[step + 1])
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, 4)
                    .accessibilityHidden(true)
            }
            HStack(spacing: 12) {
                Button {
                    Haptics.tick()
                    if step > 0 { step -= 1 }
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(step == 0 ? Palette.disabledInk : Palette.ink)
                        .frame(width: 64, height: 64)
                        .background(Circle().fill(Palette.card))
                        .overlay(Circle().strokeBorder(Palette.line2, lineWidth: Look.line))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .disabled(step == 0)
                .accessibilityLabel(T("cook.back"))
                Button {
                    Haptics.tap()
                    if isLast {
                        recipe.lastCookedAt = .now
                        CookProgress.clear(recipe.id)
                        try? context.save()
                        // Abgelaufene Timer dieses Rezepts aufräumen, laufende bleiben (der Kuchen ist noch im Ofen).
                        timers.items.filter { $0.recipeID == recipe.id && $0.isFinished(at: Date()) }.forEach { timers.stop($0.id) }
                        dismiss()
                    } else {
                        step += 1
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text(isLast ? T("cook.done") : T("cook.next"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Image(systemName: isLast ? "checkmark" : "arrow.right")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .font(.system(.title3, design: .default, weight: .semibold))
                }
                .buttonStyle(FilledButtonStyle(height: 64))
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityLabel(isLast ? T("cook.done") : T("cook.next"))
                .accessibilityHint(!isLast && step + 1 < steps.count ? T("cook.after") + ": " + steps[step + 1] : "")
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(Palette.bg.ignoresSafeArea(edges: .bottom))
    }
}

/// Gemerkter Kochschritt je Rezept (nur lokal, UserDefaults). Schritt 0 und „Fertig gekocht“ löschen den Eintrag.
enum CookProgress {
    static let key = "cook.progress"

    static func load(_ id: UUID, stepCount: Int, defaults: UserDefaults = .standard) -> Int {
        let all = defaults.dictionary(forKey: key) as? [String: Int] ?? [:]
        guard let saved = all[id.uuidString], stepCount > 0 else { return 0 }
        return min(max(0, saved), stepCount - 1)
    }

    static func save(_ id: UUID, step: Int, defaults: UserDefaults = .standard) {
        var all = defaults.dictionary(forKey: key) as? [String: Int] ?? [:]
        if step > 0 { all[id.uuidString] = step } else { all.removeValue(forKey: id.uuidString) }
        defaults.set(all, forKey: key)
    }

    static func clear(_ id: UUID, defaults: UserDefaults = .standard) {
        save(id, step: 0, defaults: defaults)
    }
}
