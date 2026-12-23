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
    @State private var denied = false
    @State private var paywall = false
    @State private var manage = false
    @State private var confirmDelete = false
    @State private var message: String?
    @State private var versionTaps = 0

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: nil, onClose: { dismiss() })
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 34) {
                        practice
                        settings
                        subscription
                        data
                        legal
                        footer.id("end")
                    }
                    .pultMargins()
                    .padding(.top, 6)
                    .padding(.bottom, 32)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .task {
                    // Nur für Bildschirmfotos: der untere Teil.
                    guard UserDefaults.standard.bool(forKey: "shotScroll") else { return }
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    proxy.scrollTo("end", anchor: .bottom)
                }
            }
        }
        .pultBackground()
        .fullScreenCover(isPresented: $paywall) { Bezahlseite { paywall = false } }
        .manageSubscriptionsSheet(isPresented: $manage)
        .confirmationDialog(T("delete.title"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("delete.confirm"), role: .destructive, action: deleteAll)
        } message: {
            Text(T("delete.message"))
        }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(T("common.done"), role: .cancel) {}
        }
        .task { await checkNotifications() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in Task { await checkNotifications() } }
    }

    // MARK: Üben

    private var practice: some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(T("tab.profile")).padding(.bottom, 10)
            Menu {
                Picker(selection: $instrument) {
                    ForEach(Instrument.allCases) { Text($0.title).tag($0.rawValue) }
                } label: { EmptyView() }
            } label: { ChoiceRow(title: T("profile.instrument"), value: Instrument(rawValue: instrument)?.title ?? T("profile.none"), color: Stil.muted) }
            Hairline()
            Menu {
                Picker(selection: $level) {
                    ForEach(Level.all, id: \.self) { Text(Level.title($0)).tag($0) }
                } label: { EmptyView() }
            } label: { ChoiceRow(title: T("result.level"), value: level.isEmpty ? T("profile.none") : Level.title(level), color: Stil.muted) }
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
                DatePicker(selection: time, displayedComponents: .hourAndMinute) {
                    Text(T("profile.reminder.time")).font(Stil.text(.body)).foregroundStyle(Stil.ink)
                }
                .tint(Stil.accentFill)
                .frame(minHeight: 52)
            }
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 0) {
            Menu {
                Picker(selection: Binding(get: { language }, set: { choose($0) })) {
                    Text(T("language.system")).tag("")
                    ForEach(AppSprache.supported, id: \.self) { Text(AppSprache.nativeName($0)).tag($0) }
                } label: { EmptyView() }
            } label: { ChoiceRow(title: T("profile.language"), value: language.isEmpty ? T("language.system") : AppSprache.nativeName(language), color: Stil.muted) }
            if !language.isEmpty { small(T("profile.language.footer")).padding(.bottom, 10) }
            Hairline()
            Menu {
                Picker(selection: $appearance) {
                    ForEach(0...2, id: \.self) { Text(Aussehen.title($0)).tag($0) }
                } label: { EmptyView() }
            } label: { ChoiceRow(title: T("profile.look"), value: Aussehen.title(appearance), color: Stil.muted) }
        }
    }

    // MARK: Abo

    private var subscription: some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(T("paywall.headline"), style: .title2)
            small(T(core.purchases.hasAccess ? "premium.active" : "paywall.free")).padding(.top, 6).padding(.bottom, 8)
            if !core.purchases.hasAccess {
                action(T("premium.show"), nil, color: Stil.accent) { paywall = true }
                Hairline()
            }
            action(T("premium.manage"), nil) { manage = true }
            Hairline()
            action(T("premium.restore"), nil) {
                Task { message = await core.purchases.restore() ? T("premium.restored") : T("pay.restore.none.message") }
            }
        }
    }

    // MARK: Daten

    private var data: some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(T("profile.data"), style: .title2)
            small(T("profile.privacy")).padding(.top, 6).padding(.bottom, 8)
            if core.hasAIConsent {
                action(T("consent.withdraw"), T("consent.withdraw.sub", core.config.aiService.name)) { core.withdrawAIConsent() }
                Hairline()
            }
            action(T("delete.action"), nil) { confirmDelete = true }.accessibilityIdentifier("deleteAll")
        }
    }

    private var legal: some View {
        VStack(alignment: .leading, spacing: 0) {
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
            .font(Stil.text(.footnote))
            .foregroundStyle(Stil.muted)
            .frame(minHeight: 44)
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
        Text(text).font(Stil.text(.footnote)).foregroundStyle(Stil.muted).fixedSize(horizontal: false, vertical: true)
    }

    private func action(_ title: String, _ sub: String?, color: Color = Stil.ink, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Stil.text(.body)).foregroundStyle(color)
                    if let sub { small(sub) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .medium)).foregroundStyle(Stil.muted).accessibilityHidden(true)
            }
            .padding(.vertical, 10)
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Wirkung

    private var time: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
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
        store.deleteAll()
        Reminders.cancel([PracticeReminder.id])
        core.withdrawAIConsent()
        let values = UserDefaults.standard
        for key in [PracticeReminder.onKey, PracticeReminder.hourKey, PracticeReminder.minuteKey, Instrument.key, AppRecipe.levelKey, AppRecipe.minutesKey,
                    Aussehen.key, TunerEngine.a4Key] { values.removeObject(forKey: key) }
        tuner.setA4(NoteMath.defaultA4)
        dismiss()
        core.resetOnboarding()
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
