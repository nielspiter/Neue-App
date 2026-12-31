import SwiftUI

/// Fragebogen: eine Frage pro Bildschirm, Fortschrittsbalken, große Antwort-Knöpfe.
public struct OnboardingFlow: View {
    @Environment(\.theme) private var theme
    let questions: [OnboardingQuestion]
    let minimumAge: Int?
    let finishTitle: String?
    let onFinish: (OnboardingAnswers) -> Void

    @State private var answers: OnboardingAnswers
    @State private var index: Int
    @State private var forward = true
    @State private var blockedByAge = false
    @Environment(CoreServices.self) private var core: CoreServices?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// - Parameter finishTitle: Beschriftung des letzten Knopfs; `nil` = "Meinen Plan erstellen".
    public init(questions: [OnboardingQuestion], minimumAge: Int?, initial: OnboardingAnswers = OnboardingAnswers(), finishTitle: String? = nil, onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.questions = questions
        self.minimumAge = minimumAge
        self.finishTitle = finishTitle
        self.onFinish = onFinish
        _answers = State(initialValue: initial)
        // Nur für automatische Bildschirmfotos: `-shotQuestion 2` beginnt bei der dritten Frage.
        // Sonst dort weitermachen, wo der Nutzer beim letzten Mal war (Antworten werden nach jeder Frage gespeichert).
        let shot = UserDefaults.standard.integer(forKey: "shotQuestion")
        let start = shot > 0 ? shot : OnboardingStore.savedIndex
        let visibleCount = questions.filter { $0.isVisible(initial) }.count
        _index = State(initialValue: min(max(start, 0), max(visibleCount - 1, 0)))
    }

    private var visible: [OnboardingQuestion] { questions.filter { $0.isVisible(answers) } }
    private var current: OnboardingQuestion? { visible.indices.contains(index) ? visible[index] : nil }

