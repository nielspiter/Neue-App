import SwiftUI
import SwiftData
import StoreKit
import UniformTypeIdentifiers
import PhotoCore

/// Ich: oben alle Stiche aus dem Schrank, darunter schlichte Zeilen zu Stil, Erinnerung, Sprache, Abo und Daten.
struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(MorningReminder.key) private var reminder = -1
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query private var garments: [Garment]
    @Query private var events: [WearEvent]
    @Query private var looks: [Look]
    @State private var showLanguages = false
    @State private var showLooks = false
    @State private var showStyle = false
    @State private var showManage = false
    @State private var showExport = false
    @State private var showImport = false
    @State private var confirmDelete = false
    @State private var exportDoc: BackupDocument?
    @State private var message: String?
    @State private var blocked = false
    @State private var taps = 0
    @State private var path: [Panel] = []
    @State private var shotDone = false
    let onDeleted: () -> Void

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Unterseiten: Hier stehen alle ausführlichen Texte und Knöpfe.
    private enum Panel: String, Hashable { case reminder, premium, backup, privacy, help }

    private var total: Int { garments.reduce(0) { $0 + $1.wearCount } }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHead(title: T("tab.profile")) { EmptyView() }
                    stitches.padding(.top, 14).padding(.bottom, 12)
                    row(T("me.style"), StyleAnswers.summary(OnboardingStore.load())) { showStyle = true }
                    row(T("me.reminder"), reminderValue) { path = [.reminder] }
                    row(T("me.language"), language.isEmpty ? T("me.language.device") : AppLang.nativeName(language)) { showLanguages = true }
                    row(T("me.premium"), core.purchases.hasAccess ? T("me.premium.active") : T("today.check.free", core.gate.freeScansLeft)) {
                        path = [.premium]
                    }
                    row(T("me.section.data")) { path = [.backup] }
                    row(T("me.section.privacy")) { path = [.privacy] }
                    row(T("me.help")) { path = [.help] }
                    // Nur in Testversionen: bisherige oder neue Gestaltung von „Heute“.
                    if LookVariant.isTestBuild { row(T("look.title"), LookVariant.shown(lookRaw).title) { showLooks = true } }
                    deleteRow
                    Text(T("me.local")).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                }
                .padding(.horizontal, 24).padding(.top, 3).padding(.bottom, 28)
            }
            // Nur für automatische Bildschirmfotos (`-shotScroll bottom`).
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScroll") == "bottom" ? .bottom : nil)
            .pageGround()
            .underClock()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Panel.self) { panel in detail(panel) }
            .onAppear {
                // Nur für automatische Bildschirmfotos (`-shotOpen privacy`).
                if path.isEmpty, !shotDone, let panel = UserDefaults.standard.string(forKey: "shotOpen").flatMap(Panel.init(rawValue:)) { path = [panel] }
                shotDone = true
            }
        }
        .sheet(isPresented: $showStyle) { StyleAnswersView() }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .confirmationDialog(T("me.language"), isPresented: $showLanguages, titleVisibility: .visible) {
            Button(T("me.language.device")) { language = "" }
            ForEach(AppLang.codes, id: \.self) { code in Button(AppLang.nativeName(code)) { language = code } }
        }
        .confirmationDialog(T("look.title"), isPresented: $showLooks, titleVisibility: .visible) {
            ForEach(LookVariant.allCases) { look in Button(look.title) { lookRaw = look.rawValue } }
        }
        .alert(T("me.delete.title"), isPresented: $confirmDelete) {
            Button(T("me.delete.yes"), role: .destructive) { deleteAll() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { Text(T("me.delete.msg")) }
        .alert(message ?? "", isPresented: Binding { message != nil } set: { if !$0 { message = nil } }) {
            Button(T("common.close"), role: .cancel) {}
        }
        .task(id: phase) {
            // Mitteilungen eben in den iPhone-Einstellungen erlaubt? Dann jetzt planen.
            if phase == .active { await MorningReminder.refresh() }
            blocked = await Reminders.promise() == Reminders.Promise.none
        }
    }

    // MARK: Bausteine

    private func detail(_ panel: Panel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                switch panel {
                case .reminder: reminderBlock
                case .premium: premium
                case .backup: backupBlock
                case .privacy: privacy
                case .help: helpBlock
                }
            }
            .padding(.horizontal, 24).padding(.top, 12).padding(.bottom, 28)
        }
        .pageGround()
        .navigationTitle(title(panel))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    private func title(_ panel: Panel) -> String {
        switch panel {
        case .reminder: return T("me.reminder")
        case .premium: return T("me.premium")
        case .backup: return T("me.section.data")
        case .privacy: return T("me.section.privacy")
        case .help: return T("me.section.help")
        }
    }

    /// Ein Stich für jedes Mal, höchstens die letzten 180, am Ende hängt der Faden in der Nadel.
    private var stitches: some View {
        VStack(alignment: .leading, spacing: 0) {
            StitchField(count: total, pitch: 11.5, row: 13, width: 3, most: 30, limit: 180).accessibilityHidden(true)
            GeometryReader { geo in
                Twine(line: ThreadPath(line: Self.looseEnd(in: geo.size.width)), width: 2.6, ends: .start)
                Needle(x: geo.size.width - 52, y: 12, angle: 180, length: 64, width: 4)
            }
            .frame(height: 24)
            Text(total == 0 ? T("me.stitches.none") : T("me.stitches", total)).font(.subheadline).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
        }
        .accessibilityElement(children: .combine)
    }

    /// Loses Fadenende rechts unter der letzten Reihe.
    static func looseEnd(in width: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: width - 4, y: -6))
        path.addCurve(to: CGPoint(x: width - 16, y: 12), control1: CGPoint(x: width + 8, y: -8), control2: CGPoint(x: width + 6, y: 10))
        path.addCurve(to: CGPoint(x: width - 52, y: 12), control1: CGPoint(x: width - 30, y: 15), control2: CGPoint(x: width - 42, y: 9))
        return path
    }

    private var deleteRow: some View {
        Button { confirmDelete = true } label: {
            Text(T("me.delete")).font(Face.strong).foregroundStyle(Tone.danger).multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
    }

    private var reminderValue: String {
        guard reminder >= 0 else { return T("me.reminder.off") }
        return Self.time(reminder).formatted(.appDateTime.hour().minute().locale(AppLang.locale))
    }

    private func row(_ title: String, _ value: String = "", symbol: String = "chevron.right", action: @escaping () -> Void) -> some View {
        Button(action: action) {
            if big || value.count > 24 {
                TapRow(title: title, detail: value, symbol: symbol)
            } else {
                HStack(spacing: 10) {
                    Text(title).foregroundStyle(Tone.ink).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 12)
                    if !value.isEmpty { Text(value).foregroundStyle(Tone.muted).multilineTextAlignment(.trailing) }
                    if !symbol.isEmpty {
                        Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Tone.muted).accessibilityHidden(true)
                    }
                }
                .font(Face.body).padding(.vertical, 10).frame(minHeight: 56).contentShape(Rectangle())
                .overlay(alignment: .bottom) { Hairline() }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Erinnerung

    private var reminderBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: Binding { reminder >= 0 } set: { setReminder($0 ? MorningReminder.standard : nil) }) {
                Text(T("me.reminder")).font(Face.body).foregroundStyle(Tone.ink)
            }
            .tint(Tone.ink).frame(minHeight: 56)
            if reminder >= 0 {
                if blocked {
                    Text(T("me.reminder.blocked")).font(Face.small).foregroundStyle(Tone.warn).fixedSize(horizontal: false, vertical: true)
                    Button(T("me.openSettings")) { if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) } }
                        .buttonStyle(.quietInk).padding(.vertical, 10)
                } else {
                    DatePicker(T("me.reminder.time"), selection: Binding { Self.time(reminder) } set: { setReminder(Self.minutes($0)) },
                               displayedComponents: .hourAndMinute)
                        .font(Face.body).foregroundStyle(Tone.ink).padding(.bottom, 12)
                }
            }
        }
        .overlay(alignment: .bottom) { Hairline() }
    }

    static func time(_ minutes: Int) -> Date {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
    }

    static func minutes(_ date: Date) -> Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 7) * 60 + (parts.minute ?? 0)
    }

    private func setReminder(_ minutes: Int?) {
        guard let minutes else {
            MorningReminder.off()
            reminder = -1
            return
        }
        reminder = minutes
        Task { @MainActor in blocked = await MorningReminder.set(minutes) == false }
    }

    // MARK: Abo

    @ViewBuilder private var premium: some View {
        if core.purchases.hasAccess {
            Text(core.purchases.developerUnlock ? T("me.test.on") : T("me.premium.on")).font(Face.body).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.vertical, 6)
            row(T("me.manage")) { showManage = true }
        } else {
            Text(T("me.premium.free", core.gate.freeScansLeft)).font(Face.body).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.vertical, 6)
            Button(T("me.premium.show")) { core.isPaywallPresented = true }.buttonStyle(.ink).padding(.vertical, 10)
            row(T("me.restore"), symbol: "") { restore() }
        }
    }

    private func restore() {
        Task { @MainActor in
            switch await core.purchases.restorePurchases() {
            case .restored: message = T("me.restore.done")
            case .notFound: message = T("me.restore.none")
            case .unreachable: message = T("me.restore.offline")
            case .cancelled: break
            }
        }
    }

    // MARK: Sicherung

    @ViewBuilder private var backupBlock: some View {
        Text(T("backup.footer")).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.vertical, 6)
        row(T("backup.save")) { makeBackup() }
            .fileExporter(isPresented: $showExport, document: exportDoc, contentType: .json, defaultFilename: T("backup.file")) { result in
                switch result {
                case .success: message = T("backup.saved", garments.count)
                // Selbst abgebrochen ist kein Fehler.
                case .failure(let error): if (error as? CocoaError)?.code != .userCancelled { message = T("backup.failed.save") }
                }
            }
        row(T("backup.load")) { showImport = true }
            .fileImporter(isPresented: $showImport, allowedContentTypes: [.json]) { result in load(result) }
    }

    @ViewBuilder private var helpBlock: some View {
        if let help = core.config.legal.support { row(T("me.help"), symbol: "arrow.up.right") { openURL(help) } }
        row(T("me.terms"), symbol: "arrow.up.right") { openURL(core.config.legal.terms) }
        version
    }

    private func makeBackup() {
        let backup = ClosetBackup(garments: garments, events: events, looks: looks)
        guard let data = try? ClosetBackup.encoder().encode(backup) else { message = T("backup.failed.save"); return }
        exportDoc = BackupDocument(data: data)
        showExport = true
    }

    private func load(_ result: Result<URL, Error>) {
        let url: URL
        switch result {
        case .success(let chosen): url = chosen
        case .failure(let error):
            // Selbst abgebrochen ist kein Fehler.
            if (error as? CocoaError)?.code != .userCancelled { message = T("backup.unreadable") }
            return
        }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let backup: ClosetBackup
        do {
            backup = try ClosetBackup.read(url)
        } catch {
            message = T((error as? ClosetBackup.ReadProblem) == .unreadable ? "backup.unreadable" : "backup.failed")
            return
        }
        // Hier gemeldet statt über `SaveNotice`: Die Dateiauswahl schließt sich gerade noch.
        guard let added = ClosetBackup.restore(backup, context: context) else {
            message = T("save.failed.title") + ". " + T("save.failed.body")
            return
        }
        Wardrobe.evaluate(context: context, badges: badges)
        message = T("backup.loaded", added)
    }

    // MARK: Datenschutz

    @ViewBuilder private var privacy: some View {
        Text(T("core.privacy.body", core.config.aiService.name)).font(Face.small).foregroundStyle(Tone.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.vertical, 6)
        if core.hasAIConsent {
            row(T("me.consent.withdraw", core.config.aiService.name), symbol: "") {
                core.withdrawAIConsent()
                message = T("me.consent.withdrawn")
            }
        }
        row(T("me.privacyPolicy"), symbol: "arrow.up.right") { openURL(core.config.legal.privacy) }
    }

    private func deleteAll() {
        guard Wardrobe.deleteAll(context: context, badges: badges) else { return }
        reminder = -1
        onDeleted()
        core.resetOnboarding()
    }

    /// Siebenmal antippen schaltet in Testfassungen (TestFlight, nie im App Store) den vollen Umfang frei.
    private var version: some View {
        let number = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        return Text(T("me.version", number)).font(Face.small).foregroundStyle(Tone.muted)
            .frame(minHeight: 44).contentShape(Rectangle()).padding(.top, 12)
            .onTapGesture {
                taps += 1
                guard taps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                taps = 0
                core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
            }
    }
}

