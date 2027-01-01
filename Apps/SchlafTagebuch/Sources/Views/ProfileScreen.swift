import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// „Ich“: oben der Schlafplan als Nachtlinie, darunter das Protokoll mit seinen Nächten als Sonnen, dann eine Liste mit allen Zielen.
/// Bei sehr großer Schrift stehen Ton und Erinnerung vor dem Protokoll, „Einstellungen“ oben rechts und Tintono Plus dahinter.
/// Eigene Seite statt `CoreSettingsView`, weil dessen Datenschutz-Teil eine Foto- und KI-Übertragung beschreibt, die es hier nicht gibt.
struct ProfileScreen: View {
    /// Wecker von hier aus stellen oder umstellen.
    let onAlarm: (AlarmDraft?) -> Void
    /// Danach zum Reiter Nacht: Dort steht, dass er gestellt ist.
    let onNight: () -> Void
    /// Öffnet den Eintrag für einen Tag, der im Protokoll fehlt.
    let onEdit: (MorningDraft) -> Void

    @Environment(CoreServices.self) private var core
    @Environment(AlarmEngine.self) private var engine
    @Environment(UndoCenter.self) private var undo
    @Environment(\.modelContext) private var context
    @State private var deleteFailed = false
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @AppStorage(AlarmSettings.soundKey) private var sound = AlarmSound.bells.rawValue
    @AppStorage(SleepPlan.needKey) private var need = 450
    @AppStorage(AlarmSettings.reminderKey) private var reminderOn = false
    @AppStorage(AlarmSettings.reminderHourKey) private var reminderHour = 23
    @AppStorage(AlarmSettings.reminderMinuteKey) private var reminderMinute = 0
    @AppStorage(AlarmSettings.autoDarkKey) private var autoDark = true
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(LookVariant.key) private var look = ""
    @Environment(\.colorScheme) private var colorScheme
    /// `nil` = nie festgelegt oder gelöscht: Dann gibt es keinen Plan.
    @AppStorage(SleepPlan.needKey) private var savedNeed: Int?
    @AppStorage(AlarmSettings.hourKey) private var savedHour: Int?
    @State private var path: [Page] = []
    @State private var showAlarm = false
    @State private var didSetAlarm = false
    @State private var showFacts = false
    @State private var protocolURL: URL?
    @State private var tableURL: URL?
    /// Erst beim zweiten Versuch entstanden.
    @State private var readyFile: ReadyFile?

    private struct ReadyFile: Identifiable {
        let url: URL
        var id: URL { url }
    }

    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var restoreMessage: String?
    @State private var level: SafetyLevel?
    /// Plan und Verlängerung des laufenden Abos, z. B. „Jährlich · verlängert sich am 23. Dezember 2027“.
    @State private var subscriptionLine: String?

    enum Page: String, Hashable { case reminder, need, plus, settings, language, data }

    /// Nur Nächte mit bekannter Bettzeit gehen in Protokoll und Tabelle.
    private var finished: [Night] { nights.counted }
    /// Alles für die Tabelle, auch Schläfchen und Nächte mit fehlender Zeit.
    private var entries: [Night] { nights.filter { $0.wakeTime != nil } }
    private var bedtime: Int { SleepPlan.bedtime(wakeMinutes: hour * 60 + minute, needMinutes: need) }

