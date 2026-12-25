import SwiftUI

/// GP-0317 „Vorschau“ (Koordinator 9.12.): In Test-Fassungen kann Niels die vorbereiteten Schalter am eigenen Gerät
/// umlegen, mit deutschen Namen statt Schlüsseln. Nie in der App-Store-Fassung. Die Seite setzt nur dieselben Schalter,
/// die die App ohnehin liest; Schutzfall, harte Untergrenze und gesperrtes Abnehmen gelten weiter.
enum Z2Preview {
    /// Sichtbar in Entwickler-Builds und bei TestFlight-Installationen (Beleg „sandboxReceipt“); App-Store-Käufe haben
    /// den Beleg „receipt“ und sehen die Seite nie. Bewusst ohne `NewSurface.released`, damit sie in TestFlight bleibt.
    /// GP-0320: nur, wenn die Konstante `TestFeatures.inThisBuild` an ist UND die Beleg-Regel zutrifft.
    static func isShown(receiptName: String?, debug: Bool, enabled: Bool = TestFeatures.inThisBuild) -> Bool {
        enabled && (debug || receiptName == "sandboxReceipt")
    }

    static var isShown: Bool {
        #if DEBUG
        return isShown(receiptName: Bundle.main.appStoreReceiptURL?.lastPathComponent, debug: true)
        #else
        return isShown(receiptName: Bundle.main.appStoreReceiptURL?.lastPathComponent, debug: false)
        #endif
    }
}

struct Z2PreviewPage: View {
    @AppStorage(Z2TargetRange.switchKey) private var targetRange = false
    @AppStorage(Z2Look.key) private var look = Z2Look.standard.rawValue
    @AppStorage(Z2ProfilePlanCard.switchKey) private var planCard = false
    @AppStorage(Z2ProfileFlat.switchKey) private var flatProfile = false
    @AppStorage(Z2Balance.variantKey) private var balanceVariant = Z2Balance.Variant.a.rawValue
    @AppStorage(Z2CalendarZoom.yearKey) private var calendarYear = false
    @AppStorage(Z2PreviewFlags.homeVariantKey) private var homeVariant = Z2PreviewFlags.HomeVariant.standard.rawValue
    @AppStorage(Z2PreviewFlags.mealsVariantKey) private var mealsVariant = Z2PreviewFlags.MealsVariant.standard.rawValue
    @AppStorage(Z2PreviewFlags.profileVariantKey) private var profileVariant = Z2PreviewFlags.ProfileVariant.standard.rawValue
    @AppStorage(Z2PreviewFlags.weightStripKey) private var weightStrip = false
    @AppStorage(Z2PreviewFlags.weekBarsKey) private var weekBars = false
    @AppStorage(Z2PreviewFlags.skipPhotoIntroKey) private var skipPhotoIntro = false
    @AppStorage(Z2PreviewFlags.macroFieldKey) private var macroField = false
    @AppStorage(Z2PreviewFlags.mealsRecentKey) private var mealsRecent = false
    @AppStorage(Z2PreviewFlags.progressGoalKey) private var progressGoal = false

    var body: some View {
        Form {
            Section {
                Toggle(T("gp317.targetRange"), isOn: $targetRange)
                Picker(T("gp317.look"), selection: $look) {
                    ForEach(Z2Look.allCases, id: \.rawValue) { item in
                        Text(T(item.titleKey)).tag(item.rawValue)
                    }
                }
            } footer: {
                Text(T("gp317.footer"))
            }
            // GP-0321 bis GP-0324: Bildschirme nach Platz 1 der Auswahl.
            Section {
                // GP-0353: Heute als Auswahl Bisher / Platz 1 / Platz 1 mit der Wochenleiste ganz oben.
                Picker(T("gp324.home"), selection: $homeVariant) {
                    ForEach(Z2PreviewFlags.HomeVariant.allCases, id: \.rawValue) { item in
                        Text(T(item.titleKey)).tag(item.rawValue)
                    }
                }
                Toggle(T("gp333.weekBars"), isOn: $weekBars)
                // GP-0329: Mahlzeiten als Auswahl Bisher / Platz 1 / Platz 2.
                Picker(T("gp324.meals"), selection: $mealsVariant) {
                    ForEach(Z2PreviewFlags.MealsVariant.allCases, id: \.rawValue) { item in
                        Text(T(item.titleKey)).tag(item.rawValue)
                    }
                }
                // GP-0327 / GP-0352: Profil als eine Auswahl: Bisher, Plan zuerst, Ich zuerst, Alltag zuerst, Hilfe zuerst.
                Picker(T("gp324.profile"), selection: $profileVariant) {
                    ForEach(Z2PreviewFlags.ProfileVariant.allCases, id: \.rawValue) { item in
                        Text(T(item.titleKey)).tag(item.rawValue)
                    }
                }
                Toggle(T("gp324.progress"), isOn: $weightStrip)
                // GP-0345 (K2): Foto-Kurzanleitung vor dem ersten Foto weglassen.
                Toggle(T("gp345.skipPhotoIntro"), isOn: $skipPhotoIntro)
            } header: {
                Text(T("gp324.section"))
            }
            // GP-0351 (Bündel 10, Soll-Abgleich Video 7): Nährwerte-Feld, „Zuletzt gegessen“, Ziel ohne Sollbereich.
            Section {
                Toggle(T("gp351.macroField"), isOn: $macroField)
                Toggle(T("gp351.mealsRecent"), isOn: $mealsRecent)
                Toggle(T("gp351.progressGoal"), isOn: $progressGoal)
            } header: {
                Text(T("gp351.section"))
            } footer: {
                Text(T("gp351.footer"))
            }
            Section(T("gp317.profile")) {
                Toggle(T("gp317.planCard"), isOn: $planCard)
                Toggle(T("gp317.flat"), isOn: $flatProfile)
            }
            Section(T("gp317.today")) {
                Picker(T("gp317.balance"), selection: $balanceVariant) {
                    Text(T("gp317.balance.a")).tag(Z2Balance.Variant.a.rawValue)
                    Text(T("gp317.balance.b")).tag(Z2Balance.Variant.b.rawValue)
                    Text(T("gp317.balance.c")).tag(Z2Balance.Variant.c.rawValue)
                    Text(T("gp328.balance.d")).tag(Z2Balance.Variant.d.rawValue)
                    Text(T("gp330.balance.e")).tag(Z2Balance.Variant.e.rawValue)
                    Text(T("gp331.balance.f")).tag(Z2Balance.Variant.f.rawValue)
                }
                Toggle(T("gp317.year"), isOn: $calendarYear)
            }
        }
        .navigationTitle(T("gp317.title"))
        // GP-0327: ein früher gesetzter Schalter „Profil: Platz 1“ erscheint in der Auswahl richtig.
        .onAppear {
            let shown: Z2PreviewFlags.ProfileVariant = Z2PreviewFlags.profileVariant()
            if profileVariant != shown.rawValue { profileVariant = shown.rawValue }
            let meals: Z2PreviewFlags.MealsVariant = Z2PreviewFlags.mealsVariant()
            if mealsVariant != meals.rawValue { mealsVariant = meals.rawValue }
            let home: Z2PreviewFlags.HomeVariant = Z2PreviewFlags.homeVariant()
            if homeVariant != home.rawValue { homeVariant = home.rawValue }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
