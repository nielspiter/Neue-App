import SwiftUI
import PhotoCore

/// „Dein Lächel-Plan“ nach dem Fragebogen: vier Schritte als Zeitstrahl, passend zu den Antworten.
struct PlanView: View {
    @Environment(\.theme) private var theme
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var whitening: Bool {
        let value = answers["whitening"] ?? "none"
        return value != "none" || answers["goal"] == "whitening"
    }

    private var steps: [RoadmapStep] {
        let rhythm = whitening ? T("plan.rhythm.weekly") : T("plan.rhythm.monthly")
        var list = [
            RoadmapStep(id: "first", title: T("plan.first.title"), detail: T("plan.first.detail"), state: .current,
                        systemImage: "doc.fill"),
            RoadmapStep(id: "rhythm", title: T("plan.rhythm.title", rhythm), detail: T("plan.rhythm.detail"), state: .upcoming,
                        systemImage: "calendar"),
            RoadmapStep(id: "diary", title: T("plan.diary.title"), detail: diaryDetail, state: .upcoming,
                        systemImage: "cup.and.saucer.fill")
        ]
        list.append(RoadmapStep(id: "dentist", title: T("plan.dentist.title"), detail: dentistDetail, state: .upcoming,
                                systemImage: "cross.case.fill"))
        return list
    }

    private var diaryDetail: String {
        let habits = answers.list("habits").compactMap { StainKind(rawValue: $0)?.title }
        return habits.isEmpty ? T("plan.diary.none") : T("plan.diary.detail", habits.joined(separator: ", "))
    }

    private var dentistDetail: String {
        switch answers["dentist"] {
        case "longer", "unknown": return T("plan.dentist.soon")
        default: return T("plan.dentist.detail")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    Image(systemName: "mouth.fill").font(.system(size: 46)).foregroundStyle(theme.accent)
                        .padding(.top, 28).accessibilityHidden(true)
                    Text(T("plan.title")).font(theme.heading(.title)).multilineTextAlignment(.center)
                    Text(T("plan.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    RoadmapView(steps: steps)
                    Label(T("plan.honest"), systemImage: "info.circle")
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
            Button(T("plan.go"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .screenBackground()
    }
}
