import SwiftUI
import UIKit
import PhotoCore
import StoreKit

/// Ich, als Auszug im gleichen Raster wie die anderen Seiten: oben das Gratis-Konto des Monats (150, schon gelöscht, noch gratis), darunter
/// drei kurze Gruppen. Abo und Datenschutz haben eigene Seiten. Enthält alles aus `CoreSettingsView` des Kerns, was für diese App gilt.
struct MeView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @AppStorage(LichtLanguage.key) private var language = ""
    @AppStorage(LibraryStore.reminderKey) private var reminderOn = false
    @State private var reminderDenied = false
    @State private var asksDelete = false
    @State private var asksKept = false
    @State private var versionTaps = 0

    var body: some View {
        NavigationStack {
            StatementPage(title: T("tab.me")) {
                Text(sinceText).textRole(.note).foregroundStyle(LStyle.mute)
                account.padding(.top, 14)
                settings
                more
                deletion
                version
            }
            .task { await core.purchases.loadProducts() }
            // Der Schalter zeigt nur „ein“, wenn die Erinnerung wirklich geplant ist und erscheinen darf.
            .task { if reminderOn, !(await LibraryStore.reminderIsActive()) { reminderOn = false } }
            .saldoDialog($asksDelete, title: CoreText.current("settings.delete.confirmTitle"), message: CoreText.current("settings.delete.message"),
                         choices: [
                            DialogChoice(title: CoreText.current("settings.delete.confirm"), kind: .danger) { deleteAll() },
                            DialogChoice(title: T("action.cancel"), kind: .outline)
                         ])
            .saldoDialog($asksKept, title: T("me.kept.ask"), message: T("me.kept.body", store.keptCount), choices: [
                DialogChoice(title: T("me.kept.yes")) { store.forgetKept() },
                DialogChoice(title: T("action.cancel"), kind: .outline)
            ])
            #if DEBUG
            .onAppear { if UserDefaults.standard.bool(forKey: "shotDeleteAsk") { asksDelete = true } }
            #endif
        }
    }

    private func deleteAll() {
        Task {
            // Erst das Blatt schließen, dann beginnt die App von vorn.
            try? await Task.sleep(nanoseconds: 500_000_000)
            store.resetLocalData()
            core.resetOnboarding()
        }
    }

    // MARK: Gratis-Konto

    /// „Gratis im Dezember 150 · schon gelöscht −38 · noch gratis 112“, darunter der eine Weg zum Abo.
    @ViewBuilder private var account: some View {
        if core.purchases.hasAccess {
            LedgerRow(title: T("paywall.headline"), value: T("me.unlimited"), minHeight: 40)
        } else {
            let left = store.freeLeft
            VStack(spacing: 0) {
                LedgerRow(title: T("me.free", Fmt.month(.now)), value: Fmt.number(FreeAllowance.limit), minHeight: 42)
                LedgerRow(title: T("me.used"), value: "−" + Fmt.number(FreeAllowance.limit - left), minHeight: 42)
                DashRule().padding(.vertical, 8)
                TotalRow(title: T("me.left"), value: Fmt.number(left), note: T("me.free.short"))
            }
            link(T("me.plus"), value: Offer(core).line, tint: LStyle.link) { core.isPaywallPresented = true }.padding(.top, 10)
        }
    }

    // MARK: Zeilen

    private func head(_ title: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            DashRule()
            SectionHead(title: title)
        }
        .padding(.top, 10)
        .padding(.bottom, 2)
    }

    private func link(_ title: String, value: String? = nil, tint: Color = LStyle.fg, action: @escaping () -> Void) -> some View {
        Button(action: action) { SettingRow(title: title, value: value, tint: tint) }.buttonStyle(.plain)
    }

    @ViewBuilder private var settings: some View {
        head(T("me.settings"))
        Menu {
            Picker(T("me.language"), selection: $language) {
                Text(T("me.language.system")).tag("")
                ForEach(LichtLanguage.codes, id: \.self) { Text(LichtLanguage.nativeName($0)).tag($0) }
            }
        } label: {
            SettingRow(title: T("me.language"), value: language.isEmpty ? T("me.language.system") : LichtLanguage.nativeName(language))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("me.language")
        Toggle(isOn: Binding(get: { reminderOn }, set: setReminder)) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("me.reminder")).textRole(.body).foregroundStyle(LStyle.fg)
                Text(reminderDenied ? T("me.reminder.denied") : T("me.reminder.when")).textRole(.note).foregroundStyle(LStyle.mute)
            }
        }
        .tint(LStyle.acFill)
        .frame(minHeight: 52)
        link(T("me.access"), value: accessText) { visit(UIApplication.openSettingsURLString) }
        if store.keptCount > 0 {
            link(T("me.kept", store.keptCount), value: T("me.kept.reset")) { asksKept = true }
        }
    }

    /// Abo, Datenschutz und Hilfe als Türen; die langen Texte stehen dahinter.
    @ViewBuilder private var more: some View {
        DashRule().padding(.vertical, 8)
        NavigationLink { SubscriptionPage() } label: {
            SettingRow(title: CoreText.current("settings.subscription"), value: T(core.purchases.isPremium ? "me.plan.on" : "me.plan.none"))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("me.plan")
        NavigationLink { PrivacyPage() } label: { SettingRow(title: CoreText.current("settings.privacy")) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("me.privacy")
        if let support = core.config.legal.support {
            link(CoreText.current("settings.support")) { openURL(support) }
        }
        link(T("me.terms")) { openURL(core.config.legal.terms) }
        link(CoreText.current("settings.restartIntro")) { UserDefaults.standard.set(IntroStage.questions, forKey: IntroStage.key) }
    }

    /// Abgesetzt und rot, ohne Pfeil: Hier öffnet sich nichts, hier wird gefragt.
    private var deletion: some View {
        VStack(alignment: .leading, spacing: 0) {
            DashRule().padding(.vertical, 8)
            Button { asksDelete = true } label: {
                Text(CoreText.current("settings.delete")).textRole(.body).foregroundStyle(LStyle.danger)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Version; siebenmal tippen schaltet in Testfassungen den Testzugang um (wie im Kern).
    private var version: some View {
        let info = Bundle.main.infoDictionary
        let text = "\(info?["CFBundleShortVersionString"] as? String ?? "1.0") (\(info?["CFBundleVersion"] as? String ?? "1"))"
        return Text("FotoSaldo · " + String(format: CoreText.current("settings.version"), text)).textRole(.note).foregroundStyle(LStyle.mute)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
            .onTapGesture {
                versionTaps += 1
                guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                versionTaps = 0
                core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            }
            .padding(.top, 6)
    }

    // MARK: Hilfen

    private func visit(_ address: String) {
        if let url = URL(string: address) { openURL(url) }
    }

    private func setReminder(_ on: Bool) {
        reminderOn = on
        Task {
            let ok = await LibraryStore.setMonthlyReminder(on, title: T("reminder.title"), body: T("reminder.body"))
            reminderDenied = !ok
            if !ok { reminderOn = false }
        }
    }

    private var sinceText: String {
        guard let first = store.ledger.firstMonth, let date = Ledger.date(ofMonth: first) else { return T("me.since.none") }
        return T("me.since", Fmt.size(ByteSum(bytes: store.ledger.totalFreed, isEstimate: store.ledger.totalIsEstimate)), Fmt.month(date))
    }

    private var accessText: String {
        switch store.access {
        case .full: return T("me.access.full")
        case .limited: return T("me.access.limited")
        case .denied: return T("me.access.denied")
        case .notAsked: return T("me.access.notAsked")
        }
    }
}

/// Abo ansehen, kündigen, wiederherstellen.
private struct SubscriptionPage: View {
    @Environment(CoreServices.self) private var core
    @State private var showsManage = false
    @State private var isRestoring = false
    @State private var note: RestoreNote?

    var body: some View {
        StatementPage(title: CoreText.current("settings.subscription")) {
            LedgerRow(title: T("paywall.headline"), value: T(core.purchases.isPremium ? "me.plan.on" : "me.plan.none"), strong: true)
            if !core.purchases.hasAccess {
                row(T("me.plus"), value: Offer(core).line) { core.isPaywallPresented = true }
            }
            DashRule().padding(.vertical, 8)
            row(CoreText.current("settings.cancel")) { showsManage = true }
            Button(action: restore) { SettingRow(title: CoreText.current("paywall.restore"), isBusy: isRestoring) }
                .buttonStyle(.plain)
                .disabled(isRestoring)
            if core.purchases.developerUnlock, !core.purchases.isPremium {
                row(CoreText.current("settings.devOff")) { core.purchases.setDeveloperUnlock(false) }
            }
            Text(CoreText.current(core.purchases.isPremium ? "settings.cancel.help" : "settings.cancel.helpFree"))
                .textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .saldoDialog(Binding(get: { note != nil }, set: { if !$0 { note = nil } }), title: note?.title ?? "", message: note?.message ?? "")
    }

    private func row(_ title: String, value: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) { SettingRow(title: title, value: value) }.buttonStyle(.plain)
    }

    /// Jeder Ausgang bekommt eine Antwort, nur „Abbrechen“ nicht: Das war Absicht.
    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task {
            note = RestoreNote(await core.purchases.restorePurchases())
            isRestoring = false
        }
    }
}

/// Was auf dem iPhone bleibt, mit Verweis auf die ganze Datenschutzseite.
private struct PrivacyPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        StatementPage(title: CoreText.current("settings.privacy")) {
            Text(CoreText.current("settings.privacy.title")).textRole(.bodyStrong).foregroundStyle(LStyle.fg).padding(.top, 8)
                .fixedSize(horizontal: false, vertical: true)
            Text(String(format: CoreText.current("settings.privacy.body"), AppRecipe.onDevice.name)).textRole(.body).foregroundStyle(LStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6).padding(.bottom, 14)
            DashRule()
            Button { openURL(core.config.legal.privacy) } label: { SettingRow(title: T("me.privacyPage")) }.buttonStyle(.plain)
        }
    }
}

/// Zeile zum Öffnen oder Einstellen: Name links, Stand rechts, ohne Führungslinie, denn hier steht kein Betrag.
private struct SettingRow: View {
    let title: String
    var value: String? = nil
    /// Läuft gerade: statt des Pfeils dreht sich das Wartezeichen.
    var isBusy = false
    var tint: Color = LStyle.fg
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 8) {
            // Bei Bedienhilfen-Schrift steht der Stand unter dem Namen.
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) { name; state }.padding(.vertical, 6)
                Spacer(minLength: 0)
            } else {
                name
                Spacer(minLength: 8)
                state.multilineTextAlignment(.trailing)
            }
            if isBusy {
                ProgressView().controlSize(.small)
            } else {
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(LStyle.chevron).accessibilityHidden(true)
            }
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }

    private var name: some View {
        Text(title).textRole(.body).foregroundStyle(tint).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var state: some View {
        if let value { Text(value).textRole(.body).foregroundStyle(LStyle.sub).fixedSize(horizontal: false, vertical: true) }
    }
}