/// Die Antworten aus dem Fragebogen in Worten.
enum StyleAnswers {
    /// Titel der gewählten Antworten zu einer Frage, in der Reihenfolge des Fragebogens.
    static func titles(_ question: String, _ answers: OnboardingAnswers) -> [String] {
        let chosen = Set(answers.list(question))
        return options(question).filter { chosen.contains($0.id) }.map(\.title)
    }

    static func options(_ question: String) -> [OnboardingOption] {
        guard let match = AppRecipe.questions.first(where: { $0.id == question }) else { return [] }
        switch match.kind {
        case .choice(let list), .multiChoice(let list): return list
        default: return []
        }
    }

    static func summary(_ answers: OnboardingAnswers) -> String { titles("style", answers).first ?? T("me.style.none") }
}

/// Antworten nachträglich ändern, ohne den Fragebogen von vorn zu beginnen.
struct StyleAnswersView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var answers = OnboardingStore.load()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(AppRecipe.questions) { question in
                        SectionTitle(question.title).padding(.top, 28).padding(.bottom, 12)
                        FlowLayout(spacing: 8) {
                            ForEach(StyleAnswers.options(question.id)) { option in
                                let on = answers.list(question.id).contains(option.id)
                                Button { pick(option.id, in: question) } label: { WordChoice(text: option.title, selected: on) }
                                    .buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
                            }
                        }
                    }
                }
                .padding(.horizontal, 24).padding(.bottom, 28)
            }
            .pageGround()
            .navigationTitle(T("me.style"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
        .presentationBackground(Tone.page)
    }

    private func pick(_ id: String, in question: OnboardingQuestion) {
        Haptics.tick()
        if case .multiChoice = question.kind {
            var list = answers.list(question.id)
            if let index = list.firstIndex(of: id) { list.remove(at: index) } else { list.append(id) }
            answers.values[question.id] = list.isEmpty ? nil : list.joined(separator: ",")
        } else {
            answers.values[question.id] = id
        }
        OnboardingStore.save(answers)
    }
}

