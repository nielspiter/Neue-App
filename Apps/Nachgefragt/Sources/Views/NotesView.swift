import SwiftUI
import PhotoCore

/// „Antworten“: alle Antworten an einer Schnur, nach Tagen. Perle = Frage, Haken = „Vorsicht“. Oben die Suche mit Mikrofon; der Filter
/// „Alle“ / „Prüfungen“ kommt erst dazu, wenn gesucht wird. Nur auf diesem iPhone. Löschen geht in der geöffneten Antwort und im Profil.
struct NotesView: View {
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @State private var search = ""
    @State private var onlyChecks = false
    @State private var isSearching = ScreenshotSupport.showsSearch
    @State private var speech = SpeechInput()
    @State private var showsMicIntro = false
    @FocusState private var typing: Bool

    var body: some View {
        // Um Mitternacht wird aus „Heute“ „Gestern“.
        let _ = asker.dayMark
        PageScroll { height in
            VStack(alignment: .leading, spacing: 0) {
                PageHead(title: T("notes.title")) { asker.path = [.profile] }
                if store.deleteFailed { NoticeLine(text: T("notes.deleteFailed")).padding(.top, Look.gap) }
                if store.saveFailed { NoticeLine(text: T("notes.saveFailed")).padding(.top, Look.gap) }
                if store.notes.isEmpty {
                    emptyPart
                } else {
                    searchField.padding(.top, 12)
                    VStack(alignment: .leading, spacing: Look.tight) {
                        SpeechStatusView(speech: speech, hint: T("ask.listening.hint"))
                    }
                    .padding(.top, speech.status == .idle ? 0 : Look.tight)
                    if isSearching || onlyChecks || !search.isEmpty { filter.padding(.top, 12) }
                    results.padding(.top, 10)
                }
            }
            .padding(.horizontal, Look.gutter)
            .padding(.top, 8)
            .frame(minHeight: height, alignment: .top)
        }
        .speechSupport(speech, asksFirst: $showsMicIntro, start: startListening)
        .hidesMenu(typing)
        .onChange(of: typing) { _, now in
            if now { isSearching = true }
        }
    }

    // MARK: Schnur

    @ViewBuilder
    private var results: some View {
        let shown = store.matching(search, onlyChecks: onlyChecks)
        if shown.isEmpty {
            Text(T("notes.noMatch"))
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        } else {
            let groups = shown.groupedByDay()
            VStack(alignment: .leading, spacing: 0) {
                ForEach(groups) { group in
                    dayHeader(group.day, isFirst: group.id == groups.first?.id)
                    ForEach(group.notes) { zettel in
                        NoteRow(zettel: zettel) { asker.path = [.note(zettel.id)] }
                    }
                }
                Text(T("notes.local"))
                    .smallText()
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, NoteRow.textStart)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(alignment: .leading) { CordColumn() }
                // Die Schnur läuft weiter bis zum Menü.
                CordColumn().frame(minHeight: 24, maxHeight: .infinity)
            }
            .coordinateSpace(.named(CordColumn.space))
        }
    }

    private func dayHeader(_ day: Date, isFirst: Bool) -> some View {
        Text(Self.dayTitle(day))
            .font(.system(.subheadline))
            .foregroundStyle(Look.mute)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .padding(.leading, NoteRow.textStart)
            .padding(.top, isFirst ? 14 : 26)
            .padding(.bottom, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .leading) { CordColumn(startsHere: isFirst) }
    }

    private func startListening() {
        typing = false
        isSearching = true
        speech.start(languageCode: AppLanguageChoice.resolvedCode) { text, _ in search = text }
    }

    // MARK: Teile

    /// Noch keine Antwort: das Fragezeichen aus Schnur mit leerer Perle und der nächste Schritt als Knopf.
    private var emptyPart: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(spacing: -4) {
                QuestionCord(scale: 0.72)
                EmptyBead().frame(width: 84, height: 84)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 24)
            .padding(.bottom, 16)
            Text(T("notes.empty.title"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("notes.empty.text"))
                .font(Look.lead)
                .foregroundStyle(Look.mute)
            Button(T("notes.empty.button")) { asker.openTab = .ask }
                .buttonStyle(.word)
                .padding(.top, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.bottom, 24)
    }

    private var searchField: some View {
        HStack(spacing: 0) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 21))
                .foregroundStyle(Look.mute)
                .padding(.leading, 16)
                .accessibilityHidden(true)
            TextField(T("notes.search"), text: $search, prompt: Text(T("notes.search")).foregroundStyle(Look.mute))
                .font(Look.body)
                .foregroundStyle(Look.ink)
                .submitLabel(.search)
                .focused($typing)
                .padding(.leading, 12)
                .frame(maxWidth: .infinity, minHeight: 56)
            if !search.isEmpty {
                Button { search = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Look.mute)
                        .frame(width: 44, height: 56)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("notes.search.clear"))
            }
            Button {
                if speech.isListening {
                    speech.stop()
                } else if SpeechBridge.needsIntro(for: AppLanguageChoice.resolvedCode) {
                    showsMicIntro = true
                } else {
                    startListening()
                }
            } label: {
                Image(systemName: speech.isListening ? "stop.fill" : "mic")
                    .font(.system(size: 24))
                    .foregroundStyle(Look.accentText)
                    .frame(width: 56, height: 56)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(speech.status == .starting || speech.status == .finishing)
            .accessibilityLabel(speech.isListening ? T("ask.speak.stop") : T("notes.search.speak"))
        }
        .background(Look.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var filter: some View {
        SegmentPair(
            left: T("notes.filter.all", store.notes.count),
            right: T("notes.filter.checks", store.notes.filter { $0.mode == .scam }.count),
            selected: onlyChecks ? 1 : 0,
            onLeft: { onlyChecks = false },
            onRight: { onlyChecks = true }
        )
    }

    /// „Heute“, „Gestern“, sonst „Dienstag, 8. Dezember“ in der gewählten Sprache.
    static func dayTitle(_ day: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(day) { return T("notes.today") }
        if calendar.isDateInYesterday(day) { return T("notes.yesterday") }
        return day.formatted(Date.shownStyle().weekday(.wide).day().month(.wide))
    }
}

