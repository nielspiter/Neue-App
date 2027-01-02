import SwiftUI
import SwiftData
import PhotoCore

struct LearnSession: Identifiable {
    let id = UUID()
    let cards: [StudyCard]
    /// Neue Gestaltung: Die erste Frage stand schon auf der Startseite.
    var entry: LearnEntry = .plain
    /// Heute schon beantwortet und heute nach dieser Runde noch offen, damit die Zählung der Startseite weiterläuft.
    var before = 0
    var after = 0
    /// Höhe des Fotos auf der Startseite.
    var target: CGFloat?
}

/// Lernen: die eigene Seite in voller Deckung, der einzige grüne Streifen verdeckt die gesuchte Antwort. Abziehen oder „Aufdecken“, dann nochmal / unsicher / sicher.
/// Fallfrage: Antwort antippen, nach einem Fehler eine zweite Chance, danach Begründung und die Stelle im Skript.
struct LearnView: View {
    let onClose: () -> Void
    private let session: LearnSession

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme
    @ScaledMetric(relativeTo: .largeTitle) private var titleScale: CGFloat = 1
    @State private var hasEntered = false
    @Query private var allCards: [StudyCard]
    @State private var revealed = false
    /// Wie weit der Streifen schon abgezogen ist, 0…1.
    @State private var peeled: CGFloat = 0
    /// Fallfrage: Der Streifen über der richtigen Antwort löst sich gerade.
    @State private var isUncovering = false
    /// Fallfrage: erste und (nach einem Fehler) zweite Wahl; ausgeschlossene Antworten.
    @State private var choice: Int?
    @State private var second: Int?
    @State private var struck: Set<Int> = []
    /// „Antworten ausschließen“ ist an: Ein Tipp streicht durch, statt zu wählen.
    @State private var isStriking = false
    @State private var run: LearnRound
    @State private var showSource = false
    @State private var saveFailed = false
    /// Skriptstelle zur laufenden Fallfrage, vorbereitet für den Fall einer falschen Antwort.
    @State private var hint: ScriptHint?
    /// Neue Gestaltung zum Testen.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung: Nach dem ersten Fehler ist der Fall zugeklappt; hier hat man ihn wieder geöffnet.
    @State private var showsCase = false
    /// Neue Gestaltung: Farbe des Papiers hinter der Kopfzeile.
    @State private var shade: PaperShade?
    /// Neue Gestaltung: Höhe der Kopfzeile über dem Foto. Vom Start her gleitet sie auf, damit die Seite nicht springt.
    @State private var cover: CGFloat = StageFit.header

    init(session: LearnSession, onClose: @escaping () -> Void) {
        self.session = session
        self.onClose = onClose
        _run = State(initialValue: LearnRound(session.cards))
        // Auf der Startseite schon ein Stück abgezogen: hier von dort weiter.
        if case .uncover(let share) = session.entry {
            _peeled = State(initialValue: share)
            if session.target != nil { _cover = State(initialValue: 0) }
        }
    }

    init(cards: [StudyCard], onClose: @escaping () -> Void) {
        self.init(session: LearnSession(cards: cards), onClose: onClose)
    }

