import SwiftUI
import PhotoCore

/// Plan nach dem Fragebogen: die ersten beiden Fotos mit ihrem Datum und einem Beispiel, dazwischen, was man einträgt.
struct PlanView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    /// Der Takt steht schon fest, wenn der Plan erscheint (`onAnswers` in `EntryView`).
    private var second: Date { PhotoRhythm.nextPhoto(after: .now) ?? .now }
    /// Vier Fotos im gewählten Takt: Vorher gibt es keinen Vergleich.
    private var firstComparison: Date {
        Calendar.current.date(byAdding: .day, value: PhotoRhythm.intervalDays * (ShadeTrend.photosForMeans - 1), to: .now) ?? second
    }
    private var habits: [StainKind] { answers.list("habits").compactMap { StainKind(rawValue: $0) } }

    private var showsCare: Bool { WhiteningPlan.needsCare(answers) }

    /// Nur mit bekanntem Termin (Fragebogen noch einmal beantwortet); sonst fragt „Heute“ nach dem ersten Foto danach.
    private var dentistDetail: String? {
        DentistPlan.upcoming.map { Self.dentistText(due: $0, isEstimate: DentistPlan.isEstimate) }
    }

    nonisolated static func dentistText(due: Date, isEstimate: Bool, now: Date = .now) -> String {
        if DentistPlan.isDue(due, now: now) { return T("plan.dentist.soon") }
        return T("plan.dentist.detail", DentistPlan.monthText(due, isEstimate: isEstimate))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                TitleText(T("plan.compare.title", Day.long(firstComparison))).padding(.horizontal, Smile.margin)
                // Vor dem Start gesagt, nicht erst auf der Bezahlseite.
                Text(T("plan.free", AppRecipe.config.freeScans)).font(.body).foregroundStyle(Smile.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Smile.margin)
                if typeSize.isAccessibilitySize { button.padding(.horizontal, Smile.margin) }
                strips
                VStack(alignment: .leading, spacing: 20) {
                    if showsCare { Fact(title: T("whitening.care.title"), detail: T("whitening.care")) }
                    if let dentistDetail { Fact(title: T("plan.dentist.title"), detail: dentistDetail) }
                    Text(T("plan.honest")).font(.footnote).foregroundStyle(Smile.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Smile.margin)
            }
            .padding(.vertical, 24)
        }
        .background(Smile.page.ignoresSafeArea())
        .bottomActions(isShown: !typeSize.isAccessibilitySize) { button }
    }

    private var strips: some View {
        VStack(spacing: 0) {
            SheetStrip(label: T("tab.today"), height: 104) {
                SheetSample(sample: .first, title: T("sheet.first.title"), detail: T("sheet.first.detail"))
            }
            SheetStrip(label: T("plan.until"), height: 104) { diary }
            // Zwei Fotos mit derselben Zahnfarbe: Der Plan verspricht keine Aufhellung.
            SheetStrip(label: Day.short(second), height: 104) {
                SheetSample(sample: .second, title: T("sheet.second.title"), detail: T("sheet.second.detail"))
            }
            Rule()
        }
    }

    /// Die angegebenen Getränke als Punkte in ihren Tagebuch-Farben.
    @ViewBuilder
    private var diary: some View {
        if !habits.isEmpty {
            HStack(spacing: 6) {
                ForEach(habits) { kind in Circle().fill(kind.color).frame(width: 20, height: 20) }
            }
            .padding(.bottom, 4)
            .accessibilityHidden(true)
        }
        Text(habits.isEmpty ? T("plan.diary.none") : T("plan.diary.detail", ProfileScreen.habitsText(answers)))
            .font(.subheadline).foregroundStyle(Smile.mute)
    }

    private var button: some View {
        Button(T("plan.go"), action: onContinue).buttonStyle(PillStyle())
    }
}
