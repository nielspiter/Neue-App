import SwiftUI
import PhotoCore

/// Was die Antworten auf den Teller legen: Richtwerte als Zahl, Ergänzungen als volles Feld, Gewohnheiten nach ihrer Menge.
enum PlateAnswers {
    /// Die Felder, um die es bei einer Frage geht.
    static func focus(_ question: String) -> Set<Nutrient> {
        switch question {
        case "sex": return [.iron, .omega3]
        case "birthYear": return [.calcium]
        case "weight": return [.protein]
        case "supplements": return [.b12, .iodine, .omega3]
        case "b12Rhythm": return [.b12]
        case "habits": return [.iodine, .calcium, .omega3]
        default: return []
        }
    }

    /// Felder, deren Richtwert nach den bisherigen Antworten feststeht.
    static func known(_ answers: OnboardingAnswers) -> Set<Nutrient> {
        var out: Set<Nutrient> = []
        if answers["sex"] != nil { out.formUnion([.iron, .omega3]) }
        if answers["birthYear"] != nil { out.insert(.calcium) }
        if answers["weight"] != nil { out.insert(.protein) }
        if answers["supplements"] != nil { out.formUnion([.b12, .iodine]) }
        return out
    }

    /// Füllhöhe je Feld: Eine Ergänzung deckt es ganz, Jodsalz, Drink und Leinöl zählen mit der Menge einer Portion.
    static func fields(_ answers: OnboardingAnswers, targets: NutrientTargets) -> [Nutrient: PlateField] {
        var fields = PlateField.allEmpty
        let habits = answers.list("habits")
        var extras: Set<PlateExtra> = []
        if habits.contains("iodsalt") { extras.insert(.iodisedSalt) }
        if habits.contains("drink") { extras.insert(.fortifiedDrink) }
        if habits.contains("linseed") { extras.insert(.linseedOil) }
        let amounts = PlateExtra.total(extras)
        for nutrient in [Nutrient.iodine, .calcium, .b12, .omega3] {
            let ratio = amounts[nutrient] / max(targets.daily[nutrient], 0.0001)
            fields[nutrient] = PlateField(level: NutrientInsight.level(for: ratio).fill, source: .own)
        }
        for supplement in targets.supplements {
            fields[supplement.covers] = PlateField(level: 2, source: .own)
        }
        return fields
    }

    /// Bild oder Name in den Feldern, die eine Antwort füllt.
    static func motifs(_ answers: OnboardingAnswers, targets: NutrientTargets) -> [Nutrient: FieldMotif] {
        var out: [Nutrient: FieldMotif] = [:]
        let habits = answers.list("habits")
        if habits.contains("iodsalt") { out[.iodine] = .extra(.iodisedSalt) }
        if habits.contains("linseed") { out[.omega3] = .extra(.linseedOil) }
        if habits.contains("drink") {
            out[.calcium] = .extra(.fortifiedDrink)
            out[.b12] = .extra(.fortifiedDrink)
        }
        for supplement in targets.supplements { out[supplement.covers] = FieldMotif.supplement(for: supplement.covers) }
        return out
    }

    /// Nur die Antworten bis zur gezeigten Frage: Der Teller beginnt leer und füllt sich mit jeder Antwort.
    static func given(_ answers: OnboardingAnswers, upTo index: Int, in questions: [OnboardingQuestion]) -> OnboardingAnswers {
        var out = OnboardingAnswers()
        for question in questions.prefix(index + 1) { out[question.id] = answers[question.id] }
        return out
    }

    /// Fragen, die von einer anderen abhängen.
    private static let followUps = ["pregnant": "sex", "b12Rhythm": "supplements"]

    /// Zahl der Fragen für den Fortschritt. Solange die entscheidende Antwort noch aussteht, zählt eine Folgefrage mit:
    /// So springt der Balken nicht nach oben und ist auf jeder Seite gleich geteilt.
    static func stepCount(_ questions: [OnboardingQuestion], answers: OnboardingAnswers, index: Int) -> Int {
        let visible = questions.filter { $0.isVisible(answers) }
        let past = Set(visible.prefix(index).map(\.id))
        let counted = questions.filter { question in
            if let cause = followUps[question.id], !past.contains(cause) { return true }
            return question.isVisible(answers)
        }
        return max(counted.count, 1)
    }

