import SwiftUI
import PhotoCore

/// Weckerblatt: Uhrzeit am Rad, „Langsam lauter“ in fünf Stufen, Weckton, Schlummern, Vibrieren. Stellt noch nichts:
/// Gestellt wird jeden Abend mit „Gute Nacht“, und das steht hier auch.
struct AlarmSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9
    @AppStorage(AlarmSettings.soundKey) private var sound = AlarmSound.bells.rawValue
    @AppStorage(AlarmSettings.vibrateKey) private var vibrate = true

    private enum Page: Hashable { case sound, snooze }

    private var startText: String {
        window > 0 ? T("ramp.from", SleepMath.clockLabel(minutesOfDay: hour * 60 + minute - window)) : T("ramp.none")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SheetHeader(title: T("settings.alarm.title")) { dismiss() }
                    TimeWheel(hour: $hour, minute: $minute)
                    Text(T("home.rule")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                    louder.padding(.top, 26)
                    VStack(spacing: 0) {
                        NavigationLink(value: Page.sound) {
                            ListRow(T("settings.sound"), (AlarmSound(rawValue: sound) ?? .bells).title, height: 56)
                        }
                        NavigationLink(value: Page.snooze) {
                            ListRow(T("profile.snooze"), T("window.minutes", snooze), height: 56)
                        }
                        Toggle(isOn: $vibrate) { Text(T("settings.vibrate")).fixedSize(horizontal: false, vertical: true) }
                            .tint(Palette.toggle)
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
        VStack(alignment: .leading, spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    PageTitle(T("settings.louder"), size: 21).fixedSize()
                    Spacer(minLength: 0)
                    start.fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    PageTitle(T("settings.louder"), size: 21)
                    start
                }
            }
            WindowPicker(value: $window)
        }
    }

    private var start: some View {
        Text(startText).font(Typo.text(15)).monospacedDigit().foregroundStyle(Palette.muted)
    }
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

/// „Langsam lauter“ in fünf Stufen, jede mit ihrer kleinen Rampe (der Griff auf der Startseite kann feiner).
struct WindowPicker: View {
    @Binding var value: Int
    static let steps = [0, 10, 20, 30, 40]
    @Environment(\.dynamicTypeSize) private var typeSize

    private func title(_ step: Int) -> String { step == 0 ? T("window.off.short") : T("window.minutes", step) }

    var body: some View {
        if typeSize >= .xxLarge {
            VStack(spacing: 0) {
                ForEach(Self.steps, id: \.self) { step in
                    Button { value = step } label: { OptionRow(title: title(step), on: value == step) }.buttonStyle(.plain)
                }
            }
        } else {
            HStack(spacing: 7) {
                ForEach(Self.steps, id: \.self) { step in field(step) }
            }
        }
    }

    private func field(_ step: Int) -> some View {
        let on = value == step
        return Button { value = step } label: {
            VStack(spacing: 7) {
                MiniRamp(step: step / 10, on: on)
                Text(title(step)).font(Typo.text(15, bold: on)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(on ? Palette.onPick : Palette.ink)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: 76)
            .background(on ? Palette.pick : Palette.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(step == 0 ? T("ramp.none") : T("window.minutes", step))
        .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
        .accessibilityAction { value = step }
    }
}

/// Fünf Striche: Die letzten `step + 1` klingen.
struct MiniRamp: View {
    let step: Int
    let on: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(0..<5, id: \.self) { index in
                let place = index - (4 - step)
                if place < 0 {
                    Circle().fill(on ? Palette.onPick : Palette.horizon).frame(width: 3, height: 3).frame(width: 4)
                } else {
                    let tall: CGFloat = step == 0 ? 24 : 6 + 18 * CGFloat(place) / CGFloat(step)
                    Capsule().fill(on ? Palette.accent : Palette.ink).frame(width: 4, height: tall)
                }
            }
        }
        .frame(height: 26, alignment: .bottom)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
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
