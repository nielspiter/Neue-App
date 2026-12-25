import SwiftUI
import PhotoCore

/// Erste Frage: vier Blätter. Links steht, was darauf kommt, rechts das Ziel und was die App dafür tut.
struct GoalView: View {
    let onChoose: (String) -> Void

    /// Dieselben Antworten wie in `AppRecipe.questions`.
    static let goals = ["whitening", "stains", "care", "curious"]

    var body: some View {
        VStack(spacing: 0) {
            progress
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    TitleBlock(title: T("q.goal.title"), detail: T("q.goal.sub")).padding(.horizontal, Smile.margin)
                    VStack(spacing: 0) {
                        ForEach(Self.goals, id: \.self) { goal in
                            SheetButton(label: T("goal.\(goal).sheet"), height: 112, title: T("q.goal.\(goal)"),
                                        detail: T("goal.\(goal).detail")) { onChoose(goal) }
                        }
                        Rule()
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 28)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Smile.page.ignoresSafeArea())
    }

    /// Gleiche Lage und Höhe wie der Balken im Fragebogen, der danach weiterläuft.
    private var progress: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Smile.line)
                Capsule().fill(Smile.accent).frame(width: geo.size.width / CGFloat(max(AppRecipe.questions.count, 1)))
            }
        }
        .frame(height: 8)
        .padding(.horizontal, 74)
        .padding(.top, 28)
        .padding(.bottom, 20)
        .accessibilityHidden(true)
    }
}
