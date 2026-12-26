import SwiftUI
import SwiftData
import PhotoCore

struct LearnSession: Identifiable {
    let id = UUID()
    let cards: [StudyCard]
}

/// Lernen: die eigene Seite in voller Deckung, der einzige grüne Streifen verdeckt die gesuchte Antwort. Abziehen oder „Aufdecken“, dann nochmal / unsicher / sicher.
/// Fallfrage: Antwort antippen, nach einem Fehler eine zweite Chance, danach Begründung und die Stelle im Skript.
struct LearnView: View {
    let onClose: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var allCards: [StudyCard]
    @State private var index = 0
    @State private var revealed = false
    /// Wie weit der Streifen schon abgezogen ist, 0…1.
    @State private var peeled: CGFloat = 0
    /// Fallfrage: Der Streifen über der richtigen Antwort löst sich gerade.
    @State private var isUncovering = false
    /// Fallfrage: erste und (nach einem Fehler) zweite Wahl; ausgeschlossene Antworten.
    @State private var choice: Int?
    @State private var second: Int?
    @State private var struck: Set<Int> = []
    /// Karten der Runde, danach alles, was mit „Nochmal“ beantwortet wurde (je Karte höchstens zweimal zusätzlich).
    @State private var queue: [StudyCard]
    @State private var known: Set<UUID> = []
    @State private var seen: Set<UUID> = []
    @State private var showSource = false

    init(cards: [StudyCard], onClose: @escaping () -> Void) {
        self.onClose = onClose
        _queue = State(initialValue: cards)
    }

