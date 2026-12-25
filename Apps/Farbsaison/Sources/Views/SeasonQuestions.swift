import SwiftUI
import PhotoCore

/// Fragebogen: Jede Frage zeigt der Kern (samt Altersgrenze), nur die Haarfrage ist eine eigene Seite mit gezeichneten Strähnen.
/// Kopfzeile mit „Zurück“ und Fortschritt liegt für alle Fragen gleich darüber.
struct SeasonQuestions: View {
    static let indexKey = "farbsaison.question"

    @Environment(CoreServices.self) private var core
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
            .transition(.asymmetric(
                insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                removal: .move(edge: forward ? .leading : .trailing).combined(with: .opacity)
            ))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .inkGround()
            .overlay(alignment: .top) { header.readableWidth() }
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

/// Natürliche Haarfarbe: jede Antwort mit einer gezeichneten Strähne in ihrer Farbe.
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
            HairLock(color: hair.swatch, isMixed: hair == .grey).frame(width: 164, height: 46)
        }
        .frame(minHeight: 68)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.line).frame(height: 0.5) }
    }
}

/// Eine liegende Strähne: viele feine Haare, links gebündelt, rechts in eine Spitze auslaufend.
struct HairLock: View {
    let color: UInt32
    /// Graues Haar: weiße und dunklere Haare gemischt.
    var isMixed = false

    var body: some View {
        Canvas { context, size in
            context.fill(Self.lock(size), with: .color(Color(hex: color)))
            for index in 0...22 {
                let share = CGFloat(index) / 22
                let isLight = index % (isMixed ? 2 : 4) == 1
                let dark = ColorMath.luminance(color) < 0.2 ? 0.45 : [0.12, 0.24, 0.17][index % 3]
                let line = Self.hair(share, size)
                context.stroke(line, with: .color(isLight ? .white.opacity(isMixed ? 0.75 : 0.32) : .black.opacity(dark)),
                               style: StrokeStyle(lineWidth: isLight ? 1.1 : 0.9, lineCap: .round))
            }
            // Zwei einzelne Haare lösen sich, sonst wirkte die Strähne wie ein Band.
            for share in [CGFloat(-0.16), CGFloat(1.14)] {
                context.stroke(Self.hair(share, size), with: .color(Color(hex: color)), style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
            }
        }
        .accessibilityHidden(true)
    }

    /// Ein Haar an der Stelle `share` (0 = oben, 1 = unten) der Strähne.
    private static func curve(_ share: CGFloat, _ size: CGSize) -> [CGPoint] {
        let w = size.width
        let h = size.height
        return [
            CGPoint(x: 0, y: h * (0.26 + 0.34 * share)),
            CGPoint(x: w * 0.30, y: h * (-0.10 + 0.62 * share)),
            CGPoint(x: w * 0.58, y: h * (0.52 + 0.62 * share)),
            CGPoint(x: w * (0.99 - 0.05 * abs(share - 0.4)), y: h * (0.40 + 0.10 * share))
        ]
    }

    private static func hair(_ share: CGFloat, _ size: CGSize) -> Path {
        let points = curve(share, size)
        var path = Path()
        path.move(to: points[0])
        path.addCurve(to: points[3], control1: points[1], control2: points[2])
        return path
    }

    private static func lock(_ size: CGSize) -> Path {
        let top = curve(0, size)
        let bottom = curve(1, size)
        var path = Path()
        path.move(to: top[0])
        path.addCurve(to: top[3], control1: top[1], control2: top[2])
        path.addLine(to: bottom[3])
        path.addCurve(to: bottom[0], control1: bottom[2], control2: bottom[1])
        path.closeSubpath()
        return path
    }
}
