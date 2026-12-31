import SwiftUI
import UIKit
import PhotoCore
import StoreKit

/// Unterseite von „Ich“.
enum MeRoute: Hashable {
    case about
}

/// Ich: was seit Beginn gelöscht wurde, als Balken je Monat, das Gratis-Konto und wenige Zeilen. Abo, Datenschutz, Hilfe
/// und Löschen aller Daten stehen auf der Seite dahinter.
struct MeView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(LichtLanguage.key) private var language = ""
    @AppStorage(LibraryStore.reminderKey) private var reminderOn = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var reminder = ReminderSwitch()
    @Binding var path: [MeRoute]

    var body: some View {
        NavigationStack(path: $path) {
            LPage(title: T("tab.me"), hasMenu: true) {
                deleted
                account.padding(.top, 16)
                settings.padding(.top, 10)
            }
            .shotReady(.page("me"))
            .hiddenWithItsPage()
            .navigationDestination(for: MeRoute.self) { _ in AboutPage().shotReady(.page("about")) }
            // Die Seite bleibt beim Wechseln stehen, darum hängt beides daran, dass sie zu sehen ist (Nachprüfung 28.12.2026, S1).
            .task(id: isShown) { if isShown { await core.purchases.loadProducts() } }
            // Der Schalter zeigt nur „ein“, wenn die Erinnerung wirklich geplant ist und erscheinen darf.
            .task(id: isShown) {
                if isShown, !store.isDemo {
                    await reminder.check(isOn: reminderOn, show: { reminderOn = $0 }, isActive: { await LibraryStore.reminderIsActive() })
                }
            }
        }
    }

    private var isShown: Bool { Self.isShown(tab: store.tab, phase: scenePhase) }

    /// Wird bei jedem Wechsel auf „Ich“ und bei jeder Rückkehr in die App neu wahr.
    static func isShown(tab: String, phase: ScenePhase) -> Bool { tab == "me" && phase == .active }

    // MARK: Gelöscht seit Beginn

    @ViewBuilder private var deleted: some View {
        if let first = store.ledger.firstMonth, let date = Ledger.date(ofMonth: first) {
            BigNumber(bytes: store.ledger.totalFreed, isEstimate: store.ledger.totalIsEstimate, size: 64).padding(.top, 2)
            Text(T("me.since", Fmt.since(date))).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
            MonthField(months: store.ledger.past(6)).padding(.top, 8)
        } else {
            Text(T("me.since.none")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
        }
    }

    // MARK: Gratis-Konto

    @ViewBuilder private var account: some View {
        if core.purchases.hasAccess {
            LineRow(title: T("paywall.headline"), value: T("me.unlimited"), strongTitle: true)
            ThinRule()
        } else {
            let left = store.freeLeft
            LineRow(title: T("me.left", Fmt.month(LichtClock.now)), value: T("count.of", left, FreeAllowance.limit), strongValue: true, minHeight: 36)
            // Gefüllt ist, was noch frei ist: dieselbe Zahl wie in der Zeile darüber.
            ShareBar(fraction: Double(left) / Double(FreeAllowance.limit)).padding(.top, 4).padding(.bottom, 14)
            ThinRule()
            row(T("me.plus"), value: Offer(core).year, strong: true, tint: LStyle.link) { core.isPaywallPresented = true }
        }
    }

    // MARK: Zeilen

    private func row(_ title: String, value: String? = nil, strong: Bool = false, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) { LineRow(title: title, value: value, strongTitle: strong, tint: tint, opens: true) }.buttonStyle(.plain)
            ThinRule()
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 0) {
            Menu {
                Picker(T("me.language"), selection: $language) {
                    Text(T("me.language.system")).tag("")
                    ForEach(LichtLanguage.codes, id: \.self) { Text(LichtLanguage.nativeName($0)).tag($0) }
                }
            } label: {
                LineRow(title: T("me.language"), value: language.isEmpty ? T("me.language.system") : LichtLanguage.nativeName(language), opens: true)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("me.language")
            ThinRule()
            Toggle(isOn: Binding(get: { reminderOn }, set: setReminder)) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("me.reminder")).lFont(.body).foregroundStyle(LStyle.fg)
                    if reminder.denied { Text(T("me.reminder.denied")).lFont(.small).foregroundStyle(LStyle.mute) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .tint(LStyle.ac)
            // Der Schalter zeichnet 2 Punkt breiter, als er misst; so schließt er mit der Linie ab.
            .padding(.trailing, 2)
            .padding(.vertical, 5)
            .frame(minHeight: 49)
            ThinRule()
            row(T("me.access"), value: accessText) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            Button { path.append(.about) } label: { LineRow(title: T("me.about"), opens: true) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("me.about")
            if LookVariant.isTestBuild {
                ThinRule()
                lookMenu
            }
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookMenu: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            LineRow(title: T("look.title"), value: (LookVariant(rawValue: lookRaw) ?? .classic).title, opens: true)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("me.look")
    }

    private func setReminder(_ on: Bool) {
        // Gleich umlegen, der Rest braucht einen Moment.
        reminderOn = on
        Task {
            await reminder.set(on, show: { reminderOn = $0 }, plan: {
                await LibraryStore.setMonthlyReminder($0, title: T("reminder.title"), body: T("reminder.body"))
            })
        }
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

/// Gelöschtes je Monat als Balken im selben Maßstab: Name, Balken, Betrag; der laufende in Schwarz. Bei Bedienhilfen-Schrift als Zeilen.
private struct MonthField: View {
    let months: [Ledger.Past]
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var nameWidth: CGFloat = 46
    @ScaledMetric(relativeTo: .subheadline) private var sumWidth: CGFloat = 74

    var body: some View {
        let shown = Array(months.suffix(6))
        if typeSize.isAccessibilitySize {
            VStack(spacing: 0) {
                ForEach(shown) { month in
                    LineRow(title: Fmt.month(month.date), value: amount(month))
                    ThinRule()
                }
            }
        } else {
            VStack(spacing: 0) { ForEach(shown) { row($0, in: shown) } }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(shown.map { Fmt.month($0.date) + " " + amount($0) }.joined(separator: ", "))
        }
    }

    private func amount(_ month: Ledger.Past) -> String { Fmt.size(ByteSum(bytes: month.freed, isEstimate: month.isEstimate)) }

    private func row(_ month: Ledger.Past, in shown: [Ledger.Past]) -> some View {
        let isCurrent = FreeAllowance.monthKey(month.date) == FreeAllowance.monthKey(LichtClock.now)
        return HStack(spacing: 10) {
            Text(Fmt.monthShort(month.date)).lFont(isCurrent ? .smallStrong : .small).foregroundStyle(LStyle.fg)
                .frame(width: nameWidth, alignment: .leading)
            GeometryReader { geo in
                let lengths = SpaceLayout.lengths(shown.map(\.freed), width: geo.size.width)
                let place = shown.firstIndex { $0.id == month.id } ?? 0
                RoundedRectangle(cornerRadius: 3, style: .continuous).fill(isCurrent ? LStyle.fg : LStyle.ring.opacity(0.55))
                    .frame(width: lengths[place], height: 14)
                    .frame(maxHeight: .infinity)
            }
            Text(amount(month)).lFont(isCurrent ? .smallStrong : .small).foregroundStyle(LStyle.fg)
                .frame(minWidth: sumWidth, alignment: .trailing)
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        .frame(height: shown.count > 4 ? 30 : 36)
    }
}

/// Abo ansehen, kündigen, wiederherstellen, Datenschutz, Hilfe und am Ende „Alle Daten löschen“.
private struct AboutPage: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @State private var showsManage = false
    @State private var isRestoring = false
    @State private var note: RestoreNote?
    @State private var asksDelete = false
    @State private var asksKept = false
    @State private var versionTaps = 0

    var body: some View {
        LPage(title: T("me.about"), head: .sub) {
            subscription
            privacy.padding(.top, 28)
            help.padding(.top, 28)
            Button { asksDelete = true } label: { LineRow(title: CoreText.current("settings.delete"), tint: LStyle.danger) }
                .buttonStyle(.plain)
                .padding(.top, 28)
            version
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .saldoDialog(Binding(get: { note != nil }, set: { if !$0 { note = nil } }), title: note?.title ?? "", message: note?.message ?? "")
        .saldoDialog($asksDelete, title: CoreText.current("settings.delete.confirmTitle"), message: CoreText.current("settings.delete.message"),
                     choices: [
                        DialogChoice(title: CoreText.current("settings.delete.confirm"), kind: .danger) { deleteAll() },
                        DialogChoice(title: T("action.cancel"), kind: .soft)
                     ])
        .saldoDialog($asksKept, title: T("me.kept.ask"), message: T("me.kept.body", store.keptCount), choices: [
            DialogChoice(title: T("me.kept.yes")) { store.forgetKept() },
            DialogChoice(title: T("action.cancel"), kind: .soft)
        ])
        #if DEBUG
        .onAppear {
            if UserDefaults.standard.bool(forKey: "shotDeleteAsk") { asksDelete = true }
            if ScreenshotSupport.opens("kept") { asksKept = true }
            if ScreenshotSupport.opens("restore") { note = RestoreNote(.notFound) }
        }
        #endif
    }

    private func row(_ title: String, value: String? = nil, isBusy: Bool = false, action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) { LineRow(title: title, value: value, opens: true, isBusy: isBusy) }.buttonStyle(.plain)
            ThinRule()
        }
    }

    private var subscription: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHead(title: CoreText.current("settings.subscription"), value: T(core.purchases.isPremium ? "me.plan.on" : "me.plan.none")).padding(.top, 12)
            Hint(CoreText.current(core.purchases.isPremium ? "settings.cancel.help" : "settings.cancel.helpFree")).padding(.top, 4).padding(.bottom, 8)
            if !core.purchases.hasAccess { row(T("me.plus"), value: Offer(core).year) { core.isPaywallPresented = true } }
            row(CoreText.current("settings.cancel")) { showsManage = true }
            row(CoreText.current("paywall.restore"), isBusy: isRestoring, action: restore).disabled(isRestoring)
            if core.purchases.developerUnlock, !core.purchases.isPremium {
                row(CoreText.current("settings.devOff")) { core.purchases.setDeveloperUnlock(false) }
            }
        }
    }

    private var privacy: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHead(title: CoreText.current("settings.privacy.title"))
            Hint(String(format: CoreText.current("settings.privacy.body"), AppRecipe.onDevice.name)).padding(.top, 4).padding(.bottom, 8)
            row(T("me.privacyPage")) { openURL(core.config.legal.privacy) }
        }
    }

    private var help: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHead(title: T("me.help"))
            Hint(T("help.pull") + " " + T("help.estimate")).padding(.top, 4).padding(.bottom, 8)
            if let support = core.config.legal.support { row(CoreText.current("settings.support")) { openURL(support) } }
            row(T("me.terms")) { openURL(core.config.legal.terms) }
            row(CoreText.current("settings.restartIntro")) { UserDefaults.standard.set(IntroStage.questions, forKey: IntroStage.key) }
            if store.keptCount > 0 { row(T("me.kept", store.keptCount), value: T("me.kept.reset")) { asksKept = true } }
        }
    }

    /// Version; siebenmal tippen schaltet in Testfassungen den Testzugang um (wie im Kern).
    private var version: some View {
        let info = Bundle.main.infoDictionary
        let text = "\(info?["CFBundleShortVersionString"] as? String ?? "1.0") (\(info?["CFBundleVersion"] as? String ?? "1"))"
        return Text("FotoSaldo, " + String(format: CoreText.current("settings.version"), text)).lFont(.small).foregroundStyle(LStyle.mute)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture {
                versionTaps += 1
                guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                versionTaps = 0
                core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            }
            .padding(.top, 10)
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

    private func deleteAll() {
        Task {
            // Erst das Blatt schließen, dann beginnt die App von vorn.
            try? await Task.sleep(nanoseconds: 500_000_000)
            store.resetLocalData()
            core.resetOnboarding()
        }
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
    /// „19,99 € im Jahr“
    let year: String?

    @MainActor init(_ core: CoreServices) {
        guard let yearly = core.purchases.yearly else {
            #if DEBUG
            // Bildschirmfotos ohne Preise von Apple: derselbe Beispielpreis wie auf der Bezahlseite.
            if DemoLibrary.isOn, let sample = PaywallOffer.samples(core.config.subscriptions).first {
                line = T("offer.trial", sample.trialDays, sample.price)
                year = T("offer.year", sample.price)
                return
            }
            #endif
            line = nil
            year = nil
            return
        }
        let days = core.purchases.trialDays(for: yearly)
        year = T("offer.year", yearly.textPrice)
        line = days > 0 ? T("offer.trial", days, yearly.textPrice) : T("offer.year", yearly.textPrice)
    }
}

/// Ruhiges Blatt, wenn die Gratis-Grenze erreicht ist, so hoch wie sein Inhalt: Durchsehen bleibt gratis, Löschen wieder am
/// Monatsersten, ein Teil sofort oder alles mit FotoSaldo Voll.
struct LimitSheet: View {
    @Environment(LibraryStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @State private var showPaywall = false
    @State private var height: CGFloat = 340

    private var reset: Date { FreeAllowance.nextReset(after: LichtClock.now) }

    var body: some View {
        let canPart = store.freeLeft > 0 && store.pending != nil
        let month = Fmt.month(LichtClock.now), day = Fmt.dayMonthShort(reset)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(canPart ? T("limit.title.partial", store.pending?.items.count ?? 0, store.freeLeft)
                     : T("limit.title", FreeAllowance.limit - store.freeLeft, FreeAllowance.limit))
                    .lFont(.title).foregroundStyle(LStyle.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(canPart ? T("limit.body.partial", month, store.freeLeft, day)
                     : T("limit.body", month, FreeAllowance.limit - store.freeLeft, day))
                    .lFont(.body).foregroundStyle(LStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8).padding(.bottom, 24)
                buttons(canPart, day)
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.top, 32)
            .padding(.bottom, 12)
            .background { HeightReader { height = $0 } }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(LStyle.bg)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        // Nach dem Kauf erst die Bezahlseite ganz schließen, dann dieses Blatt.
        .fullScreenCover(isPresented: $showPaywall, onDismiss: { store.limitLifted(hasAccess: core.purchases.hasAccess) }) {
            SaldoPaywall { showPaywall = false }
                .environment(store)
                .environment(core)
        }
        .onChange(of: core.purchases.hasAccess) { _, hasAccess in
            if !showPaywall { store.limitLifted(hasAccess: hasAccess) }
        }
        .task { await core.purchases.loadProducts() }
    }

    private func buttons(_ canPart: Bool, _ day: String) -> some View {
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
                    HStack(spacing: 9) {
                        Image(systemName: "trash").accessibilityHidden(true)
                        Text(T("limit.partial", store.freeLeft))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(LButtonStyle(kind: .delete))
                .accessibilityIdentifier("limit.partial")
            }
            Button { showPaywall = true } label: {
                VStack(spacing: 0) {
                    Text(T("limit.full"))
                    if let price = Offer(core).line { Text(price).lFont(.small) }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(LButtonStyle(kind: canPart ? .soft : .filled))
            Button { dismiss() } label: {
                Text(T("limit.later", day)).lFont(.strong).foregroundStyle(LStyle.link).multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
