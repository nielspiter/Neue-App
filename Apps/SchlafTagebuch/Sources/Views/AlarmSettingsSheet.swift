import SwiftUI
import PhotoCore

/// Weckerblatt: Uhrzeit am Rad, „Langsam lauter“ mit demselben Griff wie auf der Startseite, Weckton, Schlummern, Vibrieren.
/// Stellt noch nichts: Darum steht hier derselbe leere Kreis „Noch nicht gestellt“.
struct AlarmSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AlarmEngine.self) private var engine
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @AppStorage(AlarmSettings.soundKey) private var sound = AlarmSound.bells.rawValue
    @AppStorage(AlarmSettings.vibrateKey) private var vibrate = true

    private enum Page: Hashable { case sound, snooze }

    private var chosenSound: AlarmSound { AlarmSound(rawValue: sound) ?? .bells }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SheetHeader(title: T("settings.alarm.title")) { dismiss() }
                    HStack(spacing: 8) {
                        StateCircle(on: false, size: 18, ring: Palette.muted, ringWidth: 1.7)
                        Text(T("home.unset")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                    TimeWheel(hour: $hour, minute: $minute)
                    louder.padding(.top, 20)
                    VStack(spacing: 0) {
                        NavigationLink(value: Page.sound) {
                            ListRow(T("settings.sound"), chosenSound.title, height: 56)
                        }
                        NavigationLink(value: Page.snooze) {
                            ListRow(T("profile.snooze"), T("window.minutes", snooze), height: 56)
                        }
                        Toggle(isOn: $vibrate) { Text(T("settings.vibrate")).fixedSize(horizontal: false, vertical: true) }
                            .tint(Palette.toggle)
                            .toggleFlush()
                            .frame(minHeight: 56)
                            .overlay(alignment: .top) { Hairline() }
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 26)
                }
                .padding(.horizontal, Metrics.side)
                .padding(.top, 14)
                .padding(.bottom, 20)
            }
            .nachtBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .sound: SoundPage(sound: $sound)
                case .snooze: SnoozePage(minutes: $snooze, isGentle: window > 0)
                }
            }
        }
        .presentationBackground(Palette.ground)
    }

    private var louder: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    PageTitle(T("settings.louder"), size: 21).fixedSize()
                    Spacer(minLength: 0)
                    listen
                }
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("settings.louder"), size: 21)
                    listen
                }
            }
            RampEditor(alarmMinutes: hour * 60 + minute, window: $window)
        }
    }

    /// Spielt den gewählten Weckton kurz an.
    private var listen: some View { WordButton(text: T("settings.listen")) { engine.preview(chosenSound) } }
}

/// Unterseite mit Titel und Zurück-Pfeil.
struct SubPage<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(title).padding(.bottom, 14)
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Metrics.side)
            .padding(.bottom, 28)
        }
        .nachtBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Palette.ground, for: .navigationBar)
    }
}

struct SoundPage: View {
    @Binding var sound: String
    @Environment(AlarmEngine.self) private var engine

    var body: some View {
        SubPage(title: T("settings.sound")) {
            ForEach(AlarmSound.allCases) { option in
                Button {
                    sound = option.rawValue
                    engine.preview(option)
                } label: { OptionRow(title: option.title, on: sound == option.rawValue) }
                .buttonStyle(.plain)
                .accessibilityHint(T("settings.sound.hint"))
            }
        }
    }
}

struct SnoozePage: View {
    @Binding var minutes: Int
    let isGentle: Bool

    var body: some View {
        SubPage(title: T("profile.snooze")) {
            Stepper(value: $minutes, in: 5...15) {
                Text(T("window.minutes", minutes)).font(Typo.title(21)).monospacedDigit()
            }
            .frame(minHeight: 56)
            if isGentle {
                Text(T("settings.snooze.footer")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
    }
}

/// Uhrzeit-Rad.
struct TimeWheel: View {
    @Binding var hour: Int
    @Binding var minute: Int

    private var time: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: .now) ?? .now },
            set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                hour = parts.hour ?? 7
                minute = parts.minute ?? 0
            }
        )
    }

    var body: some View {
        DatePicker(T("settings.alarm.time"), selection: time, displayedComponents: .hourAndMinute)
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
    }
}

/// „So klingelt der Wecker“: was in welchem Fall passiert, ohne Beschönigung, und eine Probe der Sicherung.
struct AlarmFactsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var level: SafetyLevel?
    @State private var testMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SheetHeader(title: T("facts.title")) { dismiss() }.padding(.bottom, 10)
                fact(T("facts.start.title"), T("facts.start.body"))
                fact(T("facts.open.title"), T("facts.open.body"))
                fact(T("facts.closed.title"), closedBody)
                fact(T("facts.silent.title"), level == .system ? T("facts.silent.body.system") : T("facts.silent.body"))
                fact(T("facts.volume.title"), T("facts.volume.body"))
                fact(T("facts.off.title"), T("facts.off.body"))
                if level?.isWarning == true {
                    Button(T(level == .open ? "facts.allow" : "facts.settings")) {
                        if level == .open {
                            Task { level = await SafetyLevel.request() }
                        } else if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    }
                    .buttonStyle(MainButtonStyle())
                    .padding(.top, 20)
                } else {
                    Button(T("facts.test")) {
                        Task { testMessage = await AlarmEngine.testBackup() ? T("facts.test.running") : T("facts.test.denied") }
                    }
                    .buttonStyle(QuietButtonStyle())
                    .padding(.top, 20)
                }
                if let testMessage {
                    Text(testMessage).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.vertical, 20)
        }
        .nachtBackground()
        .presentationBackground(Palette.ground)
        .task(id: scenePhase) { level = await SafetyLevel.current() }
    }

    private var closedBody: String {
        switch level {
        case .system: return T("facts.closed.system")
        case .notification: return T("facts.closed.notification")
        case .open: return T("facts.closed.open")
        default: return T("facts.closed.none")
        }
    }

    private func fact(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(Typo.text(17, bold: true)).foregroundStyle(Palette.ink)
            Text(body).font(Typo.text(15)).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Hairline() }
    }
}
