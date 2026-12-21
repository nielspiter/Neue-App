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
                    // Entwurf „Datenblatt zuerst“ (Platz 1, Runde 1): in drei Zeilen, was bleibt und was hinausgeht.
                    VStack(alignment: .leading, spacing: 8) {
                        sheetLine(T("sheet.local.title"), T("me.sheet.local"))
                        sheetLine(T("sheet.out.title"), T("me.sheet.out"))
                        sheetLine(T("sheet.never.title"), T("me.sheet.never"))
                    }
                    .padding(.vertical, 6)
                    .accessibilityElement(children: .combine)
                    NavigationLink { DataSheetView() } label: {
                        Label(T("me.datasheet"), systemImage: "list.bullet.rectangle")
                    }
                } header: {
                    savedHeader.textCase(nil)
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

            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Kleinster Abstand zu einem Wunschpreis: So weit ist die erste Ersparnis entfernt.
    private var nextGap: (Double, String)? {
        watches.filter { !$0.isPurchased && !$0.archived }.compactMap { w -> (Double, String)? in
            guard let gap = PriceRules.gap(current: w.currentTotal, target: w.targetPrice), gap > 0 else { return nil }
            return (gap, w.currency)
        }
        .min { $0.0 < $1.0 }
    }

    /// Kopf: „Gespart“ groß, sobald es etwas zu zeigen gibt; bei null der Weg dorthin statt „0,00 €“ (Design-Abnahme D6).
    /// Gespart = erster gemessener Preis minus Kaufpreis, nur bei gekauften Wachen, die billiger als am Anfang gekauft wurden.
    private var savedHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("tab.me")).font(Typo.head(28)).foregroundStyle(Palette.ink)
            if saved > 0 {
                Text(T("me.saved")).font(Typo.label).foregroundStyle(Palette.muted).padding(.top, 8)
                Text(saved.money())
                    .font(Typo.price(56, .bold, .largeTitle)).foregroundStyle(Palette.down)
                    .minimumScaleFactor(0.5).lineLimit(1)
                Text(T("me.saved.hint")).font(Typo.text(13, .medium)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(nextGap.map { T("me.saved.next", $0.0.money($0.1)) } ?? T("me.saved.none"))
                    .font(Typo.head(24, .title)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
        .padding(.bottom, 10)
        .accessibilityElement(children: .combine)
    }

    private func sheetLine(_ title: String, _ text: String) -> some View {
        (Text(title + ": ").font(Typo.text(15, .bold)) + Text(text).font(Typo.text(15)))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func deleteAll() {
        try? context.delete(model: Watch.self)
        try? context.save()
        UserDefaults.standard.set([String](), forKey: Prefs.waitingLinksKey)
        _ = ShareInbox.shared.drain()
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
