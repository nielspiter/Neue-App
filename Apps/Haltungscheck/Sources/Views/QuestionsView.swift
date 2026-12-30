import SwiftUI
import StoreKit
import PhotoCore

/// Fragebogen: eine Frage je Seite, darunter die Antworten als große Felder; bei den Trainingstagen füllt die Antwort die Kreise der Woche. Nach jeder Frage wird gespeichert, ohne Geburtsjahr und unter 16 geht es nie weiter.
struct QuestionsView: View {
    static let indexKey = "setfolio.question"

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    let questions: [OnboardingQuestion]
    let minimumAge: Int?
    let onBack: () -> Void
    let onFinish: (OnboardingAnswers) -> Void

    @State private var answers: OnboardingAnswers
    @State private var index: Int
    @State private var blockedByAge = false

    init(questions: [OnboardingQuestion], minimumAge: Int?, initial: OnboardingAnswers, onBack: @escaping () -> Void,
         onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.questions = questions
        self.minimumAge = minimumAge
        self.onBack = onBack
        self.onFinish = onFinish
        // Nur für Bildschirmfotos: `-shotQuestion 2` beginnt bei der dritten Frage, `-shotAnswer 3` wählt dort die Antwort.
        let defaults = UserDefaults.standard
        let shot = defaults.integer(forKey: "shotQuestion")
        let start = min(max(shot > 0 ? shot : defaults.integer(forKey: Self.indexKey), 0), max(questions.count - 1, 0))
        var first = initial
        if shot > 0, let answer = defaults.string(forKey: "shotAnswer"), questions.indices.contains(start) {
            first[questions[start].id] = answer
        }
        _answers = State(initialValue: first)
        _index = State(initialValue: start)
    }

    private var question: OnboardingQuestion { questions[min(index, questions.count - 1)] }

    /// Ob es weitergehen darf. Das Geburtsjahr ist nie vorbelegt und lässt sich nicht überspringen.
    static func canContinue(_ question: OnboardingQuestion, answers: OnboardingAnswers) -> Bool {
        if case .birthYear = question.kind { return answers.int(question.id) != nil }
        return answers[question.id] != nil
    }

    /// Unter dem Mindestalter endet der Fragebogen hier.
    static func isTooYoung(_ question: OnboardingQuestion, answers: OnboardingAnswers, minimumAge: Int?) -> Bool {
        guard case .birthYear = question.kind, let minimumAge, let year = answers.int(question.id) else { return false }
        return !AgeGate.isOldEnough(birthYear: year, minimumAge: minimumAge)
    }

    var body: some View {
        VStack(spacing: 0) {
            PageBar {
                Button(action: back) { HeadIcon("chevron.left") }
                    .accessibilityLabel(T("common.back"))
            } trailing: {
                EmptyView()
            }
            if blockedByAge {
                tooYoung
            } else {
                page
                    .id(question.id)
                    .transition(.opacity)
            }
        }
        .screenBackground()
    }

