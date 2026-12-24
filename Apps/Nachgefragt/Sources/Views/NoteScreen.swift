import SwiftUI
import UIKit
import PhotoCore

/// Eine Antwort: Frage und Schritte auf dem Zettel mit umgeknickter Ecke, darüber der runde Vorlese-Knopf.
/// Der gerade vorgelesene Satz ist hinterlegt. Beim Betrugs-Check steht ganz oben das Urteil.
struct NoteScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(Reader.self) private var reader
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Prefs.readAloud) private var readAloud = true
    @AppStorage(Prefs.rate) private var rate = ReadingRate.slow.rawValue
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""
    @State private var showsMore = false
    @State private var showsWholeMessage = false
    @State private var confirmsDelete = false
    @State private var showsReport = false
    @State private var showsAftermath = false

    let noteID: UUID

    init(noteID: UUID) {
        self.noteID = noteID
    }

    var body: some View {
        VStack(spacing: 0) {
            BackBar()
            if let zettel = store.note(id: noteID) {
                ScrollView {
                    content(zettel)
                        .padding(.horizontal, Look.gutter)
                        .padding(.bottom, Look.gap * 2)
                }
                .sheet(isPresented: $showsReport) { ReportSheet(zettel: zettel) }
            } else {
                Text(T("note.gone"))
                    .font(Look.lead)
                    .foregroundStyle(Look.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Look.gutter)
                Spacer()
            }
        }
        .background(Look.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showsAftermath) { AftermathSheet() }
        .onAppear {
            autoRead()
            if ScreenshotSupport.showsReport { showsReport = true }
        }
        .onChange(of: asker.unreadNote) { _, _ in autoRead() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { reader.pause() }
        }
        .onDisappear { reader.stop() }
        .confirmationDialog(T("notes.delete.confirm"), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(T("notes.delete"), role: .destructive) { deleteNote() }
            Button(T("common.cancel"), role: .cancel) {}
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

    private func content(_ zettel: Zettel) -> some View {
        let note = zettel.note
        return VStack(alignment: .leading, spacing: Look.gap) {
            if zettel.mode == .scam {
                VerdictHeader(verdict: note.verdict).spokenMark(current == "verdict")
                checkedMessage(zettel)
            }
            if note.isEmergency { emergencyBox.spokenMark(current == "emergency") }
            if note.topic == .crisis { CrisisBox() }
            if core.analysis.isDemo, !ScreenshotSupport.isShot { NoticeLine(text: T("note.demo"), color: Look.ink) }
            player(zettel)
            PaperNote {
                noteBody(zettel).padding(16)
            }
            Group {
                carefulBox(note)
                if !note.unsure.isEmpty { NoticeLine(text: note.unsure, color: Look.unclear) }
                if zettel.mode == .scam, note.verdict != .likelyHarmless {
                    ActionRow(symbol: "exclamationmark.triangle", title: T("after.row")) {
                        reader.pause()
                        showsAftermath = true
                    }
                }
                moreSection(note)
            }
            Group {
                if asker.isWorking { WorkingLine() }
                if let message = asker.errorMessage { NoticeLine(text: message) }
                if store.saveFailed { NoticeLine(text: T("notes.saveFailed")) }
            }
            actions(zettel)
        }
        .padding(.top, 2)
    }

    private func stampLine(_ zettel: Zettel) -> some View {
        var parts = [zettel.date.noteStamp]
        if zettel.photoCount == 1 { parts.append(T("note.photo.one")) }
        if zettel.photoCount > 1 { parts.append(T("note.photos", zettel.photoCount)) }
        return Text(parts.joined(separator: " · "))
            .font(Look.small)
            .foregroundStyle(Look.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Betrugs-Check: wann geprüft und was. Lange Nachrichten sind gekürzt und lassen sich ganz zeigen.
    private func checkedMessage(_ zettel: Zettel) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            stampLine(zettel)
            if !zettel.question.isEmpty {
                Text(verbatim: zettel.question)
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .lineLimit(showsWholeMessage ? nil : 3)
                if zettel.question.count > 100 {
                    Button(showsWholeMessage ? T("note.message.less") : T("note.message.all")) { showsWholeMessage.toggle() }
                        .font(Look.small)
                        .foregroundStyle(Look.accent)
                        .frame(minHeight: 44)
                }
            }
        }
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

    /// Runder Knopf mit Wort, rechts das Tempo. Bei sehr großer Schrift steht das Tempo darunter.
    private func player(_ zettel: Zettel) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                playButton(zettel)
                Spacer(minLength: 0)
                rateButton
            }
            VStack(alignment: .leading, spacing: 4) {
                playButton(zettel)
                rateButton
            }
        }
    }

    private func playButton(_ zettel: Zettel) -> some View {
        Button {
            switch reader.state {
            case .idle: speak(zettel)
            case .speaking: reader.pause()
            case .paused: reader.resume()
            }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: reader.state == .speaking ? "pause.fill" : "play.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(Look.onAccent)
                    .frame(width: 64, height: 64)
                    .background(Look.accent, in: Circle())
                    .accessibilityHidden(true)
                Text(playTitle)
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                    .lineLimit(1)
                    .fixedSize()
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
            Text(readingRate.title)
                .font(Look.body)
                .foregroundStyle(Look.accent)
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: 48, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("note.rate.label", readingRate.title))
    }

    /// Von selbst vorgelesen wird nur eine neue Antwort, nicht jeder alte Zettel. VoiceOver liest schon selbst.
    private func autoRead() {
        guard asker.unreadNote == noteID, let zettel = store.note(id: noteID) else { return }
        asker.unreadNote = nil
        reader.stop()
        guard readAloud, !UIAccessibility.isVoiceOverRunning else { return }
        speak(zettel)
    }

    private func speak(_ zettel: Zettel) {
        reader.read(zettel.note.spokenParts(mode: zettel.mode), languageCode: AppLanguageChoice.resolvedCode, rate: readingRate)
    }

    // MARK: Zettel

    private func noteBody(_ zettel: Zettel) -> some View {
        let note = zettel.note
        return VStack(alignment: .leading, spacing: Look.gap) {
            VStack(alignment: .leading, spacing: 4) {
                if zettel.mode == .question {
                    stampLine(zettel)
                    if !zettel.question.isEmpty {
                        Text(T("note.youAsked", zettel.question))
                            .font(Look.lead)
                            .foregroundStyle(Look.mute)
                    }
                }
                Text(note.title)
                    .font(Look.noteTitle)
                    .foregroundStyle(Look.ink)
                    .spokenMark(current == "title")
                    .accessibilityAddTraits(.isHeader)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.trailing, Look.fold - 8)
            if !note.shortAnswer.isEmpty {
                Text(answerText(note))
                    .font(Look.lead)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !note.cleanSteps.isEmpty { NumberedList(note.cleanSteps, prefix: "step", current: current) }
            if zettel.mode == .scam {
                list(T("scam.reasons"), note.shownReasons, prefix: "reason")
                list(T("scam.todo"), note.shownToDo, prefix: "todo")
            }
            Text(T("note.mayErr"))
                .font(Look.small)
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Kurzantwort als Fließtext; der gerade vorgelesene Satz ist hinterlegt.
    private func answerText(_ note: HelperNote) -> AttributedString {
        var whole = AttributedString()
        for (index, sentence) in note.answerSentences.enumerated() {
            if index > 0 { whole.append(AttributedString(" ")) }
            var piece = AttributedString(sentence)
            if current == "answer.\(index)" { piece.swiftUI.backgroundColor = Look.highlight }
            whole.append(piece)
        }
        return whole
    }

    @ViewBuilder
    private func list(_ title: String, _ items: [String], prefix: String) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                NumberedList(items, prefix: prefix, current: current)
            }
        }
    }

    // MARK: Hinweise

    private var emergencyBox: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("emergency.title"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.caution)
                .fixedSize(horizontal: false, vertical: true)
            CallButton(
                title: T("emergency.call", EmergencyNumber.current),
                url: URL(string: "tel:\(EmergencyNumber.current)"), kind: .danger
            )
        }
        .boxed(color: Look.caution)
    }

    /// Gesundheit, Geld, Recht: wen man lieber fragt.
    @ViewBuilder
    private func carefulBox(_ note: HelperNote) -> some View {
        switch note.topic {
        case .health, .money, .law:
            HintBox {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("careful.\(note.topic.rawValue)"))
                        .font(Look.sectionTitle)
                        .foregroundStyle(Look.ink)
                    if !note.askWhom.isEmpty {
                        Text(T("careful.askWhom", note.askWhom))
                            .font(Look.lead)
                            .foregroundStyle(Look.ink)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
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
                ActionRow(symbol: "checkmark.shield", title: T("scam.new")) {
                    asker.path = []
                    asker.openTab = .scam
                }
            }
            ActionRow(symbol: "flag", title: T("report.title")) {
                reader.pause()
                showsReport = true
            }
        }
        Button(T("notes.delete")) { confirmsDelete = true }
            .buttonStyle(.wordDestructive)
            .disabled(asker.isWorking)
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
            if zettel.previous != nil {
                Button(T("note.previous")) {
                    reader.stop()
                    store.swapWithPrevious(id: zettel.id)
                }
                .buttonStyle(.wordOutlined)
            }
            if let left = asker.freeLeftToday(core: core) {
                Text(T("note.rewrite.costs", left))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .disabled(asker.isWorking)
    }

    private func shareButtons(_ zettel: Zettel) -> some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        let text = zettel.note.shareText(
            question: zettel.question, mode: zettel.mode, intro: T("share.intro"), footer: T("share.footer")
        )
        return VStack(alignment: .leading, spacing: Look.tight) {
            if let url = person.messageURL(body: text) {
                Button(T("share.toTrusted", person.displayName)) { openURL(url) }
                    .buttonStyle(.word)
            }
            if zettel.mode == .scam, let call = person.callURL {
                CallButton(title: T("scam.callTrusted", person.displayName), url: call, kind: .outlined)
            }
            ShareLink(item: text) {
                Text(person.isSet ? T("share.other") : T("share.send"))
            }
            .buttonStyle(.wordOutlined)
            if !person.isSet {
                Text(T("share.setTrusted"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