    public var body: some View {
        VStack(spacing: 0) {
            // Auf dem iPad bleibt alles in einer lesbaren Spalte in der Mitte.
            header.readableWidth()
            if blockedByAge, let minimumAge {
                AgeBlockedView(minimumAge: minimumAge) {
                    withAnimation { blockedByAge = false }
                }
                .readableWidth()
            } else if let question = current {
                QuestionPage(question: question, answers: $answers, note: typeSize.isAccessibilitySize ? shownPriceHint : nil,
                             onAutoAdvance: { next(from: question.id) })
                    .readableWidth()
                    .id(question.id)
                    .transition(.asymmetric(
                        insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                        removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)
                    ))
                footer(for: question).readableWidth()
            }
        }
        .screenBackground()
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: index)
    }

    private var header: some View {
        let size: CGFloat = theme.onboardingAligned ? 44 : 40
        return HStack(spacing: 14) {
            if Self.reservesBack(index: index, isAligned: theme.onboardingAligned) {
                Button {
                    Haptics.tap()
                    forward = false
                    if index > 0 { index -= 1 }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        // Der Kreis wächst nicht mit, der Pfeil darf nicht herausragen.
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .frame(width: size, height: size)
                        .background(Color.cardBackground, in: Circle())
                }
                .opacity(index > 0 && !blockedByAge ? 1 : 0)
                .disabled(index == 0 || blockedByAge)
                .accessibilityLabel(L("common.back"))
            }

            progressIndicator
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(L("onboarding.progress"))
                .accessibilityValue("\(Int(progress * 100)) %")

            if theme.layout.onboardingProgress == .counter {
                // Gleicht den Zurück-Knopf aus, damit der Zähler mittig steht.
                Color.clear.frame(width: 40, height: 40)
            }
        }
        .frame(minHeight: size)
        .padding(.horizontal, 20)
        .padding(.top, theme.onboardingAligned ? 6 : 12)
        .padding(.bottom, theme.onboardingAligned ? 6 : 4)
        .tint(.primary)
    }

    /// Ob im Kopf Platz für den Zurück-Knopf bleibt. Ohne `Theme.onboardingAligned` immer, wie bisher.
    static func reservesBack(index: Int, isAligned: Bool) -> Bool { index > 0 || !isAligned }

    @ViewBuilder
    private var progressIndicator: some View {
        switch theme.layout.onboardingProgress {
        case .bar:
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.15))
                    Capsule().fill(theme.gradient)
                        .frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: 8)
        case .segments:
            HStack(spacing: 5) {
                ForEach(0..<max(visible.count + theme.onboardingExtraSteps, 1), id: \.self) { step in
                    Capsule()
                        .fill(step <= index ? AnyShapeStyle(theme.onboardingStepColor ?? theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.18)))
                        .frame(height: 5)
                }
            }
        case .counter:
            Text(L("onboarding.counter", min(index + 1, max(visible.count, 1)), max(visible.count, 1)))
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .frame(maxWidth: .infinity)
                .contentTransition(.numericText())
        }
    }

    private var progress: Double { Self.progress(index: index, questions: visible.count, extra: theme.onboardingExtraSteps) }

    /// Anteil der schon erreichten Seiten. `extra` = Seiten der App nach dem Fragebogen, sonst 0.
    static func progress(index: Int, questions: Int, extra: Int) -> Double {
        guard questions > 0 else { return 0 }
        return Double(index + 1) / Double(questions + max(extra, 0))
    }

    @ViewBuilder
    private func footer(for question: OnboardingQuestion) -> some View {
        let hideButton: Bool = { if case .choice = question.kind { return true } else { return false } }()
        VStack {
            // Der kleine Satz der Begrüßung (z. B. „3 Korrekturen gratis, kein Konto") steht fest über dem Knopf,
            // nicht unten im Scrollbereich.
            if case .showcase(_, _, let footnote?) = question.kind, !typeSize.isAccessibilitySize {
                Text(footnote)
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 6)
            }
            if !hideButton {
                Button(index == visible.count - 1 ? (finishTitle ?? L("onboarding.finish")) : L("common.continue")) {
                    next(from: question.id)
                }
                .buttonStyle(.primary)
                .disabled(question.needsAnswer && answers[question.id] == nil)
                // Gesperrt beim Geburtsjahr: VoiceOver sagt, warum.
                .accessibilityHint(isBirthYear(question) && answers[question.id] == nil ? L("onboarding.birthYear.hint") : "")
            }
            if question.isSkippable, question.needsAnswer, !isBirthYear(question), answers[question.id] == nil {
                Button(L("onboarding.skip")) { next(from: question.id) }
                    .font(theme.font(.subheadline, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(minHeight: 44)
            }
            // Der Preis wird schon hier genannt, nicht erst nach dem Fragebogen (Messlatte A2).
            // Bei sehr großer Schrift steht der Satz am Ende der Seite: Fest darunter ließe er keinen Platz für die Antworten.
            if !typeSize.isAccessibilitySize, let hint = shownPriceHint {
                Text(hint)
                    .font(theme.text(.caption))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, hideButton ? 0 : 6)
            }
        }
        .padding(.horizontal, theme.onboardingAligned ? 20 : 24)
        .padding(.bottom, 16)
        .frame(minHeight: hideButton ? 16 : 80)
    }

    /// Das Geburtsjahr (Altersgrenze) lässt sich nie überspringen.
    private func isBirthYear(_ question: OnboardingQuestion) -> Bool {
        if case .birthYear = question.kind { return true }
        return false
    }

    /// Der Preissatz der letzten Seite; `nil` = hier steht keiner.
    private var shownPriceHint: String? {
        guard index == visible.count - 1, let core, !core.purchases.hasAccess else { return nil }
        return priceHint(core)
    }

    private func priceHint(_ core: CoreServices) -> String {
        let free = core.gate.freeScans
        // Automatische Bildschirmfotos zeigen überall denselben Beispielpreis wie die Bezahlseite, nicht den US-Preis des Simulators.
        #if DEBUG
        let isShot = UserDefaults.standard.object(forKey: "shotStage") != nil && !core.purchases.config.yearlyID.isEmpty
        #else
        let isShot = false
        #endif
        if !isShot, let product = core.purchases.yearly ?? core.purchases.monthly {
            // Gibt es Gratis-Tage, stehen sie mit im Satz (sonst wirkt das Angebot schlechter, als es ist).
            let trial = core.purchases.trialDays(for: product)
            // Ohne Gratis-Auswertungen steht kein Gratis-Zähler im Satz.
            if free == 0 {
                if trial > 0 { return L("onboarding.price.nofree.trial", product.textPrice, PlanOffer.periodName(product), trial) }
                return L("onboarding.price.nofree", product.textPrice, PlanOffer.periodName(product))
            }
            if trial > 0 { return L("onboarding.price.trial", free, product.textPrice, PlanOffer.periodName(product), trial) }
            return L("onboarding.price", free, product.textPrice, PlanOffer.periodName(product))
        }
        // Automatische Bildschirmfotos: Apple liefert im Simulator keinen Preis, dann den geplanten Beispielpreis zeigen,
        // damit prüfbar ist, dass der Preis schon hier steht.
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil, !core.purchases.config.yearlyID.isEmpty {
            let sample = core.purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(TextLanguage.numbers))
            let trial = core.purchases.config.trialDays
            if free == 0 {
                if trial > 0 { return L("onboarding.price.nofree.trial", sample, L("period.year"), trial) }
                return L("onboarding.price.nofree", sample, L("period.year"))
            }
            if trial > 0 { return L("onboarding.price.trial", free, sample, L("period.year"), trial) }
            return L("onboarding.price", free, sample, L("period.year"))
        }
        #endif
        return free == 0 ? L("onboarding.price.nofree.unknown") : L("onboarding.price.free", free)
    }

    /// `id` schützt vor doppeltem Weiterspringen, wenn eine Antwort schnell zweimal angetippt wird.
    private func next(from id: String) {
        guard let question = current, question.id == id else { return }
        Haptics.tap()
        // Ohne gewähltes Geburtsjahr geht es nie weiter (der Knopf ist dann ohnehin gesperrt).
        if case .birthYear = question.kind, answers.int(question.id) == nil { return }
        if case .birthYear = question.kind, let minimumAge, let year = answers.int(question.id),
           !AgeGate.isOldEnough(birthYear: year, minimumAge: minimumAge) {
            withAnimation { blockedByAge = true }
            return
        }
        forward = true
        // Nach jeder Frage speichern: Wer die App zwischendurch schließt, fängt nicht von vorn an.
        OnboardingStore.save(answers)
        if index + 1 < visible.count {
            index += 1
            OnboardingStore.savedIndex = index
        } else {
            OnboardingStore.savedIndex = 0
            onFinish(answers)
        }
    }
}

