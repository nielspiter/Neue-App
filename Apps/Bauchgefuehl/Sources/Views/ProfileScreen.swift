import SwiftUI
import SwiftData
import PhotoCore

/// Alles löschen, was diese App gespeichert hat. Die Rückfrage (`core.settings.delete.message`) nennt genau das.
@MainActor
enum DataEraser {
    static let keys = [
        Pregnancy.dueDayKey, Pregnancy.legacyDueKey, Pregnancy.dietKey, Pregnancy.toxoKey, PregnancyPhase.key,
        SupplementLog.key, SupplementLog.reminderKey, SupplementLog.reminderHourKey,
        Warning.numberKey, CareStep.doneKey, RecentTools.key
    ]

    /// - Parameter phase: Zustand danach. Nach dem Ende `.cleared`, sonst neu wie am ersten Tag.
    static func eraseAll(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard, phase: PregnancyPhase = .active) {
        for model in Storage.models { erase(model, context) }
        try? context.save()
        badges.reset()
        keys.forEach { defaults.removeObject(forKey: $0) }
        if phase.isClosed { defaults.set(phase.rawValue, forKey: PregnancyPhase.key) }
        ReportBuilder.cleanUp()
        CachedResults.clear()
        Task { await OwnReminders.cancelAll() }
    }

    private static func erase<Model: PersistentModel>(_ model: Model.Type, _ context: ModelContext) {
        try? context.delete(model: model)
    }
}

/// Der Kern merkt sich Antworten des KI-Dienstes bis zu 14 Tage, damit dasselbe Foto dasselbe Ergebnis zeigt.
/// Wer eine Prüfung löscht, meint auch diese Kopie. Sie lässt sich keiner Prüfung zuordnen, darum gehen alle.
enum CachedResults {
    /// Ordner wie im Kern (`ResultCache.directory`).
    static var folder: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
    }

    static func clear() {
        guard let folder else { return }
        try? FileManager.default.removeItem(at: folder)
    }
}

/// Profil: Termin, Angaben für die Foto-Prüfung, Erinnerung, Sprache, Abzeichen, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Pregnancy.dueDayKey) private var dueDay = ""
    @AppStorage(Pregnancy.dietKey) private var diet = "mixed"
    @AppStorage(Pregnancy.toxoKey) private var toxo = "unknown"
    @Environment(DayClock.self) private var day
    @State private var editsDue = false
    @State private var asksEnd = false

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                CoreSettingsView(onDeleteAllData: { DataEraser.eraseAll(context: context, badges: badges) }) {
                    Section {
                        Button { editsDue = true } label: {
                            LabeledContent {
                                Text(dueText).foregroundStyle(Pass.mute)
                            } label: {
                                Text(T("profile.due")).foregroundStyle(Pass.ink)
                            }
                        }
                        if let due = CalendarDay.date(dueDay) {
                            let progress = Pregnancy.progress(due: due, now: day.now)
                            LabeledContent(T("profile.week"), value: Pregnancy.label(week: progress.week, day: progress.day))
                        }
                    } header: {
                        Text(T("profile.pregnancy"))
                    } footer: {
                        Text(T("profile.due.footer"))
                    }
                    Section {
                        Picker(T("profile.diet"), selection: $diet) {
                            Text(T("diet.mixed")).tag("mixed")
                            Text(T("diet.pescetarian")).tag("pescetarian")
                            Text(T("diet.vegetarian")).tag("vegetarian")
                            Text(T("diet.vegan")).tag("vegan")
                        }
                        Picker(T("profile.toxo"), selection: $toxo) {
                            Text(T("toxo.unknown")).tag("unknown")
                            Text(T("toxo.immune")).tag("immune")
                            Text(T("toxo.not_immune")).tag("not_immune")
                        }
                    } header: {
                        Text(T("profile.food"))
                    } footer: {
                        Text(T("profile.toxo.footer"))
                    }
                    Section {
                        SupplementReminderRows()
                    } header: {
                        Text(T("profile.care"))
                    } footer: {
                        Text(T("profile.reminder.footer"))
                    }
                    LanguageSection()
                    Section {
                        BadgeGrid(store: badges)
                    } header: {
                        Text(T("profile.badges"))
                    }
                    Section {
                        Button(T("profile.end")) { asksEnd = true }.foregroundStyle(Pass.ink)
                    } footer: {
                        Text(T("profile.end.footer"))
                    }
                }
                .task {
                    // Nur Bildschirmfoto: ganz nach unten (der Abo-Block rückt nach oben aus dem Bild).
                    guard UserDefaults.standard.bool(forKey: "shotProfileEnd") else { return }
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    proxy.scrollTo(Self.endID, anchor: .top)
                }
            }
            .passBackground()
            .tint(Pass.stamp)
            .navigationTitle(T("tab.profile"))
        }
        .sheet(isPresented: $editsDue) { DueDateSheet() }
        .sheet(isPresented: $asksEnd) { EndPregnancySheet() }
        .deleteQuestionForShot()
    }

    static let endID = "core.settings.subscription"

    private var dueText: String {
        CalendarDay.date(dueDay)?.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, locale: AppLanguage.locale)) ?? T("home.nodue.button")
    }
}

/// Sprache der App, wirkt sofort.
struct LanguageSection: View {
    @AppStorage(AppLanguage.storageKey) private var language = AppLanguage.system.rawValue

    var body: some View {
        Section {
            Picker(T("profile.language"), selection: $language) {
                ForEach(AppLanguage.allCases) { Text($0.nativeName).tag($0.rawValue) }
            }
        } footer: {
            Text(T("profile.language.footer"))
        }
    }
}

private extension View {
    /// Nur Bildschirmfoto: dieselbe Rückfrage mit denselben Texten, die sonst erst nach einem Tipp erscheint.
    @ViewBuilder
    func deleteQuestionForShot() -> some View {
        #if DEBUG
        modifier(DeleteQuestionShot())
        #else
        self
        #endif
    }
}

#if DEBUG
private struct DeleteQuestionShot: ViewModifier {
    @State private var shows = false

    func body(content: Content) -> some View {
        content
            .confirmationDialog(CoreText.current("settings.delete.confirmTitle"), isPresented: $shows, titleVisibility: .visible) {
                Button(CoreText.current("settings.delete.confirm"), role: .destructive) {}
            } message: {
                Text(CoreText.current("settings.delete.message"))
            }
            .onAppear { shows = UserDefaults.standard.bool(forKey: "shotDeleteAsk") }
    }
}
#endif
