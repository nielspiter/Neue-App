import SwiftUI
import PhotoCore

/// Wecker stellen: Uhrzeit am Rad, sanftes Fenster, Ton, Schlummern.
struct AlarmSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AlarmEngine.self) private var engine
    @AppStorage(AlarmSettings.hourKey) private var hour = 7
    @AppStorage(AlarmSettings.minuteKey) private var minute = 0
    @AppStorage(AlarmSettings.windowKey) private var window = 20
    @AppStorage(AlarmSettings.enabledKey) private var enabled = true
    @AppStorage(AlarmSettings.snoozeKey) private var snooze = 9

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
        NavigationStack {
            Form {
                Section {
                    Toggle(T("settings.alarm.on"), isOn: $enabled)
                    if enabled {
                        DatePicker(T("settings.alarm.time"), selection: time, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .frame(maxWidth: .infinity)
                    }
                }
                if enabled {
                    Section {
                        Picker(T("settings.window"), selection: $window) {
                            ForEach(AlarmSettings.windows, id: \.self) { value in
                                Text(value == 0 ? T("window.off.short") : T("window.minutes", value)).tag(value)
                            }
                        }
                        .pickerStyle(.segmented)
                    } header: {
                        Text(T("settings.window"))
                    } footer: {
                        Text(T("settings.window.footer"))
                    }
                    Section {
                        Button {
                            engine.preview()
                        } label: {
                            HStack {
                                Label(T("settings.sound"), systemImage: "bell")
                                Spacer()
                                Text(T("settings.sound.name")).foregroundStyle(.secondary)
                                Image(systemName: "play.circle").foregroundStyle(Palette.accentInk)
                            }
                        }
                        Stepper(value: $snooze, in: 5...15) {
                            Label(T("settings.snooze", snooze), systemImage: "zzz")
                        }
                    } footer: {
                        Text(T("settings.backup.footer"))
                    }
                }
            }
            .navigationTitle(T("settings.alarm.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }
}
