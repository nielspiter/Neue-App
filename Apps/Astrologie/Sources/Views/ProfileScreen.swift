import SwiftUI
import SwiftData
import PhotoCore

enum ProfileRoute: Hashable { case settings }

/// Profil (SOLL Bildschirm 8): die eigene Geburt als kleine Scheibe, die Einstellungen als Zeilen, was das iPhone verlässt.
/// Abo, Datenschutz, Hilfe und Löschen liegen eine Seite tiefer und kommen vom Kern.
struct ProfileScreen: View {
    let birth: BirthData?
    let onEditBirth: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @AppStorage(DailyReminder.enabledKey) private var reminder = false
    @AppStorage(DailyReminder.hourKey) private var reminderHour = 8
    @AppStorage(StartPage.key) private var startPage = "today"
    @AppStorage(HouseChoice.key) private var houses = Ephemeris.HouseSystem.placidus.rawValue
    @AppStorage(AspektaLanguage.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Query(sort: \DiaryEntry.createdAt) private var entries: [DiaryEntry]
    @State private var path: [ProfileRoute] = []
    @State private var reminderState: DailyReminder.State = .off
    @State private var export: ExportFile?
    @State private var exportFailed = false

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(text: T("tab.profile"))
                    if let birth {
                        me(birth).padding(.top, 16)
                    } else {
                        SetupCard(onSetup: onEditBirth).padding(.top, 16)
                    }
                    rows.padding(.top, 20)
                    HelpOffer()
                    leaving.padding(.top, 28)
                    InkText(T("profile.badges")).padding(.top, 28)
                    BadgeGrid(store: badges).padding(.top, 14)
                    Text(T("note.entertainment")).font(InkFont.small()).foregroundStyle(Ink.mute)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                }
                .padding(.horizontal, Ink.gutter)
                .padding(.bottom, 24)
            }
            .defaultScrollAnchor(ShotArgs.anchor)
            .clearsTabBar()
            .background(Ink.sheet.ignoresSafeArea())
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileRoute.self) { _ in settings }
        }
        .task(id: scenePhase) {
            if scenePhase == .active { await refreshReminder() }
        }
        .sheet(item: $export, onDismiss: DiaryExport.removeFile) { file in
            ShareSheet(url: file.url).presentationDetents([.medium, .large])
        }
        .alert(T("profile.export.failed"), isPresented: $exportFailed) { Button("OK", role: .cancel) {} }
        // Nur für Bildschirmfotos (`-shotSettings YES`).
        .onAppear { if UserDefaults.standard.bool(forKey: "shotSettings"), path.isEmpty { path = [.settings] } }
    }

    // MARK: Ich

    private func me(_ birth: BirthData) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(spacing: 20))
        let zone = TimeZone(identifier: birth.timeZoneID) ?? .gmt
        let second = [birth.timeKnown ? DateText.time(birth.instant, zone: zone) : "", birth.placeName].filter { !$0.isEmpty }.joined(separator: ", ")
        return layout {
            MiniWheel(chart: NatalChart(birth: birth)).frame(width: 116, height: 116)
            VStack(alignment: .leading, spacing: 2) {
                if !birth.name.isEmpty { InkText(birth.name) }
                Text(DateText.long(birth.instant, withTime: false, zone: zone)).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                if !second.isEmpty { Text(second).font(InkFont.text(15)).foregroundStyle(Ink.mute) }
                Button(action: onEditBirth) {
                    Text(T("diary.edit")).font(InkFont.text(15, weight: .semibold)).foregroundStyle(Ink.ink)
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("profile.birth") + ", " + T("diary.edit"))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Zeilen

    private var rows: some View {
        VStack(alignment: .leading, spacing: 0) {
            reminderRow
            Hairline()
            menuRow(T("profile.start"), value: T("tab.\(startPage)")) {
                Picker(T("profile.start"), selection: $startPage) {
                    ForEach(StartPage.options, id: \.self) { Text(T("tab.\($0)")).tag($0) }
                }
            }
            Hairline()
            menuRow(T("profile.houses"), value: T(houses == Ephemeris.HouseSystem.wholeSign.rawValue ? "houses.whole" : "houses.placidus")) {
                Picker(T("profile.houses"), selection: $houses) {
                    Text(T("houses.placidus")).tag(Ephemeris.HouseSystem.placidus.rawValue)
                    Text(T("houses.whole")).tag(Ephemeris.HouseSystem.wholeSign.rawValue)
                }
            }
            Hairline()
            menuRow(T("profile.language"), value: AspektaLanguage.name(of: language)) { LanguagePicker() }
            if !language.isEmpty { note(T("profile.language.footer")) }
            Hairline()
            // Nur in Testversionen: bisherige oder neue Gestaltung.
            if LookVariant.isTestBuild {
                menuRow(T("look.title"), value: (LookVariant(rawValue: lookRaw) ?? .classic).title) {
                    Picker(T("look.title"), selection: $lookRaw) {
                        ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                }
                Hairline()
            }
            actionRow("Aspekta Plus", value: T(core.purchases.hasAccess ? "profile.plus.on" : "profile.plus.off")) {
                if core.purchases.hasAccess { path = [.settings] } else { core.isPaywallPresented = true }
            }
            Hairline()
            if !entries.isEmpty {
                actionRow(T("profile.export"), value: nil) {
                    if let url = DiaryExport.write(entries, birth: birth) { export = ExportFile(url: url) } else { exportFailed = true }
                }
                note(T("profile.export.footer"))
                Hairline()
            }
            actionRow(T("profile.settings"), value: nil) { path = [.settings] }
            Hairline()
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(InkFont.small()).foregroundStyle(Ink.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 12)
    }

    /// Zeile: links der Name, rechts der Wert (bei großer Schrift darunter) und ein Pfeil.
    private func label(_ title: String, value: String?, arrow: String = "chevron.right") -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        return HStack(spacing: 12) {
            layout {
                Text(title).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                if !big { Spacer(minLength: 8) }
                if let value { Text(value).font(InkFont.text(17)).foregroundStyle(Ink.mute) }
            }
            if big { Spacer(minLength: 0) }
            RowArrow(systemImage: arrow)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 6)
        .frame(minHeight: 50)
        .contentShape(Rectangle())
    }

    private func menuRow<Choices: View>(_ title: String, value: String, @ViewBuilder choices: () -> Choices) -> some View {
        Menu { choices() } label: { label(title, value: value, arrow: "chevron.up.chevron.down") }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            .accessibilityValue(value)
    }

    private func actionRow(_ title: String, value: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) { label(title, value: value) }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
    }

    // MARK: Mitteilung

    /// Der Schalter steht nur auf „an“, wenn wirklich etwas geplant ist.
    private var isPlanned: Bool {
        if case .planned = reminderState { return true }
        return false
    }

    private var reminderBinding: Binding<Bool> {
        Binding {
            isPlanned
        } set: { on in
            Task {
                if on { _ = await Reminders.requestPermission() }
                reminder = on
                await refreshReminder()
            }
        }
    }

    private func hourText(_ hour: Int) -> String {
        DateText.time(Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now)
    }

    private var reminderRow: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        return VStack(alignment: .leading, spacing: 0) {
            layout {
                Text(T("profile.reminder")).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(true)
                if !big { Spacer(minLength: 4) }
                HStack(spacing: 12) {
                    if isPlanned {
                        Menu {
                            Picker(T("profile.reminder.hour"), selection: $reminderHour) {
                                ForEach([6, 7, 8, 9, 12, 19, 21], id: \.self) { hour in Text(hourText(hour)).tag(hour) }
                            }
                        } label: {
                            Text(hourText(reminderHour)).font(InkFont.text(17)).monospacedDigit().foregroundStyle(Ink.mute)
                                .frame(minHeight: 44).contentShape(Rectangle())
                        }
                        .accessibilityLabel(T("profile.reminder.hour"))
                        .accessibilityValue(hourText(reminderHour))
                    }
                    Toggle(T("profile.reminder"), isOn: reminderBinding).labelsHidden().tint(Ink.midnight).disabled(birth == nil).padding(.trailing, 2)
                }
            }
            .frame(minHeight: 50)
            switch reminderState {
            case .off: note(T("profile.reminder.footer"))
            case .blocked:
                Text(T("profile.reminder.blocked")).font(InkFont.small()).foregroundStyle(Ink.ink).fixedSize(horizontal: false, vertical: true)
                InkLink(title: T("common.settings")) { if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) } }
            case .planned(let next): note(T("profile.reminder.next", DateText.day(next), DateText.time(next), DailyReminder.days))
            }
        }
        .onChange(of: reminderHour) { _, _ in Task { await refreshReminder() } }
    }

    @MainActor private func refreshReminder() async {
        reminderState = await DailyReminder.refresh(birth: birth)
    }

    // MARK: Daten

    /// Nur was das iPhone verlässt, steht einzeln da; der Rest in einem Satz.
    private var leaving: some View {
        VStack(alignment: .leading, spacing: 10) {
            InkText(T("data.header"))
            dataRow(T("data.place"), T("data.place.what"))
            dataRow(T("data.photo"), T("data.photo.what"))
            Text(T("data.rest")).font(InkFont.text(15)).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true)
            Text(T("data.backup")).font(InkFont.text(15)).foregroundStyle(Ink.mute).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func dataRow(_ title: String, _ value: String) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return layout {
            Text(title).font(InkFont.text(15, weight: .semibold)).foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: big ? nil : min(170, 112 * InkFont.scaled(15) / 15), alignment: .leading)
            Text(value).font(InkFont.text(15)).foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Abo, Datenschutz, Hilfe

    private var settings: some View {
        CoreSettingsView(onDeleteAllData: { if AppData.wipe(context: context) { badges.reset() } }) { EmptyView() }
            .scrollContentBackground(.hidden)
            .background(Ink.sheet.ignoresSafeArea())
            .dynamicTypeSize(...InkFont.largest)
            .clearsTabBar()
            .navigationTitle(T("profile.settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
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
