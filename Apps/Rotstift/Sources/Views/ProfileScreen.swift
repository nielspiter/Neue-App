import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Profil: Notenschlüssel als Reihe gleicher Felder, Lernprofile, Sprache, Premium und was das iPhone verlässt.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    // Eigene Schlüssel beobachten, damit die Felder nach dem Ändern im Notenschlüssel sofort stimmen.
    @AppStorage(GradingScale.changeKey) private var scaleChange = 0
    @State private var status = PremiumStatus.none
    @State private var showManage = false
    @State private var path: [Route] = []

    enum Route: Hashable { case grading, key, learners, help }

    private var scale: GradingScale { GradingScale(rawValue: scaleRaw) ?? GradingScale.current }
    private var pass: Double { passMark > 0 ? passMark : GradingScale.defaultPassMark }

    var body: some View {
        NavigationStack(path: $path) {
            MarginPage(plain: true) {
                PageTitle(T("tab.profile"))
            } lined: {
                grading
                general
                divider
                premium
                divider
                privacy
                divider
                MarginRow(vertical: 6) {
                    NavigationLink(value: Route.help) { MarginLinkLabel(title: T("profile.help")) }.buttonStyle(.plain)
                }
                .padding(.bottom, 24)
            }
            .rootPage()
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .grading: GradingPage()
                case .key: GradingKeyView(scale: scale, passMark: pass)
                case .learners: LearnersPage()
                case .help: HelpPage()
                }
            }
        }
        .manageSubscriptionsSheet(isPresented: $showManage)
        .task(id: core.purchases.isPremium) { status = await PremiumStatus.load(core.purchases) }
        .onChange(of: showManage) { _, open in
            // Zurück von Apples Seite: vielleicht ist gekündigt oder gewechselt.
            if !open { Task { status = await PremiumStatus.load(core.purchases) } }
        }
    }

    private var divider: some View { HairLine().padding(.horizontal, Raster.side).padding(.vertical, 12) }

    // MARK: Notenschlüssel

    private var grading: some View {
        MarginRow(vertical: 10) {
            NavigationLink(value: Route.grading) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        BlockTitle(T("profile.grading")).frame(maxWidth: .infinity, alignment: .leading)
                        RowChevron()
                    }
                    .frame(minHeight: 44)
                    GradeFields(scale: scale, passMark: pass, change: scaleChange)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Lernprofile und Sprache

    private var general: some View {
        VStack(alignment: .leading, spacing: 0) {
            MarginRow(vertical: 3) {
                NavigationLink(value: Route.learners) {
                    MarginLinkLabel(title: T("profile.learners.header"), value: "\(max(1, learnerCount))")
                }
                .buttonStyle(.plain)
            }
            MarginRow(vertical: 3) {
                Menu {
                    Picker(T("profile.language"), selection: $language) {
                        Text(T("profile.language.system")).tag("")
                        ForEach(AppSprache.supported, id: \.self) { code in Text(AppSprache.nativeName(code)).tag(code) }
                    }
                } label: {
                    MarginLinkLabel(title: T("profile.language"), value: languageName)
                }
            }
            if LookVariant.isTestBuild { lookRow }
        }
        .padding(.top, 6)
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung von „Heute“.
    private var lookRow: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return MarginRow(vertical: 3) {
            Menu {
                Picker(T("look.title"), selection: $lookRaw) {
                    ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                }
            } label: {
                MarginLinkLabel(title: T("look.title"), value: chosen.title)
            }
            .accessibilityIdentifier("profile.lookVariant")
        }
    }

    private var languageName: String {
        AppSprache.supported.contains(language) ? AppSprache.nativeName(language) : T("profile.language.system")
    }

    // MARK: Premium

    private var premium: some View {
        VStack(alignment: .leading, spacing: 0) {
            MarginRow(vertical: 4) {
                VStack(alignment: .leading, spacing: 3) {
                    BlockTitle(T("premium.title"))
                    Text(premiumLine).sized(15).foregroundStyle(Color.subtleText).wraps()
                }
            }
            if core.purchases.developerUnlock && !core.purchases.isPremium {
                MarginRow(vertical: 3) {
                    Button { core.purchases.setDeveloperUnlock(false) } label: {
                        MarginLinkLabel(title: CoreText.current("settings.devOff"))
                    }
                    .buttonStyle(.plain)
                }
            } else if !core.purchases.isPremium && status == .none {
                MarginRow(vertical: 3) {
                    Button { core.isPaywallPresented = true } label: {
                        MarginLinkLabel(title: CoreText.current("settings.getPremium"))
                    }
                    .buttonStyle(.plain)
                }
            }
            // Kündigen ist immer einen Fingertipp entfernt (Messlatte A6).
            MarginRow(vertical: 3) {
                Button { showManage = true } label: { MarginLinkLabel(title: T("premium.manage")) }.buttonStyle(.plain)
            }
        }
    }

    private var premiumLine: String {
        if let line = status.line { return line }
        if core.purchases.isPremium { return CoreText.current("settings.premiumActive") }
        if core.purchases.developerUnlock { return CoreText.current("settings.devActive") }
        return T("home.free", core.gate.freeScansLeft)
    }

    // MARK: Datenschutz

    private var privacy: some View {
        VStack(alignment: .leading, spacing: 0) {
            MarginRow(vertical: 4) {
                BlockTitle(T("privacy.leaves"))
            }
            RedactedHead()
            MarginRow(vertical: 4) {
                Text(T("home.privacy", core.config.aiService.name)).sized(15).foregroundStyle(Color.ink).wraps()
            }
            MarginRow(vertical: 3) {
                if core.hasAIConsent {
                    Button { Haptics.tick(); core.withdrawAIConsent() } label: { MarginLinkLabel(title: T("privacy.withdraw")) }
                        .buttonStyle(.plain)
                } else {
                    Text(String(format: CoreText.current("settings.consent.none"), core.config.aiService.name))
                        .sized(15).foregroundStyle(Color.subtleText).wraps().padding(.vertical, 8)
                }
            }
        }
    }
}