    private var card: StudyCard? { index < queue.count ? queue[index] : nil }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if let card {
                running(card)
            } else {
                finished
            }
        }
        .bogenHintergrund()
        .sheet(isPresented: $showSource) {
            if let card { SourceSheet(card: card) }
        }
        .task { prepareShot() }
    }

    private func running(_ card: StudyCard) -> some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if card.isQuestion {
                            questionBody(card) { showStrip(proxy) }
                        } else {
                            cardBody(card, height: geo.size.height)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 12)
                }
                // Neue Karte: wieder von oben lesen.
                .id(index)
            }
        }
        .topCover()
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .bottomArea { controls(card) }
    }

    private var header: some View {
        HStack {
            RoundButton(symbol: "xmark", label: T("learn.close"), action: onClose)
            Spacer(minLength: 12)
            Text(T("learn.progress", min(index + 1, queue.count), queue.count))
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(Palette.ink)
        }
        .padding(.horizontal, Palette.margin)
        .padding(.vertical, 6)
        .background(Palette.paper, ignoresSafeAreaEdges: .top)
    }

    // MARK: Karteikarte

    @ViewBuilder
    private func cardBody(_ card: StudyCard, height: CGFloat) -> some View {
        if let page = card.page, let place = card.place {
            // Nach dem Aufdecken ist der Knopfbereich etwas höher; der Ausschnitt soll dabei stehen bleiben.
            let room = height - (revealed ? 0 : 36)
            PageWindow(page: page, marks: marks(card, place), place: place,
                       target: isLarge ? 96 : min(360, max(180, room * share(card))), zoom: isLarge ? 1.3 : 1.27, reach: card.deck?.reach(page: card.sourcePhoto) ?? 0,
                       pullID: revealed ? nil : card.id.uuidString,
                       onPull: { peeled = $0 },
                       onPullEnd: { share in
                           if share >= 0.4 { reveal() } else { withAnimation(.easeOut(duration: 0.2)) { peeled = 0 } }
                       })
                .pageEdges()
                .contentShape(Rectangle())
                .onTapGesture { if revealed { showSource = true } }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(revealed ? T("learn.window.open", card.sourceQuote) : T("learn.window.covered"))
                .accessibilityAddTraits(revealed ? .isButton : [])
                .accessibilityHint(revealed ? T("learn.source.hint") : "")
                .accessibilityAction { if revealed { showSource = true } }
            cardText(card).padding(.horizontal, Palette.margin).padding(.top, 20)
        } else {
            cardText(card).padding(.horizontal, Palette.margin).padding(.top, isLarge ? 12 : 48)
        }
    }

    @ViewBuilder
    private func cardText(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if revealed {
                // Größte Schrift: Frage, Erläuterung und Herkunft bleiben kleiner als die Antwort.
                askedAgain(card).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                PageTitle(headline(card.back), size: card.back.count > 160 ? 22 : 30)
                if let rest = remainder(card.back) {
                    Text(rest.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                SourceNote(card: card, showsQuote: card.place == nil) { showSource = true }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            } else {
                PageTitle(card.front, size: card.front.count > 90 ? 26 : 32)
            }
        }
    }

    /// Anteil der Höhe für die Seite: Sie ist die Hauptsache. Nur bei langen Texten wird sie kürzer, damit die Antwort ins Bild passt.
    private func share(_ card: StudyCard) -> CGFloat { card.front.count + card.back.count > 190 ? 0.46 : 0.6 }

    private func askedAgain(_ card: StudyCard) -> some View {
        Text(card.front.glued).font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    /// Der erste Satz steht groß, der Rest darunter in Lesegröße.
    private func headline(_ text: String) -> String {
        let first = SourceFinder.firstSentence(text)
        return first.count < text.count ? first + "." : text
    }

    private func remainder(_ text: String) -> String? {
        let first = SourceFinder.firstSentence(text)
        guard first.count < text.count else { return nil }
        let rest = text.dropFirst(first.count + 1).trimmingCharacters(in: .whitespacesAndNewlines)
        return rest.isEmpty ? nil : rest
    }

    /// Grün ist nur die gesuchte Stelle. Was heute noch drankommt, bleibt grau verdeckt, damit es nichts verrät; Gewusstes steht offen da.
    private func marks(_ card: StudyCard, _ place: Place) -> [PageMark] {
        let look: PageMark.Look = peeled > 0 ? .peeled(peeled) : .covered(lifted: true)
        return resting(card, place) + [PageMark(id: card.id.uuidString, rects: place.answer, look: look)]
    }

    /// Andere Stellen dieser Seite, die heute noch drankommen.
    private func resting(_ card: StudyCard, _ place: Place) -> [PageMark] {
        let all = card.deck?.marks(page: card.sourcePhoto) ?? []
        let open = all.filter { mark in
            mark.look != .known && !Place(line: place.line, answer: mark.rects).overlaps(place)
        }
        return open.map { PageMark(id: $0.id, rects: $0.rects, look: .resting) }
    }

    private func reveal() {
        guard !revealed else { return }
        Haptics.tap()
        if reduceMotion {
            withAnimation(.easeOut(duration: 0.2)) { revealed = true; peeled = 1 }
        } else {
            withAnimation(.easeInOut(duration: 0.45)) { revealed = true; peeled = 1 }
        }
    }

    // MARK: Fallfrage

    private static let stripID = "strip"

    /// Rollt nur so weit, dass die Skriptstelle ganz zu sehen ist; steht sie schon da, bewegt sich nichts.
    private func showStrip(_ proxy: ScrollViewProxy) {
        withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.3)) { proxy.scrollTo(Self.stripID) }
    }

    /// Nach der Antwort bleiben nur die eigene und die richtige stehen, wie in der Prüfungsauswertung: Der Platz gehört der Skriptstelle.
    /// Ohne Stelle auf einem Foto bleiben alle Antworten stehen.
    private func shownOptions(_ card: StudyCard) -> [Int] {
        let all = Array(card.options.indices)
        guard revealed, card.page != nil, card.place != nil else { return all }
        return all.filter { $0 == card.correctIndex || isWrongPick($0, card) }
    }

    @ViewBuilder
    private func strip(_ card: StudyCard, onShown: @escaping () -> Void) -> some View {
        if let place = card.place {
            SourceLine(card: card, peels: true, others: resting(card, place), onShown: onShown) { showSource = true }
                .id(Self.stripID)
        }
    }

    private func questionBody(_ card: StudyCard, onStrip: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                if !card.vignette.isEmpty {
                    Text(card.vignette.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                }
                Text(card.front.glued).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(shownOptions(card), id: \.self) { i in option(i, card) }
                }
                if !revealed { solution(card) }
                if revealed {
                    Text(verdict(card)).font(.title3.weight(.semibold))
                        .foregroundStyle(solvedAtFirst(card) || choice == nil ? Palette.ink : Palette.redText)
                    strip(card, onShown: onStrip)
                    Text(card.back.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    SourceNote(card: card, showsQuote: card.place == nil) { showSource = true }
                }
            }
            .padding(.horizontal, Palette.margin)
        }
        .padding(.top, 14)
    }

    /// Die richtige Antwort unter dem Streifen. Wer ihn ohne Antwort abzieht, hat die Frage nicht gewusst, wie „Aufdecken“ und „Nochmal“ bei einer Karteikarte.
    private func solution(_ card: StudyCard) -> some View {
        SolutionStrip(
            title: T("exam.right"),
            letter: LetterDot.name(card.correctIndex),
            peeled: peeled,
            onPull: { if !isUncovering { peeled = $0 } },
            onPullEnd: { share in
                if share >= 0.4 {
                    openSolution()
                } else if !isUncovering {
                    withAnimation(.easeOut(duration: 0.2)) { peeled = 0 }
                }
            },
            onOpen: openSolution
        )
    }

    private func openSolution() {
        guard !revealed, !isUncovering else { return }
        Haptics.tap()
        uncover()
    }

    /// Zuerst löst sich der Streifen über der richtigen Antwort, dann folgt die Stelle im Skript.
    private func uncover() {
        guard !revealed, !isUncovering else { return }
        if reduceMotion {
            withAnimation(.easeOut(duration: 0.2)) { revealed = true }
            return
        }
        isUncovering = true
        let turn = index
        withAnimation(.easeInOut(duration: 0.4)) { peeled = 1 }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(650))
            guard index == turn, isUncovering else { return }
            isUncovering = false
            withAnimation(.easeOut(duration: 0.2)) { revealed = true }
        }
    }

    private func solvedAtFirst(_ card: StudyCard) -> Bool { choice == card.correctIndex }

    private func verdict(_ card: StudyCard) -> String {
        if choice == nil { return T("exam.unanswered") }
        if choice == card.correctIndex { return T("learn.right") }
        return second == card.correctIndex ? T("learn.right.second") : T("learn.wrong")
    }

    /// Eine Antwort: antippen wählt, zur Seite wischen streicht sie durch; antippen oder noch einmal wischen holt sie zurück.
    private func option(_ i: Int, _ card: StudyCard) -> some View {
        let isRight = revealed && i == card.correctIndex
        let isWrong = isWrongPick(i, card)
        let isStruck = struck.contains(i) && !revealed
        let isQuiet = (revealed && !isRight && !isWrong) || isStruck
        let isChosen = choice == i || second == i
        return HStack(alignment: .firstTextBaseline, spacing: 12) {
            LetterDot(letter: LetterDot.name(i), isSelected: isChosen, isStruck: isStruck)
            VStack(alignment: .leading, spacing: 3) {
                Text(AttributedString.marked(card.options[i], isRight))
                    .fontWeight(isRight ? .semibold : .regular)
                    .strikethrough(isStruck)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(isRight ? Palette.ink : (isWrong ? Palette.redText : (isQuiet ? Palette.muted : Palette.ink)))
                if isWrong, i < card.wrongExplanations.count, !card.wrongExplanations[i].isEmpty {
                    Text(card.wrongExplanations[i].glued).font(.subheadline).foregroundStyle(Palette.redText).fixedSize(horizontal: false, vertical: true)
                }
                if isRight, isChosen {
                    Text(T("learn.yours")).font(.footnote).foregroundStyle(Palette.muted)
                }
            }
            Spacer(minLength: 0)
            if isRight { Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Palette.ink) }
            if isWrong { Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(Palette.redText) }
        }
        .foregroundStyle(isWrong ? Palette.redText : (isQuiet ? Palette.muted : Palette.ink))
        .padding(.vertical, 9)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        // Kein Button: Ein Wisch innerhalb der Zeile würde sonst beim Loslassen als Antwort zählen.
        .onTapGesture { if isStruck { toggleStrike(i) } else { pick(i, card) } }
        .onSideSwipe { if !revealed, !isWrong { toggleStrike(i) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(optionLabel(i, card, isRight: isRight, isWrong: isWrong))
        .accessibilityAddTraits(isChosen ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { pick(i, card) }
        .accessibilityAction(named: Text(isStruck ? T("learn.unstrike", LetterDot.name(i)) : T("learn.strike", LetterDot.name(i)))) {
            if !revealed, !isWrong { toggleStrike(i) }
        }
    }

    private func optionLabel(_ i: Int, _ card: StudyCard, isRight: Bool, isWrong: Bool) -> String {
        var parts = ["\(LetterDot.name(i)): \(card.options[i])"]
        if struck.contains(i), !revealed { parts.append(T("learn.struck")) }
        if isRight { parts.append(T("exam.right")) }
        if isWrong {
            parts.append(T("learn.wrong"))
            if i < card.wrongExplanations.count { parts.append(card.wrongExplanations[i]) }
        }
        return parts.joined(separator: ". ")
    }

    // MARK: Knöpfe

    @ViewBuilder
    private func controls(_ card: StudyCard) -> some View {
        if card.isQuestion {
            if revealed || isUncovering {
                Button(T("learn.next")) { answer(Repetition.answer(first: choice ?? -1, second: second, of: card), card) }
                    .buttonStyle(.ink)
                    .disabled(!revealed)
            } else if choice != nil {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("learn.wrong")).font(.title3.weight(.semibold)).foregroundStyle(Palette.redText)
                    Text(T("learn.secondChance")).foregroundStyle(Palette.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Text(T("learn.pick")).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
            }
        } else if !revealed {
            Button(T("learn.reveal"), action: reveal).buttonStyle(.ink)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                // Größte Schrift: Die Knöpfe bleiben nebeneinander, sonst verdecken sie die Antwort.
                if !isLarge { Text(T("learn.howwell")).font(.subheadline).foregroundStyle(Palette.muted) }
                HStack(spacing: 8) { answerButtons(card) }
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Drei Knöpfe nebeneinander: So groß, dass jedes Wort ganz und überall gleich groß dasteht.
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }

    @ViewBuilder
    private func answerButtons(_ card: StudyCard) -> some View {
        ratingButton(T("learn.again"), .again, card)
        ratingButton(T("learn.unsure"), .unsure, card)
        ratingButton(T("learn.sure"), .sure, card)
    }

    private func ratingButton(_ title: String, _ value: Repetition.Answer, _ card: StudyCard) -> some View {
        Button { answer(value, card) } label: {
            VStack(spacing: 1) {
                Text(title).lineLimit(1).minimumScaleFactor(0.7)
                Text(nextText(value, card)).font(.footnote).fontWeight(.regular).foregroundStyle(Palette.muted)
                    .lineLimit(isLarge ? 2 : 1).minimumScaleFactor(0.7)
            }
            .frame(minHeight: 46, maxHeight: isLarge ? .infinity : nil)
        }
        .buttonStyle(.pill)
    }

    /// Wann die Stelle nach dieser Antwort wieder verdeckt wird.
    private func nextText(_ value: Repetition.Answer, _ card: StudyCard) -> String {
        if value == .again {
            return T(queue.filter { $0.id == card.id }.count < 3 ? "learn.next.soon" : "learn.next.later")
        }
        let due = Repetition.dueAfter(value, card: card, exam: StudyPlan.exam())
        return NextDay.short(due)
    }

    // MARK: Fertig

    private var dueLeft: Int { Spot.count(Repetition.dueCards(allCards)) }

    /// Karten der Runde, jede einmal.
    private var round: [StudyCard] {
        var ids: Set<UUID> = []
        return queue.filter { ids.insert($0.id).inserted }
    }

    /// Der Lohn der Runde: Alle aufgedeckten Antworten, aus dem eigenen Skript ausgeschnitten, mit dem Tag, an dem sie wiederkommen.
    private var finished: some View {
        let spots = Spot.group(round)
        let others = round.filter { $0.place == nil || $0.page == nil }
        let widest = FoundPiece.widest(spots.map(\.place))
        return ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                PageTitle(T(dueLeft == 0 ? "learn.done.title" : "learn.done.round")).padding(.top, 20)
                summary
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("learn.done.dates")).font(.headline).foregroundStyle(Palette.ink)
                    Text(T("learn.done.dates.why")).font(.subheadline).foregroundStyle(Palette.muted)
                }
                .padding(.top, 14)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(spots.enumerated()), id: \.element.id) { index, spot in
                        if let page = spot.cards[0].page {
                            foundRow(spot.cards) { FoundPiece(page: page, place: spot.place, index: index, widest: widest) }
                        }
                    }
                    ForEach(others) { card in
                        foundRow([card]) { Text(AttributedString.marked(SourceFinder.firstSentence(card.back))).foregroundStyle(Palette.ink) }
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
            .padding(.bottom, 20)
        }
        .topCover()
        .bottomArea { Button(T("common.done"), action: onClose).buttonStyle(.ink) }
    }

    /// Die Skriptseite der Runde mit allen aufgedeckten Stellen, daneben das Ergebnis; mehrere Seiten stehen darunter in einer Reihe.
    @ViewBuilder private var summary: some View {
        let pages: [RoundPage] = isLarge ? [] : RoundPage.of(round, look: { _ in .known })
        if pages.count == 1, let item = pages.first {
            HStack(alignment: .top, spacing: 18) {
                PageTile(page: item.page, marks: item.marks)
                    .frame(width: 154, height: 220)
                    .accessibilityHidden(true)
                resultText.padding(.top, 4)
            }
            .padding(.top, 6)
        } else {
            resultText
            if !pages.isEmpty { PageRow(pages: Array(pages.prefix(8)), height: 200).padding(.top, 6) }
        }
    }

    private var resultText: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("learn.done.body", known.count, seen.count))
            Text(nextLine)
        }
        .foregroundStyle(Palette.ink)
    }

    private func foundRow<Piece: View>(_ cards: [StudyCard], @ViewBuilder piece: @escaping () -> Piece) -> some View {
        let next = NextDay.short(cards.map(\.due).min() ?? .now)
        return PairRow(leading: piece) {
            Text(next).font(.subheadline).foregroundStyle(Palette.muted).fixedSize()
        }
        .padding(.vertical, 13)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(SourceFinder.firstSentence(cards[0].back)), \(next)")
    }

    private var nextLine: String {
        if dueLeft > 0 { return TN("learn.done.left", dueLeft) }
        guard let next = Repetition.nextUp(allCards) else { return "" }
        return T("learn.done.next", NextDay.name(next.date))
    }

    /// Falsch gewählt (erste oder zweite Wahl).
    private func isWrongPick(_ i: Int, _ card: StudyCard) -> Bool {
        i != card.correctIndex && (i == choice || i == second)
    }

    /// Zweistufig: Ist die erste Wahl falsch, bleibt die Lösung verdeckt und es gibt eine zweite Chance.
    private func pick(_ i: Int, _ card: StudyCard) {
        guard !revealed, !isUncovering, !isWrongPick(i, card), !struck.contains(i) else { return }
        Haptics.tick()
        let isLast = choice != nil || i == card.correctIndex
        withAnimation(.easeOut(duration: 0.2)) {
            if choice == nil { choice = i } else { second = i }
        }
        if isLast { uncover() }
    }

    private func toggleStrike(_ i: Int) {
        guard !isUncovering else { return }
        Haptics.tick()
        withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.3)) {
            if struck.contains(i) { struck.remove(i) } else { struck.insert(i) }
        }
    }

    private func answer(_ answer: Repetition.Answer, _ card: StudyCard) {
        StudyStore.record(answer, for: card, in: context)
        try? context.save()
        // Gezählt wird der erste Versuch in dieser Runde.
        if !seen.contains(card.id), answer != .again { known.insert(card.id) }
        seen.insert(card.id)
        if answer == .again, queue.filter({ $0.id == card.id }).count < 3 { queue.append(card) }
        revealed = false
        peeled = 0
        isUncovering = false
        choice = nil
        second = nil
        struck = []
        index += 1
        if index >= queue.count { Haptics.success() }
    }

    /// Nur für Bildschirmfotos: `-shotAt 2` springt, `-shotReveal YES` deckt auf, `-shotChoice right|wrong` antwortet, `-shotStrike YES` streicht zwei Antworten durch, `-shotDone YES` beendet.
    private func prepareShot() {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "shotLearn"), index == 0 else { return }
        if defaults.bool(forKey: "shotDone") {
            for (i, card) in queue.enumerated() { answer(i == 1 ? .unsure : .sure, card) }
            return
        }
        index = min(max(0, defaults.integer(forKey: "shotAt")), max(0, queue.count - 1))
        if defaults.bool(forKey: "shotReveal") { revealed = true; peeled = 1 }
        guard let card, card.isQuestion else { return }
        if defaults.bool(forKey: "shotStrike") { struck = Set(card.options.indices.filter { $0 != card.correctIndex }.prefix(2)) }
        switch defaults.string(forKey: "shotChoice") {
        case "right": pick(card.correctIndex, card)
        case "wrong": pick(card.correctIndex == 0 ? 1 : 0, card)
        default: break
        }
    }
}

/// Name eines kommenden Tages in einem Satz: „um 18:10“, „morgen“ oder „am Donnerstag, 3. Januar“.
enum NextDay {
    /// „heute“, „morgen“ oder „in 3 Tagen“.
    static func short(_ date: Date, now: Date = .now) -> String {
        let days = max(0, Repetition.daysLeft(until: date, now: now) ?? 0)
        if days == 0 { return T("learn.next.today") }
        return days == 1 ? T("learn.next.tomorrow") : T("learn.next.days", days)
    }

    static func name(_ date: Date, now: Date = .now) -> String {
        switch Repetition.daysLeft(until: date, now: now) ?? 0 {
        case ..<1: return T("day.at", date.local(date: .omitted, time: .shortened))
        case 1: return T("day.tomorrow")
        default: return T("day.on", date.local(.dateTime.weekday(.wide).day().month(.wide)))
        }
    }
}
