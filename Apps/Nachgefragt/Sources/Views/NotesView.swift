import SwiftUI
import PhotoCore

/// „Meine Zettel“ (Entwurf M2): Suchfeld mit „Sprechen“, Filter „Alle“ / „Nur Prüfungen“ mit Anzahl,
/// Zettel nach Tagen mit Titel in eigenen Worten und Mini-Stempel bei Prüfungen. Nur auf diesem iPhone.
/// Löschen geht im geöffneten Zettel („Zettel löschen“) und im Profil.
struct NotesView: View {
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @State private var search = ""
    @State private var onlyChecks = false
    @State private var speech = SpeechInput()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if store.notes.isEmpty {
                    emptyBox
                } else {
                    searchField
                    if speech.isListening {
                        Text(speech.transcript.isEmpty ? T("ask.listening.hint") : speech.transcript)
                            .font(Look.lead)
                            .foregroundStyle(Look.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .boxed()
                            .padding(.top, Look.tight)
                    }
                    speechProblem
                    filter
                        .padding(.top, 12)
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
        .onDisappear { speech.cancel() }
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
            .padding(14)
        }
    }

    private var searchField: some View {
        HStack(spacing: 0) {
            TextField(T("notes.search"), text: $search)
                .font(Look.body)
                .foregroundStyle(Look.ink)
                .submitLabel(.search)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 54)
            Button {
                if speech.isListening {
                    speech.stop()
                } else {
                    speech.start(languageCode: AppLanguageChoice.resolvedCode) { text in
                        if !text.isEmpty { search = text }
                    }
                }
            } label: {
                Text(speech.isListening ? T("ask.speak.stop") : T("ask.speak"))
                    .font(Look.button)
                    .lineLimit(1)
                    .foregroundStyle(Look.onAccent)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 54)
                    .frame(maxHeight: .infinity)
                    .background(speech.isListening ? Look.caution : Look.accent)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .fixedSize(horizontal: true, vertical: false)
        }
        .fixedSize(horizontal: false, vertical: true)
        .overlay(Rectangle().stroke(Look.rule, lineWidth: Look.border))
    }

    @ViewBuilder
    private var speechProblem: some View {
        switch speech.status {
        case .denied: NoticeLine(text: T("ask.speak.denied"), color: Look.mute).padding(.top, Look.tight)
        case .unavailable: NoticeLine(text: T("ask.speak.unavailable"), color: Look.mute).padding(.top, Look.tight)
        default: EmptyView()
        }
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
            Rectangle()
                .fill(Look.rule)
                .frame(height: Look.dayRule)
                .accessibilityHidden(true)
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

/// Eine Zeile eines Zettels: Titel fett, darunter Art und Uhrzeit, bei Prüfungen rechts ein Mini-Stempel.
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
            HStack(alignment: .center, spacing: 10) {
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
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if zettel.mode == .scam {
                    Stamp(text: VerdictStamp.title(zettel.note.verdict), color: VerdictStamp.color(zettel.note.verdict), mini: true)
                }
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
