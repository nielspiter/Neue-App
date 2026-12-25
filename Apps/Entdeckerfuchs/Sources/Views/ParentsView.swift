import StoreKit
import SwiftData
import SwiftUI
import PhotoCore

/// Elternbereich: nur hinter der Elternsperre. Wochenbericht, Kind, Buch, KI-Erlaubnis, Abo, Sprache und Löschen.
/// Eigene Seite statt der des Kerns, weil diese App pro Tag zählt und Texte, die für Kinder-Apps gelten, braucht.
struct ParentsView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.date, order: .reverse) private var finds: [Find]
    @AppStorage(Prefs.keepPhotos) private var keepPhotos = true
    @AppStorage(AppLang.key) private var language = ""
    @State private var profile = FamilyProfile(answers: OnboardingStore.load())
    @State private var reminder = WeekendReminder.State.off
    @State private var cover: Cover?
    @State private var showManage = false
    @State private var confirmDelete = false
    @State private var confirmPhotos = false
    @State private var restored: Purchases.RestoreOutcome?
    @State private var versionTaps = 0
    let onClose: () -> Void

    private enum Cover: String, Identifiable {
        case consent, plan
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                List {
                    weekSection
                    childSection
                    bookSection
                    photoSection
                    aiSection
                    planSection
                    appSection
                    deleteSection
                }
                .font(.fox(.body))
                .tint(Color.foxAccentText)
                .onAppear { scrollForShot(proxy) }
            }
            .navigationTitle(T("tab.parents"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.ok"), action: onClose) }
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
                PendingPhotos.clear()
                StickerCache.clear()
                try? context.save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("parents.photos.message"))
        }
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

    // MARK: Diese Woche

    private var weekSection: some View {
        let report = WeekReport.make(finds: finds, quiz: QuizLog.load(), missions: MissionLog.load())
        return Section {
            HStack(alignment: .top) {
                number("\(report.finds)", T("parents.week.finds"))
                number("\(report.categories.count)", T("parents.week.pages"))
                number(report.quizRate.map { $0.formatted(.percent.precision(.fractionLength(0)).locale(AppLang.locale)) } ?? "–", T("parents.week.quiz"))
            }
            .padding(.vertical, 6)
            Text(T("parents.week.missions", report.missionsDone))
            ForEach(talkTips, id: \.self) { tip in
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("parents.tip")).font(.fox(.subheadline, .bold)).foregroundStyle(Color.foxQuiet)
                    Text(tip)
                }
            }
        } header: {
            header("parents.week")
        } footer: {
            Text(T("parents.week.footer"))
        }
    }

    private func number(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.fox(.largeTitle, .heavy)).foregroundStyle(Color.foxInk).lineLimit(1).minimumScaleFactor(0.5)
            Text(label).font(.fox(.footnote, .medium)).foregroundStyle(Color.foxQuiet).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    /// Kleine, normal geschriebene Überschriften (nie in Großbuchstaben).
    private func header(_ key: String) -> some View {
        Text(T(key)).font(.fox(.headline, .bold)).foregroundStyle(Color.foxInk).textCase(nil)
    }

    /// Gesprächsideen aus den Funden der letzten Tage (von der KI, je Fund eine).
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

    private var childSection: some View {
        Section {
            Picker(T("parents.age"), selection: $profile.ageBand) {
                ForEach(AgeBand.allCases) { Text($0.title).tag($0) }
            }
            Toggle(T("parents.autoread"), isOn: $profile.autoRead).tint(Color.foxOrange)
            NavigationLink(T("parents.interests")) {
                List(Interest.allCases) { interest in
                    Toggle(interest.title, isOn: Binding(
                        get: { profile.interests.contains(interest) },
                        set: { on in
                            profile.interests.removeAll { $0 == interest }
                            if on { profile.interests.append(interest) }
                        }
                    ))
                    .tint(Color.foxOrange)
                }
                .font(.fox(.body))
                .navigationTitle(T("parents.interests"))
            }
        } header: {
            header("parents.child")
        }
    }

    // MARK: Buch und Erinnerung

    private var bookSection: some View {
        Section {
            ShareLink(item: book, preview: SharePreview(T("book.file"))) { Text(T("parents.book")) }
                .disabled(finds.isEmpty)
            Toggle(T("parents.reminder"), isOn: Binding(
                get: { reminder == .on },
                set: { on in Task { reminder = await WeekendReminder.set(on) } }
            ))
            .tint(Color.foxOrange)
            if reminder == .blocked {
                Text(T("parents.reminder.blocked")).font(.fox(.subheadline)).foregroundStyle(Color.foxQuiet)
                Button(T("parents.reminder.settings")) { openAddress(UIApplication.openSettingsURLString) }
            }
        } header: {
            header("parents.share")
        } footer: {
            Text(T("parents.share.footer"))
        }
    }

    private var book: ExplorerBook {
        ExplorerBook(title: T("book.title"), entries: finds.reversed().map { find in
            let analysis = find.analysis
            return BookEntry(name: find.name, date: find.date, category: find.category.title,
                             explanation: analysis?.explanation ?? [], funFact: analysis?.funFact ?? "", photo: find.photo)
        })
    }

    private var photoSection: some View {
        Section {
            Toggle(T("consent.keep"), isOn: $keepPhotos).tint(Color.foxOrange)
            if finds.contains(where: { $0.photo != nil }) {
                Button(T("parents.photos.remove"), role: .destructive) { confirmPhotos = true }
            }
        } header: {
            header("parents.photos")
        } footer: {
            Text(T("consent.keep.sub"))
        }
    }

    // MARK: KI

    private var aiSection: some View {
        Section {
            if core.hasAIConsent {
                Text(T("parents.consent.given", (ParentConsent.date ?? .now).shown(.long)))
                Button(T("parents.consent.withdraw"), role: .destructive) { ParentConsent.withdraw(core: core) }
            } else {
                Text(T("parents.consent.missing"))
                Button(T("parents.consent.give")) { cover = .consent }
            }
            Text(T("parents.ai.body")).font(.fox(.subheadline)).foregroundStyle(Color.foxQuiet)
            Button(T("parents.privacy")) { openURL(AppRecipe.legal.privacy) }
            Button(C("consent.privacyOf", AppRecipe.aiService.name)) { openURL(AppRecipe.aiService.privacy) }
        } header: {
            header("parents.ai")
        } footer: {
            Text(T("parents.ai.footer", AppRecipe.aiService.name))
        }
    }

    // MARK: Abo

    private var planSection: some View {
        Section {
            if core.purchases.isPremium {
                Text(T("paywall.active"))
            } else {
                Text(T("parents.plan.free", AppRecipe.freePerDay, DailyAllowance.left()))
                Button(T("parents.plan.show")) { cover = .plan }
            }
            Button(T("parents.restore")) {
                Task {
                    let outcome = await core.purchases.restorePurchases()
                    restored = outcome == .cancelled ? nil : outcome
                }
            }
            Button(C("settings.cancel")) { showManage = true }
        } header: {
            header("parents.plan")
        } footer: {
            Text(C(core.purchases.isPremium ? "settings.cancel.help" : "settings.cancel.helpFree"))
        }
    }

    // MARK: App

    private var appSection: some View {
        Section {
            Picker(T("parents.language"), selection: Binding(get: { language }, set: changeLanguage)) {
                Text(T("parents.language.system")).tag("")
                ForEach(AppLang.options, id: \.id) { Text($0.name).tag($0.id) }
            }
            Button(T("parents.restart")) {
                // Die Einrichtung fragt neu nach der Erlaubnis; bis dahin gilt keine alte.
                ParentConsent.withdraw(core: core)
                OnboardingStore.reset()
                onClose()
            }
            if let support = AppRecipe.legal.support {
                Button(T("parents.support")) { openURL(support) }
            }
            Button(T("parents.terms")) { openURL(AppRecipe.legal.terms) }
        } header: {
            header("parents.app")
        } footer: {
            Text(T("parents.language.footer"))
        }
    }

    private func changeLanguage(_ code: String) {
        guard code != language else { return }
        ParentSession.resumeAfterLanguageChange()
        AppLang.choose(code)
        language = code
    }

    private var deleteSection: some View {
        Section {
            Button(T("parents.delete"), role: .destructive) { confirmDelete = true }
            VStack(spacing: 4) {
                Text(T("parents.version", Self.version))
                if core.analysis.isDemo { Text(T("parents.demo")) }
                if core.purchases.developerUnlock { Text(T("parents.testAccess")) }
            }
            .font(.fox(.footnote))
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .foregroundStyle(Color.foxQuiet)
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
            .listRowBackground(Color.clear)
            .id("bottom")
        }
    }

    private static var version: String {
        let info = Bundle.main.infoDictionary ?? [:]
        return "\(info["CFBundleShortVersionString"] as? String ?? "1.0") (\(info["CFBundleVersion"] as? String ?? "1"))"
    }

    private func openAddress(_ address: String) {
        if let url = URL(string: address) { openURL(url) }
    }

    /// Löscht alles, was die Bestätigung nennt.
    private func deleteAll() {
        for find in finds { context.delete(find) }
        try? context.save()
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
        for key in [Prefs.keepPhotos, Prefs.seenIntro] { defaults.removeObject(forKey: key) }
        // Angaben zum Kind, zwischengespeicherte Antworten der KI und der Stand der Einrichtung.
        core.resetOnboarding()
        Task { _ = await WeekendReminder.set(false) }
        onClose()
        defaults.set(defaults.integer(forKey: Prefs.resets) + 1, forKey: Prefs.resets)
    }

    /// Bildschirmfotos: `-shotScrollTo bottom` zeigt das Ende der Liste.
    private func scrollForShot(_ proxy: ScrollViewProxy) {
        guard ShotArgs.string("shotScrollTo") == "bottom" else { return }
        Task {
            for _ in 0..<4 {
                try? await Task.sleep(nanoseconds: 400_000_000)
                proxy.scrollTo("bottom", anchor: .bottom)
            }
        }
    }
}
