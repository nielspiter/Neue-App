import SwiftUI
import SwiftData
import PhotoCore

/// Tab "Karte" (Prüfrunde 26.12., D5): Sprache wählen, sehen, was auf der Karte steht (in der eigenen Sprache),
/// "Vorzeigen" öffnet die Karte im Vollbild, nur in der Zielsprache, hell, ohne Leiste. Funktioniert ohne Internet.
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
                VStack(alignment: .leading, spacing: 22) {
                    // Lauf 4: Titel im Inhalt statt in der Systemleiste, auf derselben Linkskante wie Prüfen.
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("tab.card"))
                            .font(theme.font(.largeTitle, weight: .bold))
                            .foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("card.intro")).font(theme.font(.subheadline)).foregroundStyle(Color.readableSecondary)
                    }
                    PersonPicker(people: people, activeID: $activeID)
                    if profile.isEmpty {
                        EmptyStateView(systemImage: "person.text.rectangle", title: T("card.empty.title"), message: T("card.empty.body"))
                    } else {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("card.language")).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(Color.readableSecondary)
                            CardLanguagePicker(code: $languageCode, dark: false)
                        }
                        preview
                        Button(action: show) { Label(T("card.show"), systemImage: "arrow.up.left.and.arrow.down.right") }
                            .buttonStyle(.primary)
                        if !profile.custom.isEmpty {
                            Text(T("card.custom.hint"))
                                .font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                        }
                    }
                    MedicalDisclaimer(text: T("card.disclaimer"))
                }
                .padding(.horizontal, AppLayout.edge)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.card"))
            .toolbar(.hidden, for: .navigationBar)
        }
        .fullScreenCover(isPresented: $fullScreen) {
            FullCardView(profile: profile, name: person.isMe ? nil : person.name, languageCode: $languageCode) { fullScreen = false }
        }
        .onAppear {
            // Nur für Bildschirmfotos: `-shotCardFull YES` öffnet gleich das Vollbild.
            if UserDefaults.standard.bool(forKey: "shotCardFull") && !profile.isEmpty {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { fullScreen = true }
            }
        }
    }

    /// D20 (Lauf 4): Die Vorschau ist ein echtes Kärtchen, immer weiß (auch dunkel), leicht schräg mit Schatten.
    /// Inhalt in der Sprache der App (damit man weiß, was man zeigt), oben "Allergie-Karte · Deutsch".
    enum PreviewStyle {
        static let background = Color(hex: 0xFFFFFF)
        static let border = Color(hex: 0xECEDF0)
        static let label = Color(hex: 0x5E6370)
        static let ink = Color(hex: 0x15151B)
        static let red = Color(hex: 0xC81E2C)
        static let cornerRadius: CGFloat = 20
        static let padding: CGFloat = 20
        static let rotation: Double = -1.5
    }
    @ScaledMetric(relativeTo: .footnote) private var previewLabelSize: CGFloat = 13
    @ScaledMetric(relativeTo: .title2) private var previewAllergenSize: CGFloat = 24
    @ScaledMetric(relativeTo: .subheadline) private var previewSevereSize: CGFloat = 15

    private var preview: some View {
        let shape = RoundedRectangle(cornerRadius: PreviewStyle.cornerRadius, style: .continuous)
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("card.preview", language.name))
                .font(.system(size: previewLabelSize, weight: .semibold))
                .foregroundStyle(PreviewStyle.label)
            ForEach(profile.allergens) { allergen in
                Text(allergen.title)
                    .font(.system(size: previewAllergenSize, weight: .bold))
                    .foregroundStyle(PreviewStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(profile.customTitles, id: \.self) { entry in
                Text(entry)
                    .font(.system(size: previewAllergenSize, weight: .bold))
                    .foregroundStyle(PreviewStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if profile.severity.tracesMatter {
                Text(T("card.preview.severe"))
                    .font(.system(size: previewSevereSize, weight: .semibold))
                    .foregroundStyle(PreviewStyle.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(PreviewStyle.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PreviewStyle.background, in: shape)
        .overlay(shape.strokeBorder(PreviewStyle.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 6)
        .rotationEffect(.degrees(PreviewStyle.rotation))
        .padding(.vertical, 6)
        .environment(\.colorScheme, .light)
        .accessibilityElement(children: .combine)
    }

    private func show() {
        fullScreen = true
        Achievements.noteCardShown(context: context, badges: badges)
    }
}

/// Sprachen der Karte als Reihe zum Antippen.
struct CardLanguagePicker: View {
    @Environment(\.theme) private var theme
    @Binding var code: String
    /// Auf dem Vollbild (immer hell) mit schwarzer Schrift.
    let dark: Bool

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CardLanguage.all) { lang in
                    let selected = lang.code == (CardLanguage.find(code) ?? .english).code
                    Button {
                        Haptics.tick()
                        code = lang.code
                    } label: {
                        Text(lang.name)
                            .font(theme.font(.subheadline, weight: .semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .foregroundStyle(selected ? Color.white : (dark ? Color.black : Palette.ink))
                            .background(Capsule().fill(selected ? AnyShapeStyle(theme.accent)
                                                                 : AnyShapeStyle(dark ? Color.black.opacity(0.06) : Palette.surface)))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }
}

/// Zeilen der Karte in einer Sprache (getestet): nur die Zielsprache, kein Mischtext.
struct CardContent: Equatable {
    let title: String
    let intro: String
    let allergens: [String]
    let customTitle: String?
    let custom: [String]
    let severe: String?
    let ask: String

    init(profile: AllergyProfile, language: CardLanguage) {
        title = language.title
        intro = language.introduction(for: profile.severity)
        allergens = profile.allergens.map { language.label(for: $0) }
        customTitle = profile.custom.isEmpty ? nil : language.custom
        custom = profile.custom.map { AllergyProfile.displayName($0, language: language.code) }
        severe = profile.severity.tracesMatter ? language.severe : nil
        ask = language.ask
    }
}

/// Vollbild zum Hinüberreichen: weiß, Allergene groß untereinander, ein roter Satz zu Spuren, Sprache unten umschaltbar.
/// Stellt den Bildschirm hell und lässt ihn nicht ausgehen, solange die Karte offen ist.
struct FullCardView: View {
    let profile: AllergyProfile
    let name: String?
    @Binding var languageCode: String
    let onClose: () -> Void

    @State private var savedBrightness: CGFloat?

    private var language: CardLanguage { CardLanguage.find(languageCode) ?? .english }

    var body: some View {
        let content = CardContent(profile: profile, language: language)
        VStack(spacing: 0) {
            HStack {
                Text(content.title)
                    .font(.system(.headline, weight: .semibold))
                    .foregroundStyle(Color.black.opacity(0.55))
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.black.opacity(0.06)))
                }
                .accessibilityLabel(T("common.close"))
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let name { Text(name).font(.system(.title, weight: .bold)) }
                    Text(content.intro).font(.system(.title3, weight: .regular))
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(content.allergens, id: \.self) { line in
                            Text(line).font(.system(size: 34, weight: .bold)).fixedSize(horizontal: false, vertical: true)
                        }
                        if let customTitle = content.customTitle {
                            Text(customTitle).font(.system(.title3, weight: .semibold)).padding(.top, 6)
                            ForEach(content.custom, id: \.self) { entry in
                                Text(entry).font(.system(size: 34, weight: .bold))
                            }
                        }
                    }
                    if let severe = content.severe {
                        Text(severe)
                            .font(.system(.title3, weight: .bold))
                            .foregroundStyle(Palette.red)
                    }
                    Text(content.ask).font(.system(.title3))
                }
                .foregroundStyle(Color(hex: 0x15151B))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            Divider()
            CardLanguagePicker(code: $languageCode, dark: true)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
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
