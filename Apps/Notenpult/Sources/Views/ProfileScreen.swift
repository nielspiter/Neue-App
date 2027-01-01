import SwiftUI
import StoreKit
import UIKit
import PhotoCore

/// Profil: Üben, Erinnerung, Sprache und Aussehen, Abo, Daten und Rechtliches als ruhige Zeilen.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(PieceStore.self) private var store
    @Environment(TunerEngine.self) private var tuner
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage(Instrument.key) private var instrument = ""
    @AppStorage(AppRecipe.levelKey) private var level = ""
    @AppStorage(AppRecipe.minutesKey) private var minutes = 20
    @AppStorage(PracticeReminder.onKey) private var reminder = false
    @AppStorage(PracticeReminder.hourKey) private var hour = 18
    @AppStorage(PracticeReminder.minuteKey) private var minute = 0
    @AppStorage(AppSprache.key) private var language = ""
    @AppStorage(Aussehen.key) private var appearance = 0
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var denied = false
    @State private var paywall = false
    @State private var manage = false
    @State private var confirmDelete = false
    @State private var deletes = false
    @State private var message: String?
    @State private var versionTaps = 0

    var body: some View {
        PultPage(showsEnd: UserDefaults.standard.bool(forKey: "shotScroll")) {
            SheetHead(onClose: { dismiss() })
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                practice
                subscription.padding(.top, 28)
                data.padding(.top, 28)
                footer
            }
            .pultMargins()
            .padding(.top, Stil.underHead)
            .padding(.bottom, 10)
        }
        .pultBackground()
        .fullScreenCover(isPresented: $paywall) { Bezahlseite { paywall = false } }
        .manageSubscriptionsSheet(isPresented: $manage)
        // Erst wenn das Blatt zu ist: Danach beginnt die App von vorn.
        .sheet(isPresented: $confirmDelete, onDismiss: { if deletes { deleteAll() } }) {
            DeleteSheet {
                deletes = $0
                confirmDelete = false
            }
        }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.done"), role: .cancel) {}
        }
        .task { await checkNotifications() }
        .task {
            // Nur für Bildschirmfotos: die Rückfrage vor dem Löschen.
            guard UserDefaults.standard.bool(forKey: "shotDelete") else { return }
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            confirmDelete = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in Task { await checkNotifications() } }
    }

    // MARK: Üben

    private var practice: some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(T("tab.profile"))
            Menu {
                Picker(selection: $instrument) {
                    ForEach(Instrument.allCases) { Text($0.title).tag($0.rawValue) }
                } label: { EmptyView() }
            } label: { ChoiceRow(title: T("profile.instrument"), value: Instrument(rawValue: instrument)?.title ?? T("profile.none")) }
            Hairline()
            Menu {
                Picker(selection: $level) {
                    ForEach(Level.all, id: \.self) { Text(Level.title($0)).tag($0) }
                } label: { EmptyView() }
            } label: { ChoiceRow(title: T("result.level"), value: level.isEmpty ? T("profile.none") : Level.title(level)) }
            Hairline()
            StepRow(title: T("profile.goal"), value: "\(minutes)") { minutes = min(max(minutes + $0 * 5, 5), 240) }
            Hairline()
            StepRow(title: T("tuner.a4"), value: "\(Int(tuner.a4.rounded()))") { tuner.setA4(tuner.a4 + Double($0)) }
            Hairline()
            SwitchRow(title: T("profile.reminder"), isOn: Binding(get: { reminder && !denied }, set: { setReminder($0) }))
                .accessibilityIdentifier("reminder")
            if denied {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(T("profile.reminder.denied")).fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.pultLink)
            } else if reminder {
                DateRow(title: T("profile.reminder.time"), value: time.wrappedValue.local(.dateTime.hour().minute())) { DatePicker(T("profile.reminder.time"), selection: time, displayedComponents: .hourAndMinute) }
            }
            Hairline()
            settings
        }
    }

    @ViewBuilder
    private var settings: some View {
        Menu {
            Picker(selection: Binding(get: { language }, set: { choose($0) })) {
                Text(T("language.system")).tag("")
                ForEach(AppSprache.supported, id: \.self) { Text(AppSprache.nativeName($0)).tag($0) }
            } label: { EmptyView() }
        } label: { ChoiceRow(title: T("profile.language"), value: language.isEmpty ? T("language.system") : AppSprache.nativeName(language)) }
        if !language.isEmpty { small(T("profile.language.footer")).padding(.bottom, 10) }
        Hairline()
        Menu {
            Picker(selection: $appearance) {
                ForEach(0...2, id: \.self) { Text(Aussehen.title($0)).tag($0) }
            } label: { EmptyView() }
        } label: { ChoiceRow(title: T("profile.look"), value: Aussehen.title(appearance)) }
        if LookVariant.isTestBuild {
            Hairline()
            lookMenu
        }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung des Pults.
    private var lookMenu: some View {
        let chosen: LookVariant = LookVariant(rawValue: lookRaw) ?? .classic
        return Menu {
            Picker(selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            } label: { EmptyView() }
        } label: { ChoiceRow(title: T("look.title"), value: chosen.title) }
            .accessibilityIdentifier("profile.lookVariant")
    }

    // MARK: Abo

    private var subscription: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: T("paywall.headline"), sub: T(core.purchases.hasAccess ? "premium.active" : "paywall.free"), style: .title2).padding(.bottom, 4)
            if !core.purchases.hasAccess {
                action(T("premium.show"), nil, isBlue: true) { paywall = true }
                Hairline()
            }
            action(T("premium.manage"), nil) { manage = true }
            Hairline()
            action(T("premium.restore"), nil, isBlue: true, goesOn: false) {
                Task {
                    let outcome = await core.purchases.restorePurchases()
                    message = outcome == .restored ? T("premium.restored") : RestoreNote.failed(outcome)?.text
                }
            }
        }
    }

    // MARK: Daten

    private var data: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: T("profile.data"), sub: T("profile.privacy"), style: .title2).padding(.bottom, 4)
            if core.hasAIConsent {
                action(T("consent.withdraw"), T("consent.withdraw.sub", core.config.aiService.name), isBlue: true, goesOn: false) { core.withdrawAIConsent() }
                Hairline()
            }
            action(T("delete.action"), nil, isBlue: true, goesOn: false) { confirmDelete = true }.accessibilityIdentifier("deleteAll")
            Hairline()
            action(T("legal.privacy"), nil) { openURL(core.config.legal.privacy) }
            Hairline()
            action(T("legal.ai", core.config.aiService.name), nil) { openURL(core.config.aiService.privacy) }
            Hairline()
            action(T("legal.terms"), nil) { openURL(core.config.legal.terms) }
            if let support = core.config.legal.support {
                Hairline()
                action(T("legal.support"), nil) { openURL(support) }
            }
        }
    }

    private var footer: some View {
        Text(T("profile.version", Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"))
            .stil(.subheadline, .regular, Stil.muted)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
            .onTapGesture {
                // Testzugang nur in TestFlight und Entwicklung (der Kern sperrt ihn sonst).
                versionTaps += 1
                guard versionTaps >= 7, core.purchases.canUseDeveloperUnlock else { return }
                versionTaps = 0
                core.purchases.setDeveloperUnlock(!core.purchases.developerUnlock)
                Haptics.success()
            }
    }

    // MARK: Zeilen

    private func small(_ text: String) -> some View {
        Text(text).stil(.subheadline, .regular, Stil.muted)
    }

    /// Handlungen sind blau, Seiten dunkel mit Pfeil.
    private func action(_ title: String, _ sub: String?, isBlue: Bool = false, goesOn: Bool = true, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).stil(.body, .regular, isBlue ? Stil.accent : Stil.ink)
                    if let sub { small(sub) }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if goesOn { Pfeil(art: .next) }
            }
            .padding(.vertical, 15)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Wirkung

    private var time: Binding<Date> {
        Binding(
            get: { TextLanguage.calendar.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = TextLanguage.calendar.dateComponents([.hour, .minute], from: date)
                hour = parts.hour ?? 18
                minute = parts.minute ?? 0
                Task { await PracticeReminder.refresh() }
            }
        )
    }

    private func setReminder(_ on: Bool) {
        denied = false
        reminder = on
        Task { denied = await PracticeReminder.set(on) == .denied }
    }

    /// In den Einstellungen erlaubt oder abgeschaltet: Der Schalter zeigt, was wirklich gilt.
    private func checkNotifications() async {
        if case .none = await Reminders.promise() { denied = denied || reminder } else { denied = false }
    }

    private func choose(_ code: String) {
        AppSprache.applyToSystem(code)
        language = code
    }

    private func deleteAll() {
        DataEraser.erase(store, tuner: tuner)
        dismiss()
        core.resetOnboarding()
    }
}

