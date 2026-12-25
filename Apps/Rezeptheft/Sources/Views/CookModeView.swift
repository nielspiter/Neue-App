import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Kochansicht, aus zwei Metern lesbar: Der Schritt so groß, wie sein Text es zulässt, große Mengen, große Uhr und ein
/// Knopf für den Ellbogen. Oben hat jede Zutat einen Platz: Punkt, bis sie an der Reihe war, dann ihre Form; am Ende liegt alles da.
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
    /// Unterkante der Schritt-Texte auf dem Bildschirm: Die Linie über „Weiter“ steht nur, wenn Text darunter durchrollt.
    @State private var pageEnds: [Int: CGFloat] = [:]
    @State private var timers = CookTimers.shared
    /// Fertig gekocht: die Abschluss-Seite.
    @State private var finished: Bool
    @State private var pickPhoto = false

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
            // Sehr große Schrift: erst die Anweisung mit Bild und Menge, der Stand der Zutaten folgt darunter beim Rollen.
            if !typeSize.isAccessibilitySize {
                slots(through: step)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 4)
            }
            if showIngredients { ingredientPanel }
            if let resumedAt, resumedAt == step { resumeNote(resumedAt) }
            TabView(selection: $step) {
                ForEach(0..<steps.count, id: \.self) { index in
                    ScrollView {
                        stepPage(index)
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .background {
                                GeometryReader { proxy in
                                    let end = proxy.frame(in: .global).maxY
                                    Color.clear.onChange(of: end, initial: true) { _, value in pageEnds[index] = value }
                                }
                            }
                            .padding(.bottom, 32)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: step)
            if !timers.items.isEmpty { timerList }
            bottomBar
        }
    }

    // MARK: Kopf

    /// Schließen, „Schritt 3 von 5“ und die Zutatenliste.
    private var topBar: some View {
        HStack(alignment: .center, spacing: 8) {
            RoundIconButton(symbol: "xmark", label: T("cook.exit")) {
                dismiss()
            }
            .accessibilityValue(recipe.title)
            Text(T("cook.step", step + 1, steps.count))
                .font(.system(.title3, design: .default, weight: .semibold).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            RoundIconButton(symbol: showIngredients ? "chevron.up" : "list.bullet", label: T("detail.ingredients")) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { showIngredients.toggle() }
            }
            .accessibilityAddTraits(showIngredients ? .isSelected : [])
        }
        .padding(.horizontal, 10)
        .padding(.top, 4)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Je Zutat ein Platz: Punkt, solange sie noch nicht vorkam, sonst ihre Form. Ab neun Zutaten zwei Reihen.
    @ViewBuilder
    private func slots(through step: Int) -> some View {
        let list = recipe.zutaten
        if !list.isEmpty {
            let perRow = list.count <= 8 ? list.count : (list.count + 1) / 2
            let size: CGFloat = list.count <= 8 ? 34 : 26
            VStack(alignment: .leading, spacing: 6) {
                VStack(spacing: 4) {
                    slotRow(Array(list.prefix(perRow)), through: step, perRow: perRow, size: size)
                    if list.count > perRow { slotRow(Array(list.dropFirst(perRow)), through: step, perRow: perRow, size: size) }
                }
                .animation(.spring(duration: 0.35), value: step)
                .accessibilityHidden(true)
                Text(includedText(Zutaten.included(list, through: step), of: list.count))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func slotRow(_ list: [RezeptZutat], through step: Int, perRow: Int, size: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<perRow, id: \.self) { index in
                if index > 0 { Spacer(minLength: 2) }
                Group {
                    if index < list.count {
                        if list[index].firstStep <= step {
                            ZutatBild(form: list[index].form).transition(.opacity)
                        } else {
                            FreiPunkt(size: 7)
                        }
                    } else {
                        Color.clear
                    }
                }
                .frame(maxWidth: size)
                .frame(height: size)
            }
        }
    }

    private func includedText(_ count: Int, of total: Int) -> String {
        count == 1 ? T("cook.included.one", total) : T("cook.included", count, total)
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

    /// Alle laufenden Timer, fest über „Weiter“. Ab drei Timern rollt die Liste, damit der Schritt sichtbar bleibt.
    private var timerList: some View {
        let rows = VStack(spacing: 0) {
            ForEach(timers.items) { item in timerRow(item) }
        }
        return VStack(alignment: .leading, spacing: 4) {
            Hairline().padding(.trailing, 20)
            if timers.items.count > (typeSize.isAccessibilitySize ? 1 : 2) {
                ScrollView { rows }
                    .frame(height: typeSize.isAccessibilitySize ? 190 : 150)
            } else {
                rows
            }
            if timers.silent {
                Text(T("cook.timer.silent"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.trailing, 20)
            }
        }
        .padding(.leading, 20)
        .padding(.bottom, 4)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    /// Ein Timer: Ring mit dem Rest, Restzeit groß und leicht, „von 18 Minuten“, Anhalten, „+1 Min“, Beenden.
    /// Gehört er zu einem anderen Rezept, steht dessen Name dabei.
    private func timerRow(_ item: CookTimers.Item) -> some View {
        let left = item.remaining(at: timers.now)
        let finished = item.isFinished(at: timers.now)
        let label = item.recipeID == recipe.id ? T("cook.timer.of", StepTimes.spoken(item.total)) : item.recipeTitle
        let single = timers.items.count == 1
        let large = typeSize.isAccessibilitySize
        let clock = HStack(alignment: .center, spacing: 12) {
            ring(item.share(at: timers.now), size: single ? 56 : 40, line: single ? 5 : 4)
            VStack(alignment: .leading, spacing: 0) {
                Text(finished ? T("cook.timer.done") : StepTimes.clock(left))
                    .font(.system(size: finished ? (large ? 30 : 22) : (single ? 40 : 30), weight: finished ? .semibold : .light).monospacedDigit())
                    .foregroundStyle(Palette.ink)
                Text(label)
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(finished ? T("cook.timer.done") + ", " + label : T("cook.timer.left", label, StepTimes.clock(left)))
        // Sehr große Schrift: Uhr oben, die Tasten darunter über die ganze Breite.
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(alignment: .center, spacing: 4))
        return layout {
            clock.frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: large ? 8 : 0) { timerButtons(item, finished: finished) }
        }
        .padding(.trailing, large ? 20 : 8)
        .padding(.vertical, single ? 6 : 2)
    }

    /// Anhalten oder weiter, „+1 Min“, Beenden.
    @ViewBuilder
    private func timerButtons(_ item: CookTimers.Item, finished: Bool) -> some View {
        if !finished {
            timerButton(label: item.end == nil ? T("cook.timer.resume") : T("cook.timer.pause")) {
                Image(systemName: item.end == nil ? "play.fill" : "pause.fill")
            } action: {
                Haptics.tick()
                timers.toggle(item.id)
            }
        }
        timerButton(label: T("cook.timer.plus")) {
            Text(T("cook.timer.plusOne")).font(Typo.bodyBold()).lineLimit(1).minimumScaleFactor(0.7)
        } action: {
            Haptics.tick()
            timers.addMinute(item.id)
        }
        timerButton(label: T("cook.timer.stop")) {
            Image(systemName: finished ? "checkmark" : "stop.fill")
        } action: {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) { timers.stop(item.id) }
        }
    }

    private func ring(_ share: Double, size: CGFloat, line: CGFloat) -> some View {
        ZStack {
            Circle().stroke(Palette.line, lineWidth: line)
            Circle()
                .trim(from: 0, to: share)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: line, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .padding(line / 2)
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private func timerButton<Icon: View>(label: String, @ViewBuilder icon: () -> Icon, action: @escaping () -> Void) -> some View {
        let large = typeSize.isAccessibilitySize
        return Button(action: action) {
            icon()
                .font(.system(size: large ? 28 : 20, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .frame(minWidth: 48, maxWidth: large ? .infinity : nil, minHeight: 56)
                .background(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous).fill(large ? Palette.soft : Color.clear))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: !large, vertical: false)
        .dynamicTypeSize(...(large ? DynamicTypeSize.accessibility1 : DynamicTypeSize.xxLarge))
        .accessibilityLabel(label)
    }

    // MARK: Schritt

    /// Schriftgröße nach Länge des Schritts: kurze Schritte füllen die Seite, lange bleiben ohne Rollen lesbar.
    static func stepSize(_ text: String) -> CGFloat {
        switch text.count {
        case ...45: return 54
        case ...85: return 46
        case ...140: return 40
        case ...220: return 33
        default: return 28
        }
    }

    /// Schritttext sehr groß, darunter die Zutaten dieses Schritts mit Form und Menge, dann der Timer.
    private func stepPage(_ index: Int) -> some View {
        let used = ingredients(inStep: index)
        let running = Set(timers.items.filter { $0.recipeID == recipe.id }.map(\.label))
        let times = StepTimes.find(in: steps[index]).filter { !running.contains($0.text) }
        let otherAmounts = servings != recipe.servings && StepAmounts.contains(steps[index])
        let base = Self.stepSize(steps[index])
        return VStack(alignment: .leading, spacing: 26) {
            // Bei sehr großer Systemschrift wächst der Text mit, aber nur so weit, dass das längste Wort noch in die Zeile passt.
            FittedTitle(steps[index], size: base, lines: 99, limit: max(base, 52))
            if !used.isEmpty {
                VStack(alignment: .leading, spacing: used.count > 3 ? 8 : 14) {
                    ForEach(Array(used.enumerated()), id: \.offset) { _, line in
                        useRow(line, count: used.count)
                    }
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
                    // Läuft der Timer schon, steht er unten; der Startknopf ist dann überflüssig.
                    ForEach(Array(times.enumerated()), id: \.offset) { _, time in
                        timerStart(time)
                    }
                }
            }
            if typeSize.isAccessibilitySize { slots(through: index) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Zutat dieses Schritts: Form, Menge groß und leicht, Name. Je weniger Zutaten, desto größer.
    private func useRow(_ line: IngredientLine, count: Int) -> some View {
        let amount = IngredientFormat.bigAmount(line)
        let picture: CGFloat = count == 1 ? 92 : (count <= 3 ? 64 : 40)
        let number: CGFloat = count == 1 ? 50 : (count <= 3 ? 34 : 24)
        let large = typeSize.isAccessibilitySize
        let form = ZutatIcon(line.name.isEmpty ? line.raw : line.name, unit: line.unit, size: large ? min(picture, 72) : picture)
        let big = BigNumber(amount, size: number, limit: max(number, 56), weight: .regular)
        let name = Text(IngredientFormat.name(line))
            .font(amount.isEmpty ? Typo.section() : .system(.title3, design: .default, weight: .regular))
            .foregroundStyle(amount.isEmpty ? Palette.ink : Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
        return Group {
            if large {
                // Bild und Menge nebeneinander, damit beides ohne Rollen zu sehen ist; der Name darunter.
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 14) {
                        form
                        if !amount.isEmpty { big }
                    }
                    name.dynamicTypeSize(...DynamicTypeSize.accessibility3)
                }
            } else {
                HStack(spacing: count > 3 ? 12 : 18) {
                    form
                    VStack(alignment: .leading, spacing: 0) {
                        if !amount.isEmpty { big }
                        name
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
            .frame(maxWidth: .infinity, minHeight: Look.buttonHeight)
            .overlay(Capsule().strokeBorder(Palette.ink, lineWidth: Look.border))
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
                    ZutatZeile(line: line)
                    .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .frame(maxHeight: 300)
        .background(Palette.bg)
        .overlay(alignment: .bottom) { Hairline(color: Palette.line2) }
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    /// Unten: Zurück und der große Knopf „Weiter“ (72 pt). Letzter Schritt: „Fertig gekocht“.
    private var bottomBar: some View {
        HStack(spacing: 10) {
            Button {
                Haptics.tick()
                if step > 0 { step -= 1 }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(step == 0 ? Palette.disabledInk : Palette.ink)
                    .frame(width: 56, height: Look.bigButton)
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
                    .font(.system(.title2, design: .default, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .buttonStyle(FilledButtonStyle(height: Look.bigButton))
            .accessibilityHint(!isLast && step + 1 < steps.count ? T("cook.after") + ": " + steps[step + 1] : "")
        }
        .padding(.leading, 8)
        .padding(.trailing, 20)
        .padding(.vertical, 8)
        .softFooter(contentEnd: pageEnds[step] ?? 0)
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

    /// Alle Zutaten liegen da, in der Reihenfolge des Kochens: „Guten Appetit!“, dazu Notiz und Foto fürs nächste Mal.
    private var finishPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if recipe.photo != nil {
                    RezeptBuehne(recipe: recipe)
                } else {
                    FertigTeller(recipe.zutaten, factor: Double(servings) / Double(max(1, recipe.servings)))
                        .frame(maxWidth: typeSize.isAccessibilitySize ? 200 : 330)
                        .frame(maxWidth: .infinity)
                }
                FittedTitle(T("cook.finished.title"), size: 44, limit: 60)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 24)
                Text(T("cook.finished.text", recipe.title))
                    .font(Typo.body())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                noteField
                    .padding(.top, 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .rollEnde()
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .clearStatusBar()
        .fotoWahl(for: recipe, isPresented: $pickPhoto)
        .festerFuss {
            Button(T("common.done")) {
                try? context.save()
                dismiss()
            }
            .buttonStyle(FilledButtonStyle())
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
        }
    }

    /// „Foto hinzufügen“: das fertige Gericht ersetzt überall die gezeichneten Zutaten.
    @ViewBuilder
    private var photoButton: some View {
        let label = HStack(spacing: 6) {
            Image(systemName: "photo")
            Text(recipe.imageData == nil ? T("photo.add") : T("photo.change"))
                .multilineTextAlignment(.leading)
        }
        .font(Typo.bodyBold())
        .foregroundStyle(Palette.ink)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        if recipe.imageData == nil {
            Button { pickPhoto = true } label: { label }
                .buttonStyle(.plain)
        } else {
            Menu {
                FotoMenuItems(recipe: recipe) { pickPhoto = true }
            } label: { label }
        }
    }

    private var noteField: some View {
        @Bindable var bound = recipe
        return VStack(alignment: .leading, spacing: 8) {
            Adaptive(spacing: 8) {
                Text(T("cook.finished.note"))
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                photoButton
            }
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