/// Antwort auf „Wiederherstellen“.
struct RestoreNote: Equatable {
    let title: String
    let message: String

    init(title: String, message: String) {
        self.title = title
        self.message = message
    }

    init?(_ outcome: Purchases.RestoreOutcome) {
        switch outcome {
        case .cancelled: return nil
        case .restored:
            title = T("paywall.headline")
            message = CoreText.current("settings.premiumActive")
        case .notFound:
            title = CoreText.current("paywall.restore.none.title")
            message = CoreText.current("paywall.restore.none.message")
        case .unreachable:
            title = T("me.restore.offline.title")
            message = CoreText.current("paywall.restore.unreachable")
        }
    }
}

/// Angebot in einem Satz, nur aus dem, was Apple geliefert hat: kein Beispielpreis, „gratis testen“ nur bei Anspruch.
struct Offer {
    let line: String?

    @MainActor init(_ core: CoreServices) {
        guard let yearly = core.purchases.yearly else { line = nil; return }
        let days = core.purchases.trialDays(for: yearly)
        line = days > 0 ? T("offer.trial", days, yearly.displayPrice) : T("offer.year", yearly.displayPrice)
    }
}

/// Ruhiges Blatt, wenn die Gratis-Grenze erreicht ist, so hoch wie sein Inhalt: Durchsehen bleibt gratis, Löschen wieder am
/// Monatsersten, ein Teil sofort oder alles mit FotoSaldo Voll. Kauf über die Bezahlseite des Kerns.
struct LimitSheet: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @State private var showPaywall = false
    @State private var height: CGFloat = 340

    private var reset: Date { FreeAllowance.nextReset(after: .now) }

    var body: some View {
        let canPart = store.freeLeft > 0 && store.pending != nil
        ScrollView {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(canPart ? T("limit.title.partial", store.pending?.items.count ?? 0, store.freeLeft)
                         : T("limit.title", FreeAllowance.limit - store.freeLeft, FreeAllowance.limit))
                        .lFont(.head(28)).foregroundStyle(LStyle.fg)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(canPart ? T("limit.body.partial", Fmt.month(.now), store.freeLeft, Fmt.dayMonthShort(reset))
                         : T("limit.body", Fmt.month(.now), FreeAllowance.limit - store.freeLeft, Fmt.dayMonthShort(reset)))
                        .textRole(.body).foregroundStyle(LStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 32)
                .padding(.bottom, 20)
                .background(LStyle.card.padding(.top, -600))
                TearEdge()
                VStack(spacing: 10) {
                    if canPart {
                        Button {
                            dismiss()
                            // Erst das Blatt schließen, dann fragt iOS nach.
                            Task {
                                try? await Task.sleep(nanoseconds: 600_000_000)
                                if await store.deletePendingWithinLimit() { core.notePositiveMoment() }
                            }
                        } label: {
                            Text(T("limit.partial", store.freeLeft)).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(LButtonStyle())
                        .accessibilityIdentifier("limit.partial")
                    }
                    Button { showPaywall = true } label: {
                        VStack(spacing: 2) {
                            Text(T("limit.full")).textRole(.bodyStrong).lineLimit(1).minimumScaleFactor(0.7)
                            if let price = Offer(core).line { Text(price).textRole(.note).lineLimit(1).minimumScaleFactor(0.7) }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(LButtonStyle(kind: canPart ? .outline : .filled))
                    Button { dismiss() } label: {
                        Text(T("limit.later", Fmt.dayMonthShort(reset))).textRole(.bodyStrong)
                            .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(LStyle.link)
                }
                .padding(.horizontal, LStyle.gutter)
                .padding(.top, 14)
                .padding(.bottom, 12)
            }
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { height = geo.size.height }
                        .onChange(of: geo.size.height) { _, new in height = new }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(LStyle.bg.ignoresSafeArea())
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showPaywall) {
            StatementPaywall { showPaywall = false }
                .environment(store)
                .environment(core)
        }
        .task { await core.purchases.loadProducts() }
    }
}
