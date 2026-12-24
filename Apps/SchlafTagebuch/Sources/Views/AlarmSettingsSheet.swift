import SwiftUI
import PhotoCore

/// Wecker stellen: Uhrzeit am Rad, sanftes Fenster an der Rampe, Ton, Schlummern.
struct AlarmSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AlarmEngine.self) private var engine
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.enabledKey) private var enabled = true
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @AppStorage(AlarmSettings.soundKey) private var sound = AlarmSound.bells.rawValue
    @AppStorage(AlarmSettings.vibrateKey) private var vibrate = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("settings.alarm.title"))
                    Toggle(T("settings.alarm.on"), isOn: $enabled)
                        .tint(Palette.accent)
                        .frame(minHeight: 52)
                        .padding(.top, 8)
                    if enabled {
                        Text(T("home.rule")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                        TimeWheel(hour: $hour, minute: $minute)
                        SectionLabel(T("settings.window")).padding(.top, 8)
                        MinutesRow(value: $window)
                        Text(T("settings.window.footer")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 8)
                        SectionLabel(T("settings.sound")).padding(.top, 24)
                        ForEach(AlarmSound.allCases) { option in
                            soundRow(option)
                        }
                        SectionLabel(T("settings.more")).padding(.top, 24)
                        Stepper(value: $snooze, in: 5...15) {
                            Text(T("settings.snooze", snooze)).monospacedDigit()
                        }
                        .frame(minHeight: 52)
                        if window > 0 {
                            Text(T("settings.snooze.footer")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.bottom, 12)
                        }
                        Rectangle().fill(Palette.line).frame(height: 1)
                        Toggle(T("settings.vibrate"), isOn: $vibrate)
                            .tint(Palette.accent)
                            .frame(minHeight: 52)
                    }
                }
                .padding(.horizontal, Metrics.side)
                .padding(.vertical, 12)
            }
            .nachtBackground()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }.tint(Palette.link)
                }
            }
        }
    }

    private func soundRow(_ option: AlarmSound) -> some View {
        let on = sound == option.rawValue
        return Button {
            sound = option.rawValue
            engine.preview(option)
        } label: {
            HStack {
                Text(option.title).font(Typo.text(17, bold: on)).foregroundStyle(Palette.ink)
                Spacer()
                if on { Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Palette.link) }
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("settings.sound.hint"))
        .accessibilityAddTraits(on ? .isSelected : [])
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

/// Fenster in fünf Stufen (der Griff auf der Startseite kann feiner).
struct MinutesRow: View {
    @Binding var value: Int
    static let steps = [0, 10, 20, 30, 40]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Self.steps, id: \.self) { step in
                Button { value = step } label: {
                    ChipLabel(text: step == 0 ? T("window.off.short") : "\(step)", on: value == step, wide: true)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(step == 0 ? T("window.off") : T("window.minutes", step))
                .accessibilityAddTraits(value == step ? .isSelected : [])
            }
        }
        .padding(.top, 8)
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
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("facts.title"), size: 28).padding(.bottom, 10)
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
                .padding(.vertical, 12)
            }
            .nachtBackground()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }.tint(Palette.link)
                }
            }
            .task(id: scenePhase) { level = await SafetyLevel.current() }
        }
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
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}
