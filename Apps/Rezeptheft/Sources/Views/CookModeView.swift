import SwiftUI
import UIKit
import Combine
import PhotoCore

/// Kochmodus (Safranfaden): Kopf mit Schließen und Rezeptname, feine Fortschritts-Segmente (aktuell in Safran), große leichte
/// Schrittzahl („Stand wird gemerkt“), Schritttext groß, Karte „Für diesen Schritt“, Timer-Zeile für Zeiten im Schritt.
/// Unten auf heller Fläche: „Zurück“ und die schwarze Kapsel „Weiter“ mit „Danach: …“. Wischen geht weiterhin. Bildschirm bleibt an.
/// Der aktuelle Schritt wird je Rezept gemerkt (UserDefaults) und beim nächsten Öffnen fortgesetzt.
struct CookModeView: View {
    let recipe: SavedRecipe
    let servings: Int
    @Environment(\.dismiss) private var dismiss
    @State private var step: Int
    /// Beim Öffnen fortgesetzt bei diesem Schritt (Hinweis mit „Von vorn“), bis weitergeblättert wird.
    @State private var resumedAt: Int?
    @State private var showIngredients = false
    @State private var timer: CookTimer?
    @State private var now = Date()
    private let ticker = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    init(recipe: SavedRecipe, servings: Int) {
        self.recipe = recipe
        self.servings = servings
        let count = Self.stepList(recipe).count
        let saved = CookProgress.load(recipe.id, stepCount: count)
        _step = State(initialValue: saved)
        _resumedAt = State(initialValue: saved > 0 ? saved : nil)
    }

    /// Ein laufender oder angehaltener Countdown.
    struct CookTimer: Equatable {
        var label: String
        /// Läuft: Endzeit. Angehalten: nil.
        var end: Date?
        /// Angehalten: Restsekunden.
        var paused: Int
        /// Gesamtdauer (für den Ring).
        var total: Int
        /// Schon gemeldet, dass die Zeit um ist.
        var alerted = false

        func remaining(at now: Date) -> Int {
            guard let end = end else { return paused }
            return max(0, Int(end.timeIntervalSince(now).rounded(.up)))
        }
    }

    private static func stepList(_ recipe: SavedRecipe) -> [String] {
        let list = recipe.steps.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        return list.isEmpty ? [T("cook.noSteps")] : list
    }

    private var steps: [String] { Self.stepList(recipe) }

    private var lines: [IngredientLine] {
        let factor = Double(servings) / Double(max(1, recipe.servings))
        return recipe.parsedIngredients.map { IngredientFormat.display($0, factor: factor, units: Prefs.units) }
    }

    /// Zutaten, die in einem Schritt vorkommen.
    private func ingredients(inStep index: Int) -> [IngredientLine] {
        guard index >= 0, index < steps.count else { return [] }
        let text = steps[index].lowercased()
        return lines.filter { line in
            let key = line.key
            return key.count >= 3 && text.contains(key)
        }
    }

    private var isLast: Bool { step >= steps.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            progressSegments
            if let timer { timerBar(timer) }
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
        .onReceive(ticker) { date in
            guard timer != nil else { return }
            now = date
            if let t = timer, t.end != nil, !t.alerted, t.remaining(at: date) == 0 {
                timer?.alerted = true
                Haptics.warning()
            }
        }
    }

    // MARK: Kopf

    /// Schließen rund, Rezeptname; rechts „Bildschirm bleibt an“ und Zutaten ein/aus.
    private var topBar: some View {
        HStack(alignment: .center, spacing: 10) {
            RoundIconButton(symbol: "xmark", label: T("cook.exit"), size: 40) {
                dismiss()
            }
            .accessibilityValue(recipe.title)
            Text(recipe.title)
                .font(Typo.rowTitle())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 6)
            HStack(spacing: 4) {
                Image(systemName: "iphone")
                    .font(.system(size: 12, weight: .regular))
                Text(T("cook.screenOn.short"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .font(Typo.small())
            .foregroundStyle(Palette.sub)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("cook.screenOn"))
            RoundIconButton(symbol: showIngredients ? "list.bullet.rectangle.fill" : "list.bullet.rectangle",
                            label: T("detail.ingredients"), size: 40) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { showIngredients.toggle() }
            }
            .accessibilityAddTraits(showIngredients ? .isSelected : [])
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 10)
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
        .padding(.bottom, 12)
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
    }

    // MARK: Timer

    private func startTimer(_ time: StepTime) {
        Haptics.tap()
        let start = Date()
        now = start
        withAnimation(.easeInOut(duration: 0.2)) {
            timer = CookTimer(label: time.text, end: start.addingTimeInterval(TimeInterval(time.seconds)), paused: time.seconds,
                              total: max(1, time.seconds))
        }
    }