/// Helle Perle: Hier fehlt noch etwas.
struct EmptyBead: View {
    var body: some View {
        Canvas { context, size in
            CordInk.bead(at: CGPoint(x: size.width / 2, y: size.height / 2), radius: size.width / 2 - 1, fill: .light, in: context)
        }
        .accessibilityHidden(true)
    }
}

/// Eine Antwort an der Schnur: Perle oder Haken, Titel, darunter Urteil oder „Frage“ und die Zeit. Die ganze Zeile ist antippbar.
struct NoteRow: View {
    /// Der Text beginnt rechts neben der Schnur.
    static let textStart: CGFloat = 60

    let zettel: Zettel
    let showsDay: Bool
    let isFirst: Bool
    let isLast: Bool
    let onOpen: () -> Void

    init(zettel: Zettel, showsDay: Bool = false, isFirst: Bool = false, isLast: Bool = false, onOpen: @escaping () -> Void) {
        self.zettel = zettel
        self.showsDay = showsDay
        self.isFirst = isFirst
        self.isLast = isLast
        self.onOpen = onOpen
    }

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 2) {
                Text(zettel.note.title.isEmpty ? zettel.question : zettel.note.title)
                    .font(Look.rowTitle)
                    .foregroundStyle(Look.ink)
                Text(subline)
                    .smallText()
                    .foregroundStyle(Look.mute)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, Self.textStart)
            .padding(.top, 8 + lift)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity, minHeight: 74 + lift, alignment: .topLeading)
            .background(alignment: .leading) { CordColumn(startsHere: isFirst, endsHere: isLast) }
            .overlay(alignment: .topLeading) { CordMark(zettel: zettel).padding(.top, 8 + lift) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("notes.open"))
    }

    /// Über der ersten Zeile schaut das Ende der Schnur heraus.
    private var lift: CGFloat { isFirst ? 10 : 0 }

    /// „Vorsicht, Nachricht, 9:44“ mit dem Urteil in seiner Farbe, sonst „Frage, 9:41“.
    private var subline: AttributedString {
        let when = showsDay
            ? zettel.date.noteStamp
            : zettel.date.formatted(Date.shownStyle().hour().minute())
        guard zettel.mode == .scam else {
            return AttributedString((zettel.photoCount > 0 ? T("notes.kind.photo") : T("notes.kind.question")) + ", " + when)
        }
        var line = AttributedString(ScamWords.title(zettel.note.verdict))
        line.swiftUI.foregroundColor = zettel.note.verdict.color
        line.swiftUI.font = .system(.footnote, design: .default, weight: .semibold)
        line.append(AttributedString(", " + ScamWords.kind(zettel.source) + ", " + when))
        return line
    }
}
