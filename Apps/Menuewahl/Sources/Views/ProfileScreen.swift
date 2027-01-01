import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: eine Karte auf dem Tisch sagt, wie du isst; darunter ändert man es. Abo, Datenschutz und Hilfe kommen vom Kern.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var schriftgrad
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var profile = DinerProfile(answers: OnboardingStore.load())
    /// Nur Bildschirmfotos (`-startTab profile -shotPage restrictions`): Unterseite gleich offen.
    @State private var shotPage: String?
    @State private var shotShown = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Seitentitel(titel: T("profile.title"), satz: T("profile.sub"))
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                        .padding(.bottom, 18)
                    card
                    rows
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                    Text(T("profile.ask"))
                        .font(.subheadline)
                        .foregroundStyle(Farbe.neben)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(24)
                }
            }
            .weicheUnterkante()
            .seitengrund()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $shotPage) { page in
                switch page {
                case "goal": GoalPage(profile: $profile)
                case "dislikes": DislikesPage(profile: $profile)
                case "language": LanguagePage()
                case "privacy": corePage([.privacy], T("profile.row.privacy"))
                default: RestrictionsPage(profile: $profile)
                }
            }
            .onAppear {
                profile = DinerProfile(answers: OnboardingStore.load())
                guard !shotShown else { return }
                shotShown = true
                shotPage = UserDefaults.standard.string(forKey: "shotPage")
            }
            .onChange(of: profile) { _, new in
                var answers = OnboardingStore.load()
                new.apply(to: &answers)
                OnboardingStore.save(answers)
            }
        }
    }

    private var card: some View {
        VStack(spacing: 10) {
            Text(profile.goal.title)
                .schrift(30, .semibold, .title)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
            if !profile.restrictionText.isEmpty { Text(profile.restrictionText).font(.title3) }
            if !profile.dislikes.isEmpty { Text(T("profile.rather", profile.dislikes.joined(separator: ", "))).font(.title3) }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Farbe.schwarz)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, minHeight: Tischmass.hoehe - 40)
        .tischkarte()
        .padding(.horizontal, schriftgrad.isAccessibilitySize ? 20 : 44)
        .padding(.vertical, 20)
        .background { Tischtuch() }
        .clipped()
        .accessibilityElement(children: .combine)
    }

    private var rows: some View {
        VStack(spacing: 0) {
            NavigationLink { GoalPage(profile: $profile) } label: { Zeile(titel: T("profile.row.goal")) }
            Haarlinie()
            NavigationLink { RestrictionsPage(profile: $profile) } label: { Zeile(titel: T("profile.row.restrictions")) }
            Haarlinie()
            NavigationLink { DislikesPage(profile: $profile) } label: { Zeile(titel: T("profile.section.dislikes")) }
            Haarlinie()
            NavigationLink { LanguagePage() } label: { Zeile(titel: T("language.title"), wert: AppLanguageChoice.stored().title) }
            Haarlinie()
            NavigationLink { corePage([.subscription], T("profile.row.premium")) } label: { Zeile(titel: T("profile.row.premium"), wert: premiumText) }
            Haarlinie()
            NavigationLink { corePage([.privacy], T("profile.row.privacy")) } label: { Zeile(titel: T("profile.row.privacy")) }
            Haarlinie()
            NavigationLink { corePage([.health, .help], T("profile.row.help")) } label: { Zeile(titel: T("profile.row.help")) }
            if LookVariant.isTestBuild {
                Haarlinie()
                lookMenu
            }
        }
        .buttonStyle(.plain)
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung von „Am Tisch“.
    private var lookMenu: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            Zeile(titel: T("look.title"), wert: chosen.title)
        }
        .accessibilityLabel(T("look.title"))
        .accessibilityValue(chosen.title)
        .accessibilityIdentifier("profile.lookVariant")
    }

    private var premiumText: String {
        core.purchases.hasAccess ? T("profile.premium.on") : T("profile.premium.free", core.gate.freeScansLeft)
    }

    /// Einstellungen des Kerns, der gesuchte Block zuerst; alle anderen folgen darunter.
    private func corePage(_ first: [CoreSettingsLayout.Block], _ title: String) -> some View {
        CoreSettingsView(layout: CoreSettingsLayout(order: first), onDeleteAllData: deleteAll) { EmptyView() }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
    }

    private func deleteAll() {
        guard context.remove({ try $0.deleteEach(Visit.self) }) else { return }
        badges.reset()
        Self.resetSettings()
    }

    /// „Alle Daten löschen“: auch Hunger, Kartenlage und die Gestaltung zum Testen.
    static func resetSettings(_ defaults: UserDefaults = .standard) {
        for key in [Hunger.storageKey, "menuewahl.card.turned", LookVariant.storageKey] { defaults.removeObject(forKey: key) }
    }
}

