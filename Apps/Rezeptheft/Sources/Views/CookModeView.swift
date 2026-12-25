import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Kochansicht, aus zwei Metern lesbar: Der Schritt so groß, wie sein Text es zulässt, große Mengen, große Uhr und ein
/// Knopf für den Ellbogen. Oben füllt sich das Glas mit jeder Zutat, die schon im Topf ist; am Ende steht es voll da.
/// Mehrere Timer zugleich, siehe `CookTimers`. Wischen geht weiterhin.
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
    /// Fertig gekocht: die Abschluss-Seite.
    @State private var finished: Bool
    /// Vergrößerung durch die eingestellte Schriftgröße (100 = normal).
    @ScaledMetric(relativeTo: .title) private var unit: CGFloat = 100

    /// `startStep`: gleich bei diesem Schritt öffnen (ab 0), sonst beim gemerkten.
    init(recipe: SavedRecipe, servings: Int, units: UnitSystem = Prefs.units, startStep: Int? = nil, finished: Bool = false) {
        self.recipe = recipe
        self.servings = servings
        self.units = units
        _finished = State(initialValue: finished)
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
        Group {
            if finished { finishPage } else { cookPage }
        }
        .screenBg()
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: step) { _, newValue in
            CookProgress.save(recipe.id, step: newValue)
            if resumedAt != nil && resumedAt != newValue { resumedAt = nil }
        }
    }

    private var cookPage: some View {
        VStack(spacing: 0) {
            topBar
            if !timers.items.isEmpty { timerList }
            if showIngredients { ingredientPanel }
            if let resumedAt, resumedAt == step { resumeNote(resumedAt) }
            TabView(selection: $step) {
                ForEach(0..<steps.count, id: \.self) { index in
                    ScrollView {
                        stepPage(index)
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 32)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: step)
            bottomBar
        }
    }

    // MARK: Kopf

    /// Schließen, „3 / 5“, das Glas mit allem, was bis hierher im Topf ist, und die Zutatenliste.
    private var topBar: some View {
        let layers = recipe.jarLayers
        return HStack(alignment: .center, spacing: 8) {
            RoundIconButton(symbol: "xmark", label: T("cook.exit")) {
                dismiss()
            }
            .accessibilityValue(recipe.title)
            Spacer(minLength: 0)
            Text(verbatim: "\(step + 1) / \(steps.count)")
                .font(.system(.title, design: .default, weight: .bold).width(.condensed).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityLabel(T("cook.step", step + 1, steps.count))
                .accessibilityAddTraits(.isHeader)
            JarView(layers: layers, seed: recipe.jarSeed, width: 46, look: .open, level: JarLayers.filled(layers, through: step))
                .animation(.easeInOut(duration: 0.7), value: step)
            Spacer(minLength: 0)
            RoundIconButton(symbol: showIngredients ? "chevron.up" : "list.bullet", label: T("detail.ingredients")) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { showIngredients.toggle() }
            }
            .accessibilityAddTraits(showIngredients ? .isSelected : [])
        }
        .padding(.horizontal, 12)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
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
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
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
                    .frame(height: 176)
            } else {
                rows
            }
            if timers.silent {
                Text(T("cook.timer.silent"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.onTint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.leading, 20)
        .padding(.trailing, 12)
        .padding(.vertical, 8)
        .background(Palette.tint)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    /// Ein Timer: Restzeit so groß, dass man sie vom Tisch aus liest, Anhalten/Weiter, +1 Min, Beenden. Gehört er zu einem anderen Rezept, steht dessen Name dabei.
    private func timerRow(_ item: CookTimers.Item) -> some View {
        let left = item.remaining(at: timers.now)
        let finished = item.isFinished(at: timers.now)
        let label = item.recipeID == recipe.id ? item.label : item.recipeTitle
        return HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(finished ? T("cook.timer.done") : StepTimes.clock(left))
                    .font(.system(size: finished ? 30 : 46, weight: .bold).width(.condensed).monospacedDigit())
                    .foregroundStyle(Palette.onTint)
                Text(label)
                    .font(Typo.small())
                    .foregroundStyle(Palette.onTint)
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
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(Palette.onTint)
                .frame(width: 48, height: 56)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: Schritt

    /// Schriftgröße nach Länge des Schritts: kurze Schritte füllen die Seite, lange bleiben ohne Rollen lesbar.
    static func stepSize(_ text: String) -> CGFloat {
        switch text.count {
        case ...45: return 54
        case ...85: return 46
        case ...140: return 39
        case ...220: return 33
        default: return 28
        }
    }

    /// Schritttext sehr groß, darunter die Zutaten dieses Schritts mit Farbe und Menge, dann die Uhr.
    private func stepPage(_ index: Int) -> some View {
        let used = ingredients(inStep: index)
        let times = StepTimes.find(in: steps[index])
        let otherAmounts = servings != recipe.servings && StepAmounts.contains(steps[index])
        // Bei sehr großer Systemschrift wächst der Text mit, aber nicht über das hinaus, was ein Wort noch in die Zeile bringt.
        let size = min(Self.stepSize(steps[index]) * unit / 100, 64)
        return VStack(alignment: .leading, spacing: 26) {
            Text(steps[index])
                .font(.system(size: size, weight: .semibold).width(.condensed))
                .foregroundStyle(Palette.ink)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            if !used.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(used.enumerated()), id: \.offset) { _, line in
                        Hairline(color: Palette.line2)
                        useRow(line)
                    }
                    Hairline(color: Palette.line2)
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(T("cook.forStep"))
            }
            if otherAmounts {
                Text(TN("cook.textAmounts", recipe.servings))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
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

    /// Zutat dieses Schritts: Farbe der Schicht, Menge groß, Name.
    private func useRow(_ line: IngredientLine) -> some View {
        let amount = IngredientFormat.amount(line)
        return HStack(alignment: .center, spacing: 14) {
            LayerChip(line.name)
            Adaptive(spacing: 10, alignment: .firstTextBaseline) {
                if !amount.isEmpty {
                    Text(amount)
                        .font(.system(.title, design: .default, weight: .bold).width(.condensed).monospacedDigit())
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                Text(IngredientFormat.name(line))
                    .font(.system(.title2, design: .default, weight: .regular).width(.condensed))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.ink)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }

    /// „Timer 18 Min starten“ über die ganze Breite, mit Rand.
    private func timerStart(_ time: StepTime) -> some View {
        Button {
            startTimer(time)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "timer")
                    .font(.system(.title3, design: .default, weight: .medium))
                Text(T("cook.timer.start", time.text))
                    .font(.system(.title3, design: .default, weight: .semibold))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 64)
            .overlay(RoundedRectangle(cornerRadius: Look.radius, style: .continuous).strokeBorder(Palette.ink, lineWidth: Look.border))
            .contentShape(Rectangle())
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
                    HStack(alignment: .center, spacing: 12) {
                        AmountColumn(amount: IngredientFormat.amount(line)) {
                            Text(IngredientFormat.name(line))
                                .font(Typo.body())
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        LayerChip(line.name)
                    }
                    .foregroundStyle(Palette.ink)
                    .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .frame(maxHeight: 300)
        .background(Palette.card)
        .overlay(alignment: .bottom) { Hairline(color: Palette.line2) }
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    /// Unten: Zurück und der große Knopf „Weiter“ (80 pt). Letzter Schritt: „Fertig gekocht“.
    private var bottomBar: some View {
        HStack(spacing: 10) {
            Button {
                Haptics.tick()
                if step > 0 { step -= 1 }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(step == 0 ? Palette.disabledInk : Palette.ink)
                    .frame(width: 68, height: 80)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .opacity(step == 0 ? 0.35 : 1)
            .disabled(step == 0)
            .accessibilityLabel(T("cook.back"))
            Button {
                Haptics.tap()
                if isLast { finish() } else { step += 1 }
            } label: {
                Text(isLast ? T("cook.done") : T("cook.next"))
                    .font(.system(.title, design: .default, weight: .bold).width(.condensed))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .buttonStyle(FilledButtonStyle(height: 80))
            .accessibilityHint(!isLast && step + 1 < steps.count ? T("cook.after") + ": " + steps[step + 1] : "")
        }
        .padding(.leading, 8)
        .padding(.trailing, 20)
        .padding(.vertical, 8)
        .softFooter()
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Letzter Schritt erledigt: merken, wann gekocht wurde, und die Abschluss-Seite zeigen.
    private func finish() {
        recipe.lastCookedAt = CoreClock.now
        CookProgress.clear(recipe.id)
        try? context.save()
        // Abgelaufene Timer dieses Rezepts aufräumen, laufende bleiben (der Kuchen ist noch im Ofen).
        timers.items.filter { $0.recipeID == recipe.id && $0.isFinished(at: Date()) }.forEach { timers.stop($0.id) }
        Haptics.success()
        withAnimation(.easeInOut(duration: 0.35)) { finished = true }
    }

    // MARK: Fertig

    /// Das Glas ist voll: „Guten Appetit!“, dazu eine Zeile für das nächste Mal.
    private var finishPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Group {
                    if let data = recipe.imageData, let image = UIImage(data: data) {
                        PhotoStage(image: image, height: 280)
                    } else {
                        JarView(layers: recipe.jarLayers, seed: recipe.jarSeed, width: typeSize.isAccessibilitySize ? 150 : 220)
                    }
                }
                .frame(maxWidth: .infinity)
                ShelfBoard(bleed: 20)
                Text(T("cook.finished.title"))
                    .font(.system(size: min(46 * unit / 100, 60), weight: .bold).width(.condensed))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 24)
                Text(T("cook.finished.text", recipe.title))
                    .font(.system(.title3, design: .default, weight: .regular))
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                noteField
                    .padding(.top, 28)
            }
            .padding(.horizontal, 20)
            .padding(.top, 36)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .clearStatusBar()
        .safeAreaInset(edge: .bottom) {
            Button(T("common.done")) {
                try? context.save()
                dismiss()
            }
            .buttonStyle(FilledButtonStyle())
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .softFooter()
        }
    }

    private var noteField: some View {
        @Bindable var bound = recipe
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("cook.finished.note"))
                .font(Typo.rowTitle())
                .foregroundStyle(Palette.ink)
            TextField(T("detail.note.placeholder"), text: $bound.notes, axis: .vertical)
                .font(Typo.body())
                .lineLimit(2...6)
                .inputField(padding: 14)
        }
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
