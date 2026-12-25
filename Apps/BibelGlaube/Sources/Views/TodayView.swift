import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Startseite „Heute“: der Tagesvers, darunter der laufende Plan mit Tag und Stand und das aufgeschlagene Buch (Markenzeichen), dessen
/// stehende Blätter die Kapitel des Tages sind. Ein Hauptknopf für das nächste offene Kapitel. Ein Tipp auf ein Blatt liest es oder hakt es
/// ab, ein Tipp auf das Buch öffnet „Ich“. In den Bedienungshilfen-Größen stehen Plan und Knopf vor dem Vers, alles rollt.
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
    @ScaledMetric(relativeTo: .body) private var verseSize: CGFloat = 20
    @ScaledMetric(relativeTo: .title3) private var planSize: CGFloat = 24
    @ScaledMetric(relativeTo: .body) private var lineSize: CGFloat = 17
    @ScaledMetric(relativeTo: .subheadline) private var smallSize: CGFloat = 15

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
                if isLarge {
                    // Erst die Aufgabe, dann Vers und Buch: So steht der Knopf ohne langes Rollen da.
                    summary(step)
                    mainButton.padding(.top, 24)
                    dailyVerse.padding(.top, 48)
                    book(step).padding(.horizontal, -16).padding(.top, 16)
                } else {
                    dailyVerse
                    summary(step).padding(.top, isLongVerse ? 24 : 48)
                    // Ragt über den Seitenrand: Das Buch darf fast bis an die Bildschirmkante.
                    book(step).padding(.horizontal, -40).padding(.top, 20)
                }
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
            DayDoneView(planID: done.planID, day: done.day) { finished = nil }.fullTypeSize()
        }
        .onAppear {
            // Bildschirmfotos: `-showDayDone YES` (Tag 5 des Psalmen-Plans aus den Beispieldaten).
            if ShotArgs.once("showDayDone") { finished = ReaderView.FinishedDay(planID: "psalmen30", day: 4) }
        }
    }

    // MARK: Tagesvers

    private var verseRef: VerseRef { DailyVerse.ref(for: nav.today) }
    private var verseText: String { Bible.quote(Bible.text(translation)?.text(verseRef) ?? "") }
    /// Lange Verse eine Stufe kleiner, damit Buch und Plan mit auf den ersten Blick passen.
    private var isLongVerse: Bool { verseText.count > 130 }

    private var dailyVerse: some View {
        let text = verseText
        let size = isLongVerse && !isLarge ? verseSize * 0.85 : min(verseSize, 53)
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge { verseName.font(.system(size: lineSize)) }
            Text(isLarge ? text : AppRecipe.keepLastWordsTogether(text))
                .font(.system(size: WordFit.size(text, wanted: size)))
                .lineSpacing(4)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel("\(T("today.verse")): \(text)")
            if isLarge {
                verseLink(size: min(lineSize, 47)).padding(.top, 14)
                shareLink(text)
            } else {
                HStack(spacing: 8) {
                    verseName.font(.system(size: smallSize))
                    verseLink(size: smallSize)
                    Spacer(minLength: 0)
                    shareLink(text)
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var verseName: some View {
        Text(T("today.verse"))
            .foregroundStyle(Palette.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            // Steht schon in der Ansage des Verses.
            .accessibilityHidden(true)
    }

    private func verseLink(size: CGFloat) -> some View {
        let ref = verseRef
        return Button {
            nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse)
        } label: {
            Text(ref.label.unbroken)
                .font(.system(size: size, weight: .semibold))
                .foregroundStyle(Palette.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("action.read"))
    }

    private func shareLink(_ text: String) -> some View {
        ShareLink(item: "\(Bible.quoted(text)) — \(verseRef.label) (\(translation.title))") {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: isLarge ? 44 : 20))
                .foregroundStyle(Palette.accent)
                .frame(width: isLarge ? 64 : 44, height: isLarge ? 76 : 44, alignment: isLarge ? .leading : .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("action.share"))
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
                titleText(read.isEmpty ? T("empty.title")
                          : T("shelf.started", Shelf.started(read: read), Bible.books.count, Shelf.finished(read: read)))
                Text(T("today.noPlan"))
                    .font(.system(size: lineSize))
                    .foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func titleText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: WordFit.size(text, wanted: min(planSize, 56), weight: .semibold), weight: .semibold))
            .foregroundStyle(Palette.ink)
    }

    private func planLines(_ step: Step) -> some View {
        VStack(alignment: .leading, spacing: isLarge ? 10 : 2) {
            titleText(step.plan.title)
            Text(state(step))
                .font(.system(size: WordFit.size(state(step), wanted: lineSize)))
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
        guard total > 1 else { return T("plan.dayOf", day, step.plan.length) }
        // Sehr große Schrift: zwei Zeilen statt eines langen Satzes.
        if isLarge { return T("plan.dayOf", day, step.plan.length) + "\n" + T("book.chapters", done, total) }
        return T("today.parts", day, step.plan.length, done, total)
    }

    // MARK: Hauptknopf

    private var mainButton: some View { NextChapterButton(enrollment: PlanEnrollment.forToday(enrollments, now: nav.today)) }
}

/// Der eine Hauptknopf auf „Heute“: „Psalm 23 lesen“.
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
        let title = next.map { T("today.readPart", $0.chapter.label.unbroken) } ?? T("today.choosePlan")
        Button {
            if let next { nav.open(next.chapter, plan: .init(planID: next.plan.id, day: next.day)) } else { nav.choosePlan() }
        } label: {
            InkTitle(text: title)
        }
        .buttonStyle(.ink)
    }
}
