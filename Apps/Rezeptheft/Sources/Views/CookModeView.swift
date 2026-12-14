import SwiftUI
import UIKit
import Combine
import PhotoCore

/// Kochmodus (Bonschiene, Runde 2 „Große Tippflächen mit Ausgang“): Kopf mit Ausgang (Rezeptname), große Schrittzahl
/// („Stand wird gemerkt“), Schritttext groß, Mengen des Schritts als weißer Bon, Timer-Knöpfe für Zeiten im Schritt.
/// Unten zwei große Tippflächen: links Zurück, rechts Weiter mit „Danach: …“. Wischen geht weiterhin. Bildschirm bleibt an.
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
            if let timer { timerBar(timer) }
            if showIngredients { ingredientPanel }
            if let resumedAt, resumedAt == step { resumeNote(resumedAt) }
            TabView(selection: $step) {
                ForEach(0..<steps.count, id: \.self) { index in
                    ScrollView {
                        stepPage(index)
                            .padding(.horizontal, 16)
                            .padding(.top, 4)
                            .padding(.bottom, 16)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: step)
            bottomBar
        }
        .steelBackground()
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

    /// Ausgang als Rahmen-Knopf „‹ Rezeptname“, rechts „Bildschirm an“ und Zutaten ein/aus.
    private var topBar: some View {
        HStack(alignment: .center, spacing: 10) {
            Button {
                dismiss()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left").font(.system(size: 17, weight: .bold))
                    Text(recipe.title)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            .buttonStyle(OutlineButtonStyle(height: 52, fontSize: 17))
            .accessibilityLabel(T("cook.exit"))
            .accessibilityValue(recipe.title)
            Spacer(minLength: 6)
            Stamp(T("cook.screenOn.short"), color: Palette.ink)
                .accessibilityLabel(T("cook.screenOn"))
            SquareIconButton(symbol: showIngredients ? "list.bullet.rectangle.fill" : "list.bullet.rectangle",
                             label: T("detail.ingredients"), size: 52) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { showIngredients.toggle() }
            }
            .accessibilityAddTraits(showIngredients ? .isSelected : [])
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }

    /// „Bei Schritt 3 weitergemacht · Von vorn“ (nur direkt nach dem Öffnen).
    private func resumeNote(_ index: Int) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Text(T("cook.resumed", index + 1))
                .font(Typo.note())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 6)
            Button {
                Haptics.tick()
                resumedAt = nil
                step = 0
            } label: {
                Text(T("cook.restart"))
                    .font(Typo.button(16))
                    .underline()
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dashedBox()
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    // MARK: Timer

    private func startTimer(_ time: StepTime) {
        Haptics.tap()
        let start = Date()
        now = start
        withAnimation(.easeInOut(duration: 0.2)) {
            timer = CookTimer(label: time.text, end: start.addingTimeInterval(TimeInterval(time.seconds)), paused: time.seconds)
        }
    }

    /// Timer-Bon unter der Kopfzeile: Restzeit groß, Anhalten/Weiter, +1 Min, Beenden. Läuft die Zeit ab, wird er bonrot.
    private func timerBar(_ t: CookTimer) -> some View {
        let left = t.remaining(at: now)
        let finished = t.end != nil && left == 0
        let fg = finished ? Palette.onAccent : Palette.onDark
        return HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(finished ? T("cook.timer.done") : t.label)
                    .font(Typo.bodyBold(15))
                    .foregroundStyle(fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(StepTimes.clock(left))
                    .font(Typo.number(30))
                    .foregroundStyle(fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(finished ? T("cook.timer.done") : T("cook.timer.left", t.label, StepTimes.clock(left)))
            Spacer(minLength: 6)
            if !finished {
                timerButton(symbol: t.end == nil ? "play.fill" : "pause.fill",
                            label: t.end == nil ? T("cook.timer.resume") : T("cook.timer.pause"), color: fg) {
                    togglePause()
                }
                timerButton(symbol: "goforward.60", label: T("cook.timer.plus"), color: fg) {
                    addMinute()
                }
            }
            timerButton(symbol: finished ? "checkmark" : "xmark", label: T("cook.timer.stop"), color: fg) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { timer = nil }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(finished ? Palette.accent : Palette.dark)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    private func timerButton(symbol: String, label: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 48, height: 48)
                .overlay(Rectangle().strokeBorder(color, lineWidth: Bon.border))
                .contentShape(Rectangle())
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
        timer = t
    }

    // MARK: Schritt

    /// Schrittzahl groß, Schritttext, Mengen des Schritts als weißer Bon, Timer-Knöpfe.
    private func stepPage(_ index: Int) -> some View {
        let used = ingredients(inStep: index)
        let times = StepTimes.find(in: steps[index])
        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text("\(index + 1)")
                    .font(Typo.number(56))
                    .foregroundStyle(Palette.accent)
                    .lineLimit(1)
                Text(T("cook.of", steps.count))
                    .font(Typo.bodyBold(18))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("cook.step", index + 1, steps.count))
            .accessibilityAddTraits(.isHeader)
            Text(steps[index])
                .font(Typo.step(33))
                .foregroundStyle(Palette.ink)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            if !used.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(used.enumerated()), id: \.offset) { position, line in
                        if position > 0 { DashedRule() }
                        HStack(alignment: .firstTextBaseline, spacing: 14) {
                            if !IngredientFormat.amount(line).isEmpty {
                                Text(IngredientFormat.amount(line))
                                    .font(Typo.amount(34))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                            }
                            Text(IngredientFormat.name(line))
                                .font(Typo.section(23))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .foregroundStyle(Palette.ink)
                        .padding(.vertical, 8)
                        .accessibilityElement(children: .combine)
                    }
                }
                .bon(padding: 16, torn: true)
            }
            if !times.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(times.enumerated()), id: \.offset) { _, time in
                        Button {
                            startTimer(time)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "clock")
                                    .font(.system(size: 24, weight: .semibold))
                                Text(T("cook.timer.start", time.text))
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.8)
                                Spacer(minLength: 0)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(OutlineButtonStyle(height: 56, fontSize: 18))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var ingredientPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Kicker(T("detail.ingredients.for", servings), color: Palette.mute)
                    .padding(.bottom, 6)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    DashedRule()
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(IngredientFormat.amount(line))
                            .font(Typo.amount(17))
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
            .padding(14)
        }
        .frame(maxHeight: 240)
        .background(Palette.card)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    /// Unten zwei große Tippflächen (190 hoch, Linie oben): links „Zurück“, rechts „Weiter ›“ mit „Danach: …“.
    /// Letzter Schritt: „Fertig gekocht“ (vergisst den gemerkten Stand).
    private var bottomBar: some View {
        HStack(spacing: 0) {
            Button {
                Haptics.tick()
                if step > 0 { step -= 1 }
            } label: {
                VStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 30, weight: .bold))
                    Text(T("cook.back"))
                        .font(Typo.button(19, heavy: true))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.card.ignoresSafeArea(edges: .bottom))
                .opacity(step == 0 ? 0.4 : 1)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(step == 0)
            .frame(width: 118)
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
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Text(isLast ? T("cook.done") : T("cook.next"))
                            .font(Typo.button(isLast ? 26 : 30, heavy: true))
                            .lineLimit(2)
                            .minimumScaleFactor(0.6)
                        Image(systemName: isLast ? "checkmark" : "chevron.right")
                            .font(.system(size: 24, weight: .bold))
                    }
                    Spacer(minLength: 4)
                    if !isLast, step + 1 < steps.count {
                        Text(T("cook.after") + ": " + steps[step + 1])
                            .font(Typo.bodyBold(16))
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                    }
                }
                .foregroundStyle(Palette.onAccent)
                .padding(18)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Palette.accent.ignoresSafeArea(edges: .bottom))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isLast ? T("cook.done") : T("cook.next"))
            .accessibilityHint(!isLast && step + 1 < steps.count ? T("cook.after") + ": " + steps[step + 1] : "")
        }
        .frame(height: 190)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Palette.ink)
                .frame(height: Bon.border)
                .accessibilityHidden(true)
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
