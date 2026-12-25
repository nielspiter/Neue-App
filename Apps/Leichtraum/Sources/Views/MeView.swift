import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: das Warum, Erinnerung, Zeit pro Block, Premium, Zustimmung, Datenschutz und Löschen.
struct MeView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Space.finishedAt, order: .reverse) private var spaces: [Space]
    @AppStorage("leichtraum.reminder") private var reminder = false
    @AppStorage("leichtraum.reminderHour") private var hour = 18
    @State private var confirmDelete = false

    private var afterPhoto: UIImage? {
        spaces.first { $0.isFinished && $0.afterPhoto != nil }.flatMap { PhotoStore.image($0.afterPhoto) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let afterPhoto {
                        PhotoSlice(image: afterPhoto, top: 0.2, height: 0.43).accessibilityHidden(true).padding(.bottom, 14)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("me.why")).font(.body).foregroundStyle(Style.mute)
                        PageTitle(text: AppRecipe.goalText(OnboardingStore.load()["goal"]))
                        Text(T("me.why.sub")).font(.subheadline).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 8)
                    .padding(.horizontal, Style.gutter)
                    rows.padding(.horizontal, Style.gutter).padding(.top, 14)
                }
                .padding(.bottom, 28)
            }
            .leichtPage()
            .toolbar(.hidden, for: .navigationBar)
        }
        .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(CoreText.current("settings.delete.confirm"), role: .destructive) {
                deleteAll()
                core.resetOnboarding()
            }
        } message: { Text(CoreText.current("settings.delete.message")) }
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            reminderRow
            Hairline()
            LimitMenu { ValueRow(title: T("profile.session"), value: TimeText.limit($0)) }
            Hairline()
            Button { OnboardingStore.reset() } label: { ValueRow(title: T("profile.redo")) }.buttonStyle(.plain)
            Hairline()
            if core.purchases.hasAccess {
                NavigationLink { settings } label: { ValueRow(title: T("me.premium"), value: T("me.premium.active")) }.buttonStyle(.plain)
            } else {
                Button { core.isPaywallPresented = true } label: {
                    ValueRow(title: T("me.premium"), value: FreeText.left(core.gate.freeScansLeft))
                }
                .buttonStyle(.plain)
            }
            Hairline()
            NavigationLink { ConsentPage() } label: {
                ValueRow(title: T("me.consent"), value: T(core.hasAIConsent ? "me.consent.given" : "me.consent.none"))
            }
            .buttonStyle(.plain)
            Hairline()
            NavigationLink { settings } label: { ValueRow(title: T("me.privacy")) }.buttonStyle(.plain)
            Hairline()
            Button { confirmDelete = true } label: { ValueRow(title: CoreText.current("settings.delete")) }.buttonStyle(.plain)
        }
    }

    // MARK: Erinnerung

    private var reminderRow: some View {
        let isOn = Binding<Bool>(get: { reminder }, set: { reminder = $0; reschedule() })
        return HStack(spacing: 12) {
            if reminder {
                Menu {
                    Picker(T("profile.reminder.time"), selection: Binding<Int>(get: { hour }, set: { hour = $0; reschedule() })) {
                        ForEach([8, 12, 17, 18, 19, 20], id: \.self) { Text(HourText.clock($0)).tag($0) }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(T("profile.reminder.at", HourText.clock(hour))).font(.body).foregroundStyle(Style.ink)
                            .multilineTextAlignment(.leading)
                        Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute).accessibilityHidden(true)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityHint(T("profile.reminder.time"))
            } else {
                Text(T("profile.reminder")).font(.body).foregroundStyle(Style.ink).accessibilityHidden(true)
            }
            Spacer(minLength: 0)
            Toggle(T("profile.reminder"), isOn: isOn).labelsHidden().tint(Style.switchOn)
        }
        .padding(.vertical, 4)
        .frame(minHeight: 52)
    }

    private func reschedule() {
        Task { @MainActor in
            Reminders.cancel(["leichtraum.daily"])
            guard reminder else { return }
            if await Reminders.requestPermission() {
                await Reminders.scheduleDaily(id: "leichtraum.daily", hour: hour, minute: 0, title: "Leichtraum",
                                              body: T("rem.daily", AppRecipe.goalText(OnboardingStore.load()["goal"])))
            } else {
                reminder = false
            }
        }
    }

    // MARK: Datenschutz, Hilfe, Abo

    private var settings: some View {
        CoreSettingsView(onDeleteAllData: deleteAll) { EmptyView() }
            .scrollContentBackground(.hidden)
            .background(Style.soft.ignoresSafeArea())
            .navigationTitle(T("me.privacy"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
    }

    private func deleteAll() {
        try? context.delete(model: Space.self)
        try? context.delete(model: FocusSession.self)
        try? context.save()
        badges.reset()
        reminder = false
        hour = 18
        AppRecipe.alwaysKeep = []
        UserDefaults.standard.set(0, forKey: AppRecipe.limitKey)
        Reminders.cancel(["leichtraum.daily", "leichtraum.timer"])
    }
}

enum HourText {
    /// „18:00“ oder “6:00 PM”, wie am iPhone eingestellt.
    static func clock(_ hour: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}

/// Was übertragen wird und wie man die Zustimmung zurücknimmt.
struct ConsentPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL

    var body: some View {
        let service = core.config.aiService
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PageTitle(text: T(core.hasAIConsent ? "consent.title.given" : "consent.title.none")).padding(.top, 8)
                Text(T("privacy.sentence")).font(.body).foregroundStyle(Style.ink)
                Text(T("consent.note")).font(.body).foregroundStyle(Style.mute)
                Button { openURL(service.privacy) } label: {
                    ValueRow(title: String(format: CoreText.current("consent.privacyOf"), service.name), symbol: "arrow.up.right")
                }
                .buttonStyle(.plain)
                if core.hasAIConsent {
                    Button(String(format: CoreText.current("settings.consent.withdraw"), service.name)) { core.withdrawAIConsent() }
                        .buttonStyle(.soft)
                } else {
                    Text(String(format: CoreText.current("settings.consent.none"), service.name)).font(.subheadline).foregroundStyle(Style.mute)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Style.gutter)
            .padding(.bottom, 28)
        }
        .leichtPage()
        .navigationTitle(T("me.consent"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Style.page, for: .navigationBar)
    }
}
