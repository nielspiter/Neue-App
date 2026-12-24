import SwiftUI
import SwiftData
import PhotoCore

/// Profil (SOLL Bildschirm 8): Geburtsdaten, Sprache, Startseite, Häuser-System, tägliche Mitteilung, Datenblatt, Export;
/// Abo, Datenschutz und Löschen vom Kern.
struct ProfileScreen: View {
    let birth: BirthData?
    let onEditBirth: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(BadgeStore.self) private var badges
    @AppStorage(DailyReminder.enabledKey) private var reminder = false
    @AppStorage(DailyReminder.hourKey) private var reminderHour = 8
    @AppStorage(StartPage.key) private var startPage = "today"
    @AppStorage(HouseChoice.key) private var houses = Ephemeris.HouseSystem.placidus.rawValue
    @Query(sort: \DiaryEntry.createdAt) private var entries: [DiaryEntry]
    @State private var reminderState: DailyReminder.State = .off
    @State private var export: ExportFile?
    @State private var exportFailed = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                PageTitle(text: T("tab.profile")).padding(.horizontal, 20)
                CoreSettingsView(appSectionFirst: true, onDeleteAllData: { AppData.wipe(context: context); badges.reset() }) {
                    meSection
                    reminderSection
                    dataSection
                    Section {
                        BadgeGrid(store: badges).padding(.vertical, 6)
                    } header: {
                        Text(T("profile.badges"))
                    }
                    Section {
                        Text(T("note.entertainment")).font(.footnote).foregroundStyle(Ink.mute)
                    }
                }
                .scrollContentBackground(.hidden)
                .dynamicTypeSize(...InkFont.largest)
                .defaultScrollAnchor(ShotArgs.anchor)
            }
            .background(Ink.sheet.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .task(id: scenePhase) {
            if scenePhase == .active { await refreshReminder() }
        }
        .sheet(item: $export, onDismiss: DiaryExport.removeFile) { file in
            ShareSheet(url: file.url).presentationDetents([.medium, .large])
        }
        .alert(T("profile.export.failed"), isPresented: $exportFailed) { Button("OK", role: .cancel) {} }
    }

    private var meSection: some View {
        Section {
            Button(action: onEditBirth) {
                HStack {
                    Text(T("profile.birth")).foregroundStyle(Ink.ink)
                    Spacer()
                    Text(birth?.placeName ?? T("profile.birth.missing")).foregroundStyle(Ink.mute)
                }
            }
            Picker(T("profile.start"), selection: $startPage) {
                ForEach(StartPage.options, id: \.self) { Text(T("tab.\($0)")).tag($0) }
            }
            Picker(T("profile.houses"), selection: $houses) {
                Text(T("houses.placidus")).tag(Ephemeris.HouseSystem.placidus.rawValue)
                Text(T("houses.whole")).tag(Ephemeris.HouseSystem.wholeSign.rawValue)
            }
            LanguagePicker()
        } header: {
            Text(T("profile.me"))
        } footer: {
            Text(T("profile.language.footer"))
        }
    }

    // MARK: Mitteilung

    /// Der Schalter steht nur auf „an“, wenn wirklich etwas geplant ist.
    private var reminderBinding: Binding<Bool> {
        Binding {
            if case .planned = reminderState { return true }
            return false
        } set: { on in
            Task {
                if on { _ = await Reminders.requestPermission() }
                reminder = on
                await refreshReminder()
            }
        }
    }

    private var reminderSection: some View {
        Section {
            Toggle(T("profile.reminder"), isOn: reminderBinding).disabled(birth == nil)
            if case .planned = reminderState {
                Picker(T("profile.reminder.hour"), selection: $reminderHour) {
                    ForEach([6, 7, 8, 9, 12, 19, 21], id: \.self) { hour in
                        Text(DateText.time(Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now)).tag(hour)
                    }
                }
                .onChange(of: reminderHour) { _, _ in Task { await refreshReminder() } }
            }
            if reminderState == .blocked {
                Button(T("common.settings")) { if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) } }
                    .foregroundStyle(Ink.midnight)
            }
        } header: {
            Text(T("profile.reminder.header"))
        } footer: {
            switch reminderState {
            case .off: Text(T("profile.reminder.footer"))
            case .blocked: Text(T("profile.reminder.blocked"))
            case .planned(let next): Text(T("profile.reminder.next", DateText.day(next), DateText.time(next), DailyReminder.days))
            }
        }
    }

    @MainActor private func refreshReminder() async {
        reminderState = await DailyReminder.refresh(birth: birth)
    }

    // MARK: Daten

    private var dataSection: some View {
        Section {
            dataRow(T("data.birth"), T("data.stays"))
            dataRow(T("data.place"), T("data.apple"))
            dataRow(T("data.photo"), T("data.proxy"))
            dataRow(T("data.diary"), T("data.stays"))
            dataRow(T("data.sky"), T("data.stays"))
            if !entries.isEmpty {
                Button(T("profile.export")) {
                    if let url = DiaryExport.write(entries, birth: birth) { export = ExportFile(url: url) } else { exportFailed = true }
                }
                .foregroundStyle(Ink.midnight)
            }
        } header: {
            Text(T("data.header"))
        } footer: {
            if !entries.isEmpty { Text(T("profile.export.footer")) }
        }
    }

    private func dataRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
            Spacer()
            Text(value).font(.footnote).foregroundStyle(Ink.mute).multilineTextAlignment(.trailing)
        }
    }
}

struct ExportFile: Identifiable {
    let url: URL
    var id: URL { url }
}

/// Teilen-Blatt von iOS. Die Datei wird gelöscht, sobald das Blatt zu ist.
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
