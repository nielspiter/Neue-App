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
                        // Übernommen aus Entwurf A (Wahl 27.12.): Untertitel „Zum Vorzeigen · n Sprachen“.
                        Text(AllergyCardScreen.subtitle)
                            .font(theme.font(.subheadline, weight: .medium))
                            .foregroundStyle(Palette.secondaryInk)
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
                        // Lauf 6 (D34): nur bei eigenen Einträgen, die auf der Karte unübersetzt bleiben, eine Zeile.
                        // Der Hinweis zur Haftung steht jetzt auf der Vollbild-Karte.
                        if AllergyCardScreen.showsCustomHint(profile: profile, languageCode: language.code,
                                                             appLanguage: AllergenAnalysis.appLanguage) {
                            Text(T("card.custom.hint"))
                                .font(theme.font(.footnote)).foregroundStyle(Color.readableSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                    }
                }
                .padding(.horizontal, AppLayout.edge)
                .padding(.top, 16)
                // D28 (Lauf 4): Luft über der Menüleiste (vorher 24).
                .padding(.bottom, AllergyCardScreen.bottomPadding)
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
        /// Lauf 7 (D50): Im dunklen Modus blendet Reinweiß; die Karte bleibt hell, aber #EDEDED.
        static let backgroundDark = Color(hex: 0xEDEDED)
        static let border = Color(hex: 0xECEDF0)
        static let label = Color(hex: 0x5E6370)
        /// Lauf 5 (Beleg): Tinte #111418 und Treffer-Rot #C4161C wie im Prüfbericht.
        static let ink = Color(hex: 0x111418)
        static let red = Color(hex: 0xC4161C)
        /// Lauf 7 (D50): Nummern 01–04 lesbar: 13 pt, #5E6370 (6,0:1 auf Weiß; vorher 10–12 pt #8E97A2, 2,9:1).
        static let number = Color(hex: 0x5E6370)
        static let numberSize: CGFloat = 13
        /// Lauf 7 (D50): Warnfeld zu Spuren mit Symbol, zartrosa Fläche, Schrift Rot.
        static let warningFill = Color(hex: 0xFDECEC)
        static let warningSymbol = "exclamationmark.triangle.fill"
        static let cornerRadius: CGFloat = 20
        static let padding: CGFloat = 20
        /// Lauf 7 (D50): keine Neigung mehr (machte die Punktlinien schräg); die Karte wirkt nur über den Schatten
        /// angehoben (vorher −1,5°).
        static let rotation: Double = 0
        static let shadowRadius: CGFloat = 16
        static let shadowY: CGFloat = 8

        static func paper(dark: Bool) -> Color { dark ? backgroundDark : background }
    }

    /// Lauf 7 (D50): derselbe Begriff wie auf der Vollbild-Karte, in der Sprache der App ("Nüsse", nicht einmal
    /// "Schalenfrüchte (Nüsse)" und einmal "Nüsse (Mandeln …)"). Ohne Kartentexte für die App-Sprache der Name der App.
    static func previewTerm(_ allergen: Allergen, appLanguage: String) -> String {
        guard let language = CardLanguage.find(appLanguage) else { return allergen.shortTitle }
        return CardLanguage.split(language.label(for: allergen)).head
    }

    /// Untertitel unter "Karte": "Zum Vorzeigen · 12 Sprachen".
    static var subtitle: String { T("card.sub", CardLanguage.all.count) }

    /// D28 (Lauf 4): Abstand unter dem letzten Inhalt. Lauf 6 (D34): 24 pt über der Leiste.
    static let bottomPadding: CGFloat = 24

    /// Lauf 6 (D34): Hinweis nur, wenn ein eigener Eintrag auf der Karte so bleibt, wie er eingetippt wurde (keine
    /// fertige Gruppe wie Laktose) und die Karte in einer anderen Sprache als die App steht.
    static func showsCustomHint(profile: AllergyProfile, languageCode: String, appLanguage: String) -> Bool {
        guard String(languageCode.prefix(2)).lowercased() != String(appLanguage.prefix(2)).lowercased() else { return false }
        return profile.custom.contains { IntoleranceGroup.group(for: $0) == nil }
    }

    /// Nummer einer Zeile der Karte in Monoschrift ("01", "02" …, Entwurf B).
    static func number(_ index: Int) -> String {
        index < 9 ? "0\(index + 1)" : "\(index + 1)"
    }

    @ScaledMetric(relativeTo: .footnote) private var previewLabelSize: CGFloat = 13
    @ScaledMetric(relativeTo: .title2) private var previewAllergenSize: CGFloat = 24
    @ScaledMetric(relativeTo: .subheadline) private var previewSevereSize: CGFloat = 15
    @ScaledMetric(relativeTo: .footnote) private var previewNumberSize: CGFloat = PreviewStyle.numberSize
    @Environment(\.colorScheme) private var colorScheme

    private var preview: some View {
        let shape = RoundedRectangle(cornerRadius: PreviewStyle.cornerRadius, style: .continuous)
        let appLanguage = AllergenAnalysis.appLanguage
        let terms: [String] = profile.allergens.map { AllergyCardScreen.previewTerm($0, appLanguage: appLanguage) }
        let lines: [String] = terms + profile.customTitles
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("card.preview", language.name))
                .font(.system(size: previewLabelSize, weight: .semibold, design: .monospaced))
                .foregroundStyle(PreviewStyle.label)
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(verbatim: AllergyCardScreen.number(index))
                        .font(.system(size: previewNumberSize, design: .monospaced))
                        .foregroundStyle(PreviewStyle.number)
                    Text(line)
                        .font(.system(size: previewAllergenSize, weight: .heavy))
                        .foregroundStyle(PreviewStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if index < lines.count - 1 { DottedRule() }
            }
            if profile.severity.tracesMatter {
                // Lauf 7 (D50): Warnfeld mit Symbol statt angehängtem roten Satz ("Dazu: …").
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: PreviewStyle.warningSymbol)
                        .accessibilityHidden(true)
                    Text(T("card.preview.severe"))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.system(size: previewSevereSize, weight: .semibold))
                .foregroundStyle(PreviewStyle.red)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PreviewStyle.warningFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .padding(.top, 4)
            }
        }
        .padding(PreviewStyle.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Farbe vor `.environment(\.colorScheme, .light)` gewählt: Die Karte bleibt hell, dunkel aber #EDEDED.
        .background(PreviewStyle.paper(dark: colorScheme == .dark), in: shape)
        .overlay(shape.strokeBorder(PreviewStyle.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.4 : 0.10), radius: PreviewStyle.shadowRadius,
                x: 0, y: PreviewStyle.shadowY)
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
                            // Lauf 5 (Beleg): Kapseln wie im Entwurf, gewählt in der Aktionsfarbe, sonst Papier auf Grau.
                            .foregroundStyle(selected ? theme.onAccent : (dark ? Color.black : Palette.ink))
                            .background(Capsule().fill(selected ? AnyShapeStyle(theme.accent)
                                                                 : AnyShapeStyle(dark ? Color.black.opacity(0.06) : Palette.paper)))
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
            // Lauf 7 (D51): Warnung zu Spuren als rotes Band oben, sofort sichtbar (vorher rot unter der Liste).
            if let severe = content.severe {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: AllergyCardScreen.PreviewStyle.warningSymbol)
                        .accessibilityHidden(true)
                    Text(severe)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.system(.headline, weight: .bold))
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(FullCardView.bandColor)
                .padding(.top, 8)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let name { Text(name).font(.system(.title, weight: .bold)) }
                    Text(content.intro).font(.system(.title3, weight: .regular))
                    // Lauf 5 (Entwurf B): Nummern 01–04 in Monoschrift, Allergene groß und heavy, Punktlinien dazwischen.
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(content.allergens.enumerated()), id: \.offset) { index, line in
                            cardLine(number: index, text: line)
                            DottedRule()
                        }
                        if let customTitle = content.customTitle {
                            Text(customTitle).font(.system(.title3, weight: .semibold)).padding(.top, 6)
                            ForEach(Array(content.custom.enumerated()), id: \.offset) { index, entry in
                                cardLine(number: content.allergens.count + index, text: entry)
                                DottedRule()
                            }
                        }
                    }
                    Text(content.ask).font(.system(.title3))
                    // Lauf 6 (D34): Haftungshinweis auf der Vollbild-Karte statt unter der Vorschau.
                    // Lauf 7 (D34-Rest): in der Kartensprache.
                    MedicalDisclaimer(text: language.disclaimer)
                        .padding(.top, 8)
                }
                .foregroundStyle(Color(hex: 0x15151B))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 16)
                // Lauf 7 (D51): letzter Text endet mit Abstand über der Sprachleiste.
                .padding(.bottom, FullCardView.bottomSpace)
            }
            Divider()
            // Lauf 7 (D51): Sprachleiste mit Sicherheitsabstand (oben 12, unten 16 über dem Home-Balken).
            CardLanguagePicker(code: $languageCode, dark: true)
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, FullCardView.pickerBottom)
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

    /// Lauf 7 (D51): Rotes Band oben (#C4161C, Weiß darauf 5,9:1).
    static let bandColor = Color(hex: 0xC4161C)
    /// Lauf 7 (D51): Oberbegriff 36 pt heavy, Beispiele darunter 20 pt.
    static let headSize: CGFloat = 36
    static let examplesSize: CGFloat = 20
    static let bottomSpace: CGFloat = 32
    static let pickerBottom: CGFloat = 16

    @ScaledMetric(relativeTo: .largeTitle) private var scaledHead: CGFloat = FullCardView.headSize
    @ScaledMetric(relativeTo: .title3) private var scaledExamples: CGFloat = FullCardView.examplesSize

    private func cardLine(number: Int, text: String) -> some View {
        let parts = CardLanguage.split(text)
        return HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text(verbatim: AllergyCardScreen.number(number))
                .font(.system(size: AllergyCardScreen.PreviewStyle.numberSize, design: .monospaced))
                .foregroundStyle(AllergyCardScreen.PreviewStyle.number)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(parts.head).font(.system(size: scaledHead, weight: .heavy)).fixedSize(horizontal: false, vertical: true)
                if let examples = parts.examples {
                    Text(examples)
                        .font(.system(size: scaledExamples))
                        .foregroundStyle(Color(hex: 0x3A3F47))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var currentScreen: UIScreen? {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen
    }
}