    /// Merkzeichen zur gespeicherten Nummer: welche Frage das war, etwa „4|supplements“.
    static func mark(_ index: Int, id: String) -> String { "\(index)|\(id)" }

    /// Wo es nach dem Schließen weitergeht. Gilt das Merkzeichen für die gespeicherte Nummer, zählt die Frage, nicht die Nummer.
    /// Bis Dezember 2026 gab es nur die Nummer, dazu „seit wann“ vor den Ergänzungen und eine Seite am Ende: beides herausrechnen,
    /// sonst fiele beim Update eine Frage aus.
    static func resume(at index: Int, mark: String?, in visible: [String]) -> Int {
        guard index > 0, !visible.isEmpty else { return 0 }
        if let mark, let found = visible.firstIndex(where: { mark == Self.mark(index, id: $0) }) { return found }
        let old = visible.flatMap { $0 == "supplements" ? ["since", $0] : [$0] }
        guard index < old.count else { return visible.count - 1 }
        return visible.firstIndex(of: old[index] == "since" ? "supplements" : old[index]) ?? 0
    }

    /// Neue Auswahl bei „mehrere möglich“: „Nichts davon“ schließt alles andere aus.
    static func toggled(_ option: OnboardingOption, in options: [OnboardingOption], chosen: [String]) -> [String] {
        if option.isExclusive { return chosen == [option.id] ? [] : [option.id] }
        let exclusive = Set(options.filter(\.isExclusive).map(\.id))
        var ids = chosen.filter { !exclusive.contains($0) }
        if let index = ids.firstIndex(of: option.id) {
            ids.remove(at: index)
        } else {
            ids.append(option.id)
        }
        return ids
    }
}

