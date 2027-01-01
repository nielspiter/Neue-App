import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil: was da ist und der Stand des Abos, darunter woraus die Sammlung besteht (je Set ein Stapel, so hoch wie die Zahl der Karten,
/// die Münzen und verdeckt die Auswertungen, die noch gratis sind), dann drei kurze Gruppen ohne Kästen.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt) private var coins: [CollectedCoin]
    @AppStorage("kartenwert.gradingCost") private var gradingCost: Double = Valuation.gradingCost
    @AppStorage(AppLang.key) private var languageRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var exportFile: BinderView.ExportFile?
    @State private var exportFailed = false
    @State private var versionTaps = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    let hidden = core.purchases.hasAccess ? 0 : core.gate.freeScansLeft
                    let isEmpty = cards.isEmpty && coins.isEmpty
                    if isEmpty, hidden > 0 { PieceArc(photos: [], hidden: hidden).padding(.bottom, 16) }
                    Text(headline).font(KWStyle.head(30)).tracking(-0.6).minimumScaleFactor(0.6)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    SubscriptionReceipt().padding(.top, 3)
                    if !isEmpty { PileRow(piles: CollectionPile.all(cards: cards, coins: coins, free: hidden)).padding(.top, 22) }
                    rows.padding(.top, 26)
                    lookRow.padding(.top, 20)
                    version.padding(.top, 20)
                }
                .foregroundStyle(KWStyle.fg)
                .padding(.horizontal, KWStyle.side)
                .padding(.top, 11)
                .padding(.bottom, 24)
            }
            .kwFade()
            .kwScreen()
            .toolbar(.hidden, for: .navigationBar)
            .manageSubscriptionsSheet(isPresented: $showManage)
            .sheet(item: $exportFile, onDismiss: CollectionExport.removeFiles) { ShareSheet(items: [$0.url]) }
            .alert(T("csv.failed"), isPresented: $exportFailed) {
                Button(coreText("common.ok"), role: .cancel) {}
            } message: {
                Text(T("csv.failed.help"))
            }
            .confirmationDialog(coreText("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(coreText("settings.delete.confirm"), role: .destructive) {
                    guard deleteAll() else { return }
                    UserDefaults.standard.removeObject(forKey: WelcomePage.seenKey)
                    core.resetOnboarding()
                }
            } message: {
                Text(coreText("settings.delete.message"))
            }
        }
    }

    /// „15 Karten, 1 Münze“.
    private var headline: String {
        let cardCount = cards.reduce(0) { $0 + $1.pieces }, coinCount = coins.reduce(0) { $0 + $1.pieces }
        var parts: [String] = []
        if cardCount > 0 { parts.append(TN("count.cards", cardCount)) }
        if coinCount > 0 { parts.append(TN("count.coins", coinCount)) }
        return parts.isEmpty ? T("binder.empty.title") : parts.joined(separator: ", ")
    }

    /// Drei kurze Gruppen statt einer langen Liste: was die Sammlung betrifft, das Abo, die App.
    private var rows: some View {
        VStack(alignment: .leading, spacing: 30) {
            group(T("tab.binder")) {
                gradingRow
                KWHairline()
                NavigationLink { SourcesPage() } label: { KWListLabel(title: T("profile.sources")) }.buttonStyle(.plain)
                if !(cards.isEmpty && coins.isEmpty) {
                    KWHairline()
                    KWListRow(title: T("profile.export"), action: export)
                }
            }
            group(T("profile.group.plan")) {
                if !core.purchases.hasAccess {
                    KWListRow(title: T("profile.premium")) { core.isPaywallPresented = true }
                    KWHairline()
                } else if core.purchases.developerUnlock, !core.purchases.isPremium, ScreenshotSupport.samplePayment == nil {
                    KWListRow(title: coreText("settings.devOff")) { core.purchases.setDeveloperUnlock(false) }
                    KWHairline()
                }
                KWListRow(title: coreText("settings.cancel")) { showManage = true }
            }
            group(T("profile.group.app")) {
                languageRow
                KWHairline()
                NavigationLink { HelpPage() } label: { KWListLabel(title: coreText("settings.support")) }.buttonStyle(.plain)
                KWHairline()
                NavigationLink { PrivacyPage() } label: { KWListLabel(title: T("profile.privacy")) }.buttonStyle(.plain)
                KWHairline()
                NavigationLink { LegalPage() } label: { KWListLabel(title: coreText("settings.legal")) }.buttonStyle(.plain)
            }
            Button { confirmDelete = true } label: {
                KWListLabel(title: coreText("settings.delete"), symbol: nil).foregroundStyle(KWStyle.red)
            }
            .buttonStyle(.plain)
        }
    }

    private func group<Rows: View>(_ title: String, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(KWStyle.head(22, relativeTo: .title2))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 4)
            rows()
        }
    }

    private var gradingRow: some View {
        Menu {
            // Die Erklärung steht als Überschrift im Menü.
            Section(T("profile.gradingCost.footer")) {
                Picker(T("profile.gradingCost"), selection: $gradingCost) {
                    ForEach(gradingOptions, id: \.self) { Text(money($0, currency: gradingCurrency)).tag($0) }
                }
            }
        } label: {
            KWListLabel(title: T("profile.gradingCost"), value: money(gradingCost, currency: gradingCurrency), symbol: "chevron.up.chevron.down")
        }
        .buttonStyle(.plain)
    }

    private var languageRow: some View {
        KWMenuRow(title: T("profile.language"), value: AppLang.names[languageRaw] ?? T("profile.language.system")) {
            Picker(T("profile.language"), selection: Binding(
                get: { languageRaw },
                set: { AppLang.set($0.isEmpty ? nil : $0); languageRaw = $0 }
            )) {
                Text(T("profile.language.system")).tag("")
                ForEach(AppLang.codes, id: \.self) { code in
                    Text(AppLang.names[code] ?? code).tag(code)
                }
            }
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    @ViewBuilder
    private var lookRow: some View {
        if LookVariant.isTestBuild {
            KWMenuRow(title: T("look.title"), value: LookVariant.shown(lookRaw).title) {
                Picker(T("look.title"), selection: $lookRaw) {
                    ForEach(LookVariant.allCases) { look in
                        Text(look.title).tag(look.rawValue)
                    }
                }
            }
        }
    }

    /// Siebenmal antippen schaltet den Testzugang (nur Testfassungen, nie im App Store).
    private var version: some View {
        let number = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return VStack(alignment: .leading, spacing: 2) {
            Text(coreText("settings.version", "\(number) (\(build))"))
            if core.analysis.isDemo { Text(coreText("settings.demoMode")) }
        }
        .font(KWStyle.body(13, relativeTo: .footnote))
        .foregroundStyle(KWStyle.mute)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture {
            versionTaps += 1
            guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
            versionTaps = 0
            core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            Haptics.success()
        }
    }

    /// 10 bis 200 in Fünferschritten; ein anderer gespeicherter Wert steht zusätzlich in der Auswahl.
    static let gradingSteps: [Double] = Array(stride(from: 10.0, through: 200.0, by: 5.0))

    private var gradingOptions: [Double] {
        Self.gradingSteps.contains(gradingCost) ? Self.gradingSteps : (Self.gradingSteps + [gradingCost]).sorted()
    }

    /// Dieselbe Währung wie die Sammlung, denn damit wird gerechnet.
    private var gradingCurrency: String { Valuation.mainCurrency(cards) }

    private func export() {
        exportFile = CollectionExport.file(cards: cards, coins: coins).map { BinderView.ExportFile(url: $0) }
        exportFailed = exportFile == nil
    }

    /// `false`: Es ging nicht, die Sammlung ist noch da.
    private func deleteAll() -> Bool {
        guard AppData.deleteAll(context: context) else { return false }
        badges.reset()
        gradingCost = Valuation.gradingCost
        languageRaw = ""
        lookRaw = LookVariant.classic.rawValue
        return true
    }
}

/// Zeile einer Liste ohne Kasten, 50 hoch: links der Name, rechts leise ein Wert und ein Zeichen.
struct KWListLabel: View {
    let title: String
    var value = ""
    var symbol: String? = "chevron.right"

    var body: some View {
        HStack(spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    Text(title).fixedSize()
                    Spacer(minLength: 0)
                    Text(value).foregroundStyle(KWStyle.mute).fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).minimumScaleFactor(0.7)
                    if !value.isEmpty { Text(value).foregroundStyle(KWStyle.mute) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .fixedSize(horizontal: false, vertical: true)
            if let symbol {
                Image(systemName: symbol).font(.system(size: 13, weight: .semibold)).foregroundStyle(KWStyle.mute).accessibilityHidden(true)
            }
        }
        .font(KWStyle.body(17))
        .multilineTextAlignment(.leading)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Zeile, die etwas auslöst.
struct KWListRow: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { KWListLabel(title: title) }.buttonStyle(.plain).foregroundStyle(KWStyle.fg)
    }
}

/// Unterseite des Profils.
private struct ProfilePage<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(KWStyle.fg)
                .padding(.horizontal, KWStyle.side)
                .padding(.vertical, 12)
        }
        .kwScreen()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ProfileText: View {
    let text: String

    var body: some View {
        Text(text).font(KWStyle.body(17)).fixedSize(horizontal: false, vertical: true)
    }
}

