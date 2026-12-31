import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Kochansicht, aus zwei Metern lesbar: Oben liegen alle Zutaten. Voll ist, was dieser Schritt braucht (mit Menge), blass, was schon
/// im Topf ist, nur gezeichnet, was noch kommt. Darunter der Schritt so groß, wie sein Text es zulässt, die Uhr und ein Knopf für den
/// Ellbogen. Mehrere Timer zugleich, siehe `CookTimers`. Wischen geht weiterhin.
struct CookModeView: View {
    let recipe: SavedRecipe
    let servings: Int
    let units: UnitSystem
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
    @State private var removingPhoto = false
    @State private var showNote = false
    @State private var saveFailed = false
    @FocusState private var noteFocused: Bool
    @ScaledMetric(relativeTo: .body) private var schrift: CGFloat = 1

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

    /// Zutaten für das Bild, mit den hier gezeigten Schritten verknüpft (leere Schritte sind übersprungen).
    private var zutaten: [RezeptZutat] { ZutatCache.zutaten(title: recipe.title, ingredients: recipe.ingredients, steps: steps) }

    private var factor: Double { Double(servings) / Double(max(1, recipe.servings)) }

    /// Zutaten, die in einem Schritt vorkommen, mit ihrer Stelle in der Liste.
    private func ingredients(inStep index: Int) -> [(index: Int, line: IngredientLine)] {
        guard index >= 0, index < steps.count else { return [] }
        let lines = self.lines
        let found = Set(StepIngredients.find(lines, in: steps[index]).map(\.raw))
        return lines.indices.filter { found.contains(lines[$0].raw) }.map { ($0, lines[$0]) }
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    /// Bis drei Zutaten stehen ihre Mengen auf dem Bild, sonst (und bei sehr großer Schrift) unter dem Text.
    private func schilder(_ index: Int) -> [Schild] {
        let used = ingredients(inStep: index)
        guard !large else { return [] }
        let faktor = min(1.25, max(0.9, schrift))
        guard (1...3).contains(used.count) else { return standSchilder(index, faktor: faktor) }
        return used.map { item in
            Schild(zutat: item.index, menge: IngredientFormat.bigAmount(item.line),
                   name: used.count == 1 ? IngredientFormat.name(item.line) : item.line.kurz, gross: used.count == 1, faktor: faktor)
        } + standSchilder(index, faktor: faktor)
    }

    /// Erklärt Verblassen und Umriss dort, wo sie zu sehen sind: je ein kleines „schon drin“ und „kommt noch“, am liebsten
    /// auf der größten Zutat. Ist dort kein Platz, nimmt der Zeichner die nächste mit demselben Stand, nie eine mit einem anderen.
    private func standSchilder(_ index: Int, faktor: CGFloat) -> [Schild] {
        let list = zutaten
        func gewicht(_ zutat: RezeptZutat) -> Double {
            // Ein Stück oder Gefäß trägt das Schild besser als Verstreutes.
            (zutat.inTitle ? 4 : 1) * zutat.grams * (Stoff.von(zutat.form).istLose ? 0.0001 : 1)
        }
        let staende: [(stand: ZutatStand, text: String)] = [(.drin, T("cook.state.in")), (.kommt, T("cook.state.later"))]
        return staende.compactMap { item in
            let passend = list.indices.filter { MengenBild.stand(list[$0], step: index) == item.stand }
            let reihe = passend.sorted { gewicht(list[$0]) > gewicht(list[$1]) }
            guard let zutat = reihe.first else { return nil }
            return Schild(zutat: zutat, menge: "", name: item.text, leise: true, faktor: faktor, gleiche: reihe)
        }
    }

    private var isLast: Bool { step >= steps.count - 1 }

    var body: some View {
        Group {
            if finished { finishPage } else { cookPage }
        }
        .screenBg()
        .saveFailedAlert(isPresented: $saveFailed)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: step) { _, newValue in
            CookProgress.save(recipe.id, step: newValue)
            if resumedAt != nil && resumedAt != newValue { resumedAt = nil }
        }
    }