    /// Laufender Timer als helle Karte: Safran-Ring mit Restzeit, Anhalten/Weiter, +1 Min, Beenden.
    private func timerBar(_ t: CookTimer) -> some View {
        let left = t.remaining(at: now)
        let finished = t.end != nil && left == 0
        let progress = Double(left) / Double(max(1, t.total))
        return HStack(alignment: .center, spacing: 12) {
            ZStack {
                Circle().stroke(Palette.line, lineWidth: 4)
                Circle()
                    .trim(from: 0, to: finished ? 1 : progress)
                    .stroke(Palette.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: finished ? "bell.fill" : "timer")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(Palette.ink)
            }
            .frame(width: 44, height: 44)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(finished ? T("cook.timer.done") : t.label)
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(StepTimes.clock(left))
                    .font(.system(.title, design: .default, weight: .light).monospacedDigit())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(finished ? T("cook.timer.done") : T("cook.timer.left", t.label, StepTimes.clock(left)))
            Spacer(minLength: 6)
            if !finished {
                timerButton(symbol: t.end == nil ? "play.fill" : "pause.fill",
                            label: t.end == nil ? T("cook.timer.resume") : T("cook.timer.pause")) {
                    togglePause()
                }
                timerButton(symbol: "goforward.60", label: T("cook.timer.plus")) {
                    addMinute()
                }
            }
            timerButton(symbol: finished ? "checkmark" : "xmark", label: T("cook.timer.stop")) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { timer = nil }
            }
        }
        .panel(padding: 14, fill: finished ? Palette.tint : Palette.card)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .transition(.move(edge: .top).combined(with: .opacity))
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

    private func togglePause() {
        guard var t = timer else { return }
        Haptics.tick()
        let current = Date()
        if t.end != nil {
            t.paused = t.remaining(at: current)
            t.end = nil
        } else {
            t.end = current.addingTimeInterval(TimeInterval(t.paused))
        }
        now = current
        timer = t
    }

    private func addMinute() {
        guard var t = timer else { return }
        Haptics.tick()
        if let end = t.end {
            t.end = end.addingTimeInterval(60)
        } else {
            t.paused += 60
        }
        t.total += 60
        t.alerted = false
        timer = t
    }

    // MARK: Schritt

    /// Große leichte Schrittzahl, Schritttext groß, Karte „Für diesen Schritt“, Timer-Zeile.
    private func stepPage(_ index: Int) -> some View {
        let used = ingredients(inStep: index)
        let times = StepTimes.find(in: steps[index])
        return VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                BigNumber("\(index + 1)", size: 60)
                Text(T("cook.of", steps.count))
                    .font(Typo.note())
                    .foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("cook.step", index + 1, steps.count))
            .accessibilityAddTraits(.isHeader)
            Text(steps[index])
                .font(Typo.stepText())
                .foregroundStyle(Palette.ink)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            if !used.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("cook.forStep"))
                        .font(Typo.small())
                        .foregroundStyle(Palette.sub)
                    ForEach(Array(used.enumerated()), id: \.offset) { position, line in
                        if position > 0 { Hairline().padding(.vertical, 4) }
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            if !IngredientFormat.amount(line).isEmpty {
                                Text(IngredientFormat.amount(line))
                                    .font(.system(.largeTitle, design: .default, weight: .light).monospacedDigit())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                            }
                            Text(IngredientFormat.name(line))
                                .font(Typo.rowTitle())
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .foregroundStyle(Palette.ink)
                        .accessibilityElement(children: .combine)
                    }
                }
                .panel(padding: 18)
            }
            if !times.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(times.enumerated()), id: \.offset) { _, time in
                        timerRow(time)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „etwa 18 Min · ungefähre Garzeit“ + Kapsel „Timer starten“.
    private func timerRow(_ time: StepTime) -> some View {
        Button {
            startTimer(time)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "clock")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(Palette.ink)
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("cook.timer.about", time.text))
                        .font(Typo.bodyBold())
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(T("cook.timer.approx"))
                        .font(Typo.small())
                        .foregroundStyle(Palette.sub)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 6)
                Text(T("cook.timer.go"))
                    .font(Typo.note().weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 40)
                    .background(Capsule().fill(Palette.soft))
            }
            .padding(.leading, 18)
            .padding(.trailing, 8)
            .padding(.vertical, 8)
            .overlay(Capsule().strokeBorder(Palette.line2, lineWidth: Look.line))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("cook.timer.start", time.text))
        .accessibilityAddTraits(.isButton)
    }

    private var ingredientPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Kicker(T("detail.ingredients.for", servings))
                    .padding(.bottom, 6)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Hairline()
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(IngredientFormat.amount(line))
                            .font(Typo.amount())
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(width: 80, alignment: .trailing)
                        Text(IngredientFormat.name(line))
                            .font(Typo.body())
                            .frame(maxWidth: .infinity, alignment: .leading)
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

    /// Unten auf heller Fläche: schmal „Zurück“, breit die schwarze Kapsel „Weiter →“ mit „Danach: …“ darunter.
    /// Letzter Schritt: „Fertig gekocht“ (vergisst den gemerkten Stand).
    private var bottomBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Button {
                    Haptics.tick()
                    if step > 0 { step -= 1 }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.left").font(.system(size: 16, weight: .semibold))
                        Text(T("cook.back"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
                .buttonStyle(SoftButtonStyle(height: 64))
                .disabled(step == 0)
                Button {
                    Haptics.tap()
                    if isLast {
                        recipe.lastCookedAt = .now
                        CookProgress.clear(recipe.id)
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
                .layoutPriority(1)
                .accessibilityLabel(isLast ? T("cook.done") : T("cook.next"))
                .accessibilityHint(!isLast && step + 1 < steps.count ? T("cook.after") + ": " + steps[step + 1] : "")
            }
            if !isLast, step + 1 < steps.count {
                Text(T("cook.after") + ": " + steps[step + 1])
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
                    .lineLimit(2)
                    .padding(.horizontal, 6)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Palette.card.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Hairline() }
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
