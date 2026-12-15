import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Entwurf „Kalenderblatt“, Empfehlung): Datum wie auf einem Abreißkalender mit Serie,
/// Tagesvers ohne Bild mit Indigo-Strich, darunter die Kapitel des heutigen Plan-Tags direkt zum Abhaken
/// (Plan-Tag in 2 Tipps erledigt) und das jüngste Gebetsanliegen. „Weiterlesen“ steht über der Menüleiste.
struct TodayView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @Query(filter: #Predicate<Prayer> { $0.answeredAt == nil }, sort: \Prayer.created, order: .reverse) private var openPrayers: [Prayer]
    @State private var finished: ReaderView.FinishedDay?

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    /// Der Plan für das Kalenderblatt: zuerst einer, der heute fällig ist, sonst der erste laufende.
    private var activePlan: PlanEnrollment? {
        let running = enrollments.filter { $0.finishedAt == nil && $0.plan != nil }
        return running.first { $0.progress.isDue() } ?? running.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                dailyVerse.padding(.top, 16)
                planSection.padding(.top, 18)
                prayerRow.padding(.top, 14)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 16)
        }
        .fullScreenCover(item: $finished) { done in
            DayDoneView(planID: done.planID, day: done.day) { finished = nil }
        }
    }

    // MARK: Kalenderblatt-Kopf

    private var header: some View {
        let now = Date.now
        let streak = ReadingStats.streak(readingDays)
        return HStack(alignment: .center, spacing: 14) {
            Text(now.formatted(.dateTime.day().locale(AppLang.locale)))
                .font(AppFont.head(64, relativeTo: .largeTitle).weight(.bold))
                .foregroundStyle(Palette.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            VStack(alignment: .leading, spacing: 2) {
                Text(now.formatted(.dateTime.weekday(.wide).locale(AppLang.locale)))
                    .font(AppFont.head(20, relativeTo: .title3).weight(.semibold))
                    .foregroundStyle(Palette.ink)
                Text(now.formatted(.dateTime.month(.wide).locale(AppLang.locale)))
                    .font(AppFont.text(15))
                    .foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 4) {
                Image(systemName: "flame").foregroundStyle(Palette.gold)
                Text(T("plans.days", streak)).foregroundStyle(Palette.ink)
            }
            .font(.subheadline.weight(.bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.line, lineWidth: 1))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("streak.days", streak))
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: Tagesvers

    private var dailyVerse: some View {
        let ref = DailyVerse.ref()
        let text = Bible.text(translation)?.text(ref) ?? ""
        return VStack(alignment: .leading, spacing: 6) {
            Text("„\(text)“")
                .font(AppFont.scripture(19, relativeTo: .title3))
                .lineSpacing(5)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Text("\(ref.label) · \(translation.title)")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Palette.muted)
                Spacer(minLength: 8)
                ShareLink(item: "„\(text)“ — \(ref.label) (\(translation.title))") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.footnote.weight(.semibold))
                        .frame(width: 44, height: 32)
                }
                .tint(Palette.accent)
                .accessibilityLabel(T("action.share"))
            }
        }
        .padding(.leading, 16)
        .padding(.vertical, 2)
        .overlay(alignment: .leading) { Rectangle().fill(Palette.accent).frame(width: 4) }
        .accessibilityElement(children: .contain)
    }

    // MARK: Heute im Plan

    @ViewBuilder
    private var planSection: some View {
        if let enrollment = activePlan, let plan = enrollment.plan, let day = enrollment.progress.currentDay {
            let due = enrollment.progress.isDue()
            VStack(alignment: .leading, spacing: 0) {
                SectionLabel(due ? T("today.inPlan", day + 1, plan.length) : T("today.nextInPlan", day + 1, plan.length))
                    .padding(.bottom, 8)
                Text(plan.title)
                    .font(AppFont.head(19, relativeTo: .title3).weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .padding(.bottom, 2)
                ForEach(plan.days[day].chapters, id: \.self) { chapter in
                    partRow(enrollment: enrollment, plan: plan, day: day, chapter: chapter)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                SectionLabel(T("today.plan"))
                Text(T("today.noPlan")).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                Button(T("today.choosePlan")) { nav.go("plans") }.buttonStyle(.ink)
            }
        }
    }

    /// Ein Kapitel des Plan-Tags: Kreis abhaken, Titel antippen zum Lesen.
    private func partRow(enrollment: PlanEnrollment, plan: ReadingPlan, day: Int, chapter: ChapterRef) -> some View {
        let done = enrollment.isPartDone(day: day, chapter)
        let verses = Bible.text(translation)?.verses(chapter.book, chapter.chapter).count ?? 0
        return HStack(spacing: 12) {
            Button { toggle(enrollment, plan: plan, day: day, chapter: chapter) } label: {
                CheckCircle(done: done)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(chapter.label)
            .accessibilityValue(done ? T("week.read") : "")
            .accessibilityAddTraits(done ? .isSelected : [])
            Button { nav.open(chapter, plan: .init(planID: plan.id, day: day)) } label: {
                HStack {
                    Text(chapter.label)
                        .font(AppFont.text(17))
                        .strikethrough(done)
                        .foregroundStyle(done ? Palette.muted : Palette.ink)
                    Spacer(minLength: 8)
                    Text(done ? T("week.read") : T("topic.verses", verses))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("action.read"))
        }
        .padding(.leading, -9)
        .hairlineBelow()
    }

    private func toggle(_ enrollment: PlanEnrollment, plan: ReadingPlan, day: Int, chapter: ChapterRef) {
        Haptics.tick()
        let dayDone = enrollment.togglePart(day: day, chapter)
        try? context.save()
        guard dayDone else { return }
        ReadingDay.markToday(in: context)
        try? context.save()
        Haptics.success()
        core.notePositiveMoment()
        Achievements.evaluate(context: context, badges: badges)
        finished = ReaderView.FinishedDay(planID: plan.id, day: day)
    }

    // MARK: Gebet

    private var prayerRow: some View {
        Button { nav.go("discover") } label: {
            HStack(spacing: 10) {
                Image(systemName: "heart").foregroundStyle(Palette.accent).accessibilityHidden(true)
                Text(openPrayers.first?.text ?? T("today.prayer.empty"))
                    .font(AppFont.text(15))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Text(T("today.prayer.label")).font(.footnote).foregroundStyle(Palette.muted)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
