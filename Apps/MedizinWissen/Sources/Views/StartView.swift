import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Start „Lernen“: aus der eigenen Skriptseite die Zeilen um die nächste Frage. Darunter alles Weitere.
struct StartView: View {
    let onScan: () -> Void
    /// Zu den Skripten wechseln.
    let onDecks: () -> Void
    @Query(sort: \StudyCard.due) private var cards: [StudyCard]
    @Query(sort: \Deck.created, order: .reverse) private var decks: [Deck]
    @Query(sort: \Review.date, order: .reverse) private var reviews: [Review]
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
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
    /// Neue Gestaltung: Höhe des Fotos, damit es beim Aufdecken gleich bleibt.
    @State private var pageHeight: CGFloat?
    /// Neue Gestaltung: Farbe des Papiers hinter der Uhr.
    @State private var shade: PaperShade?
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

    private var tone: Color { PaperShade.shown(shade, isDark: scheme == .dark) }

    /// Die erste offene Frage steht schon da: oben die eigene Seite, darunter die Karte mit Frage und „Aufdecken“.
    @ViewBuilder
    private var boldToday: some View {
        let queue = TodayQueue.order(due)
        if let next = queue.first {
            if next.isQuestion { boldCase(next, queue: queue) } else { boldCard(next, queue: queue) }
        } else {
            boldDone
        }
    }