/// Rückfrage vor dem Löschen: was geht, was bleibt. Beide Knöpfe stehen fest darunter, auch wenn der Text bei großer Schrift rollt.
struct DeleteSheet: View {
    /// `true` = wirklich löschen.
    let onAnswer: (Bool) -> Void
    @State private var text: CGFloat = 220
    @State private var buttons: CGFloat = 140

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    PultTitle(T("delete.title"))
                    Text(T("delete.message")).stil()
                    Text(T("delete.keeps")).stil(.subheadline, .regular, Stil.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .pultMargins()
                .padding(.top, 28)
                .padding(.bottom, 20)
                .background(GeometryReader { geo in
                    Color.clear.onAppear { text = geo.size.height }.onChange(of: geo.size.height) { _, new in text = new }
                })
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 12) {
                Button(T("delete.confirm")) { onAnswer(true) }.buttonStyle(PultButtonStyle(kind: .danger)).accessibilityIdentifier("confirmDelete")
                Button(T("delete.cancel")) { onAnswer(false) }.buttonStyle(.pultSecondary).accessibilityIdentifier("cancelDelete")
            }
            .pultLargeLabel()
            .pultMargins()
            .padding(.bottom, 12)
            .background(GeometryReader { geo in
                Color.clear.onAppear { buttons = geo.size.height }.onChange(of: geo.size.height) { _, new in buttons = new }
            })
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(Stil.sheet.ignoresSafeArea())
        .presentationDetents([.height(text + buttons)])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(28)
        .presentationBackground(Stil.sheet)
    }
}

/// Niveau, aus der Auswertung oder dem Profil.
enum Level {
    static let all = ["beginner", "elementary", "intermediate", "advanced"]

    static func title(_ raw: String) -> String {
        switch raw {
        case "beginner": return T("q.level.beginner")
        case "elementary": return T("q.level.elementary")
        case "intermediate": return T("q.level.intermediate")
        case "advanced": return T("q.level.advanced")
        default: return T("level.unknown")
        }
    }
}
