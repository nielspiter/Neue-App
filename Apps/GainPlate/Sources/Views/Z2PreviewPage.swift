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
    @AppStorage(Z2PreviewFlags.homeKey) private var home = false
    @AppStorage(Z2PreviewFlags.mealsVariantKey) private var mealsVariant = Z2PreviewFlags.MealsVariant.standard.rawValue
    @AppStorage(Z2PreviewFlags.profileVariantKey) private var profileVariant = Z2PreviewFlags.ProfileVariant.standard.rawValue
    @AppStorage(Z2PreviewFlags.weightStripKey) private var weightStrip = false
    @AppStorage(Z2PreviewFlags.measureStripsKey) private var measureStrips = false
    @AppStorage(Z2PreviewFlags.fewerRingsKey) private var fewerRings = false
    @AppStorage(Z2PreviewFlags.resultHeadKey) private var resultHead = false
    @AppStorage(Z2PreviewFlags.entrySheetKey) private var entrySheet = false
    @AppStorage(Z2PreviewFlags.singleGainKey) private var singleGain = false
    @AppStorage(Z2PreviewFlags.weekStyleKey) private var weekStyle = Z2PreviewFlags.WeekStyle.standard.rawValue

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
                Toggle(T("gp324.home"), isOn: $home)
                // GP-0334: Wochenleiste als Auswahl Bisher / Balken / Kapseln.
                Picker(T("gp333.weekBars"), selection: $weekStyle) {
                    ForEach(Z2PreviewFlags.WeekStyle.allCases, id: \.rawValue) { item in
                        Text(T(item.titleKey)).tag(item.rawValue)
                    }
                }
                // GP-0329: Mahlzeiten als Auswahl Bisher / Platz 1 / Platz 2.
                Picker(T("gp324.meals"), selection: $mealsVariant) {
                    ForEach(Z2PreviewFlags.MealsVariant.allCases, id: \.rawValue) { item in
                        Text(T(item.titleKey)).tag(item.rawValue)
                    }
                }
                // GP-0327: Profil als Auswahl Bisher / Platz 1 / Platz 2.
                Picker(T("gp324.profile"), selection: $profileVariant) {
                    ForEach(Z2PreviewFlags.ProfileVariant.allCases, id: \.rawValue) { item in
                        Text(T(item.titleKey)).tag(item.rawValue)
                    }
                }
                Toggle(T("gp324.progress"), isOn: $weightStrip)
                Toggle(T("gp336.toggle"), isOn: $measureStrips)
                Toggle(T("gp338.toggle"), isOn: $fewerRings)
                Toggle(T("gp339.toggle"), isOn: $resultHead)
                Toggle(T("gp340.toggle"), isOn: $entrySheet)
            } header: {
                Text(T("gp324.section"))
            } footer: {
                // Kombinationen, die sich sonst still überlagern, offen sagen.
                Text(T("gp337.screens.footer"))
            }
            Section {
                Toggle(T("gp317.planCard"), isOn: $planCard)
                Toggle(T("gp317.flat"), isOn: $flatProfile)
                Toggle(T("gp341.toggle"), isOn: $singleGain)
            } header: {
                Text(T("gp317.profile"))
            } footer: {
                Text(T("gp341.footer"))
            }
            Section {
                Picker(T("gp317.balance"), selection: $balanceVariant) {
                    Text(T("gp317.balance.a")).tag(Z2Balance.Variant.a.rawValue)
                    Text(T("gp317.balance.b")).tag(Z2Balance.Variant.b.rawValue)
                    Text(T("gp317.balance.c")).tag(Z2Balance.Variant.c.rawValue)
                    Text(T("gp328.balance.d")).tag(Z2Balance.Variant.d.rawValue)
                    Text(T("gp330.balance.e")).tag(Z2Balance.Variant.e.rawValue)
                    Text(T("gp331.balance.f")).tag(Z2Balance.Variant.f.rawValue)
                }
                Toggle(T("gp317.year"), isOn: $calendarYear)
            } header: {
                Text(T("gp317.today"))
            } footer: {
                Text(T("gp337.balance.footer"))
            }
        }
        .navigationTitle(T("gp317.title"))
        // GP-0327: ein früher gesetzter Schalter „Profil: Platz 1“ erscheint in der Auswahl richtig.
        .onAppear {
            let shown: Z2PreviewFlags.ProfileVariant = Z2PreviewFlags.profileVariant()
            if profileVariant != shown.rawValue { profileVariant = shown.rawValue }
            let meals: Z2PreviewFlags.MealsVariant = Z2PreviewFlags.mealsVariant()
            if mealsVariant != meals.rawValue { mealsVariant = meals.rawValue }
            let week: Z2PreviewFlags.WeekStyle = Z2PreviewFlags.weekStyle()
            if weekStyle != week.rawValue { weekStyle = week.rawValue }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
