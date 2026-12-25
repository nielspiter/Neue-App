import SwiftUI
import SwiftData
import PhotoCore

struct LearnSession: Identifiable {
    let id = UUID()
    let cards: [StudyCard]
}

/// Lernen: Die gesuchte Zeile steht groß da, der Streifen verdeckt die Antwort. Abziehen oder „Aufdecken“, dann nochmal / unsicher / sicher.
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
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if card.isQuestion { questionBody(card) } else { cardBody(card, height: geo.size.height) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 12)
            }
            // Neue Karte: wieder von oben lesen.
            .id(index)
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
        .background {
            LinearGradient(stops: [.init(color: Palette.paper, location: 0.75), .init(color: Palette.paper.opacity(0), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .top)
        }
    }

    // MARK: Karteikarte

    @ViewBuilder
    private func cardBody(_ card: StudyCard, height: CGFloat) -> some View {
        if let page = card.page, let place = card.place {
            let windowHeight = min(330, max(190, height * (isLarge ? 0.34 : 0.56)))
            PageWindow(page: page, marks: marks(card, place), focus: place.line, lineY: windowHeight * 0.55,
                       pullID: revealed ? nil : card.id.uuidString,
                       onPull: { peeled = $0 },
                       onPullEnd: { share in
                           if share >= 0.4 { reveal() } else { withAnimation(.easeOut(duration: 0.2)) { peeled = 0 } }
                       })
                .frame(height: windowHeight)
                .onTapGesture { if revealed { showSource = true } }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(revealed ? T("learn.window.open", card.sourceQuote) : T("learn.window.covered"))
                .accessibilityAddTraits(revealed ? .isButton : [])
                .accessibilityHint(revealed ? T("learn.source.hint") : "")
                .accessibilityAction { if revealed { showSource = true } }
            cardText(card).padding(.horizontal, Palette.margin).padding(.top, 4)
        } else {
            cardText(card).padding(.horizontal, Palette.margin).padding(.top, isLarge ? 12 : 48)
        }
    }

    @ViewBuilder
    private func cardText(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if revealed {
                Text(card.front).font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                PageTitle(headline(card.back), size: card.back.count > 160 ? 22 : 30)
                if let rest = remainder(card.back) {
                    Text(rest).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                }
                SourceNote(card: card, showsQuote: card.place == nil) { showSource = true }
            } else {
                PageTitle(card.front, size: card.front.count > 90 ? 26 : 32)
            }
        }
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

    /// Die gesuchte Stelle und alle anderen dieser Seite.
    private func marks(_ card: StudyCard, _ place: Place) -> [PageMark] {
        let others = (card.deck?.marks(page: card.sourcePhoto) ?? []).filter { mark in
            !Place(line: place.line, answer: mark.rects).overlaps(place)
        }
        let look: PageMark.Look = peeled > 0 ? .peeled(peeled) : .covered(lifted: true)
        return others + [PageMark(id: card.id.uuidString, rects: place.answer, look: look)]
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

    private func questionBody(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                if !card.vignette.isEmpty {
                    Text(card.vignette).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                }
                Text(card.front).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(card.options.indices, id: \.self) { i in option(i, card) }
                }
                if revealed {
                    Text(verdict(card)).font(.title3.weight(.semibold)).foregroundStyle(solvedAtFirst(card) ? Palette.ink : Palette.redText)
                    Text(card.back).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    SourceNote(card: card, showsQuote: card.place == nil) { showSource = true }
                }
            }
            .padding(.horizontal, Palette.margin)
            if revealed, let page = card.page, let place = card.place {
                PageWindow(page: page, marks: [PageMark(id: "answer", rects: place.answer, look: .known)], focus: place.line, lineY: 78)
                    .frame(height: 156)
                    .contentShape(Rectangle())
                    .onTapGesture { showSource = true }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("learn.window.open", card.sourceQuote))
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { showSource = true }
            }
        }
        .padding(.top, 14)
    }

    private func solvedAtFirst(_ card: StudyCard) -> Bool { choice == card.correctIndex }

    private func verdict(_ card: StudyCard) -> String {
        if choice == card.correctIndex { return T("learn.right") }
        return second == card.correctIndex ? T("learn.right.second") : T("learn.wrong")
    }

    /// Eine Antwort: antippen wählt, zur Seite wischen schließt sie aus, noch einmal wischen holt sie zurück.
    private func option(_ i: Int, _ card: StudyCard) -> some View {
        let isRight = revealed && i == card.correctIndex
        let isWrong = isWrongPick(i, card)
        let isStruck = struck.contains(i) && !revealed
        let isQuiet = (revealed && !isRight && !isWrong) || isStruck
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(LetterDot.name(i)).font(.body.weight(.semibold)).frame(minWidth: 20, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(card.options[i])
                    .fontWeight(isRight ? .semibold : .regular)
                    .strikethrough(isStruck, color: Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, isRight ? 5 : 0)
                    .padding(.vertical, isRight ? 2 : 0)
                    .background(isRight ? Palette.marker : Color.clear, in: RoundedRectangle(cornerRadius: 3, style: .continuous))
                    .foregroundStyle(isRight ? Palette.ink : (isWrong ? Palette.redText : (isQuiet ? Palette.muted : Palette.ink)))
                if isWrong, i < card.wrongExplanations.count, !card.wrongExplanations[i].isEmpty {
                    Text(card.wrongExplanations[i]).font(.subheadline).foregroundStyle(Palette.redText).fixedSize(horizontal: false, vertical: true)
                }
                if isRight, choice == i || second == i {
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
        .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { value in
            guard !revealed, !isWrong, abs(value.translation.width) > 50,
                  abs(value.translation.width) > abs(value.translation.height) * 1.5 else { return }
            toggleStrike(i)
        })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(optionLabel(i, card, isRight: isRight, isWrong: isWrong))
        .accessibilityAddTraits(choice == i || second == i ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { pick(i, card) }
        .accessibilityAction(named: Text(isStruck ? T("learn.unstrike", LetterDot.name(i)) : T("learn.strike", LetterDot.name(i)))) {
            if !revealed, !isWrong { toggleStrike(i) }
        }
    }

    private func optionLabel(_ i: Int, _ card: StudyCard, isRight: Bool, isWrong: Bool) -> String {
        var parts = ["\(LetterDot.name(i)): \(card.options[i])"]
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
            if revealed {
                Button(T("learn.next")) { answer(Repetition.answer(first: choice ?? -1, second: second, of: card), card) }
                    .buttonStyle(.ink)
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
                Text(T("learn.howwell")).font(.subheadline).foregroundStyle(Palette.muted)
                if isLarge {
                    VStack(spacing: 8) { answerButtons(card) }
                } else {
                    HStack(spacing: 8) { answerButtons(card) }
                }
            }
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
                Text(nextText(value, card)).font(.footnote).fontWeight(.regular).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(minHeight: 46)
        }
        .buttonStyle(.pill)
    }

    /// Wann die Stelle nach dieser Antwort wieder verdeckt wird.
    private func nextText(_ value: Repetition.Answer, _ card: StudyCard) -> String {
        if value == .again {
            return T(queue.filter { $0.id == card.id }.count < 3 ? "learn.next.soon" : "learn.next.later")
        }
        let due = Repetition.dueAfter(value, card: card, exam: StudyPlan.exam())
        let days = max(0, Repetition.daysLeft(until: due) ?? 0)
        if days == 0 { return T("learn.next.today") }
        return days == 1 ? T("learn.next.tomorrow") : T("learn.next.days", days)
    }

    // MARK: Fertig

    private var dueLeft: Int { Spot.count(Repetition.dueCards(allCards)) }

    /// Seite der letzten Karte mit Foto, jetzt offen.
    private var lastPage: (page: PageRef, marks: [PageMark])? {
        guard let card = queue.last(where: { $0.page != nil && $0.place != nil }), let page = card.page, let deck = card.deck else { return nil }
        return (page, deck.marks(page: card.sourcePhoto))
    }

    private var finished: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if let lastPage {
                    SheetView(page: lastPage.page, marks: lastPage.marks)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(height: isLarge ? 260 : 430, alignment: .top)
                        // Unten abschneiden, seitlich darf die Seite über den Rand ragen.
                        .mask { Rectangle().padding(.horizontal, -80).padding(.top, -40) }
                        .overlay(alignment: .bottom) {
                            LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                                .frame(height: 170)
                                .padding(.horizontal, -Palette.margin)
                        }
                        .accessibilityHidden(true)
                }
                PageTitle(T(dueLeft == 0 ? "learn.done.title" : "learn.done.round"))
                    .padding(.top, lastPage == nil ? 80 : 0)
                Text(T("learn.done.body", known.count, seen.count)).foregroundStyle(Palette.ink)
                Text(nextLine).foregroundStyle(Palette.ink)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Palette.margin)
        }
        .topCover()
        .bottomArea { Button(T("common.done"), action: onClose).buttonStyle(.ink) }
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
        guard !revealed, !isWrongPick(i, card), !struck.contains(i) else { return }
        Haptics.tick()
        withAnimation(.easeOut(duration: 0.2)) {
            if choice == nil {
                choice = i
                if i == card.correctIndex { revealed = true }
            } else {
                second = i
                revealed = true
            }
        }
    }

    private func toggleStrike(_ i: Int) {
        Haptics.tick()
        withAnimation(.easeOut(duration: 0.15)) {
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
        choice = nil
        second = nil
        struck = []
        index += 1
        if index >= queue.count { Haptics.success() }
    }

    /// Nur für Bildschirmfotos: `-shotAt 2` springt, `-shotReveal YES` deckt auf, `-shotChoice right|wrong` antwortet, `-shotDone YES` beendet.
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
        switch defaults.string(forKey: "shotChoice") {
        case "right": pick(card.correctIndex, card)
        case "wrong": pick(card.correctIndex == 0 ? 1 : 0, card)
        default: break
        }
    }
}

/// Name eines kommenden Tages in einem Satz: „um 18:10“, „morgen“ oder „am Donnerstag, 3. Januar“.
enum NextDay {
    static func name(_ date: Date, now: Date = .now) -> String {
        switch Repetition.daysLeft(until: date, now: now) ?? 0 {
        case ..<1: return T("day.at", date.local(date: .omitted, time: .shortened))
        case 1: return T("day.tomorrow")
        default: return T("day.on", date.local(.dateTime.weekday(.wide).day().month(.wide)))
        }
    }
}
