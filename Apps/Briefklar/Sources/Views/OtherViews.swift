import SwiftUI
import SwiftData
import PhotoCore

/// Alle Briefe: offen (nach Frist) und erledigt, mit Suche.
struct LettersView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \LetterCase.createdAt, order: .reverse) private var cases: [LetterCase]
    @State private var showClosed = false
    @State private var search = ""
    let onScan: () -> Void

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
                    EmptyStateView(systemImage: "folder", title: T("letters.empty.title"), message: T("letters.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                        .frame(maxHeight: .infinity)
                } else {
                    VStack(spacing: 0) {
                        Picker("", selection: $showClosed) {
                            Text(T("letters.open")).tag(false)
                            Text(T("letters.done")).tag(true)
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        if shown.isEmpty {
                            EmptyStateView(systemImage: showClosed ? "checkmark.seal" : "tray",
                                           title: showClosed ? T("letters.done.empty") : T("letters.open.empty"),
                                           message: showClosed ? T("letters.done.empty.body") : T("letters.open.empty.body"))
                                .frame(maxHeight: .infinity)
                        } else {
                            List {
                                ForEach(shown) { item in
                                    NavigationLink { LetterDetailView(item: item) } label: { LetterRow(item: item) }
                                        .listRowSeparator(.hidden)
                                        .listRowBackground(Color.clear)
                                        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 12))
                                }
                                .onDelete { offsets in
                                    let doomed = offsets.map { shown[$0] }
                                    for item in doomed {
                                        Letters.cancelReminders(for: item)
                                        context.delete(item)
                                    }
                                    try? context.save()
                                }
                            }
                            .listStyle(.plain)
                            .scrollContentBackground(.hidden)
                        }
                    }
                }
            }
            .screenBackground()
            .navigationTitle(T("tab.letters"))
            .searchable(text: $search, prompt: T("letters.search"))
        }
    }
}

/// Hilfe: Was tun, wenn …, und Beratungsstellen im eigenen Land.
struct HelpView: View {
    @Environment(\.theme) private var theme

    private let situations: [(String, String, String)] = [
        ("clock.badge.exclamationmark.fill", "help.s.missed", "help.s.missed.body"),
        ("eurosign.circle.fill", "help.s.cantpay", "help.s.cantpay.body"),
        ("hand.raised.fill", "help.s.disagree", "help.s.disagree.body"),
        ("questionmark.bubble.fill", "help.s.unclear", "help.s.unclear.body"),
        ("exclamationmark.shield.fill", "help.s.scam", "help.s.scam.body")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("help.intro")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    SectionHeader(T("help.situations"))
                    ForEach(situations, id: \.1) { item in
                        SituationCard(symbol: item.0, title: situationTitle(item.1), text: situationBody(item.2))
                    }
                    SectionHeader(T("help.centers"), trailing: T("country.\(Letters.country)"))
                    Card {
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(AdviceCenters.all(country: Letters.country)) { center in
                                AdviceRow(center: center)
                            }
                        }
                    }
                    Text(T("help.asof", AdviceCenters.asOf)).font(theme.font(.caption)).foregroundStyle(.secondary)
                    LegalNote()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.help"))
        }
    }

    // Feste Schlüssel, damit die Übersetzungs-Prüfung sie findet.
    private func situationTitle(_ key: String) -> String {
        switch key {
        case "help.s.missed": return T("help.s.missed")
        case "help.s.cantpay": return T("help.s.cantpay")
        case "help.s.disagree": return T("help.s.disagree")
        case "help.s.unclear": return T("help.s.unclear")
        default: return T("help.s.scam")
        }
    }

    private func situationBody(_ key: String) -> String {
        switch key {
        case "help.s.missed.body": return T("help.s.missed.body")
        case "help.s.cantpay.body": return T("help.s.cantpay.body")
        case "help.s.disagree.body": return T("help.s.disagree.body")
        case "help.s.unclear.body": return T("help.s.unclear.body")
        default: return T("help.s.scam.body")
        }
    }
}

struct SituationCard: View {
    @Environment(\.theme) private var theme
    let symbol: String
    let title: String
    let text: String
    @State private var open = false

    var body: some View {
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { open.toggle() }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: symbol).foregroundStyle(theme.accent).frame(width: 26)
                        Text(title).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.down")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(.secondary)
                            .rotationEffect(.degrees(open ? 180 : 0))
                    }
                }
                .buttonStyle(.plain)
                if open {
                    Text(text).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity)
                }
            }
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen und der Erklärsprache.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var language = OnboardingStore.load()["language"] ?? "app"
    @State private var country = Letters.country

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.language"), selection: $language) {
                        ForEach(Letters.languageOptions, id: \.id) { option in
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
                        ScrollView {
                            BadgeGrid(store: badges).padding(20)
                        }
                        .screenBackground()
                        .navigationTitle(T("profile.badges"))
                    } label: {
                        HStack {
                            Label(T("profile.badges"), systemImage: "rosette")
                            Spacer()
                            Text("\(badges.unlocked.count)/\(badges.all.count)").foregroundStyle(.secondary).monospacedDigit()
                        }
                    }
                } footer: {
                    Text(T("profile.independent"))
                }
            }
            .navigationTitle(T("tab.profile"))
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
        let all = (try? context.fetch(FetchDescriptor<LetterCase>())) ?? []
        all.forEach(Letters.cancelReminders(for:))
        try? context.delete(model: LetterCase.self)
        try? context.save()
        badges.reset()
    }
}
