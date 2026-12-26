import SwiftUI
import SwiftData
import PhotoCore

/// Start „Lernen“: aus der Skriptseite, auf der heute am längsten etwas offen ist, der Abschnitt mit den Streifen. Darunter alles Weitere.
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
    private let clock = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private var due: [StudyCard] { Repetition.dueCards(cards, now: now) }
    private var goal: Int { storedMinutes > 0 ? storedMinutes : 20 }
    private var examLeft: Int? {
        examTime > 0 ? Repetition.daysLeft(until: Date(timeIntervalSince1970: examTime), now: now) : nil
    }

    var body: some View {
        Group {
            if cards.isEmpty { empty } else { today }
        }
        .bogenHintergrund()
        .fullScreenCover(item: $session) { session in
            LearnView(cards: session.cards, onClose: { self.session = nil })
        }
        .onReceive(clock) { now = $0 }
        .onChange(of: scenePhase) { _, phase in if phase == .active { now = .now } }
        .onChange(of: session?.id) { _, _ in now = .now }
        .task(id: decks.count) {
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
        let plain = sorted.filter { !$0.isQuestion && $0.due <= now }
        return Array((wantsQuestion ? questions + plain : plain + questions).prefix(5))
    }

    // MARK: Heute

    private var today: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    PageTitle(due.isEmpty ? T("today.none") : TN("today.title", Spot.count(due)))
                    Text(subtitle).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 12)
                if let shown {
                    section(shown.deck, shown.page).padding(.top, 24)
                }
                more.padding(.top, 36)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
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

    /// Nur der Abschnitt mit den Stellen von heute, groß und ohne Tisch. Ist noch keine Stelle gefunden, die ganze Seite.
    @ViewBuilder
    private func section(_ deck: Deck, _ number: Int) -> some View {
        let marks = deck.marks(page: number, now: now, next: due.first)
        if let place = deck.section(page: number, now: now) {
            PageWindow(page: deck.page(number), marks: marks, place: place, target: 180, zoom: typeSize.isAccessibilitySize ? 1.3 : 1.2)
                .pageEdges()
                .padding(.horizontal, -Palette.margin)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(pageLabel(deck, number))
        } else {
            SheetView(page: deck.page(number), marks: marks, label: pageLabel(deck, number))
        }
    }

    /// In größter Schrift kurz, sonst verdrängt die Zeile die Skriptseite. Minuten und Prüfung; steht dieselbe Stelle für mehrere Fragen, auch ihre Zahl.
    private var subtitle: String {
        var parts: [String] = []
        if due.isEmpty {
            if let next = Repetition.nextUp(cards, now: now) {
                parts.append(T("today.next", NextDay.name(next.date, now: now)))
            }
        } else {
            let minutes = Repetition.minutes(for: due)
            parts.append(due.count == Spot.count(due) ? TN(typeSize.isAccessibilitySize ? "today.minutes.short" : "today.minutes", minutes) : T("today.questions", due.count, minutes))
            if minutes > goal { parts.append(T("today.goal", goal)) }
        }
        if let examLeft, examLeft >= 0 { parts.append(examLeft == 0 ? T("start.exam.today") : TN("start.exam.in", examLeft)) }
        return parts.joined(separator: " ")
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
        return [Subjects.title(deck.subject), deck.title, open.isEmpty ? T("decks.nothing") : TN("decks.due", Spot.count(open))].joined(separator: ", ")
    }

    // MARK: Darunter

    private var more: some View {
        VStack(alignment: .leading, spacing: 32) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("start.decks")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
                ForEach(decks.prefix(6)) { deck in deckRow(deck) }
            }
            if let focus = Repetition.focusSubject(cards) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("start.focus")).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
                    Text(T("start.focus.body", Subjects.title(focus.subject), focus.cards.count)).foregroundStyle(Palette.muted)
                    Button(T("start.focus.button")) { session = LearnSession(cards: Repetition.session(focus.cards, minutes: goal)) }
                        .buttonStyle(.pill)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(weekText)
                Text(T("disclaimer.short"))
            }
            .font(.footnote)
            .foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var weekText: String {
        let week = Repetition.answersPerDay(reviews, now: now)
        let sum = week.reduce(0, +)
        guard sum > 0 else { return T("start.pulse.empty") }
        guard let day = week.last, day > 0 else { return TN("start.pulse.sum", sum) + "." }
        return TN("start.today", day) + ", " + TN("start.pulse.sum", sum) + "."
    }

    private func deckRow(_ deck: Deck) -> some View {
        let deckDue = Repetition.dueCards(deck.cards, now: now)
        return Button {
            session = LearnSession(cards: deckDue.isEmpty ? Repetition.session(deck.cards.shuffled(), minutes: goal) : deckDue)
        } label: {
            ValueRow(title: deck.title) {
                Text(deckDue.isEmpty ? T("decks.nothing") : TN("decks.due", Spot.count(deckDue)))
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

/// Beispielskript laden: ausprobieren ohne Foto und ohne Zustimmung zur Auswertung.
struct SampleButton: View {
    @Environment(\.modelContext) private var context

    var body: some View {
        Button {
            guard let deck = SampleDeck.makeDeck() else { return }
            context.insert(deck)
            try? context.save()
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
    }
}