/// Was mit Fotos und Daten geschieht, mit dem Weg, die Zustimmung zurückzunehmen.
struct PrivacyPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        let service = core.config.aiService
        ProfilePage(title: T("profile.privacy")) {
            Text(coreText("settings.privacy.title")).font(KWStyle.head(22, relativeTo: .title2))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ProfileText(text: coreText("settings.privacy.body", service.name)).padding(.top, 10).padding(.bottom, 20)
            KWHairline()
            if core.hasAIConsent {
                KWListRow(title: coreText("settings.consent.withdraw", service.name)) { core.withdrawAIConsent() }
            } else {
                Text(coreText("settings.consent.none", service.name))
                    .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 14)
            }
            KWHairline()
            KWListRow(title: coreText("consent.privacyOf", service.name)) { openURL(service.privacy) }
            KWHairline()
            KWListRow(title: coreText("consent.privacyOf", core.config.displayName)) { openURL(core.config.legal.privacy) }
        }
    }
}

/// Wege zurück zum Anfang der App.
enum Intro {
    /// Wert von „core.stage“, ab dem der Kern die App zeigt.
    static let done = 2

    /// Die beiden Fragen zur Sammlung, ohne Begrüßung.
    static func redoQuestions(_ defaults: UserDefaults = .standard) { defaults.set(0, forKey: "core.stage") }

