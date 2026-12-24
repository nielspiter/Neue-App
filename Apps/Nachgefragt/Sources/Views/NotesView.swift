import SwiftUI
import PhotoCore

/// „Meine Zettel“: Suchfeld mit Mikrofon, Filter „Alle“ / „Prüfungen“ mit Anzahl, Zettel nach Tagen. Nur auf diesem iPhone.
/// Löschen geht im geöffneten Zettel („Zettel löschen“) und im Profil.
struct NotesView: View {
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @State private var search = ""
    @State private var onlyChecks = false
    @State private var speech = SpeechInput()
    @State private var showsMicIntro = false

    var body: some View {
        // Um Mitternacht wird aus „Heute“ „Gestern“.
        let _ = asker.dayMark
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if store.saveFailed { NoticeLine(text: T("notes.saveFailed")).padding(.bottom, Look.gap) }
                if store.notes.isEmpty {
                    emptyBox
                } else {
                    searchField
                    VStack(alignment: .leading, spacing: Look.tight) {
                        SpeechStatusView(speech: speech, hint: T("ask.listening.hint"))
                    }
                    .padding(.top, speech.status == .idle ? 0 : Look.tight)
                    filter
                        .padding(.top, 12)
                    results
                }
                Text(T("notes.local"))
                    .font(Look.small)
                    .foregroundStyle(Look.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Look.gap)
            }
            .padding(.horizontal, Look.gutter)
            .padding(.top, 2)
            .padding(.bottom, Look.gap * 2)
        }
        .scrollDismissesKeyboard(.interactively)
        .speechSupport(speech, asksFirst: $showsMicIntro, start: startListening)
    }

    @ViewBuilder
    private var results: some View {
        let shown = store.notes.matching(search, onlyChecks: onlyChecks)
        if shown.isEmpty {
            Text(T("notes.noMatch"))
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Look.gap)
        }
        ForEach(shown.groupedByDay()) { group in
            dayHeader(group.day)
            ForEach(group.notes) { zettel in
                NoteRow(zettel: zettel) { asker.path = [.note(zettel.id)] }
            }
        }
    }

    private func startListening() {
        speech.start(languageCode: AppLanguageChoice.resolvedCode) { text, _ in search = text }
    }

    // MARK: Teile

    /// Links ausgerichtet, mit klarem nächsten Schritt (keine zentrierte Leere).
    private var emptyBox: some View {
        PaperNote {
            VStack(alignment: .leading, spacing: Look.tight) {
                Text(T("notes.empty.title"))
                    .font(Look.sectionTitle)
                    .foregroundStyle(Look.ink)
                Text(T("notes.empty.text"))
                    .font(Look.body)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .padding(.trailing, Look.tight)
        }
    }

    private var searchField: some View {
        HStack(spacing: 0) {
            TextField(T("notes.search"), text: $search)
                .font(Look.body)
                .foregroundStyle(Look.ink)
                .submitLabel(.search)
                .padding(.leading, 16)
                .frame(maxWidth: .infinity, minHeight: 52)
            if !search.isEmpty {
                Button { search = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Look.mute)
                        .frame(width: 44, height: 52)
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
                    .foregroundStyle(speech.isListening ? Look.caution : Look.accent)
                    .frame(width: 52, height: 52)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(speech.status == .starting || speech.status == .finishing)
            .accessibilityLabel(speech.isListening ? T("ask.speak.stop") : T("notes.search.speak"))
        }
        .background(Look.card)
        .cardFrame()
    }

    private var filter: some View {
        let checks = store.notes.filter { $0.mode == .scam }.count
        return SegmentPair(
            left: T("notes.filter.all", store.notes.count),
            right: T("notes.filter.checks", checks),
            selected: onlyChecks ? 1 : 0,
            selectedFill: Look.highlight,
            selectedInk: Look.onHighlight,
            selectedBorder: Look.rule,
            onLeft: { onlyChecks = false },
            onRight: { onlyChecks = true }
        )
    }

    private func dayHeader(_ day: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Self.dayTitle(day))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, Look.gap)
    }

    /// „Heute, 14. Dezember“, „Gestern“, sonst „Dienstag, 8. Dezember“ in der gewählten Sprache.
    static func dayTitle(_ day: Date) -> String {
        let calendar = Calendar.current
        let locale = AppLanguageChoice.locale
        if calendar.isDateInToday(day) {
            return T("notes.today", day.formatted(.dateTime.day().month(.wide).locale(locale)))
        }
        if calendar.isDateInYesterday(day) { return T("notes.yesterday") }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(locale))
    }
}

/// Eine Zeile eines Zettels: kleiner Zettel, Titel, darunter Art und Uhrzeit, bei Prüfungen das Urteil.
/// Trennlinie darunter; die ganze Zeile ist antippbar.
struct NoteRow: View {
    let zettel: Zettel
    let showsDay: Bool
    let onOpen: () -> Void

    init(zettel: Zettel, showsDay: Bool = false, onOpen: @escaping () -> Void) {
        self.zettel = zettel
        self.showsDay = showsDay
        self.onOpen = onOpen
    }

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: .top, spacing: 14) {
                FoldedNoteMark(side: 32, color: zettel.mode == .scam ? VerdictHeader.color(zettel.note.verdict) : Look.accent)
                    .padding(.top, 2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(zettel.note.title.isEmpty ? zettel.question : zettel.note.title)
                        .font(Look.rowTitle)
                        .foregroundStyle(Look.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(subline)
                        .font(Look.small)
                        .foregroundStyle(Look.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    if zettel.mode == .scam { VerdictTag(verdict: zettel.note.verdict) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Look.rule).frame(height: Look.hairline)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("notes.open"))
    }

    private var subline: String {
        let kind: String
        switch zettel.mode {
        case .scam: kind = T("notes.kind.scam")
        case .question: kind = zettel.photoCount > 0 ? T("notes.kind.photo") : T("notes.kind.question")
        }
        let when = showsDay
            ? zettel.date.noteStamp
            : zettel.date.formatted(.dateTime.hour().minute().locale(AppLanguageChoice.locale))
        return "\(kind) · \(when)"
    }
}
