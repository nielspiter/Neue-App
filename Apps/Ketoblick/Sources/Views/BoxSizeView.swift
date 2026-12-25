import SwiftUI
import PhotoCore

/// Zweite Seite: das Tagesbudget als Größe der Dose. Alle vier Dosen stehen im selben Maßstab, in jeder liegt dieselbe
/// Mahlzeit; so sieht man, wie viel Platz danach noch bleibt. Die Antwort heißt im Fragebogen `style`.
struct BoxSizeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void
    @State private var style = KetoPlan.Style(rawValue: OnboardingStore.load()["style"] ?? "") ?? .standard

    private static let rim: CGFloat = 3
    private static var sample: BoxTile {
        BoxTile(id: "tofu", name: T("welcome.tofu"), net: 11, image: MealPhotos.sample("demo-tofu"))
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("q.style.title"))
                Text(T("q.style.sub"))
                    .font(.body)
                    .foregroundStyle(Tone.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                VStack(spacing: 18) {
                    ForEach(KetoPlan.Style.allCases, id: \.self) { option($0) }
                }
                .padding(.top, 20)
                if isLarge { button.padding(.top, 24) }
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .bottomActions(isFixed: !isLarge) { button }
        .pageGround()
    }

    private var button: some View {
        Button(T("welcome.next")) {
            var answers = OnboardingStore.load()
            answers["style"] = style.rawValue
            OnboardingStore.save(answers)
            onContinue()
        }
        .buttonStyle(MainButtonStyle())
    }

    private func option(_ option: KetoPlan.Style) -> some View {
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

    /// Die größte Dose füllt die Breite, die anderen sind im selben Maßstab kleiner.
    private func box(_ budget: Double) -> some View {
        GeometryReader { geo in
            let full: CGFloat = max(geo.size.width - 2 * Self.rim, 1)
            LunchBox(tiles: [Self.sample], budget: budget,
                     style: BoxStyle(rim: Self.rim, radius: 16, gap: 1.5, tileRadius: 8, isMini: true,
                                     inner: full * CGFloat(budget / KetoPlan.Style.lowcarb.budget)))
        }
        .frame(height: 50)
        .accessibilityHidden(true)
    }
}

/// Dritte Seite: wofür die Dose da ist. Die gewählte Dose steht oben, das Ziel wird darin eingetragen. Heißt im Fragebogen `goal`.
struct GoalView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onBack: () -> Void
    let onContinue: () -> Void
    @State private var goal = KetoPlan.Goal(rawValue: OnboardingStore.load()["goal"] ?? "")

    private static let goals: [KetoPlan.Goal] = [.lose, .energy, .bloodSugar, .explore]
    private var budget: Double { (KetoPlan.Style(rawValue: OnboardingStore.load()["style"] ?? "") ?? .standard).budget }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Button(action: onBack) { RoundGlyph(systemImage: "chevron.left") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.back"))
                PageTitle(T("q.goal.title")).padding(.top, 12)
                box.padding(.top, 20)
                VStack(spacing: 0) {
                    ForEach(Self.goals, id: \.self) { option in
                        if option != Self.goals.first { Hairline() }
                        row(option)
                    }
                }
                .padding(.top, 26)
                if isLarge { button.padding(.top, 24) }
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .bottomActions(isFixed: !isLarge) { button }
        .pageGround()
    }

    private var button: some View {
        Button(T("welcome.next")) {
            guard let goal else { return }
            var answers = OnboardingStore.load()
            answers["goal"] = goal.rawValue
            OnboardingStore.save(answers)
            onContinue()
        }
        .buttonStyle(MainButtonStyle())
        .disabled(goal == nil)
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

    private func row(_ option: KetoPlan.Goal) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) { goal = option }
        } label: {
            HStack(spacing: 12) {
                Text(T("q.goal.\(option.rawValue)"))
                    .font(.body)
                    .foregroundStyle(Tone.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                CheckMark(isOn: option == goal)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(option == goal ? [.isButton, .isSelected] : .isButton)
    }
}

/// Letzte Seite des Fragebogens: So groß wird die Dose mit den gegebenen Antworten.
struct ReadyBox: View {
    var body: some View {
        let budget = KetoPlan.make(from: OnboardingStore.load()).netCarbBudget
        LunchBox(tiles: [], budget: budget, style: .light) { _, _ in
            EmptyView()
        } free: { _ in
            VStack(spacing: 2) {
                Text(budget.whole).font(.system(size: 80, weight: .light)).tracking(-2).monospacedDigit()
                Text(T("box.perDay")).font(.body)
            }
            .foregroundStyle(Tone.text)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 8)
        }
        .frame(height: 176)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(budget.whole + " " + T("box.perDay"))
    }
}