    /// Begrüßung noch einmal.
    static func restart(_ defaults: UserDefaults = .standard) {
        defaults.set(false, forKey: WelcomePage.seenKey)
        defaults.set(0, forKey: "core.stage")
    }
}

/// Hilfe, Abo wiederherstellen und kündigen, iPhone-Einstellungen, Begrüßung.
struct HelpPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var isRestoring = false
    @State private var answer: RestoreAnswer?

    var body: some View {
        ProfilePage(title: coreText("settings.support")) {
            if let support = core.config.legal.support {
                KWListRow(title: T("profile.support")) { openURL(support) }
                KWHairline()
            }
            KWListRow(title: coreText("paywall.restore"), action: restore).disabled(isRestoring)
            KWHairline()
            KWListRow(title: coreText("settings.language")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            KWHairline()
            // Beides lässt die Sammlung unberührt; bisherige Antworten sind vorausgewählt.
            KWListRow(title: T("profile.redo")) { Intro.redoQuestions() }
            KWHairline()
            KWListRow(title: coreText("settings.restartIntro")) { Intro.restart() }
            KWHairline()
            Text(coreText(core.purchases.isPremium ? "settings.cancel.help" : "settings.cancel.helpFree"))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
        }
        .alert(answer?.title ?? "", isPresented: Binding(get: { answer != nil }, set: { if !$0 { answer = nil } }), presenting: answer) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            if outcome == .restored { Haptics.success() }
            answer = RestoreAnswer.of(outcome)
        }
    }
}

struct LegalPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        ProfilePage(title: coreText("settings.legal")) {
            KWListRow(title: coreText("paywall.terms")) { openURL(core.config.legal.terms) }
            KWHairline()
            KWListRow(title: T("profile.privacy")) { openURL(core.config.legal.privacy) }
            KWHairline()
            Text(T("profile.independent"))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
        }
    }
}

/// Woher die Preise kommen und was dafür übertragen wird.
struct SourcesPage: View {
    var body: some View {
        ProfilePage(title: T("profile.sources")) {
            ProfileText(text: T("profile.sources.body"))
            Text(T("profile.independent"))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 20)
        }
    }
}

