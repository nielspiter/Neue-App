import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: Zahlen, Einstellungen (Sprache, Alarme, Aussehen), Datenblatt; Abo, Datenschutz, Hilfe und Rechtliches aus dem Kern.
struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query private var watches: [Watch]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.alarmsKey) private var alarms = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    private var saved: Double {
        watches.reduce(0) { sum, w in
            guard let first = w.sortedMarks.first?.price else { return sum }
            let paid = w.purchasePrice ?? 0
            return w.isPurchased && paid > 0 && paid < first ? sum + (first - paid) : sum
        }
    }

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                Section {
                    HStack(alignment: .firstTextBaseline) {
                        stat("\(watches.filter { !$0.isPurchased && !$0.archived }.count)", T("me.watching"))
                        stat("\(watches.filter(\.isPurchased).count)", T("me.bought"))
                        stat(saved.money(), T("me.saved"))
                    }
                    .padding(.vertical, 6)
                } header: {
                    Text(T("tab.me")).font(Typo.head(40)).foregroundStyle(Palette.ink).textCase(nil)
                }

                Section(T("me.settings")) {
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                    } label: {
                        Label(T("settings.language"), systemImage: "character.bubble")
                    }
                    Toggle(isOn: $alarms) {
                        Label(T("settings.alarms"), systemImage: "bell")
                    }
                    .onChange(of: alarms) { _, on in
                        Task {
                            if on { _ = await Reminders.requestPermission() }
                            await WatchService.planDeadlines(watches)
                        }
                    }
                    Picker(selection: $appearance) {
                        Text(T("settings.appearance.system")).tag(0)
                        Text(T("settings.appearance.light")).tag(1)
                        Text(T("settings.appearance.dark")).tag(2)
                    } label: {
                        Label(T("settings.appearance"), systemImage: "moon")
                    }
                }

                Section {
                    NavigationLink { DataSheetView() } label: {
                        Label(T("me.datasheet"), systemImage: "list.bullet.rectangle")
                    }
                } footer: {
                    Text(T("me.datasheet.footer"))
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(Typo.price(22)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
            Text(label.upper).font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func deleteAll() {
        try? context.delete(model: Watch.self)
        try? context.save()
        Task { await WatchService.planDeadlines([]) }
    }
}

/// Datenblatt: was auf dem iPhone gespeichert wird und was wann hinausgeht (SOLL.md 4).
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("sheet.local.title")) {
                row("iphone", T("sheet.local.1"))
                row("bell", T("sheet.local.2"))
            }
            Section(T("sheet.out.title")) {
                row("camera", T("sheet.out.1"))
                row("safari", T("sheet.out.2"))
            }
            Section(T("sheet.never.title")) {
                row("person.crop.circle.badge.xmark", T("sheet.never.1"))
                row("megaphone", T("sheet.never.2"))
            }
        }
        .navigationTitle(T("me.datasheet"))
    }

    private func row(_ symbol: String, _ text: String) -> some View {
        Label { Text(text).font(.subheadline) } icon: { Image(systemName: symbol).foregroundStyle(Palette.accent) }
    }
}