/// Fragebogen am Teller: Er bleibt oben stehen, das gefragte Feld ist umrandet, und jede Antwort füllt es.
struct PlateQuestions: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let questions: [OnboardingQuestion]
    let onFinish: (OnboardingAnswers) -> Void

    /// Schlüssel des Kerns: bei welcher Frage man zuletzt war.
    private static let indexKey = "core.onboarding.index"
    private static let markKey = "gruen.question"
    private static let plateRadius: CGFloat = 88

    @State private var answers: OnboardingAnswers
    @State private var index: Int
    @State private var isTooYoung: Bool

    init(questions: [OnboardingQuestion], onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.questions = questions
        self.onFinish = onFinish
        let saved = OnboardingStore.load()
        let defaults = UserDefaults.standard
        // Nur für Bildschirmfotos: `-shotQuestion 4` beginnt bei der fünften Frage.
        let shot = defaults.integer(forKey: "shotQuestion")
        let isShot = defaults.object(forKey: "shotQuestion") != nil
        let visible = questions.filter { $0.isVisible(saved) }.map(\.id)
        let start = isShot ? shot : PlateAnswers.resume(at: defaults.integer(forKey: Self.indexKey), mark: defaults.string(forKey: Self.markKey), in: visible)
        let last = max(visible.count - 1, 0)
        _answers = State(initialValue: saved)
        _index = State(initialValue: min(max(start, 0), last))
        _isTooYoung = State(initialValue: false)
        #if DEBUG
        // Nur für Bildschirmfotos: `-shotTooYoung YES` zeigt die Altersgrenze.
        _isTooYoung = State(initialValue: defaults.bool(forKey: "shotTooYoung"))
        #endif
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var visible: [OnboardingQuestion] { questions.filter { $0.isVisible(answers) } }
    private var current: OnboardingQuestion? { visible.indices.contains(index) ? visible[index] : nil }
    private var steps: Int { PlateAnswers.stepCount(questions, answers: answers, index: index) }
    private var isLast: Bool { index == visible.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            header.readableWidth()
            if isTooYoung, let age = core.config.minimumAge {
                tooYoung(age).readableWidth()
            } else if let question = current {
                page(question)
            }
        }
        .background(Gruen.page.ignoresSafeArea())
    }

    // MARK: Kopf

    private var header: some View {
        HStack(spacing: 14) {
            Button {
                Haptics.tap()
                if isTooYoung { changeBirthYear() } else { move(to: index - 1) }
            } label: {
                RoundSymbol(systemImage: "chevron.left")
            }
            .buttonStyle(.plain)
            .opacity(index > 0 ? 1 : 0)
            .disabled(index == 0)
            .accessibilityLabel(T("q.back"))
            HStack(spacing: 5) {
                ForEach(0..<steps, id: \.self) { step in
                    Capsule().fill(step <= index ? Gruen.ink : Gruen.line).frame(height: 4)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("q.progress", index + 1, steps))
            // Gleicht den Zurück-Knopf aus, damit der Fortschritt mittig steht.
            Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
        }
        .padding(.horizontal, Gruen.margin)
        .padding(.top, 4)
    }

    // MARK: Altersgrenze

    /// Dieselben Worte wie im Kern, gesetzt wie jede andere Seite. Weiter geht es nur mit einem anderen Geburtsjahr.
    private func tooYoung(_ age: Int) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                PageTitle(String(format: CoreText.current("age.blocked.title"), age))
                Text(CoreText.current("age.blocked.body"))
                    .foregroundStyle(Gruen.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 24)
            .padding(.bottom, Gruen.tail)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar {
                Button(CoreText.current("age.blocked.back"), action: changeBirthYear).buttonStyle(PlateButtonStyle())
            }
        }
    }

    private func changeBirthYear() {
        withAnimation { isTooYoung = false }
    }

    // MARK: Seite

    private func page(_ question: OnboardingQuestion) -> some View {
        ScrollViewReader { scroller in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    plate(question).padding(.top, 8).id("top")
                    VStack(alignment: .leading, spacing: 0) {
                        texts(question)
                        content(question).padding(.top, 14)
                        // Größte Schrift: Der Preis steht unter den Antworten, sonst bliebe über dem Knopf kein Platz für die Frage.
                        if isLarge, isLast, !core.purchases.hasAccess { priceNote.padding(.top, 20) }
                    }
                    .padding(.top, isLarge ? 20 : 8)
                    .id(question.id)
                    .transition(.opacity)
                }
                .padding(.horizontal, Gruen.margin)
                .padding(.bottom, Gruen.tail)
                .readableWidth()
            }
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: index) { _, _ in scroller.scrollTo("top", anchor: .top) }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer(question) }
    }

    private func texts(_ question: OnboardingQuestion) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(question.title)
                .font(.title.weight(.semibold))
                .tracking(-0.5)
                .foregroundStyle(Gruen.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let subtitle = question.subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Gruen.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func plate(_ question: OnboardingQuestion) -> some View {
        let answers = PlateAnswers.given(self.answers, upTo: index, in: visible)
        let targets = NutrientTargets.make(from: answers, now: AppClock.now)
        let fields = PlateAnswers.fields(answers, targets: targets)
        let known = PlateAnswers.known(answers)
        let numbers = known.filter { (fields[$0]?.level ?? 0) == 0 }
        let view = PlateView(radius: isLarge ? 74 : Self.plateRadius, fields: fields, motifs: PlateAnswers.motifs(answers, targets: targets), gap: 4,
                             outlined: PlateAnswers.focus(question.id),
                             words: words(fields, known: known, targets: targets))
        Group {
            if isLarge {
                view.frame(maxWidth: .infinity)
            } else {
                NamedPlate(plate: view, nameFont: .subheadline.weight(.semibold))
                    .overlay(alignment: .top) {
                        TargetNumbers(targets: targets, visible: numbers, radius: Self.plateRadius).padding(.top, 26)
                    }
            }
        }
        .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.85), value: answers)
    }

    /// Worte je Feld für VoiceOver.
    private func words(_ fields: [Nutrient: PlateField], known: Set<Nutrient>, targets: NutrientTargets) -> [Nutrient: String] {
        var out: [Nutrient: String] = [:]
        for nutrient in Nutrient.allCases {
            if (fields[nutrient]?.level ?? 0) > 0 {
                out[nutrient] = T("plate.legend.own")
            } else if known.contains(nutrient) {
                out[nutrient] = nutrient.format(targets.daily[nutrient])
            } else {
                out[nutrient] = T("light.empty")
            }
        }
        return out
    }

    // MARK: Antworten

    @ViewBuilder
    private func content(_ question: OnboardingQuestion) -> some View {
        switch question.kind {
        case .choice(let options):
            rows(options, chosen: [answers[question.id] ?? ""]) { option in
                choose(option, for: question)
            }
        case .multiChoice(let options):
            rows(options, chosen: answers.list(question.id)) { option in
                Haptics.tick()
                let ids = PlateAnswers.toggled(option, in: options, chosen: answers.list(question.id))
                answers[question.id] = ids.isEmpty ? nil : ids.joined(separator: ",")
            }
        case .number(let unit, let range, let step, let defaultValue):
            WeightInput(value: numberBinding(question.id, fallback: defaultValue(answers)), unit: unit, range: range, step: step)
                .onAppear {
                    guard answers[question.id] == nil else { return }
                    let start = min(max(defaultValue(answers), range.lowerBound), range.upperBound)
                    answers[question.id] = String(Int(start.rounded()))
                }
        case .birthYear:
            birthWheel(question)
        case .info(_, let bullets):
            facts(bullets)
        case .showcase:
            EmptyView()
        }
    }

    private func rows(_ options: [OnboardingOption], chosen: [String], onTap: @escaping (OnboardingOption) -> Void) -> some View {
        VStack(spacing: 0) {
            ForEach(options) { option in
                let isOn = chosen.contains(option.id)
                Button { onTap(option) } label: {
                    HStack(spacing: 12) {
                        RowText(title: option.title, detail: option.subtitle ?? "")
                        Spacer(minLength: 8)
                        CheckDot(on: isOn)
                    }
                    .padding(.vertical, 8)
                    .frame(minHeight: 58)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
                if option.id != options.last?.id { Rule() }
            }
        }
    }

    private func birthWheel(_ question: OnboardingQuestion) -> some View {
        let year = TextLanguage.calendar.component(.year, from: AppClock.now)
        let selection = Binding<Int?>(
            get: { answers.int(question.id) },
            set: { answers[question.id] = $0.map { String($0) } }
        )
        var years = Array((year - 90)...(year - 10))
        if let saved = answers.int(question.id), !years.contains(saved) { years.append(saved) }
        // Kein vorbelegtes Jahr: Erst ein gewähltes zählt als Antwort (Altersgrenze).
        return Picker(question.title, selection: selection) {
            Text(T("q.birth.choose")).tag(Int?.none)
            ForEach(years.sorted(by: >), id: \.self) { item in
                Text(String(item)).tag(Int?.some(item))
            }
        }
        .pickerStyle(.wheel)
        .frame(maxWidth: .infinity)
    }

    private func facts(_ bullets: [String]) -> some View {
        VStack(spacing: 0) {
            ForEach(bullets, id: \.self) { bullet in
                Text(bullet)
                    .foregroundStyle(Gruen.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)
                if bullet != bullets.last { Rule() }
            }
        }
    }

    private func numberBinding(_ id: String, fallback: Double) -> Binding<Double> {
        Binding(
            get: { answers.double(id) ?? fallback },
            set: { answers[id] = String(Int($0.rounded())) }
        )
    }

    // MARK: Fuß

    @ViewBuilder
    private func footer(_ question: OnboardingQuestion) -> some View {
        if case .choice = question.kind {
            EmptyView()
        } else {
            BottomBar {
                VStack(spacing: 8) {
                    // Der Preis steht schon hier, nicht erst nach dem Fragebogen (Messlatte A2).
                    if isLast, !isLarge, !core.purchases.hasAccess { priceNote.multilineTextAlignment(.center) }
                    Button(T(isLast ? "q.finish" : "welcome.next")) { next(from: question.id) }
                        .buttonStyle(PlateButtonStyle())
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .disabled(isMissing(question))
                        .accessibilityHint(isMissing(question) ? T("q.missing") : "")
                }
            }
        }
    }

    private var priceNote: some View {
        Text(priceHint)
            .font(.footnote)
            .foregroundStyle(Gruen.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func isMissing(_ question: OnboardingQuestion) -> Bool {
        if case .info = question.kind { return false }
        return answers[question.id] == nil
    }

    private var priceHint: String {
        let free = core.gate.freeScans
        let purchases = core.purchases
        if let yearly = purchases.yearly {
            return priceText(yearly.textPrice, trial: purchases.trialDays(for: yearly), free: free)
        }
        #if DEBUG
        // Bildschirmfotos: Im Simulator liefert Apple keinen Preis, dann steht der geplante da.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let sample = purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR"))
            return priceText(sample, trial: purchases.config.trialDays, free: free)
        }
        #endif
        return T("q.price.unknown", free)
    }

    private func priceText(_ price: String, trial: Int, free: Int) -> String {
        let yearly = T("paywall.perYear", price)
        return trial > 0 ? T("q.price.trial", free, trial, yearly) : T("q.price", free, yearly)
    }

    // MARK: Weiter

    private func choose(_ option: OnboardingOption, for question: OnboardingQuestion) {
        Haptics.tick()
        answers[question.id] = option.id
        // Kurz stehen lassen: Man sieht, wie die Antwort das Feld füllt.
        let wait = PlateAnswers.focus(question.id).isEmpty ? 0.28 : 0.6
        DispatchQueue.main.asyncAfter(deadline: .now() + wait) { next(from: question.id) }
    }

    /// `id` schützt vor doppeltem Weiterspringen, wenn eine Antwort schnell zweimal angetippt wird.
    private func next(from id: String) {
        guard let question = current, question.id == id, !isMissing(question) else { return }
        if case .birthYear = question.kind, isBelowAge(question) {
            withAnimation { isTooYoung = true }
            return
        }
        // Nach jeder Frage speichern: Wer die App zwischendurch schließt, fängt nicht von vorn an.
        OnboardingStore.save(answers)
        if index + 1 < visible.count {
            move(to: index + 1)
        } else {
            UserDefaults.standard.set(0, forKey: Self.indexKey)
            onFinish(answers)
        }
    }

    private func isBelowAge(_ question: OnboardingQuestion) -> Bool {
        guard let age = core.config.minimumAge, let year = answers.int(question.id) else { return false }
        return !AgeGate.isOldEnough(birthYear: year, minimumAge: age)
    }

    private func move(to new: Int) {
        guard new >= 0 else { return }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { index = new }
        UserDefaults.standard.set(new, forKey: Self.indexKey)
        if visible.indices.contains(new) { UserDefaults.standard.set(PlateAnswers.mark(new, id: visible[new].id), forKey: Self.markKey) }
    }
}

/// Große Zahl mit Plus, Minus und Regler; das Protein-Feld auf dem Teller zählt mit.
private struct WeightInput: View {
    @Binding var value: Double
    let unit: String
    let range: ClosedRange<Double>
    let step: Double

    var body: some View {
        VStack(spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(value.whole).font(.system(size: 56)).monospacedDigit().foregroundStyle(Gruen.ink)
                Text(unit).font(.title3).foregroundStyle(Gruen.mute)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            HStack(spacing: 16) {
                button("minus", by: -step)
                // Ohne `step`: Sonst zeichnet iOS 165 Teilstriche, die als graue Linie unter dem Regler kleben. Gerundet wird beim Speichern.
                Slider(value: $value, in: range) { Text(unit) }.tint(Gruen.ink)
                    .accessibilityAdjustableAction { direction in
                        let delta = direction == .increment ? step : -step
                        value = min(max(value + delta, range.lowerBound), range.upperBound)
                    }
                button("plus", by: step)
            }
        }
    }

    private func button(_ symbol: String, by delta: Double) -> some View {
        Button {
            Haptics.tick()
            value = min(max(value + delta, range.lowerBound), range.upperBound)
        } label: {
            RoundSymbol(systemImage: symbol)
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(T(delta < 0 ? "q.less" : "q.more"))
    }
}
