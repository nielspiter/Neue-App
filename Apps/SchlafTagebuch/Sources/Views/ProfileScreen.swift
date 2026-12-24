import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“: Schlafprotokoll oben, dann Wecker, Abo, Sprache, Daten und Hilfe. Linien statt Karten, keine Symbole vor den Zeilen.
/// Eigene Seite statt `CoreSettingsView`, weil dessen Datenschutz-Teil eine Foto- und KI-Übertragung beschreibt, die es hier nicht gibt.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.enabledKey) private var enabled = true
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @AppStorage(AlarmSettings.soundKey) private var sound = AlarmSound.bells.rawValue
    @AppStorage(SleepPlan.needKey) private var need = 450
    @AppStorage(AlarmSettings.reminderKey) private var reminderOn = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(AppSprache.key) private var language = ""
    @State private var showAlarm = false
    @State private var showFacts = false
    @State private var protocolURL: URL?
    @State private var tableURL: URL?
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    @State private var level: SafetyLevel?
    /// Plan und Verlängerung des laufenden Abos, z. B. „Jährlich · verlängert sich am 23. Dezember 2027“.
    @State private var subscriptionLine: String?

    private var finished: [Night] { nights.filter { $0.wakeTime != nil } }

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("tab.me"))
                    protocolCard.padding(.top, 14)
                    alarmSection
                    subscriptionSection
                    languageSection
                    dataSection
                    Color.clear.frame(height: 1).id("ende")
                }
                .padding(.horizontal, Metrics.side)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .onAppear {
                // Nur für Bildschirmfotos: `-shotScroll bottom` zeigt das Ende der Seite.
                if UserDefaults.standard.string(forKey: "shotScroll") == "bottom" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { reader.scrollTo("ende", anchor: .bottom) }
                }
            }
        }
        .softBottom()
        .nachtBackground()
        .manageSubscriptionsSheet(isPresented: $showManage)
        .confirmationDialog(T("profile.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("profile.delete"), role: .destructive) { eraseAll() }
        }
        .alert(restoreMessage ?? "", isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
            Button(T("common.done")) { restoreMessage = nil }
        }
        .sheet(isPresented: $showAlarm) { AlarmSettingsSheet() }
        .sheet(isPresented: $showFacts, onDismiss: refresh) { AlarmFactsSheet() }
        .onAppear(perform: prepareFiles)
        .onChange(of: finished.count) { _, _ in prepareFiles() }
        .task { level = await SafetyLevel.current() }
        .task { if core.purchases.products.isEmpty { await core.purchases.loadProducts() } }
    }

    private func refresh() { Task { level = await SafetyLevel.current() } }

    // MARK: Abschnitte

    private var protocolCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("profile.pdf.kicker")).font(Typo.text(14)).foregroundStyle(Palette.muted)
            Text(T("profile.pdf.title")).font(Typo.title(21))
            Text(T("profile.pdf.footer")).font(Typo.text(15)).foregroundStyle(Palette.muted)
            Group {
                if finished.isEmpty {
                    Text(T("profile.pdf.empty")).foregroundStyle(Palette.ink)
                } else if core.purchases.hasAccess, let protocolURL {
                    ShareLink(item: protocolURL) { linkText(T("profile.pdf.share")) }
                } else {
                    Button { core.isPaywallPresented = true } label: { linkText(T("profile.pdf.locked")) }.buttonStyle(.plain)
                }
            }
            .font(Typo.text(16))
            .padding(.top, 6)
        }
        .fixedSize(horizontal: false, vertical: true)
        .nachtCard()
    }

    @ViewBuilder private var alarmSection: some View {
        header(T("profile.section.alarm"))
        row(T("profile.alarm"), value: enabled ? SleepMath.clockLabel(minutesOfDay: hour * 60 + minute) : T("window.off.short")) { showAlarm = true }
        row(T("settings.window"), value: window == 0 ? T("window.off.short") : T("window.minutes", window)) { showAlarm = true }
        row(T("settings.sound"), value: (AlarmSound(rawValue: sound) ?? .bells).title) { showAlarm = true }
        row(T("profile.snooze"), value: T("profile.snooze.value", snooze)) { showAlarm = true }
        row(T("facts.title"), value: safetyValue) { showFacts = true }
        choiceRow(T("profile.need")) {
            Picker(T("profile.need"), selection: $need) {
                ForEach(IntroView.needs, id: \.self) { Text(IntroView.needTitle($0)).tag($0) }
            }
        }
        ReminderToggle()
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    @ViewBuilder private var subscriptionSection: some View {
        header(T("profile.section.sub"))
        if core.purchases.isPremium {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("profile.sub.active")).font(Typo.text(17))
                if let subscriptionLine { Text(subscriptionLine).font(Typo.text(14)).foregroundStyle(Palette.muted) }
            }
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
            .task { await loadSubscriptionLine() }
        } else {
            row(T("profile.sub.get"), value: core.purchases.yearly.map { T("profile.sub.price", $0.displayPrice) }) { core.isPaywallPresented = true }
        }
        row(T("profile.sub.manage")) { showManage = true }
        row(T("profile.restore")) {
            Task {
                switch await core.purchases.restorePurchases() {
                case .restored: restoreMessage = T("profile.restore.ok")
                case .notFound: restoreMessage = T("profile.restore.none")
                case .unreachable: restoreMessage = T("profile.restore.unreachable")
                case .cancelled: break
                }
            }
        }
        footer(T("profile.sub.footer"))
    }

    @ViewBuilder private var languageSection: some View {
        header(T("profile.section.language"))
        choiceRow(T("profile.language.app")) {
            Picker(T("profile.section.language"), selection: $language) {
                Text(T("language.system")).tag("")
                ForEach(AppSprache.supported, id: \.self) { code in
                    Text(AppSprache.nativeName(code)).tag(code)
                }
            }
        }
        footer(T("profile.language.footer"))
    }

    @ViewBuilder private var dataSection: some View {
        header(T("profile.section.privacy"))
        if let tableURL, !finished.isEmpty {
            ShareLink(item: tableURL) { rowLabel(T("profile.csv"), value: nil) }
        }
        row(T("profile.privacy")) { openURL(core.config.legal.privacy) }
        row(T("profile.terms")) { openURL(core.config.legal.terms) }
        if let support = core.config.legal.support {
            row(T("profile.help")) { openURL(support) }
        }
        row(T("profile.delete")) { confirmDelete = true }
        footer(T("profile.private") + "\n\n" + T("profile.disclaimer"))
    }

    // MARK: Bausteine

    private var safetyValue: String {
        switch level {
        case .system: return T("safety.short.system")
        case .notification: return T("safety.short.notification")
        case .open, .missing: return T("safety.short.missing")
        default: return ""
        }
    }

    private func linkText(_ text: String) -> some View {
        Text(text).font(Typo.text(16, bold: true)).foregroundStyle(Palette.link).frame(minHeight: 44, alignment: .leading)
    }

    private func header(_ text: String) -> some View {
        SectionLabel(text).padding(.top, 30).padding(.bottom, 2)
    }

    private func footer(_ text: String) -> some View {
        Text(text).font(Typo.text(14)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 10)
    }

    private func row(_ title: String, value: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) { rowLabel(title, value: value) }.buttonStyle(.plain)
    }

    /// Zeile mit Auswahlmenü; bei sehr großer Schrift steht das Menü unter dem Titel.
    private func choiceRow<Choices: View>(_ title: String, @ViewBuilder picker: () -> Choices) -> some View {
        let menu = picker().labelsHidden().tint(Palette.link)
        return Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.text(17)).fixedSize(horizontal: false, vertical: true)
                    menu
                }
                .padding(.vertical, 8)
            } else {
                HStack {
                    Text(title).font(Typo.text(17))
                    Spacer(minLength: 12)
                    menu
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func rowLabel(_ title: String, value: String?) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                Text(title).font(Typo.text(17)).foregroundStyle(Palette.ink).fixedSize()
                Spacer(minLength: 12)
                if let value { Text(value).font(Typo.text(16)).monospacedDigit().foregroundStyle(Palette.muted).fixedSize() }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.text(17)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                if let value { Text(value).font(Typo.text(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true) }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func prepareFiles() {
        let files = ShareFiles.prepare(finished)
        protocolURL = files.log
        tableURL = files.table
    }

    /// Erst die Anzeige auf die Vorgaben stellen, dann alles löschen. Die Dateien legt danach niemand mehr neu an.
    private func eraseAll() {
        hour = 7
        minute = 0
        enabled = true
        window = 20
        snooze = 9
        sound = AlarmSound.bells.rawValue
        need = 450
        reminderOn = false
        DataEraser.eraseAll(in: context)
        protocolURL = nil
        tableURL = nil
    }

    /// Liest aus StoreKit, welches Abo läuft und ob es sich verlängert (ehrliche Angabe statt nur „aktiv“).
    private func loadSubscriptionLine() async {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  transaction.productType == .autoRenewable,
                  let expires = transaction.expirationDate else { continue }
            let plan = transaction.productID == core.purchases.config.yearlyID ? T("profile.sub.yearly") : T("profile.sub.monthly")
            var renews = true
            if let product = core.purchases.products.first(where: { $0.id == transaction.productID }),
               let status = try? await product.subscription?.status.first,
               case .verified(let info) = status.renewalInfo {
                renews = info.willAutoRenew
            }
            let date = expires.local(date: .long, time: .omitted)
            subscriptionLine = renews ? T("profile.sub.renews", plan, date) : T("profile.sub.ends", plan, date)
            return
        }
    }
}

/// „Alle Daten löschen“: Nächte, laufende Nacht, Wecker-Einstellungen, geplante Mitteilungen und Zwischendateien.
enum DataEraser {
    @MainActor
    static func eraseAll(in context: ModelContext, defaults: UserDefaults = .standard) {
        for night in (try? context.fetch(FetchDescriptor<Night>())) ?? [] { context.delete(night) }
        try? context.save()
        AlarmEngine.shared.stop()
        BedtimeReminder.disable(defaults: defaults)
        NightState.clear(defaults)
        for key in AlarmSettings.all + [SleepPlan.needKey] { defaults.removeObject(forKey: key) }
        ShareFiles.clear()
    }
}
