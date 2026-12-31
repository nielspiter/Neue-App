import SwiftUI
import SwiftData
import PhotoCore

/// Profil: eine Zeile je Einstellung mit dem, was gerade gilt.
struct ProfileScreen: View {
    enum Page: Hashable { case language, country, appLanguage, legal, badges }

    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @AppStorage(AppLang.key) private var appLanguage = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var language = OnboardingStore.load()["language"] ?? "app"
    @State private var country = Letters.country
    @State private var path: [Page] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("tab.profile")).padding(.bottom, 10)
                    row(T("profile.language"), Letters.languageTitle(language), isFirst: true) { path = [.language] }
                    row(T("profile.country"), T("country.\(country)")) { path = [.country] }
                    row(T("profile.applanguage"), appLanguageName) { path = [.appLanguage] }
                    VStack(alignment: .leading, spacing: 0) {
                        // Mit Abo zu Kündigen und Wiederherstellen, ohne Abo zur Bezahlseite.
                        row("Premium", core.purchases.hasAccess ? T("profile.premium.on") : T("profile.premium.view"), isFirst: true) {
                            if core.purchases.hasAccess { path = [.legal] } else { core.isPaywallPresented = true }
                        }
                        row(T("profile.legal"), "") { path = [.legal] }
                        row(T("profile.badges"), T("profile.badges.count", badges.all.filter { badges.isUnlocked($0.id) }.count, badges.all.count)) {
                            path = [.badges]
                        }
                    }
                    .padding(.top, 28)
                    if LookVariant.isTestBuild { lookMenu }
                    Text(T("profile.independent")).font(.post(size: 14, like: .footnote)).foregroundStyle(Palette.soft).lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 24)
                }
                .padding(.horizontal, Post.margin)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .coversStatusBar()
            .background(Palette.surface)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page($0) }
        }
        .onChange(of: language) { _, value in save("language", value) }
        .onChange(of: country) { _, value in save("country", value) }
    }

    private var appLanguages: [Choice] {
        var list = [Choice(id: "", title: T("profile.applanguage.system"))]
        for option in AppLang.options { list.append(Choice(id: option.id, title: option.name)) }
        return list
    }

    private var appLanguageName: String {
        AppLang.options.first { $0.id == appLanguage }?.name ?? T("profile.applanguage.system")
    }

    private func row(_ title: String, _ value: String, isFirst: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) { ValueRow(title: title, value: value) }
            .buttonStyle(.plain)
            .overlay(alignment: .top) { if !isFirst { Rule() } }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookMenu: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            ValueRow(title: T("look.title"), value: (LookVariant(rawValue: lookRaw) ?? .classic).title)
        }
        .overlay(alignment: .top) { Rule() }
        .accessibilityIdentifier("profile.lookVariant")
    }

    private func goBack() {
        if !path.isEmpty { path.removeLast() }
    }

    @ViewBuilder
    private func page(_ page: Page) -> some View {
        switch page {
        case .language:
            SubPage(title: T("profile.language"), onBack: goBack) {
                LanguageRows(options: Letters.languageOptions, selection: $language)
                footer(T("profile.language.footer"))
            }
        case .country:
            SubPage(title: T("profile.country"), onBack: goBack) {
                CountryRows(selection: $country)
                footer(T("q.country.sub"))
            }
        case .appLanguage:
            SubPage(title: T("profile.applanguage"), onBack: goBack) {
                ChoiceRows(options: appLanguages,
                           selection: Binding(get: { appLanguage }, set: { AppLang.choose($0); appLanguage = $0 }))
            }
        case .legal:
            // Abo kündigen, Käufe wiederherstellen, Zustimmung, Hilfe, Rechtliches und Löschen kommen unverändert aus dem Kern.
            CoreSettingsView(layout: CoreSettingsLayout(order: [.subscription, .privacy, .help, .legal]), onDeleteAllData: deleteAll) { EmptyView() }
                .tint(Palette.ink)
                .navigationTitle(T("profile.legal"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(.visible, for: .navigationBar)
        case .badges:
            SubPage(title: T("profile.badges"), onBack: goBack) { BadgeList(store: badges) }
        }
    }

    private func footer(_ text: String) -> some View {
        Text(text).font(.post(.subheadline)).foregroundStyle(Palette.soft).lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 16)
    }

    private func save(_ key: String, _ value: String) {
        var answers = OnboardingStore.load()
        answers[key] = value
        OnboardingStore.save(answers)
    }

    private func deleteAll() {
        guard AllData.delete(in: context) else {
            NotificationCenter.default.post(name: AllData.didFail, object: nil)
            return
        }
        badges.reset()
        Task { await ReminderPlan.removeAll() }
    }
}

/// Einstellung: links der Name, rechts der Wert; bei großer Schrift untereinander.
struct ValueRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 10) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
            layout {
                Text(title).foregroundStyle(Palette.ink)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                if !value.isEmpty { Text(value).foregroundStyle(Palette.soft) }
            }
            .font(.post(size: 17))
            if typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            Chevron()
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct Choice: Identifiable {
    let id: String
    let title: String
}

/// Auswahl aus einer Liste; ein Haken zeigt, was gilt.
struct ChoiceRows: View {
    let options: [Choice]
    @Binding var selection: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(options) { option in
                let isOn = option.id == selection
                Button {
                    Haptics.tick()
                    selection = option.id
                } label: {
                    HStack(spacing: 12) {
                        Text(option.title).font(.post(size: 17, strong: isOn)).foregroundStyle(Palette.ink)
                        Spacer(minLength: 0)
                        if isOn { Image(systemName: "checkmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink) }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .overlay(alignment: .top) { Rule() }
                .accessibilityAddTraits(isOn ? [.isSelected] : [])
            }
            Rule()
        }
    }
}
