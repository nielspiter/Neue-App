import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Startseite „Heute“: der Tagesvers, darunter der laufende Plan mit Tag und Stand und das aufgeschlagene Buch (Markenzeichen), dessen
/// stehende Blätter die Kapitel des Tages sind. Ein Hauptknopf für das nächste offene Kapitel. Ein Tipp auf ein Blatt liest es oder hakt es
/// ab, ein Tipp auf das Buch öffnet „Ich“. In den Bedienungshilfen-Größen steht der Knopf vor dem Buch und
/// die Schrift ist begrenzt: So passen Vers, Plan, Knopf und Buch auf einen Blick.
struct TodayView: View {
    @Environment(AppNav.self) private var nav
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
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

    /// Neue Gestaltung (nur Testversionen). In den Bedienungshilfen-Größen gilt die bisherige: Dort braucht der Text den ganzen Platz.
    private var isBold: Bool { !isLarge && LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        let step = self.step
        Group {
            if isBold { boldPage(step) } else { classicPage(step) }
        }
        .onChange(of: finished?.id) { _, id in nav.isCelebrating = id != nil }
        .fullScreenCover(item: $finished) { done in
            DayDoneView(planID: done.planID, day: done.day, last: done.last) { finished = nil }.fullTypeSize()
        }
        .onAppear {
            // Bildschirmfotos: `-showDayDone YES` (Tag 5 des Psalmen-Plans aus den Beispieldaten).
            if ShotArgs.once("showDayDone") { finished = ReaderView.FinishedDay(planID: "psalmen30", day: 4) }
        }
    }

    private func classicPage(_ step: Step?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLarge {
                    dailyVerse
                    summary(step).padding(.top, 22)
                    mainButton.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 14)
                    book(step).padding(.horizontal, -24).padding(.top, 4)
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
    }

    // MARK: Neue Gestaltung

