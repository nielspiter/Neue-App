import SwiftUI
import UIKit
import PhotoCore

/// Eine Antwort. Frage: Überschrift, Kurzantwort und die Schritte an der geraden Schnur, unten fest „Vorlesen“.
/// Betrugs-Check: die Nachricht am Haken, das Urteil groß, der wichtigste Rat zuerst, unten fest „Schon geklickt oder bezahlt?“.
/// Der gerade vorgelesene Satz ist hinterlegt.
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
    /// Das Urteil ist das größte Wort der App (62 pt bei Werkseinstellung).
    @ScaledMetric(relativeTo: .largeTitle) private var verdictSize: CGFloat = 52.7
    @ScaledMetric(relativeTo: .body) private var playSide: CGFloat = 44
    /// Platz unter „Darum“ bis zur festen Zeile: Abstand, erste Textzeile und der weiche Auslauf (30 pt).
    @ScaledMetric(relativeTo: .title3) private var reasonsLine: CGFloat = 66
    @State private var showsMore = false
    @State private var confirmsDelete = false
    @State private var showsReport = false
    @State private var showsAftermath = false

    let noteID: UUID

    init(noteID: UUID) {
        self.noteID = noteID
    }

    var body: some View {
        ZStack {
            if let zettel = store.note(id: noteID).map(store.shown) {
                PageScroll(pinned: { BackButton() }) { height in
                    content(zettel, pageHeight: height)
                        .padding(.horizontal, Look.gutter)
                        .padding(.bottom, Look.gap * 2)
                }
                .fixedFoot { foot(zettel) }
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
        .confirmationDialog(T("notes.delete.confirm"), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(T("notes.delete"), role: .destructive) { deleteNote() }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    /// Platz für „Zurück“, das beim Rollen stehen bleibt.
    private static let belowBack: CGFloat = 72

    private var isLarge: Bool { typeSize.isAccessibilitySize }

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

    private func content(_ zettel: Zettel, pageHeight: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: Look.gap) {
            if zettel.mode == .scam {
                verdictPart(zettel, pageHeight: pageHeight)
            } else {
                answerPart(zettel)
            }
            statusLines
            // Bei einer Frage in normaler Schrift stehen die Zeilen fest unten (`foot`).
            if zettel.showsNeedLine, zettel.mode == .scam { NeedLine() }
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
        HookedCard(verdict: note.verdict, caption: ScamWords.caption(note.verdict, source: zettel.source), message: cardText(zettel))
        VStack(alignment: .leading, spacing: 6) {
            Text(ScamWords.title(note.verdict))
                .font(.system(size: verdictSize, weight: .semibold))
                .tracking(-2)
                .foregroundStyle(note.verdict.color)
                .lineLimit(ScamWords.title(note.verdict).count > 14 ? 2 : 1)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)
                // Luft um das große Wort sparen, damit „Vorlesen“ auf kleinen iPhones ganz ins erste Bild passt.
                .padding(.vertical, isLarge ? 0 : -5)
            Group {
                Text(ScamWords.subtitle(note.verdict))
                Text(note.title).spokenMark(current == "title")
            }
            .font(isLarge ? Look.noteTitle : Look.sectionTitle)
            .foregroundStyle(Look.ink)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .spokenMark(current == "verdict")
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        alerts(zettel)
        advicePart(zettel)
        reasons(note, pageHeight: pageHeight)
        furtherAdvice(note)
        carefulBox(note)
        unsurePart(note)
        if isLarge { shortWarning(note) }
        moreSection(note)
        redactedNote(zettel)
        stampLine(zettel)
    }

    /// Der wichtigste Rat, wen man fragt und „Vorlesen“.
    @ViewBuilder
    private func advicePart(_ zettel: Zettel) -> some View {
        // Das Tempo steht hier nicht: Es wird im Profil eingestellt. Einziger kräftiger Knopf ist der Anruf.
        // Bei sehr großer Schrift zuerst „Vorlesen“: Wer so groß liest, hört lieber zu.
        if isLarge { player(zettel) }
        FixedAdvice().spokenMark(current == "fixed")
        firstAdvice(zettel.note)
        askSomeone(zettel)
        if !isLarge { player(zettel) }
    }

    /// Text der Nachricht; war sie nur auf Fotos zu sehen, deren Anzahl.
    private func cardText(_ zettel: Zettel) -> String {
        if !zettel.question.isEmpty { return zettel.question }
        return photoLine(zettel) ?? ""
    }

    @ViewBuilder
    private func firstAdvice(_ note: HelperNote) -> some View {
        if let first = note.shownToDo.first {
            Text(first)
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
                .spokenMark(current == "todo.0")
        }
    }

    /// Anrufen, wenn eine Nummer eingetragen ist, sonst die Antwort jemandem schicken.
    @ViewBuilder
    private func askSomeone(_ zettel: Zettel) -> some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        // Ohne Verdacht bleibt der Knopf da, aber ruhig.
        let kind: WordButtonStyle.Kind = zettel.note.verdict.isSuspicious ? .filled : .outlined
        if let call = person.callURL {
            CallButton(title: T("scam.callTrusted", person.displayName), url: call, kind: kind, showsPhone: true)
        } else {
            ShareLink(item: shareText(zettel)) { Text(T("scam.askSomeone")) }
                .buttonStyle(WordButtonStyle(kind: kind))
        }
    }

    @ViewBuilder
    private func reasons(_ note: HelperNote, pageHeight: CGFloat) -> some View {
        let lowest = pageHeight - reasonsLine
        if !note.shortAnswer.isEmpty || !note.shownReasons.isEmpty {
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
                ForEach(Array(note.shownReasons.enumerated()), id: \.offset) { index, reason in
                    Text(reason)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .spokenMark(current == "reason.\(index)")
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func furtherAdvice(_ note: HelperNote) -> some View {
        let rest = Array(note.shownToDo.dropFirst())
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                heading(T("scam.todo.more"))
                NumberedList(rest, start: 2, prefix: "todo", current: current)
            }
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
        } else {
            VStack(spacing: 5) {
                AlarmRow {
                    reader.pause()
                    showsAftermath = true
                }
                if !isLarge { shortWarning(zettel.note).multilineTextAlignment(.center).padding(.horizontal, Look.gutter) }
            }
            .padding(.top, 4)
            .padding(.bottom, 4)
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

    private func playButton(_ zettel: Zettel) -> some View {
        let isQuiet = zettel.mode == .scam && zettel.note.verdict != .likelyHarmless
        return Button {
            switch reader.state {
            case .idle: speak(zettel)
            case .speaking: reader.pause()
            case .paused: reader.resume()
            }
        } label: {
            HStack(spacing: 12) {
                playSymbol(isQuiet: isQuiet).accessibilityHidden(true)
                Text(playTitle)
                    .font(Look.button)
                    .foregroundStyle(Look.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
        reader.read(zettel.note.spokenParts(mode: zettel.mode), languageCode: AppLanguageChoice.resolvedCode, rate: readingRate)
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
            ActionRow(symbol: "trash", title: T("notes.delete"), showsLine: false) { confirmsDelete = true }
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
        zettel.note.shareText(question: zettel.question, mode: zettel.mode, intro: T("share.intro"), footer: T(zettel.note.isLocal == true ? "share.footer.local" : "share.footer"))
    }

    private func shareButtons(_ zettel: Zettel) -> some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        let text = shareText(zettel)
        return VStack(alignment: .leading, spacing: Look.tight) {
            if let url = person.messageURL(body: text) {
                Button(T("share.toTrusted", person.displayName)) { openURL(url) }
                    .buttonStyle(.wordOutlined)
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
