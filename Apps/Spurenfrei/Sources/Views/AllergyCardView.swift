import SwiftUI
import SwiftData
import PhotoCore

/// Tab "Karte": Allergie-Karte zum Zeigen im Restaurant, in der Landessprache, funktioniert ohne Internet.
struct AllergyCardScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var person: Person { Household.active(people, id: activeID) }
    private var profile: AllergyProfile { person.profile }
    @AppStorage(Keys.cardLanguage) private var languageCode = CardLanguage.deviceDefault.code
    @State private var fullScreen = false

    private var language: CardLanguage { CardLanguage.find(languageCode) ?? .english }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(T("card.intro")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    PersonPicker(people: people, activeID: $activeID)
                    languagePicker
                    if profile.isEmpty {
                        EmptyStateView(systemImage: "person.text.rectangle", title: T("card.empty.title"), message: T("card.empty.body"))
                    } else {
                        AllergyCard(profile: profile, name: person.isMe ? nil : person.name, language: language, large: false)
                            .onTapGesture { show() }
                        Button(action: show) { Label(T("card.show"), systemImage: "arrow.up.left.and.arrow.down.right") }
                            .buttonStyle(.primary)
                        if !profile.custom.isEmpty {
                            Label(T("card.custom.hint"), systemImage: "info.circle")
                                .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        }
                    }
                    MedicalDisclaimer(text: T("card.disclaimer"))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110) // Platz für die schwebende Menüleiste
            }
            .screenBackground()
            .navigationTitle(T("tab.card"))
        }
        .fullScreenCover(isPresented: $fullScreen) {
            FullCardView(profile: profile, name: person.isMe ? nil : person.name, language: language) { fullScreen = false }
        }
    }

    private var languagePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CardLanguage.all) { lang in
                    let selected = lang.code == language.code
                    Button {
                        Haptics.tick()
                        languageCode = lang.code
                    } label: {
                        Text(lang.name)
                            .font(theme.font(.subheadline, weight: .semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .foregroundStyle(selected ? theme.onAccent : .primary)
                            .background(Capsule().fill(selected ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(theme.accent.opacity(0.1))))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    private func show() {
        fullScreen = true
        Achievements.noteCardShown(context: context, badges: badges)
    }
}

/// Die Karte selbst: immer hell mit dunkler Schrift, damit das Personal sie gut lesen kann.
struct AllergyCard: View {
    @Environment(\.theme) private var theme
    let profile: AllergyProfile
    /// Name, wenn die Karte nicht für einen selbst ist (z. B. für das Kind).
    let name: String?
    let language: CardLanguage
    let large: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: large ? 18 : 12) {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.shield.fill").font(large ? .largeTitle : .title2)
                Text(language.title).font(.system(large ? .title : .title3, weight: .bold))
            }
            .foregroundStyle(theme.accent)
            if let name { Text(name).font(.system(large ? .largeTitle : .title2, weight: .heavy)) }
            Text(language.intro).font(.system(large ? .title3 : .body, weight: .semibold))
            VStack(alignment: .leading, spacing: large ? 12 : 8) {
                ForEach(profile.allergens) { allergen in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        AllergenLetter(allergen: allergen, tint: Color(red: 0.80, green: 0.16, blue: 0.20))
                        Text(language.label(for: allergen)).font(.system(large ? .title2 : .body, weight: .bold))
                    }
                }
                if !profile.custom.isEmpty {
                    Text(language.custom).font(.system(large ? .body : .subheadline, weight: .semibold)).padding(.top, 4)
                    ForEach(profile.custom, id: \.self) { entry in
                        Text("• " + entry).font(.system(large ? .title2 : .body, weight: .bold))
                    }
                }
            }
            if profile.severity.tracesMatter {
                Text(language.severe)
                    .font(.system(large ? .title3 : .subheadline, weight: .bold))
                    .foregroundStyle(Color(red: 0.70, green: 0.10, blue: 0.14))
            }
            Text(language.ask).font(.system(large ? .title3 : .subheadline))
            if language.code != "en" {
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text(CardLanguage.english.intro).font(.system(.footnote, weight: .semibold))
                    Text(profile.allergens.map { CardLanguage.english.label(for: $0) }.joined(separator: " · "))
                        .font(.system(.footnote))
                    if profile.severity.tracesMatter { Text(CardLanguage.english.severe).font(.system(.footnote)) }
                }
                .foregroundStyle(Color.black.opacity(0.6))
            }
        }
        .foregroundStyle(Color.black.opacity(0.88))
        .padding(large ? 28 : 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: theme.cornerRadius + 4, style: .continuous)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: theme.cornerRadius + 4, style: .continuous)
                .strokeBorder(theme.accent.opacity(0.35), lineWidth: 2)
        )
        .environment(\.colorScheme, .light)
        .accessibilityElement(children: .combine)
    }
}

/// Vollbild zum Hinüberreichen. Stellt den Bildschirm hell und lässt ihn nicht ausgehen, solange die Karte offen ist.
struct FullCardView: View {
    let profile: AllergyProfile
    let name: String?
    let language: CardLanguage
    let onClose: () -> Void

    @State private var savedBrightness: CGFloat?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color(white: 0.95).ignoresSafeArea()
            ScrollView {
                AllergyCard(profile: profile, name: name, language: language, large: true)
                    .padding(20)
                    .padding(.top, 44)
            }
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .padding(12)
                    .background(Circle().fill(Color.black.opacity(0.08)))
            }
            .padding(16)
            .accessibilityLabel(T("common.close"))
        }
        .onAppear {
            Haptics.tap()
            UIApplication.shared.isIdleTimerDisabled = true
            if !ProcessInfo.processInfo.arguments.contains("-shotStage") {
                savedBrightness = currentScreen?.brightness
                currentScreen?.brightness = 1
            }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            if let savedBrightness { currentScreen?.brightness = savedBrightness }
        }
    }

    private var currentScreen: UIScreen? {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen
    }
}
