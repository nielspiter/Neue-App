import SwiftUI
import PhotoCore

/// „Dein Lächel-Plan“ nach dem Fragebogen: vier Schritte als Zeitstrahl, passend zu den Antworten.
struct PlanView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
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
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                TitleBlock(title: T("plan.title"), detail: T("plan.sub"))
                if typeSize.isAccessibilitySize { button }
                RoadmapView(steps: steps)
                Text(T("plan.honest")).font(.footnote).foregroundStyle(Smile.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Smile.margin)
            .padding(.top, 24)
            .padding(.bottom, 24)
        }
        .background(Smile.page.ignoresSafeArea())
        .bottomActions(isShown: !typeSize.isAccessibilitySize) { button }
    }

    private var button: some View {
        Button(T("plan.go"), action: onContinue).buttonStyle(PillStyle())
    }
}
