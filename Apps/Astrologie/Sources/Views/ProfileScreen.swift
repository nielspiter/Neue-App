import SwiftUI
import SwiftData
import PhotoCore

/// Profil (SOLL Bildschirm 8): Geburtsdaten, Sprache, Häuser-System, tägliche Mitteilung, Datenblatt, Export; Abo, Datenschutz und Löschen vom Kern.
struct ProfileScreen: View {
    let onEditBirth: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage("aspekta.reminder") private var reminder = false
    @AppStorage("aspekta.reminderHour") private var reminderHour = 8
    @Query(sort: \DiaryEntry.createdAt) private var entries: [DiaryEntry]
    @State private var exportURL: URL?

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    Button(action: onEditBirth) {
                        HStack {
                            Text(T("profile.birth")).foregroundStyle(Ink.ink)
                            Spacer()
                            Text(BirthStore.load()?.placeName ?? T("profile.birth.missing")).foregroundStyle(Ink.mute)
                        }
                    }
                    LanguagePicker()
                } header: {
                    Text(T("profile.me"))
                }
                Section {
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .onChange(of: reminder) { _, on in
                            Task {
                                if on, !(await Reminders.requestPermission()) { reminder = false }
                                await reschedule()
                            }
                        }
                    if reminder {
                        Picker(T("profile.reminder.hour"), selection: $reminderHour) {
                            ForEach([6, 7, 8, 9, 12, 19, 21], id: \.self) { hour in
                                Text(String(format: "%02d:00", hour)).tag(hour)
                            }
                        }
                        .onChange(of: reminderHour) { _, _ in Task { await reschedule() } }
                    }
                } header: {
                    Text(T("profile.reminder.header"))
                } footer: {
                    Text(T("profile.reminder.footer"))
                }
                Section {
                    dataRow(T("data.birth"), T("data.stays"))
                    dataRow(T("data.place"), T("data.apple"))
                    dataRow(T("data.photo"), T("data.proxy"))
                    dataRow(T("data.diary"), T("data.stays"))
                    dataRow(T("data.sky"), T("data.stays"))
                    if !entries.isEmpty {
                        Button(T("profile.export")) { exportURL = DiaryExport.write(entries) }
                        if let exportURL {
                            ShareLink(item: exportURL) { Text(T("profile.export.share")) }
                        }
                    }
                } header: {
                    Text(T("data.header"))
                }
                Section {
                    BadgeGrid(store: badges)
                } header: {
                    Text(T("profile.badges"))
                }
                Section {
                    Text(T("note.entertainment"))
                        .font(.footnote)
                        .foregroundStyle(Ink.mute)
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func dataRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
            Spacer()
            Text(value).font(.footnote).foregroundStyle(Ink.mute).multilineTextAlignment(.trailing)
        }
    }

    @MainActor private func reschedule() async {
        Reminders.cancel(["aspekta.daily"])
        guard reminder else { return }
        await Reminders.scheduleDaily(id: "aspekta.daily", hour: reminderHour, minute: 0, title: T("reminder.title"), body: T("reminder.body"))
    }

    private func deleteAll() {
        Reminders.cancel(["aspekta.daily"])
        try? context.delete(model: DiaryEntry.self)
        try? context.delete(model: Companion.self)
        try? context.save()
        BirthStore.clear()
        badges.reset()
    }
}

/// Tagebuch als Textdatei (SOLL P11), ohne Fotos.
enum DiaryExport {
    static func write(_ entries: [DiaryEntry]) -> URL? {
        var lines = ["date;mood;text;keywords;transits"]
        let formatter = ISO8601DateFormatter()
        for e in entries {
            let text = e.text.replacingOccurrences(of: ";", with: ",").replacingOccurrences(of: "\n", with: " ")
            lines.append([formatter.string(from: e.createdAt), String(e.mood), text, e.keywords.joined(separator: " "), e.transitKeys.joined(separator: " ")].joined(separator: ";"))
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("aspekta-tagebuch.csv")
        do {
            try lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