/// Alles löschen, was die App gespeichert hat.
@MainActor
enum AppData {
    static let settingKeys = [AppLang.key, "AppleLanguages", ItemKind.storageKey, "kartenwert.sort", "kartenwert.binderLayout", "kartenwert.gradingCost",
                              PriceLookupView.germanKey, LookVariant.storageKey]

    /// `false`: Es ging nicht. Dann ist alles noch da, auch die Einstellungen.
    @discardableResult
    static func deleteAll(context: ModelContext, defaults: UserDefaults = .standard, save: SaveTrouble.Save = SaveTrouble.standard) -> Bool {
        // Einzeln statt in einem Rutsch: So verschwinden auch die ausgelagerten Fotos, und offene Listen merken es.
        do {
            for card in try context.fetch(FetchDescriptor<CollectedCard>()) { context.delete(card) }
            for coin in try context.fetch(FetchDescriptor<CollectedCoin>()) { context.delete(coin) }
            try save(context)
        } catch {
            context.rollback()
            SaveTrouble.tell()
            return false
        }
        RemovedPiece.shared.forget()
        settingKeys.forEach { defaults.removeObject(forKey: $0) }
        CollectionExport.removeFiles()
        return true
    }
}

/// Stand des Abos in einer Zeile: das Datum, auf das es ankommt, ohne Abo die Gratis-Bestimmungen.
struct SubscriptionReceipt: View {
    @Environment(CoreServices.self) private var core
    @State private var info: ReceiptInfo?

    struct ReceiptInfo: Equatable {
        var productID: String
        /// Ende des laufenden Zeitraums.
        var periodEnd: Date?
        var isTrial: Bool
        /// `nil` = Apple hat dazu nichts gesagt; dann behauptet die App keine Abbuchung.
        var willRenew: Bool?

        /// Beschriftung des Datums.
        var dateKey: String {
            switch willRenew {
            case true?: return isTrial ? "receipt.firstPayment" : "receipt.next"
            case false?: return "receipt.ends"
            case nil: return "receipt.until"
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(line)
            if !plan.isEmpty { Text(plan) }
        }
        .font(KWStyle.body(15, relativeTo: .subheadline))
        .foregroundStyle(KWStyle.mute)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
        .task(id: core.purchases.isPremium) { await load() }
    }

    private var line: String {
        #if DEBUG
        if let date = ScreenshotSupport.samplePayment { return T("receipt.next", longDateText(date)) }
        #endif
        if core.purchases.isPremium {
            guard let info, let end = info.periodEnd else { return T("receipt.premium") }
            return T(info.dateKey, longDateText(end))
        }
        if core.purchases.developerUnlock { return coreText("settings.devActive") }
        let left = core.gate.freeScansLeft
        return left > 0 ? TN("start.free", left) : T("start.free.none")
    }

    /// „Jahresabo, 29,99 €“, sobald Apple beides genannt hat.
    private var plan: String {
        guard core.purchases.isPremium, let info else { return "" }
        let isYearly = info.productID == core.purchases.config.yearlyID
        let price = (isYearly ? core.purchases.yearly : core.purchases.monthly)?.textPrice ?? ""
        return [T(isYearly ? "receipt.yearly" : "receipt.monthly"), price].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Liest das laufende Abo aus StoreKit: Produkt, Ende des Zeitraums, Probezeitraum ja/nein, verlängert sich ja/nein.
    @MainActor
    private func load() async {
        var found: ReceiptInfo?
        let subscriptionIDs = [core.purchases.config.yearlyID, core.purchases.config.monthlyID].compactMap { $0 }
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = result, transaction.revocationDate == nil,
                  subscriptionIDs.contains(transaction.productID) else { continue }
            found = ReceiptInfo(
                productID: transaction.productID,
                periodEnd: transaction.expirationDate,
                isTrial: Self.isTrial(transaction),
                willRenew: nil
            )
        }
        if let current = found {
            let product = core.purchases.products.first { $0.id == current.productID }
            let statuses = (try? await product?.subscription?.status) ?? []
            for status in statuses {
                guard case .verified(let renewal) = status.renewalInfo, renewal.currentProductID == current.productID else { continue }
                found?.willRenew = renewal.willAutoRenew
            }
        }
        info = found
    }

    /// Probezeitraum: die laufende Transaktion ist das Einführungsangebot.
    private static func isTrial(_ transaction: StoreKit.Transaction) -> Bool {
        transaction.offerType == .introductory
    }
}