    /// Vers, das ganze Buch mit den Kapitelzahlen, Plan, fester Knopf. Reicht die Höhe nicht (langer Vers, große Schrift), rollt die Seite.
    private func boldPage(_ step: Step?) -> some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    boldVerse
                        .padding(.horizontal, 24)
                        .padding(.top, 10)
                        .zIndex(1)
                    Color.clear
                        .frame(minHeight: 220, maxHeight: .infinity)
                        .overlay { GeometryReader { room in boldBook(step, room: room.size) } }
                    summary(step)
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        .padding(.bottom, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Palette.paper)
                        .zIndex(2)
                }
                .frame(minHeight: geo.size.height)
                .scrollEdges()
            }
            .scrollBounceBehavior(.basedOnSize)
            // Der Vers läuft beim Rollen nicht hinter die Uhr.
            .clipped()
        }
        .background { BoldSky().ignoresSafeArea(edges: .top) }
        .bottomAction(gap: 20) { mainButton }
    }

    private var boldVerse: some View {
        let text = verseText
        let shown = AppRecipe.keepLastWordsTogether(Bible.lines(text, book: verseRef.book, in: translation))
        let isLow = PlusPage.isLow(screen: UIScreen.main.bounds.height)
        // `verseSize` ist 20 bei normaler Schrift und wächst mit.
        let wanted = min(BoldBook.verse(count: text.count, isLow: isLow) * verseSize / 20, 36)
        return VStack(alignment: .leading, spacing: 0) {
            Text(shown)
                .font(AppFont.scripture(fixed: WordFit.size(text, wanted: wanted, isScripture: true)))
                .lineSpacing(3)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel("\(T("today.verse")): \(text)")
            HStack(spacing: 8) {
                verseName.font(.system(size: min(smallSize, 22)))
                verseLink(size: min(smallSize, 22))
                Spacer(minLength: 0)
                shareLink(text)
            }
        }
        .accessibilityElement(children: .contain)
    }

    /// Das Buch von bisher, größer. Der Himmel läuft dahinter in den Seitengrund aus, davor liegt nichts: Einband, Schnitt und
    /// Lesebändchen sind ganz zu sehen und werfen nur ihren eigenen Schatten.
    private func boldBook(_ step: Step?, room: CGSize) -> some View {
        let place = BoldBook.frame(room: room)
        return ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                .frame(width: room.width, height: room.height * 0.6)
                .offset(y: room.height * 0.4)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            Group {
                if step == nil { planPages } else { book(step) }
            }
            .frame(width: place.width, height: place.height)
            .offset(x: place.minX, y: place.minY)
        }
        .frame(width: room.width, height: room.height, alignment: .topLeading)
    }

    /// Ohne Plan: Jedes stehende Blatt ist ein Plan mit seiner Länge, die Empfehlung ist blau und heißt auch so. Ein Tipp nennt den Plan und öffnet ihn.
    @ViewBuilder
    private var planPages: some View {
        let plans = BoldBook.plans(known: Set(enrollments.map(\.planID)))
        let starter = PlanCatalog.starter(known: Set(enrollments.map(\.planID)))?.id ?? plans.first?.id
        let leaves = plans.compactMap { plan -> BookLeaf? in
            guard let ref = plan.days.first?.chapters.first else { return nil }
            return BookLeaf(ref: ref, label: T("plan.length", plan.length), state: plan.id == starter ? .now : .open, plan: plan.id)
        }
        if leaves.isEmpty {
            book(nil)
        } else {
            BookPicture(leaves: leaves, menu: { leaf in AnyView(planMenu(leaf)) })
                .contentShape(Rectangle())
                .onTapGesture {
                    Haptics.tick()
                    nav.choosePlan()
                }
        }
    }

    @ViewBuilder
    private func planMenu(_ leaf: BookLeaf) -> some View {
        if let plan = leaf.plan.flatMap({ PlanCatalog.plan($0) }) {
            Button { nav.openPlan(plan.id) } label: { Label(plan.title, systemImage: "book") }
        }
    }

    // MARK: Tagesvers

    private var verseRef: VerseRef { DailyVerse.ref(for: nav.today) }
    private var verseText: String { Bible.quote(Bible.text(translation)?.text(verseRef) ?? "") }
    /// Lange Verse eine Stufe kleiner, damit Buch und Plan mit auf den ersten Blick passen.
    private var isLongVerse: Bool { verseText.count > 130 }

    private var dailyVerse: some View {
        let text = verseText
        let shown = Bible.lines(text, book: verseRef.book, in: translation)
        let size = min(verseSize, 33) * (isLongVerse ? 0.85 : 1)
        return VStack(alignment: .leading, spacing: 0) {
            Text(isLarge ? shown : AppRecipe.keepLastWordsTogether(shown))
                .font(AppFont.scripture(fixed: WordFit.size(text, wanted: size, isScripture: true)))
                .lineSpacing(4)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel("\(T("today.verse")): \(text)")
            HStack(spacing: 8) {
                // Sehr große Schrift: Die Stelle allein, sonst passt sie nicht neben „Teilen“.
                if !isLarge { verseName.font(.system(size: smallSize)) }
                verseLink(size: min(smallSize, 26))
                Spacer(minLength: 0)
                shareLink(text)
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var verseName: some View {
        Text(T("today.verse"))
            .foregroundStyle(Palette.muted)
            .lineLimit(1)
            .minimumScaleFactor(min(1, 11 / smallSize))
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
                .minimumScaleFactor(min(1, 11 / size))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("action.read"))
    }

    private func shareLink(_ text: String) -> some View {
        VerseShare(text: "\(Bible.quoted(text)) — \(verseRef.label) (\(translation.title))", image: VerseImage.make([verseRef], in: translation)) {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: isLarge ? 28 : 20))
                .foregroundStyle(Palette.accent)
                .frame(width: 44, height: 44, alignment: .trailing)
                .contentShape(Rectangle())
        }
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

    private func dayLeaves(_ step: Step) -> [BookLeaf] {
        let day = step.day.index
        let next = step.day.chapters.first { !step.enrollment.isPartDone(day: day, $0) }
        return BookLeaf.day(step.day.chapters, now: next) { step.enrollment.isPartDone(day: day, $0) }
    }

    private func dayBook(_ step: Step) -> BookPicture {
        BookPicture(leaves: dayLeaves(step), isLarge: isLarge, word: isBold ? BoldBook.word(step.day.chapters) : nil, menu: { leaf in AnyView(leafMenu(leaf, step: step)) })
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
        let isSaved: Bool = wasDone ? ReadingLog.untick([chapter], in: context) : ReadingLog.read([chapter], ticked: true, in: context)
        guard isSaved else { return }
        Achievements.evaluate(context: context, badges: badges)
        guard dayDone else { return }
        Haptics.success()
        core.notePositiveMoment()
        finished = ReaderView.FinishedDay(planID: step.plan.id, day: day, last: chapter)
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
            VStack(alignment: .leading, spacing: isBold ? 8 : 4) {
                titleText(read.isEmpty ? T("empty.title")
                          : T("shelf.started", Shelf.started(read: read), Bible.books.count, Shelf.finished(read: read)))
                Text(T("today.noPlan"))
                    .font(.system(size: min(lineSize, 28)))
                    .foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func titleText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: WordFit.size(text, wanted: min(planSize, 32), weight: .semibold), weight: .semibold))
            .foregroundStyle(Palette.ink)
    }

    private func planLines(_ step: Step) -> some View {
        VStack(alignment: .leading, spacing: isBold ? 6 : 2) {
            titleText(step.plan.title)
            Text(state(step))
                .font(.system(size: WordFit.size(state(step), wanted: min(lineSize, 28))))
                .foregroundStyle(Palette.muted)
                .contentTransition(.numericText())
                .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: state(step))
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// Ein Satz zum Stand: Tag und Zahl der offenen Tage in einer Zeile (welche, sagt „Pläne“), sonst Tag und gelesene Kapitel.
    private func state(_ step: Step) -> String {
        if let starts = step.enrollment.progress.startText(now: nav.today) { return starts }
        guard step.isDue else { return T("plans.doneToday") }
        let open = step.enrollment.progress.openDays(now: nav.today)
        let day = step.day.index + 1
        if !open.isEmpty { return isLarge ? OpenDays.count(open) : "\(T("plan.dayOf", day, step.plan.length)) · \(OpenDays.count(open))" }
        let total = step.day.chapters.count
        let done = step.day.chapters.filter { step.enrollment.isPartDone(day: step.day.index, $0) }.count
        // Sehr große Schrift: nur Tag und Länge, die gelesenen Kapitel zeigt das Buch.
        guard total > 1, !isLarge else { return T("plan.dayOf", day, step.plan.length) }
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
