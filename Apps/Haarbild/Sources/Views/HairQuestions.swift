import SwiftUI
import PhotoCore

/// Der Fragebogen: eine Frage je Seite. Wo es um eine Stelle am Kopf geht, wählt man sie am Bild, in denselben Streifen,
/// die später jeden Check zeigen. Fragen, Reihenfolge und Schutz (ab 18) sind die aus `AppRecipe.questions` und dem Kern.
struct HairQuestions: View {
    let questions: [OnboardingQuestion]
    let onFinish: (OnboardingAnswers) -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Gleicher Schlüssel wie im Kern, damit „Fragen neu beantworten“ und „Alle Daten löschen“ auch den Stand löschen.
    private static let indexKey = "core.onboarding.index"
    @State private var answers: OnboardingAnswers
    @State private var index: Int
    @State private var isTooYoung = false

    init(questions: [OnboardingQuestion], onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.questions = questions
        self.onFinish = onFinish
        let saved = OnboardingStore.load()
        _answers = State(initialValue: saved)
        // Bildschirmfotos: `-shotQuestion 1` beginnt bei der zweiten Frage. Sonst geht es dort weiter, wo man war.
        let shot = UserDefaults.standard.integer(forKey: "shotQuestion")
        let start = shot > 0 ? shot : UserDefaults.standard.integer(forKey: Self.indexKey)
        let count = questions.filter { $0.isVisible(saved) }.count
        _index = State(initialValue: min(max(start, 0), max(count - 1, 0)))
    }

