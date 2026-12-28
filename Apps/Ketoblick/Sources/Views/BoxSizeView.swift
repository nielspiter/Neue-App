import SwiftUI
import PhotoCore

/// Rahmen der zwei eigenen Fragen, Maß für Maß wie im Fragebogen des Kerns (`OnboardingFlow`): Zurück-Knopf, Balken, Titel, Fuß.
private struct QuestionFrame<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Stelle im ganzen Fragebogen, ab 0.
    let step: Int
    let title: String
    var subtitle: String?
    var canContinue = true
    let onBack: () -> Void
    let onContinue: () -> Void
    @ViewBuilder let content: Content

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var count: Int {
        let answers = OnboardingStore.load()
        return Recipe.questions.filter { $0.isVisible(answers) }.count
    }

    var body: some View {
        VStack(spacing: 0) {
            header.readableWidth()
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(title).font(Recipe.theme.heading(.largeTitle)).accessibilityAddTraits(.isHeader)
                        if let subtitle { Text(subtitle).font(.body).foregroundStyle(.secondary) }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 18)
                    content
                    if isLarge { button }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            .readableWidth()
            if !isLarge {
                button
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
                    .frame(minHeight: 80)
                    .readableWidth()
            }
        }
        .screenBackground()
    }

    private var button: some View {
        Button(T("welcome.next"), action: onContinue).buttonStyle(.primary).disabled(!canContinue)
    }

    private var header: some View {
        let count = self.count
        return HStack(spacing: 14) {
            Button {
                Haptics.tap()
                onBack()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 40, height: 40)
                    .background(Color.cardBackground, in: Circle())
            }
            .accessibilityLabel(T("common.back"))
            HStack(spacing: 5) {
                ForEach(0..<max(count, 1), id: \.self) { index in
                    Capsule()
                        .fill(index <= step ? Recipe.theme.accent : Color.secondary.opacity(0.18))
                        .frame(height: 5)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(CoreText.current("onboarding.progress"))
            .accessibilityValue("\(Int(Double(step + 1) / Double(max(count, 1)) * 100)) %")
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 4)
        .tint(.primary)
    }
}

/// Auswahlzeile wie im Fragebogen des Kerns: gewählt = volle Akzentfläche, sonst nur ein feiner Rand.
private struct AnswerRow<Extra: View>: View {
    let title: String
    var subtitle: String?
    let isOn: Bool
    let action: () -> Void
    @ViewBuilder let extra: Extra

