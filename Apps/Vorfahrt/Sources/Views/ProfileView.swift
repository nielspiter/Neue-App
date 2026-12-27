import SwiftUI
import StoreKit
import PhotoCore

/// Ich: Prüfungstermin groß, alle Tage bis dahin als Bild, darunter gleich gebaute Zeilen in Gruppen: Lernen, Vollversion, Datenschutz, Hilfe.
struct ProfileView: View {
    @Environment(LearningStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(ContentLang.key) private var content = ""
    @State private var editDate = false
    @State private var showLanguages = false
    @State private var showContent = false
    @State private var showKinds = false
    @State private var showGoal = false
    @State private var notice: Notice?
    @State private var reminder = StageReminder.Status.off
    @State private var taps = 0
    @State private var showTime = false
    @AppStorage(WelcomeView.seenKey) private var welcomeSeen = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenTitle(text: T("tab.me")).padding(.bottom, 14)
                examBlock
                title(T("me.section.learn"))
                row(T("exam.kind"), T(store.examRules.kind.titleKey)) { showKinds = true }
                row(T("me.perDay"), store.data.dailyGoal.map { "\($0)" } ?? T("me.auto")) { showGoal = true }
                reminderBlock
                StopLine()
                row(T("me.contentLanguage"), AppLang.nativeName(ContentLang.resolve(choice: content, app: AppLang.current))) { showContent = true }
                row(T("me.language"), language.isEmpty ? T("me.language.device") : AppLang.nativeName(language)) { showLanguages = true }
                purchaseBlock
                privacyBlock
                title(T("me.section.help"))
                if let help = core.config.legal.support { row(T("me.help"), symbol: "arrow.up.right") { openURL(help) } }
                row(T("me.terms"), symbol: "arrow.up.right") { openURL(core.config.legal.terms) }
                Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
                version
            }
            .padding(.horizontal, 24).padding(.top, ScreenTitle.top).padding(.bottom, 32)
        }
        .shotScroll()
        .sheet(isPresented: $editDate) { ExamDateSheet().environment(store) }
        .confirmationDialog(T("exam.kind"), isPresented: $showKinds, titleVisibility: .visible) {
            Button(T("q.kind.first")) { store.setExamKind(.first) }
            Button(T("q.kind.ext")) { store.setExamKind(.extended) }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("me.language"), isPresented: $showLanguages, titleVisibility: .visible) {
            Button(T("me.language.device")) { language = "" }
            ForEach(AppLang.codes, id: \.self) { c in Button(AppLang.nativeName(c)) { language = c } }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("me.perDay"), isPresented: $showGoal, titleVisibility: .visible) {
            Button(T("me.auto")) { store.setDailyGoal(nil) }
            ForEach([10, 15, 25, 40], id: \.self) { n in Button("\(n)") { store.setDailyGoal(n) } }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            let note = Self.goalNote(legStarted: store.isLegStarted(), limit: store.practiceLimit)
            if !note.isEmpty { Text(note) }
        }
        .onChange(of: store.data.examDate) { _, _ in
            // Neuer Termin: Eine ruhende Erinnerung läuft wieder, die Zeile soll das gleich zeigen.
            Task { await StageReminder.refresh(store); reminder = await StageReminder.current(store) }
        }
        .confirmationDialog(T("me.contentLanguage"), isPresented: $showContent, titleVisibility: .visible) {
            ForEach(ContentLang.codes, id: \.self) { c in Button(AppLang.nativeName(c)) { content = c } }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .notice($notice)
        .task(id: phase) {
            // Mitteilungen eben in den iPhone-Einstellungen erlaubt? Dann jetzt vormerken, nicht nur anzeigen.
            if phase == .active { await StageReminder.refresh(store) }
            reminder = await StageReminder.current(store)
        }
    }

    // MARK: Bausteine

    private func title(_ t: String) -> some View {
        Text(t).font(AppFont.section).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            .padding(.top, 24).padding(.bottom, 2)
    }

    private func row(_ title: String, _ value: String = "", symbol: String = "chevron.right", color: Color = Palette.ink,
                     action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 10) {
                    pair {
                        Text(title).font(AppFont.text(17)).foregroundStyle(color).multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if !big { Spacer(minLength: 8) }
                        if !value.isEmpty {
                            Text(value).font(AppFont.body).foregroundStyle(Palette.muted).multilineTextAlignment(big ? .leading : .trailing)
                        }
                    }
                    if big { Spacer(minLength: 8) }
                    if !symbol.isEmpty { Chevron(symbol: symbol) }
                }
                .padding(.vertical, 8).frame(minHeight: 52).contentShape(Rectangle())
            }
            .buttonStyle(QuietPress())
            StopLine()
        }
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Zwei Texte nebeneinander, bei sehr großer Schrift untereinander, damit kein Wort zerbricht.
    private func pair<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout { content() }
    }

    /// Was die Wahl der Fragenzahl heute nicht ändert: eine begonnene Etappe und die Gratis-Grenze.
    static func goalNote(legStarted: Bool, limit: Int?) -> String {
        [legStarted ? T("me.perDay.tomorrow") : nil, limit.map { T("plan.free", $0) }].compactMap { $0 }.joined(separator: " ")
    }

    // MARK: Termin

    private var examBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("me.yourExam")).font(AppFont.body).foregroundStyle(Palette.muted)
            pair {
                Text(examDate).font(AppFont.number(46)).tracking(-1.4).foregroundStyle(Palette.ink).minimumScaleFactor(0.5).lineLimit(big ? 2 : 1)
                    .accessibilityAddTraits(.isHeader)
                if !big { Spacer(minLength: 0); changeDate }
            }
            Text(dayLine).font(AppFont.body).foregroundStyle(store.examDay() == .past ? Palette.warn : Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            // Bei großer Schrift erst Datum und Resttage, dann der Knopf: Die beiden gehören zusammen.
            if big { changeDate }
            DayGrid().padding(.top, 20)
        }
    }

    private var examDate: String {
        store.data.examDate.map { $0.formatted(.dateTime.day().month(.wide).locale(AppLang.locale)) } ?? T("me.noDate")
    }

    private var changeDate: some View { UnderlineButton(title: T("me.change")) { editDate = true } }

    private var dayLine: String {
        switch store.examDay() {
        case .none: return T("plan.noDate")
        case .past: return RoadText.days(store)
        case .today: return T("road.captionToday")
        case .ahead(let n):
            let done = store.data.doneDays.count
            let days = T("me.daysLeft", n) + (store.data.examDateIsRough == true ? " (" + T("me.about") + ")" : "")
            return done > 0 ? days + ", " + T("me.legsDone", done) : days
        }
    }

    // MARK: Erinnerung

    /// Uhrzeit neben dem Schalter; Antippen klappt die Wahl der Uhrzeit auf.
    private var reminderBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                pair {
                    Text(T("remind.title")).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).accessibilityHidden(true)
                    if !big { Spacer(minLength: 0) }
                    if let minutes = store.data.reminderMinutes, isReminderOn {
                        Button { withAnimation(.easeOut(duration: 0.2)) { showTime.toggle() } } label: {
                            Text(Self.time(minutes).formatted(.dateTime.hour().minute().locale(AppLang.locale)))
                                .font(AppFont.body).foregroundStyle(Palette.muted).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain).accessibilityHint(T("remind.time"))
                    }
                }
                if big { Spacer(minLength: 0) }
                Toggle(T("remind.title"), isOn: Binding { store.data.reminderMinutes != nil } set: { setReminder($0 ? 18 * 60 : nil) })
                    .labelsHidden().tint(Palette.toggle).padding(.trailing, 2)
            }
            .frame(minHeight: 52)
            if let minutes = store.data.reminderMinutes {
                if !isReminderOn {
                    Text(T("remind.blocked")).font(AppFont.small).foregroundStyle(Palette.warn).fixedSize(horizontal: false, vertical: true)
                    UnderlineButton(title: T("common.openSettings")) {
                        if let u = URL(string: UIApplication.openSettingsURLString) { openURL(u) }
                    }
                } else if reminder == .paused {
                    Text(T("remind.paused")).font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 10)
                } else if showTime {
                    DatePicker(T("remind.time"), selection: Binding { Self.time(minutes) } set: { setReminder(Self.minutes($0)) },
                               displayedComponents: .hourAndMinute)
                        .font(AppFont.body).foregroundStyle(Palette.ink).environment(\.locale, AppLang.locale).padding(.bottom, 10)
                }
            }
        }
    }

    /// Im Simulator sind Mitteilungen gesperrt; Bildschirmfotos mit Beispieldaten zeigen die Zeile wie bei erlaubten Mitteilungen.
    private var isReminderOn: Bool { reminder != .blocked || FullVersion.isSample }

    static func time(_ minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }

    static func minutes(_ d: Date) -> Int {
        let c = Calendar.current.dateComponents([.hour, .minute], from: d)
        return (c.hour ?? 18) * 60 + (c.minute ?? 0)
    }

    private func setReminder(_ minutes: Int?) {
        store.setReminder(minutes: minutes)
        guard minutes != nil else { StageReminder.disable(); reminder = .off; showTime = false; return }
        reminder = .active
        Task { reminder = await StageReminder.enable(store) }
    }

    // MARK: Kauf

    /// Zwei Zeilen wie alle anderen. Ohne Preis von Apple bleibt der Wert einfach leer, die Bezahlseite erklärt es.
    @ViewBuilder private var purchaseBlock: some View {
        title(T("me.section.full"))
        if core.purchases.hasAccess {
            pair {
                Text(T("buy.title")).font(AppFont.body).foregroundStyle(Palette.ink)
                if !big { Spacer(minLength: 8) }
                Text(core.purchases.hasLifetime ? T("me.owned") : T("me.test.on")).font(AppFont.body).foregroundStyle(Palette.ok)
            }
            .padding(.vertical, 8).frame(minHeight: 54)
            StopLine()
        } else {
            row(T("buy.title"), FullVersion.samplePrice ?? core.purchases.lifetime?.displayPrice ?? "") { nav.paywall = true }
        }
        row(T("buy.restore")) {
            Task {
                if let text = await FullVersion.restore(core.purchases) {
                    notice = Notice(title: T("buy.title"), text: text, cancel: T("common.close"))
                }
            }
        }
        if !core.purchases.hasAccess {
            Text(T("buy.free", FreeLimits.legQuestions, FreeLimits.examsPerDay, FreeLimits.signPhotos))
                .font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        }
    }

    // MARK: Datenschutz

    @ViewBuilder private var privacyBlock: some View {
        title(T("me.section.privacy"))
        Text(T("me.local", core.config.aiService.name)).font(AppFont.body).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.bottom, 8)
        StopLine()
        if core.hasAIConsent {
            row(T("me.consent.given"), symbol: "") { core.withdrawAIConsent() }
        } else {
            Text(T("me.consent.none")).font(AppFont.body).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.vertical, 14)
            StopLine()
        }
        row(T("me.privacyPolicy"), symbol: "arrow.up.right") { openURL(core.config.legal.privacy) }
        row(T("me.delete"), symbol: "", color: Palette.bad) { askDelete() }
    }

    private func askDelete() {
        notice = Notice(title: T("me.delete.title"), text: T("me.delete.msg"),
                        actions: [.init(title: T("me.delete.yes"), weight: .danger) { deleteAll() }])
    }

    private func deleteAll() {
        store.deleteAll()
        StageReminder.disable()
        reminder = .off
        nav.tab = "today"
        welcomeSeen = false
        core.resetOnboarding()
    }

    /// Siebenmal antippen schaltet in Testfassungen (TestFlight, nie im App Store) den vollen Umfang frei.
    private var version: some View {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        return Text(T("me.version", v) + (core.purchases.developerUnlock ? " · " + T("me.test.on") : ""))
            .font(AppFont.small).foregroundStyle(Palette.muted).frame(minHeight: 44).contentShape(Rectangle())
            .onTapGesture {
                taps += 1
                guard taps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                taps = 0
                core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            }
    }
}
