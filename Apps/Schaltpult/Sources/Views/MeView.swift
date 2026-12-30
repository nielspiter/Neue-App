import SwiftUI
import StoreKit
import PhotoCore
import Security

/// „Ich“: was gekauft ist, dann ruhige Zeilen. Das Wort „Abo“ steht hier nur, wenn wirklich eines läuft.
struct MeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(Connector.self) private var connector
    @Environment(\.openURL) private var openURL
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.stageKey) private var stage = Prefs.stageDone
    @Environment(\.dynamicTypeSize) private var size
    @State private var showsPlan = false
    @State private var asksDelete = false
    @State private var restored: String?
    /// Neben dem Einmalkauf läuft noch ein Jahresabo: Dann muss Kündigen erreichbar bleiben.
    @State private var hasRunningYear = false
    @State private var versionTaps = 0

    private var purchases: Purchases { core.purchases }
    private var status: Plan { Plan(hasLifetime: purchases.hasLifetime, isPremium: purchases.isPremium, isTest: purchases.developerUnlock) }

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("tab.me")) { nav.close(.me) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    plan
                    VStack(alignment: .leading, spacing: 0) { settings }.padding(.top, size.isAccessibilitySize ? 20 : 8)
                    photos
                    help
                    legal
                }
                .padding(.horizontal, 24).padding(.top, 14).padding(.bottom, SoftBottom.height)
            }
            .softBottom()
        }
        .pageBackground()
        .manageSubscriptionsSheet(isPresented: $showsPlan)
        .task(id: purchases.isPremium) { hasRunningYear = await Self.runsYear(purchases.config.yearlyID) }
        .confirmationDialog(T("me.delete.title"), isPresented: $asksDelete, titleVisibility: .visible) {
            Button(T("me.delete.confirm"), role: .destructive, action: deleteAll)
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(T("me.delete.message")) }
    }

    // MARK: Kauf

    /// Was gilt gerade? Reine Regel, getestet.
    enum Plan: Equatable {
        case free, once, year, test

        init(hasLifetime: Bool, isPremium: Bool, isTest: Bool) {
            self = hasLifetime ? .once : (isPremium ? .year : (isTest ? .test : .free))
        }

        var titleKey: String { self == .free ? "me.free" : "paywall.headline" }
    }

    private var planLine: String {
        switch status {
        case .free: Self.photosLeft(core.gate.freeScansLeft, of: core.gate.freeScans)
        case .once: T("me.once")
        case .year: T("me.year")
        case .test: T("me.test")
        }
    }

    /// „3 Typenschild-Fotos gratis“, danach „Noch 2 …“.
    static func photosLeft(_ left: Int, of all: Int) -> String {
        switch left {
        case ..<1: T("me.free.none")
        case 1: T("me.free.one")
        default: T(left >= all ? "me.free.all" : "me.free.left", left)
        }
    }

    /// Größen im Feld: Der Titel ist immer die größte Zeile, die graue die kleinste.
    static func planPoints(large: Bool, narrow: Bool) -> (title: CGFloat, line: CGFloat, link: CGFloat) {
        guard large else { return (StyleFont.namePoints, StyleFont.points(15), StyleFont.points(17)) }
        return narrow ? (28, 20, 23) : (34, 25, 29)
    }

    /// Ohne Kauf ist die ganze Fläche der Weg zur Bezahlseite; ein eigener voller Knopf darunter würde dasselbe noch einmal sagen.
    @ViewBuilder private var plan: some View {
        if status == .free {
            Button { nav.open(.full) } label: { planCard }.buttonStyle(PressShrink())
        } else { planCard.accessibilityElement(children: .combine) }
        if status == .test { RowButton(title: T("me.test.off"), arrow: false) { purchases.setDeveloperUnlock(false) } }
        if status == .year || hasRunningYear {
            RowButton(title: T("me.manage")) { showsPlan = true }
            Text(T("core.settings.cancel.help")).font(StyleFont.text(15)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 10).padding(.bottom, 8)
        }
    }

    private var planCard: some View {
        // Fläche innen. Bei sehr großer Schrift fehlt der Pfeil: Die blaue Zeile sagt dasselbe, und die Wörter brauchen den Platz.
        let arrow = status == .free && !size.isAccessibilitySize
        let room = min(Screen.size.width, 480) - 32 - 44 - (arrow ? 28 : 0)
        let points = Self.planPoints(large: size.isAccessibilitySize, narrow: Screen.isNarrow)
        return HStack(spacing: 14) {
            if status != .free {
                Image(systemName: "checkmark").font(.system(size: 20, weight: .bold)).foregroundStyle(Palette.blue).frame(width: 24).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(T(status.titleKey)).font(.system(size: points.title, weight: .semibold)).foregroundStyle(Palette.ink)
                Text(planLine).font(.system(size: points.line, weight: .medium)).foregroundStyle(Palette.sub)
                if status == .free {
                    Text(Fit.name(T("me.see"), points.link, in: room)).font(.system(size: points.link, weight: .semibold)).foregroundStyle(Palette.blue).padding(.top, 6)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if arrow { Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.blue).accessibilityHidden(true) }
        }
        .padding(.horizontal, 22).padding(.vertical, 14)
        .frame(minHeight: 104)
        .background(Palette.steer, in: RoundedRectangle(cornerRadius: 40, style: .circular))
        .contentShape(RoundedRectangle(cornerRadius: 40, style: .circular))
        .padding(.horizontal, -8)
    }

    private static func runsYear(_ id: String) async -> Bool {
        for await entry in StoreKit.Transaction.currentEntitlements {
            if case .verified(let t) = entry, t.productID == id, t.revocationDate == nil { return true }
        }
        return false
    }

    // MARK: Zeilen

    @ViewBuilder private var settings: some View {
        Menu {
            Picker(T("settings.language"), selection: $language) {
                Text(T("settings.language.system")).tag("")
                ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
            }
        } label: {
            RowFace(title: T("settings.language"), value: language.isEmpty ? T("settings.language.system") : AppLang.nativeName(language), weight: .regular, height: 52)
        }
        row(T("check.title")) { nav.open(.check) }
        row(T("me.stores")) { nav.open(.data) }
        row(T("me.restore"), line: restored != nil) {
            Task { restored = await purchases.restorePurchases().noteKey.map { T($0) } }
        }
        if let restored { Text(restored).font(StyleFont.text(15, .semibold)).foregroundStyle(Palette.ink).padding(.vertical, 10) }
    }

    @ViewBuilder private var photos: some View {
        let service = core.config.aiService
        header(T("me.photos"))
        if core.hasAIConsent {
            RowButton(title: T("me.ai", service.name), value: T("me.ai.on"), weight: .regular, height: 52) { core.withdrawAIConsent() }
                .accessibilityHint(T("me.ai.withdraw"))
        } else {
            RowFace(title: T("me.ai", service.name), value: T("me.ai.off"), weight: .regular, height: 52, arrow: false)
                .accessibilityElement(children: .combine)
        }
        row(T("ai.privacy", service.name), line: false) { openURL(service.privacy) }
    }

    @ViewBuilder private var help: some View {
        header(T("me.help"))
        if let support = core.config.legal.support { row(T("me.support")) { openURL(support) } }
        // Antworten und Fernseher bleiben erhalten.
        row(T("me.intro")) { nav.home(); stage = 0 }
        RowButton(title: T("me.delete"), weight: .regular, color: Palette.bad, height: 52, arrow: false) { asksDelete = true }
    }

    @ViewBuilder private var legal: some View {
        row(T("ai.privacy", "Zapuno")) { openURL(core.config.legal.privacy) }
        row(T("plus.terms"), line: false) { openURL(core.config.legal.terms) }
        VStack(alignment: .leading, spacing: 4) {
            Text(T("me.version", Self.version))
            if core.analysis.isDemo { Text(T("me.demo")) }
        }
        .font(StyleFont.text(13)).foregroundStyle(Palette.sub)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .contentShape(Rectangle())
        // Testzugang für TestFlight: siebenmal tippen (im App Store nie aktiv, prüft der Kern).
        .onTapGesture {
            versionTaps += 1
            guard versionTaps >= 7, purchases.canUseDeveloperUnlock else { return }
            versionTaps = 0
            purchases.setDeveloperUnlock(!purchases.developerUnlock)
        }
    }

    private func row(_ title: String, line: Bool = true, action: @escaping () -> Void) -> some View {
        RowButton(title: title, weight: .regular, height: 52, line: line, action: action)
    }

    private func header(_ title: String) -> some View {
        Text(title).font(StyleFont.text(20, .semibold)).foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader).padding(.top, 24).padding(.bottom, 4)
    }

    static var version: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "1.0") (\(info?["CFBundleVersion"] as? String ?? "1"))"
    }

    private func deleteAll() {
        language = ""
        LocalData.wipe(store: store, nav: nav, connector: connector)
        // Der Kern löscht Antworten, Zustimmung und die gelesenen Typenschilder.
        core.resetOnboarding()
        stage = 0
        // Auch was der Kern noch im Speicher zählt, beginnt neu.
        nav.fresh += 1
    }
}

