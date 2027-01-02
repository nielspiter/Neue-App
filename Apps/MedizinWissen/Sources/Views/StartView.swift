import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Start „Lernen“: aus der eigenen Skriptseite die Zeilen um die nächste Frage. Darunter alles Weitere.
struct StartView: View {
    let onScan: () -> Void
    @Query(sort: \StudyCard.due) private var cards: [StudyCard]
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]
    @Query(sort: \Review.date, order: .reverse) private var reviews: [Review]
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(StudyPlan.examKey) private var examTime = 0.0
    @AppStorage(StudyPlan.minutesKey) private var storedMinutes = 20
    @State private var session: LearnSession?
    /// Läuft mit, damit „heute“ auch nach Mitternacht und nach den 10 Minuten einer schwierigen Karte stimmt.
    @State private var now = Date.now
    /// Abschnitte der gezeigten Seite, sobald sie gelesen sind.
    @State private var sections: [String: [PageSection]] = [:]
    /// Neue Gestaltung zum Testen: Die Startseite ist schon die erste Frage.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @ScaledMetric(relativeTo: .largeTitle) private var titleScale: CGFloat = 1
    /// Neue Gestaltung: wie weit der Streifen schon abgezogen ist, 0…1.
    @State private var peeled: CGFloat = 0
    /// Neue Gestaltung: Höhe des gezeigten Ausschnitts, damit er beim Aufdecken gleich bleibt.
    @State private var pageHeight: CGFloat?
    private let clock = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private var due: [StudyCard] { Repetition.dueCards(cards, now: now) }
    private var goal: Int { storedMinutes > 0 ? storedMinutes : 20 }
    private var examLeft: Int? {
        examTime > 0 ? Repetition.daysLeft(until: Date(timeIntervalSince1970: examTime), now: now) : nil
    }

    var body: some View {
        Group {
            if LookVariant.shown(lookRaw) == .bold {
                if cards.isEmpty { boldEmpty } else { boldToday }
            } else if cards.isEmpty {
                empty
            } else {
                today
            }
        }
        .bogenHintergrund()
        .fullScreenCover(item: $session) { session in
            LearnView(session: session, onClose: { self.session = nil })
        }
        .onReceive(clock) { now = $0 }
        .onChange(of: scenePhase) { _, phase in if phase == .active { now = .now } }
        .onChange(of: session?.id) { _, id in
            now = .now
            if id == nil { peeled = 0 }
        }
        .task(id: decks.count) {
            // Solange ein Skript offen ist, sucht es selbst; hier werden alle nachgeholt.
            for deck in decks { await PlaceSearch.run(deck, in: context) }
        }
        .task {
            // Nur für automatische Bildschirmfotos (`-seedDemo YES -shotLearn YES`): Lernrunde sofort öffnen.
            guard UserDefaults.standard.bool(forKey: "shotLearn") else { return }
            try? await Task.sleep(for: .seconds(1))
            if session == nil, !cards.isEmpty { session = LearnSession(cards: shotCards) }
        }
    }

    /// Fünf Karten des Beispiels von oben nach unten; für das Foto der Fallfrage (`-shotQuestion YES`) steht sie vorn.
    private var shotCards: [StudyCard] {
        let wantsQuestion = UserDefaults.standard.bool(forKey: "shotQuestion")
        func height(_ card: StudyCard) -> CGFloat { card.place?.line.minY ?? 1 }
        let sorted = (decks.first?.cards ?? []).sorted { height($0) < height($1) }
        let questions = Array(sorted.filter(\.isQuestion).reversed())
        let plain = sorted.filter { !$0.isQuestion && $0.isDue(now) }
        return Array((wantsQuestion ? questions + plain : plain + questions).prefix(5))
    }

    // MARK: Heute

    private var today: some View {
        GeometryReader { geo in
            ScrollView {
                FoldStack(fold: geo.size.height) {
                    VStack(alignment: .leading, spacing: 6) {
                        PageTitle(due.isEmpty ? T("today.none") : TN("today.title", due.count))
                        // Größte Schrift: bleibt kleiner als der Titel.
                        Text(subtitle).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    }
                    .padding(.top, 12)
                    if let shown {
                        section(shown.deck, shown.page).padding(.top, 20)
                    }
                    more(width: geo.size.width)
                }
                .padding(.horizontal, Palette.margin)
            }
        }
        .topCover()
        .bottomArea {
            if due.isEmpty {
                Button(T("today.more")) { session = LearnSession(cards: Repetition.session(cards.shuffled(), minutes: goal)) }
                    .buttonStyle(.pill)
            } else {
                Button(T("start.learn")) { session = LearnSession(cards: Repetition.session(due, minutes: goal)) }
                    .buttonStyle(.ink)
            }
        }
    }

    /// Nur die Zeilen um die nächste Frage, so groß wie beim Lernen und ohne Tisch. Ist noch keine Stelle gefunden, die ganze Seite.
    @ViewBuilder
    private func section(_ deck: Deck, _ number: Int) -> some View {
        let next = nextCard(deck, number)
        let marks = deck.marks(page: number, now: now, next: next)
        if let place = next?.place ?? deck.section(page: number, now: now) {
            let page = deck.page(number)
            let window = PageWindow(page: page, marks: marks, place: place, target: typeSize.isAccessibilitySize ? 160 : 215,
                                    zoom: typeSize.isAccessibilitySize ? 1.3 : 1.27, reach: deck.reach(page: number), section: part(page.key, place))
                .pageEdges()
                .padding(.horizontal, -Palette.margin)
            Group {
                if let next, next.isDue(now) {
                    Button { start(next) } label: { asked(next) { window } }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(pageLabel(deck, number) + ". " + next.front)
                        .accessibilityHint(T("start.strip"))
                        .accessibilityAddTraits(.isButton)
                        .accessibilityAction { start(next) }
                } else {
                    window
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(pageLabel(deck, number))
                }
            }
            .task(id: page.key) {
                let found = await PageSections.find(page)
                if !Task.isCancelled { sections[page.key] = found }
            }
        } else {
            SheetView(page: deck.page(number), marks: marks, label: pageLabel(deck, number))
        }
    }

    /// Abschnitt um die Stelle; vom letzten Mal gemerkt, damit der Ausschnitt nicht nachrückt.
    private func part(_ key: String, _ place: Place) -> PageSection? {
        let all = sections[key] ?? PageSections.saved(key) ?? []
        return all.first { $0.contains(place.line) }
    }

    /// Unter dem Ausschnitt steht, was der grüne Streifen verdeckt: die Antwort auf diese Frage. Antippen stellt sie.
    private func asked<Window: View>(_ card: StudyCard, @ViewBuilder window: () -> Window) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            window()
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(card.front.glued).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    Text(T("start.strip")).font(.footnote).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            }
            .padding(.top, 10)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func start(_ card: StudyCard) {
        session = LearnSession(cards: Repetition.session(startingWith: card, due, minutes: goal))
    }

    /// Die nächste Frage auf dieser Seite; ist heute nichts offen, die, die als Nächstes wiederkommt.
    private func nextCard(_ deck: Deck, _ number: Int) -> StudyCard? {
        func isHere(_ card: StudyCard) -> Bool { card.page != nil && card.deck?.id == deck.id && card.sourcePhoto == number }
        return due.first(where: isHere) ?? cards.filter(isHere).min { $0.due < $1.due }
    }

    /// Kurz, damit unter der Skriptseite noch die eigenen Skripte zu sehen sind: Minuten und Prüfung.
    private var subtitle: String {
        var parts: [String] = []
        if due.isEmpty {
            if let next = Repetition.nextUp(cards, now: now) {
                parts.append(T("today.next", NextDay.name(next.date, now: now)))
            }
        } else {
            let minutes = Repetition.minutes(for: due)
            parts.append(TN("today.minutes", minutes))
            if minutes > goal { parts.append(T("today.goal", goal)) }
        }
        if let examText { parts.append(examText) }
        return parts.joined(separator: " ")
    }

    private var examText: String? {
        guard let examLeft, examLeft >= 0 else { return nil }
        return examLeft == 0 ? T("start.exam.today") : TN("start.exam.in", examLeft)
    }

    /// Seite der ältesten offenen Stelle, sonst die zuletzt fotografierte.
    private var shown: (deck: Deck, page: Int)? {
        if let card = due.first(where: { $0.page != nil }), let deck = card.deck { return (deck, card.sourcePhoto) }
        for deck in decks {
            if let page = deck.pageNumbers.first { return (deck, page) }
        }
        return nil
    }

    private func pageLabel(_ deck: Deck, _ page: Int) -> String {
        let open = due.filter { $0.deck?.id == deck.id && $0.sourcePhoto == page }
        return [Subjects.title(deck.subject), deck.title, open.isEmpty ? T("decks.nothing") : TN("decks.due", open.count)].joined(separator: ", ")
    }

    // MARK: Neue Gestaltung

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Die erste offene Frage steht schon da. Alles Weitere (Skripte, „Gezielt üben“, „Zuletzt sicher gewusst“, Woche) folgt darunter.
    private var boldToday: some View {
        let queue = TodayQueue.order(due)
        let next = queue.first
        // Unter einer Skriptseite stehen Minuten und Prüfungstag gleich dort, wo nach dem Aufdecken die Antwort erscheint; sonst über den Skripten.
        let isUnderPage: Bool = !isLarge && next?.isQuestion == false && next?.page != nil && next?.place != nil
        return GeometryReader { outer in
            // Steht der Hinweis sicher im ersten Bild unter dem Ausschnitt, bleibt unten nur der Knopf. Gemessen ohne den Bereich unten,
            // damit sich beides nicht gegenseitig verschiebt.
            let isSpread: Bool = spreads(next, isUnderPage: isUnderPage, outer: outer.size)
            // Die Skripte stehen mit im Bild, so viele Reihen, wie ganz hineinpassen. iPhone SE: wenigstens ihre Überschrift mit Zahl und
            // Pfeil, damit man weiß, dass es darunter weitergeht.
            let isTight: Bool = !isLarge && outer.size.height < QuestionFit.tallScreen
            let rows: Int = Self.shelfRows(decks.count)
            let shelf: Int = isTight && rows > 0 ? 2 : rows
            GeometryReader { geo in
                ScrollViewReader { scroll in
                    ScrollView {
                        // Auf kleinen iPhones ist die Reihe der Skripte mehr als halb so hoch wie das Bild und beginnt trotzdem ganz darunter.
                        FoldStack(fold: geo.size.height, most: isLarge ? 0.45 : 0.75, isSpread: isSpread, shelf: shelf,
                                  gap: isTight ? 12 : DeckShelf.air) {
                            if let next {
                                boldQuestion(next, queue: queue, size: geo.size, isSpread: isSpread, hasShelf: shelf > 0 && !isTight)
                            } else {
                                boldDone(size: geo.size, isSpread: isSpread)
                            }
                            if isUnderPage, !isSpread {
                                Text(subtitle).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                            }
                            // Größte Schrift: Der Hinweis steht gleich unter der Frage statt über dem Knopf.
                            if isLarge { notice.padding(.top, 20) }
                            more(width: geo.size.width, intro: next == nil || isUnderPage ? nil : subtitle, showsNotice: false, isShelf: true,
                                 onDecks: isTight ? { withAnimation { scroll.scrollTo(Self.decksID, anchor: .top) } } : nil)
                        }
                        .padding(.horizontal, Palette.margin)
                    }
                    .scrollIndicatorsFlash(onAppear: true)
                }
            }
            .topCover()
            .bottomArea { boldButtons(next, queue: queue, showsNotice: !isLarge && !isSpread) }
        }
    }

    /// Passen Frage oder Abschluss, Ausschnitt, Nebenzeile und Hinweis zusammen ins erste Bild?
    private func spreads(_ next: StudyCard?, isUnderPage: Bool, outer: CGSize) -> Bool {
        guard !isLarge else { return false }
        let room: CGFloat = outer.height - QuestionFit.barHeight
        if let next {
            return isUnderPage && QuestionFit.showsTexts(next, line: subtitle, room: room, used: headHeight, screen: outer.width, scale: titleScale)
        }
        guard let focus = doneFocus, focus.place != nil else { return false }
        let space = CGSize(width: outer.width, height: room)
        let left = QuestionFit.doneRoom(T("today.done"), doneLine, size: space, scale: titleScale)
            - QuestionFit.captionHeight(focus.caption, width: outer.width - 2 * Palette.margin)
        return left - QuestionFit.textsHeight(nil, width: outer.width - 2 * Palette.margin) >= QuestionFit.leastHeight
    }

    /// Über der Frage: Rand, eine Zeile „Frage 1 von 5“ und ihr Abstand.
    private var headHeight: CGFloat { 12 + UIFont.preferredFont(forTextStyle: .body).lineHeight }

    private var notice: some View {
        Text(T("disclaimer.short"))
            .font(.footnote)
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    @ViewBuilder
    private func boldButtons(_ next: StudyCard?, queue: [StudyCard], showsNotice: Bool) -> some View {
        VStack(spacing: 12) {
            if showsNotice { notice.multilineTextAlignment(.center) }
            if let next, next.isQuestion {
                CaseButtons(onStrike: { open(.strike, next, queue: queue, target: nil) },
                            onReveal: { open(.uncover(0), next, queue: queue, target: nil) })
            } else if let next {
                Button(T("learn.reveal")) { open(.uncover(0), next, queue: queue, target: pageHeight) }.buttonStyle(.ink)
            } else {
                Button(T("today.more")) { session = LearnSession(cards: Repetition.session(cards.shuffled(), minutes: goal)) }.buttonStyle(.pill)
            }
        }
    }

    /// Ohne sichtbaren Übergang: Die Frage bleibt stehen, nur der Streifen löst sich. Gezählt wird erst dort, wie bei jeder Runde.
    private func open(_ entry: LearnEntry, _ card: StudyCard, queue: [StudyCard], target: CGFloat?) {
        guard session == nil else { return }
        let round = Repetition.session(startingWith: card, queue, minutes: goal)
        let answered = TodayQueue.answered(cards, now: now)
        var quiet = Transaction()
        quiet.disablesAnimations = true
        withTransaction(quiet) {
            session = LearnSession(cards: round, entry: entry, before: answered, after: max(0, queue.count - round.count), target: target)
        }
    }

    @ViewBuilder
    private func boldQuestion(_ card: StudyCard, queue: [StudyCard], size: CGSize, isSpread: Bool, hasShelf: Bool) -> some View {
        if card.isQuestion {
            VStack(alignment: .leading, spacing: 12) {
                boldTitle(card, queue: queue, size: size)
                if !card.vignette.isEmpty {
                    Text(card.vignette.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.bottom, 18)
            // Die Seite schon lesen: Nach einer falschen Antwort steht ihre Stelle gleich da.
            .task(id: card.id) { if !card.isGone, card.place != nil, let page = card.page { _ = await PageLines.of(page) } }
            // Einzelne Teile, damit `FoldStack` keine Antwort am unteren Knopf anschneidet.
            ForEach(card.options.indices, id: \.self) { i in boldOption(i, card, queue: queue) }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                if isSpread { FreeSpace(1) }
                boldTitle(card, queue: queue, size: size)
                if let page = card.page, let place = card.place {
                    if isSpread { FreeSpace(2) }
                    boldPage(card, page: page, place: place, queue: queue, target: boldTarget(card, size: size, isSpread: isSpread, hasShelf: hasShelf))
                        .padding(.top, 20)
                    if isSpread {
                        FreeSpace(1)
                        Text(subtitle).font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                            .padding(.top, QuestionFit.textGap)
                        notice.padding(.top, QuestionFit.noteGap)
                        FreeSpace(2)
                    }
                } else if card.isQuoteMissing {
                    // Die ganze Seite verriete die Antwort; deshalb steht hier nur, dass die Stelle fehlt.
                    Text(T("source.missing")).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .padding(.top, 12)
                }
            }
        }
    }

    private func boldTitle(_ card: StudyCard, queue: [StudyCard], size: CGSize) -> some View {
        let answered = TodayQueue.answered(cards, now: now)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("start.question", answered + 1, answered + queue.count))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            PageTitle(card.front, size: QuestionFit.size(card.front, screen: size.width, scale: titleScale, isCase: card.isQuestion))
        }
        .padding(.top, 8)
    }

    private func boldTarget(_ card: StudyCard, size: CGSize, isSpread: Bool, hasShelf: Bool) -> CGFloat {
        if isLarge { return QuestionFit.largeHeight }
        let texts: CGFloat = isSpread ? QuestionFit.textsHeight(subtitle, width: size.width - 2 * Palette.margin) : 0
        // Ein langer Abschnitt lässt der ersten Reihe der Skripte ihren Platz.
        let below: CGFloat = texts + (isSpread && hasShelf ? QuestionFit.shelfHeight : 0)
        return QuestionFit.target(card, room: size.height, after: size.height - 20, used: headHeight + below, screen: size.width, scale: titleScale)
    }

    private func boldPage(_ card: StudyCard, page: PageRef, place: Place, queue: [StudyCard], target: CGFloat) -> some View {
        let look: PageMark.Look = peeled > 0 ? .peeled(peeled) : .covered(lifted: true)
        let marks: [PageMark] = card.deck?.asking(card, look: look, coming: queue, now: now) ?? []
        return QuestionWindow(page: page, marks: marks, place: place, target: target, reach: card.deck?.reach(page: card.sourcePhoto) ?? 0,
                              pullID: card.id.uuidString,
                              onPull: { peeled = $0 },
                              onPullEnd: { share in
                                  if share >= 0.4 {
                                      open(.uncover(share), card, queue: queue, target: target)
                                  } else {
                                      withAnimation(.easeOut(duration: 0.2)) { peeled = 0 }
                                  }
                              },
                              onPullTap: { open(.uncover(0), card, queue: queue, target: target) })
            .id(page.key)
            .onChange(of: target, initial: true) { _, new in pageHeight = new }
            .padding(.horizontal, -Palette.margin)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("learn.window.covered"))
            .accessibilityHint(T("learn.reveal"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { open(.uncover(0), card, queue: queue, target: target) }
    }

    /// Antippen antwortet; was dann folgt, zeigt das Lernen.
    private func boldOption(_ i: Int, _ card: StudyCard, queue: [StudyCard]) -> some View {
        Button { open(.pick(i), card, queue: queue, target: nil) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                LetterDot(letter: LetterDot.name(i))
                Text(card.options[i].glued).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 9)
            .frame(minHeight: 44)
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(SpokenCard.option(i, of: card, revealed: false, isStruck: false, isWrongPick: false))
    }

    /// Nichts offen: was heute geschafft ist, und die zuletzt geübte Stelle mit ihrer Frage darüber. Ohne Antwort heute die, die als Nächstes kommt.
    private func boldDone(size: CGSize, isSpread: Bool) -> some View {
        let focus = doneFocus
        return VStack(alignment: .leading, spacing: 0) {
            if isSpread { FreeSpace(1) }
            PageTitle(T("today.done")).padding(.top, 12)
            Text(doneLine).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.top, 6)
            if let focus {
                if isSpread { FreeSpace(2) }
                if let caption = focus.caption {
                    Text(caption.glued).font(.subheadline).foregroundStyle(Palette.ink)
                        .lineLimit(isLarge ? nil : 2)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .padding(.top, 20)
                }
                donePage(focus.deck, focus.page, place: focus.place, target: doneTarget(size, caption: focus.caption, isSpread: isSpread))
                    .padding(.top, focus.caption == nil ? 20 : QuestionFit.captionGap)
            }
            if isSpread {
                FreeSpace(1)
                notice.padding(.top, QuestionFit.textGap)
                FreeSpace(2)
            }
        }
    }

    @ViewBuilder
    private func donePage(_ deck: Deck, _ number: Int, place: Place?, target: CGFloat) -> some View {
        let page = deck.page(number)
        let marks = deck.marks(page: number, now: now)
        let label = pageLabel(deck, number)
        if let place {
            QuestionWindow(page: page, marks: marks, place: place, target: target, reach: deck.reach(page: number))
                .id(page.key)
                .padding(.horizontal, -Palette.margin)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(label)
        } else {
            SheetView(page: page, marks: marks, label: label)
        }
    }

    /// Was unter „Für heute bist du fertig.“ steht: Seite, Stelle und die Zeile dazu.
    private var doneFocus: (deck: Deck, page: Int, place: Place?, caption: String?)? {
        if let found = TodayQueue.finished(cards, now: now), let deck = found.card.deck {
            return (deck, found.card.sourcePhoto, found.card.place, T(found.isToday ? "today.done.seen" : "today.done.soon", found.card.front))
        }
        guard let shown else { return nil }
        return (shown.deck, shown.page, nextCard(shown.deck, shown.page)?.place ?? shown.deck.section(page: shown.page, now: now), nil)
    }

    private func doneTarget(_ size: CGSize, caption: String?, isSpread: Bool) -> CGFloat {
        if isLarge { return QuestionFit.largeHeight }
        let below: CGFloat = isSpread ? QuestionFit.textsHeight(nil, width: size.width - 2 * Palette.margin) : 0
        let left = QuestionFit.doneRoom(T("today.done"), doneLine, size: size, scale: titleScale) - below
            - QuestionFit.captionHeight(caption, width: size.width - 2 * Palette.margin)
        return min(QuestionFit.mostHeight, max(QuestionFit.leastHeight, left))
    }

    /// Was heute geschafft ist, wann die nächste Frage kommt, und der Prüfungstag.
    private var doneLine: String {
        var parts: [String] = []
        let answered: Int = TodayQueue.answered(cards, now: now)
        if answered > 0 { parts.append(TN("today.done.count", answered)) }
        if let next = Repetition.nextUp(cards, now: now) { parts.append(T("today.done.next", NextDay.name(next.date, now: now))) }
        if let examText { parts.append(examText) }
        return parts.joined(separator: " ")
    }

    /// Erstes Mal: dieselbe Seite mit dem Beispielskript, eine Stelle grün, die übrigen stille Lücken.
    private var boldEmpty: some View {
        GeometryReader { outer in
            // Zweiter Knopf „Beispiel“ samt Abstand: 48.
            let space = CGSize(width: outer.size.width, height: outer.size.height - QuestionFit.barHeight - 48)
            let below: CGFloat = QuestionFit.textsHeight(nil, width: space.width - 2 * Palette.margin)
            let isSpread: Bool = !isLarge && sampleRoom(space) - below >= QuestionFit.leastHeight
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        PageTitle(T("start.empty.title")).padding(.top, 12)
                        Text(T("start.empty.body")).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 8)
                        if isSpread { FreeSpace(1) }
                        if let place = SampleDeck.places("diabetes").first {
                            QuestionWindow(page: SampleDeck.ref("diabetes"), marks: sampleMarks, place: place,
                                           target: sampleHeight(geo.size, below: isSpread ? below : 0),
                                           reach: SampleDeck.places("diabetes").flatMap(\.answer).map(\.maxX).max() ?? 0)
                                .padding(.horizontal, -Palette.margin)
                                .padding(.top, 18)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel(T("sample.a11y"))
                        }
                        Text(T("sample.label")).font(.footnote).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 10)
                        if isSpread { FreeSpace(1) }
                        if isLarge || isSpread { notice.padding(.top, isLarge ? 20 : QuestionFit.textGap) }
                        if isSpread { FreeSpace(1) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Palette.margin)
                    .padding(.bottom, 12)
                    .frame(minHeight: isSpread ? geo.size.height : nil, alignment: .top)
                }
            }
            .topCover()
            .bottomArea {
                VStack(spacing: 4) {
                    if !isLarge, !isSpread { notice.multilineTextAlignment(.center).padding(.bottom, 8) }
                    Button(T("start.empty.button"), action: onScan).buttonStyle(.ink)
                    SampleButton()
                }
            }
        }
    }

    private var sampleMarks: [PageMark] {
        SampleDeck.marks("diabetes", known: [1]).enumerated().map { index, mark in
            var copy = mark
            if mark.look != .known { copy.look = index == 0 ? .covered(lifted: true) : .blank }
            return copy
        }
    }

    /// Was unter Titel, Text und Zeile „Beispiel“ ganz ins Bild passt, mindestens vier Zeilen.
    private func sampleHeight(_ size: CGSize, below: CGFloat) -> CGFloat {
        if isLarge { return QuestionFit.largeHeight }
        return min(QuestionFit.mostHeight, max(120, sampleRoom(size) - below))
    }

    private func sampleRoom(_ size: CGSize) -> CGFloat {
        let width = size.width - 2 * Palette.margin
        let title = QuestionFit.height(T("start.empty.title"), font: .systemFont(ofSize: 34 * min(titleScale, 1.45), weight: .semibold), width: width)
        let text = QuestionFit.height(T("start.empty.body"), font: .preferredFont(forTextStyle: .body), width: width)
        let label = QuestionFit.height(T("sample.label"), font: .preferredFont(forTextStyle: .footnote), width: width)
        let used: CGFloat = 12 + title + 8 + text + 18 + 10 + label + 12
        return size.height - used
    }

    // MARK: Darunter

    /// Einzelne Teile, damit `FoldStack` keine davon am unteren Knopf anschneidet.
    @ViewBuilder
    private func more(width: CGFloat, intro: String? = nil, showsNotice: Bool = true, isShelf: Bool = false,
                      onDecks: (() -> Void)? = nil) -> some View {
        let shownDecks = Array(decks.prefix(6))
        Group {
            if typeSize.isAccessibilitySize {
                if let first = shownDecks.first {
                    VStack(alignment: .leading, spacing: 4) {
                        introLine(intro)
                        deckTitle
                        deckRow(first)
                    }
                    .padding(.top, 28)
                }
                ForEach(shownDecks.dropFirst()) { deck in deckRow(deck) }
            } else if isShelf {
                deckShelf(shownDecks, intro: intro, width: width - 2 * Palette.margin, onDecks: onDecks)
            } else if !shownDecks.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    introLine(intro)
                    deckTitle
                    deckTiles(shownDecks, width: width - 2 * Palette.margin)
                }
                .padding(.top, 28)
            }
            // Gleich unter den Skripten, damit der Hinweis ohne Rollen zu sehen ist.
            if showsNotice {
                Text(T("disclaimer.short"))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 16)
            }
            if let focus = Repetition.focusSubject(cards) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("start.focus")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
                    Text(T("start.focus.body", Subjects.title(focus.subject), focus.cards.count)).foregroundStyle(Palette.muted)
                    Button(T("start.focus.button")) { session = LearnSession(cards: Repetition.session(focus.cards, minutes: goal)) }
                        .buttonStyle(.pill)
                }
                .padding(.top, 32)
            }
            standing
            Text(weekText)
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .padding(.top, 32)
                .padding(.bottom, 16)
        }
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Neue Gestaltung: Minuten und Prüfungstag stehen über den Skripten.
    @ViewBuilder
    private func introLine(_ text: String?) -> some View {
        if let text {
            Text(text).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.bottom, 14)
        }
    }

    /// Je Fach als Zahl der Fragen, was zuletzt sicher saß.
    @ViewBuilder
    private var standing: some View {
        let rows = Repetition.subjectStanding(cards)
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("start.standing")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 4)
                ForEach(rows, id: \.subject) { row in
                    ValueRow(title: Subjects.title(row.subject)) {
                        Text(T("exam.score", row.sure, row.total)).foregroundStyle(Palette.muted)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.top, 32)
        }
    }

    private var weekText: String {
        let week = Repetition.answersPerDay(reviews, now: now)
        let sum = week.reduce(0, +)
        guard sum > 0 else { return T("start.pulse.empty") }
        guard let day = week.last, day > 0 else { return TN("start.pulse.sum", sum) + "." }
        return TN("start.today", day) + ", " + TN("start.pulse.sum", sum) + "."
    }

    private var deckTitle: some View {
        Text(T("start.decks")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
    }

    private func learn(_ deck: Deck, due deckDue: [StudyCard]) {
        session = LearnSession(cards: deckDue.isEmpty ? Repetition.session(deck.cards.shuffled(), minutes: goal) : deckDue)
    }

    private static let tileGap: CGFloat = 12

    /// Kleine Seiten der eigenen Skripte, vier passen genau nebeneinander; weitere liegen rechts daneben.
    private func deckTiles(_ shown: [Deck], width: CGFloat) -> some View {
        let tile = (width - 3 * Self.tileGap) / 4
        let size = TileTitle.size(shown.map(\.title), width: tile)
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: Self.tileGap) {
                ForEach(shown) { deck in
                    deckTile(deck, titleSize: size)
                        .containerRelativeFrame(.horizontal, count: 4, span: 1, spacing: Self.tileGap)
                }
            }
        }
        .scrollClipDisabled()
    }

    /// Neue Gestaltung: höchstens zwei Reihen stehen mit im ersten Bild.
    private static func shelfRows(_ count: Int) -> Int { min(2, (min(count, 6) + 1) / 2) }

    private static let decksID = "decks"

    /// Neue Gestaltung: die Skripte ruhig unter einer Linie, zwei je Reihe, mit Name und Termin. Jede Reihe ist ein eigener Teil, damit
    /// `FoldStack` keine anschneidet. `onDecks` (iPhone SE): Auch die Überschrift ist ein eigener Teil und führt zur Liste hinunter.
    @ViewBuilder
    private func deckShelf(_ shown: [Deck], intro: String?, width: CGFloat, onDecks: (() -> Void)?) -> some View {
        let room: CGFloat = (width - DeckShelf.column) / 2
        let wanted: CGFloat = min(UIFont.preferredFont(forTextStyle: .callout).pointSize, 19)
        let titleSize: CGFloat = TileTitle.size(shown.map(\.title), width: room * 0.94, most: wanted)
        if let onDecks, !shown.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                if let intro { introLine(intro).padding(.top, DeckShelf.top) }
                shelfHead(onDecks)
            }
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            .id(Self.decksID)
        }
        ForEach(Array(stride(from: 0, to: shown.count, by: 2)), id: \.self) { start in
            let isFirst: Bool = start == 0 && onDecks == nil
            VStack(alignment: .leading, spacing: DeckShelf.gap) {
                if isFirst {
                    introLine(intro)
                    Text(T("start.decks")).font(.headline).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                }
                HStack(alignment: .top, spacing: DeckShelf.column) {
                    shelfItem(shown[start], titleSize: titleSize)
                    if start + 1 < shown.count {
                        shelfItem(shown[start + 1], titleSize: titleSize)
                    } else {
                        Color.clear.frame(maxWidth: .infinity, maxHeight: 1).accessibilityHidden(true)
                    }
                }
            }
            .padding(.top, isFirst ? DeckShelf.top : (start == 0 ? 0 : DeckShelf.gap))
            .overlay(alignment: .top) { if isFirst { Rectangle().fill(Palette.line).frame(height: 1) } }
        }
    }

    /// „Deine Skripte 4“ mit Pfeil nach unten.
    private func shelfHead(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(T("start.decks")).font(.headline).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Text(verbatim: "\(decks.count)").font(.subheadline).monospacedDigit().foregroundStyle(Palette.muted)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("start.decks") + ", \(decks.count)")
        .accessibilityAddTraits([.isHeader, .isButton])
        .accessibilityAction(.default, action)
    }

    private func shelfItem(_ deck: Deck, titleSize: CGFloat) -> some View {
        let deckDue = Repetition.dueCards(deck.cards, now: now)
        let status = DeckStatus.text(deck, due: deckDue, now: now)
        return Button { learn(deck, due: deckDue) } label: {
            VStack(alignment: .leading, spacing: 1) {
                Text(TileTitle.short(deck.title)).font(.system(size: titleSize, weight: .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(2)
                Text(status).font(.subheadline).foregroundStyle(deckDue.isEmpty ? Palette.muted : Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: DeckShelf.row, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .disabled(deck.cards.isEmpty)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(deck.title + ", " + status)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { learn(deck, due: deckDue) }
    }

    private func deckTile(_ deck: Deck, titleSize: CGFloat) -> some View {
        let deckDue = Repetition.dueCards(deck.cards, now: now)
        let status = DeckStatus.text(deck, due: deckDue, now: now)
        return Button { learn(deck, due: deckDue) } label: {
            VStack(alignment: .leading, spacing: 1) {
                DeckPreview(deck: deck, textSize: 7)
                    .aspectRatio(1 / PageTile.ratio, contentMode: .fit)
                    .padding(.bottom, 7)
                Text(TileTitle.short(deck.title))
                    .font(.system(size: titleSize, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(3)
                Text(status)
                    .foregroundStyle(deckDue.isEmpty ? Palette.muted : Palette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.92)
            }
            .font(.caption)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .disabled(deck.cards.isEmpty)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(deck.title + ", " + status)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { learn(deck, due: deckDue) }
    }

    /// Größte Schrift: Zeilen statt kleiner Bilder.
    private func deckRow(_ deck: Deck) -> some View {
        let deckDue = Repetition.dueCards(deck.cards, now: now)
        return Button { learn(deck, due: deckDue) } label: {
            ValueRow(title: deck.title) {
                Text(DeckStatus.text(deck, due: deckDue, now: now))
                    .foregroundStyle(deckDue.isEmpty ? Palette.muted : Palette.ink)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(deck.cards.isEmpty)
    }

    // MARK: Leer

    private var empty: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageTitle(T("start.empty.title")).padding(.top, 12)
                Text(T("start.empty.body")).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                Text(T("sample.label")).font(.footnote).foregroundStyle(Palette.muted).padding(.top, 16)
                SheetView(page: SampleDeck.ref("diabetes"), marks: SampleDeck.marks("diabetes", known: [1]), label: T("sample.a11y"))
                    .padding(.top, 14)
                Text(T("disclaimer.short")).font(.footnote).foregroundStyle(Palette.muted).padding(.top, 24)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
        }
        .topCover()
        .bottomArea {
            VStack(spacing: 4) {
                Button(T("start.empty.button"), action: onScan).buttonStyle(.ink)
                SampleButton()
            }
        }
    }
}

/// Namen unter den kleinen Seiten: alle gleich groß, so dass auch das längste Wort ganz in die Breite passt.
enum TileTitle {
    /// „Internal medicine notes: diabetes“ steht unter der kleinen Seite als „Diabetes“; der volle Name steht unter „Skripte“.
    static func short(_ title: String) -> String {
        guard title.count > 22, let colon = title.range(of: ": ", options: .backwards) else { return title }
        let rest = title[colon.upperBound...]
        guard let first = rest.first else { return title }
        return first.uppercased() + String(rest.dropFirst())
    }

    /// `most`: gewünschte Größe; ohne Angabe die der Bildunterschriften.
    static func size(_ titles: [String], width: CGFloat, most: CGFloat? = nil) -> CGFloat {
        let base = most ?? min(UIFont.preferredFont(forTextStyle: .caption1).pointSize, 14)
        let font = UIFont.systemFont(ofSize: base, weight: .semibold)
        let words = titles.flatMap { short($0).split(separator: " ") }
        let widest = words.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        guard widest > 0, width > 0 else { return base }
        let fitting = base * (width - 1) / widest
        // Nichts unter 11 Punkt, auch wenn ein sehr langes Wort dann umbricht.
        return min(base, max(11, base * 0.75, fitting))
    }
}

/// Stapelt Zeilen untereinander. Würde eine Zeile (oder die Reihe der Skripte) am unteren Rand des Bildschirms angeschnitten, beginnt sie erst darunter.
struct FoldStack: Layout {
    /// Sichtbare Höhe ohne Rollen.
    let fold: CGFloat
    /// Höchste Zeile, die nach unten rückt, als Anteil der sichtbaren Höhe.
    var most: CGFloat = 0.45
    /// Die erste Zeile füllt das Bild und verteilt den freien Platz in sich.
    var isSpread = false
    /// So viele der nächsten Zeilen (Reihen der Skripte) stehen mit im Bild, wenn sie ganz hineinpassen; sonst weniger. 0: Die erste steht allein.
    var shelf = 1
    /// Abstand der letzten gezeigten Zeile zum unteren Knopf.
    var gap: CGFloat = 12

    /// Freie Höhe, die der ersten wenigstens bleibt.
    private static let slack: CGFloat = 6

    static func spread(_ heights: [CGFloat], fold: CGFloat, shelf: Int = 1, gap: CGFloat = 12) -> [CGFloat] {
        guard let first = heights.first, first < fold else { return heights }
        let rest: [CGFloat] = Array(heights.dropFirst())
        var count: Int = min(shelf, rest.count)
        while count > 0 {
            let below: CGFloat = rest.prefix(count).reduce(0, +)
            if first + below + gap + slack <= fold { return [(fold - below - gap).rounded(.down)] + rest }
            count -= 1
        }
        return [fold] + rest
    }

    /// Oberkante jeder Zeile. Hohe Teile (Skriptseite, größte Schrift) bleiben an ihrem Platz, sonst entstünde eine große Lücke.
    static func tops(_ heights: [CGFloat], fold: CGFloat, most: CGFloat = 0.45) -> [CGFloat] {
        var y: CGFloat = 0
        return heights.map { height -> CGFloat in
            let isCut = y < fold && y + height > fold
            if isCut, height <= fold * most { y = fold }
            let top = y
            y += height
            return top
        }
    }

    private func heights(_ subviews: Subviews, width: CGFloat) -> [CGFloat] {
        let all = subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        return isSpread ? Self.spread(all, fold: fold, shelf: shelf, gap: gap) : all
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let offered = proposal.width ?? 353
        let width = offered.isFinite ? offered : 353
        let all = heights(subviews, width: width)
        let end = (Self.tops(all, fold: fold, most: most).last ?? 0) + (all.last ?? 0)
        return CGSize(width: width, height: end)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let all = heights(subviews, width: bounds.width)
        let tops = Self.tops(all, fold: fold, most: most)
        for (index, subview) in subviews.enumerated() {
            let origin = CGPoint(x: bounds.minX, y: bounds.minY + tops[index])
            subview.place(at: origin, proposal: ProposedViewSize(width: bounds.width, height: all[index]))
        }
    }
}

/// Beispielskript laden: ausprobieren ohne Foto und ohne Zustimmung zur Auswertung.
struct SampleButton: View {
    @Environment(\.modelContext) private var context
    @State private var saveFailed = false

    var body: some View {
        Button {
            guard let deck = SampleDeck.makeDeck() else { return }
            context.insert(deck)
            guard StudyStore.keep(context) else {
                // Nur das Beispiel wieder weg, andere offene Änderungen bleiben.
                context.delete(deck)
                saveFailed = true
                return
            }
            Haptics.success()
        } label: {
            Text(T("start.sample"))
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .saveFailedAlert($saveFailed)
    }
}
