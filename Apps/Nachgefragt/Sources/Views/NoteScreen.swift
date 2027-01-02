import SwiftUI
import UIKit
import PhotoCore

/// Eine Antwort. Frage: Überschrift, Kurzantwort und die Schritte an der geraden Schnur, unten fest „Vorlesen“.
/// Betrugs-Check: das Urteil groß, die Nachricht, der feste Rat in drei Schritten und der Anruf. Unten fest „Vorlesen“, „In Not? 112“ und
/// „Schon geklickt oder bezahlt?“. Auf niedrigen Bildschirmen, und wo die Wörter zu lang sind, steht unten nur eine schlanke Zeile, der Rest rollt mit.
/// Der gerade vorgelesene Satz ist hinterlegt.
/// Neue Gestaltung (`LookVariant.bold`, nur Betrugs-Check): Urteil, die Nachricht mit einem Satz zum Urteil, drei Regeln je Urteil. Anruf,
/// Hilfe nach einem Klick und der Notruf in eigener Zeile stehen fest unten, „Vorlesen“ fest oben rechts. Alles Weitere beginnt erst unter dem ersten Bildschirm; „Mehr dazu lesen“ rollt dorthin.
struct NoteScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(Reader.self) private var reader
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(Prefs.readAloud) private var readAloud = true
    @AppStorage(Prefs.rate) private var rate = ReadingRate.slow.rawValue
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Das Urteil ist das größte Wort der App (62 pt bei Werkseinstellung).
    @ScaledMetric(relativeTo: .largeTitle) private var verdictSize: CGFloat = 52.7
    /// „Kein klares Zeichen gefunden“ und andere lange Urteile: zwei Zeilen in 38 pt.
    @ScaledMetric(relativeTo: .largeTitle) private var longVerdictSize: CGFloat = 32.3
    @ScaledMetric(relativeTo: .body) private var playSide: CGFloat = 44
    /// Platz unter „Darum“ bis zur festen Zeile: Abstand, erste Textzeile und der weiche Auslauf (30 pt).
    @ScaledMetric(relativeTo: .title3) private var reasonsLine: CGFloat = 66
    @State private var showsMore = false
    @State private var showsReport = false
    @State private var showsAftermath = false
    /// Das Gerät kann keine Nachricht an die Vertrauensperson schicken.
    @State private var sendFailed = false
    /// Höhe des Bildschirms ohne Statusleiste; unabhängig von der festen Zeile, damit nichts hin und her springt.
    @State private var screenHeight: CGFloat = 800
    @State private var screenWidth: CGFloat = 402

    let noteID: UUID

    init(noteID: UUID) {
        self.noteID = noteID
    }

    var body: some View {
        ZStack {
            if let zettel = store.note(id: noteID).map(store.shown) {
                ScrollViewReader { scroller in
                    PageScroll(pinned: { topBar(zettel) }) { height in
                        page(zettel, pageHeight: height, scroller: scroller)
                            .padding(.horizontal, Look.gutter)
                            .padding(.bottom, Look.gap * 2)
                    }
                    .fixedFoot(fade: isBold(zettel) ? boldFade : 30) {
                        if isBold(zettel) { boldFoot(zettel) } else { foot(zettel) }
                    }
                }
                .sheet(isPresented: $showsReport) { ReportSheet(zettel: zettel).keepsTextSize() }
            } else {
                PageScroll(pinned: { BackButton() }) { _ in
                    Text(T("note.gone"))
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .padding(.horizontal, Look.gutter)
                        .padding(.top, Self.belowBack)
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { screenHeight = $0 }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { screenWidth = $0 }
        .background(Look.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showsAftermath) { AftermathSheet().keepsTextSize() }
        .onAppear {
            openNew()
            if ScreenshotSupport.showsReport { showsReport = true }
        }
        .onChange(of: asker.unreadNote) { _, _ in openNew() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { reader.pause() }
        }
        .onDisappear { reader.stop() }
    }

    /// Platz für „Zurück“, das beim Rollen stehen bleibt.
    private static let belowBack: CGFloat = 72
    /// Beim Urteil knapper: Schritte und Anruf sollen ins erste Bild.
    private static let belowBackTight: CGFloat = 62

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// iPhone SE, mini und vergrößerte Anzeige: Dort gehen die drei Schritte und der Anruf vor.
    nonisolated static func isLow(_ height: CGFloat) -> Bool { height < 740 }
    /// Auch hohe Bildschirme nehmen die schlanke Zeile, wenn „Vorlesen“ und der Notruf unten nicht nebeneinander passen:
    /// Zwei Zeilen übereinander lägen sonst auf dem Knopf „… anrufen“.
    private var isLow: Bool { Self.isLow(screenHeight) || footWouldStack }

    private var footWouldStack: Bool {
        guard !isLarge, let zettel = store.note(id: noteID).map(store.shown), zettel.mode == .scam, zettel.showsNeedLine else { return false }
        return Self.stacksFoot(width: screenWidth, words: Self.playWords, typeSize: typeSize)
    }

    /// Alle drei Wörter des Knopfs, damit die Seite beim Vorlesen nicht umspringt.
    private static var playWords: [String] { [T("note.read"), T("note.read.pause"), T("note.read.resume")] }
    /// So viel Breite braucht der Notruf neben „Vorlesen“, auf zwei Zeilen.
    nonisolated static let callWidth: CGFloat = 130

    /// Reine Rechnung zu `listenOrCall`: runder Knopf 48, Abstand 12, das längste Wort, Abstand 12 und der Notruf auf zwei Zeilen.
    nonisolated static func stacksFoot(width: CGFloat, words: [String], typeSize: DynamicTypeSize) -> Bool {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let size: CGFloat = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits).pointSize
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let widths: [CGFloat] = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }
        let word: CGFloat = widths.max() ?? 0
        let needed: CGFloat = 48 + 12 + word.rounded(.up) + 12 + callWidth
        return needed > width - 2 * Look.gutter
    }

    /// Neue Gestaltung: „Vorlesen“ steht oben rechts und bleibt beim Rollen da, so liegt es nie neben dem Notruf. Bei sehr großer Schrift
    /// steht der Knopf wie bisher auf der Seite.
    @ViewBuilder
    private func topBar(_ zettel: Zettel) -> some View {
        if isBold(zettel), !isLarge {
            ViewThatFits(in: .horizontal) {
                topRow(zettel, showsWord: true)
                topRow(zettel, showsWord: false)
            }
            .layoutPriority(1)
        } else {
            BackButton()
        }
    }

    private func topRow(_ zettel: Zettel, showsWord: Bool) -> some View {
        let symbol: String = reader.state == .speaking ? "pause.fill" : "play.fill"
        return HStack(spacing: 0) {
            BackButton()
            Spacer(minLength: 8)
            Button { toggleReading(zettel) } label: {
                if showsWord {
                    PillLabel(title: playTitle, symbol: symbol)
                } else {
                    Image(systemName: symbol)
                        .font(Look.pill)
                        .foregroundStyle(Look.ink)
                        .frame(width: 48, height: 48)
                        .background(Look.card, in: Circle())
                        .contentShape(Circle())
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(playTitle)
            .padding(.trailing, Look.gutter)
        }
    }

    private func toggleReading(_ zettel: Zettel) {
        switch reader.state {
        case .idle: speak(zettel)
        case .speaking: reader.pause()
        case .paused: reader.resume()
        }
    }

    private func deleteNote() {
        reader.stop()
        store.delete(id: noteID)
        asker.forget(noteID)
        AnswerCopies.clear()
        asker.path = []
    }

    // MARK: Inhalt

    /// Das Stück, das gerade vorgelesen wird.
    private var current: String? { reader.currentPart ?? ScreenshotSupport.readPart }

    @ViewBuilder
    private func page(_ zettel: Zettel, pageHeight: CGFloat, scroller: ScrollViewProxy) -> some View {
        if isBold(zettel) {
            boldPage(zettel, pageHeight: pageHeight) {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { scroller.scrollTo(Self.restID, anchor: .top) }
            }
        } else {
            content(zettel, pageHeight: pageHeight)
        }
    }

    private func content(_ zettel: Zettel, pageHeight: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: Look.gap) {
            if zettel.mode == .scam {
                verdictPart(zettel, pageHeight: pageHeight)
            } else {
                answerPart(zettel)
            }
            statusLines
            // Bei einer Frage in normaler Schrift stehen die Zeilen fest unten (`foot`).
            // Beim Betrugs-Check steht dort nur der Notruf, das Krisentelefon hier.
            if zettel.showsNeedLine, zettel.mode == .scam { NeedLine(part: .crisis) }
            actions(zettel)
        }
    }

    @ViewBuilder
    private var statusLines: some View {
        if asker.isWorking { WorkingBlock(showsNeed: false) { asker.cancel() } }
        NoAnswerNotice(showsAdvice: store.note(id: noteID)?.mode != .scam)
        if store.saveFailed { NoticeLine(text: T("notes.saveFailed")) }
    }

    @ViewBuilder
    private func alerts(_ zettel: Zettel) -> some View {
        if zettel.note.isEmergency { EmergencyBox(isReading: current == "emergency") }
        if zettel.showsCrisisHelp { CrisisBox() }
    }

    // MARK: Antwort auf eine Frage

    @ViewBuilder
    private func answerPart(_ zettel: Zettel) -> some View {
        let note = zettel.note
        VStack(alignment: .leading, spacing: 8) {
            Text(note.title.isEmpty ? zettel.question : note.title)
                .font(Look.noteTitle)
                .tracking(-0.6)
                .foregroundStyle(Look.ink)
                .spokenMark(current == "title")
                .accessibilityAddTraits(.isHeader)
            if !note.shortAnswer.isEmpty {
                Text(answerText(note))
                    .font(note.cleanSteps.isEmpty ? Look.lead : Look.body)
                    .foregroundStyle(note.cleanSteps.isEmpty ? Look.ink : Look.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, Self.belowBack)
        alerts(zettel)
        if isLarge, zettel.showsNeedLine { NeedLine() }
        carefulBox(note)
        if !note.cleanSteps.isEmpty { CordSteps(note.cleanSteps, prefix: "step", current: current) }
        unsurePart(note)
        shortWarning(note)
        if isLarge { rateButton }
        moreSection(note)
        VStack(alignment: .leading, spacing: 4) {
            if !zettel.question.isEmpty {
                Text(T("note.youAsked", zettel.question)).font(Look.body).foregroundStyle(Look.ink)
            }
            redactedNote(zettel)
            stampLine(zettel)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Ergebnis des Betrugs-Checks

    @ViewBuilder
    private func verdictPart(_ zettel: Zettel, pageHeight: CGFloat) -> some View {
        let note = zettel.note
        verdictHead(note)
        alerts(zettel)
        // Bei sehr großer Schrift zuerst „Vorlesen“: Wer so groß liest, hört lieber zu. Sonst steht beides fest unten (`foot`).
        if isLarge {
            player(zettel)
            if zettel.showsNeedLine { EmergencyLink() }
        }
        // Ohne Abstand: Die Schnur läuft aus der Karte durch die Schritte in den Knopf.
        VStack(spacing: 0) {
            if !isLow { messageCard(zettel).zIndex(1) }
            FixedSteps(verdict: note.verdict, isReading: current == "fixed", startsHere: isLow)
            askSomeone(zettel).zIndex(1)
        }
        if isLow {
            // Was auf hohen Bildschirmen fest unten steht, kommt hier gleich nach dem Anruf.
            if !isLarge {
                VStack(alignment: .leading, spacing: 0) {
                    if zettel.showsNeedLine { EmergencyLink() }
                    shortWarning(note)
                }
            }
            messageCard(zettel)
        }
        furtherAdvice(note)
        reasons(note, pageHeight: pageHeight)
        carefulBox(note)
        unsurePart(note)
        if isLarge { shortWarning(note) }
        moreSection(note)
        redactedNote(zettel)
        stampLine(zettel)
    }

    private func messageCard(_ zettel: Zettel) -> some View {
        MessageCard(caption: ScamWords.caption(zettel.note.verdict, source: zettel.source), message: cardText(zettel))
    }

    /// Das Urteil steht zuerst. Bei „Vorsicht“ hängt der Haken daneben, ohne Fund eine graue Lupe (gesucht, nichts gefunden; nie ein
    /// Häkchen, denn es ist keine Entwarnung). Bei sehr großer Schrift gehört die Breite dem Wort.
    private func verdictHead(_ note: HelperNote) -> some View {
        let title = ScamWords.title(note.verdict)
        let isLong = title.count > 14
        let size: CGFloat = isLong ? longVerdictSize : verdictSize
        let subFont: Font = note.verdict == .caution && !isLow ? Look.sectionTitle : Look.bodyStrong
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 12) {
                Text(title)
                    .font(.system(size: size, weight: .semibold))
                    .tracking(isLong ? -1 : -2)
                    .foregroundStyle(note.verdict.color)
                    .lineLimit(isLong ? 2 : 1)
                    .minimumScaleFactor(0.5)
                    .fixedSize(horizontal: false, vertical: true)
                    // Luft um das große Wort sparen, damit der Anruf auch auf kleinen iPhones früh kommt.
                    .padding(.vertical, isLarge || isLong ? 0 : -5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if note.verdict == .caution, !isLarge { HookPicture(scale: 0.42) }
                if note.verdict == .likelyHarmless, !isLarge {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 36, weight: .medium))
                        .foregroundStyle(note.verdict.color)
                        .accessibilityHidden(true)
                }
            }
            Group {
                Text(ScamWords.subtitle(note.verdict))
                // Ohne Fund sagte die Überschrift nur noch einmal dasselbe wie das Urteil.
                if note.verdict != .likelyHarmless { Text(note.title).spokenMark(current == "title") }
            }
            .font(isLarge ? Look.noteTitle : subFont)
            .foregroundStyle(Look.ink)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .spokenMark(current == "verdict")
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .padding(.top, Self.belowBackTight)
    }

    /// Text der Nachricht; war sie nur auf Fotos zu sehen, deren Anzahl.
    private func cardText(_ zettel: Zettel) -> String {
        if !zettel.question.isEmpty { return zettel.question }
        return photoLine(zettel) ?? ""
    }

    /// Anrufen, wenn eine Nummer eingetragen ist, sonst die Antwort jemandem schicken.
    @ViewBuilder
    private func askSomeone(_ zettel: Zettel, minHeight: CGFloat? = nil) -> some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        if let call = person.callURL {
            CallButton(title: T("scam.callTrusted", person.displayName), url: call, kind: .filled, showsPhone: true, minHeight: minHeight)
        } else {
            ShareLink(item: shareText(zettel)) { Text(T("scam.askSomeone")) }
                .buttonStyle(WordButtonStyle(minHeight: minHeight))
        }
    }

    @ViewBuilder
    private func reasons(_ note: HelperNote, pageHeight: CGFloat, skipsFirst: Bool = false) -> some View {
        let lowest = pageHeight - reasonsLine
        // Der erste Grund steht in der neuen Gestaltung schon bei der Nachricht.
        let listed = Array(note.shownReasons.enumerated().dropFirst(skipsFirst ? 1 : 0))
        if !note.shortAnswer.isEmpty || !listed.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                heading(T("scam.reasons"))
                    // Nie allein über der festen Zeile: Das Wort erscheint erst, wenn auch die erste Zeile darunter zu sehen ist.
                    .visualEffect { view, place in
                        let bottom = place.frame(in: .named("page")).maxY
                        return view.opacity(bottom <= lowest ? 1 : 0)
                    }
                if !note.shortAnswer.isEmpty {
                    Text(answerText(note)).font(Look.lead).foregroundStyle(Look.ink)
                }
                ForEach(listed, id: \.offset) { index, reason in
                    Text(reason)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .spokenMark(current == "reason.\(index)")
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Der Rat zu dieser Nachricht, nach den drei festen Schritten. Eigene Überschrift, darum beginnt die Zählung neu.
    @ViewBuilder
    private func furtherAdvice(_ note: HelperNote) -> some View {
        let items = note.shownToDo
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                heading(T("scam.todo.more"))
                NumberedList(items, prefix: "todo", current: current)
            }
        }
    }

    // MARK: Neue Gestaltung des Betrugs-Checks

    private static let restID = "rest"

    private func isBold(_ zettel: Zettel) -> Bool { zettel.mode == .scam && LookVariant.shown(lookRaw) == .bold }

    /// Der feste Rat, wie er auf dieser Seite steht, vorgelesen und geschickt wird.
    private func advice(_ zettel: Zettel) -> String {
        isBold(zettel) ? ScamWords.advice(zettel.note.verdict) : T("scam.fixed")
    }

    private var resultFit: ResultFit { ResultFit.of(screenHeight) }
    /// Auslauf über der festen Zeile; bei sehr großer Schrift rollt der Rat darunter durch.
    private var boldFade: CGFloat {
        guard isLarge else { return resultFit.fade }
        return resultFit == .low ? 16 : 30
    }

    /// Erster Bildschirm: Urteil, Nachricht mit Grund, die drei Regeln, „Mehr dazu lesen“; alles andere Wichtige steht fest darunter
    /// (`boldFoot`). Danach alles Weitere, ohne dass etwas halb verdeckt ist.
    @ViewBuilder
    private func boldPage(_ zettel: Zettel, pageHeight: CGFloat, onMore: @escaping () -> Void) -> some View {
        if isLarge {
            VStack(alignment: .leading, spacing: resultFit == .low ? Look.tight : Look.gap) {
                boldHead(zettel)
                alerts(zettel)
                player(zettel)
                if zettel.showsNeedLine { EmergencyLink() }
                FixedSteps(verdict: zettel.note.verdict, isReading: current == "fixed", advice: advice(zettel))
                shortWarning(zettel.note)
                messageCard(zettel)
                boldRest(zettel, pageHeight: pageHeight)
            }
        } else {
            let plan = resultPlan(zettel, viewport: pageHeight - resultFit.fade)
            VStack(spacing: 0) {
                WholeBlocks(viewport: pageHeight - resultFit.fade) {
                    boldAnswer(zettel, plan: plan, viewport: pageHeight - resultFit.fade, onMore: onMore)
                    moreLink(onMore).frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: pageHeight, alignment: .top)
                VStack(alignment: .leading, spacing: Look.gap) {
                    if plan.cardIsBelow { boldMessage(zettel, reason: firstReason(zettel)) }
                    boldRest(zettel, pageHeight: pageHeight, skipsReason: plan != .message && firstReason(zettel) != nil)
                }
                // Unter „Zurück“, das beim Rollen stehen bleibt.
                .padding(.top, 64)
                .id(Self.restID)
            }
        }
    }

    /// Ein Satz zum Urteil neben der Nachricht. Bei „Unklar“ und ohne Fund steht ein anderes Zeichen davor als bei „Vorsicht“.
    private func firstReason(_ zettel: Zettel) -> String? { zettel.note.verdictReason }

    private func resultPlan(_ zettel: Zettel, viewport: CGFloat) -> ResultPlan {
        // Mit Notfall- oder Krisen-Kasten gehört der Platz dem Kasten und den Regeln.
        guard zettel.showsNeedLine else { return .rules }
        return ResultPlan.of(resultContent(zettel), width: screenWidth - 2 * Look.gutter, viewport: viewport, fit: resultFit, typeSize: typeSize)
    }

    private func resultContent(_ zettel: Zettel) -> ResultPlan.Content {
        let verdict = zettel.note.verdict
        let isLong = isLongTitle(verdict)
        let word: CGFloat = verdictPoints(verdict) * 1.2
        return ResultPlan.Content(
            subtitle: ScamWords.subtitle(verdict), message: boldText(zettel), reason: firstReason(zettel), steps: PlainText.sentencesWithMarks(advice(zettel)),
            verdictHeight: isLong ? 2 * word : word - 10
        )
    }

    private func isLongTitle(_ verdict: ScamVerdict) -> Bool { ScamWords.title(verdict).count > 14 }

    private func verdictPoints(_ verdict: ScamVerdict) -> CGFloat {
        // Auf niedrigen Bildschirmen 34 statt 38 pt: Der Platz gehört dem KI-Hinweis, der dort fest unten steht.
        if isLongTitle(verdict) { return resultFit == .low && !isLarge ? longVerdictSize * 34 / 38 : longVerdictSize }
        return resultFit == .low && !isLarge ? verdictSize * 52 / 62 : verdictSize
    }

    private func boldText(_ zettel: Zettel) -> String {
        let text: String = cardText(zettel)
        return text.isEmpty ? ScamWords.kind(zettel.source) : text
    }

    private func boldMessage(_ zettel: Zettel, reason: String?) -> some View {
        CheckedMessage(
            caption: ScamWords.caption(zettel.note.verdict, source: zettel.source), message: boldText(zettel),
            isPhoto: zettel.question.isEmpty && zettel.photoCount > 0, reason: reason, isReadingReason: zettel.note.isVerdictReason(current),
            verdict: zettel.note.verdict, fit: resultFit, width: screenWidth - 2 * Look.gutter
        )
    }

    private func boldAnswer(_ zettel: Zettel, plan: ResultPlan, viewport: CGFloat, onMore: @escaping () -> Void) -> some View {
        let fit = resultFit
        let width: CGFloat = screenWidth - 2 * Look.gutter
        return VStack(alignment: .leading, spacing: fit.gap) {
            boldHead(zettel)
            if !zettel.showsNeedLine { alerts(zettel) }
            if plan == .line {
                MessageLine(
                    caption: ScamWords.caption(zettel.note.verdict, source: zettel.source), message: boldText(zettel),
                    lines: ResultPlan.messageLines(resultContent(zettel), width: width, viewport: viewport, fit: fit, typeSize: typeSize), width: width,
                    onAll: onMore
                )
            } else if !plan.cardIsBelow {
                boldMessage(zettel, reason: plan == .messageAndReason ? firstReason(zettel) : nil)
            }
            FixedSteps(verdict: zettel.note.verdict, isReading: current == "fixed", showsCord: false, gap: fit.stepGap, advice: advice(zettel),
                       width: width)
        }
    }

    /// Urteil und der eine Satz darunter. Das Zeichen daneben hat je Urteil eine eigene Form (`VerdictSign`) und sagt dasselbe wie das Wort.
    private func boldHead(_ zettel: Zettel) -> some View {
        let verdict = zettel.note.verdict
        let title = ScamWords.title(verdict)
        let isLong = isLongTitle(verdict)
        let size: CGFloat = verdictPoints(verdict)
        return VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: 12) {
                Text(title)
                    .font(.system(size: size, weight: .semibold))
                    .tracking(isLong ? -1 : -2)
                    .foregroundStyle(verdict.color)
                    .lineLimit(isLong ? 2 : 1)
                    .minimumScaleFactor(0.5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, isLarge || isLong ? 0 : -5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !isLarge { VerdictSign(verdict: verdict, side: resultFit == .low ? 52 : 60) }
            }
            Text(ScamWords.subtitle(verdict))
                .font(isLarge ? Look.noteTitle : Look.bodyStrong)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .spokenMark(current == "verdict")
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .padding(.top, isLarge ? Self.belowBackTight : resultFit.top)
    }

    private func moreLink(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(T("note.more"))
                Image(systemName: "chevron.down").font(.system(size: 16, weight: .semibold)).accessibilityHidden(true)
            }
            .font(Look.linkFont)
            .foregroundStyle(Look.ink)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Alles, was nicht auf den ersten Bildschirm gehört: Rat und Gründe zu dieser Nachricht, Krisentelefon, Schicken, Melden, Löschen.
    private func boldRest(_ zettel: Zettel, pageHeight: CGFloat, skipsReason: Bool = false) -> some View {
        let note = zettel.note
        return VStack(alignment: .leading, spacing: Look.gap) {
            // Ohne Fund sagte die Überschrift nur noch einmal dasselbe wie das Urteil.
            if note.verdict != .likelyHarmless, !note.title.isEmpty {
                heading(note.title).spokenMark(current == "title")
            }
            furtherAdvice(note)
            // Ohne Fund steht der ganze Satz schon bei der Nachricht.
            if !(skipsReason && note.verdict == .likelyHarmless) {
                reasons(note, pageHeight: pageHeight, skipsFirst: skipsReason)
            }
            carefulBox(note)
            unsurePart(note)
            VStack(alignment: .leading, spacing: Look.gap) {
                if !note.more.isEmpty {
                    Text(note.more).font(Look.lead).foregroundStyle(Look.ink).fixedSize(horizontal: false, vertical: true)
                }
                redactedNote(zettel)
                stampLine(zettel)
                statusLines
                if zettel.showsNeedLine { NeedLine(part: .crisis) }
            }
            actions(zettel)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Fest unten: der Anruf und „Schon geklickt oder bezahlt?“ als Knöpfe, darunter leise „In Not? 112 anrufen“ und der KI-Hinweis. Alles ganz zu lesen.
    @ViewBuilder
    private func boldFoot(_ zettel: Zettel) -> some View {
        if isLarge {
            // In noch größerer Schrift bräche der Knopf in zwei Zeilen und nähme dem Rat den Platz.
            VStack(spacing: 6) {
                askSomeone(zettel)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.horizontal, Look.gutter)
                AlarmRow(radius: 32) { openAftermath() }
            }
            .padding(.vertical, 4)
        } else {
            let isLowFit = resultFit == .low
            VStack(alignment: .leading, spacing: 0) {
                askSomeone(zettel, minHeight: resultFit.callHeight).padding(.bottom, isLowFit ? 5 : 8)
                AlarmRow(isSlim: true, radius: 28, isSingleLine: isLowFit) { openAftermath() }
                    .padding(.bottom, isLowFit ? 0 : 4)
                if zettel.showsNeedLine { EmergencyLink(minHeight: isLowFit ? 44 : 48, isRow: true) }
                shortWarning(zettel.note)
                    .lineLimit(isLowFit ? 1 : nil)
                    .minimumScaleFactor(isLowFit ? 0.8 : 1)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Look.gutter)
            .padding(.vertical, isLowFit ? 2 : 4)
        }
    }

    // MARK: Fuß

    @ViewBuilder
    private func foot(_ zettel: Zettel) -> some View {
        if zettel.mode == .question {
            VStack(spacing: 0) {
                Rectangle().fill(Look.rule).frame(height: Look.border)
                if !isLarge, zettel.showsNeedLine { NeedLine().padding(.horizontal, Look.gutter).padding(.top, 4) }
                player(zettel)
                    .padding(.horizontal, Look.gutter)
                    .padding(.vertical, 12)
            }
        } else if isLow, !isLarge {
            HStack(spacing: 10) {
                playButton(zettel, showsWord: false)
                AlarmRow(isSlim: true) { openAftermath() }
            }
            .padding(.horizontal, Look.gutter)
            .padding(.vertical, 4)
        } else {
            VStack(spacing: 5) {
                if !isLarge { listenOrCall(zettel).padding(.horizontal, Look.gutter) }
                AlarmRow { openAftermath() }
                if !isLarge { shortWarning(zettel.note).multilineTextAlignment(.center).padding(.horizontal, Look.gutter) }
            }
            .padding(.top, 4)
            .padding(.bottom, 4)
        }
    }

    private func openAftermath() {
        reader.pause()
        showsAftermath = true
    }

    /// „Vorlesen“ und „In Not? 112 anrufen“ in einer Zeile, der Notruf wenn nötig auf zwei Zeilen; erst dann untereinander.
    @ViewBuilder
    private func listenOrCall(_ zettel: Zettel) -> some View {
        if zettel.showsNeedLine {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    playButton(zettel).fixedSize()
                    Spacer(minLength: 0)
                    EmergencyLink().fixedSize()
                }
                HStack(spacing: 12) {
                    playButton(zettel).fixedSize()
                    EmergencyLink().frame(idealWidth: Self.callWidth, maxWidth: .infinity, alignment: .trailing)
                }
                VStack(alignment: .leading, spacing: 0) {
                    playButton(zettel)
                    EmergencyLink()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            player(zettel)
        }
    }

    /// „Antwort einer KI. Sie kann sich irren.“; ohne KI geprüft steht das da.
    private func shortWarning(_ note: HelperNote) -> some View {
        Text(T(note.isLocal == true ? "net.localOnly" : "note.mayErr.short"))
            .smallText()
            .foregroundStyle(Look.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Vorlesen

    private var readingRate: ReadingRate { ReadingRate(rawValue: rate) ?? .slow }

    private var playTitle: String {
        switch reader.state {
        case .idle: return T("note.read")
        case .speaking: return T("note.read.pause")
        case .paused: return T("note.read.resume")
        }
    }

    /// Runder Knopf mit Wort, bei Antworten rechts das Tempo. Bei sehr großer Schrift steht das Tempo weiter unten auf der Seite.
    private func player(_ zettel: Zettel) -> some View {
        HStack(spacing: 12) {
            playButton(zettel)
            Spacer(minLength: 0)
            if !isLarge, zettel.mode == .question { rateButton }
        }
    }

    /// Neben „… anrufen“ bleibt „Vorlesen“ ruhig: graue Fläche, grünes Zeichen.
    @ViewBuilder
    private func playSymbol(isQuiet: Bool) -> some View {
        let side: CGFloat = isQuiet && !isLarge ? 48 : min(max(playSide, 60), 80)
        let image = Image(systemName: reader.state == .speaking ? "pause.fill" : "play.fill")
        if isQuiet {
            image
                .font(.system(size: 21))
                .foregroundStyle(Look.accentText)
                .frame(width: side, height: side)
                .background(Look.card, in: Circle())
        } else {
            image
                .font(.system(size: 26))
                .foregroundStyle(Look.onAccent)
                .frame(width: side, height: side)
                .background { BeadBackground() }
        }
    }

    /// Ohne Wort nur in der schlanken Zeile; VoiceOver nennt es immer.
    private func playButton(_ zettel: Zettel, showsWord: Bool = true) -> some View {
        let isQuiet = zettel.mode == .scam
        return Button {
            toggleReading(zettel)
        } label: {
            HStack(spacing: 12) {
                playSymbol(isQuiet: isQuiet).accessibilityHidden(true)
                if showsWord {
                    Text(playTitle)
                        .font(Look.button)
                        .foregroundStyle(Look.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(playTitle)
    }

    private var rateButton: some View {
        Button {
            let next = readingRate.faster ?? .slow
            rate = next.rawValue
            reader.restart(languageCode: AppLanguageChoice.resolvedCode, rate: next)
        } label: {
            PillLabel(title: T("note.rate", readingRate.title.lowercased(with: AppLanguageChoice.locale)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("note.rate.label", readingRate.title))
    }

    /// Eine neue Antwort: bei „Vorsicht“ kurz spürbar, dann von selbst vorlesen (wenn eingeschaltet). VoiceOver liest schon selbst.
    private func openNew() {
        guard asker.unreadNote == noteID, let zettel = store.note(id: noteID).map(store.shown) else { return }
        asker.unreadNote = nil
        reader.stop()
        if zettel.mode == .scam, zettel.note.verdict == .caution { Haptics.warning() }
        guard readAloud, !UIAccessibility.isVoiceOverRunning else { return }
        speak(zettel)
    }

    private func speak(_ zettel: Zettel) {
        reader.read(zettel.note.spokenParts(mode: zettel.mode, advice: advice(zettel)), languageCode: AppLanguageChoice.resolvedCode, rate: readingRate)
    }

    // MARK: Textteile

    /// Kurzantwort als Fließtext; der gerade vorgelesene Satz ist hinterlegt.
    private func answerText(_ note: HelperNote) -> AttributedString {
        var whole = AttributedString()
        for (index, sentence) in note.answerSentences.enumerated() {
            if index > 0 { whole.append(AttributedString(" ")) }
            var piece = AttributedString(sentence)
            if current == "answer.\(index)" {
                piece.swiftUI.backgroundColor = Look.highlight
                piece.swiftUI.foregroundColor = Look.ink
            }
            whole.append(piece)
        }
        return whole
    }

    private func heading(_ title: String) -> some View {
        Text(title)
            .font(Look.sectionTitle)
            .foregroundStyle(Look.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func photoLine(_ zettel: Zettel) -> String? {
        switch zettel.photoCount {
        case ..<1: return nil
        case 1: return T("note.photo.one")
        default: return T("note.photos", zettel.photoCount)
        }
    }

    private func stampLine(_ zettel: Zettel) -> some View {
        Text([zettel.date.noteStamp, photoLine(zettel)].compactMap { $0 }.joined(separator: ", "))
            .smallText()
            .foregroundStyle(Look.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Hinweise

    @ViewBuilder
    private func unsurePart(_ note: HelperNote) -> some View {
        // „Nur auf dem iPhone geprüft“ steht schon in der kleinen Zeile.
        if !note.unsure.isEmpty, note.isLocal != true { NoticeLine(text: note.unsure).spokenMark(current == "unsure") }
    }

    @ViewBuilder
    private func redactedNote(_ zettel: Zettel) -> some View {
        if SecretFilter.containsMask(zettel.question) {
            Text(T("note.redacted"))
                .smallText()
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Gesundheit, Geld, Recht, Aktuelles: wen man lieber fragt.
    @ViewBuilder
    private func carefulBox(_ note: HelperNote) -> some View {
        switch note.topic {
        case .health, .money, .law, .current:
            HintBox {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("careful.\(note.topic.rawValue)"))
                        .font(Look.bodyStrong)
                        .foregroundStyle(Look.ink)
                    if !note.askWhom.isEmpty {
                        Text(T("careful.askWhom", note.askWhom))
                            .font(Look.body)
                            .foregroundStyle(Look.ink)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .spokenMark(current == "careful")
            }
        case .emergency, .crisis, .none:
            EmptyView()
        }
    }

    @ViewBuilder
    private func moreSection(_ note: HelperNote) -> some View {
        if !note.more.isEmpty {
            VStack(alignment: .leading, spacing: Look.tight) {
                Button(showsMore ? T("note.more.hide") : T("note.more")) { showsMore.toggle() }
                    .buttonStyle(.wordOutlined)
                if showsMore {
                    Text(note.more)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: Knöpfe

    @ViewBuilder
    private func actions(_ zettel: Zettel) -> some View {
        rewriteButtons(zettel)
        shareButtons(zettel)
        VStack(spacing: 0) {
            if zettel.mode == .scam {
                ActionRow(symbol: "envelope", title: T("scam.new")) {
                    asker.path = []
                    asker.openTab = .scam
                }
            }
            ActionRow(symbol: "flag", title: T("report.title")) {
                reader.pause()
                showsReport = true
            }
            ActionRow(symbol: "trash", title: T("notes.delete"), showsLine: false) { deleteNote() }
                .disabled(asker.isWorking)
        }
        if zettel.note.isLocal != true {
            Text(T("note.mayErr"))
                .smallText()
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func rewriteButtons(_ zettel: Zettel) -> some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            ButtonPair {
                Button(T("note.simpler")) {
                    reader.stop()
                    asker.rewrite(zettel, style: .simpler, core: core, store: store)
                }
                .buttonStyle(.wordOutlined)
            } second: {
                Button(T("note.longer")) {
                    reader.stop()
                    showsMore = true
                    asker.rewrite(zettel, style: .longer, core: core, store: store)
                }
                .buttonStyle(.wordOutlined)
            }
            if zettel.canShowPrevious {
                Button(T("note.previous")) {
                    reader.stop()
                    store.swapWithPrevious(id: zettel.id)
                }
                .buttonStyle(.wordOutlined)
            }
            if let left = asker.freeLeftToday(core: core) {
                Text(T("note.rewrite.costs", left))
                    .smallText()
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .disabled(asker.isWorking)
    }

    private func shareText(_ zettel: Zettel) -> String {
        zettel.note.shareText(question: zettel.question, mode: zettel.mode, intro: T("share.intro"), footer: T(zettel.note.isLocal == true ? "share.footer.local" : "share.footer"), advice: advice(zettel))
    }

    private func shareButtons(_ zettel: Zettel) -> some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        let text = shareText(zettel)
        return VStack(alignment: .leading, spacing: Look.tight) {
            if let url = person.messageURL(body: text) {
                Button(T("share.toTrusted", person.displayName)) {
                    openURL(url) { accepted in sendFailed = !accepted }
                }
                .buttonStyle(.wordOutlined)
                if sendFailed { NoticeLine(text: T("share.failed", T("share.other"))) }
            }
            ShareLink(item: text) {
                Text(person.isSet ? T("share.other") : T("share.send"))
            }
            .buttonStyle(.wordOutlined)
            if !person.isSet {
                Text(T("share.setTrusted"))
                    .smallText()
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