/// Der Schlüssel als Reihe gleich breiter Felder mit den Grenzen darunter; bei großer Schrift als Zeilen.
struct GradeFields: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let scale: GradingScale
    let passMark: Double
    /// Nur damit ein eigener Schlüssel nach dem Ändern neu gezeichnet wird.
    var change = 0

    struct Field: Identifiable {
        let id: Int
        let value: String
        let from: Double
    }

    /// Felder von der besten zur schwächsten Note; leer bei gleichmäßigen Schlüsseln und bei 0 bis 15 Punkten (16 Felder
    /// wären unlesbar schmal), dort steht nur der Name.
    static func fields(_ scale: GradingScale, passMark: Double, defaults: UserDefaults = .standard) -> [Field] {
        guard !scale.isLinear, scale != .points else { return [] }
        let limits = scale.thresholds(passMark: passMark, defaults: defaults)
        return (0...limits.count).map { index in
            let from = index < limits.count ? limits[index] : 0
            let value = scale == .portugal ? 5 - index : index + 1
            return Field(id: index, value: String(value), from: from)
        }
    }

    static func region(_ scale: GradingScale) -> String? {
        switch scale {
        case .germany: return "DE"
        case .austria: return "AT"
        case .portugal: return "PT"
        default: return nil
        }
    }

    private var caption: String {
        if GradingScale.customLimits(for: scale) != nil { return T("key.caption", T("scale.source.custom")) }
        let name = GradeFields.region(scale).flatMap { AppSprache.locale.localizedString(forRegionCode: $0) }
        return T("key.caption", name ?? scale.title)
    }

    var body: some View {
        let fields = GradeFields.fields(scale, passMark: passMark)
        VStack(alignment: .leading, spacing: 8) {
            if fields.isEmpty {
                Text(scale.title).sized(17).foregroundStyle(Color.ink).wraps()
            } else if typeSize.isLarge {
                ForEach(fields) { field in
                    HStack(spacing: 14) {
                        Text(field.value).sized(17, .semibold)
                        Text(field.from.percentExact).sized(17).foregroundStyle(Color.subtleText)
                    }
                    .monospacedDigit()
                }
                Text(caption).sized(15).foregroundStyle(Color.subtleText).wraps()
            } else {
                HStack(spacing: 3) { ForEach(fields) { field in column(field) } }
                Text(caption).sized(15).foregroundStyle(Color.subtleText).wraps()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(fields.isEmpty ? scale.title
            : caption + ": " + fields.map { $0.value + ", " + $0.from.percentExact }.joined(separator: "; "))
    }

    private func column(_ field: Field) -> some View {
        VStack(spacing: 6) {
            Text(field.value).sized(17, .semibold).foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, minHeight: 42)
                .background(Color.boxRight, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            Text(field.from.percentExact).sized(13).foregroundStyle(Color.subtleText).lineLimit(1).minimumScaleFactor(0.6)
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity)
    }
}

/// Notensystem und Bestehensgrenze.
struct GradingPage: View {
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(GradingScale.changeKey) private var scaleChange = 0

    private var scale: Binding<GradingScale> {
        Binding(get: { GradingScale(rawValue: scaleRaw) ?? GradingScale.current }, set: { scaleRaw = $0.rawValue })
    }

    private var pass: Double { passMark > 0 ? passMark : GradingScale.defaultPassMark }

    /// Ob ein eigener Schlüssel der Schule gilt; dann wirkt die Bestehensgrenze nicht (Rotstift-P8).
    private var usesCustomKey: Bool {
        _ = scaleChange
        return GradingScale.customLimits(for: scale.wrappedValue) != nil
    }

    var body: some View {
        let current = scale.wrappedValue
        MarginPage(plain: true) {
            MarginRow(vertical: 10) {
                Menu {
                    Picker(T("profile.scale"), selection: scale) {
                        ForEach(GradingScale.allCases) { Text($0.title).tag($0) }
                    }
                } label: {
                    MarginLinkLabel(title: T("profile.scale"), detail: current.title)
                }
            }
            if current.hasPassMark {
                if usesCustomKey {
                    // Mit eigenem Schlüssel stehen die Grenzen im Schlüssel; ein Regler ohne Wirkung wäre irreführend.
                    note(T("profile.pass.custom"))
                } else {
                    MarginRow(vertical: 10) {
                        Stepper(value: Binding(get: { pass }, set: { passMark = $0 }), in: 40...60, step: 5) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(T("profile.pass")).sized(17, .semibold).wraps()
                                Text(pass.percentText).sized(15).monospacedDigit().foregroundStyle(Color.subtleText)
                            }
                        }
                    }
                }
            }
            MarginRow(vertical: 10) {
                NavigationLink(value: ProfileScreen.Route.key) { MarginLinkLabel(title: T("profile.key")) }.buttonStyle(.plain)
            }
            note(current.hasPassMark && !usesCustomKey ? T("profile.grading.footer") : T("profile.grading.footer.plain"))
        }
        .childPage(T("profile.grading"))
    }

    private func note(_ text: String) -> some View {
        MarginRow(vertical: 10) { Text(text).sized(15).foregroundStyle(Color.subtleText).wraps() }
    }
}

