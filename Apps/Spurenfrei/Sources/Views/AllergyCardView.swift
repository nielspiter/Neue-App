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
                VStack(alignment: .leading, spacing: AllergyCardScreen.sectionSpacing) {
                    // Lauf 4: Titel im Inhalt statt in der Systemleiste, auf derselben Linkskante wie Prüfen.
                    VStack(alignment: .leading, spacing: AllergyCardScreen.titleSpacing) {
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
                        // Lauf 26 (AG10): ohne Überschrift „Sprache der Karte“ (die Reihe „Alle 10 · Deutsch · English“
                        // erklärt sich selbst, die Karte nennt ihre Sprache im Kopf) – 28 pt mehr Platz für die Karte.
                        // VoiceOver liest die Überschrift weiter.
                        // Lauf 11 (H14): die Sprachreihe läuft bis an den Bildschirmrand und blendet dort sichtbar
                        // aus (vorher endete „Español“ hart an der Seitenkante).
                        CardLanguagePicker(code: $languageCode, dark: false, inset: AppLayout.edge)
                            .padding(.horizontal, -AppLayout.edge)
                            .accessibilityElement(children: .contain)
                            .accessibilityLabel(T("card.language"))
                        // Lauf 19 (T9): „Vorzeigen“ und „Teilen“ über der Karte. In der festen Leiste unten (Lauf 17)
                        // waren sie hell und dunkel noch von der Menüleiste angeschnitten.
                        actionRow
                        preview
                        // Lauf 17 (R8): „Vorzeigen“ und „Teilen“ stehen jetzt in einer festen Leiste über der
                        // Menüleiste (`actionBar`), nicht mehr im Inhalt – dort lagen sie halb unter der Menüleiste.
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
                .padding(.top, AllergyCardScreen.topPadding)
                // D28 (Lauf 4): Luft über der Menüleiste (vorher 24).
                .padding(.bottom, AllergyCardScreen.bottomPadding)
            }
            // Lauf 17 (R8): Knöpfe fest über der Menüleiste (TabShell hält den Platz der Leiste frei).
            // Lauf 19 (T9): keine feste Leiste unten mehr; die Knöpfe stehen über der Karte (`actionRow`).
            // Lauf 24 (AB16): weicher Übergang über der Menüleiste wie über „Fertig“ im Bericht – eine Zeile, die die
            // Leiste erreicht („Außerdem:“ bei y 803–815, Leiste ab y 810), läuft aus statt hart angeschnitten zu sein.
            // Lauf 27 (AH15): Verlauf entfernt (wie über „Fertig“, AH1) – die Karte endet jetzt ganz über der Menüleiste
            // (`sectionSpacing`, `previewVertical`, `titleSpacing`), die Leiste hat ihre eigene Linie.
            .linenBackground()
            .navigationTitle(T("tab.card"))
            .toolbar(.hidden, for: .navigationBar)
        }
        .fullScreenCover(isPresented: $fullScreen) {
            // Lauf 23 (Z16): Name wie auf der Vorschau (`cardName`), Gesicht der Person oben links.
            FullCardView(profile: profile, name: FullCardView.shownName(for: person),
                         languageCode: $languageCode) { fullScreen = false }
        }
        .onAppear {
            // Nur für Bildschirmfotos: `-shotCardFull YES` öffnet gleich das Vollbild.
            if UserDefaults.standard.bool(forKey: "shotCardFull") && !profile.isEmpty {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { fullScreen = true }
            }
        }
    }

    /// Lauf 17 (R8): „Vorzeigen“ und „Teilen“ als feste Leiste über der Menüleiste, mit Leinen-Grund und weichem
    /// Übergang nach oben (wie der Fertig-Knopf im Bericht). Lauf 11 (H14): nebeneinander. Geteilt wird der Kartentext
    /// in der gewählten Sprache (nur auf Wunsch).
    /// Lauf 19 (T9): dieselben Knöpfe als Zeile im Inhalt über der Karte (nie unter der Menüleiste).
    private var actionRow: some View {
        HStack(spacing: 10) {
            Button(action: show) { Label(T("card.show"), systemImage: "arrow.up.left.and.arrow.down.right") }
                .mainButtonStyle()
            ShareLink(item: AllergyCardScreen.shareText(profile: profile, language: language,
                                                         name: person.isMe ? nil : person.name)) {
                // Lauf 22 (Y16): so hoch wie „Vorzeigen“ (56 statt 52 pt, gemessen ≈ 4 pt Versatz) und dieselbe
                // Ecke wie der Haupt-Knopf statt einer Kapsel; streckt sich mit, wenn „Vorzeigen“ bei großer Schrift
                // höher wird.
                let shape = RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
                Label(T("card.share"), systemImage: "square.and.arrow.up")
                    .font(theme.font(.body, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .padding(.horizontal, 18)
                    .frame(minHeight: AllergyCardScreen.shareHeight, maxHeight: .infinity)
                    .background(shape.fill(Palette.paper))
                    .overlay(shape.strokeBorder(Palette.dots, lineWidth: 1))
                    .contentShape(shape)
            }
            .buttonStyle(.plain)
            .fixedSize(horizontal: true, vertical: false)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Lauf 17 (R8): Knöpfe in fester Leiste (getestet), Abstand oben/unten und Verlauf darüber.
    /// Lauf 19 (T9): keine feste Leiste mehr – die Knöpfe stehen über der Karte im Inhalt.
    static let actionsPinned = false
    static let actionsAbovePreview = true
    static let actionBarVertical: CGFloat = 10
    static let actionBarFade: CGFloat = 20

    /// D20 (Lauf 4): Die Vorschau ist ein echtes Kärtchen, immer weiß (auch dunkel), leicht schräg mit Schatten.
    /// Inhalt in der Sprache der App (damit man weiß, was man zeigt), oben "Allergie-Karte · Deutsch".
    enum PreviewStyle {
        /// Lauf 9 (Küchenbeleg): Papier #FFFCF6 mit Zackenrand oben und unten wie der Prüfbericht.
        static let background = Color(hex: 0xFFFCF6)
        /// Lauf 9 (Mangel F6): auch dunkel helles Papier mit 1-pt-Rand, ohne Leuchtschatten (vorher #EDEDED).
        /// Lauf 23 (Z16): im Dunkelmodus gedämpftes Creme #ECE4D6 statt #FFFCF6 – blendet auf Schwarz nicht mehr.
        /// Tinte darauf 12,1:1, Grau #5E584F 5,6:1, Rot #8E1823 7,2:1 (getestet ≥ 4,5:1).
        static let backgroundDarkHex: UInt32 = 0xECE4D6
        static let backgroundDark = Color(hex: backgroundDarkHex)
        static let border = Color(hex: 0xE3D8C8)
        /// Lauf 21 (W15): Rand im Dunkeln – warmes Mittelgrau zwischen Papier #FFFCF6 und dunklem Grund, 1,5 pt.
        static let borderDark = Color(hex: 0x9C8F7E)
        static let borderDarkWidth: CGFloat = 1.5
        static func edgeColor(dark: Bool) -> Color { dark ? borderDark : border }
        static let label = Color(hex: 0x5E584F)
        /// Lauf 9: Tinte #2B2420 und Treffer-Rot #B3141F (Schrift #8E1823) wie im Prüfbericht.
        static let ink = Color(hex: 0x2B2420)
        static let red = Color(hex: 0x8E1823)
        static let dot = Color(hex: 0xB3141F)
        /// Lauf 7 (D50): Nummern 01–04 lesbar: 13 pt (Lauf 9: #5E584F, 6,9:1 auf dem Papier).
        static let number = Color(hex: 0x5E584F)
        static let numberSize: CGFloat = 13
        /// Lauf 7 (D50): Warnfeld zu Spuren mit Symbol, zartrosa Fläche, Schrift Rot; Lauf 9 (F6): flach, ohne Schatten.
        static let warningFill = Color(hex: 0xFCE8E8)
        static let warningSymbol = "exclamationmark.triangle.fill"
        static let cornerRadius: CGFloat = 20
        static let padding: CGFloat = 20
        /// Lauf 7 (D50): keine Neigung mehr (machte die Punktlinien schräg); die Karte wirkt nur über den Schatten
        /// angehoben (vorher −1,5°).
        static let rotation: Double = 0
        static let shadowRadius: CGFloat = 16
        static let shadowY: CGFloat = 8

        static func paper(dark: Bool) -> Color { dark ? backgroundDark : background }

        /// Lauf 25 (AE11): Entscheidung – die Karte bleibt im Dunkelmodus hell (zum Vorzeigen besser lesbar als dunkel
        /// gedämpft); nur der Rand wird dunkler. Kein sichtbarer Zusatztext, der Hinweis nur für VoiceOver.
        static let staysLightInDark = true
        static func accessibilityHint(dark: Bool) -> String {
            dark && staysLightInDark ? T("card.preview.light.hint") : ""
        }
    }

    /// Lauf 7 (D50): derselbe Begriff wie auf der Vollbild-Karte, in der Sprache der App ("Nüsse", nicht einmal
    /// "Schalenfrüchte (Nüsse)" und einmal "Nüsse (Mandeln …)"). Ohne Kartentexte für die App-Sprache der Name der App.
    static func previewTerm(_ allergen: Allergen, appLanguage: String) -> String {
        guard let language = CardLanguage.find(appLanguage) else { return allergen.shortTitle }
        return CardLanguage.split(language.label(for: allergen)).head
    }

    /// Lauf 16 (Q16): Zeile der Vorschau – Oberbegriff und, wie im Vollbild, die Aufschlüsselung darunter.
    struct PreviewLine: Equatable {
        let head: String
        let examples: String?
    }

    /// Lauf 16 (Q16): dieselbe Aufteilung wie `FullCardView.cardLine` (`CardLanguage.split`) in der Sprache der App;
    /// ohne Kartentexte für die App-Sprache der kurze Name ohne Aufschlüsselung.
    static func previewLine(_ allergen: Allergen, appLanguage: String) -> PreviewLine {
        guard let language = CardLanguage.find(appLanguage) else {
            return PreviewLine(head: allergen.shortTitle, examples: nil)
        }
        let parts = CardLanguage.split(language.label(for: allergen))
        return PreviewLine(head: parts.head, examples: parts.examples)
    }

    /// Lauf 19 (T10): Überschrift der eigenen Einträge in der Vorschau, wie im Vollbild (`CardContent.customTitle`),
    /// in der Sprache der App; ohne Kartentexte dafür Englisch.
    static func previewCustomTitle(appLanguage: String) -> String {
        (CardLanguage.find(appLanguage) ?? .english).custom
    }

    /// Lauf 19 (T10): Vorschau und Vollbild bauen gleich auf – Hauptallergene, dann „Außerdem:“ mit eigenen Einträgen.
    static let previewGroupsCustom = true

    /// Lauf 23 (Z17): Teile der Vorschau von oben – das Warnfeld steht direkt unter dem Namen, wie das rote Band im
    /// Vollbild (getestet).
    enum PreviewPart: String { case name, warning, allergens, custom, emergency }
    static let previewOrder: [PreviewPart] = [.name, .warning, .allergens, .custom, .emergency]

    /// Übernahme (3): Höhe des Teilen-Knopfs.
    /// Lauf 22 (Y16): 56 – so hoch wie der Haupt-Knopf „Vorzeigen“ (`showHeight`), vorher 52 (stand ≈ 4 pt niedriger).
    static let shareHeight: CGFloat = showHeight
    /// Lauf 22 (Y16): Mindesthöhe des Haupt-Knopfs im Kern (Grundstil, `PrimaryButtonStyle`).
    static let showHeight: CGFloat = 56
    /// Lauf 11 (H14): „Teilen“ steht neben „Vorzeigen“ (vorher darunter, halb von der Menüleiste verdeckt).
    static let shareBesideShow = true
    /// Lauf 11 (H15): keine Ordnungszahlen 01–04 mehr, weder in der Vorschau noch auf der Vollbild-Karte.
    static let showsNumbers = false

    /// Text der Karte zum Teilen, nur in der Kartensprache (wie das Vollbild).
    static func shareText(profile: AllergyProfile, language: CardLanguage, name: String?) -> String {
        let content = CardContent(profile: profile, language: language)
        var lines: [String] = [content.title]
        if let name { lines.append(name) }
        lines.append(content.intro)
        lines += content.allergens.map { "• " + $0 }
        if let customTitle = content.customTitle {
            lines.append(customTitle)
            lines += content.custom.map { "• " + $0 }
        }
        if let severe = content.severe { lines.append(severe) }
        lines.append(content.ask)
        // Lauf 10 (Notfall): Notruf-Zeile auch im geteilten Text.
        lines.append(content.emergency)
        return lines.joined(separator: "\n")
    }

    /// Untertitel unter "Karte": "Zum Vorzeigen · 12 Sprachen".
    static var subtitle: String { T("card.sub", CardLanguage.all.count) }

    /// Lauf 20 (U5): Name auf der Karte. Für „Ich“ gibt es keinen gespeicherten Vornamen; „Ich“ ist für das Personal
    /// sinnlos, darum neutral „Meine Allergien“. Andere Personen mit ihrem Namen.
    static func cardName(_ person: Person) -> String {
        let name = person.name.trimmingCharacters(in: .whitespaces)
        return person.isMe || name.isEmpty ? T("card.name.me") : name
    }

    /// Lauf 26 (AG10, Sicherheit): verdichtet, damit „Außerdem: Kiwi“ im ersten Bild ganz über dem Verlauf steht.
    /// Gemessen (Bild 5-karte, Lauf 25, 1 pt ≈ 1 px): „Außerdem:“ y ≈ 803–821, „Kiwi“ ≈ 829–858, Menüleiste ab y 810,
    /// Verlauf ab 786 → ≈ 72 pt fehlen (dazu ≈ 20 pt für den längeren Warntext aus AG11). Gewonnen: Abstände 22 → 14
    /// (4 Lücken, 32), Überschrift „Sprache der Karte“ weg (28), oben 16 → 8 (8), Karte innen 8 → 6 (≈ 9 Lücken, 18),
    /// Polster unter Kopf und Warnfeld 4 → 0 (8), Karteninnenrand oben/unten 20 → 16 (8), Rand außen 6 → 2 (8) ≈ 110 pt.
    /// Lauf 27 (AH15): gemessen (Bild 5-karte, Lauf 26): Notruf-Zeile endet y ≈ 797, Karte mit Innenrand und Zackenrand
    /// bei y ≈ 819, Menüleiste ab y 810 – der Zackenrand fehlte. Abstände 14 → 8 (4 Lücken, 24), Karteninnenrand
    /// 16 → 12 (2×, 8), Titelblock 4 → 2 (2) = 34 pt: Karte endet bei y ≈ 785, ≥ 24 pt über der Menüleiste.
    static let sectionSpacing: CGFloat = 8
    static let topPadding: CGFloat = 8
    static let previewSpacing: CGFloat = 6
    static let previewVertical: CGFloat = 12
    /// Lauf 27 (AH15): gemessene Werte (Punkte) und verlangter Abstand der Karte zur Menüleiste (getestet).
    static let measuredCardEnd: CGFloat = 819
    static let tabBarTop: CGFloat = 810
    static let cardGapToTabBar: CGFloat = 24
    static let savedLauf27: CGFloat = (14 - sectionSpacing) * 4 + (16 - previewVertical) * 2 + (4 - titleSpacing)
    static let previewOuter: CGFloat = 2
    /// Lauf 26 (AG10/AG11): der Warntext aus dem Vollbild ist rund doppelt so lang (4 statt 2 Zeilen, ≈ 38 pt).
    /// Ausgleich: Gesicht 44 → 36 (8), Innenrand des Warnfelds 10 → 8 (4), Titelblock 8 → 4 (4), Allergen-Namen der
    /// Vorschau 24 → 22 pt (4 Zeilen, ≈ 10).
    static let previewFaceSize: CGFloat = 36
    static let warningPadding: CGFloat = 8
    static let titleSpacing: CGFloat = 2
    static let previewAllergenPoints: CGFloat = 22
    /// Lauf 26 (AG10/AG11): gemessener Fehlbetrag bis „Kiwi“ ganz über dem Verlauf steht, und Mehrhöhe des längeren
    /// Warntexts (Punkte, getestet: die Verdichtung gleicht beides aus).
    static let measuredMissing: CGFloat = 72
    static let longerWarning: CGFloat = 38
    /// Lauf 26: gesamte Verdichtung gegenüber Lauf 25 (ohne die kleineren Allergen-Namen).
    static var savedHeight: CGFloat {
        (layoutBefore - layoutNow) + (44 - previewFaceSize) + (10 - warningPadding) * 2 + (8 - titleSpacing)
    }
    /// Lauf 26 (AG10): Summe dieser Abstände vorher (Lauf 25) und jetzt (getestet: mindestens 72 + 20 pt weniger).
    static let layoutBefore: CGFloat = 22 * 4 + 28 + 16 + 8 * 9 + 4 * 2 + 20 * 2 + 6 * 2
    static var layoutNow: CGFloat {
        sectionSpacing * 4 + topPadding + previewSpacing * 9 + previewVertical * 2 + previewOuter * 2
    }

    /// Lauf 26 (AG11): Warntext der Vorschau aus derselben Quelle wie das Vollbild (`CardLanguage.severe`), in der
    /// Sprache der App; ohne Kartentexte dafür Englisch. Vorher eigener Kurztext („Bitte saubere Geräte verwenden.“).
    static func previewSevere(appLanguage: String) -> String {
        (CardLanguage.find(appLanguage) ?? .english).severe
    }

    /// D28 (Lauf 4): Abstand unter dem letzten Inhalt. Lauf 6 (D34): 24 pt über der Leiste.
    /// Lauf 24 (AB16): 48 – am Ende liegt zwischen letzter Zeile und Verlauf (`edgeFade`) noch 24 pt frei, nichts
    /// steht am Ende halb im Verlauf oder unter der Leiste.
    static let bottomPadding: CGFloat = 48
    /// Lauf 24 (AB16): Höhe des Verlaufs über der Menüleiste (wie `CheckResultView.fadeHeight`).
    /// Lauf 27 (AH15): 0 – kein Verlauf mehr (wie über „Fertig“, `CheckResultView.barFade`).
    static let edgeFade: CGFloat = 0
    /// Lauf 24 (AB16): freier Abstand am Ende über dem Verlauf (getestet ≥ eine Zeile Fußnote).
    static var endGapAboveFade: CGFloat { bottomPadding - edgeFade }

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
    @ScaledMetric(relativeTo: .title2) private var previewAllergenSize: CGFloat = AllergyCardScreen.previewAllergenPoints
    @ScaledMetric(relativeTo: .subheadline) private var previewSevereSize: CGFloat = 15
    /// Lauf 16 (Q16): Aufschlüsselung unter dem Oberbegriff in der Vorschau.
    @ScaledMetric(relativeTo: .subheadline) private var previewExamplesSize: CGFloat = 15
    @Environment(\.colorScheme) private var colorScheme

    private var preview: some View {
        let shape = ReceiptShape()
        let appLanguage = AllergenAnalysis.appLanguage
        // Lauf 16 (Q16): je Allergen Oberbegriff und Aufschlüsselung wie im Vollbild („Nüsse“ und darunter „Mandeln,
        // Haselnüsse, …“); eigene Einträge ohne Aufschlüsselung.
        // Lauf 19 (T10): eigene Einträge (Kiwi) wie im Vollbild unter „Außerdem:“, nicht gleichrangig in der Liste.
        let lines: [PreviewLine] = profile.allergens.map { AllergyCardScreen.previewLine($0, appLanguage: appLanguage) }
        let customLines: [PreviewLine] = profile.customTitles.map { PreviewLine(head: $0, examples: nil) }
        return VStack(alignment: .leading, spacing: AllergyCardScreen.previewSpacing) {
            // Lauf 9 (Entwurf D, Bild 4): Gesicht und Name über der Karte.
            HStack(spacing: 12) {
                FaceView(isMe: person.isMe, size: AllergyCardScreen.previewFaceSize)
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("card.preview", language.name).uppercased())
                        .font(.system(size: previewLabelSize, weight: .semibold, design: .monospaced))
                        .tracking(ReceiptFont.monoTracking)
                        .foregroundStyle(PreviewStyle.label)
                    Text(AllergyCardScreen.cardName(person))
                        .font(.system(.headline, weight: .bold))
                        .foregroundStyle(PreviewStyle.ink)
                }
            }
            // Lauf 23 (Z17): Warnfeld (schwere Allergie) oben unter dem Namen wie im Vollbild – vorher am Ende der Karte,
            // dort stand es auf dem Bildschirm nur als rosa Streifen unter der Menüleiste (Bild 5-karte, y ≈ 805).
            if profile.severity.tracesMatter {
                // Lauf 7 (D50): Warnfeld mit Symbol statt angehängtem roten Satz ("Dazu: …").
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: PreviewStyle.warningSymbol)
                        .accessibilityHidden(true)
                    // Lauf 26 (AG11): derselbe Wortlaut wie im Vollbild (eine Quelle).
                    Text(AllergyCardScreen.previewSevere(appLanguage: appLanguage))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.system(size: previewSevereSize, weight: .semibold))
                .foregroundStyle(PreviewStyle.red)
                .padding(AllergyCardScreen.warningPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(PreviewStyle.warningFill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            // Lauf 11 (H15): ohne Ordnungszahlen (sie lasen sich wie eine Rangfolge).
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                VStack(alignment: .leading, spacing: 2) {
                    Text(line.head)
                        .font(.system(size: previewAllergenSize, weight: .heavy))
                        .foregroundStyle(PreviewStyle.ink)
                        // Lauf 15 (O1): auch in der Vorschau nie gekürzt.
                        .lineLimit(FullCardView.allergenLineLimit)
                        .fixedSize(horizontal: false, vertical: true)
                    if let examples = line.examples {
                        Text(examples)
                            .font(.system(size: previewExamplesSize))
                            .foregroundStyle(PreviewStyle.label)
                            .lineLimit(FullCardView.allergenLineLimit)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
                if index < lines.count - 1 || !customLines.isEmpty { DottedRule() }
            }
            if !customLines.isEmpty {
                Text(AllergyCardScreen.previewCustomTitle(appLanguage: appLanguage))
                    .font(.system(size: previewExamplesSize, weight: .semibold))
                    .foregroundStyle(PreviewStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                ForEach(Array(customLines.enumerated()), id: \.offset) { index, line in
                    Text(line.head)
                        .font(.system(size: previewAllergenSize, weight: .heavy))
                        .foregroundStyle(PreviewStyle.ink)
                        .lineLimit(FullCardView.allergenLineLimit)
                        .fixedSize(horizontal: false, vertical: true)
                    if index < customLines.count - 1 { DottedRule() }
                }
            }
            // Lauf 10 (Notfall): „Notfall in der EU: 112“ für alle, auch ohne schwere Allergie (die Startseite zeigt die
            // 112 nur bei schwerer Allergie).
            Label(T("home.emergency.short"), systemImage: FullCardView.emergencySymbol)
                .font(.system(size: previewSevereSize, weight: .semibold))
                .foregroundStyle(PreviewStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
        .padding(.horizontal, PreviewStyle.padding)
        .padding(.vertical, AllergyCardScreen.previewVertical)
        .padding(.vertical, ReceiptShape.toothHeight)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Lauf 9: Beleg mit Zackenrand oben und unten (eine Form für alle Bons), flacher Schatten wie der Prüfbericht,
        // dunkel mit 1-pt-Rand statt Leuchtschatten (F6).
        .background(shape.fill(PreviewStyle.paper(dark: colorScheme == .dark)))
        // Lauf 21 (W15): im Dunkeln ein feiner, gedämpfter Rand (`borderDark`) – der helle Rand #E3D8C8 verschwand am
        // hellen Papier, die Kante wirkte hart.
        .overlay(shape.stroke(PreviewStyle.edgeColor(dark: colorScheme == .dark),
                              lineWidth: colorScheme == .dark ? PreviewStyle.borderDarkWidth : 0.5))
        .shadow(color: Color.black.opacity(ReceiptPaper.shadowOpacity), radius: ReceiptPaper.shadowRadius,
                x: 0, y: ReceiptPaper.shadowY)
        .rotationEffect(.degrees(PreviewStyle.rotation))
        .padding(.vertical, AllergyCardScreen.previewOuter)
        .environment(\.colorScheme, .light)
        .accessibilityElement(children: .combine)
        // Lauf 25 (AE11): im Dunkelmodus bleibt die Karte bewusst hell – dunkle Schrift auf hellem Papier liest das
        // Gegenüber im Restaurant am besten, und sie gleicht der Vollbild-Karte, die man zeigt. Sichtbar ist die Absicht
        // am dunklen Rand (`borderDark`); VoiceOver sagt es dazu.
        .accessibilityHint(Text(verbatim: PreviewStyle.accessibilityHint(dark: colorScheme == .dark)))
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
    /// Lauf 11 (H14/H15): Abstand der ersten Sprache vom Rand, wenn die Reihe bis an den Bildschirmrand läuft.
    var inset: CGFloat = 0

    var body: some View {
        // Lauf 12 (L6): rechts fest ein Knopf „Alle 10“ mit der ganzen Liste. Die Reihe davor blendet sichtbar aus
        // (vorher wirkte „Español“ am Rand hart abgeschnitten, und dass es zehn Sprachen gibt, war nicht zu sehen).
        // Lauf 15 (O2): „Alle 10“ steht fest links, die Reihe läuft rechts bis an den Bildschirmrand und blendet dort weich
        // aus (vorher überdeckte „Alle 10“ rechts hart die letzte sichtbare Sprache, z. B. „Français“). Links blendet die
        // Reihe beim Scrollen ebenfalls kurz aus, damit nichts hart an „Alle 10“ abbricht.
        // Lauf 20 (U8): rechts endet die Reihe an der Seitenkante (`inset`), und es stehen nur ganze Sprachen da –
        // was nicht ganz passt, steht nicht halb da („Françai“), sondern unter „Alle 10“.
        HStack(spacing: 6) {
            allMenu
                .padding(.leading, inset)
            chips
                .padding(.trailing, inset)
        }
    }

    /// Lauf 15 (O2): „Alle 10“ fest links (vorher rechts über der Reihe).
    static let allMenuLeading = true
    /// Lauf 15 (O2): weiche Kante links neben „Alle 10“.
    static let leadingFadeWidth: CGFloat = 12

    /// Lauf 12 (L6): Menü mit allen Sprachen (die gewählte mit Haken).
    private var allMenu: some View {
        Menu {
            ForEach(CardLanguage.all) { lang in
                Button {
                    Haptics.tick()
                    code = lang.code
                } label: {
                    if lang.code == (CardLanguage.find(code) ?? .english).code {
                        Label(lang.name, systemImage: "checkmark")
                    } else {
                        Text(lang.name)
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(CardLanguagePicker.allTitle)
                Image(systemName: "chevron.down").font(.caption.weight(.bold)).accessibilityHidden(true)
            }
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(dark ? Color.black : Palette.ink)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(dark ? Color.black.opacity(0.06) : Palette.paper))
                .overlay(Capsule().strokeBorder(dark ? Color.clear : Palette.dots, lineWidth: 1))
                .fixedSize()
                .tapArea(5)
        }
        .accessibilityLabel(CardLanguagePicker.allTitle)
    }

    /// Lauf 12 (L6): „Alle 10“.
    static var allTitle: String { T("card.lang.all", CardLanguage.all.count) }

    /// Lauf 20 (U8): statt einer scrollenden Reihe mit Ausblendung (dort stand „Françai“ hart abgeschnitten) eine
    /// Reihe nur ganzer Sprachen (`WholeChipsRow`); die gewählte steht immer da und wird bei sehr großer Schrift
    /// notfalls verkleinert. Alle Sprachen bleiben über „Alle 10“ erreichbar.
    private var chips: some View {
        WholeChipsRow(spacing: CardLanguagePicker.chipSpacing) {
                ForEach(CardLanguage.all) { lang in
                    let selected = lang.code == (CardLanguage.find(code) ?? .english).code
                    Button {
                        Haptics.tick()
                        code = lang.code
                    } label: {
                        Text(lang.name)
                            .font(theme.font(.subheadline, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(CardLanguagePicker.minimumScale)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            // Lauf 9 (Küchenbeleg, Bild D-4): gewählt dunkel gefüllt (Tinte), sonst Papier mit Linie.
                            .foregroundStyle(selected ? CardLanguagePicker.selectedText(dark: dark)
                                                      : (dark ? Color.black : Palette.ink))
                            .background(Capsule().fill(selected ? CardLanguagePicker.selectedFill(dark: dark)
                                                                : (dark ? Color.black.opacity(0.06) : Palette.paper)))
                            .overlay(Capsule().strokeBorder(selected || dark ? Color.clear : Palette.dots, lineWidth: 1))
                            .tapArea(5)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .layoutValue(key: PinnedChip.self, value: selected)
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
    }

    /// Lauf 20 (U8): Abstand zwischen den Sprachen und kleinste Verkleinerung der gewählten Sprache.
    static let chipSpacing: CGFloat = 8
    static let minimumScale: CGFloat = 0.7
    /// Lauf 20 (U8): keine Ausblendung mehr nötig (nur ganze Sprachen); die Werte bleiben für ältere Tests.
    static let usesFade = false

    /// Lauf 11 (H14): 44 pt Ausblendung am Bildschirmrand (vorher 24 pt an der Seitenkante, kaum zu sehen).
    /// Lauf 20 (U8): ohne Wirkung (`usesFade`).
    static let fadeWidth: CGFloat = 44
    /// Lauf 12 (L6): Knopf mit allen Sprachen rechts neben der Reihe.
    static let showsAllMenu = true

    /// Gewählte Sprache: auf der Seite Tinte mit Papier-Schrift, auf dem (immer hellen) Vollbild Schwarz mit Weiß.
    static func selectedFill(dark: Bool) -> Color { dark ? Color.black : Palette.ink }
    static func selectedText(dark: Bool) -> Color { dark ? Color.white : Palette.paper }
}

/// Lauf 20 (U8): markiert ein Element von `WholeChipsRow`, das immer sichtbar bleibt (die gewählte Sprache).
struct PinnedChip: LayoutValueKey {
    static let defaultValue = false
}

/// Lauf 20 (U8): Reihe, die nur ganze Elemente zeigt. Die markierten (`PinnedChip`) stehen immer da (notfalls auf die
/// verfügbare Breite verkleinert), die übrigen in ihrer Reihenfolge, solange sie ganz passen. Was nicht passt, liegt
/// außerhalb der (abgeschnittenen) Fläche – nie ein halbes Wort am Rand.
struct WholeChipsRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let height = sizes.map(\.height).max() ?? 0
        let total = sizes.map(\.width).reduce(0, +) + spacing * CGFloat(max(0, sizes.count - 1))
        return CGSize(width: proposal.width ?? total, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let shown = WholeChipsRow.shown(widths: sizes.map(\.width), pinned: subviews.map { $0[PinnedChip.self] },
                                        available: bounds.width, spacing: spacing)
        var x = bounds.minX
        for index in subviews.indices {
            let size = sizes[index]
            if shown.contains(index) {
                let width = min(size.width, max(0, bounds.maxX - x))
                subviews[index].place(at: CGPoint(x: x, y: bounds.midY), anchor: .leading,
                                      proposal: ProposedViewSize(width: width, height: size.height))
                x += width + spacing
            } else {
                subviews[index].place(at: CGPoint(x: bounds.maxX + WholeChipsRow.offscreen, y: bounds.midY), anchor: .leading,
                                      proposal: ProposedViewSize(size))
            }
        }
    }

    /// Abstand der nicht gezeigten Elemente rechts außerhalb der Fläche.
    static let offscreen: CGFloat = 10_000

    /// Welche Elemente ganz in `available` passen (getestet): zuerst Platz für die markierten, dann die übrigen in
    /// ihrer Reihenfolge, solange sie ganz passen. Die markierten stehen immer da.
    static func shown(widths: [CGFloat], pinned: [Bool], available: CGFloat, spacing: CGFloat) -> Set<Int> {
        var result = Set<Int>()
        var used: CGFloat = 0
        for index in widths.indices where index < pinned.count && pinned[index] {
            used += (result.isEmpty ? 0 : spacing) + widths[index]
            result.insert(index)
        }
        for index in widths.indices where !result.contains(index) {
            let needed = (result.isEmpty ? 0 : spacing) + widths[index]
            // Die Reihenfolge bleibt lückenlos: am ersten Element, das nicht passt, endet die Reihe.
            guard used + needed <= available + 0.5 else { break }
            used += needed
            result.insert(index)
        }
        return result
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
    /// Lauf 10 (Notfall): „Notfall in der EU: 112“ in der Kartensprache, für alle (nicht nur bei schwerer Allergie).
    let emergency: String

    init(profile: AllergyProfile, language: CardLanguage) {
        title = language.title
        intro = language.introduction(for: profile.severity)
        allergens = profile.allergens.map { language.label(for: $0) }
        customTitle = profile.custom.isEmpty ? nil : language.custom
        custom = profile.custom.map { AllergyProfile.displayName($0, language: language.code) }
        severe = profile.severity.tracesMatter ? language.severe : nil
        ask = language.ask
        emergency = language.emergency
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
    @Environment(\.scenePhase) private var scenePhase

    private var language: CardLanguage { CardLanguage.find(languageCode) ?? .english }

    var body: some View {
        let content = CardContent(profile: profile, language: language)
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                // Lauf 23 (Z16): wessen Karte – Gesicht der Person vor dem Titel (eigene Person ohne Namen, damit die
                // Karte nur in der Kartensprache bleibt; andere Personen stehen zusätzlich groß mit Namen darunter).
                FaceView(isMe: name == nil, size: FullCardView.ownerFaceSize)
                Text(content.title)
                    .font(.system(.headline, weight: .semibold))
                    .foregroundStyle(Color.black.opacity(0.55))
                    .lineLimit(1)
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
            // Lauf 12 (L5): Passt die Karte nicht ganz, zuerst kleiner gesetzt (Allergene 28 statt 36 pt, engere
            // Abstände); erst wenn auch das nicht passt, scrollt sie, mit Verlauf und Hinweis „Weiter unten“ – vorher
            // war „Vielen Dank!“ hart über der Leiste abgeschnitten.
            ViewThatFits(in: .vertical) {
                cardBody(content, compact: false)
                cardBody(content, compact: true)
                ScrollView {
                    cardBody(content, compact: true)
                        .padding(.bottom, FullCardView.fadeHeight)
                }
                .overlay(alignment: .bottom) { scrollHint }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            Divider()
            // Lauf 6 (D34): Haftungshinweis auf der Vollbild-Karte, in der Kartensprache (D34-Rest). Lauf 11 (H15): fest
            // über der Sprachleiste statt am Ende der Liste, dort schnitt ihn die Leiste ab.
            MedicalDisclaimer(text: language.disclaimer)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                // AL16: 8 pt mehr Luft unter der Trennlinie.
                .padding(.top, 18)
            // Lauf 7 (D51): Sprachleiste mit Sicherheitsabstand (oben 12, unten 16 über dem Home-Balken).
            // Lauf 11 (H15): bis an den Bildschirmrand mit Ausblendung wie auf der Seite „Karte“.
            CardLanguagePicker(code: $languageCode, dark: true, inset: 20)
                .padding(.top, 12)
                .padding(.bottom, FullCardView.pickerBottom)
        }
        // Lauf 11 (H15): Papier wie die Vorschau (#FFFCF6) statt Reinweiß.
        .background(FullCardView.paper.ignoresSafeArea())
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
        // App verlassen, während die Karte offen ist: Das iPhone bliebe sonst in voller Helligkeit.
        .onChange(of: scenePhase) { _, phase in
            guard let savedBrightness else { return }
            currentScreen?.brightness = phase == .active ? 1 : savedBrightness
        }
    }

    /// Lauf 7 (D51): Rotes Band oben (#C4161C, Weiß darauf 5,9:1).
    static let bandColor = Color(hex: 0xC4161C)
    /// Lauf 11 (H15): Grund der Vollbild-Karte = Papier der Vorschau.
    static let paper: Color = AllergyCardScreen.PreviewStyle.background
    /// Lauf 11 (H15): Haftungshinweis fest über der Sprachleiste (immer ganz sichtbar).
    static let disclaimerPinned = true
    /// Lauf 10 (Notfall): Zeichen vor der Notruf-Zeile.
    static let emergencySymbol = "phone.fill"
    /// Lauf 23 (Z16): Gesicht der Person in der Kopfzeile des Vollbilds.
    static let ownerFaceSize: CGFloat = 32
    static let showsOwnerFace = true
    /// Lauf 23 (Z16): Name auf dem Vollbild – wie auf der Vorschau (`AllergyCardScreen.cardName`), für die eigene
    /// Person keiner (dort zeigt das Gesicht, wessen Karte es ist; „Meine Allergien“ stünde in der App-Sprache).
    static func shownName(for person: Person) -> String? {
        person.isMe ? nil : AllergyCardScreen.cardName(person)
    }
    /// Lauf 7 (D51): Oberbegriff 36 pt heavy, Beispiele darunter 20 pt.
    static let headSize: CGFloat = 36
    static let examplesSize: CGFloat = 20
    static let bottomSpace: CGFloat = 32
    static let pickerBottom: CGFloat = 16

    @ScaledMetric(relativeTo: .largeTitle) private var scaledHead: CGFloat = FullCardView.headSize
    @ScaledMetric(relativeTo: .title3) private var scaledExamples: CGFloat = FullCardView.examplesSize
    @ScaledMetric(relativeTo: .largeTitle) private var compactHead: CGFloat = FullCardView.compactHeadSize
    @ScaledMetric(relativeTo: .title3) private var compactExamples: CGFloat = FullCardView.compactExamplesSize

    /// Lauf 12 (L5): kleinere Fassung, wenn die Karte sonst nicht ganz auf den Bildschirm passt.
    static let compactHeadSize: CGFloat = 28
    static let compactExamplesSize: CGFloat = 17
    /// Lauf 12 (L5): Verlauf über dem unteren Rand, wenn die Karte trotzdem scrollen muss.
    static let fadeHeight: CGFloat = 36
    /// Lauf 12 (L5): Reihenfolge der Versuche (getestet).
    enum Fit: String, CaseIterable { case regular, compact, scrolling }
    static let fitOrder: [Fit] = [.regular, .compact, .scrolling]
    /// Lauf 15 (O1, Sicherheit): Allergene und Beispiele haben auf der Karte keine Zeilengrenze (getestet).
    static let allergenLineLimit: Int? = nil

    /// Inhalt der Karte; `compact` = kleinere Schrift und engere Abstände.
    private func cardBody(_ content: CardContent, compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 12 : 18) {
            if let name { Text(name).font(.system(compact ? .title2 : .title, weight: .bold)) }
            Text(content.intro).font(.system(compact ? .body : .title3, weight: .regular))
                .fixedSize(horizontal: false, vertical: true)
            // Lauf 5 (Entwurf B): Allergene groß und heavy, Punktlinien dazwischen.
            VStack(alignment: .leading, spacing: compact ? 6 : 10) {
                ForEach(Array(content.allergens.enumerated()), id: \.offset) { index, line in
                    cardLine(number: index, text: line, compact: compact)
                    DottedRule()
                }
                if let customTitle = content.customTitle {
                    Text(customTitle).font(.system(compact ? .headline : .title3, weight: .semibold)).padding(.top, compact ? 2 : 6)
                    ForEach(Array(content.custom.enumerated()), id: \.offset) { index, entry in
                        cardLine(number: content.allergens.count + index, text: entry, compact: compact)
                        DottedRule()
                    }
                }
            }
            Text(content.ask).font(.system(compact ? .body : .title3))
                .fixedSize(horizontal: false, vertical: true)
            // Lauf 10 (Notfall): Notruf-Zeile für alle, in der Kartensprache.
            Label(content.emergency, systemImage: FullCardView.emergencySymbol)
                .font(.system(compact ? .headline : .title3, weight: .bold))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Color(hex: 0x15151B))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, compact ? 10 : 16)
        // Lauf 7 (D51): letzter Text endet mit Abstand über der Sprachleiste.
        .padding(.bottom, compact ? 16 : FullCardView.bottomSpace)
    }

    /// Lauf 12 (L5): Verlauf mit kleinem Pfeil „Weiter unten“, solange die Karte scrollen muss.
    private var scrollHint: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [FullCardView.paper.opacity(0), FullCardView.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: FullCardView.fadeHeight)
            Image(systemName: "chevron.compact.down")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.black.opacity(0.45))
                .padding(.bottom, 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func cardLine(number: Int, text: String, compact: Bool = false) -> some View {
        // Lauf 11 (H15): ohne Ordnungszahl (`number` bleibt nur als Parameter für die Reihenfolge).
        let parts = CardLanguage.split(text)
        return VStack(alignment: .leading, spacing: 2) {
            Text(parts.head).font(.system(size: compact ? compactHead : scaledHead, weight: .heavy))
                .lineLimit(FullCardView.allergenLineLimit)
                .fixedSize(horizontal: false, vertical: true)
            if let examples = parts.examples {
                // Lauf 15 (O1, Sicherheit): Beispiele nie kürzen – mehrzeilig, ohne Zeilengrenze und ohne Verkleinern
                // auf Auslassung; passt die Karte nicht, greift die kleinere Fassung oder das Scrollen (ViewThatFits).
                Text(examples)
                    .font(.system(size: compact ? compactExamples : scaledExamples))
                    .foregroundStyle(Color(hex: 0x3A3F47))
                    .lineLimit(FullCardView.allergenLineLimit)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var currentScreen: UIScreen? {
        (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen
    }
}
