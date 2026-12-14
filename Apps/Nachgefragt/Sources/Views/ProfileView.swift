import SwiftUI
import PhotoCore

/// Profil (Knopf oben rechts): eigene Einstellungen der App vor den Blöcken des Kerns
/// (Abo, Datenschutz mit Zustimmung zurücknehmen, Hilfe, Rechtliches, alle Daten löschen).
struct ProfileView: View {
    @Environment(CoreServices.self) private var core
    @Environment(NoteStore.self) private var store
    @Environment(Asker.self) private var asker
    @Environment(Reader.self) private var reader
    @AppStorage(AppLanguageChoice.storageKey) private var language = AppLanguageChoice.system.rawValue
    @AppStorage(Prefs.readAloud) private var readAloud = true
    @AppStorage(Prefs.rate) private var rate = ReadingRate.slow.rawValue
    @AppStorage(Prefs.textSize) private var textSize = TextSize.large.rawValue
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""
    @State private var confirmNotes = false

    var body: some View {
        VStack(spacing: 0) {
            BackBar(title: T("profile.title"))
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteEverything) {
                languageSection
                readingSection
                sizeSection
                trustedSection
                notesSection
            }
            .scrollContentBackground(.hidden)
            .background(Look.paper)
        }
        .background(Look.paper.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .confirmationDialog(T("profile.notes.confirm"), isPresented: $confirmNotes, titleVisibility: .visible) {
            Button(T("profile.notes.delete"), role: .destructive) { store.deleteAll() }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private var languageSection: some View {
        Section {
            Picker(T("profile.language"), selection: Binding(
                get: { language },
                set: { value in
                    AppLanguageChoice.apply(AppLanguageChoice(rawValue: value) ?? .system)
                    language = value
                }
            )) {
                ForEach(AppLanguageChoice.allCases) { Text($0.nativeName).tag($0.rawValue) }
            }
            .font(Look.body)
        } header: {
            Text(T("profile.language")).font(Look.bodyStrong)
        } footer: {
            Text(T("profile.language.footer")).font(Look.small)
        }
    }

    private var readingSection: some View {
        Section {
            Toggle(T("profile.read.auto"), isOn: $readAloud)
                .font(Look.body)
            Picker(T("profile.read.rate"), selection: $rate) {
                ForEach(ReadingRate.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .font(Look.body)
            Button(T("profile.read.try")) {
                reader.speak(T("profile.read.sample"), languageCode: AppLanguageChoice.resolvedCode, rate: ReadingRate(rawValue: rate) ?? .slow)
            }
            .font(Look.bodyStrong)
        } header: {
            Text(T("profile.read")).font(Look.bodyStrong)
        }
    }

    private var sizeSection: some View {
        Section {
            Picker(T("profile.size"), selection: $textSize) {
                ForEach(TextSize.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .font(Look.body)
        } header: {
            Text(T("profile.size")).font(Look.bodyStrong)
        }
    }

    private var trustedSection: some View {
        Section {
            TextField(T("profile.trusted.name"), text: $trustedName)
                .font(Look.body)
                .textContentType(.name)
            TextField(T("profile.trusted.phone"), text: $trustedPhone)
                .font(Look.body)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
        } header: {
            Text(T("profile.trusted")).font(Look.bodyStrong)
        } footer: {
            Text(T("profile.trusted.footer")).font(Look.small)
        }
    }

    private var notesSection: some View {
        Section {
            Text(T("profile.notes.count", store.notes.count))
                .font(Look.body)
            Button(T("profile.notes.delete"), role: .destructive) { confirmNotes = true }
                .font(Look.bodyStrong)
                .disabled(store.notes.isEmpty)
        } header: {
            Text(T("profile.notes")).font(Look.bodyStrong)
        } footer: {
            Text(T("profile.notes.footer")).font(Look.small)
        }
    }

    /// „Alle Daten löschen“ des Kerns: Zettel, Einstellungen, Vertrauensperson, Entwürfe.
    /// Der Tageszähler der Gratis-Fragen bleibt (sonst wäre Löschen ein Weg zu unbegrenzten Gratis-Fragen).
    private func deleteEverything() {
        reader.stop()
        store.deleteAll()
        Prefs.removeAll()
        asker.forgetSession()
    }
}