/// Anzahl der Lernprofile (Tier-Symbole, keine Namen).
struct LearnersPage: View {
    @AppStorage(Learner.countKey) private var learnerCount = 1

    var body: some View {
        MarginPage(plain: true) {
            MarginRow(vertical: 12) {
                Stepper(value: $learnerCount, in: 1...Learner.allCases.count) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("profile.learners")).sized(17, .semibold).wraps()
                        Text("\(max(1, learnerCount))").sized(17).monospacedDigit().foregroundStyle(Color.subtleText)
                    }
                }
            }
            ForEach(Learner.allCases.prefix(max(1, learnerCount))) { learner in
                MarginRow(vertical: 8) {
                    Label(learner.title, systemImage: learner.symbol).sized(17).foregroundStyle(Color.ink)
                }
            }
            MarginRow(vertical: 12) {
                Text(T("profile.learners.footer")).sized(15).foregroundStyle(Color.subtleText).wraps()
            }
        }
        .childPage(T("profile.learners.header"))
    }
}

/// Der ganze Notenschlüssel zum Nachsehen und Anpassen.
struct GradingKeyView: View {
    let scale: GradingScale
    let passMark: Double

    @State private var limits: [Double] = []
    @State private var custom = false

    var body: some View {
        MarginPage(plain: true) {
            if scale.isLinear {
                linear
            } else {
                MarginRow(vertical: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle(isOn: Binding(get: { custom }, set: { setCustom($0) })) {
                            Text(T("key.custom")).sized(17, .semibold).wraps()
                        }
                        .tint(Color.subtleText)
                        Text(T("key.custom.footer")).sized(15).foregroundStyle(Color.subtleText).wraps()
                    }
                }
                ForEach(0...limits.count, id: \.self) { index in row(index) }
                MarginRow(vertical: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        // Sonst wirkt es wie ein Fehler, wenn 66,7 % noch keine Drei ist, die ab 67 % beginnt.
                        if let example = GradingKeyView.roundingExample(limits) {
                            Text(T("key.rounding", example.below.percentExact, example.limit.percentExact)).wraps()
                        }
                        Text(T("key.footer")).wraps()
                    }
                    .sized(15).foregroundStyle(Color.subtleText)
                }
            }
        }
        .childPage(scale.title)
        .onAppear {
            custom = GradingScale.customLimits(for: scale) != nil
            limits = scale.thresholds(passMark: passMark)
        }
    }

    /// Beispiel zur Rundungsregel: ein Wert knapp unter der mittleren Grenze.
    static func roundingExample(_ limits: [Double]) -> (below: Double, limit: Double)? {
        guard !limits.isEmpty else { return nil }
        let limit = limits[limits.count / 2]
        return (limit - 0.3, limit)
    }

    private func setCustom(_ on: Bool) {
        custom = on
        if on {
            GradingScale.setCustomLimits(limits, for: scale)
        } else {
            GradingScale.setCustomLimits(nil, for: scale)
            limits = scale.defaultThresholds(passMark: passMark)
        }
    }

    /// Gleichmäßige Schlüssel haben keine Grenzen zum Einstellen: Beispiele und Erklärung statt einer Liste.
    @ViewBuilder private var linear: some View {
        if scale != .percent {
            ForEach([100.0, 90, 75, 60, 50, 25, 0], id: \.self) { percent in
                MarginRow(vertical: 8) { line(scale.grade(percent: percent).short, "", percent.percentText) }
            }
        }
        MarginRow(vertical: 12) {
            Text(scale.linearExplanation).sized(15).foregroundStyle(Color.subtleText).wraps()
        }
    }

    private func line(_ grade: String, _ word: String, _ limit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(word.isEmpty ? grade : grade + "  " + word).sized(17, .semibold).monospacedDigit().foregroundStyle(Color.ink).wraps()
            Text(limit).sized(15).monospacedDigit().foregroundStyle(Color.subtleText).wraps()
        }
        .accessibilityElement(children: .combine)
    }

    private func row(_ index: Int) -> some View {
        let isLast = index >= limits.count
        let lower = isLast ? 0 : limits[index]
        let grade = scale.grade(percent: isLast ? 0 : lower + 0.01, passMark: passMark)
        let label = line("\(grade.value)", grade.word, isLast ? T("key.below", (limits.last ?? 0).points) : T("key.from", lower.points))
        return MarginRow(vertical: 8) {
            if custom && !isLast {
                Stepper(value: binding(index), in: range(index), step: 1) { label }
            } else {
                label
            }
        }
    }

    private func binding(_ index: Int) -> Binding<Double> {
        Binding(get: { index < limits.count ? limits[index] : 0 }, set: { value in
            guard index < limits.count else { return }
            limits[index] = value
            GradingScale.setCustomLimits(limits, for: scale)
        })
    }

    private func range(_ index: Int) -> ClosedRange<Double> {
        let upper = index == 0 ? 100.0 : limits[index - 1] - 1
        let floor = index == limits.count - 1 ? 1.0 : limits[index + 1] + 1
        return floor...max(floor, upper)
    }
}

