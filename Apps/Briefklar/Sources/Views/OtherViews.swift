import SwiftUI
import SwiftData
import PhotoCore

/// Alle Briefe: offen (nach Frist) und erledigt, mit Suche.
struct LettersView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.today) private var today
    @Query(sort: \LetterCase.createdAt, order: .reverse) private var cases: [LetterCase]
    @State private var showClosed = false
    @State private var search = ""
    @State private var doomed: LetterCase?

    private var shown: [LetterCase] {
        let base = showClosed ? cases.filter(\.isClosed) : Letters.sortedOpen(cases, now: today)
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return base }
        return base.filter {
            $0.title.localizedCaseInsensitiveContains(query) || $0.sender.localizedCaseInsensitiveContains(query)
                || $0.notes.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if cases.isEmpty {
                    EmptyText(title: T("letters.empty.title"), message: T("letters.empty.body"))
                } else {
                    list
                }
            }
            .background(Palette.surface)
            .navigationTitle(T("tab.letters"))
            .navigationDestination(for: LetterCase.self) { LetterDetailView(item: $0) }
            .confirmationDialog(T("detail.delete.confirm"), isPresented: Binding(get: { doomed != nil }, set: { if !$0 { doomed = nil } }),
                                titleVisibility: .visible, presenting: doomed) { item in
                Button(T("detail.delete"), role: .destructive) {
                    ReminderPlan.remove(item.id)
                    context.delete(item)
                    try? context.save()
                }
            }
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            Picker(T("tab.letters"), selection: $showClosed) {
                Text(T("letters.open")).tag(false)
                Text(T("letters.done")).tag(true)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            if shown.isEmpty {
                if !search.isEmpty {
                    EmptyText(title: T("letters.search.empty"), message: T("letters.search.empty.body"))
                } else if showClosed {
                    EmptyText(title: T("letters.done.empty"), message: T("letters.done.empty.body"))
                } else {
                    EmptyText(title: T("letters.open.empty"), message: T("letters.open.empty.body"))
                }
            } else {
                List(shown) { item in
                    NavigationLink(value: item) { LetterRow(item: item) }
                        .listRowSeparator(.hidden)
                        .overlay(alignment: .bottom) { Perforation() }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 16))
                        .swipeActions {
                            Button(T("common.delete")) { doomed = item }.tint(.red)
                        }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .searchable(text: $search, prompt: T("letters.search"))
    }
}

/// Leerer Zustand: ein angedeuteter Brief mit Abriss, die Kamera liegt in der Leiste darunter.
struct EmptyText: View {
    let title: String
    let message: String

    var body: some View {
        ScrollView {
            SketchSheet {
                Text(title).font(.post(.title2, strong: true)).foregroundStyle(Palette.ink)
                Text(message).font(.post(.body)).foregroundStyle(Palette.soft)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(20)
        }
    }
}

/// Hilfe: eine Liste. Was tun, wenn …, darunter die Beratungsstellen im eigenen Land.
struct HelpView: View {
    private var situations: [(title: String, text: String)] {
        [
            (T("help.s.missed"), T("help.s.missed.body")),
            (T("help.s.cantpay"), T("help.s.cantpay.body")),
            (T("help.s.disagree"), T("help.s.disagree.body")),
            (T("help.s.unclear"), T("help.s.unclear.body")),
            (T("help.s.scam"), T("help.s.scam.body"))
        ]
    }

    private var countryName: String {
        switch Letters.country {
        case "AT": return T("country.AT")
        case "CH": return T("country.CH")
        default: return T("country.DE")
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    heading(T("help.situations"))
                    ForEach(Array(situations.enumerated()), id: \.offset) { _, item in
                        SituationRow(title: item.title, text: item.text)
                    }
                    heading(T("help.centers", countryName)).padding(.top, 28)
                    ForEach(AdviceCenters.all(country: Letters.country)) { AdviceRow(center: $0) }
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("help.asof", AdviceCenters.asOf)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        LegalNote()
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Palette.surface)
            .navigationTitle(T("tab.help"))
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(.post(.title3, strong: true))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 8)
            .accessibilityAddTraits(.isHeader)
    }
}

