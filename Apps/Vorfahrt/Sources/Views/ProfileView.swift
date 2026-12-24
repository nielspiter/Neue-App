import SwiftUI
import StoreKit
import PhotoCore

/// Ich: Prüfungstermin groß, Lernen (Prüfungsart, Erinnerung, Sprachen), ehrlicher Einmalkauf mit „was gratis bleibt“,
/// Datenschutz mit Zustimmung und Löschen, Hilfe und Rechtliches. Alles auf einer Seite, ohne Umweg.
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
    @State private var confirmDelete = false
    @State private var buying = false
    @State private var message: String?
    @State private var reminder = StageReminder.Status.off
    @State private var taps = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                examBlock
                title(T("me.section.learn"))
                row(T("exam.kind"), T(store.examRules.kind.titleKey)) { showKinds = true }
                reminderBlock
                StopLine()
                row(T("me.language"), language.isEmpty ? T("me.language.device") : AppLang.nativeName(language)) { showLanguages = true }
                row(T("me.contentLanguage"), AppLang.nativeName(ContentLang.resolve(choice: content, app: AppLang.current))) { showContent = true }
                purchaseBox.padding(.top, 28)
                privacyBlock
                title(T("me.section.help"))
                if let help = core.config.legal.support { row(T("me.help"), symbol: "arrow.up.right") { openURL(help) } }
                row(T("me.terms"), symbol: "arrow.up.right") { openURL(core.config.legal.terms) }
                Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
                version
            }
            .padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 32)
        }
        .shotScroll()
        .sheet(isPresented: $editDate) { ExamDateSheet().environment(store) }
        .confirmationDialog(T("exam.kind"), isPresented: $showKinds, titleVisibility: .visible) {
            Button(T("q.kind.first")) { store.setExamKind(.first) }
            Button(T("q.kind.ext")) { store.setExamKind(.extended) }
        }
        .confirmationDialog(T("me.language"), isPresented: $showLanguages, titleVisibility: .visible) {
            Button(T("me.language.device")) { language = "" }
            ForEach(AppLang.codes, id: \.self) { c in Button(AppLang.nativeName(c)) { language = c } }
        }
        .confirmationDialog(T("me.contentLanguage"), isPresented: $showContent, titleVisibility: .visible) {
            ForEach(ContentLang.codes, id: \.self) { c in Button(AppLang.nativeName(c)) { content = c } }
        }
        .alert(T("me.delete.title"), isPresented: $confirmDelete) {
            Button(T("me.delete.yes"), role: .destructive) { deleteAll() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(T("me.delete.msg")) }
        .alert(T("buy.title"), isPresented: Binding { message != nil } set: { if !$0 { message = nil } }) {
            Button(T("common.close"), role: .cancel) {}
        } message: { Text(message ?? "") }
        .task(id: phase) {
            // Mitteilungen eben in den iPhone-Einstellungen erlaubt? Dann jetzt vormerken, nicht nur anzeigen.
            if phase == .active { await StageReminder.refresh(store) }
            reminder = await StageReminder.current(store)
        }
    }

    // MARK: Bausteine

    private func title(_ t: String) -> some View {
        Text(t).font(AppFont.section).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            .padding(.top, 32).padding(.bottom, 4)
    }

    private func row(_ title: String, _ value: String = "", symbol: String = "chevron.right", color: Color = Palette.ink,
                     action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 10) {
                    pair {
                        Text(title).font(AppFont.body).foregroundStyle(color).multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        if !big { Spacer(minLength: 8) }
                        if !value.isEmpty {
                            Text(value).font(AppFont.body).foregroundStyle(Palette.muted).multilineTextAlignment(big ? .leading : .trailing)
                        }
                    }
                    if big { Spacer(minLength: 8) }
                    if !symbol.isEmpty {
                        Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted).accessibilityHidden(true)
                    }
                }
                .padding(.vertical, 8).frame(minHeight: 54).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            StopLine()
        }
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Zwei Texte nebeneinander, bei sehr großer Schrift untereinander, damit kein Wort zerbricht.
    private func pair<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout { content() }
    }

    // MARK: Termin

    private var examBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("me.yourExam")).font(AppFont.body).foregroundStyle(Palette.muted)
            pair {
                Text(store.data.examDate.map { $0.formatted(.dateTime.day().month(.wide).locale(AppLang.locale)) } ?? T("me.noDate"))
                    .font(AppFont.hero).foregroundStyle(Palette.ink).minimumScaleFactor(0.5).lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                if !big { Spacer(minLength: 0) }
                UnderlineButton(title: T("me.change")) { editDate = true }
            }
            Text(dayLine).font(AppFont.body).foregroundStyle(store.examDay() == .past ? Palette.warn : Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var dayLine: String {
        switch store.examDay() {
        case .none: return T("plan.noDate")
        case .past: return T("road.captionPast")
        case .today: return T("road.captionToday")
        case .ahead(let n): return T("me.daysLeft", n) + (store.data.examDateIsRough == true ? " · " + T("me.about") : "")
        }
    }

    // MARK: Erinnerung

    private var reminderBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: Binding { store.data.reminderMinutes != nil } set: { setReminder($0 ? 18 * 60 : nil) }) {
                Text(T("remind.title")).font(AppFont.body).foregroundStyle(Palette.ink)
            }
            .tint(Palette.ok).frame(minHeight: 54)
            if let minutes = store.data.reminderMinutes {
                if reminder == .blocked {
                    Text(T("remind.blocked")).font(AppFont.small).foregroundStyle(Palette.warn).fixedSize(horizontal: false, vertical: true)
                    UnderlineButton(title: T("common.openSettings")) {
                        if let u = URL(string: UIApplication.openSettingsURLString) { openURL(u) }
                    }
                } else {
                    DatePicker(T("remind.time"), selection: Binding { Self.time(minutes) } set: { setReminder(Self.minutes($0)) },
                               displayedComponents: .hourAndMinute)
                        .font(AppFont.body).foregroundStyle(Palette.ink).environment(\.locale, AppLang.locale).padding(.bottom, 10)
                }
            }
        }
    }

    static func time(_ minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }

    static func minutes(_ d: Date) -> Int {
        let c = Calendar.current.dateComponents([.hour, .minute], from: d)
        return (c.hour ?? 18) * 60 + (c.minute ?? 0)
    }

    private func setReminder(_ minutes: Int?) {
        store.setReminder(minutes: minutes)
        guard minutes != nil else { StageReminder.disable(); reminder = .off; return }
        reminder = .active
        Task { reminder = await StageReminder.enable(store) }
    }

    // MARK: Kauf

    private var purchaseBox: some View {
        let price = core.purchases.lifetime?.displayPrice
        return VStack(alignment: .leading, spacing: 10) {
            pair {
                Text(T("buy.title")).font(AppFont.head(22)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                if !big { Spacer(minLength: 8) }
                if let price, !core.purchases.hasAccess { Text(price).font(AppFont.head(22)).foregroundStyle(Palette.ink) }
            }
            if core.purchases.hasAccess {
                Text(core.purchases.hasLifetime ? T("buy.owned") : T("me.test.on")).font(AppFont.bodyBold).foregroundStyle(Palette.ok)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("buy.terms")).font(AppFont.body).foregroundStyle(Palette.muted)
                Text(T("buy.what")).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                Text(T("buy.free", FreeLimits.legQuestions, FreeLimits.examsPerDay, FreeLimits.signPhotos))
                    .font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                if let price {
                    LaneButton(title: T("buy.button", price)) { buy() }.disabled(buying).opacity(buying ? 0.5 : 1).padding(.top, 6)
                } else {
                    // Nie einen Preis zeigen, den Apple nicht geliefert hat.
                    Text(T("buy.noPrice")).font(AppFont.small).foregroundStyle(Palette.warn).fixedSize(horizontal: false, vertical: true)
                    LaneButton(title: T("common.retry"), systemImage: "arrow.clockwise", filled: false) {
                        Task { await core.purchases.reloadProducts() }
                    }
                    .disabled(core.purchases.isLoading)
                }
                UnderlineButton(title: T("buy.restore")) { restore() }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Radius.card))
    }

    private func buy() {
        guard let p = core.purchases.lifetime else { return }
        buying = true
        Task {
            defer { buying = false }
            do {
                switch try await core.purchases.purchase(p) {
                case .active: break
                case .pending: message = T("buy.pending")
                case .cancelled: break
                }
            } catch { message = T("buy.failed") }
        }
    }

    private func restore() {
        Task {
            switch await core.purchases.restorePurchases() {
            case .restored: message = T("buy.restored")
            case .notFound: message = T("buy.notFound")
            case .unreachable: message = T("buy.unreachable")
            case .cancelled: break
            }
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
        row(T("me.delete"), symbol: "", color: Palette.bad) { confirmDelete = true }
    }

    private func deleteAll() {
        store.deleteAll()
        StageReminder.disable()
        reminder = .off
        nav.tab = "today"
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