/// „Alle Daten löschen“: was außer den Fernsehern und den Angaben des Kerns auf dem iPhone liegt.
@MainActor
enum LocalData {
    static let keys = [Prefs.favouritesKey, Prefs.brandKey, AppLang.key, TVStore.key, TVStore.currentKey] + coreKeys
    /// Vom Kern (`CoreServices`): gelungene Fotos, die Frage nach einer Bewertung, das eine Angebot, die Fassung der letzten Auswertung.
    static let coreKeys = ["core.positiveMoments", "core.reviewAskedVersion", "core.firstOfferShown", "core.recipe." + AppRecipe.appID]

    /// Eintrag der zufälligen Kennung im Schlüsselbund. Der Kern (`DeviceID`) legt sie beim nächsten Foto neu an.
    static var abuseID: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: Bundle.main.bundleIdentifier ?? "photocore",
         kSecAttrAccount as String: "device-id"]
    }

    /// Die Zahl der benutzten Gratis-Prüfungen bleibt; das steht unter „Was Zapuno speichert“ und in der Rückfrage.
    static func erase(_ defaults: UserDefaults = .standard) {
        keys.forEach { defaults.removeObject(forKey: $0) }
        SecItemDelete(abuseID as CFDictionary)
        PairingStore.removeAll()
        ATVIdentity.remove()
    }

    /// Fernseher, laufende Suche und Kopplung, alles Gespeicherte. Danach beginnt die Suche von vorn, statt alte Treffer zu zeigen.
    static func wipe(store: TVStore, nav: AppNav, connector: Connector, defaults: UserDefaults = .standard) {
        connector.cancel()
        connector.stopSearch()
        connector.move = nil
        for d in store.devices { store.remove(d.id) }
        store.forgetRemoved()
        erase(defaults)
        nav.expectedBrand = nil
        nav.home()
    }
}

/// Was Zapuno speichert: was wo bleibt (ehrlich und vollständig).
struct DataSheetView: View {
    @Environment(AppNav.self) private var nav

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("me.stores")) { nav.close(.data) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    block("ds.device", ["ds.device.1", "ds.device.2", "ds.device.3", "ds.device.4", "ds.device.5"])
                    block("ds.sent", ["ds.sent.1"])
                    block("ds.never", ["ds.never.1"])
                }
                .padding(.horizontal, 24).padding(.bottom, SoftBottom.height)
            }
            .softBottom()
        }
        .pageBackground()
    }

    private func block(_ title: String, _ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T(title)).font(StyleFont.text(20, .semibold)).accessibilityAddTraits(.isHeader)
            ForEach(lines, id: \.self) { Text(T($0)).font(StyleFont.text(17)) }
        }
        .foregroundStyle(Palette.ink)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 24)
    }
}
