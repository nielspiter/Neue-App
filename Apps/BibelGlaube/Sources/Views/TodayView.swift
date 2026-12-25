import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“: Datum leise, der Tagesvers groß in der Leseschrift, darunter das aufgeschlagene Buch (Markenzeichen)
/// an der Stelle des Leseplans, die Kapitel des Tages als Blätter zum Abhaken und fest über der Leiste ein Hauptknopf
/// für das nächste offene Kapitel.
struct TodayView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @Query private var readChapters: [ReadChapter]
    @Query private var marks: [VerseMark]
    @Query(filter: #Predicate<Prayer> { $0.answeredAt == nil }, sort: \Prayer.created, order: .reverse) private var openPrayers: [Prayer]
    @State private var finished: ReaderView.FinishedDay?

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    /// Der Plan für das Tagesblatt: zuerst einer, der heute fällig ist, sonst der erste laufende.
    private var activePlan: PlanEnrollment? {
        let running = enrollments.filter { $0.finishedAt == nil && $0.plan != nil }
        return running.first { $0.progress.isDue(now: nav.today) } ?? running.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                dailyVerse.padding(.top, 16)
                planSection.padding(.top, 10)
                prayerRow.padding(.top, 14)
            }
            .padding(.horizontal, 24)
            .padding(.top, 6)
            .padding(.bottom, 8)
        }
        .statusBarCover()
        .bottomAction { mainButton }
        .onChange(of: finished?.id) { _, id in nav.isCelebrating = id != nil }
        .fullScreenCover(item: $finished) { done in
            DayDoneView(planID: done.planID, day: done.day) { finished = nil }
        }
        .onAppear {
            // Bildschirmfoto „Tag geschafft“ (`-seedDemo YES -showDayDone YES`): Tag 4 des Psalmen-Plans aus den Beispieldaten.
            if ShotArgs.once("showDayDone") { finished = ReaderView.FinishedDay(planID: "psalmen30", day: 3) }
        }
    }

    // MARK: Kopf

    private var header: some View {
        TodayHeader(day: nav.today, streak: ReadingStats.streak(readingDays, now: nav.today)).titleSize()
    }

    // MARK: Tagesvers (links gesetzt, Literata)

    private var dailyVerse: some View {
        let ref = DailyVerse.ref(for: nav.today)
        let text = Bible.quote(Bible.text(translation)?.text(ref) ?? "")
        // Lange Verse eine Stufe kleiner, damit Buch und Plan mit auf den ersten Blick passen.
        let size: CGFloat = text.count > 130 ? 21 : 26
        return VStack(alignment: .leading, spacing: 2) {
            Text(AppRecipe.keepLastWordsTogether(text))
                .font(AppFont.scripture(size, relativeTo: .title2))
                .lineSpacing(2)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel("\(T("today.verse")): \(text)")
            HStack(spacing: 12) {
                Button {
                    nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse)
                } label: {
                    AdaptiveStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(ref.label.unbroken)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Palette.accent)
                            .fixedSize()
                        Text(translation.title)
                            .font(.subheadline)
                            .foregroundStyle(Palette.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("action.read"))
                ShareLink(item: "\(Bible.quoted(text)) — \(ref.label) (\(translation.title))") {
                    Text(T("action.share"))
                        .font(.subheadline)
                        .foregroundStyle(Palette.accent)
                        .fixedSize()
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: Hauptknopf (fest über der Menüleiste)

    /// Nächstes offenes Kapitel des Plan-Tags.
    private var nextPart: (plan: ReadingPlan, day: Int, chapter: ChapterRef)? {
        guard let enrollment = activePlan, let plan = enrollment.plan, let day = enrollment.progress.currentDay,
              let chapter = plan.days[safe: day]?.chapters.first(where: { !enrollment.isPartDone(day: day, $0) }) else { return nil }
        return (plan, day, chapter)
    }

    private var mainButton: some View {
        let next = nextPart
        return Button {
            if let next { nav.open(next.chapter, plan: .init(planID: next.plan.id, day: next.day)) } else { nav.choosePlan() }
        } label: {
            Text(next.map { T("today.readPart", $0.chapter.label) } ?? T("today.choosePlan"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 54)
        }
        .buttonStyle(.ink)
    }

    // MARK: Mein Leseplan (Buch + Kapitel zum Abhaken)

    @ViewBuilder
    private var planSection: some View {
        if let enrollment = activePlan, let plan = enrollment.plan, let day = enrollment.progress.currentDay,
           let planDay = plan.days[safe: day] {
            let due = enrollment.progress.isDue(now: nav.today)
            let next = planDay.chapters.first { !enrollment.isPartDone(day: day, $0) }
            VStack(alignment: .leading, spacing: 0) {
                book(at: next ?? planDay.chapters.last ?? nav.reader)
                AdaptiveStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(plan.title)
                        .font(.headline)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityAddTraits(.isHeader)
                    Text(due ? T("plan.dayOf", day + 1, plan.length) : T("plans.doneToday"))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                }
                .titleSize()
                .padding(.top, 14)
                ForEach(planDay.chapters, id: \.self) { chapter in
                    partRow(enrollment: enrollment, plan: plan, day: day, chapter: chapter)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 16) {
                book(at: nav.reader)
                Text(T("today.noPlan"))
                    .font(AppFont.text(17))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func book(at place: ChapterRef) -> some View {
        OpenBook(read: ReadingLog.allRead(chapters: readChapters, enrollments: enrollments), places: [place], tabs: BookTab.make(marks))
    }

    /// Ein Kapitel des Plan-Tags: Blatt abhaken, Titel antippen zum Lesen.
    private func partRow(enrollment: PlanEnrollment, plan: ReadingPlan, day: Int, chapter: ChapterRef) -> some View {
        let done = enrollment.isPartDone(day: day, chapter)
        let verses = Bible.text(translation)?.verses(chapter.book, chapter.chapter).count ?? 0
        return HStack(spacing: 0) {
            Button { toggle(enrollment, plan: plan, day: day, chapter: chapter) } label: {
                LeafMark(done: done)
                    .frame(minWidth: 44, minHeight: 50)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(chapter.label)
            .accessibilityValue(done ? T("week.read") : "")
            .accessibilityAddTraits(done ? .isSelected : [])
            Button { nav.open(chapter, plan: .init(planID: plan.id, day: day)) } label: {
                AdaptiveStack(spacing: 8) {
                    Text(chapter.label)
                        .font(AppFont.text(17))
                        .foregroundStyle(done ? Palette.muted : Palette.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(done ? T("week.read") : T(verses == 1 ? "topic.verses1" : "topic.verses", verses))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, minHeight: 50)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("action.read"))
        }
        .padding(.leading, -14)
        .hairlineBelow()
    }

    private func toggle(_ enrollment: PlanEnrollment, plan: ReadingPlan, day: Int, chapter: ChapterRef) {
        Haptics.tick()
        let wasDone = enrollment.isPartDone(day: day, chapter)
        let dayDone = enrollment.togglePart(day: day, chapter)
        if wasDone { ReadingLog.unread([chapter], in: context) } else { ReadingLog.read([chapter], in: context) }
        Achievements.evaluate(context: context, badges: badges)
        guard dayDone else { return }
        Haptics.success()
        core.notePositiveMoment()
        finished = ReaderView.FinishedDay(planID: plan.id, day: day)
    }

    // MARK: Gebet (nur als Liste mit Anzahl)

    private var prayerRow: some View {
        Button { nav.openPrayers() } label: {
            LineRow(title: T(openPrayers.count == 1 ? "today.prayerList1" : "today.prayerList", openPrayers.count))
        }
        .buttonStyle(.plain)
        .hairlineBelow()
    }
}

/// Kopf von „Heute“: Wochentag und Datum in einer Zeile, die Serie leise daneben (bei großer Schrift darunter).
private struct TodayHeader: View {
    let day: Date
    let streak: Int

    var body: some View {
        AdaptiveStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            // Serie leise: nur Text, keine Flamme als Druckmittel.
            if streak > 0 {
                Text(T(streak == 1 ? "streak.days1" : "streak.days", streak))
                    .foregroundStyle(Palette.muted)
            }
        }
        .font(.subheadline)
        .padding(.top, 4)
        .accessibilityElement(children: .contain)
    }
}