    /// Foto und Karte, darunter „Gezielt üben“, „Zuletzt sicher gewusst“ und die Woche. `isPinned`: Die Knöpfe stehen fest am unteren Rand.
    private func stage<Photo: View, Card: View, Bar: View>(isPinned: Bool, @ViewBuilder photo: @escaping () -> Photo,
                                                           @ViewBuilder card: @escaping () -> Card, @ViewBuilder bar: () -> Bar) -> some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    StageStack(fold: geo.size.height, fixed: isLarge ? StageFit.largeHeight : nil) {
                        photo()
                        StageCard(content: card)
                    }
                    if !cards.isEmpty { more(width: geo.size.width, showsDecks: false).padding(.horizontal, Palette.margin) }
                }
            }
            .scrollIndicatorsFlash(onAppear: true)
            .background { StageBackdrop(tone: tone) }
        }
        .topCover(tone)
        .bottomArea(isShown: isPinned, bar)
    }

    /// Ohne Foto: dieselben Texte gleich unter der Uhr, die Frage auf derselben Höhe wie danach beim Lernen.
    private func plain<Content: View, Bar: View>(isPinned: Bool, @ViewBuilder content: @escaping () -> Content,
                                                 @ViewBuilder bar: () -> Bar) -> some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    content()
                    more(width: geo.size.width, showsDecks: false)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 38)
                .padding(.horizontal, Palette.margin)
            }
            .scrollIndicatorsFlash(onAppear: true)
        }
        .topCover()
        .bottomArea(isShown: isPinned, bar)
    }

    /// Größte Schrift oder eine sehr lange Frage: Dann stünde der Knopf nicht sicher im ersten Bild.
    private func pins(_ card: CGFloat, room: CGFloat) -> Bool { isLarge || room - card < StageFit.least }

    private var notice: some View {
        Text(T("disclaimer.short"))
            .font(.footnote)
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Über fest stehenden Knöpfen. In größter Schrift steht der Hinweis in der Karte, sonst bliebe für die Frage kein Platz.
    @ViewBuilder
    private var barNotice: some View {
        if !isLarge { notice.multilineTextAlignment(.center) }
    }

    /// Ohne sichtbaren Übergang: Das Foto bleibt stehen, nur der Streifen löst sich. Gezählt wird erst dort, wie bei jeder Runde.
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

    private func boldCard(_ card: StudyCard, queue: [StudyCard]) -> some View {
        GeometryReader { outer in
            let screen: CGFloat = outer.size.width
            let needed: CGFloat = QuestionFit.startHeight(card.front, line: todayLine, screen: screen, scale: titleScale)
            let isPinned: Bool = pins(needed, room: outer.size.height)
            if let page = card.page, let place = card.place {
                stage(isPinned: isPinned) {
                    boldPhoto(card, page: page, place: place, queue: queue)
                } card: {
                    questionCard(card, queue: queue, screen: screen, isPinned: isPinned)
                } bar: {
                    revealBar(card, queue: queue)
                }
            } else {
                plain(isPinned: isPinned) {
                    questionCard(card, queue: queue, screen: screen, isPinned: isPinned)
                } bar: {
                    revealBar(card, queue: queue)
                }
            }
        }
    }

    private func revealBar(_ card: StudyCard, queue: [StudyCard]) -> some View {
        VStack(spacing: 12) {
            barNotice
            Button(T("learn.reveal")) { uncover(card, queue: queue) }.buttonStyle(.ink)
        }
    }

    private func uncover(_ card: StudyCard, queue: [StudyCard]) { open(.uncover(0), card, queue: queue, target: pageHeight) }

    private func questionCard(_ card: StudyCard, queue: [StudyCard], screen: CGFloat, isPinned: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            boldTitle(card, queue: queue, screen: screen)
            if card.page == nil || card.place == nil, card.isQuoteMissing {
                // Die ganze Seite verriete die Antwort; deshalb steht hier nur, dass die Stelle fehlt.
                Text(T("source.missing")).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.top, 12)
            }
            if !isPinned {
                StageButton(title: T("learn.reveal")) { uncover(card, queue: queue) }.padding(.top, QuestionFit.gap)
            }
            footer(deckName(card.deck, photo: card.page == nil ? nil : card.sourcePhoto, pdfPage: card.pdfPage), line: todayLine,
                   showsNotice: isLarge || !isPinned)
                .padding(.top, QuestionFit.gap)
        }
    }

    private func boldTitle(_ card: StudyCard, queue: [StudyCard], screen: CGFloat) -> some View {
        let answered = TodayQueue.answered(cards, now: now)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("start.question", answered + 1, answered + queue.count))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            PageTitle(card.front, size: QuestionFit.size(card.front, screen: screen, scale: titleScale, isCase: card.isQuestion))
        }
    }

    /// Prüfungstag zuerst, dann wie lange es heute dauert.
    private var todayLine: String {
        let minutes: Int = Repetition.minutes(for: due)
        var parts: [String] = []
        if let examText { parts.append(examText) }
        parts.append(TN("today.minutes", minutes))
        if minutes > goal { parts.append(T("today.goal", goal)) }
        return parts.joined(separator: " ")
    }

    /// Skript und Seite: bei einem PDF dessen Seitenzahl, sonst das wievielte Foto des Skripts. Die gedruckte Seitenzahl kennt die App nicht.
    private func deckName(_ deck: Deck?, photo: Int?, pdfPage: Int) -> String {
        guard let deck else { return "" }
        let name: String = TileTitle.short(deck.title)
        if pdfPage > 0 { return name + ", " + T("pdf.page", pdfPage) }
        guard let photo else { return name }
        return name + ", " + T("start.photo", photo)
    }

    /// Ruhiger Abschluss der Karte: Skript und Seite, der Weg zu allen Skripten, Prüfungstag und Hinweis.
    private func footer(_ name: String, line: String?, showsNotice: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onDecks) { deckLine(name) }
                .buttonStyle(.plain)
            if let line, !line.isEmpty {
                Text(line).font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, QuestionFit.textGap)
            }
            if showsNotice { notice.padding(.top, line == nil ? QuestionFit.textGap : QuestionFit.noteGap) }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func deckLine(_ name: String) -> some View {
        PairRow {
            Text(name).font(.callout.weight(.semibold)).foregroundStyle(Palette.ink)
                .lineLimit(isLarge ? nil : 1)
                .truncationMode(.middle)
                .multilineTextAlignment(.leading)
        } trailing: {
            HStack(spacing: 6) {
                Text(TN("start.decks.count", decks.count)).font(.callout)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(Palette.muted)
            .fixedSize()
        }
        .padding(.vertical, isLarge ? 10 : 0)
        .frame(minHeight: QuestionFit.rowHeight)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        .contentShape(Rectangle())
    }

    private func boldPhoto(_ card: StudyCard, page: PageRef, place: Place, queue: [StudyCard]) -> some View {
        let look: PageMark.Look = peeled > 0 ? .peeled(peeled) : .covered(lifted: true)
        let marks: [PageMark] = card.deck?.asking(card, look: look, coming: queue, now: now) ?? []
        return StagePhoto(page: page, marks: marks, place: place, askedID: card.id.uuidString, question: card.front, pullID: card.id.uuidString,
                          onShade: { shade = $0 },
                          onPull: { peeled = $0 },
                          onPullEnd: { share in
                              if share >= 0.4 {
                                  open(.uncover(share), card, queue: queue, target: pageHeight)
                              } else {
                                  withAnimation(.easeOut(duration: 0.2)) { peeled = 0 }
                              }
                          },
                          onPullTap: { uncover(card, queue: queue) })
            .id(page.key)
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, new in pageHeight = max(0, new - StageFit.overlap) }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("learn.window.covered"))
            .accessibilityHint(T("learn.reveal"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { uncover(card, queue: queue) }
    }

    /// Fallfrage: Frage, Fall und Antworten brauchen den ganzen Platz; ihre Skriptstelle kommt nach der Antwort.
    private func boldCase(_ card: StudyCard, queue: [StudyCard]) -> some View {
        GeometryReader { geo in
            ScrollView {
                // Einzelne Teile, damit `FoldStack` keine Antwort am unteren Knopf anschneidet.
                FoldStack(fold: geo.size.height, most: isLarge ? 0.45 : 0.75) {
                    caseHead(card, queue: queue, screen: geo.size.width)
                    ForEach(card.options.indices, id: \.self) { i in boldOption(i, card, queue: queue) }
                    footer(deckName(card.deck, photo: card.page == nil ? nil : card.sourcePhoto, pdfPage: card.pdfPage), line: todayLine, showsNotice: isLarge)
                        .padding(.top, 24)
                    more(width: geo.size.width, showsDecks: false)
                }
                .padding(.horizontal, Palette.margin)
            }
            .scrollIndicatorsFlash(onAppear: true)
        }
        .topCover()
        .bottomArea {
            VStack(spacing: 12) {
                barNotice
                CaseButtons(onStrike: { open(.strike, card, queue: queue, target: nil) },
                            onReveal: { open(.uncover(0), card, queue: queue, target: nil) })
            }
        }
    }

    private func caseHead(_ card: StudyCard, queue: [StudyCard], screen: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            boldTitle(card, queue: queue, screen: screen)
            if !card.vignette.isEmpty {
                Text(card.vignette.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 18)
        // Die Seite schon lesen: Nach einer falschen Antwort steht ihre Stelle gleich da.
        .task(id: card.id) { if !card.isGone, card.place != nil, let page = card.page { _ = await PageLines.of(page) } }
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

    private struct DoneFocus {
        let deck: Deck
        let photo: Int
        var pdfPage = 0
        let place: Place?
        var caption: String?
    }

    /// Nichts offen: dieselbe Seite mit der zuletzt geübten Stelle, darunter, was heute geschafft ist. Ohne Antwort heute die Stelle, die als Nächstes kommt.
    private var boldDone: some View {
        let focus: DoneFocus? = doneFocus
        return GeometryReader { outer in
            let needed: CGFloat = QuestionFit.doneHeight(caption: focus?.caption, line: doneLine, screen: outer.size.width, scale: titleScale)
            let isPinned: Bool = pins(needed, room: outer.size.height)
            if let focus, let place = focus.place {
                stage(isPinned: isPinned) {
                    donePhoto(focus, place: place)
                } card: {
                    doneCard(focus, isPinned: isPinned)
                } bar: {
                    doneBar
                }
            } else {
                plain(isPinned: isPinned) {
                    doneCard(focus, isPinned: isPinned)
                    if let focus {
                        SheetView(page: focus.deck.page(focus.photo), marks: focus.deck.marks(page: focus.photo, now: now), label: pageLabel(focus.deck, focus.photo))
                            .padding(.top, 24)
                    }
                } bar: {
                    doneBar
                }
            }
        }
    }

    private var doneBar: some View {
        VStack(spacing: 12) {
            barNotice
            Button(T("today.more"), action: practiseMore).buttonStyle(.pill)
        }
    }

    private func practiseMore() { session = LearnSession(cards: Repetition.session(cards.shuffled(), minutes: goal)) }

    private func doneCard(_ focus: DoneFocus?, isPinned: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let caption = focus?.caption {
                Text(caption.glued).font(.subheadline).foregroundStyle(Palette.muted)
                    .lineLimit(isLarge ? nil : 2)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.bottom, 4)
            }
            PageTitle(T("today.done"), size: QuestionFit.plainTitle)
            Text(doneLine).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.top, 6)
            if !isPinned {
                StageButton(title: T("today.more"), isMain: false, action: practiseMore).padding(.top, QuestionFit.gap)
            }
            footer(deckName(focus?.deck ?? decks.first, photo: focus?.photo, pdfPage: focus?.pdfPage ?? 0), line: nil, showsNotice: isLarge || !isPinned)
                .padding(.top, QuestionFit.gap)
        }
    }

    private func donePhoto(_ focus: DoneFocus, place: Place) -> some View {
        let page = focus.deck.page(focus.photo)
        return StagePhoto(page: page, marks: focus.deck.marks(page: focus.photo, now: now), place: place, onShade: { shade = $0 })
            .id(page.key)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(pageLabel(focus.deck, focus.photo))
    }

    /// Was über „Für heute bist du fertig.“ zu sehen ist: Seite, Stelle und die Zeile dazu.
    private var doneFocus: DoneFocus? {
        if let found = TodayQueue.finished(cards, now: now), let deck = found.card.deck {
            return DoneFocus(deck: deck, photo: found.card.sourcePhoto, pdfPage: found.card.pdfPage, place: found.card.place,
                             caption: T(found.isToday ? "today.done.seen" : "today.done.soon", found.card.front))
        }
        guard let shown else { return nil }
        return DoneFocus(deck: shown.deck, photo: shown.page,
                         place: nextCard(shown.deck, shown.page)?.place ?? shown.deck.section(page: shown.page, now: now))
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
            let isPinned: Bool = pins(QuestionFit.emptyHeight(screen: outer.size.width, scale: titleScale), room: outer.size.height)
            stage(isPinned: isPinned) {
                samplePhoto
            } card: {
                emptyCard(isPinned: isPinned)
            } bar: {
                VStack(spacing: 4) {
                    barNotice.padding(.bottom, 8)
                    Button(T("start.empty.button"), action: onScan).buttonStyle(.ink)
                    SampleButton()
                }
            }
        }
    }

    private func emptyCard(isPinned: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("sample.label")).font(.footnote).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 4)
            PageTitle(T("start.empty.title"), size: QuestionFit.plainTitle)
            Text(T("start.empty.body")).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            if !isPinned {
                StageButton(title: T("start.empty.button"), action: onScan).padding(.top, QuestionFit.gap)
                SampleButton().padding(.top, 4)
            }
            if isLarge || !isPinned { notice.padding(.top, QuestionFit.textGap) }
        }
    }

    @ViewBuilder
    private var samplePhoto: some View {
        let marks: [PageMark] = sampleMarks
        if let place = SampleDeck.places("diabetes").first {
            StagePhoto(page: SampleDeck.ref("diabetes"), marks: marks, place: place, askedID: marks.first?.id, question: "",
                       onShade: { shade = $0 })
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("sample.a11y"))
        } else {
            Color.clear
        }
    }

    private var sampleMarks: [PageMark] {
        SampleDeck.marks("diabetes", known: [1]).enumerated().map { index, mark in
            var copy = mark
            if mark.look != .known { copy.look = index == 0 ? .covered(lifted: true) : .blank }
            return copy
        }
    }

    // MARK: Darunter

    /// Einzelne Teile, damit `FoldStack` keine davon am unteren Knopf anschneidet.
    @ViewBuilder
    private func more(width: CGFloat, showsDecks: Bool = true) -> some View {
        let shownDecks: [Deck] = showsDecks ? Array(decks.prefix(6)) : []
        Group {
            if typeSize.isAccessibilitySize {
                if let first = shownDecks.first {
                    VStack(alignment: .leading, spacing: 4) {
                        deckTitle
                        deckRow(first)
                    }
                    .padding(.top, 28)
                }
                ForEach(shownDecks.dropFirst()) { deck in deckRow(deck) }
            } else if !shownDecks.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    deckTitle
                    deckTiles(shownDecks, width: width - 2 * Palette.margin)
                }
                .padding(.top, 28)
            }
            // Gleich unter den Skripten, damit der Hinweis ohne Rollen zu sehen ist.
            if showsDecks {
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
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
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