struct SituationRow: View {
    let title: String
    let text: String
    @State private var isOpen = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { isOpen.toggle() }
            } label: {
                HStack(spacing: 12) {
                    Text(title).font(.post(.body)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down")
                        .font(.post(.footnote, strong: true))
                        .foregroundStyle(Palette.blue)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? text : "")
            if isOpen {
                Text(text).font(.post(.body)).foregroundStyle(Palette.soft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 16)
            }
        }
        .overlay(alignment: .bottom) { Perforation() }
    }
}

/// Profil mit den gemeinsamen Einstellungen, Sprache der App und der Erklärung.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var language = OnboardingStore.load()["language"] ?? "app"
    @State private var country = Letters.country

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]), onDeleteAllData: deleteAll) {
                Section {
                    LanguagePicker()
                    Picker(T("profile.language"), selection: $language) {
                        ForEach(Letters.languageOptions) { option in
                            Text(Letters.languageTitle(option.id)).tag(option.id)
                        }
                    }
                    Picker(T("profile.country"), selection: $country) {
                        Text(T("country.DE")).tag("DE")
                        Text(T("country.AT")).tag("AT")
                        Text(T("country.CH")).tag("CH")
                    }
                } header: {
                    Text(T("profile.letters"))
                } footer: {
                    Text(T("profile.language.footer"))
                }
                Section {
                    NavigationLink {
                        BadgeList(store: badges)
                    } label: {
                        HStack {
                            Text(T("profile.badges"))
                            Spacer()
                            Text(verbatim: "\(badges.unlocked.count)/\(badges.all.count)").foregroundStyle(.secondary).monospacedDigit()
                        }
                    }
                } footer: {
                    Text(T("profile.independent"))
                }
            }
            .tint(Palette.blue)
            .deskBackground()
            .navigationTitle(T("tab.profile"))
            .background(ShotScroller())
            .onChange(of: language) { _, value in save("language", value) }
            .onChange(of: country) { _, value in save("country", value) }
        }
    }

    private func save(_ key: String, _ value: String) {
        var answers = OnboardingStore.load()
        answers[key] = value
        OnboardingStore.save(answers)
    }

    private func deleteAll() {
        AllData.delete(in: context)
        badges.reset()
        Task { await ReminderPlan.removeAll() }
    }
}

/// „Alle Daten löschen“: Briefe, Erinnerungen, Absender, Entwürfe, PDFs, Sprachwahl. Den Zwischenspeicher der Auswertung,
/// die Antworten vom Start und die Zustimmung löscht der Kern direkt danach.
@MainActor
enum AllData {
    static func delete(in context: ModelContext) {
        let all = (try? context.fetch(FetchDescriptor<LetterCase>())) ?? []
        for item in all {
            ReminderPlan.remove(item.id)
            context.delete(item)
        }
        try? context.save()
        SenderProfile.delete()
        ReplyPDF.deleteAll()
        UserDefaults.standard.removeObject(forKey: PlainWords.detailedKey)
        AppLang.choose("")
    }
}

/// Abzeichen als Liste mit Lochung, erreichte mit Datum.
struct BadgeList: View {
    let store: BadgeStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(store.all) { badge in
                    let day = store.unlocked[badge.id]
                    VStack(alignment: .leading, spacing: 3) {
                        Text(T("badge.\(badge.id)"))
                            .font(.post(.title3, strong: true))
                            .foregroundStyle(day == nil ? Palette.soft : Palette.ink)
                            .padding(.horizontal, day == nil ? 0 : 5)
                            .background(day == nil ? Color.clear : Palette.markText)
                        Text(T("badge.\(badge.id).d")).font(.post(.body)).foregroundStyle(Palette.soft)
                        if let day {
                            Text(T("badge.since", day.dayMonthYear)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    .accessibilityHint(day == nil ? T("badge.open") : "")
                    Perforation()
                }
            }
            .padding(.horizontal, 20)
        }
        .background(Palette.surface)
        .navigationTitle(T("profile.badges"))
    }
}

/// Neues Abzeichen: ein Abriss, der oben kurz hereinschaut. Antippen räumt ihn weg.
struct BadgeSlip: View {
    let badge: Badge
    let onDone: () -> Void

    var body: some View {
        Button(action: onDone) {
            Stub(isTorn: false) {
                Text(T("badge.new")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                Text(T("badge.\(badge.id)")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
            }
            .clipShape(TornPaper(bottom: true))
            .compositingGroup()
            .shadow(color: .black.opacity(0.16), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .transition(.move(edge: .top).combined(with: .opacity))
        .task(id: badge.id) {
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled { onDone() }
        }
    }
}
