import SwiftUI
import PhotoCore

/// Antwort-Zettel: Überschrift groß, Kurzantwort, nummerierte Schritte, Hinweise, Knöpfe mit Wort.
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
    }

    // MARK: Inhalt

    @ViewBuilder
    private func content(_ zettel: Zettel) -> some View {
        let note = zettel.note
        VStack(alignment: .leading, spacing: Look.gap) {
            if !zettel.question.isEmpty || zettel.photoCount > 0 {
                Text(questionLine(zettel))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if note.isEmergency { emergencyBox }
            if zettel.mode == .scam { VerdictStamp(verdict: note.verdict) }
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
            readButton(note)
            if !note.cleanSteps.isEmpty { numbered(T("note.steps"), note.cleanSteps) }
            if zettel.mode == .scam {
                if !note.scam.reasons.isEmpty { bulleted(T("scam.reasons"), note.scam.reasons) }
                if !note.scam.whatToDo.isEmpty { numbered(T("scam.todo"), note.scam.whatToDo) }
            }
            carefulBox(note)
            if !note.unsure.isEmpty {
                NoticeLine(text: note.unsure, color: Look.unclear)
            }
            moreSection(note)
            Text(T("note.mayErr"))
                .font(Look.bodyStrong)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
                .boxed(fill: Look.field)
            if asker.isWorking { WorkingLine() }
            if let message = asker.errorMessage { NoticeLine(text: message) }
            rewriteButtons(zettel)
            shareButtons(zettel)
        }
        .padding(.top, Look.tight)
    }

    private func questionLine(_ zettel: Zettel) -> String {
        var parts: [String] = []
        if !zettel.question.isEmpty { parts.append(T("note.youAsked", zettel.question)) }
        if zettel.photoCount > 0 { parts.append(T("note.photos", zettel.photoCount)) }
        parts.append(zettel.date.noteStamp)
        return parts.joined(separator: "\n")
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
                    .font(Look.speakButton)
                    .foregroundStyle(Look.emergencyFill)
                    .frame(maxWidth: .infinity, minHeight: Look.buttonHeight + 10)
                    .background(Look.onEmergency, in: RoundedRectangle(cornerRadius: Look.radius))
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Look.emergencyFill, in: RoundedRectangle(cornerRadius: Look.radius))
    }

    @ViewBuilder
    private func carefulBox(_ note: HelperNote) -> some View {
        switch note.topic {
        case .health, .money, .law:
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
            .boxed(color: Look.unclear)
        case .emergency, .none:
            EmptyView()
        }
    }

    private func numbered(_ title: String, _ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            Text(title)
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(index + 1).")
                        .font(Look.stepNumber)
                        .foregroundStyle(Look.accent)
                        .frame(minWidth: 34, alignment: .leading)
                    Text(item)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func bulleted(_ title: String, _ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: Look.tight) {
            Text(title)
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
            ForEach(Array(items.prefix(3).enumerated()), id: \.offset) { _, item in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Rectangle()
                        .fill(Look.ink)
                        .frame(width: 10, height: 10)
                        .accessibilityHidden(true)
                    Text(item)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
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

    private func readButton(_ note: HelperNote) -> some View {
        Button(reader.isSpeaking ? T("note.read.stop") : T("note.read")) {
            if reader.isSpeaking {
                reader.stop()
            } else {
                speak(note)
            }
        }
        .buttonStyle(.word)
    }

    private func rewriteButtons(_ zettel: Zettel) -> some View {
        VStack(spacing: Look.tight) {
            Button(T("note.simpler")) {
                reader.stop()
                asker.rewrite(zettel, style: .simpler, core: core, store: store)
            }
            .buttonStyle(.wordOutlined)
            Button(T("note.longer")) {
                reader.stop()
                showsMore = true
                asker.rewrite(zettel, style: .longer, core: core, store: store)
            }
            .buttonStyle(.wordOutlined)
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
            if zettel.mode == .scam, let call = person.callURL {
                Button(T("scam.callTrusted", person.displayName)) { openURL(call) }
                    .buttonStyle(.wordOutlined)
            }
        }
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
