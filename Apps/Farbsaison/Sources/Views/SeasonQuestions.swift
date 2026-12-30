import SwiftUI
import PhotoCore

/// Fragebogen: Jede Frage zeigt der Kern (samt Altersgrenze), nur die Haarfrage ist eine eigene Seite mit echten Strähnen im Bild.
/// Kopfzeile mit „Zurück“ und Fortschritt liegt für alle Fragen gleich darüber.
struct SeasonQuestions: View {
    static let indexKey = "farbsaison.question"

    @Environment(CoreServices.self) private var core
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(SeasonQuestions.indexKey) private var saved = 0
    @State private var answers: OnboardingAnswers
    @State private var step: Int
    @State private var forward = true
    private let questions = AppRecipe.questions
    let onFinish: (OnboardingAnswers) -> Void

    init(initial: OnboardingAnswers, onFinish: @escaping (OnboardingAnswers) -> Void) {
        self.onFinish = onFinish
        _answers = State(initialValue: initial)
        _step = State(initialValue: Self.start(answers: initial, saved: UserDefaults.standard.integer(forKey: Self.indexKey),
                                               shot: UserDefaults.standard.integer(forKey: "shotQuestion"), count: AppRecipe.questions.count))
    }

    /// Wo es weitergeht. Ohne Geburtsjahr immer bei der ersten Frage, damit niemand an der Altersgrenze vorbeikommt.
    /// `shot` gilt nur für automatische Bildschirmfotos.
    static func start(answers: OnboardingAnswers, saved: Int, shot: Int, count: Int) -> Int {
        let wanted = shot > 0 ? shot : answers.int("birth") == nil ? 0 : saved
        return min(max(wanted, 0), max(count - 1, 0))
    }

    var body: some View {
        page
            .id(step)
            // „Bewegung reduzieren“: nur überblenden.
            .transition(reduceMotion ? AnyTransition.opacity : slide)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .inkGround()
            .overlay(alignment: .top) { header.readableWidth() }
    }

    private var slide: AnyTransition {
        .asymmetric(
            insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
            removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)
        )
    }

    @ViewBuilder
    private var page: some View {
        let question = questions[step]
        if question.id == "hair" {
            HairQuestion(title: question.title, subtitle: question.subtitle ?? "", selected: HairHint(rawValue: answers["hair"] ?? "")) { hair in
                answers["hair"] = hair.rawValue
                let current = step
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { next(from: current, answers) }
            }
        } else {
            let current = step
            OnboardingFlow(questions: [question], minimumAge: core.config.minimumAge, initial: answers, finishTitle: T("q.finish")) { result in
                next(from: current, result)
            }
            // Den Preis nennt der Kern unter der letzten Frage; auf den Seiten davor braucht er dafür nichts zu wissen.
            .environment(step == questions.count - 1 ? core : nil)
        }
    }

    /// Dieselben Maße wie die Kopfzeile des Kerns.
    private var header: some View {
        HStack(spacing: 14) {
            Button {
                Haptics.tap()
                move(to: step - 1, forward: false)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(Ink.text)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .opacity(step > 0 ? 1 : 0)
            .disabled(step == 0)
            .accessibilityHidden(step == 0)
            .accessibilityLabel(coreText("common.back"))
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Ink.line)
                    Capsule().fill(Ink.text).frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: 8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(coreText("onboarding.progress"))
            .accessibilityValue("\(Int(progress * 100)) %")
            Color.clear.frame(width: 44, height: 40).accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
    }

    private var progress: CGFloat { CGFloat(step + 1) / CGFloat(max(questions.count, 1)) }

    private func move(to new: Int, forward isForward: Bool) {
        forward = isForward
        saved = new
        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) { step = new }
    }

    /// `current` schützt vor doppeltem Weiterspringen, wenn schnell zweimal getippt wird.
    private func next(from current: Int, _ result: OnboardingAnswers) {
        guard step == current else { return }
        answers = result
        OnboardingStore.save(result)
        if step + 1 < questions.count {
            move(to: step + 1, forward: true)
        } else {
            saved = 0
            onFinish(result)
        }
    }
}

/// Natürliche Haarfarbe: jede Antwort mit dem Bild einer Strähne in ihrer Farbe.
struct HairQuestion: View {
    let title: String
    let subtitle: String
    let selected: HairHint?
    let onPick: (HairHint) -> Void
    @State private var picked: HairHint?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).heroText(34).fixedSize(horizontal: false, vertical: true)
                Text(subtitle).bodyText(Ink.quiet).padding(.top, 10).padding(.bottom, 14)
                ForEach(HairHint.allCases) { hair in
                    Button {
                        Haptics.tick()
                        picked = hair
                        onPick(hair)
                    } label: {
                        row(hair)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits((picked ?? selected) == hair ? [.isSelected] : [])
                }
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 74)
            .padding(.bottom, 24)
            .readableWidth()
        }
        .scrollBounceBehavior(.basedOnSize)
        .overlay(alignment: .top) { Ink.ground.frame(height: 58).ignoresSafeArea(edges: .top) }
    }

    private func row(_ hair: HairHint) -> some View {
        let isOn = (picked ?? selected) == hair
        return HStack(spacing: 12) {
            Text(hair.title)
                .bodyText(weight: isOn ? .semibold : .medium)
                .fixedSize(horizontal: false, vertical: true)
            if isOn { Image(systemName: "checkmark").font(.system(size: 14, weight: .semibold)).foregroundStyle(Ink.text).accessibilityHidden(true) }
            Spacer(minLength: 8)
            HairLock(hair: hair).padding(.trailing, -Ink.margin)
        }
        .frame(minHeight: 68)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.line).frame(height: 0.5) }
    }
}

/// Eine liegende Strähne (Beispielbild, `QUELLEN.md`): Sie läuft rechts aus dem Bild und links weich aus.
/// Schwarzes Haar hat für den dunklen Grund eine etwas hellere Fassung im Bildkatalog, ohne Schein um die Haare.
struct HairLock: View {
    let hair: HairHint

    static let height: CGFloat = 56

    var body: some View {
        Image(hair.picture)
            .resizable()
            .scaledToFill()
            .frame(width: 122, height: Self.height, alignment: .trailing)
            .clipped()
            .mask {
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.34)], startPoint: .leading, endPoint: .trailing)
            }
            .accessibilityHidden(true)
    }
}
