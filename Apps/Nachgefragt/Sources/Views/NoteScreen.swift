import SwiftUI
import PhotoCore

/// Antwort-Zettel (Entwurf A2): Lochrand-Zettel mit Vorlese-Leiste, Überschrift in der Titelschrift, Schritte in
/// gelben Kästchen, Hinweis „kann sich irren“; darunter Wort-Knöpfe. Beim Betrugs-Check (Entwurf B2) steht davor
/// die geprüfte Nachricht mit Stempel und die dreiteilige Stempelleiste, danach „Was Sie jetzt tun“.
struct NoteScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(Reader.self) private var reader
    @Environment(\.openURL) private var openURL
    @AppStorage(Prefs.readAloud) private var readAloud = true
    @AppStorage(Prefs.rate) private var rate = ReadingRate.slow.rawValue
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""
    @State private var showsMore = false
    @State private var lastRead: HelperNote? = nil
    @State private var confirmsDelete = false

    let noteID: UUID

    var body: some View {
        VStack(spacing: 0) {
            BackBar()
            if let zettel = store.note(id: noteID) {
                ScrollView {
                    content(zettel)
                        .padding(.horizontal, Look.gutter)
                        .padding(.bottom, Look.gap * 2)
                }
                .onAppear { autoRead(zettel.note) }
                .onChange(of: zettel.note) { _, note in autoRead(note) }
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
        .onDisappear { reader.stop() }
        .confirmationDialog(T("notes.delete.confirm"), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(T("notes.delete"), role: .destructive) {
                reader.stop()
                store.delete(id: noteID)
                asker.path = []
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: Inhalt

    @ViewBuilder
    private func content(_ zettel: Zettel) -> some View {
        let note = zettel.note
        VStack(alignment: .leading, spacing: Look.gap) {
            if zettel.mode == .scam {
                scamMessage(zettel)
                StampScale(verdict: note.verdict)
            } else {
                askedLine(zettel)
            }
            if note.isEmergency { emergencyBox }
            PaperNote {
                VStack(alignment: .leading, spacing: 0) {
                    readBar(note)
                    noteBody(zettel)
                        .padding(.horizontal, 14)
                        .padding(.top, 12)
                        .padding(.bottom, 14)
                }
            }
            if zettel.mode == .scam, !note.scam.whatToDo.isEmpty { whatToDo(note.scam.whatToDo) }
            carefulBox(note)
            if !note.unsure.isEmpty {
                NoticeLine(text: note.unsure, color: Look.unclear)
            }
            moreSection(note)
            Group {
                if asker.isWorking { WorkingLine() }
                if let message = asker.errorMessage { NoticeLine(text: message) }
            }
            Group {
                rewriteButtons(zettel)
                shareButtons(zettel)
                Button(T("notes.delete")) { confirmsDelete = true }
                    .buttonStyle(.wordDestructive)
                    .padding(.top, Look.tight)
            }
        }
        .padding(.top, 2)
    }

    /// Frage-Zettel: wann gefragt, darunter die Frage fett.
    private func askedLine(_ zettel: Zettel) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(stampLine(zettel))
                .font(Look.small)
                .foregroundStyle(Look.mute)
            if !zettel.question.isEmpty {
                Text(T("note.youAsked", zettel.question))
                    .font(Look.bodyStrong)
                    .foregroundStyle(Look.ink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func stampLine(_ zettel: Zettel) -> String {
        var parts = [zettel.date.noteStamp]
        if zettel.photoCount > 0 { parts.append(T("note.photos", zettel.photoCount)) }
        return parts.joined(separator: " · ")
    }

    /// Betrugs-Check: die geprüfte Nachricht im Kasten, der Stempel darunter (verdeckt keinen Text, keinen Link).
    private func scamMessage(_ zettel: Zettel) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(stampLine(zettel))
                .font(Look.small)
                .foregroundStyle(Look.mute)
            if !zettel.question.isEmpty {
                Text(zettel.question)
                    .font(Look.body)
                    .foregroundStyle(Look.ink)
                    .textSelection(.enabled)
            }
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                VerdictStamp(verdict: zettel.note.verdict)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .boxed(fill: Look.card)
    }

    private func noteBody(_ zettel: Zettel) -> some View {
        let note = zettel.note
        return VStack(alignment: .leading, spacing: Look.gap) {
            Text(note.title)
                .font(Look.noteTitle)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !note.shortAnswer.isEmpty {
                Text(note.shortAnswer)
                    .font(Look.lead)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !note.cleanSteps.isEmpty {
                NumberedList(note.cleanSteps)
            }
            if zettel.mode == .scam, !note.scam.reasons.isEmpty {
                VStack(alignment: .leading, spacing: Look.tight) {
                    Text(T("scam.reasons"))
                        .font(Look.sectionTitle)
                        .foregroundStyle(Look.ink)
                        .accessibilityAddTraits(.isHeader)
                    NumberedList(Array(note.scam.reasons.prefix(3)), fill: Look.ink, ink: Look.paper, framed: false)
                }
            }
            Text(T("note.mayErr"))
                .font(Look.small)
                .foregroundStyle(Look.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Blaue Vorlese-Leiste oben im Zettel: „Pause“ oder „Vorlesen“, Zustand, Tempo. Die ganze Leiste ist ein Knopf.
    private func readBar(_ note: HelperNote) -> some View {
        Button {
            if reader.isSpeaking {
                reader.stop()
            } else {
                speak(note)
            }
        } label: {
            HStack(spacing: 10) {
                Text(reader.isSpeaking ? T("note.read.pause") : T("note.read"))
                    .font(Look.bodyStrong)
                    .lineLimit(1)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .overlay(Capsule().strokeBorder(Look.onAccent, lineWidth: 1.5))
                    .fixedSize()
                Text(reader.isSpeaking ? T("note.read.running") : T("note.read.hint"))
                    .font(Look.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text((ReadingRate(rawValue: rate) ?? .slow).title)
                    .font(Look.small)
                    .lineLimit(1)
            }
            .foregroundStyle(Look.onAccent)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Look.accent)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(reader.isSpeaking ? T("note.read.stop") : T("note.read"))
        .accessibilityAddTraits(.isButton)
    }

    private var emergencyBox: some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            Text(T("emergency.title"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.onEmergency)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                if let url = URL(string: "tel:112") { openURL(url) }
            } label: {
                Text(T("emergency.call"))
                    .font(Look.display)
                    .foregroundStyle(Look.emergencyFill)
                    .frame(maxWidth: .infinity, minHeight: Look.buttonHeight + 10)
                    .background(Look.onEmergency)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Look.emergencyFill)
    }

    /// „Was Sie jetzt tun“: Kasten mit rotem Balken links.
    private func whatToDo(_ items: [String]) -> some View {
        SideBarBox(bar: Look.caution) {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("scam.todo"))
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    Text(verbatim: "\(index + 1). \(item)")
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Gesundheit, Geld, Recht: wen man lieber fragt (gelber Balken links).
    @ViewBuilder
    private func carefulBox(_ note: HelperNote) -> some View {
        switch note.topic {
        case .health, .money, .law:
            SideBarBox(bar: Look.accent) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("careful.\(note.topic.rawValue)"))
                        .font(Look.sectionTitle)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if !note.askWhom.isEmpty {
                        Text(T("careful.askWhom", note.askWhom))
                            .font(Look.lead)
                            .foregroundStyle(Look.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        case .emergency, .none:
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
            if let left = asker.freeLeftToday(core: core) {
                Text(T("note.rewrite.costs", left))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .disabled(asker.isWorking)
    }

    @ViewBuilder
    private func shareButtons(_ zettel: Zettel) -> some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        let text = zettel.note.shareText(question: zettel.question, intro: T("share.intro"), footer: T("share.footer"))
        VStack(alignment: .leading, spacing: Look.tight) {
            if let url = person.messageURL(body: text) {
                Button(T("share.toTrusted", person.displayName)) { openURL(url) }
                    .buttonStyle(.word)
            }
            if zettel.mode == .scam {
                ButtonPair {
                    if let call = person.callURL {
                        Button(T("scam.callTrusted", person.displayName)) { openURL(call) }
                            .buttonStyle(.wordOutlined)
                    } else {
                        shareLink(text, isSet: person.isSet)
                    }
                } second: {
                    Button(T("scam.new")) {
                        asker.path = []
                        asker.openTab = .scam
                    }
                    .buttonStyle(.wordOutlined)
                }
                if person.callURL != nil { shareLink(text, isSet: person.isSet) }
            } else {
                shareLink(text, isSet: person.isSet)
            }
            if !person.isSet {
                Text(T("share.setTrusted"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func shareLink(_ text: String, isSet: Bool) -> some View {
        ShareLink(item: text) {
            Text(isSet ? T("share.other") : T("share.send"))
        }
        .buttonStyle(.wordOutlined)
    }

    // MARK: Vorlesen

    private func autoRead(_ note: HelperNote) {
        guard readAloud, lastRead != note else { return }
        lastRead = note
        speak(note)
    }

    private func speak(_ note: HelperNote) {
        reader.speak(note.readAloudText, languageCode: AppLanguageChoice.resolvedCode, rate: ReadingRate(rawValue: rate) ?? .slow)
    }
}