    private var visible: [OnboardingQuestion] { questions.filter { $0.isVisible(answers) } }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            if isTooYoung, let age = core.config.minimumAge {
                AgeBlockedView(minimumAge: age) { isTooYoung = false }
            } else if visible.indices.contains(index) {
                header
                page(visible[index])
                    .id(visible[index].id)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: index)
        .inkPage()
        .tint(Ink.text)
    }

    private var header: some View {
        ZStack {
            Text(String(format: CoreText.current("onboarding.counter"), index + 1, visible.count))
                .font(.subheadline)
                .foregroundStyle(Ink.muted)
                .monospacedDigit()
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            HStack {
                if index > 0 {
                    Button { index -= 1 } label: { RoundIcon(symbol: "chevron.left") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(CoreText.current("common.back"))
                        .accessibilityIdentifier("question.back")
                }
                Spacer()
            }
        }
        .frame(minHeight: 44)
        .padding(.horizontal, Ink.margin)
        .padding(.top, 8)
    }

    private func page(_ question: OnboardingQuestion) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(question.title).headline()
                        if let subtitle = question.subtitle {
                            Text(subtitle).font(.body).foregroundStyle(Ink.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, Ink.margin)
                    content(question).padding(.top, 24)
                    if isLarge { footer(question) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            if !isLarge { footer(question) }
        }
    }

    // MARK: Antworten

    @ViewBuilder private func content(_ question: OnboardingQuestion) -> some View {
        switch question.kind {
        case .choice(let options):
            if question.id == "concern" {
                PlaceChoice(options: options, selected: answers[question.id]) { choose($0, for: question) }
            } else {
                rows(options, question: question, multiple: false)
            }
        case .multiChoice(let options):
            rows(options, question: question, multiple: true)
        case .number(let unit, let range, let step, let defaultValue):
            NumberStepper(value: answers.double(question.id) ?? defaultValue(answers), unit: unit, range: range, step: step) {
                answers[question.id] = String(Int($0))
            }
            .onAppear {
                if answers[question.id] == nil { answers[question.id] = String(Int(defaultValue(answers))) }
            }
        case .birthYear:
            yearPicker(question)
        case .info, .showcase:
            EmptyView()
        }
    }

    private func rows(_ options: [OnboardingOption], question: OnboardingQuestion, multiple: Bool) -> some View {
        let chosen = answers.list(question.id)
        return VStack(alignment: .leading, spacing: 0) {
            if multiple {
                Text(CoreText.current("onboarding.multiple")).font(.subheadline).foregroundStyle(Ink.muted).padding(.bottom, 10)
            }
            ForEach(options) { option in
                Button {
                    if multiple { toggle(option, in: options, for: question) } else { choose(option.id, for: question) }
                } label: {
                    AnswerRow(option: option, isOn: chosen.contains(option.id), multiple: multiple) {
                        if !isLarge { picture(question.id, option.id) }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(chosen.contains(option.id) ? .isSelected : [])
                .accessibilityIdentifier("answer.\(option.id)")
            }
            Hairline()
            if question.id == "sex", !isLarge {
                Text(T("q.examples")).font(.footnote).foregroundStyle(Ink.muted)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.top, 8)
            }
        }
        .padding(.horizontal, Ink.margin)
    }

    /// Bild rechts neben einer Antwort, nur wo es sie erklärt: Stellen am Kopf, Dauer oder Haarform.
    @ViewBuilder private func picture(_ question: String, _ option: String) -> some View {
        switch question {
        case "sex": PatternStrips(lit: Self.pattern(option))
        case "onset": if let length = Self.onsetLength[option] { SinceStrips(length: length) }
        case "hairType": StrandShape(kind: option).stroke(Ink.text, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                .frame(width: 72, height: 30).accessibilityHidden(true)
        default: EmptyView()
        }
    }

    /// Wie weit die Antwort zurückreicht, in Feldern von sechs. „Weiß ich nicht genau“ hat kein Bild.
    private static let onsetLength = ["sudden": 1, "months": 3, "years": 6]

    /// Wo Haar je nach Skala meist zuerst lichter wird (Norwood: Ansatz und Wirbel, Ludwig: Oberkopf).
    private static func pattern(_ sex: String) -> Set<HairZone> {
        switch sex {
        case "male": return [.hairline, .crown]
        case "female": return [.top]
        default: return Set(HairZone.allCases)
        }
    }

    /// Kein vorbelegtes Jahr: Erst ein gewähltes zählt als Antwort, sonst führte „Weiter“ an der Altersgrenze vorbei.
    private func yearPicker(_ question: OnboardingQuestion) -> some View {
        let thisYear = Calendar.current.component(.year, from: .now)
        return Picker(question.title, selection: Binding<Int?>(
            get: { answers.int(question.id) },
            set: { answers[question.id] = $0.map(String.init) }
        )) {
            Text(CoreText.current("onboarding.birthYear.choose")).tag(Int?.none)
            ForEach(Array((thisYear - 90...thisYear - 10).reversed()), id: \.self) { year in
                Text(String(year)).tag(Int?.some(year))
            }
        }
        .pickerStyle(.wheel)
        .frame(maxWidth: .infinity)
        .accessibilityIdentifier("answer.birthYear")
    }

    // MARK: Weiter

    private func footer(_ question: OnboardingQuestion) -> some View {
        let isLast = index == visible.count - 1
        return VStack(spacing: 10) {
            if needsButton(question) {
                Button(isLast ? T("q.finish") : CoreText.current("common.continue")) { next(from: question.id) }
                    .buttonStyle(InkButton())
                    .disabled(answers[question.id] == nil)
                    .accessibilityHint(isBirthYear(question) && answers[question.id] == nil ? CoreText.current("onboarding.birthYear.hint") : "")
                    .accessibilityIdentifier("question.next")
            }
            if isLast, !core.purchases.hasAccess {
                Text(priceHint).font(.footnote).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, Ink.margin)
        .padding(.vertical, 12)
    }

    private func needsButton(_ question: OnboardingQuestion) -> Bool {
        if case .choice = question.kind { return false }
        return true
    }

    private func isBirthYear(_ question: OnboardingQuestion) -> Bool {
        if case .birthYear = question.kind { return true }
        return false
    }

    private func choose(_ id: String, for question: OnboardingQuestion) {
        answers[question.id] = id
        Haptics.tick()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { next(from: question.id) }
    }

    private func toggle(_ option: OnboardingOption, in options: [OnboardingOption], for question: OnboardingQuestion) {
        Haptics.tick()
        answers[question.id] = Self.toggled(option, in: options, chosen: answers.list(question.id))
    }

    /// „Noch nichts“ verdrängt alle anderen Antworten und umgekehrt. `nil` = nichts gewählt.
    static func toggled(_ option: OnboardingOption, in options: [OnboardingOption], chosen: [String]) -> String? {
        var ids = chosen
        if option.isExclusive {
            ids = ids == [option.id] ? [] : [option.id]
        } else {
            let exclusive = Set(options.filter(\.isExclusive).map(\.id))
            ids.removeAll { exclusive.contains($0) }
            if let position = ids.firstIndex(of: option.id) { ids.remove(at: position) } else { ids.append(option.id) }
        }
        return ids.isEmpty ? nil : ids.joined(separator: ",")
    }

    /// `id` schützt vor doppeltem Weiterspringen bei schnellem Doppeltippen.
    private func next(from id: String) {
        guard visible.indices.contains(index), visible[index].id == id, answers[id] != nil else { return }
        if isBirthYear(visible[index]) {
            guard let year = answers.int(id) else { return }
            if let age = core.config.minimumAge, !AgeGate.isOldEnough(birthYear: year, minimumAge: age) {
                isTooYoung = true
                return
            }
        }
        OnboardingStore.save(answers)
        if index + 1 < visible.count {
            index += 1
            UserDefaults.standard.set(index, forKey: Self.indexKey)
        } else {
            UserDefaults.standard.set(0, forKey: Self.indexKey)
            onFinish(answers)
        }
    }

    // MARK: Preis

    /// Der Preis steht schon hier, nicht erst nach dem Fragebogen; Wortlaut wie im Kern.
    private var priceHint: String {
        let free = core.gate.freeScans
        let purchases = core.purchases
        if let product = purchases.yearly ?? purchases.monthly {
            let period = CoreText.current(product.id == purchases.config.yearlyID ? "period.year" : "period.month")
            return Self.priceText(free: free, price: product.displayPrice, period: period, trial: purchases.trialDays(for: product))
        }
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let sample = purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLang.locale))
            return Self.priceText(free: free, price: sample, period: CoreText.current("period.year"), trial: purchases.config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), free)
    }

    private static func priceText(free: Int, price: String, period: String, trial: Int) -> String {
        if trial > 0 { return String(format: CoreText.current("onboarding.price.trial"), free, price, period, trial) }
        return String(format: CoreText.current("onboarding.price"), free, price, period)
    }
}