    // MARK: Eine Frage

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("q.count", index + 1, questions.count))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.muted)
                        .padding(.bottom, 4)
                    PageTitle(question.title.softHyphens)
                    if let subtitle = question.subtitle {
                        Text(subtitle)
                            .font(Brand.font(.body))
                            .foregroundStyle(Brand.muted)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 8)
                    }
                    content.padding(.top, 20)
                    if typeSize.isAccessibilitySize {
                        footer.padding(.top, 24)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize { footer.thumbPanel() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch question.kind {
        case .choice(let options) where question.id == "sessions" && !typeSize.isAccessibilitySize:
            numbers(options)
        case .choice(let options):
            VStack(spacing: 10) {
                ForEach(options) { option($0) }
            }
        case .birthYear:
            // Kein vorbelegtes Jahr: Erst ein gewähltes Jahr zählt als Antwort (Altersgrenze).
            Picker(question.title, selection: Binding<Int?>(
                get: { answers.int(question.id) },
                set: { answers[question.id] = $0.map { String($0) } }
            )) {
                Text(coreText("onboarding.birthYear.choose")).tag(Int?.none)
                ForEach(Self.years(including: answers.int(question.id)), id: \.self) { year in
                    Text(String(year)).font(Brand.font(.title3)).tag(Int?.some(year))
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
        default:
            EmptyView()
        }
    }

    /// Wählbare Jahre, neuestes zuerst; ein schon gespeichertes Jahr bleibt immer wählbar.
    static func years(including saved: Int?, now: Date = .now) -> [Int] {
        let year = TextLanguage.calendar.component(.year, from: now)
        var years = Array((year - 90)...(year - 10))
        if let saved, !years.contains(saved) { years.append(saved) }
        return years.sorted(by: >)
    }

    private func option(_ option: OnboardingOption) -> some View {
        let isOn = answers[question.id] == option.id
        return Button {
            Haptics.tick()
            answers[question.id] = option.id
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(option.title)
                        .font(Brand.font(.body, weight: isOn ? .medium : .regular))
                        .foregroundStyle(Brand.ink)
                    if let subtitle = option.subtitle {
                        Text(subtitle)
                            .font(Brand.font(.subheadline))
                            .foregroundStyle(Brand.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                let gear = typeSize.isAccessibilitySize ? [] : Self.gear(question: question.id, option: option.id)
                if gear.isEmpty {
                    Image(systemName: "checkmark")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .opacity(isOn ? 1 : 0)
                        .accessibilityHidden(true)
                } else {
                    HStack(spacing: 6) {
                        ForEach(gear) { lift in
                            LiftImage(lift: lift, kg: nil, place: .row)
                                .frame(width: gear.count > 1 ? 54 : 84, height: gear.count > 1 ? 50 : 76)
                        }
                    }
                }
            }
            .padding(.leading, 24)
            .padding(.trailing, 20)
            .padding(.vertical, 9)
            .frame(minHeight: Self.gear(question: question.id, option: option.id).isEmpty ? 58 : 100)
            .choiceSurface(isOn, radius: 29)
            .contentShape(RoundedRectangle(cornerRadius: 29))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Womit man dort trainiert: Kurzhantel im Studio, Matte zu Hause. Dieselben Bilder stehen später bei den Übungen.
    static func gear(question: String, option: String) -> [Lift] {
        guard question == "equipment" else { return [] }
        let dumbbell = LiftLibrary.lift("lunge")
        let mat = LiftLibrary.lift("plank")
        switch option {
        case "gym": return [dumbbell]
        case "home": return [mat]
        default: return [dumbbell, mat]
        }
    }

    /// „Wie oft pro Woche?“: die Woche wie im Verlauf, mit so vielen Haken wie gewählt; darunter die vier Zahlen zum Tippen.
    private func numbers(_ options: [OnboardingOption]) -> some View {
        let chosen = answers[question.id]
        return VStack(spacing: 0) {
            WeekRow(days: Self.exampleWeek(times: chosen.flatMap { Int($0) } ?? 0), marksToday: false)
                .accessibilityHidden(true)
            // Ohne Antwort bleibt die Zeile leer stehen, damit beim Tippen nichts springt.
            Text(chosen == nil ? " " : T("q.sessions.example"))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .multilineTextAlignment(.center)
                .padding(.top, 14)
            HStack(spacing: 10) {
                ForEach(options) { option in
                    let isOn = option.id == chosen
                    Button {
                        Haptics.tick()
                        answers[question.id] = option.id
                    } label: {
                        Text(option.id == options.last?.id ? option.id + "+" : option.id)
                            .font(Brand.bigFixed(36))
                            .foregroundStyle(Brand.ink)
                            .frame(maxWidth: .infinity, minHeight: 72)
                            .choiceSurface(isOn, radius: 24)
                            .contentShape(RoundedRectangle(cornerRadius: 24))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(option.title)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.top, 44)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 44)
    }

    /// Diese Woche mit gleichmäßig verteilten Trainingstagen: 2 = Montag und Donnerstag, 3 = Montag, Mittwoch, Freitag, ab 5 Montag bis Freitag.
    static func exampleWeek(times: Int, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [LogMath.DayMark] {
        // Zählung des Kalenders: 1 = Sonntag, 2 = Montag.
        let weekdays: Set<Int>
        switch times {
        case ..<1: weekdays = []
        case 1: weekdays = [2]
        case 2: weekdays = [2, 5]
        case 3: weekdays = [2, 4, 6]
        case 4: weekdays = [2, 3, 5, 6]
        default: weekdays = [2, 3, 4, 5, 6]
        }
        return LogMath.weekDays([], now: now, calendar: calendar).map { mark in
            LogMath.DayMark(day: mark.day, trained: weekdays.contains(calendar.component(.weekday, from: mark.day)))
        }
    }

    private var footer: some View {
        VStack(spacing: 10) {
            Button(T("q.finish"), action: next)
                .buttonStyle(MainButtonStyle())
                .disabled(!Self.canContinue(question, answers: answers))
            // Der Preis steht schon hier, nicht erst später (Messlatte A2).
            if index == questions.count - 1, !core.purchases.hasAccess {
                Text(priceHint)
                    .font(Brand.font(.footnote))
                    .foregroundStyle(Brand.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Zu jung

    private var tooYoung: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                PageTitle(coreText("age.blocked.title", minimumAge ?? 16))
                Text(coreText("age.blocked.body"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button(coreText("age.blocked.back")) { blockedByAge = false }
                    .buttonStyle(MainButtonStyle())
                    .padding(.top, 20)
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: Ablauf

    private func back() {
        Haptics.tap()
        if blockedByAge {
            blockedByAge = false
        } else if index > 0 {
            withAnimation { index -= 1 }
        } else {
            onBack()
        }
    }

    private func next() {
        let current = question
        guard Self.canContinue(current, answers: answers) else { return }
        Haptics.tap()
        if Self.isTooYoung(current, answers: answers, minimumAge: minimumAge) {
            withAnimation { blockedByAge = true }
            return
        }
        // Nach jeder Frage speichern: Wer die App zwischendurch schließt, fängt nicht von vorn an.
        OnboardingStore.save(answers)
        if index + 1 < questions.count {
            UserDefaults.standard.set(index + 1, forKey: Self.indexKey)
            withAnimation { index += 1 }
        } else {
            UserDefaults.standard.removeObject(forKey: Self.indexKey)
            onFinish(answers)
        }
    }

    private var priceHint: String {
        if let product = core.purchases.yearly ?? core.purchases.monthly {
            let period = coreText(product.id == core.purchases.yearly?.id ? "period.year" : "period.month")
            return Self.priceHint(price: product.textPrice, period: period, trial: core.purchases.trialDays(for: product))
        }
        #if DEBUG
        // Bildschirmfotos: Im Simulator liefert Apple keinen Preis, dann der geplante Beispielpreis.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let config = core.purchases.config
            let style = Decimal.FormatStyle.Currency(code: "EUR", locale: AppLanguage.locale)
            return Self.priceHint(price: style.format(Decimal(config.sampleYearlyPrice)), period: coreText("period.year"), trial: config.trialDays)
        }
        #endif
        return T("kern.price.nofree.unknown")
    }

    private static func priceHint(price: String, period: String, trial: Int) -> String {
        trial > 0 ? T("kern.price.nofree.trial", price, period, trial) : T("kern.price.nofree", price, period)
    }
}
