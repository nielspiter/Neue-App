import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“: Datum leise, der Tagesvers groß, darunter das aufgeschlagene Buch (Markenzeichen), dessen stehende
/// Blätter die Kapitel des Tages sind (ohne Reiter und Bestand, siehe „Dein Buch“), und ein Hauptknopf für das nächste offene Kapitel. Ein Tipp auf ein Blatt liest es
/// oder hakt es ab.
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
    @State private var showBook = false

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
                date
                dailyVerse.padding(.top, 12)
                if isLarge {
                    // Größte Schrift: Plan und Knopf stehen vor dem Buch, damit beides ohne langes Rollen da ist.
                    summary(step).padding(.top, 8)
                    mainButton
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .padding(.vertical, 16)
                    book(step)
                } else {
                    book(step).padding(.top, 4)
                    summary(step).padding(.top, 8)
                }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .statusBarCover()
        .bottomAction(isFixed: !isLarge, gap: 20) { mainButton }
        .onChange(of: finished?.id) { _, id in nav.isCelebrating = id != nil }
        .fullScreenCover(item: $finished) { done in
            DayDoneView(planID: done.planID, day: done.day) { finished = nil }
        }
        .sheet(isPresented: $showBook) { BookSheet() }
        .onAppear {
            // Bildschirmfotos: `-showDayDone YES` (Tag 5 des Psalmen-Plans aus den Beispieldaten), `-showBook YES`.
            if ShotArgs.once("showDayDone") { finished = ReaderView.FinishedDay(planID: "psalmen30", day: 4) }
            if ShotArgs.once("showBook") { showBook = true }
        }
    }

    // MARK: Datum und Tagesvers

    private var date: some View {
        Text(nav.today.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)))
            .font(.subheadline)
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .titleSize()
            .accessibilityAddTraits(.isHeader)
    }

    private var dailyVerse: some View {
        let ref = DailyVerse.ref(for: nav.today)
        let text = Bible.quote(Bible.text(translation)?.text(ref) ?? "")
        // Lange Verse eine Stufe kleiner, damit Buch und Plan mit auf den ersten Blick passen.
        return VStack(alignment: .leading, spacing: 0) {
            Text(AppRecipe.keepLastWordsTogether(text))
                .font(text.count > 130 ? .title2 : .title)
                .lineSpacing(2)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .titleSize()
                .accessibilityLabel("\(T("today.verse")): \(text)")
            AdaptiveStack(spacing: 12) {
                Button {
                    nav.open(ChapterRef(book: ref.book, chapter: ref.chapter), verse: ref.verse)
                } label: {
                    LinkLabel(ref.label.unbroken)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("action.read"))
                if !isLarge { Spacer(minLength: 0) }
                ShareLink(item: "\(Bible.quoted(text)) — \(ref.label) (\(translation.title))") {
                    LinkLabel(T("action.share")).frame(minWidth: 44, alignment: isLarge ? .leading : .trailing)
                }
                .buttonStyle(.plain)
            }
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: Buch

    @ViewBuilder
    private func book(_ step: Step?) -> some View {
        if let step {
            dayBook(step)
        } else {
            // Ohne Plan: ein Blatt an der letzten Stelle.
            OpenBook(read: allRead, leaves: [BookLeaf(ref: nav.reader)], place: nav.reader, showsStock: false,
                     height: 200, bodyHeight: 120, top: 10, onTap: { showBook = true })
        }
    }

    private func dayBook(_ step: Step) -> some View {
        let next = step.day.chapters.first { !step.enrollment.isPartDone(day: step.day.index, $0) }
        let place = next ?? step.day.chapters.last ?? nav.reader
        let leaves = BookLeaf.day(step.day.chapters, now: next) { step.enrollment.isPartDone(day: step.day.index, $0) }
        return OpenBook(read: allRead, leaves: leaves, place: place, showsStock: false,
                        height: isLarge ? 216 : 282, bodyHeight: isLarge ? 80 : 106, top: isLarge ? 62 : 66,
                        labelSize: isLarge ? 22 : 17, onTap: { showBook = true },
                        menu: { leaf in AnyView(leafMenu(leaf, step: step)) })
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

    // MARK: Plan unter dem Buch

    @ViewBuilder
    private func summary(_ step: Step?) -> some View {
        if let step {
            Button { nav.openPlan(step.plan.id) } label: { planLines(step) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint(T("plan.days"))
        } else {
            let read = allRead
            VStack(alignment: .leading, spacing: 6) {
                Text(read.isEmpty ? T("empty.title")
                     : T("shelf.started", Shelf.started(read: read), Bible.books.count, Shelf.finished(read: read)))
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .titleSize()
                Text(T("today.noPlan"))
                    .font(.body)
                    .foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func planLines(_ step: Step) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(step.plan.title)
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
            AdaptiveStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(step.day.label)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(step.isDue ? T("plan.dayOf", step.day.index + 1, step.plan.length) : T("plans.doneToday"))
            }
            .font(.subheadline)
            .foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .titleSize()
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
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
                .frame(maxWidth: .infinity, minHeight: 54)
        }
        .buttonStyle(.ink)
    }
}

/// „Dein Buch“ (Blatt von unten): erklärt Gold, Bändchen und Reiter am eigenen Buch. Ein Tipp auf ein Blatt schlägt es auf.
struct BookSheet: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \PlanEnrollment.startDate) private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]
    @Query private var marks: [VerseMark]

    var body: some View {
        let read = ReadingLog.allRead(chapters: readChapters, enrollments: enrollments)
        let enrollment = PlanEnrollment.forToday(enrollments, now: nav.today)
        let day = enrollment.flatMap { e in e.progress.dayInBook(now: nav.today).flatMap { e.plan?.days[safe: $0] } }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T(day == nil ? "book.introNoPlan" : "book.intro"))
                    .font(.body)
                    .foregroundStyle(Palette.ink)
                Text(T("shelf.started", Shelf.started(read: read), Bible.books.count, Shelf.finished(read: read)))
                    .font(.body)
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 4)
                book(enrollment, day: day, read: read).padding(.top, 8)
                ends
                legend.padding(.top, 16)
                Text(T("book.tap"))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 14)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .paperBackground()
        .presentationDragIndicator(.visible)
    }

    private var header: some View {
        TabTitle(title: T("book.title")) {
            RoundButton(symbol: "xmark", label: T("common.close")) { dismiss() }
        }
        .padding(.leading, 24)
        .padding(.trailing, 16)
        .padding(.top, 14)
        .background(Palette.paper)
    }

    private func book(_ enrollment: PlanEnrollment?, day: PlanDay?, read: Set<ChapterRef>) -> some View {
        let next = day.flatMap { day in day.chapters.first { !(enrollment?.isPartDone(day: day.index, $0) ?? false) } }
        let place = next ?? day?.chapters.last ?? nav.reader
        let leaves = day.map { day in
            BookLeaf.day(day.chapters, now: next) { enrollment?.isPartDone(day: day.index, $0) ?? false }
        } ?? [BookLeaf(ref: nav.reader)]
        return OpenBook(read: read, leaves: leaves, place: place, tabs: BookTab.make(marks),
                        height: 252, bodyHeight: 112, top: 62, labelSize: typeSize.isAccessibilitySize ? 22 : 17,
                        onOpen: { ref in open(ref, enrollment: enrollment, day: day) })
    }

    private func open(_ ref: ChapterRef, enrollment: PlanEnrollment?, day: PlanDay?) {
        var plan: AppNav.PlanContext?
        if let enrollment, let day, day.chapters.contains(ref) { plan = .init(planID: enrollment.planID, day: day.index) }
        nav.open(ref, plan: plan)
        dismiss()
    }

    /// Links das erste, rechts das letzte Buch der Bibel.
    private var ends: some View {
        HStack {
            Text(Bible.books.first?.name ?? "")
            Spacer()
            Text(Bible.books.last?.name ?? "")
        }
        .font(.footnote)
        .foregroundStyle(Palette.muted)
        .lineLimit(1)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.top, -18)
        .accessibilityHidden(true)
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: 0) {
            legendRow(T("book.gold"), T("book.goldText")) {
                GoldArc().stroke(Palette.gold, style: StrokeStyle(lineWidth: 3, lineCap: .round)).frame(width: 40, height: 14)
            }
            legendRow(T("book.ribbon"), T("book.ribbonText")) {
                Ribbon().fill(Palette.accent).frame(width: 10, height: 28)
            }
            legendRow(T("book.tabs"), T("book.tabsText")) { tabSample }
        }
    }

    private var tabSample: some View {
        VStack(alignment: .leading, spacing: 5) {
            ForEach([0, 1, 3], id: \.self) { color in
                HStack(spacing: 0) {
                    Rectangle().fill(Palette.leafLine).frame(width: 26, height: 1.5)
                    ColorTab(index: color)
                }
            }
        }
    }

    private func legendRow<Sign: View>(_ title: String, _ text: String, @ViewBuilder sign: () -> Sign) -> some View {
        HStack(spacing: 16) {
            sign().frame(width: 48).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                Text(text).font(.subheadline).foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 9)
        .frame(minHeight: 58)
        .accessibilityElement(children: .combine)
    }
}

private struct GoldArc: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.3),
                   control1: CGPoint(x: rect.minX + rect.width * 0.25, y: rect.minY),
                   control2: CGPoint(x: rect.minX + rect.width * 0.6, y: rect.minY - rect.height * 0.15))
        return p
    }
}