/// „Was beschäftigt dich?“: Drei Stellen wählt man am Foto, die übrigen Antworten stehen als Zeilen darunter.
private struct PlaceChoice: View {
    let options: [OnboardingOption]
    let selected: String?
    let onChoose: (String) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private static func zone(_ id: String) -> HairZone? {
        switch id {
        case "temples": return .hairline
        case "top": return .top
        case "crown": return .crown
        default: return nil
        }
    }

    /// Worauf die Auswertung bei den übrigen Antworten achtet; „Nur Pflege“ meint keine Stelle.
    private static func places(_ id: String) -> Set<HairZone>? {
        switch id {
        case "part": return [.top]
        case "general": return Set(HairZone.allCases)
        default: return nil
        }
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let places = isLarge ? [] : options.filter { Self.zone($0.id) != nil }
        let others = isLarge ? options : options.filter { Self.zone($0.id) == nil }
        VStack(alignment: .leading, spacing: 0) {
            if !places.isEmpty {
                HStack(alignment: .top, spacing: 2) {
                    ForEach(places) { place($0, isFirst: $0.id == places.first?.id) }
                }
                .overlay(alignment: .topTrailing) {
                    ExampleTag().padding(.trailing, Ink.margin).padding(.top, 12).allowsHitTesting(false)
                }
                .padding(.bottom, 20)
            }
            VStack(spacing: 0) {
                ForEach(others) { option in
                    Button { onChoose(option.id) } label: {
                        AnswerRow(option: option, isOn: selected == option.id, multiple: false) {
                            if !isLarge, let lit = Self.places(option.id) { PatternStrips(lit: lit) }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected == option.id ? .isSelected : [])
                    .accessibilityIdentifier("answer.\(option.id)")
                }
                Hairline()
            }
            .padding(.horizontal, Ink.margin)
        }
    }

    /// Zwei Wörter stehen untereinander, sonst trennt das System in der schmalen Spalte mitten im Wort („Lichter Ober-kopf“).
    private static func twoLines(_ title: String) -> String {
        let words = title.split(separator: " ")
        return words.count == 2 ? words.joined(separator: "\n") : title
    }

    private func place(_ option: OnboardingOption, isFirst: Bool) -> some View {
        let zone = Self.zone(option.id) ?? .hairline
        return Button { onChoose(option.id) } label: {
            VStack(alignment: .leading, spacing: 9) {
                CropPhoto(image: DemoArt.question(zone), crop: zone.strip)
                    .frame(height: 232)
                    .overlay {
                        if selected == option.id { Rectangle().strokeBorder(Ink.text, lineWidth: 4) }
                    }
                Text(Self.twoLines(option.title))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Ink.text)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .padding(.leading, isFirst ? Ink.margin : 8)
                    .padding(.trailing, 6)
                    .frame(maxWidth: .infinity, minHeight: 40, alignment: .topLeading)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(option.title)
        .accessibilityHint(option.subtitle ?? "")
        .accessibilityAddTraits(selected == option.id ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("answer.\(option.id)")
    }
}

/// Eine Antwort als Zeile, rechts auf Wunsch ein Bild.
private struct AnswerRow<Picture: View>: View {
    let option: OnboardingOption
    let isOn: Bool
    let multiple: Bool
    @ViewBuilder let picture: () -> Picture

    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.title).font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                    if let subtitle = option.subtitle {
                        Text(subtitle).font(.subheadline).foregroundStyle(Ink.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if multiple {
                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle").font(.title2)
                        .foregroundStyle(isOn ? Ink.text : Ink.quiet)
                } else if isOn {
                    Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Ink.text)
                }
                picture()
            }
            .padding(.vertical, 12)
            .frame(minHeight: 60)
            .contentShape(Rectangle())
        }
    }
}

