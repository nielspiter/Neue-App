import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: erste Einschätzung aus den Antworten und der Weg zur eigenen Palette.
struct PlanView: View {
    @Environment(\.theme) private var theme
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var appeared = false

    private var hints: SelfHints { SelfHints(answers: answers) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("plan.kicker")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                    Text(T("plan.title")).font(theme.heading(.largeTitle))
                }
                guessCard
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(T("plan.steps"))
                    ForEach(1...3, id: \.self) { step in
                        stepRow(step)
                            .opacity(appeared ? 1 : 0)
                            .offset(x: appeared ? 0 : -20)
                            .animation(.spring(response: 0.5, dampingFraction: 0.85).delay(0.15 * Double(step)), value: appeared)
                    }
                }
                Label(T("plan.privacy"), systemImage: "lock.fill")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.continue"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(.bar)
        }
        .screenBackground()
        .onAppear { appeared = true }
    }

    private var guessCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("plan.guess")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                HStack(spacing: 14) {
                    // Die angegebenen Haar- und Augenfarben als kleine Farbfelder
                    HStack(spacing: -8) {
                        if let hair = hints.hair { dot(hair.swatch) }
                        if let eyes = hints.eyes { dot(eyes.swatch) }
                        dot(hints.firstGuess == .warm ? 0xF29E7A : hints.firstGuess == .cool ? 0x8EA9C1 : 0xC8B6A6)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(hints.firstGuess.title).font(theme.heading(.title2))
                        Text(T("plan.guess.\(hints.firstGuess.rawValue)")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                }
                TraitScale(title: T("trait.undertone"), left: T("trait.cool"), right: T("trait.warm"),
                           position: min(max(0.5 + Double(hints.warmthScore) / 10, 0.05), 0.95),
                           value: hints.firstGuess.title)
                Text(T("plan.guess.note")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    private func dot(_ color: UInt32) -> some View {
        Circle()
            .fill(Color(hex: color))
            .frame(width: 40, height: 40)
            .overlay(Circle().stroke(Color.cardBackground, lineWidth: 3))
            .accessibilityHidden(true)
    }

    private func stepRow(_ step: Int) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(step)")
                .font(theme.font(.headline, weight: .bold))
                .foregroundStyle(theme.onAccent)
                .frame(width: 34, height: 34)
                .background(Circle().fill(theme.gradient))
            VStack(alignment: .leading, spacing: 3) {
                Text(T("plan.step.\(step)")).font(theme.font(.headline, weight: .semibold))
                Text(T("plan.step.\(step).d")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