    var body: some View {
        NavigationStack(path: $path) {
            start
                .navigationDestination(for: Page.self) { page in
                    switch page {
                    case .reminder: reminderPage
                    case .need: needPage
                    case .plus: plusPage
                    case .settings: settingsPage
                    case .language: languagePage
                    case .data: dataPage
                    }
                }
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .confirmationDialog(T("profile.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("profile.delete"), role: .destructive) { eraseAll() }
        }
        .alert(T("diary.deletefailed"), isPresented: $deleteFailed) { Button(T("common.done"), role: .cancel) {} }
        .alert(restoreMessage ?? "", isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
            Button(T("common.done")) { restoreMessage = nil }
        }
        .fullScreenCover(isPresented: $showAlarm, onDismiss: showNight) {
            AlarmPage(running: engine.isSet ? engine.currentAlarm : nil, canTurnOff: engine.isSet) { draft in
                onAlarm(draft)
                didSetAlarm = true
            }
        }
        .fullScreenCover(isPresented: $showFacts, onDismiss: refresh) { AlarmFactsSheet() }
        .sheet(item: $readyFile) { ShareSheet(items: [$0.url]) }
        .onAppear {
            prepareFiles()
            // Nur für Bildschirmfotos: `-shotPage plus|data|…` öffnet eine Unterseite.
            if path.isEmpty, let page = UserDefaults.standard.string(forKey: "shotPage").flatMap({ Page(rawValue: $0) }) { path = [page] }
        }
        // Von hier aus lässt sich auch eine vorhandene Nacht ändern: Dann bleibt die Zahl gleich, der Inhalt nicht.
        .onChange(of: ShareFiles.contents(entries)) { _, _ in prepareFiles() }
        .task { level = await SafetyLevel.current() }
        .task { if core.purchases.products.isEmpty { await core.purchases.loadProducts() } }
    }

    private func showNight() {
        guard didSetAlarm else { return }
        didSetAlarm = false
        onNight()
    }

    private func refresh() { Task { level = await SafetyLevel.current() } }

    // MARK: Übersicht

    private var isBold: Bool { LookVariant.make(look) == .bold }

    /// Neue Gestaltung mit Bild; bei sehr großer Schrift die bisherige Liste, sie braucht den ganzen Platz.
    @ViewBuilder private var start: some View {
        if isBold, !isBig {
            boldOverview
        } else {
            overview.toolbar(.hidden, for: .navigationBar)
        }
    }

    private var boldOverview: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PlanSkyHead(width: proxy.size.width, top: proxy.safeAreaInsets.top, bedtime: bedtime, wake: hour * 60 + minute,
                                hasNeed: savedNeed != nil, hasWake: savedHour != nil, need: need,
                                onBed: { path = [.need] }, onWake: { showAlarm = true })
                    VStack(alignment: .leading, spacing: 0) {
                        protocolBlock.padding(.top, 6)
                        list.padding(.top, 14)
                    }
                    .padding(.horizontal, Metrics.side)
                    .padding(.bottom, Metrics.softEdge(isBig: false))
                }
                .buttonStyle(.plain)
                .background(Palette.ground)
            }
            .softBottom()
            .shotScroll()
        }
        .background { PlanSkyGround() }
        .font(Typo.body)
        .foregroundStyle(Palette.ink)
        .navigationTitle(T("tab.me"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        // Nur mit sichtbarem Grund achtet iOS auf helle Uhr und Zeichen. Er hat genau die Farbe des Bildes darunter.
        .toolbarBackground(Palette.planBar(isDark: colorScheme == .dark), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    /// Schlafplan der Liste. Neue Gestaltung ohne Plan: keine erfundenen Uhrzeiten.
    @ViewBuilder private var planBlock: some View {
        if isBold, savedNeed == nil || savedHour == nil {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("me.noplan"), size: 21)
                Text(T("me.noplan.sub")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                    .padding(.bottom, 12)
                Button { path = [.need] } label: { ListRow(T("profile.need"), savedNeed.map { IntroView.needTitle($0) }) }
                Button { showAlarm = true } label: { ListRow(T("plan.short.wake"), savedHour == nil ? nil : SleepMath.clockLabel(minutesOfDay: hour * 60 + minute)) }
            }
        } else {
            PlanOverview(bedtime: bedtime, wake: hour * 60 + minute, need: need,
                         onBed: { path = [.need] }, onWake: { showAlarm = true })
        }
    }

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TabHeader(title: T("tab.me")) {
                    if isBig { Button { path = [.settings] } label: { PillLabel(text: T("profile.settings")) } }
                }
                planBlock.padding(.top, 18)
                if isBig {
                    reminderRow
                    factsRow
                    ReminderOffer().padding(.top, 8)
                    protocolBlock.padding(.top, 36)
                } else {
                    protocolBlock.padding(.top, 28)
                    list.padding(.top, 22)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Metrics.side)
            .padding(.top, 8)
            .padding(.bottom, Metrics.softEdge(isBig: typeSize.isAccessibilitySize))
        }
        .softBottom()
        .shotScroll()
        .nachtBackground()
    }

    private var isBig: Bool { typeSize.isAccessibilitySize }
    /// Unter dem Bild etwas knapper, damit die Liste ins erste Bild kommt.
    private var rowHeight: CGFloat { isBold && !isBig ? 48 : 54 }

    private var list: some View {
        VStack(spacing: 0) {
            factsRow
            reminderRow
            // Neue Weckzeit oder neuer Schlafbedarf: Die Erinnerung passt nicht mehr dazu.
            ReminderOffer().padding(.bottom, 12)
            Button { path = [.plus] } label: { ListRow(T("paywall.headline"), plusText, height: rowHeight) }
            Button { path = [.settings] } label: { ListRow(T("profile.settings"), height: rowHeight) }
        }
    }

    private var reminderRow: some View {
        Button { path = [.reminder] } label: { ListRow(T("plan.short.reminder"), reminderText, height: rowHeight) }
    }

    /// Öffnet, wie laut er zu welcher Minute ist, wann er klingelt und wann nicht.
    private var factsRow: some View {
        Button { showFacts = true } label: { ListRow(T("facts.title"), warning, height: rowHeight) }
    }

    private var plusText: String? { core.purchases.hasAccess ? T("profile.plus.on") : nil }

    private var darkToggle: some View {
        Toggle(isOn: $autoDark) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("profile.autodark")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                Text(T("profile.autodark.sub", SleepMath.clockLabel(minutesOfDay: EveningLook.from * 60),
                       SleepMath.clockLabel(minutesOfDay: EveningLook.until * 60)))
                    .font(Typo.text(14)).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Palette.toggle)
        .toggleFlush()
        .padding(.vertical, 8)
        .frame(minHeight: 62)
        .overlay(alignment: .top) { Hairline() }
    }

    /// Fehlt die Erlaubnis für die Sicherung, steht das neben „So klingelt der Wecker“.
    private var warning: String? { level?.isWarning == true ? T("safety.short.missing") : nil }

    /// Das Protokoll und darunter seine Nächte; ein fehlender Tag lässt sich dort nachtragen.
    private var protocolBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            protocolRow
            if !finished.isEmpty {
                ProtocolSuns(nights: SleepProtocol.recent(finished.map(\.facts)), isExplained: isBold) { onEdit(.forDay($0, among: nights)) }
            }
        }
    }

    /// Protokoll für den Arzttermin: mit Plus teilen, sonst zur Bezahlseite; ohne Nächte nur die Erklärung.
    @ViewBuilder private var protocolRow: some View {
        switch ShareFiles.logRow(hasNights: !finished.isEmpty, hasAccess: core.purchases.hasAccess, file: protocolURL) {
        case .empty:
            protocolLabel(T("profile.pdf.empty"), locked: false, arrow: false)
        case .share(let url):
            ShareLink(item: url) { protocolLabel(T("profile.pdf.share"), locked: false, arrow: true) }
        case .failed:
            Button { retryFile { protocolURL } } label: { protocolLabel(T("profile.pdf.share"), locked: false, arrow: true) }
        case .locked:
            Button { core.isPaywallPresented = true } label: { protocolLabel(T("profile.pdf.locked"), locked: true, arrow: true) }
        }
    }

    private func protocolLabel(_ detail: String, locked: Bool, arrow: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                PageTitle(T("profile.pdf.title"), size: 21)
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    if locked { Image(systemName: "lock.fill").font(Typo.scaled(12, weight: .regular, limit: 20)).accessibilityHidden(true) }
                    Text(detail)
                }
                .font(Typo.text(15)).foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if arrow { RowArrow() }
        }
        .contentShape(Rectangle())
    }

    // MARK: Unterseiten

    private var reminderPage: some View {
        SubPage(title: T("plan.short.reminder")) { ReminderToggle() }
    }

    private var needPage: some View {
        SubPage(title: T("profile.need")) {
            footer(T("q.need.sub")).padding(.bottom, 10)
            ForEach(IntroView.needs, id: \.self) { value in
                Button { need = value } label: { OptionRow(title: IntroView.needTitle(value), on: need == value) }.buttonStyle(.plain)
            }
            footer(T("plan.bed") + " " + SleepMath.clockLabel(minutesOfDay: bedtime))
            ReminderOffer().padding(.top, 16)
        }
    }

    private var plusPage: some View {
        SubPage(title: T("paywall.headline")) {
            if core.purchases.isPremium {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("profile.sub.active")).font(Typo.text(17, bold: true))
                    if let subscriptionLine { Text(subscriptionLine).font(Typo.text(15)).foregroundStyle(Palette.muted) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .top) { Hairline() }
                .task { await loadSubscriptionLine() }
            } else {
                row(T("profile.sub.get"), core.purchases.yearly.map { T("profile.sub.price", $0.textPrice) }) { core.isPaywallPresented = true }
            }
            row(T("profile.sub.manage")) { showManage = true }
            row(T("profile.restore"), action: restore)
            footer(T("profile.sub.footer"))
        }
    }

    private var settingsPage: some View {
        SubPage(title: T("profile.settings")) {
            // In jeder Schriftgröße gleich.
            row(T("paywall.headline"), plusText) { path.append(.plus) }
            darkToggle
            row(T("profile.section.language"), language.isEmpty ? T("language.system") : AppSprache.nativeName(language)) { path.append(.language) }
            row(T("profile.section.privacy")) { path.append(.data) }
            if LookVariant.isSwitchable { lookRow }
        }
    }

    /// Nur in Testversionen.
    private var lookRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("look.title")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                ForEach(LookVariant.allCases) { item in
                    let on = LookVariant.make(look) == item
                    Button { look = item.rawValue } label: { ChipLabel(text: item.title, on: on, wide: true) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
        .padding(.vertical, 14)
        .overlay(alignment: .top) { Hairline() }
    }

    private var languagePage: some View {
        SubPage(title: T("profile.section.language")) {
            Button { language = "" } label: { OptionRow(title: T("language.system"), on: language.isEmpty) }.buttonStyle(.plain)
            ForEach(AppSprache.supported, id: \.self) { code in
                Button { language = code } label: { OptionRow(title: AppSprache.nativeName(code), on: language == code) }.buttonStyle(.plain)
            }
            footer(T("profile.language.footer"))
        }
    }

    private var dataPage: some View {
        SubPage(title: T("profile.section.privacy")) {
            if let tableURL, !entries.isEmpty {
                ShareLink(item: tableURL) { ListRow(T("profile.csv")) }.buttonStyle(.plain)
            } else if !entries.isEmpty {
                row(T("profile.csv")) { retryFile { tableURL } }
            }
            row(T("profile.privacy")) { openURL(core.config.legal.privacy) }
            row(T("profile.terms")) { openURL(core.config.legal.terms) }
            if let support = core.config.legal.support {
                row(T("profile.help")) { openURL(support) }
            }
            footer(T("profile.private"))
            footer(T("profile.disclaimer"))
            Button { confirmDelete = true } label: {
                Text(T("profile.delete")).font(Typo.text(17)).foregroundStyle(Palette.danger)
                    .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 28)
        }
    }

    // MARK: Bausteine

    private var reminderText: String {
        reminderOn ? SleepMath.clockLabel(minutesOfDay: reminderHour * 60 + reminderMinute) : T("window.off.short")
    }

    private func footer(_ text: String) -> some View {
        Text(text).font(Typo.text(15)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 14)
    }

    private func row(_ title: String, _ value: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) { ListRow(title, value) }.buttonStyle(.plain)
    }

    private func restore() {
        Task {
            switch await core.purchases.restorePurchases() {
            case .restored: restoreMessage = T("profile.restore.ok")
            case .notFound: restoreMessage = T("profile.restore.none")
            case .unreachable: restoreMessage = T("profile.restore.unreachable")
            case .cancelled: break
            }
        }
    }

    private func prepareFiles() {
        let files = ShareFiles.prepare(entries)
        protocolURL = files.log
        tableURL = files.table
    }

    /// Die Datei fehlte beim Öffnen der Seite: Jetzt noch einmal schreiben und gleich teilen, oder sagen, woran es liegt.
    private func retryFile(_ file: () -> URL?) {
        prepareFiles()
        if let url = file() { readyFile = ReadyFile(url: url) } else { restoreMessage = T("profile.file.failed") }
    }

    /// Erst das Tagebuch: Misslingt es, bleibt alles, wie es war. Dann die Anzeige auf die Vorgaben und der Rest.
    private func eraseAll() {
        guard DataEraser.eraseNights(in: context) else {
            deleteFailed = true
            return
        }
        undo.clear()
        hour = 7
        minute = 0
        window = 20
        snooze = 9
        sound = AlarmSound.bells.rawValue
        need = 450
        reminderOn = false
        autoDark = true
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
    static func eraseNights(in context: ModelContext) -> Bool {
        guard let nights = try? context.fetch(FetchDescriptor<Night>()) else { return false }
        return DiaryStore.remove(nights, in: context)
    }

    /// `false` = das Löschen misslang, dann ist noch alles da.
    @MainActor
    @discardableResult
    static func eraseAll(in context: ModelContext, defaults: UserDefaults = .standard) -> Bool {
        guard eraseNights(in: context) else { return false }
        AlarmEngine.shared.stop()
        BedtimeReminder.disable(defaults: defaults)
        NightState.clear(defaults)
        for key in AlarmSettings.all + [SleepPlan.needKey] { defaults.removeObject(forKey: key) }
        ShareFiles.clear()
        return true
    }
}