/// Ziel wählen.
private struct GoalPage: View {
    @Binding var profile: DinerProfile

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Seitentitel(titel: T("profile.section.goal")).padding(.bottom, 16)
                ForEach(DinerGoal.allCases) { goal in
                    Haarlinie()
                    Button {
                        Haptics.tick()
                        profile.goal = goal
                    } label: { row(goal) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(profile.goal == goal ? .isSelected : [])
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .seitengrund()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    private func row(_ goal: DinerGoal) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Wahlkreis(an: profile.goal == goal)
            VStack(alignment: .leading, spacing: 2) {
                Text(goal.title).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                Text(goal.subtitle).font(.body).foregroundStyle(Farbe.neben)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

/// Allergien und Ernährung.
private struct RestrictionsPage: View {
    @Binding var profile: DinerProfile
    @State private var other: String

    init(profile: Binding<DinerProfile>) {
        _profile = profile
        _other = State(initialValue: profile.wrappedValue.otherAllergies.joined(separator: ", "))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Seitentitel(titel: T("profile.row.restrictions"), satz: T("profile.restrictions.footer")).padding(.bottom, 16)
                ForEach(Restriction.allCases) { restriction in
                    Haarlinie()
                    Toggle(isOn: binding(for: restriction)) {
                        Text(restriction.title).font(.body).foregroundStyle(Farbe.tinte).fixedSize(horizontal: false, vertical: true)
                    }
                    .tint(Farbe.schalter)
                    .padding(.vertical, 8)
                    .frame(minHeight: 52)
                }
                Haarlinie()
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("profile.other.title")).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                    TextField(T("profile.other.placeholder"), text: $other, axis: .vertical)
                        .lineLimit(1...4)
                        .font(.body)
                        .padding(16)
                        .background(Farbe.flaeche, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .onChange(of: other) { _, new in profile.otherAllergies = DinerProfile.parseAllergies(new) }
                    Text(T("profile.other.footer")).font(.subheadline).foregroundStyle(Farbe.neben)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 16)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .seitengrund()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    private func binding(for restriction: Restriction) -> Binding<Bool> {
        Binding(
            get: { profile.restrictions.contains(restriction) },
            set: { on in
                if on {
                    if !profile.restrictions.contains(restriction) { profile.restrictions.append(restriction) }
                } else {
                    profile.restrictions.removeAll { $0 == restriction }
                }
            }
        )
    }
}

/// Was man nicht mag, mit Komma getrennt.
private struct DislikesPage: View {
    @Binding var profile: DinerProfile
    @State private var text: String

    init(profile: Binding<DinerProfile>) {
        _profile = profile
        _text = State(initialValue: profile.wrappedValue.dislikes.joined(separator: ", "))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Seitentitel(titel: T("profile.section.dislikes"))
                TextField(T("profile.dislikes.placeholder"), text: $text, axis: .vertical)
                    .lineLimit(1...4)
                    .font(.body)
                    .padding(16)
                    .background(Farbe.flaeche, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .onChange(of: text) { _, new in profile.dislikes = DinerProfile.parseDislikes(new) }
                Text(T("profile.dislikes.footer")).font(.subheadline).foregroundStyle(Farbe.neben)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .seitengrund()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

/// Sprache der App: wie das iPhone oder eine der acht. Wirkt sofort.
private struct LanguagePage: View {
    @State private var choice = AppLanguageChoice.stored()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Seitentitel(titel: T("language.title"), satz: T("language.footer")).padding(.bottom, 16)
                ForEach(AppLanguageChoice.allCases) { language in
                    Haarlinie()
                    Button {
                        Haptics.tick()
                        choice = language
                        RootView.tabNachSprachwechsel = "profile"
                        AppLanguageChoice.save(language)
                    } label: {
                        HStack(spacing: 14) {
                            Wahlkreis(an: choice == language)
                            Text(language.title).font(.body).foregroundStyle(Farbe.tinte)
                            Spacer(minLength: 0)
                        }
                        .frame(minHeight: 52)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(choice == language ? .isSelected : [])
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .seitengrund()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}