/// Hilfe, Rechtliches und ganz unten, als Einziges in Rot, „Alle Daten löschen“.
struct HelpPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @AppStorage(GradingScale.storageKey) private var scaleRaw = ""
    @AppStorage(GradingScale.passMarkKey) private var passMark = 0.0
    @AppStorage(Learner.countKey) private var learnerCount = 1
    @State private var confirmDelete = false
    @State private var isRestoring = false
    @State private var feedback: Feedback?
    @State private var versionTaps = 0

    private struct Feedback: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    var body: some View {
        MarginPage(plain: true) {
            if let support = core.config.legal.support {
                row(CoreText.current("settings.support")) { openURL(support) }
            }
            row(T("profile.redo")) { OnboardingStore.reset() }
            row(CoreText.current("paywall.restore")) { Task { await restore() } }.disabled(isRestoring)
            row(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) }
            row(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
            row(String(format: CoreText.current("consent.privacyOf"), core.config.aiService.name)) {
                openURL(core.config.aiService.privacy)
            }
            version
            MarginRow(vertical: 14) {
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(CoreText.current("settings.delete")).sized(17).foregroundStyle(Color.danger).wraps()
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .childPage(T("profile.help"))
        .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(CoreText.current("settings.delete.confirm"), role: .destructive) {
                deleteAll()
                core.resetOnboarding()
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(CoreText.current("settings.delete.message"))
        }
        .alert(item: $feedback) { info in
            Alert(title: Text(info.title), message: Text(info.text), dismissButton: .cancel(Text(T("common.close"))))
        }
    }

    private func row(_ title: String, action: @escaping () -> Void) -> some View {
        MarginRow(vertical: 4) {
            Button(action: action) { MarginLinkLabel(title: title) }.buttonStyle(.plain)
        }
    }

    /// Siebenmal tippen schaltet im TestFlight-Bau den Testzugang um (wie im Kern).
    private var version: some View {
        MarginRow(vertical: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(core.config.displayName + " · " + String(format: CoreText.current("settings.version"), HelpPage.appVersion))
                if core.analysis.isDemo { Text(CoreText.current("settings.demoMode")) }
            }
            .sized(13).foregroundStyle(Color.subtleText).wraps()
            .contentShape(Rectangle())
            .onTapGesture {
                versionTaps += 1
                guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                versionTaps = 0
                core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                Haptics.success()
            }
        }
    }

    private static var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private func restore() async {
        guard !isRestoring else { return }
        isRestoring = true
        let outcome = await core.purchases.restorePurchases()
        isRestoring = false
        if outcome == .restored {
            Haptics.success()
            feedback = Feedback(title: CoreText.current("settings.premiumActive"), text: "")
        } else if let text = RestoreText(outcome) {
            feedback = Feedback(title: text.title, text: text.text)
        }
    }

    private func deleteAll() {
        // Lässt sich nicht löschen: Alles bleibt, wie es war, und die App sagt es.
        guard let all = try? context.fetch(FetchDescriptor<Correction>()), FollowUp.delete(all, in: context) else {
            Sicherungsfehler.zeigenNichtGeloescht()
            return
        }
        // Dann alle Erinnerungen abbestellen (auch zu früher gelöschten Arbeiten) und das Lernziel-Protokoll leeren (Rotstift-P6).
        FollowUp.cancelAllReminders()
        UndoCenter.shared.clear()
        badges.reset()
        scaleRaw = ""
        passMark = 0
        GradingScale.allCases.forEach { GradingScale.setCustomLimits(nil, for: $0) }
        learnerCount = 1
        Learner.remember(nil)
        LookVariant.reset()
    }
}
