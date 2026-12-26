import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: das Warum, Zeit pro Block, Erinnerung, Premium. Zustimmung und Löschen liegen unter „Datenschutz und Hilfe“.
struct MeView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \Space.finishedAt, order: .reverse) private var spaces: [Space]
    @AppStorage("leichtraum.reminder") private var reminder = false
    @AppStorage("leichtraum.reminderHour") private var hour = 18
    @AppStorage(AppRecipe.limitKey) private var storedLimit = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    private var photoRoom: Space? { spaces.first { $0.isFinished && $0.afterPhoto != nil } }
    private var afterPhoto: UIImage? { PhotoStore.image(photoRoom?.afterPhoto) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let afterPhoto {
                        PhotoSlice(image: afterPhoto, top: 0.26, height: 0.28).accessibilityHidden(true).padding(.bottom, 2)
                    }
                    freeShelves.padding(.bottom, 14)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("me.why")).font(.body).foregroundStyle(Style.mute)
                        PageTitle(text: AppRecipe.goalText(OnboardingStore.load()["goal"]))
                        Text(T("me.why.sub")).font(.subheadline).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 8)
                    .padding(.horizontal, Style.gutter)
                    timeChoice.padding(.horizontal, Style.gutter).padding(.top, 20)
                    rows.padding(.horizontal, Style.gutter).padding(.top, 12)
                }
                .padding(.bottom, 28)
            }
            .leichtPage()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Ein Fach mit der einen Zahl, die zählt: so viele Fächer haben wieder Platz.
    @ViewBuilder private var freeShelves: some View {
        let count = spaces.reduce(0) { $0 + $1.goneZones.count }
        if count == 0 {
            VStack(alignment: .leading, spacing: 10) {
                FloorExample(top: 0.58, height: 0.34)
                Text(T("me.shelves.none")).font(.subheadline).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
            }
        } else {
            // Fächer des Raums im Foto als Streifen unter dem Foto, darunter die Summe.
            VStack(spacing: 2) {
                if !typeSize.isAccessibilitySize {
                    ForEach(Array(latestShelves.enumerated()), id: \.offset) { _, name in
                        FreeShelf(name: name).frame(height: 40)
                    }
                }
                let sum = count == 1 ? T("me.shelves.one") : T("me.shelves", count)
                PaleShelf(name: sum, value: T("shelf.free"), isDone: true, height: 40)
            }
        }
    }

    /// Höchstens zwei geschaffte Fächer: aus dem Raum im Foto darüber, ohne Foto aus dem ersten Raum mit einem leeren Fach.
    private var latestShelves: [String] {
        guard let room = photoRoom ?? spaces.first(where: { !$0.goneZones.isEmpty }) else { return [] }
        let gone = room.goneZones
        return Array(room.zones.map(\.name).filter { gone.contains($0) }.prefix(2))
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            reminderRow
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
            Button { OnboardingStore.reset() } label: { ValueRow(title: T("profile.redo")) }.buttonStyle(.plain)
            Hairline()
            NavigationLink { settings } label: { ValueRow(title: T("me.privacy"), detail: T("me.privacy.d")) }.buttonStyle(.plain)
        }
    }

    // MARK: Zeit pro Block

    /// Drei Fächer nebeneinander, das gewählte ist dunkel. Bei sehr großer Schrift eine Zeile mit Auswahl.
    @ViewBuilder private var timeChoice: some View {
        if typeSize.isAccessibilitySize {
            LimitMenu { ValueRow(title: T("profile.session"), value: TimeText.limit($0), symbol: "chevron.down") }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("profile.session")).font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 2) {
                    ForEach(AppRecipe.limits, id: \.self) { minutes in timeShelf(minutes) }
                }
            }
        }
    }

    private func timeShelf(_ minutes: Int) -> some View {
        let isOn = minutes == (storedLimit > 0 ? storedLimit : AppRecipe.sessionMinutes)
        return Button {
            Haptics.tick()
            storedLimit = minutes
        } label: {
            Text(TimeText.limit(minutes))
                .font(.body.weight(isOn ? .semibold : .regular))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isOn ? Style.page : Style.ink)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(isOn ? Style.ink : Style.soft)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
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
                // Der Schalter wird 2 Punkt breiter gezeichnet, als er Platz meldet.
                .padding(.trailing, 2)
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
        CoreSettingsView(onDeleteAllData: deleteAll) {
            Section {
                NavigationLink { ConsentPage() } label: {
                    HStack {
                        Text(T("me.consent"))
                        Spacer(minLength: 8)
                        Text(T(core.hasAIConsent ? "me.consent.given" : "me.consent.none")).foregroundStyle(Style.mute)
                    }
                }
            }
        }
            .scrollContentBackground(.hidden)
            .subHeader(T("me.privacy"))
            .background(Style.soft.ignoresSafeArea())
    }

    private func deleteAll() {
        try? context.deleteEach(Space.self)
        try? context.deleteEach(FocusSession.self)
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
    var isSheet = false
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
        .subHeader(T("me.consent"), closes: isSheet)
        .leichtPage()
    }
}
