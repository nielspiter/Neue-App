import StoreKit
import SwiftData
import SwiftUI
import PhotoCore

/// Elternbereich: nur hinter der Elternsperre. Oben die Funde der Woche mit einer Gesprächsidee, darunter alle Einstellungen.
/// KI und Datenschutz, Abo, Sprache und Lieblingsthemen haben eigene Unterseiten.
/// Eigene Seite statt der des Kerns, weil diese App pro Tag zählt und Texte, die für Kinder-Apps gelten, braucht.
struct ParentsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    @AppStorage(Prefs.keepPhotos) private var keepPhotos = true
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var profile = FamilyProfile(answers: OnboardingStore.load())
    @State private var reminder = WeekendReminder.State.off
    @State private var cover: Cover?
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var confirmPhotos = false
    @State private var saveFailed = false
    @State private var restored: Purchases.RestoreOutcome?
    @State private var versionTaps = 0
    @State private var path: [Page] = ShotArgs.string("shotParents").flatMap(Page.init).map { [$0] } ?? []
    let onClose: () -> Void

    enum Page: String, Hashable { case ai, plan, language, interests }

    private enum Cover: String, Identifiable {
        case consent, plan
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack(path: $path) {
            BurrowPage(showsEnd: ShotArgs.string("shotScrollTo") == "bottom", header: { head }, content: {
                VStack(spacing: 16) {
                    weekRoom
                    childRoom
                    photoRoom
                    appRoom
                    versionNote
                }
            })
            .topBar(.burrowSky)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .ai: subpage(T("parents.ai")) { aiContent }
                case .plan: subpage(T("parents.plan")) { planContent }
                case .language: subpage(T("parents.language")) { languageContent }
                case .interests: subpage(T("parents.interests")) { interestsContent }
                }
            }
        }
        .onChange(of: profile) { _, new in
            var answers = OnboardingStore.load()
            new.apply(to: &answers)
            OnboardingStore.save(answers)
        }
        .task { reminder = await WeekendReminder.state() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { reminder = await WeekendReminder.state() } }
        }
        .fullScreenCover(item: $cover) { which in
            switch which {
            case .consent: ConsentView(showsLater: false) { cover = nil }
            case .plan: FamilyPlanView { cover = nil }
            }
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .confirmationDialog(T("parents.delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("parents.delete.confirm"), role: .destructive, action: deleteAll)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("parents.delete.message"))
        }
        .confirmationDialog(T("parents.photos.remove"), isPresented: $confirmPhotos, titleVisibility: .visible) {
            Button(T("parents.photos.confirm"), role: .destructive) {
                for find in finds { find.photo = nil }
                guard context.keep(tells: false) else {
                    saveFailed = true
                    return
                }
                PendingPhotos.clear()
                StickerCache.clear()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("parents.photos.message"))
        }
        .saveAlert($saveFailed)
        .alert(restoreText,
               isPresented: Binding(get: { restored != nil }, set: { if !$0 { restored = nil } })) {
            Button(T("common.ok")) { restored = nil }
        }
    }

    /// Ist der App Store nicht erreichbar, wird nie behauptet, es gäbe kein Abo.
    private var restoreText: String {
        switch restored {
        case .restored: return T("parents.restore.yes")
        case .unreachable: return C("paywall.restore.unreachable")
        default: return T("parents.restore.no")
        }
    }

    private var head: some View {
        HStack {
            Text(T("tab.parents"))
                .font(.fox(.largeTitle, .heavy))
                .foregroundStyle(Color.foxInk)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 12)
            Button(action: onClose) {
                Text(T("common.ok"))
                    .font(.fox(.headline, .heavy))
                    .foregroundStyle(Color.foxAccentText)
                    .lineLimit(1)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 10)
    }

    // MARK: Bausteine

    private func room(seed: Int, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) { content() }
            .foregroundStyle(Color.foxInk)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 30)
            .padding(.top, 24)
            .padding(.bottom, 18)
            .chamber(seed: seed)
    }

    private func subpage(_ title: String, @ViewBuilder content: @escaping () -> some View) -> some View {
        BurrowPage(header: {
            Text(title)
                .font(.fox(.largeTitle, .heavy))
                .foregroundStyle(Color.foxInk)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
                .accessibilityAddTraits(.isHeader)
        }, content: { room(seed: 3, content: content) })
            .toolbar(.visible, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.burrowSky, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }

    private var line: some View { Rectangle().fill(Color.foxLine).frame(height: 1) }

    /// Eine Zeile: links worum es geht, rechts der heutige Stand. Ein Zeichen am Ende sagt, dass sich etwas öffnet. Bei großer Schrift untereinander.
    private func row(_ title: String, value: String = "", symbol: String? = nil, chosen: Bool = false, destructive: Bool = false) -> some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            Text(title)
                .font(.fox(.callout, .bold))
                .foregroundStyle(destructive ? Color.foxAccentText : Color.foxInk)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 6) {
                if !value.isEmpty { Text(value).font(.fox(.callout, .semibold)).multilineTextAlignment(big ? .leading : .trailing) }
                if let symbol { Image(systemName: symbol).font(.fox(.footnote, .heavy)).accessibilityHidden(true) }
                if chosen { Circle().fill(Color.foxOrange).frame(width: 14, height: 14) }
            }
            .foregroundStyle(Color.foxQuiet)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func button(_ title: String, destructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) { row(title, destructive: destructive) }.buttonStyle(.plain)
    }

    private func link(_ page: Page, _ title: String, value: String = "") -> some View {
        NavigationLink(value: page) { row(title, value: value, symbol: "chevron.right") }.buttonStyle(.plain)
    }

    private func toggle(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { Text(title).font(.fox(.callout, .bold)) }
            .tint(Color.foxOrange)
            .padding(.vertical, 6)
            .frame(minHeight: 52)
    }

    private func small(_ text: String) -> some View {
        Text(text)
            .font(.fox(.footnote, .medium))
            .foregroundStyle(Color.foxQuiet)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 8)
    }

    // MARK: Diese Woche

    private var weekFinds: [Find] {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: .now)) ?? .now
        return finds.filter { $0.date >= start }
    }

    static func weekTitle(_ count: Int) -> String {
        switch count {
        case 0: return T("parents.week.count.none")
        case 1: return T("parents.week.count.one")
        default: return T("parents.week.count", count)
        }
    }

    private var weekRoom: some View {
        let report = WeekReport.make(finds: finds, quiz: QuizLog.load(), missions: MissionLog.load())
        return room(seed: 4) {
            Text(Self.weekTitle(report.finds))
                .font(.fox(.title3, .heavy))
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 4)
            if !weekFinds.isEmpty {
                HStack(spacing: 8) {
                    ForEach(Array(weekFinds.prefix(5))) { find in
                        FindSticker(find: find, size: 54, standing: true)
                            .frame(maxWidth: .infinity)
                            .accessibilityElement()
                            .accessibilityLabel(find.shownName)
                    }
                }
                .padding(.vertical, 12)
            }
            if let tip = talkTips.first {
                HStack(alignment: .bottom, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("parents.tip")).font(.fox(.callout, .semibold)).foregroundStyle(Color.foxQuiet)
                        Text(tip)
                            .font(.fox(.title3, .heavy))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if !typeSize.isAccessibilitySize {
                        // Schmal und nah am Rand: Der Satz daneben braucht die Breite, sonst trennt iOS lange Wörter.
                        FoxView(pose: .sit, width: 56, look: CGPoint(x: 1, y: 0), mirrored: true, mood: .calm)
                            .padding(.trailing, -16)
                    }
                }
                small(T("parents.week.footer"))
            }
        }
    }

    /// Gesprächsideen aus den Funden der letzten Tage (von der KI, je Fund eine). Gezeigt wird die neueste.
    private var talkTips: [String] {
        Self.uniqueTips(finds.prefix(12).compactMap { $0.analysis?.parentTip }, limit: 2)
    }

    /// Jede Idee nur einmal, höchstens drei. Groß/klein und Leerzeichen zählen nicht.
    static func uniqueTips(_ tips: [String], limit: Int = 3) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for tip in tips {
            let clean = tip.trimmingCharacters(in: .whitespacesAndNewlines)
            let key = clean.lowercased()
            guard !clean.isEmpty, seen.insert(key).inserted else { continue }
            result.append(clean)
            if result.count == limit { break }
        }
        return result
    }

    // MARK: Kind

    private var childRoom: some View {
        room(seed: 15) {
            Menu {
                Picker(T("parents.age"), selection: $profile.ageBand) {
                    ForEach(AgeBand.allCases) { Text($0.title).tag($0) }
                }
            } label: {
                row(T("parents.age"), value: profile.ageBand.title, symbol: "chevron.right")
            }
            .buttonStyle(.plain)
            small(T("parents.age.note"))
            line
            toggle(T("parents.autoread"), isOn: $profile.autoRead)
            line
            toggle(T("parents.reminder"), isOn: Binding(
                get: { reminder == .on },
                set: { on in Task { reminder = await WeekendReminder.set(on) } }
            ))
            if reminder == .blocked {
                small(T("parents.reminder.blocked"))
                button(T("parents.reminder.settings")) { openAddress(UIApplication.openSettingsURLString) }
            }
            line
            ShareLink(item: book, preview: SharePreview(T("book.file"))) { row(T("parents.book"), symbol: "square.and.arrow.up") }
                .buttonStyle(.plain)
                .disabled(finds.isEmpty)
                .opacity(finds.isEmpty ? 0.45 : 1)
            pageLinks
        }
    }

    /// Die Zeilen, die eine eigene Unterseite öffnen.
    @ViewBuilder private var pageLinks: some View {
        line
        link(.ai, T("parents.ai"), value: core.hasAIConsent ? T("parents.allowed") : T("parents.notallowed"))
        line
        link(.plan, T("parents.plan"), value: core.purchases.isPremium ? T("parents.plan.on") : T("parents.plan.left", DailyAllowance.left()))
        line
        link(.language, T("parents.language"), value: languageName)
    }

    private var languageName: String {
        AppLang.options.first { $0.id == language }?.name ?? T("parents.language.system")
    }

    // MARK: Zahlen, Themen und Bilder

    private var photoRoom: some View {
        let report = WeekReport.make(finds: finds, quiz: QuizLog.load(), missions: MissionLog.load())
        let rate = report.quizRate.map { $0.formatted(.percent.precision(.fractionLength(0)).locale(AppLang.locale)) } ?? "–"
        return room(seed: 7) {
            row(T("parents.week.quiz"), value: rate)
            line
            row(T("parents.week.pages"), value: report.categories.count.formatted())
            line
            row(T("parents.week.missions", report.missionsDone))
            line
            link(.interests, T("parents.interests"), value: profile.interests.count.formatted())
            pictureRows
            line
            small(T("parents.share.footer"))
        }
    }

    @ViewBuilder private var pictureRows: some View {
        line
        toggle(T("consent.keep"), isOn: $keepPhotos)
        small(T("consent.keep.sub"))
        if finds.contains(where: { $0.photo != nil }) {
            line
            button(T("parents.photos.remove"), destructive: true) { confirmPhotos = true }
        }
    }

    private var interestsContent: some View {
        ForEach(Interest.allCases) { interest in
            toggle(interest.title, isOn: Binding(
                get: { profile.interests.contains(interest) },
                set: { on in
                    profile.interests.removeAll { $0 == interest }
                    if on { profile.interests.append(interest) }
                }
            ))
            if interest != Interest.allCases.last { line }
        }
    }

    private var book: ExplorerBook {
        ExplorerBook(title: T("book.title"), entries: finds.reversed().map { find in
            let analysis = find.analysis
            return BookEntry(name: find.shownName, date: find.date, category: find.category.title,
                             explanation: analysis?.explanation ?? [], funFact: analysis?.funFact ?? "", photo: find.photo)
        })
    }

    // MARK: KI

    @ViewBuilder private var aiContent: some View {
        if core.hasAIConsent {
            Text(T("parents.consent.given", (ParentConsent.date ?? .now).shown(.long))).font(.fox(.headline, .heavy))
            button(T("parents.consent.withdraw"), destructive: true) { ParentConsent.withdraw(core: core) }
        } else {
            Text(T("parents.consent.missing")).font(.fox(.headline, .heavy)).fixedSize(horizontal: false, vertical: true)
            Button(T("parents.consent.give")) { cover = .consent }.buttonStyle(SkyButtonStyle()).padding(.vertical, 12)
        }
        line
        Text(T("parents.ai.body")).font(.fox(.callout, .medium)).fixedSize(horizontal: false, vertical: true).padding(.vertical, 12)
        line
        button(T("parents.privacy")) { openURL(AppRecipe.legal.privacy) }
        line
        button(C("consent.privacyOf", AppRecipe.aiService.name)) { openURL(AppRecipe.aiService.privacy) }
        line
        small(T("parents.ai.footer", AppRecipe.aiService.name))
    }

    // MARK: Abo

    @ViewBuilder private var planContent: some View {
        let premium = core.purchases.isPremium
        Text(premium ? T("paywall.active") : T("parents.plan.free", AppRecipe.freePerDay, DailyAllowance.left()))
            .font(.fox(.headline, .heavy))
            .fixedSize(horizontal: false, vertical: true)
        small(T("paywall.l3"))
        if !premium {
            Button(T("parents.plan.show")) { cover = .plan }.buttonStyle(SkyButtonStyle()).padding(.bottom, 12)
        }
        line
        button(T("parents.restore")) {
            Task {
                let outcome = await core.purchases.restorePurchases()
                restored = outcome == .cancelled ? nil : outcome
            }
        }
        line
        button(C("settings.cancel")) { showManage = true }
        line
        small(C(premium ? "settings.cancel.help" : "settings.cancel.helpFree"))
    }

    // MARK: Sprache

    @ViewBuilder private var languageContent: some View {
        languageRow("", T("parents.language.system"))
        ForEach(AppLang.options, id: \.id) { option in
            line
            languageRow(option.id, option.name)
        }
        line
        small(T("parents.language.footer"))
    }

    private func languageRow(_ code: String, _ name: String) -> some View {
        Button { changeLanguage(code) } label: { row(name, chosen: language == code) }
            .buttonStyle(.plain)
            .accessibilityAddTraits(language == code ? [.isSelected] : [])
    }

    // MARK: App

    private var appRoom: some View {
        room(seed: 5) {
            button(T("parents.restart")) {
                // Die Einrichtung fragt neu nach der Erlaubnis; bis dahin gilt keine alte.
                ParentConsent.withdraw(core: core)
                UserDefaults.standard.removeObject(forKey: Prefs.seenWelcome)
                OnboardingStore.reset()
                onClose()
            }
            if let support = AppRecipe.legal.support {
                line
                button(T("parents.support")) { openURL(support) }
            }
            line
            button(T("parents.terms")) { openURL(AppRecipe.legal.terms) }
            if LookVariant.isTestBuild { lookRows }
            line
            button(T("parents.delete"), destructive: true) { confirmDelete = true }
        }
    }

    /// Gestaltung zum Testen: nur in Testversionen zu sehen.
    @ViewBuilder private var lookRows: some View {
        line
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            row(T("look.title"), value: LookVariant.shown(lookRaw).title, symbol: "chevron.right")
        }
        .buttonStyle(.plain)
    }

    private func changeLanguage(_ code: String) {
        guard code != language else { return }
        ParentSession.resumeAfterLanguageChange()
        AppLang.choose(code)
        language = code
    }

    private var versionNote: some View {
        VStack(spacing: 4) {
            Text(T("parents.version", Self.version))
            if !core.analysis.proxy.isConfigured { Text(T("parents.demo")) }
            if core.purchases.developerUnlock { Text(T("parents.testAccess")) }
        }
        .font(.fox(.footnote))
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .foregroundStyle(Color.foxInk)
        .padding(.vertical, 16)
        .contentShape(Rectangle())
        // Testzugang für TestFlight: siebenmal tippen. In der Fassung aus dem App Store wirkungslos (Kern prüft das).
        .onTapGesture {
            versionTaps += 1
            guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
            versionTaps = 0
            core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            Haptics.success()
        }
    }

    private static var version: String {
        let info = Bundle.main.infoDictionary ?? [:]
        return "\(info["CFBundleShortVersionString"] as? String ?? "1.0") (\(info["CFBundleVersion"] as? String ?? "1"))"
    }

    private func openAddress(_ address: String) {
        if let url = URL(string: address) { openURL(url) }
    }

    /// Einstellungen, die „Alles löschen“ zurücksetzt.
    static let keysToDelete = [Prefs.keepPhotos, Prefs.seenIntro, Prefs.seenWelcome, LookVariant.storageKey]

    /// Löscht alles, was die Bestätigung nennt.
    private func deleteAll() {
        for find in finds { context.delete(find) }
        // Ließ sich der Bau nicht leeren, wird nichts als gelöscht ausgegeben.
        guard context.keep(tells: false) else {
            saveFailed = true
            return
        }
        badges.reset()
        PendingPhotos.clear()
        QuizLog.clear()
        MissionLog.clear()
        ParentGatePause.clear()
        StickerCache.clear()
        DailyAllowance.clear()
        ExplorerBook.removeOldFiles()
        ParentConsent.withdraw(core: core)
        let defaults = UserDefaults.standard
        for key in Self.keysToDelete { defaults.removeObject(forKey: key) }
        // Angaben zum Kind, zwischengespeicherte Antworten der KI und der Stand der Einrichtung.
        core.resetOnboarding()
        Task { _ = await WeekendReminder.set(false) }
        onClose()
        defaults.set(defaults.integer(forKey: Prefs.resets) + 1, forKey: Prefs.resets)
    }
}