/// Inhalt einer einzelnen Frage.
struct QuestionPage: View {
    @Environment(\.theme) private var theme
    let question: OnboardingQuestion
    @Binding var answers: OnboardingAnswers
    /// Kleiner Satz am Ende der Seite, nur bei sehr großer Schrift.
    var note: String? = nil
    let onAutoAdvance: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var centered: Bool { theme.layout.onboardingCentered }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: centered ? .center : .leading, spacing: 10) {
                    Text(question.title)
                        .font(theme.heading(centered ? .title : .largeTitle))
                        .multilineTextAlignment(centered ? .center : .leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if let subtitle = question.subtitle {
                        Text(subtitle)
                            .font(theme.font(.body))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(centered ? .center : .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
                .padding(.top, 18)
                content
                if let note {
                    Text(note)
                        .font(theme.text(.caption))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, theme.onboardingAligned ? 20 : 24)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        // Sehr große Schrift: Die letzte Zeile läuft über dem festen Knopf weich aus, statt mitten im Wort abzubrechen.
        .mask {
            VStack(spacing: 0) {
                Rectangle()
                if typeSize.isAccessibilitySize {
                    LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: 20)
                }
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch question.kind {
        case .info(let systemImage, let bullets):
            InfoContent(systemImage: systemImage, bullets: bullets)
        case .showcase(let imageName, let lines, let footnote):
            // Der kleine Satz steht im Fuß der Seite über dem Weiter-Knopf (siehe `OnboardingFlow.footer`), nur bei sehr großer Schrift hier.
            ShowcaseContent(imageName: imageName, lines: lines, footnote: typeSize.isAccessibilitySize ? footnote : nil)
        case .choice(let options):
            optionContainer {
                ForEach(options) { option in
                    OptionButton(option: option, selected: answers[question.id] == option.id) {
                        answers[question.id] = option.id
                        Haptics.tick()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { onAutoAdvance() }
                    }
                }
            }
        case .multiChoice(let options):
            Label(L("onboarding.multiple"), systemImage: "checklist")
                .font(theme.font(.footnote, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
                .padding(.top, -8)
            optionContainer {
                ForEach(options) { option in
                    let selectedIDs = answers.list(question.id)
                    OptionButton(option: option, selected: selectedIDs.contains(option.id), multi: true) {
                        Haptics.tick()
                        var ids = selectedIDs
                        if option.isExclusive {
                            // Ausschließende Antwort: an- und abwählbar, verdrängt alle anderen.
                            ids = ids == [option.id] ? [] : [option.id]
                        } else {
                            let exclusive = Set(options.filter(\.isExclusive).map(\.id))
                            ids.removeAll { exclusive.contains($0) }
                            if let i = ids.firstIndex(of: option.id) { ids.remove(at: i) } else { ids.append(option.id) }
                        }
                        answers[question.id] = ids.isEmpty ? nil : ids.joined(separator: ",")
                    }
                }
            }
        case .number(let unit, let range, let step, let defaultValue):
            NumberInput(
                value: Binding(
                    get: { answers.double(question.id) ?? defaultValue(answers) },
                    set: { answers[question.id] = NumberInput.string($0, step: step) }
                ),
                unit: unit, range: range, step: step
            )
            .onAppear {
                if answers[question.id] == nil {
                    answers[question.id] = NumberInput.string(min(max(defaultValue(answers), range.lowerBound), range.upperBound), step: step)
                }
            }
        case .birthYear:
            // Kein vorbelegtes Jahr: Oben steht „Bitte wählen“ ohne Wert, und erst ein gewähltes Jahr zählt als Antwort.
            // So führt „Weiter“ ohne Eingabe nie an der Altersgrenze vorbei (Schutz). Eine schon gespeicherte Antwort
            // bleibt gewählt.
            Picker(question.title, selection: Binding<Int?>(
                get: { answers.int(question.id) },
                set: { answers[question.id] = BirthYearChoice.answer(for: $0) }
            )) {
                Text(L("onboarding.birthYear.choose")).tag(Int?.none)
                ForEach(BirthYearChoice.years(including: answers.int(question.id)), id: \.self) { year in
                    Text(String(year)).tag(Int?.some(year))
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
        }
    }
}

extension QuestionPage {
    /// Antworten als Zeilen oder als Kacheln in zwei Spalten.
    @ViewBuilder
    func optionContainer<Options: View>(@ViewBuilder _ options: () -> Options) -> some View {
        switch theme.layout.onboardingOptions {
        case .rows:
            VStack(spacing: 12) { options() }
        case .tiles:
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) { options() }
        }
    }
}

struct InfoContent: View {
    @Environment(\.theme) private var theme
    let systemImage: String
    let bullets: [String]
    @Environment(\.onboardingHero) private var hero
    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Group {
                if let hero { hero } else {
                    Image(systemName: systemImage)
                        .font(.system(size: 64, weight: .semibold))
                        .foregroundStyle(theme.gradient)
                }
            }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .scaleEffect(appeared ? 1 : 0.6)
                .opacity(appeared ? 1 : 0)
            ForEach(Array(bullets.enumerated()), id: \.offset) { offset, bullet in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(theme.accent)
                        .font(.title3)
                    Text(bullet).font(theme.font(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)
                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15 + Double(offset) * 0.12), value: appeared)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { appeared = true }
        }
    }
}

struct OptionButton: View {
    @Environment(\.theme) private var theme
    let option: OnboardingOption
    let selected: Bool
    var multi = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if theme.layout.onboardingOptions == .tiles { tile } else { row }
            }
            .foregroundStyle(selected ? theme.onAccent : .primary)
            .background {
                RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                    .fill(selected ? theme.actionFill : AnyShapeStyle(Color.cardBackground))
            }
            .overlay {
                if theme.surface == .outlined && !selected {
                    RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                        .strokeBorder(Color.secondary.opacity(0.22), lineWidth: 1)
                }
            }
            .shadow(color: .black.opacity(theme.surface == .elevated ? 0.07 : 0), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var tile: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: option.systemImage ?? "circle.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(selected ? theme.onAccent : theme.accent)
                    .frame(maxWidth: .infinity)
                    .opacity(option.systemImage == nil ? 0 : 1)
                    .frame(height: option.systemImage == nil ? 0 : 34)
                if multi {
                    Image(systemName: selected ? "checkmark.square.fill" : "square")
                        .font(.body)
                        .foregroundStyle(selected ? theme.onAccent : .secondary)
                }
            }
            Text(option.title)
                .font(theme.font(.subheadline, weight: .semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle = option.subtitle {
                Text(subtitle)
                    .font(theme.font(.caption))
                    .foregroundStyle(selected ? theme.onAccent.opacity(0.85) : .secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, minHeight: 104)
    }

    private var row: some View {
            HStack(spacing: 14) {
                if let systemImage = option.systemImage {
                    Image(systemName: systemImage)
                        .font(.title3.weight(.semibold))
                        .frame(width: 30)
                        .foregroundStyle(selected ? theme.onAccent : theme.accent)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(option.title).font(theme.font(.headline, weight: .semibold))
                    if let subtitle = option.subtitle {
                        Text(subtitle)
                            .font(theme.font(.subheadline))
                            .foregroundStyle(selected ? theme.onAccent.opacity(0.85) : .secondary)
                    }
                }
                Spacer(minLength: 0)
                if multi {
                    Image(systemName: selected ? "checkmark.square.fill" : "square")
                        .font(.title3)
                        .foregroundStyle(selected ? theme.onAccent : .secondary)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Große Zahl mit Plus/Minus und Schieberegler.
struct NumberInput: View {
    @Environment(\.theme) private var theme
    @Binding var value: Double
    let unit: String
    let range: ClosedRange<Double>
    let step: Double

    static func string(_ value: Double, step: Double) -> String {
        step < 1 ? String(format: "%.1f", value) : String(Int(value.rounded()))
    }

    var body: some View {
        VStack(spacing: 22) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(display)
                    .font(.system(size: 64, weight: .bold, design: theme.fontDesign))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: value))
                Text(unit).font(theme.font(.title2, weight: .semibold)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 12)

            HStack(spacing: 18) {
                stepButton("minus") { change(-step) }
                Slider(value: Binding(get: { value }, set: { value = ($0 / step).rounded() * step }), in: range)
                    .tint(theme.accent)
                stepButton("plus") { change(step) }
            }
        }
    }

    private var display: String {
        step < 1 ? value.formatted(.number.precision(.fractionLength(1)).locale(TextLanguage.numbers)) : value.formatted(.number.precision(.fractionLength(0)).locale(TextLanguage.numbers))
    }

    private func change(_ delta: Double) {
        Haptics.tick()
        withAnimation(.snappy) { value = min(max(value + delta, range.lowerBound), range.upperBound) }
    }

    private func stepButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title3.weight(.bold))
                .frame(width: 48, height: 48)
                .background(theme.accent.opacity(0.12), in: Circle())
                .foregroundStyle(theme.accent)
        }
        .buttonRepeatBehavior(.enabled)
    }
}

/// Begrüßung mit echtem Beispiel: Foto, darunter die Ergebniszeilen wie in der App.
struct ShowcaseContent: View {
    @Environment(\.theme) private var theme
    let imageName: String
    let lines: [ShowcaseLine]
    let footnote: String?

    private var image: UIImage? {
        if let image = UIImage(named: imageName) { return image }
        let file = imageName as NSString
        let type = file.pathExtension.isEmpty ? "jpg" : file.pathExtension
        guard let path = Bundle.main.path(forResource: file.deletingPathExtension, ofType: type) else { return nil }
        return UIImage(contentsOfFile: path)
    }

    /// Das Foto nimmt etwa ein Fünftel der Bildschirmhöhe ein (und bei mehr als zwei Zeilen etwas weniger), damit
    /// Zeilen und kleiner Satz auf üblichen iPhones ohne Scrollen über dem Weiter-Knopf Platz haben.
    private var imageHeight: CGFloat {
        let share: CGFloat = lines.count > 2 ? 0.18 : 0.22
        // Fensterhöhe statt Bildschirmhöhe: stimmt auch in Split View auf dem iPad.
        return min(220, max(130, ReadableLayout.windowHeight * share))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(spacing: 0) {
                if let image {
                    // Das Bild liegt als Auflage auf einer festen Fläche. Sonst setzt ein breites Bild seine
                    // eigene Breite durch und schiebt die ganze Seite über den Bildschirmrand.
                    Color.clear
                        .frame(height: imageHeight)
                        .frame(maxWidth: .infinity)
                        .overlay {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                        }
                        .clipped()
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                        if index > 0 { Divider() }
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Image(systemName: line.systemImage ?? "checkmark.circle.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(theme.accent)
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(line.title)
                                    .font(theme.font(.headline, weight: .semibold))
                                    .fixedSize(horizontal: false, vertical: true)
                                if let detail = line.detail {
                                    Text(detail)
                                        .font(theme.font(.subheadline))
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 10)
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
            .cardSurface()
            .clipShape(RoundedRectangle(cornerRadius: min(theme.cornerRadius, 24), style: .continuous))
            if let footnote {
                Text(footnote)
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Auswahl des Geburtsjahrs im Fragebogen (Altersgrenze). Reine Regeln, damit sie ohne Oberfläche testbar sind.
enum BirthYearChoice {
    /// Wählbare Jahre, neuestes zuerst (wie bisher: vor 10 bis vor 90 Jahren).
    /// `including`: ein schon gespeichertes Jahr außerhalb dieser Spanne (z. B. später im Profil geändert) wird mit
    /// angeboten, damit das Rad die gespeicherte Antwort zeigt statt „Bitte wählen“.
    static func years(including saved: Int? = nil, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Int] {
        let thisYear = calendar.component(.year, from: now)
        var years = Array(thisYear - 90...thisYear - 10)
        if let saved, !years.contains(saved) { years.append(saved) }
        return years.sorted(by: >)
    }

    /// Gespeicherte Antwort zu einer Auswahl: „Bitte wählen“ (`nil`) ist keine Antwort.
    static func answer(for year: Int?) -> String? {
        year.map(String.init)
    }
}
