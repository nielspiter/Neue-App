import SwiftUI
import SwiftData
import PhotoCore

/// Profil „Ich“ (Entwurf Profil-B1): Zahlen oben, „Meine Sammlung“, „Einstellungen“, „Abo und Texte“.
/// Abo, Datenschutz, Hilfe und Rechtliches kommen aus dem Kern (`CoreSettingsView`).
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var marks: [VerseMark]
    @Query private var prayers: [Prayer]
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readingDays: [ReadingDay]
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @AppStorage(Prefs.fontSizeKey) private var fontSize = 19.0
    @AppStorage(Prefs.reminderOnKey) private var reminderOn = false
    @AppStorage(Prefs.reminderHourKey) private var reminderHour = 7
    @AppStorage(Prefs.reminderMinuteKey) private var reminderMinute = 0
    @AppStorage("bibel.appearance") private var appearance = 0
    @AppStorage(AppLanguage.key) private var language = ""

    private var highlights: [VerseMark] { marks.filter(\.isHighlighted).sorted { $0.ref < $1.ref } }
    private var notes: [VerseMark] { marks.filter(\.hasNote).sorted { $0.updated > $1.updated } }
    private var bookmarks: [VerseMark] { marks.filter(\.bookmarked).sorted { $0.ref < $1.ref } }

    private var reminderDate: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: .now) ?? .now
        } set: { new in
            let c = Calendar.current.dateComponents([.hour, .minute], from: new)
            reminderHour = c.hour ?? 7
            reminderMinute = c.minute ?? 0
            Task { await ReminderPlanner.refresh() }
        }
    }

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                Section {
                    stats
                } header: {
                    Text(T("tab.me")).textRole(.title).foregroundStyle(Palette.ink).textCase(nil)
                }
                .listRowBackground(Palette.card)

                Section(T("me.collection")) {
                    NavigationLink { MarkList(kind: .highlights) } label: {
                        LineRow(symbol: "highlighter", title: T("me.highlights"), value: "\(highlights.count)", chevron: false)
                    }
                    NavigationLink { MarkList(kind: .notes) } label: {
                        LineRow(symbol: "note.text", title: T("me.notes"), value: "\(notes.count)", chevron: false)
                    }
                    NavigationLink { MarkList(kind: .bookmarks) } label: {
                        LineRow(symbol: "bookmark", title: T("me.bookmarks"), value: "\(bookmarks.count)", chevron: false)
                    }
                    NavigationLink { BadgeGrid(store: badges).padding().paperBackground() } label: {
                        LineRow(symbol: "rosette", title: T("me.badges"), chevron: false)
                    }
                }
                .listRowBackground(Palette.card)

                Section(T("me.settings")) {
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLanguage.codes, id: \.self) { Text(AppLanguage.nativeName($0)).tag($0) }
                    } label: {
                        Label(T("settings.language"), systemImage: "character.bubble")
                    }
                    Picker(selection: $translationRaw) {
                        ForEach(Translation.allCases) { Text($0.title).tag($0.rawValue) }
                    } label: {
                        Label(T("settings.translation"), systemImage: "globe")
                    }
                    Stepper(value: $fontSize, in: 15...28, step: 1) {
                        Label(T("settings.fontSize", Int(fontSize)), systemImage: "textformat.size")
                    }
                    Toggle(isOn: $reminderOn) {
                        Label(T("settings.reminder"), systemImage: "bell")
                    }
                    .onChange(of: reminderOn) { _, _ in Task { await ReminderPlanner.refresh() } }
                    if reminderOn {
                        DatePicker(T("settings.reminderTime"), selection: reminderDate, displayedComponents: .hourAndMinute)
                    }
                    Picker(selection: $appearance) {
                        Text(T("settings.appearance.system")).tag(0)
                        Text(T("settings.appearance.light")).tag(1)
                        Text(T("settings.appearance.dark")).tag(2)
                    } label: {
                        Label(T("settings.appearance"), systemImage: "moon")
                    }
                }
                .listRowBackground(Palette.card)

                Section {
                    NavigationLink { AboutTextsView() } label: {
                        LineRow(symbol: "doc.text", title: T("me.about"), chevron: false)
                    }
                    if !notes.isEmpty {
                        if core.purchases.hasAccess {
                            ShareLink(item: NotesExport.text(notes, translation: Translation(rawValue: translationRaw) ?? .standard)) {
                                Label(T("me.export"), systemImage: "square.and.arrow.up")
                            }
                        } else {
                            Button { core.isPaywallPresented = true } label: {
                                Label(T("me.export"), systemImage: "lock")
                            }
                        }
                    }
                } footer: {
                    Text(T("me.private"))
                }
                .listRowBackground(Palette.card)
            }
            .scrollContentBackground(.hidden)
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(Palette.accent)
    }

    private var stats: some View {
        HStack {
            stat(highlights.count, T("me.highlights"))
            stat(notes.count, T("me.notes"))
            stat(bookmarks.count, T("me.bookmarks"))
        }
        .padding(.vertical, 6)
        .overlay(alignment: .topTrailing) {
            StreakBadge(days: ReadingStats.streak(readingDays)).font(.caption).offset(y: -32)
        }
    }

    private func stat(_ n: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(n)").font(.system(size: 30, weight: .regular, design: .serif)).foregroundStyle(Palette.ink)
            Text(label).font(.caption).foregroundStyle(Palette.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func deleteAll() {
        try? context.delete(model: VerseMark.self)
        try? context.delete(model: Prayer.self)
        try? context.delete(model: PlanEnrollment.self)
        try? context.delete(model: ReadingDay.self)
        try? context.save()
        badges.reset()
        reminderOn = false
        Task { await ReminderPlanner.refresh() }
    }
}

/// Liste der Markierungen, Notizen oder Lesezeichen, nach Bibel-Reihenfolge, durchsuchbar.
struct MarkList: View {
    enum Kind { case highlights, notes, bookmarks }
    let kind: Kind
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @AppStorage(Prefs.translationKey) private var translationRaw = Translation.standard.rawValue
    @Query private var marks: [VerseMark]
    @State private var query = ""

    private var translation: Translation { Translation(rawValue: translationRaw) ?? .standard }

    private var items: [VerseMark] {
        let base: [VerseMark]
        switch kind {
        case .highlights: base = marks.filter(\.isHighlighted)
        case .notes: base = marks.filter(\.hasNote)
        case .bookmarks: base = marks.filter(\.bookmarked)
        }
        let q = query.trimmingCharacters(in: .whitespaces)
        let filtered = q.isEmpty ? base : base.filter {
            $0.note.localizedCaseInsensitiveContains(q) || $0.ref.label.localizedCaseInsensitiveContains(q)
                || (Bible.text(translation)?.text($0.ref) ?? "").localizedCaseInsensitiveContains(q)
        }
        return filtered.sorted { $0.ref < $1.ref }
    }

    private var title: String {
        switch kind {
        case .highlights: return T("me.highlights")
        case .notes: return T("me.notes")
        case .bookmarks: return T("me.bookmarks")
        }
    }

    var body: some View {
        List {
            if items.isEmpty {
                Text(T("me.empty")).foregroundStyle(Palette.muted)
            }
            ForEach(items) { m in
                Button {
                    nav.open(ChapterRef(book: m.book, chapter: m.chapter), verse: m.verse)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        if m.isHighlighted {
                            RoundedRectangle(cornerRadius: 2).fill(MarkColor.all[min(m.colorIndex, MarkColor.all.count - 1)])
                                .frame(width: 6)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(m.ref.label).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                            Text(Bible.text(translation)?.text(m.ref) ?? "").font(.system(.body, design: .serif))
                                .foregroundStyle(Palette.ink).lineLimit(3)
                            if kind == .notes || m.hasNote {
                                Text(m.note).font(.callout).foregroundStyle(Palette.muted)
                            }
                        }
                    }
                }
                .listRowBackground(Palette.card)
            }
            .onDelete { idx in
                let list = items
                for i in idx {
                    let m = list[i]
                    switch kind {
                    case .highlights: m.colorIndex = -1
                    case .notes: m.note = ""
                    case .bookmarks: m.bookmarked = false
                    }
                    if m.isEmpty { context.delete(m) }
                }
                try? context.save()
            }
        }
        .searchable(text: $query, prompt: T("me.search"))
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle(title)
    }
}

/// Herkunft und Lizenz der Texte.
struct AboutTextsView: View {
    var body: some View {
        List {
            Section {
                ForEach(Translation.allCases) { t in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(t.title).font(.headline)
                        Text(t.source).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    .padding(.vertical, 4)
                }
            } footer: {
                Text(T("about.footer"))
            }
            .listRowBackground(Palette.card)
            Section {
                Text(T("about.plans"))
            }
            .listRowBackground(Palette.card)
        }
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle(T("me.about"))
    }
}

/// Notizen als Text zum Teilen (über das Teilen-Menü von iOS, nicht über iCloud).
enum NotesExport {
    static func text(_ notes: [VerseMark], translation: Translation) -> String {
        let bible = Bible.text(translation)
        return notes.sorted { $0.ref < $1.ref }.map { m in
            "\(m.ref.label)\n„\(bible?.text(m.ref) ?? "")“\n\(m.note)"
        }.joined(separator: "\n\n")
    }
}