    private var cookPage: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                picture(proxy)
                if showIngredients { ingredientPanel }
                if let resumedAt, resumedAt == step { resumeNote(resumedAt) }
                TabView(selection: $step) {
                    ForEach(0..<steps.count, id: \.self) { index in
                        ScrollView {
                            stepPage(index)
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                                .background {
                                    GeometryReader { proxy in
                                        let end = proxy.frame(in: .global).maxY
                                        Color.clear.onChange(of: end, initial: true) { _, value in pageEnds[index] = value }
                                    }
                                }
                                .padding(.bottom, 24)
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: step)
                if !timers.items.isEmpty { timerList }
                bottomBar
            }
        }
    }

    // MARK: Bild

    /// Alle Zutaten mit ihrem Stand, darüber Schließen, „Schritt 3 von 5“ und die Zutatenliste.
    private func picture(_ proxy: GeometryProxy) -> some View {
        let list = zutaten
        return BildKopf(zutaten: list, art: .feld(step: step), factor: factor, top: proxy.safeAreaInsets.top,
                        height: BildKopf.hoehe(proxy, share: pictureShare), schilder: schilder(step))
            .overlay(alignment: .top) { topBar }
            .overlay(alignment: .bottom) {
                Color.clear
                    .frame(height: 1)
                    .accessibilityElement()
                    .accessibilityLabel(spokenPicture(list))
            }
    }

    /// Lange Anweisungen brauchen Platz: Dann ist das Bild in allen Schritten flacher, statt beim Blättern zu springen.
    private var pictureShare: CGFloat {
        if large { return 0.22 }
        let longest = steps.map(\.count).max() ?? 0
        return longest > 220 ? 0.36 : 0.485
    }

    /// „1 l Gemüsebrühe, heiß. 5 von 7 Zutaten verwendet“
    private func spokenPicture(_ list: [RezeptZutat]) -> String {
        let used = ingredients(inStep: step).map { item in
            [IngredientFormat.amount(item.line), IngredientFormat.name(item.line)].filter { !$0.isEmpty }.joined(separator: " ")
        }
        let count = list.isEmpty ? [] : [includedText(Zutaten.included(list, through: step), of: list.count)]
        return (used + count).joined(separator: ", ")
    }

    private var topBar: some View {
        HStack(alignment: .center, spacing: 8) {
            Button { dismiss() } label: { BildKnopf(symbol: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("cook.exit"))
                .accessibilityValue(recipe.title)
            Spacer(minLength: 0)
            BildKapsel { Text(T("cook.step", step + 1, steps.count)) }
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Button {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { showIngredients.toggle() }
            } label: {
                BildKnopf(symbol: showIngredients ? "chevron.up" : "list.bullet")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("detail.ingredients"))
            .accessibilityAddTraits(showIngredients ? .isSelected : [])
        }
        .padding(.horizontal, 20)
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

    private func startTimer(_ time: StepTime, step: Int, spot: Int) {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.2)) {
            timers.start(time, recipe: recipe, servings: servings, step: step, spot: spot)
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
        let place = item.step.map { T("cook.timer.step", $0 + 1) }
        let label = [place, item.recipeID == recipe.id ? T("cook.timer.of", StepTimes.spoken(item.total)) : item.recipeTitle]
            .compactMap { $0 }.joined(separator: " · ")
        let single = timers.items.count == 1
        let clock = HStack(alignment: .center, spacing: 10) {
            ring(item.share(at: timers.now), size: single ? 48 : 40, line: single ? 4.5 : 4)
            VStack(alignment: .leading, spacing: 0) {
                Text(finished ? T("cook.timer.done") : StepTimes.clock(left))
                    .font(.system(size: finished ? (large ? 30 : 22) : (single ? 42 : 30), weight: .semibold).monospacedDigit())
                    .tracking(finished ? 0 : -1.5)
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
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
        return layout {
            clock.frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) { timerButtons(item, finished: finished) }
        }
        .padding(.trailing, 20)
        .padding(.vertical, single ? 8 : 4)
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
        Button(action: action) {
            icon()
                .font(.system(size: large ? 28 : 17, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .padding(.horizontal, large ? 8 : 9)
                .frame(minWidth: 44, maxWidth: large ? .infinity : nil, minHeight: large ? 56 : 44)
                .background(Capsule().fill(Palette.soft))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: !large, vertical: false)
        .dynamicTypeSize(...(large ? DynamicTypeSize.accessibility1 : DynamicTypeSize.xxLarge))
        .accessibilityLabel(label)
    }

    // MARK: Schritt

    /// Schriftgröße nach Länge des Schritts: kurze sind sehr groß, lange bleiben ohne Rollen lesbar.
    static func stepSize(_ text: String) -> CGFloat {
        switch text.count {
        case ...45: return 42
        case ...85: return 34
        case ...140: return 30
        // Beim Kochen liegt das iPhone eine Armlänge weg: nie kleiner als 26, sehr lange Schritte rollen lieber.
        case ...220: return 28
        default: return 26
        }
    }

    /// Schritttext sehr groß, darunter die Zutaten dieses Schritts mit Form und Menge, dann der Timer.
    private func stepPage(_ index: Int) -> some View {
        let used = ingredients(inStep: index)
        let times = CookTimers.startable(StepTimes.find(in: steps[index]), step: index, recipeID: recipe.id, items: timers.items)
        let otherAmounts = servings != recipe.servings && StepAmounts.contains(steps[index])
        let base = Self.stepSize(steps[index])
        // Sehr große Schrift: Menge und Zutat zuerst, sonst lägen sie unter dem Timer. Ab drei Zutaten bliebe kein Platz für den Schritt.
        let zuerst = large && (1...2).contains(used.count)
        return VStack(alignment: .leading, spacing: large ? 14 : 20) {
            if zuerst {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(used, id: \.index) { item in useRow(item.line) }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(T("cook.forStep"))
            }
            // Bei sehr großer Systemschrift wächst der Text mit, aber nur so weit, dass das längste Wort noch in die Zeile passt.
            FittedTitle(steps[index], size: base, lines: 99, limit: large ? 40 : max(base, 46))
            // Bis drei Zutaten stehen die Mengen auf dem Bild.
            if !used.isEmpty, large ? !zuerst : used.count > 3 {
                VStack(alignment: .leading, spacing: large ? 14 : 8) {
                    ForEach(used, id: \.index) { item in useRow(item.line) }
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
                    ForEach(times, id: \.spot) { item in
                        timerStart(item.time, step: index, spot: item.spot)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Zutat dieses Schritts unter dem Text: kleines Bild, Menge, Name.
    private func useRow(_ line: IngredientLine) -> some View {
        let amount = IngredientFormat.bigAmount(line)
        let form = ZutatIcon(line.name.isEmpty ? line.raw : line.name, unit: line.unit, size: large ? 52 : 32)
        let name = Text(IngredientFormat.name(line))
            .font(amount.isEmpty ? Typo.bodyBold() : Typo.body())
            .foregroundStyle(amount.isEmpty ? Palette.ink : Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
        return Group {
            if large {
                // Bild links, daneben Menge und Name untereinander.
                HStack(alignment: .center, spacing: 14) {
                    form
                    VStack(alignment: .leading, spacing: 0) {
                        if !amount.isEmpty { BigNumber(amount, size: 34, limit: 40, weight: .semibold) }
                        name.dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    }
                }
            } else {
                HStack(alignment: .center, spacing: 12) {
                    form
                    if !amount.isEmpty { Text(amount).font(Typo.amount()).foregroundStyle(Palette.ink) }
                    name
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// „Timer 18 Min starten“ über die ganze Breite, mit Rand. Es steht die gelesene Dauer da, nicht der Text: So fällt ein Lesefehler
    /// vor dem Start auf. Schreibt das Rezept es anders („1/2 Stunde“, „20–25 Minuten“), steht das darunter.
    private func timerStart(_ time: StepTime, step: Int, spot: Int) -> some View {
        let spoken = StepTimes.spoken(time.seconds)
        return Button {
            startTimer(time, step: step, spot: spot)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "timer")
                    .font(.system(.title3, design: .default, weight: .medium))
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("cook.timer.start", spoken))
                        .font(.system(.title3, design: .default, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    if time.text != spoken {
                        Text("„" + time.text + "“")
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .multilineTextAlignment(.leading)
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
                Kicker(recipe.servingsKnown ? TN("detail.ingredients.for", servings) : T("detail.servings.unknown"))
                    .padding(.bottom, 6)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Hairline()
                    ZutatZeile(line: line)
                        .padding(.vertical, 10)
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
        guard context.sichern() else {
            saveFailed = true
            return
        }
        CookProgress.clear(recipe.id)
        // Abgelaufene Timer dieses Rezepts aufräumen, laufende bleiben (der Kuchen ist noch im Ofen).
        timers.items.filter { $0.recipeID == recipe.id && $0.isFinished(at: Date()) }.forEach { timers.stop($0.id) }
        Haptics.success()
        withAnimation(.easeInOut(duration: 0.35)) { finished = true }
    }

    // MARK: Fertig

    /// Das fertige Gericht auf dem Teller (oder das eigene Foto), „Guten Appetit!“, dazu Notiz und Foto fürs nächste Mal.
    private var finishPage: some View {
        GeometryReader { proxy in
            let top = proxy.safeAreaInsets.top
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BildKopf(zutaten: zutaten, foto: recipe.photo, art: .gericht, factor: factor, top: top,
                             height: ((proxy.size.height + top) * (large ? 0.36 : 0.585)).rounded())
                    VStack(alignment: .leading, spacing: 0) {
                        FittedTitle(T("cook.finished.title"), size: 42, limit: 60)
                            .accessibilityAddTraits(.isHeader)
                        Text(recipe.servingsKnown ? T("cook.finished.text", recipe.title, TN("common.servings", servings)) : recipe.title)
                            .font(Typo.body())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 6)
                        VStack(spacing: 0) {
                            Hairline()
                            noteRow
                            Hairline()
                            photoRow
                        }
                        .padding(.top, 18)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                }
                .rollEnde()
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .uhrUeberBild(top)
            .festerFuss {
                Button(T("common.done")) {
                    // Ohne Zurücknehmen: Die getippte Notiz bleibt im Feld stehen.
                    do { try context.save() } catch {
                        saveFailed = true
                        return
                    }
                    dismiss()
                }
                .buttonStyle(FilledButtonStyle())
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
            }
        }
        .fotoWahl(for: recipe, isPresented: $pickPhoto, removing: $removingPhoto)
    }

    /// Zeile wie in einer Liste: Text links, Pfeil rechts.
    private func finishRow(_ text: String, symbol: String) -> some View {
        HStack(spacing: 8) {
            Text(text)
                .font(Typo.rowTitle())
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Image(systemName: symbol).font(.system(.footnote, design: .default, weight: .semibold))
        }
        .foregroundStyle(Palette.ink)
        .padding(.vertical, 8)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    /// „Notiz fürs nächste Mal ›“: klappt das Feld auf; eine vorhandene Notiz steht gleich da.
    @ViewBuilder
    private var noteRow: some View {
        @Bindable var bound = recipe
        let open = showNote || !recipe.notes.isEmpty
        if open {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("cook.finished.note"))
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                TextField(T("detail.note.placeholder"), text: $bound.notes, axis: .vertical)
                    .font(Typo.body())
                    .lineLimit(2...6)
                    .focused($noteFocused)
                    .inputField(padding: 14)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 14)
        } else {
            Button {
                Haptics.tick()
                showNote = true
                noteFocused = true
            } label: {
                finishRow(T("cook.finished.note"), symbol: "chevron.right")
            }
            .buttonStyle(.plain)
        }
    }

    /// „Foto hinzufügen ›“: Das Foto ersetzt überall das gezeichnete Bild.
    @ViewBuilder
    private var photoRow: some View {
        if recipe.imageData == nil {
            Button { pickPhoto = true } label: { finishRow(T("photo.add"), symbol: "chevron.right") }
                .buttonStyle(.plain)
        } else {
            Menu {
                FotoMenuItems(recipe: recipe, onPick: { pickPhoto = true }, onRemove: { removingPhoto = true })
            } label: { finishRow(T("photo.change"), symbol: "chevron.up.chevron.down") }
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
