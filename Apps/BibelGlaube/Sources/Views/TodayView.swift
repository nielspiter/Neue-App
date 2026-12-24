import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“ (Design-Abstimmung v2, Sieger „Das offene Tagesblatt“, vorläufig nach Claude-Urteil):
/// Kopf mit großer Tageszahl, Tagesvers links gesetzt in Literata, darunter der Leseplan mit dem Bücherregal
/// (die echten 66 Bücher) als Markenzeichen, die Kapitel des Plan-Tags zum Abhaken (Plan-Tag in 2 Tipps erledigt) und fest über der Leiste ein Hauptknopf
/// „Psalm 24 lesen →“ für das nächste offene Kapitel. Gebete nur als eine Zeile „Gebetsliste · n Anliegen“.
struct TodayView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @Query private var readChapters: [ReadChapter]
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
                planSection
                    .padding(.top, 16)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
                    .padding(.top, 7)
                prayerRow.padding(.top, 18)
            }
            .padding(.horizontal, 20)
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

    // MARK: Kopf mit großer Tageszahl

    private var header: some View {
        TodayHeader(day: nav.today, streak: ReadingStats.streak(readingDays, now: nav.today)).titleSize()
    }

    // MARK: Tagesvers (links gesetzt, Literata)

    private var dailyVerse: some View {
        let ref = DailyVerse.ref(for: nav.today)
        let text = Bible.quote(Bible.text(translation)?.text(ref) ?? "")
        return VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("today.verse"))
            Text(AppRecipe.keepLastWordsTogether(text))
                .font(AppFont.scripture(22, relativeTo: .title2))
                .lineSpacing(5)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 12) {
                Button {
                    nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse)
                } label: {
                    Text(ref.label)
                        .font(.subheadline.weight(.semibold))
                        .underline()
                        .foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("action.read"))
                Text(translation.title)
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                Spacer(minLength: 8)
                ShareLink(item: "\(Bible.quoted(text)) — \(ref.label) (\(translation.title))") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .frame(width: 44, height: 44)
                }
                .tint(Palette.accent)
                .accessibilityLabel(T("action.share"))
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
            HStack {
                Text(next.map { T("today.readPart", $0.chapter.label) } ?? T("today.choosePlan")).lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 8)
                Image(systemName: "arrow.right").accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(.ink)
    }

    // MARK: Mein Leseplan (Buchrücken + Kapitel zum Abhaken)

    @ViewBuilder
    private var planSection: some View {
        if let enrollment = activePlan, let plan = enrollment.plan, let day = enrollment.progress.currentDay,
           let planDay = plan.days[safe: day] {
            let due = enrollment.progress.isDue(now: nav.today)
            let next = planDay.chapters.first { !enrollment.isPartDone(day: day, $0) }
            VStack(alignment: .leading, spacing: 0) {
                SectionLabel(due ? T("today.inPlan", day + 1, plan.length) : T("today.nextInPlan", day + 1, plan.length))
                    .padding(.bottom, 6)
                Text(plan.title)
                    .font(AppFont.head(24, relativeTo: .title2).weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .titleSize()
                shelf(current: next?.book ?? planDay.chapters.last?.book)
                    .padding(.top, 12)
                    .padding(.bottom, 6)
                ForEach(planDay.chapters, id: \.self) { chapter in
                    partRow(enrollment: enrollment, plan: plan, day: day, chapter: chapter)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                SectionLabel(T("today.plan"))
                Text(T("today.noPlan")).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                shelf(current: nav.reader.book).padding(.vertical, 8)
            }
        }
    }

    private func shelf(current: String?) -> some View {
        BookShelf(read: ReadingLog.allRead(chapters: readChapters, enrollments: enrollments), current: current)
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
                AdaptiveStack(spacing: 8) {
                    Text(chapter.label)
                        .font(AppFont.text(17))
                        .strikethrough(done)
                        .foregroundStyle(done ? Palette.muted : Palette.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(done ? T("week.read") : T(verses == 1 ? "topic.verses1" : "topic.verses", verses))
                        .font(.footnote)
                        .foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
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
            LineRow(symbol: "heart", title: T(openPrayers.count == 1 ? "today.prayerList1" : "today.prayerList", openPrayers.count))
        }
        .buttonStyle(.plain)
        .hairlineBelow()
    }
}

/// Kopf von „Heute“: große Tageszahl, Wochentag und Monat, die Serie leise daneben (bei sehr großer Schrift darunter).
private struct TodayHeader: View {
    let day: Date
    let streak: Int
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize: CGFloat = 48

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 14) {
                Text(day.formatted(.dateTime.day().locale(AppLang.locale)))
                    .font(.system(size: numberSize, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Palette.accent)
                    .lineLimit(1)
                    .fixedSize()
                VStack(alignment: .leading, spacing: 2) {
                    Text(day.formatted(.dateTime.weekday(.wide).locale(AppLang.locale)))
                        .font(AppFont.head(20, relativeTo: .title3).weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(day.formatted(.dateTime.month(.wide).locale(AppLang.locale)))
                        .font(AppFont.text(15))
                        .foregroundStyle(Palette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize { streakText }
            }
            if typeSize.isAccessibilitySize { streakText }
        }
        .padding(.bottom, 14)
        .hairlineBelow()
        .accessibilityElement(children: .contain)
    }

    /// Serie leise: nur Text, keine Flamme als Druckmittel.
    @ViewBuilder
    private var streakText: some View {
        if streak > 0 {
            Text(T(streak == 1 ? "streak.days1" : "streak.days", streak))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
        }
    }
}