/// Nach dem Fragebogen: die eigenen Antworten am roten Faden, sonst nichts.
struct StyleThreadView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var shown: OnboardingAnswers {
        // Nur für automatische Bildschirmfotos (`-seedDemo YES`): Beispiel-Antworten statt einer leeren Seite.
        guard answers.values.isEmpty, UserDefaults.standard.bool(forKey: "seedDemo") else { return answers }
        return OnboardingAnswers(values: ["style": "casual", "occasions": "work,casual", "colors": "neutral", "goal": "wear_more"])
    }

    private var lines: [String] {
        ["style", "occasions", "colors", "goal"].compactMap { key in
            let titles = StyleAnswers.titles(key, shown)
            return titles.isEmpty ? nil : titles.joined(separator: ", ")
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Wer alle Fragen überspringt, hat noch keinen Faden: Dann steht hier der erste Schritt statt einer leeren Seite.
                Text(lines.isEmpty ? T("today.empty.title") : T("plan.title")).font(Face.hero).tracking(-0.6).foregroundStyle(Tone.ink)
                    .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                Text(lines.isEmpty ? T("today.empty.body") : T("plan.sub")).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                if lines.isEmpty { GrowingThread().padding(.vertical, 24) }
                if !lines.isEmpty { VStack(alignment: .leading, spacing: 34) {
                    ForEach(lines, id: \.self) { line in
                        Text(line).font(.system(.title2, weight: .medium)).foregroundStyle(Tone.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.leading, 44).padding(.vertical, 40)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(alignment: .leading) {
                    ThreadLine(points: [CGPoint(x: 0.4, y: -0.02), CGPoint(x: 0.55, y: 0.14), CGPoint(x: 0.35, y: 0.38),
                                        CGPoint(x: 0.6, y: 0.64), CGPoint(x: 0.4, y: 0.86), CGPoint(x: 0.5, y: 0.97)])
                        .frame(width: 34)
                }
                .padding(.top, 16) }
                Text(T("plan.privacy")).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 24).padding(.top, 40).padding(.bottom, 20)
        }
        .pageGround()
        .underClock()
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.cta"), action: onContinue).buttonStyle(.ink)
                .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page).softEdge()
        }
        .onAppear { Haptics.success() }
    }
}
