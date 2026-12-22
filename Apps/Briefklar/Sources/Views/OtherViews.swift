import SwiftUI
import SwiftData
import PhotoCore

/// Alle Briefe: offen (nach Frist) und erledigt, mit Suche.
struct LettersView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \LetterCase.createdAt, order: .reverse) private var cases: [LetterCase]
    @State private var showClosed = false
    @State private var search = ""
    @State private var doomed: LetterCase?

    private var shown: [LetterCase] {
        let base = showClosed ? cases.filter(\.isClosed) : Letters.sortedOpen(cases)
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
                    ReminderPlan.cancel(item.id)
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
                        .listRowSeparatorTint(Palette.line)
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

/// Leerer Zustand: nur Text, die Kamera liegt in der Leiste darunter.
struct EmptyText: View {
    let title: String
    let message: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(title).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink)
                Text(message).font(.body).foregroundStyle(Palette.soft)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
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
                        Text(T("help.asof", AdviceCenters.asOf)).font(.subheadline).foregroundStyle(Palette.soft)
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
            .font(.title3.weight(.semibold))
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
                    Text(title).font(.body).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.semibold))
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
                Text(text).font(.body).foregroundStyle(Palette.soft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 16)
            }
        }
        .overlay(alignment: .bottom) { Hairline() }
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
                        ScrollView { BadgeGrid(store: badges).padding(20) }
                            .background(Palette.surface)
                            .navigationTitle(T("profile.badges"))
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
        language = "app"
    }
}

/// „Alle Daten löschen“: Briefe, Erinnerungen, Absender, Entwürfe, PDFs. Den Zwischenspeicher der Auswertung,
/// die Antworten vom Start und die Zustimmung löscht der Kern direkt danach.
@MainActor
enum AllData {
    static func delete(in context: ModelContext) {
        let all = (try? context.fetch(FetchDescriptor<LetterCase>())) ?? []
        for item in all {
            ReminderPlan.cancel(item.id)
            context.delete(item)
        }
        try? context.save()
        SenderProfile.delete()
        ReplyPDF.deleteAll()
        UserDefaults.standard.removeObject(forKey: PlainWords.detailedKey)
    }
}