    private var card: StudyCard? { run.card }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        Group {
            if let card {
                if isBold, !card.isQuestion { boldRunning(card) } else { running(card) }
            } else {
                finished
            }
        }
        .bogenHintergrund()
        .sheet(isPresented: $showSource) {
            // Auch die ganze Seite verrät nichts, was in der Runde noch kommt.
            if let card { SourceSheet(card: card, covered: resting(card, card.place)) }
        }
        .saveFailedAlert($saveFailed)
        .task {
            prepareShot()
            enter()
        }
    }

    private func running(_ card: StudyCard) -> some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if card.isQuestion {
                            if isBold, !revealed {
                                boldQuestion(card)
                            } else {
                                questionBody(card) { showStrip(proxy) }
                            }
                        } else {
                            cardBody(card, height: geo.size.height)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 12)
                }
                // Neue Karte: wieder von oben lesen.
                .id(run.index)
                // Nach dem ersten Fehler steht oben, dass es weitergeht. In größter Schrift steht es unten, dort bliebe die Begründung sonst nicht im Bild.
                // Neue Gestaltung: Die Begründung steht gleich unter diesem Satz, also immer nach oben.
                .onChange(of: choice) { _, _ in
                    guard isSecondTry(card), !isLarge || isBold else { return }
                    withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.3)) { proxy.scrollTo(Self.topID, anchor: .top) }
                }
                .task(id: run.index) { await prepareHint(card) }
            }
        }
        .topCover()
        .safeAreaInset(edge: .top, spacing: 0) { header() }
        .bottomArea { controls(card) }
    }

    private func header(_ fill: Color = Palette.paper) -> some View {
        HStack {
            RoundButton(symbol: "xmark", label: T("learn.close"), action: onClose)
            Spacer(minLength: 12)
            Text(T("learn.progress", session.before + min(run.index + 1, run.queue.count), session.before + run.queue.count + session.after))
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(Palette.ink)
        }
        .padding(.horizontal, Palette.margin)
        .padding(.vertical, 6)
        .background(fill, ignoresSafeAreaEdges: .top)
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
                .accessibilityLabel(SpokenCard.window(card, revealed: revealed, others: resting(card, place)))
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
                PageTitle(Self.headline(card.back), size: card.back.count > 160 ? 22 : 30)
                if let rest = Self.remainder(card.back) {
                    Text(rest.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
                SourceNote(card: card) { showSource = true }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            } else {
                PageTitle(card.front, size: card.front.count > 90 ? 26 : 32)
            }
        }
    }

    /// Anteil der Höhe für die Seite: Sie ist die Hauptsache. Nur bei langen Texten wird sie kürzer, damit die Antwort ins Bild passt.
    private func share(_ card: StudyCard) -> CGFloat { card.front.count + card.back.count > 190 ? 0.46 : 0.6 }

    private func askedAgain(_ card: StudyCard) -> some View {
        Text(card.front.glued).font(.subheadline).foregroundStyle(isBold ? Palette.soft : Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    /// Der erste Satz steht groß, der Rest darunter in Lesegröße.
    static func headline(_ text: String) -> String {
        let first = SourceFinder.firstSentence(text)
        return first.count < text.count ? first + "." : text
    }

    static func remainder(_ text: String) -> String? {
        let first = SourceFinder.firstSentence(text)
        guard first.count < text.count else { return nil }
        let rest = text.dropFirst(first.count + 1).trimmingCharacters(in: .whitespacesAndNewlines)
        return rest.isEmpty ? nil : rest
    }

    /// Grün ist nur die gesuchte Stelle. Was heute oder in dieser Runde noch drankommt, bleibt grau verdeckt, damit es nichts verrät; Gewusstes steht offen da.
    private func marks(_ card: StudyCard, _ place: Place) -> [PageMark] {
        let look: PageMark.Look = peeled > 0 ? .peeled(peeled) : .covered(lifted: true)
        return resting(card, place) + [PageMark(id: card.id.uuidString, rects: place.answer, look: look)]
    }

    /// Andere Stellen dieser Seite, die heute oder in dieser Runde noch drankommen.
    private func resting(_ card: StudyCard, _ place: Place?) -> [PageMark] {
        if isBold { return card.deck?.unasked(around: place, of: card, coming: run.coming, answered: run.seen) ?? [] }
        return card.deck?.resting(around: place, of: card, coming: run.coming) ?? []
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

    // MARK: Karteikarte, neue Gestaltung

    private static let pageID = "page"

    static func answerSize(_ text: String) -> CGFloat { text.count > 160 ? 22 : 26 }

    /// Die Startseite war schon die erste Frage: Was dort gedrückt wurde, geschieht hier, und gezählt wird wie immer.
    private func enter() {
        guard !hasEntered, let card else { return }
        hasEntered = true
        if cover < StageFit.header {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { cover = StageFit.header }
        }
        switch session.entry {
        case .plain: break
        case .uncover:
            if card.isQuestion { openSolution() } else { reveal() }
        case .pick(let i): pick(i, card)
        case .strike: isStriking = true
        }
    }

    /// Wie der Start: oben die eigene Seite, die Kopfzeile auf ihrem ruhigen Papier, darunter die Karte. Aufgedeckt steht dort die Antwort groß,
    /// und unten kommen die drei Knöpfe zur Selbsteinschätzung dazu. Ohne Stelle auf einem Foto stehen die Texte gleich unter der Kopfzeile.
    private func boldRunning(_ card: StudyCard) -> some View {
        GeometryReader { geo in
            let hasPhoto: Bool = card.page != nil && card.place != nil
            let isPinned: Bool = pinsReveal(card, size: geo.size, hasPhoto: hasPhoto)
            let tone: Color = hasPhoto ? paperTone(card) : Palette.paper
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if let page = card.page, let place = card.place {
                            boldPhoto(card, page: page, place: place, height: photoHeight(card, size: geo.size))
                            StageCard { boldText(card, screen: geo.size.width, isPinned: isPinned) }
                                .padding(.top, -StageFit.overlap)
                        } else {
                            boldText(card, screen: geo.size.width, isPinned: isPinned)
                                .padding(.horizontal, Palette.margin)
                                .padding(.top, StageFit.header + 8)
                                .padding(.bottom, 12)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                // Neue Karte: wieder von oben lesen.
                .id(run.index)
                // Passt die Antwort nicht unter das Foto, rückt alles nur so weit nach oben, dass die Stelle im Skript noch zu sehen ist.
                // Passt alles, bewegt sich nichts.
                .onChange(of: revealed) { _, isOpen in
                    guard isOpen, hasPhoto else { return }
                    Task { @MainActor in
                        // Erst wenn Antwort und Knöpfe ihren Platz haben.
                        try? await Task.sleep(for: .milliseconds(60))
                        withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.45)) { proxy.scrollTo(Self.pageID, anchor: .top) }
                    }
                }
                .background { if hasPhoto { StageBackdrop(tone: tone) } }
                .bottomArea(isShown: revealed || isPinned) { controls(card) }
            }
            .overlay(alignment: .top) {
                VStack(spacing: 0) {
                    header(tone)
                        .opacity(Double(cover / StageFit.header))
                    LinearGradient(colors: [tone, tone.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 12).allowsHitTesting(false)
                        .opacity(Double(cover / StageFit.header))
                }
            }
        }
    }

    private func paperTone(_ card: StudyCard) -> Color {
        let isDark: Bool = scheme == .dark
        return PaperShade.shown(shade ?? PaperShade.known(card.page, isDark: isDark), isDark: isDark)
    }

    /// Größte Schrift oder eine sehr lange Frage: „Aufdecken“ steht fest am unteren Rand.
    private func pinsReveal(_ card: StudyCard, size: CGSize, hasPhoto: Bool) -> Bool {
        let closed: CGFloat = QuestionFit.closedHeight(card.front, screen: size.width, scale: titleScale)
        return isLarge || size.height - closed < (hasPhoto ? StageFit.least : StageFit.header)
    }

    /// Die erste Seite ist so hoch wie auf dem Start, damit beim Aufdecken nichts springt. Danach so, dass auch Antwort und Knöpfe Platz haben.
    private func photoHeight(_ card: StudyCard, size: CGSize) -> CGFloat {
        if isLarge { return StageFit.largeHeight }
        if run.index == 0, let target = session.target { return target }
        let closed: CGFloat = QuestionFit.closedHeight(card.front, screen: size.width, scale: titleScale)
        let open: CGFloat = QuestionFit.openHeight(card, screen: size.width, scale: titleScale)
        return StageFit.photo(room: size.height, card: max(closed, open))
    }

    @ViewBuilder
    private func boldText(_ card: StudyCard, screen: CGFloat, isPinned: Bool) -> some View {
        if revealed {
            VStack(alignment: .leading, spacing: 10) {
                askedAgain(card).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                boldAnswer(card)
            }
        } else {
            VStack(alignment: .leading, spacing: QuestionFit.gap) {
                PageTitle(card.front, size: QuestionFit.size(card.front, screen: screen, scale: titleScale))
                if !isPinned { StageButton(title: T("learn.reveal"), action: reveal) }
            }
        }
    }

    private func boldPhoto(_ card: StudyCard, page: PageRef, place: Place, height: CGFloat) -> some View {
        let look: PageMark.Look = peeled > 0 ? .peeled(peeled) : .covered(lifted: true)
        let marks: [PageMark] = card.deck?.asking(card, look: look, coming: run.coming, answered: run.seen) ?? []
        return StagePhoto(page: page, marks: marks, place: place, askedID: card.id.uuidString, question: revealed ? nil : card.front, cover: cover,
                          pullID: revealed ? nil : card.id.uuidString,
                          onShade: { shade = $0 },
                          onPull: { peeled = $0 },
                          onPullEnd: { share in
                              if share >= 0.4 { reveal() } else { withAnimation(.easeOut(duration: 0.2)) { peeled = 0 } }
                          },
                          onPullTap: reveal)
            .frame(height: height + StageFit.overlap)
            .contentShape(Rectangle())
            .onTapGesture { if revealed { showSource = true } }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(SpokenCard.window(card, revealed: revealed, others: resting(card, place)))
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(T(revealed ? "learn.source.hint" : "learn.reveal"))
            .accessibilityAction { if revealed { showSource = true } else { reveal() } }
            .overlay(alignment: .top) { scrollMark(height) }
    }

    /// So weit darf die Seite beim Aufdecken höchstens nach oben rücken: Die Stelle bleibt unter der Kopfzeile stehen.
    private func scrollMark(_ height: CGFloat) -> some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: max(0, height / 2 - StageFit.header - 40))
            Color.clear.frame(height: 1).id(Self.pageID)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func boldAnswer(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            PageTitle(Self.headline(card.back), size: Self.answerSize(card.back))
            if let rest = Self.remainder(card.back) {
                Text(rest.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            SourceNote(card: card, isClear: true) { showSource = true }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    // MARK: Fallfrage

    private static let stripID = "strip"
    private static let topID = "top"

    /// Die erste Antwort war falsch, die zweite steht noch aus.
    private func isSecondTry(_ card: StudyCard) -> Bool {
        guard card.isQuestion, let choice else { return false }
        return !revealed && choice != card.correctIndex
    }

    /// Die Skriptstelle steht nach einer falschen Antwort schon unter der Frage.
    private func shownHint(_ card: StudyCard) -> ScriptHint? {
        guard let choice, choice != card.correctIndex, let hint, hint.cardID == card.id else { return nil }
        return hint
    }

    /// Liest die Seite, während die Frage gelesen wird.
    private func prepareHint(_ card: StudyCard) async {
        guard card.isQuestion, card.place != nil, let page = card.page else { return }
        let lines = await PageLines.of(page)
        guard !Task.isCancelled, run.card?.id == card.id else { return }
        hint = ScriptHint(card, lines: lines)
    }

    /// „Nicht ganz. Noch ein Versuch.“ gleich oben.
    private var secondTryTitle: some View {
        let wrong: Text = Text(T("learn.wrong")).foregroundStyle(Palette.redText)
        let again: Text = Text(T("learn.oneMore")).foregroundStyle(Palette.ink)
        let line: Text = wrong + Text(verbatim: " ") + again
        return line
            .font(.title2.weight(.semibold))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Der Ausschnitt, in dem die Antwort steht. Sie bleibt verdeckt, bis man den Streifen abzieht; das gilt dann als nicht gewusst.
    private func scriptHint(_ hint: ScriptHint, _ card: StudyCard, page: PageRef, place: Place, target: CGFloat = 140) -> some View {
        let strips = marks(card, place)
        let grey = hint.marks(besides: strips.flatMap(\.rects))
        let traces = isBold ? grey.map(\.quiet) : grey
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("learn.hint.script")).font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            PageWindow(page: page, marks: traces + strips, place: place, target: target, zoom: isLarge ? 1.3 : 1.27,
                       reach: card.deck?.reach(page: card.sourcePhoto) ?? 0, section: hint.section,
                       pullID: isUncovering ? nil : card.id.uuidString,
                       onPull: { peeled = $0 },
                       onPullEnd: endPull,
                       onPullTap: openSolution)
                .pageEdges()
                .padding(.horizontal, -Palette.margin)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("learn.window.covered"))
                .accessibilityHint(T("learn.reveal"))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { openSolution() }
        }
    }

    private func endPull(_ share: CGFloat) {
        if share >= 0.4 {
            openSolution()
        } else if !isUncovering {
            withAnimation(.easeOut(duration: 0.2)) { peeled = 0 }
        }
    }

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
            SourceLine(card: card, peels: true, others: resting(card, place), startsOpen: shownHint(card) != nil,
                       section: shownHint(card)?.section, onShown: onShown) { showSource = true }
                .id(Self.stripID)
        }
    }

    private func questionBody(_ card: StudyCard, onStrip: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                if isSecondTry(card) { secondTryTitle }
                if !card.vignette.isEmpty {
                    Text(card.vignette.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                }
                Text(card.front.glued).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(shownOptions(card), id: \.self) { i in option(i, card) }
                }
                if !revealed {
                    if let hint = shownHint(card), let page = card.page, let place = card.place {
                        scriptHint(hint, card, page: page, place: place)
                        StrikeButton(isOn: $isStriking)
                    } else {
                        StrikeButton(isOn: $isStriking)
                        solution(card)
                    }
                }
                if revealed {
                    Text(verdict(card)).font(.title3.weight(.semibold))
                        .foregroundStyle(solvedAtFirst(card) || choice == nil || second == card.correctIndex ? Palette.ink : Palette.redText)
                    strip(card, onShown: onStrip)
                    if !card.back.isEmpty {
                        Text(card.back.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    }
                    SourceNote(card: card, isClear: isBold) { showSource = true }
                }
            }
            .padding(.horizontal, Palette.margin)
        }
        .padding(.top, 14)
        .id(Self.topID)
    }

    /// Die richtige Antwort unter dem Streifen. Wer ihn ohne Antwort abzieht, hat die Frage nicht gewusst, wie „Aufdecken“ und „Nochmal“ bei einer Karteikarte.
    private func solution(_ card: StudyCard) -> some View {
        SolutionStrip(
            title: T("exam.right"),
            letter: LetterDot.name(card.correctIndex),
            peeled: peeled,
            onPull: { if !isUncovering { peeled = $0 } },
            onPullEnd: endPull,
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
        // Neue Gestaltung: Ohne Skriptstelle ist kein Streifen da, der sich lösen könnte.
        let hasNoStrip = isBold && card.map { shownHint($0) == nil } ?? true
        if reduceMotion || hasNoStrip {
            withAnimation(.easeOut(duration: 0.2)) { revealed = true }
            return
        }
        isUncovering = true
        let turn = run.index
        withAnimation(.easeInOut(duration: 0.4)) { peeled = 1 }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(650))
            guard run.index == turn, isUncovering else { return }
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
            LetterDot(letter: LetterDot.name(i), isSelected: isChosen, isStruck: isStruck, isWrong: isWrong)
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
        .onTapGesture { press(i, card, isStruck: isStruck) }
        .onSideSwipe { if !revealed, !isWrong { toggleStrike(i) } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(SpokenCard.option(i, of: card, revealed: revealed, isStruck: struck.contains(i), isWrongPick: isWrong))
        .accessibilityAddTraits(isChosen ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { press(i, card, isStruck: isStruck) }
        .accessibilityAction(named: Text(isStruck ? T("learn.unstrike", LetterDot.name(i)) : T("learn.strike", LetterDot.name(i)))) {
            if !revealed, !isWrong { toggleStrike(i) }
        }
    }

    /// Tippen und Doppeltippen mit VoiceOver tun dasselbe: Eine ausgeschlossene Antwort kommt zuerst zurück.
    private func press(_ i: Int, _ card: StudyCard, isStruck: Bool) {
        switch AnswerTap.of(isStruck: isStruck, isStriking: isStriking) {
        case .pick: pick(i, card)
        case .strike: if !revealed, !isWrongPick(i, card) { toggleStrike(i) }
        case .unstrike: toggleStrike(i)
        }
    }

    // MARK: Fallfrage, neue Gestaltung

    /// Solange die Lösung verdeckt ist. Nach dem Aufdecken folgt die bisherige Seite.
    private func boldQuestion(_ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if isSecondTry(card) { boldSecondTry(card) } else { boldFirstTry(card) }
        }
        .padding(.horizontal, Palette.margin)
        .padding(.top, 14)
        .id(Self.topID)
    }

    /// Erst die Frage, groß, dann der Fall: Man liest ihn schon mit dem Ziel vor Augen. Darunter nur die Antworten.
    @ViewBuilder
    private func boldFirstTry(_ card: StudyCard) -> some View {
        PageTitle(card.front, size: card.front.count > 90 ? 23 : 28)
        if !card.vignette.isEmpty { caseText(card) }
        boldOptions(Array(card.options.indices), card).padding(.top, 6)
    }

    /// Von oben nach unten: was nicht stimmte und warum, wo es im Skript steht, dann der zweite Versuch mit den übrigen Antworten.
    @ViewBuilder
    private func boldSecondTry(_ card: StudyCard) -> some View {
        let found = shownHint(card)
        secondTryTitle
        if let choice { option(choice, card) }
        if let found, let page = card.page, let place = card.place {
            scriptHint(found, card, page: page, place: place, target: UIScreen.main.bounds.height < 700 ? 100 : 140)
        }
        Text(card.front.glued).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 6)
        if !card.vignette.isEmpty {
            // Ohne Skriptstelle ist Platz genug: Der Fall bleibt offen stehen.
            if found != nil { caseButton }
            if found == nil || showsCase { caseText(card) }
        }
        boldOptions(Self.remaining(card.options.count, after: choice), card)
    }

    /// Die Antworten des zweiten Versuchs: alle außer der ersten Wahl.
    static func remaining(_ count: Int, after choice: Int?) -> [Int] { (0..<max(0, count)).filter { $0 != choice } }

    private func caseText(_ card: StudyCard) -> some View {
        Text(card.vignette.glued).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    private var caseButton: some View {
        Button {
            withAnimation(.easeInOut(duration: reduceMotion ? 0 : 0.25)) { showsCase.toggle() }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T(showsCase ? "learn.case.close" : "learn.case.open")).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: showsCase ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold))
                    .accessibilityHidden(true)
            }
            .font(.subheadline)
            .foregroundStyle(Palette.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -6)
    }

    private func boldOptions(_ indices: [Int], _ card: StudyCard) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(indices, id: \.self) { i in
                Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true)
                option(i, card)
            }
        }
    }

    /// Zwei gleich breite Knöpfe. Beim Ausschließen steht dort nur, was ein Tipp jetzt tut, und der Weg zurück.
    private var boldControls: some View {
        VStack(spacing: 10) {
            if isStriking {
                Text(T("strike.tap")).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("strike.mode.done")) { toggleStriking() }.buttonStyle(.pill)
            } else {
                CaseButtons(onStrike: toggleStriking, onReveal: openSolution)
            }
        }
        // So groß, dass beide Wörter ganz dastehen und die Leiste die Antworten nicht verdeckt.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func toggleStriking() {
        Haptics.tick()
        isStriking.toggle()
    }

    // MARK: Knöpfe

    @ViewBuilder
    private func controls(_ card: StudyCard) -> some View {
        if card.isQuestion {
            if revealed || isUncovering {
                Button(T("learn.next")) { answer(Repetition.answer(first: choice ?? -1, second: second, of: card), card) }
                    .buttonStyle(.ink)
                    .disabled(!revealed)
            } else if isBold {
                boldControls
            } else if choice != nil, isLarge {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("learn.wrong")).font(.title3.weight(.semibold)).foregroundStyle(Palette.redText)
                    Text(T("learn.secondChance")).foregroundStyle(Palette.ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else if choice != nil {
                Text(T("learn.secondPick")).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
            } else {
                Text(T("learn.pick")).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
            }
        } else if !revealed {
            Button(T("learn.reveal"), action: reveal).buttonStyle(.ink)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                // Größte Schrift: Die Knöpfe bleiben nebeneinander, sonst verdecken sie die Antwort.
                if !isLarge { Text(T("learn.howwell")).font(.subheadline).foregroundStyle(isBold ? Palette.soft : Palette.muted) }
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
                Text(nextText(value, card)).font(isBold ? .subheadline : .footnote).fontWeight(.regular)
                    .foregroundStyle(isBold ? Palette.soft : Palette.muted)
                    .lineLimit(isLarge || isBold ? 2 : 1).minimumScaleFactor(0.85)
            }
            .frame(minHeight: 46, maxHeight: isLarge || isBold ? .infinity : nil)
        }
        .buttonStyle(.pill)
    }

    /// Wann die Stelle nach dieser Antwort wieder verdeckt wird.
    private func nextText(_ value: Repetition.Answer, _ card: StudyCard) -> String {
        if value == .again {
            return T(run.returns(card) ? "learn.next.soon" : "learn.next.later")
        }
        let due = Repetition.dueAfter(value, card: card, exam: StudyPlan.exam())
        return NextDay.short(due)
    }

    // MARK: Fertig

    /// Gezählt werden überall Fragen, nicht Stellen: Zwei Fragen können unter demselben Streifen liegen.
    private var dueLeft: Int { Repetition.dueCards(allCards).count }
    private var round: [StudyCard] { run.cards }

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
                        foundRow([card]) { Text(AttributedString.marked(card.shortAnswer)).foregroundStyle(Palette.ink) }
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
            Text(T("learn.done.body", run.known.count, run.seen.count))
            Text(nextLine)
        }
        .foregroundStyle(Palette.ink)
    }

    private func foundRow<Piece: View>(_ cards: [StudyCard], @ViewBuilder piece: @escaping () -> Piece) -> some View {
        let next = NextDay.short(cards.map { $0.dueStart() }.min() ?? .now)
        return PairRow(leading: piece) {
            Text(next).font(.subheadline).foregroundStyle(Palette.muted).fixedSize()
        }
        .padding(.vertical, 13)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(cards[0].shortAnswer), \(next)")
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
        if isLast {
            uncover()
        } else {
            AccessibilityNotification.Announcement(T("learn.wrong") + " " + T("learn.oneMore")).post()
        }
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
        // Nicht gesichert: Die Karte bleibt stehen, die Antwort lässt sich noch einmal geben.
        guard StudyStore.keepOrUndo(context) else {
            saveFailed = true
            return
        }
        revealed = false
        peeled = 0
        isUncovering = false
        choice = nil
        second = nil
        struck = []
        isStriking = false
        showsCase = false
        hint = nil
        run.advance(answer)
        if run.isFinished { Haptics.success() }
    }

    /// Nur für Bildschirmfotos: `-shotAt 2` springt, `-shotReveal YES` deckt auf, `-shotChoice right|wrong|second` antwortet, `-shotStrike YES` streicht zwei Antworten durch, `-shotDone YES` beendet.
    private func prepareShot() {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "shotLearn"), run.index == 0 else { return }
        if defaults.bool(forKey: "shotDone") {
            for (i, card) in run.queue.enumerated() { answer(i == 1 ? .unsure : .sure, card) }
            return
        }
        run.index = min(max(0, defaults.integer(forKey: "shotAt")), max(0, run.queue.count - 1))
        if defaults.bool(forKey: "shotReveal") { revealed = true; peeled = 1 }
        guard let card, card.isQuestion else { return }
        if defaults.bool(forKey: "shotStrike") { struck = Set(card.options.indices.filter { $0 != card.correctIndex }.prefix(2)) }
        switch defaults.string(forKey: "shotChoice") {
        case "right": pick(card.correctIndex, card)
        case "wrong": pick(card.correctIndex == 0 ? 1 : 0, card)
        case "second":
            pick(card.correctIndex == 0 ? 1 : 0, card)
            // Erst steht die Skriptstelle da, dann folgt die richtige Antwort.
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(900))
                pick(card.correctIndex, card)
            }
        default: break
        }
    }
}

/// Name eines kommenden Tages in einem Satz: „um 18:10“, „morgen“ oder „am Donnerstag, 3. Januar“.
enum NextDay {
    /// „heute“, „morgen“ oder „in 3 Tagen“.
    static func short(_ date: Date, now: Date = .now) -> String {
        let days = max(0, Repetition.daysLeft(until: Self.start(date), now: now) ?? 0)
        if days == 0 { return T("learn.next.today") }
        return days == 1 ? T("learn.next.tomorrow") : T("learn.next.days", days)
    }

    /// Ein ganzer Kalendertag beginnt mit dem Lerntag um 4 Uhr, sonst hieße es nachts „um 00:00“.
    private static func start(_ date: Date) -> Date {
        Calendar.current.startOfDay(for: date) == date ? Repetition.opens(date) : date
    }

    static func name(_ date: Date, now: Date = .now) -> String {
        let date = Self.start(date)
        switch Repetition.daysLeft(until: date, now: now) ?? 0 {
        case ..<1: return T("day.at", date.local(date: .omitted, time: .shortened))
        case 1: return T("day.tomorrow")
        default: return T("day.on", date.local(.dateTime.weekday(.wide).day().month(.wide)))
        }
    }
}
