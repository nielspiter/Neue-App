import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“: der Tagesvers, darunter der laufende Plan mit Tag und Stand und das aufgeschlagene Buch (Markenzeichen), dessen
/// stehende Blätter die Kapitel des Tages sind. Ein Hauptknopf für das nächste offene Kapitel. Ein Tipp auf ein Blatt liest es oder hakt es
/// ab, ein Tipp auf das Buch öffnet „Ich“ mit allen 66 Büchern. Datum und Serie stehen unter „Ich“.
struct TodayView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]
    @State private var finished: ReaderView.FinishedDay?
    @ScaledMetric(relativeTo: .title2) private var verseSize: CGFloat = 24
    @ScaledMetric(relativeTo: .title3) private var planSize: CGFloat = 20
    @ScaledMetric(relativeTo: .body) private var lineSize: CGFloat = 17

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var allRead: Set<ChapterRef> { ReadingLog.allRead(chapters: readChapters, enrollments: enrollments) }

    /// Plan und Tag, dessen Kapitel im Buch stehen.
    private struct Step {
        let enrollment: PlanEnrollment
        let plan: ReadingPlan
        let day: PlanDay
        let isDue: Bool
    }

    private var step: Step? {
        guard let enrollment = PlanEnrollment.forToday(enrollments, now: nav.today), let plan = enrollment.plan,
              let index = enrollment.progress.dayInBook(now: nav.today), let day = plan.days[safe: index] else { return nil }
        return Step(enrollment: enrollment, plan: plan, day: day, isDue: enrollment.progress.isDue(now: nav.today))
    }

    var body: some View {
        let step = self.step
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                dailyVerse
                summary(step).padding(.top, isLarge ? 14 : 18)
                // Größte Schrift: Der Knopf steht vor dem Buch, damit Vers, Plan, Tag und Knopf ohne Rollen da sind.
                if isLarge { mainButton.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 16) }
                // Ragt über den Seitenrand: Das Buch darf fast bis an die Bildschirmkante.
                book(step).padding(.horizontal, -40)
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .scrollBounceBehavior(.basedOnSize)
        .statusBarCover()
        .bottomAction(isFixed: !isLarge, gap: 20) { mainButton }
        .onChange(of: finished?.id) { _, id in nav.isCelebrating = id != nil }
        .fullScreenCover(item: $finished) { done in
            DayDoneView(planID: done.planID, day: done.day) { finished = nil }
        }
        .onAppear {
            // Bildschirmfotos: `-showDayDone YES` (Tag 5 des Psalmen-Plans aus den Beispieldaten).
            if ShotArgs.once("showDayDone") { finished = ReaderView.FinishedDay(planID: "psalmen30", day: 4) }
        }
    }

    // MARK: Tagesvers

    private var dailyVerse: some View {
        let ref = DailyVerse.ref(for: nav.today)
        let text = Bible.quote(Bible.text(translation)?.text(ref) ?? "")
        // Lange Verse eine Stufe kleiner, damit Buch und Plan mit auf den ersten Blick passen.
        return VStack(alignment: .leading, spacing: 0) {
            Text(AppRecipe.keepLastWordsTogether(text))
                .font(.system(size: min(text.count > 130 ? verseSize * 0.86 : verseSize, 33)))
                .lineSpacing(3)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel("\(T("today.verse")): \(text)")
            HStack(spacing: 12) {
                Button {
                    nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse)
                } label: {
                    LinkLabel(ref.label.unbroken)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("action.read"))
                Spacer(minLength: 0)
                ShareLink(item: "\(Bible.quoted(text)) — \(ref.label) (\(translation.title))") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: isLarge ? 28 : 20))
                        .foregroundStyle(Palette.accent)
                        .frame(width: 44, height: 44, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("action.share"))
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: Buch

    private func book(_ step: Step?) -> some View {
        let picture = step.map { dayBook($0) }
            // Ohne Plan: ein blaues Blatt an der letzten Stelle.
            ?? BookPicture(leaves: [BookLeaf(ref: nav.reader, label: "", state: .now)], showsLabels: false)
        return picture
            .contentShape(Rectangle())
            .onTapGesture {
                Haptics.tick()
                nav.go("me")
            }
    }

    private func dayBook(_ step: Step) -> BookPicture {
        let day = step.day.index
        let next = step.day.chapters.first { !step.enrollment.isPartDone(day: day, $0) }
        let leaves = BookLeaf.day(step.day.chapters, now: next) { step.enrollment.isPartDone(day: day, $0) }
        return BookPicture(leaves: leaves, isLarge: isLarge, menu: { leaf in AnyView(leafMenu(leaf, step: step)) })
    }

    /// Auswahl am stehenden Blatt: lesen oder abhaken.
    @ViewBuilder
    private func leafMenu(_ leaf: BookLeaf, step: Step) -> some View {
        Button {
            nav.open(leaf.ref, plan: .init(planID: step.plan.id, day: step.day.index))
        } label: {
            Label(T("today.readPart", leaf.ref.label), systemImage: "book")
        }
        Button { toggle(leaf.ref, step: step) } label: {
            if leaf.state == .read {
                Label(T("part.reopen"), systemImage: "arrow.uturn.backward")
            } else {
                Label(T("part.tick"), systemImage: "checkmark")
            }
        }
    }

    private func toggle(_ chapter: ChapterRef, step: Step) {
        Haptics.tick()
        let day = step.day.index
        let wasDone = step.enrollment.isPartDone(day: day, chapter)
        let dayDone = step.enrollment.togglePart(day: day, chapter)
        if wasDone { ReadingLog.unread([chapter], in: context) } else { ReadingLog.read([chapter], in: context) }
        Achievements.evaluate(context: context, badges: badges)
        guard dayDone else { return }
        Haptics.success()
        core.notePositiveMoment()
        finished = ReaderView.FinishedDay(planID: step.plan.id, day: day)
    }

    // MARK: Plan über dem Buch

    @ViewBuilder
    private func summary(_ step: Step?) -> some View {
        if let step {
            Button { nav.openPlan(step.plan.id) } label: { planLines(step) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(T("plan.days"))
        } else {
            let read = allRead
            VStack(alignment: .leading, spacing: 4) {
                Text(read.isEmpty ? T("empty.title")
                     : T("shelf.started", Shelf.started(read: read), Bible.books.count, Shelf.finished(read: read)))
                    .font(.system(size: min(planSize, 30), weight: .semibold))
                    .foregroundStyle(Palette.ink)
                Text(T("today.noPlan"))
                    .font(.system(size: min(lineSize, 27)))
                    .foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func planLines(_ step: Step) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(step.plan.title)
                .font(.system(size: min(planSize, 30), weight: .semibold))
                .foregroundStyle(Palette.ink)
            Text(state(step))
                .font(.system(size: min(lineSize, 27)))
                .foregroundStyle(Palette.muted)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Ein Satz zum Stand: Rückstand mit denselben Worten wie auf „Pläne“, sonst Tag und gelesene Kapitel.
    private func state(_ step: Step) -> String {
        guard step.isDue else { return T("plans.doneToday") }
        let open = step.enrollment.progress.openDays(now: nav.today)
        if !open.isEmpty { return OpenDays.text(open) }
        let day = step.day.index + 1
        let total = step.day.chapters.count
        let done = step.day.chapters.filter { step.enrollment.isPartDone(day: step.day.index, $0) }.count
        // Sehr große Schrift: nur Tag und Länge, den Stand zeigt das Buch.
        guard total > 1, !isLarge else { return T("plan.dayOf", day, step.plan.length) }
        return T("today.parts", day, step.plan.length, done, total)
    }

    // MARK: Hauptknopf

    private var mainButton: some View { NextChapterButton(enrollment: PlanEnrollment.forToday(enrollments, now: nav.today)) }
}

/// Der eine Hauptknopf für den laufenden Plan, auf „Heute“ und „Pläne“ mit demselben Wortlaut: „Psalm 23 lesen“.
struct NextChapterButton: View {
    let enrollment: PlanEnrollment?
    @Environment(AppNav.self) private var nav

    private var next: (plan: ReadingPlan, day: Int, chapter: ChapterRef)? {
        guard let enrollment, let plan = enrollment.plan, let day = enrollment.progress.currentDay,
              let chapters = plan.days[safe: day]?.chapters,
              let chapter = chapters.first(where: { !enrollment.isPartDone(day: day, $0) }) ?? chapters.first else { return nil }
        return (plan, day, chapter)
    }

    var body: some View {
        let next = self.next
        Button {
            if let next { nav.open(next.chapter, plan: .init(planID: next.plan.id, day: next.day)) } else { nav.choosePlan() }
        } label: {
            Text(next.map { T("today.readPart", $0.chapter.label) } ?? T("today.choosePlan"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.ink)
    }
}
