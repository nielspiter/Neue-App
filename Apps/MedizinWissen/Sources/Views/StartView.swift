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
        return [Subjects.title(deck.subject), deck.title, open.isEmpty ? T("decks.nothing") : TN("decks.due", open.count)].joined(separator: ", ")
    }

    // MARK: Darunter

    /// Einzelne Teile, damit `FoldStack` keine davon am unteren Knopf anschneidet.
    @ViewBuilder
    private func more(width: CGFloat) -> some View {
        let shownDecks = Array(decks.prefix(6))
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
            Text(T("disclaimer.short"))
                .font(.footnote)
                .foregroundStyle(Palette.muted)
                .padding(.top, 16)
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

    static func size(_ titles: [String], width: CGFloat) -> CGFloat {
        let base = min(UIFont.preferredFont(forTextStyle: .caption1).pointSize, 14)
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

    /// Oberkante jeder Zeile. Hohe Teile (Skriptseite, größte Schrift) bleiben an ihrem Platz, sonst entstünde eine große Lücke.
    static func tops(_ heights: [CGFloat], fold: CGFloat) -> [CGFloat] {
        var y: CGFloat = 0
        return heights.map { height -> CGFloat in
            let isCut = y < fold && y + height > fold
            if isCut, height <= fold * 0.45 { y = fold }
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
        let end = (Self.tops(all, fold: fold).last ?? 0) + (all.last ?? 0)
        return CGSize(width: width, height: end)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let all = heights(subviews, width: bounds.width)
        let tops = Self.tops(all, fold: fold)
        for (index, subview) in subviews.enumerated() {
            let origin = CGPoint(x: bounds.minX, y: bounds.minY + tops[index])
            subview.place(at: origin, proposal: ProposedViewSize(width: bounds.width, height: all[index]))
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