    var body: some View {
        let theme = Recipe.theme
        let shape = RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
        return Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(theme.font(.headline, weight: .semibold))
                    if let subtitle {
                        Text(subtitle).font(theme.font(.subheadline)).foregroundStyle(isOn ? theme.onAccent.opacity(0.85) : Color.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                extra
            }
            .foregroundStyle(isOn ? theme.onAccent : Color.primary)
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { shape.fill(isOn ? theme.actionFill : AnyShapeStyle(Color.cardBackground)) }
            .overlay {
                if !isOn { shape.strokeBorder(Color.secondary.opacity(0.22), lineWidth: 1) }
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }
}

/// Erste Frage: das Tagesbudget als Größe der Dose. Alle vier Dosen stehen im selben Maßstab, in jeder liegt dieselbe
/// Mahlzeit; so sieht man, wie viel Platz danach noch bleibt. Die Antwort heißt im Fragebogen `style`.
struct BoxSizeView: View {
    let onBack: () -> Void
    let onContinue: () -> Void
    @State private var style = KetoPlan.Style(rawValue: OnboardingStore.load()["style"] ?? "") ?? .standard

    private static let rim: CGFloat = 3
    private static var sample: BoxTile {
        BoxTile(id: "tofu", name: T("welcome.tofu"), net: 11, image: MealPhotos.sample("demo-tofu"))
    }

    var body: some View {
        QuestionFrame(step: 0, title: T("q.style.title"), subtitle: T("q.style.sub"), onBack: onBack, onContinue: save) {
            // Flach genug, dass auch auf kleinen iPhones alle vier Größen ganz über dem Knopf stehen.
            VStack(spacing: 14) {
                ForEach(KetoPlan.Style.allCases, id: \.self) { row($0) }
            }
        }
    }

    /// Ohne Kasten: Name mit Haken, darunter die Dose über die ganze Breite.
    private func row(_ option: KetoPlan.Style) -> some View {
        let isOn = option == style
        return Button {
            guard !isOn else { return }
            Haptics.tick()
            style = option
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T("q.style.\(option.rawValue)")).font(.body.weight(.semibold))
                        Text(T("q.style.\(option.rawValue).sub")).font(.footnote).foregroundStyle(Tone.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    CheckMark(isOn: isOn)
                }
                box(option.budget)
            }
            .foregroundStyle(Tone.text)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func save() {
        var answers = OnboardingStore.load()
        answers["style"] = style.rawValue
        OnboardingStore.save(answers)
        onContinue()
    }

    /// Die größte Dose füllt die Breite, die anderen sind im selben Maßstab kleiner.
    private func box(_ budget: Double) -> some View {
        GeometryReader { geo in
            let full: CGFloat = max(geo.size.width - 2 * Self.rim, 1)
            LunchBox(tiles: [Self.sample], budget: budget,
                     style: BoxStyle(rim: Self.rim, radius: 13, gap: 1.5, tileRadius: 7, isMini: true,
                                     inner: full * CGFloat(budget / KetoPlan.Style.lowcarb.budget)))
        }
        .frame(height: 40)
        .accessibilityHidden(true)
    }
}

/// Zweite Frage: wofür die Dose da ist. Die gewählte Dose steht oben, das Ziel wird darin eingetragen. Heißt im Fragebogen `goal`.
struct GoalView: View {
    let onBack: () -> Void
    let onContinue: () -> Void
    @State private var goal = KetoPlan.Goal(rawValue: OnboardingStore.load()["goal"] ?? "")

    private var budget: Double { (KetoPlan.Style(rawValue: OnboardingStore.load()["style"] ?? "") ?? .standard).budget }

    var body: some View {
        QuestionFrame(step: 1, title: T("q.goal.title"), canContinue: goal != nil, onBack: onBack, onContinue: save) {
            box
            VStack(spacing: 12) {
                ForEach(KetoPlan.Goal.offered, id: \.self) { option in
                    AnswerRow(title: T("q.goal.\(option.rawValue)"), isOn: option == goal) {
                        Haptics.tick()
                        withAnimation(.easeInOut(duration: 0.2)) { goal = option }
                    } extra: {
                        EmptyView()
                    }
                }
            }
        }
    }

    private func save() {
        guard let goal else { return }
        var answers = OnboardingStore.load()
        answers["goal"] = goal.rawValue
        OnboardingStore.save(answers)
        onContinue()
    }

    private var box: some View {
        LunchBox(tiles: [], budget: budget, style: .light) { _, _ in
            EmptyView()
        } free: { _ in
            VStack(spacing: 4) {
                Text(goal.map { T("q.goal.\($0.rawValue)") } ?? T("q.goal.open"))
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(goal == nil ? Tone.mute : Tone.ink)
                    .lineLimit(2)
                Text(budget.whole + " " + T("box.perDay")).font(.subheadline).foregroundStyle(Tone.text).lineLimit(1)
            }
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 14)
        }
        .frame(height: 150)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(budget.whole + " " + T("box.perDay"))
    }
}

/// Letzte Seite des Fragebogens: So groß wird die Dose mit den gegebenen Antworten; im reinen Tagebuch ohne Zahl.
struct ReadyBox: View {
    var body: some View {
        let answers = OnboardingStore.load()
        let isDiary = KetoPlan.isDiary(answers)
        let budget = KetoPlan.make(from: answers).netCarbBudget
        LunchBox(tiles: [], budget: budget, style: .light) { _, _ in
            EmptyView()
        } free: { _ in
            VStack(spacing: 2) {
                if isDiary {
                    Text(T("box.noLimit")).font(.title2)
                } else {
                    Text(budget.whole).font(.system(size: 80, weight: .light)).tracking(-2).monospacedDigit()
                    Text(T("box.perDay")).font(.body)
                }
            }
            .foregroundStyle(Tone.text)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 8)
        }
        .frame(height: 176)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isDiary ? T("box.noLimit") : budget.whole + " " + T("box.perDay"))
    }
}
