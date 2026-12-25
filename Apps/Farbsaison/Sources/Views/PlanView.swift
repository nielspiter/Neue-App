import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: erste Richtung aus den Antworten und der Weg in drei Schritten.
struct PlanView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var guess: Undertone { SelfHints(answers: answers).firstGuess }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("plan.guess.\(guess.rawValue)")).heroText(38)
                    Text(T("plan.guess.note")).bodyText(Ink.quiet)
                }
                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(Array(samples.enumerated()), id: \.offset) { index, color in
                        SwatchFace(color: color.hex).frame(height: index % 2 == 0 ? 150 : 128)
                    }
                }
                .accessibilityHidden(true)
                ForEach(1...3, id: \.self) { step in
                    TextBlock(title: "\(step). \(T("plan.step.\(step)"))", text: T("plan.step.\(step).d"))
                }
                Text(T("privacy.selfie")).quietText(13)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.top, 36)
            .padding(.bottom, 24)
        }
        .clockGuard()
        .inkGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar { Button(T("plan.continue"), action: onContinue).buttonStyle(InkButtonStyle()) }
        }
    }

    /// Beispielfarben der ersten Richtung: warme Typen, kühle Typen oder die gedeckten dazwischen.
    private var samples: [NamedColor] {
        switch guess {
        case .warm: return SeasonType.overview.filter { ["light_spring", "warm_spring", "bright_spring", "soft_autumn", "warm_autumn", "deep_autumn"].contains($0.key) }
        case .cool: return SeasonType.overview.filter { ["light_summer", "cool_summer", "soft_summer", "deep_winter", "cool_winter", "bright_winter"].contains($0.key) }
        case .neutral: return Array(SeasonType.softSummer.palette[4..<7]) + Array(SeasonType.softAutumn.palette[4..<7])
        }
    }
}
