import StoreKit
import SwiftUI
import PhotoCore

/// Die zwei Fragen nach der Begrüßung: Sprache der Erklärung und Land. Links groß der Name; die gewählte Zeile trägt den Haken
/// und zeigt, wie dieselbe Beispielfrist mit dieser Wahl dasteht. Etwas Sinnvolles ist immer schon gewählt, „Weiter“ reicht.
struct FirstQuestions: View {
    enum Step: Int { case language, country }

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var step: Step
    @State private var language: String
    @State private var country: String
    /// Zurück zur Begrüßung.
    let onBack: () -> Void
    let onFinish: () -> Void

    /// Derselbe Schlüssel wie im Kern, damit „von vorn beginnen“ auch diese Stelle löscht.
    private static let stepKey = "core.onboarding.index"

    init(onBack: @escaping () -> Void, onFinish: @escaping () -> Void) {
        self.onBack = onBack
        self.onFinish = onFinish
        let defaults = UserDefaults.standard
        // `-shotQuestion 0|1` nur für Bildschirmfotos, sonst dort weiter, wo zuletzt aufgehört wurde.
        let start = defaults.object(forKey: "shotQuestion") == nil ? defaults.integer(forKey: Self.stepKey) : defaults.integer(forKey: "shotQuestion")
        _step = State(initialValue: Step(rawValue: start) ?? .language)
        let saved = OnboardingStore.load()["language"] ?? "app"
        _language = State(initialValue: Letters.firstLanguageOptions.contains { $0.id == saved } ? saved : "app")
        _country = State(initialValue: Letters.country)
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                switch step {
                case .language:
                    question(T("q.language.title"), T("q.language.sub"))
                    LanguageRows(options: Letters.firstLanguageOptions, selection: $language)
                case .country:
                    question(T("q.country.title"), T("q.country.sub"))
                    CountryRows(selection: $country)
                    Text(priceHint).font(.post(size: 14, like: .footnote)).foregroundStyle(Palette.soft).lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 24)
                }
                if isLarge { next.padding(.top, 24) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Post.margin)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .id(step)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) {
            TopBar(subtitle: String(format: CoreText.current("onboarding.counter"), step.rawValue + 1, 2), action: goBack)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge { FootBar { next } }
        }
        .background(Palette.surface.ignoresSafeArea())
    }

    private func question(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.post(size: 28, strong: true, like: .title)).foregroundStyle(Palette.ink).lineSpacing(3)
                .accessibilityAddTraits(.isHeader)
            Text(detail).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.bottom, 20)
    }

    private var next: some View {
        Button(step == .country ? T("q.finish") : CoreText.current("common.continue"), action: goOn)
            .buttonStyle(.ink)
            .accessibilityIdentifier("question.next")
    }

    private func goOn() {
        Haptics.tap()
        var answers = OnboardingStore.load()
        answers["language"] = language
        if step == .country { answers["country"] = country }
        OnboardingStore.save(answers)
        if step == .language {
            UserDefaults.standard.set(Step.country.rawValue, forKey: Self.stepKey)
            withAnimation(.easeInOut) { step = .country }
        } else {
            UserDefaults.standard.set(0, forKey: Self.stepKey)
            onFinish()
        }
    }

    private func goBack() {
        if step == .country {
            withAnimation(.easeInOut) { step = .language }
        } else {
            onBack()
        }
    }

    /// Der Preis steht schon hier, vor dem ersten Foto (Messlatte A2). Wortlaut aus dem Kern.
    private var priceHint: String {
        let free = core.gate.freeScans
        let year = CoreText.current("period.year")
        if let yearly = core.purchases.yearly {
            return Self.priceText(free: free, price: yearly.displayPrice, period: year, trial: core.purchases.trialDays(for: yearly))
        }
        #if DEBUG
        if ScreenshotSupport.isShot {
            let config = core.purchases.config
            let sample = config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLang.locale))
            return Self.priceText(free: free, price: sample, period: year, trial: config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), free)
    }

    static func priceText(free: Int, price: String, period: String, trial: Int) -> String {
        guard trial > 0 else { return String(format: CoreText.current("onboarding.price"), free, price, period) }
        return String(format: CoreText.current("onboarding.price.trial"), free, price, period, trial)
    }
}

/// Sprachen der Erklärung, jede mit derselben Beispielfrist in ihren eigenen Worten.
struct LanguageRows: View {
    let options: [LanguageOption]
    @Binding var selection: String

    var body: some View {
        let day = SampleSentence.day()
        WhenRows(options: options.map { option in
            WhenChoice(id: option.id, title: Letters.languageTitle(option.id), when: day.map { SampleSentence.when($0, in: option.id) } ?? "")
        }, selection: $selection)
    }
}

/// Länder, jedes mit der Frist, die dort für denselben Brief gälte.
struct CountryRows: View {
    @Binding var selection: String

    var body: some View {
        WhenRows(options: ["DE", "AT", "CH"].map { code in
            WhenChoice(id: code, title: T("country.\(code)"), when: SampleSentence.day(country: code).map { T("list.by", $0.dayMonthShort) } ?? "")
        }, showsEvery: true, selection: $selection)
    }
}

struct WhenChoice: Identifiable {
    let id: String
    let title: String
    /// „bis 24. Dez.“
    let when: String
}

/// Auswahl mit dem Haken der App: links groß der Name. Nur die gewählte Zeile zeigt rechts, wie die Beispielfrist damit dasteht.
/// Kein Gelb, denn hier läuft keine echte Frist.
struct WhenRows: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let options: [WhenChoice]
    /// Bei den Ländern zeigt jede Zeile ihre Frist, denn dort ist jede anders.
    var showsEvery = false
    @Binding var selection: String

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("q.sample")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
            ForEach(options) { option in
                Button {
                    Haptics.tick()
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { selection = option.id }
                } label: {
                    row(option, isOn: option.id == selection)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(option.title)
                .accessibilityValue(option.when)
                .accessibilityAddTraits(option.id == selection ? [.isSelected] : [])
            }
        }
    }

    private func row(_ option: WhenChoice, isOn: Bool) -> some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return HStack(spacing: 12) {
            layout {
                Text(option.title).font(.post(size: 20, strong: isOn, like: .title3)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if !isLarge { Spacer(minLength: 0) }
                if isOn || showsEvery {
                    Text(option.when).font(.post(size: 16)).foregroundStyle(Palette.soft)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            if isLarge { Spacer(minLength: 0) }
            // Unsichtbar bleibt der Haken stehen, damit die Fristen untereinander bündig sind.
            if isOn || showsEvery {
                Image(systemName: "checkmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink).opacity(isOn ? 1 : 0)
            }
        }
        .padding(.vertical, isLarge ? 12 : 4)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .contentShape(Rectangle())
    }
}