/// Die drei Bereiche in fester Reihenfolge (Ansatz, Oberkopf, Wirbel). Nur die genannten zeigen ein Foto.
private struct PatternStrips: View {
    let lit: Set<HairZone>

    var body: some View {
        HStack(spacing: 2) {
            ForEach(HairZone.allCases) { zone in
                Group {
                    if lit.contains(zone) {
                        CropPhoto(image: DemoArt.question(zone), crop: zone.strip)
                    } else {
                        Ink.slot
                    }
                }
                .frame(width: 26, height: 48)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Dauer bis heute: rechts steht heute, gefüllt ist die Zeit, seit der man es bemerkt.
private struct SinceStrips: View {
    let length: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<6, id: \.self) { index in
                Rectangle().fill(index >= 6 - length ? Ink.text : Ink.line).frame(width: 11, height: 28)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Drei Strähnen in der Form der Antwort: glatt, wellig, lockig oder kraus.
private struct StrandShape: Shape {
    let kind: String

    private var form: (height: CGFloat, waves: CGFloat) {
        switch kind {
        case "wavy": return (0.10, 1.5)
        case "curly": return (0.16, 4)
        case "coily": return (0.13, 9)
        default: return (0, 0)
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let form = self.form
        for strand in 0..<3 {
            let y = rect.minY + rect.height * (0.18 + 0.32 * CGFloat(strand))
            for step in 0...120 {
                let part = CGFloat(step) / 120
                let point = CGPoint(x: rect.minX + rect.width * part, y: y + rect.height * form.height * sin(part * form.waves * 2 * .pi))
                if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
        }
        return path
    }
}

/// Große Zahl mit Minus und Plus, darunter dieselbe Zahl als Tage einer Woche.
private struct NumberStepper: View {
    let value: Double
    let unit: String
    let range: ClosedRange<Double>
    let step: Double
    let onChange: (Double) -> Void

    var body: some View {
        VStack(spacing: 24) {
            controls
            WeekStrips(planned: 7, done: Int(value)).frame(height: 44).padding(.horizontal, Ink.margin)
        }
    }

    private var controls: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(Int(value))").font(.system(size: 64, weight: .semibold)).monospacedDigit().foregroundStyle(Ink.text)
                Text(unit).font(.body).foregroundStyle(Ink.muted)
            }
            Spacer(minLength: 0)
            button("minus", to: value - step)
            button("plus", to: value + step)
        }
        .padding(.horizontal, Ink.margin)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Int(value)) \(unit)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: set(value + step)
            case .decrement: set(value - step)
            @unknown default: break
            }
        }
    }

    private func set(_ next: Double) {
        guard range.contains(next) else { return }
        Haptics.tick()
        onChange(next)
    }

    private func button(_ symbol: String, to next: Double) -> some View {
        Button { set(next) } label: {
            Image(systemName: symbol).font(.title3.weight(.semibold)).foregroundStyle(Ink.text)
                .frame(width: 56, height: 56)
                .background(Ink.soft, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!range.contains(next))
        .opacity(range.contains(next) ? 1 : 0.4)
    }
}
