import SwiftUI
import SwiftData
import PhotoCore

/// Profil als Datenblatt (Grundriss, Profil P1): oben ehrlich, was das Foto verlässt und was auf dem iPhone bleibt,
/// Gratis-Vorschläge als Kästchen, Sprache (sofort wirksam), Wohnsituation, gespeicherte Daten, Abzeichen;
/// dazu die Kern-Einstellungen (Abo als schlichte Zeilen, Datenschutz, Hilfe, Rechtliches).
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query private var rooms: [SavedRoom]
    @AppStorage(AppLanguage.storageKey) private var language = ""

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    GrundrissTitle(title: T("tab.profile"))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: Grundriss.gutter, bottom: 4, trailing: Grundriss.gutter))
                }
                Section {
                    dataRow(T("profile.leaves.photo"), T("profile.leaves.photo.v"))
                    dataRow(T("profile.leaves.input"), T("profile.leaves.input.v"))
                    dataRow(T("profile.leaves.rooms"), T("profile.leaves.rooms.v"))
                } header: {
                    SectionLabel(T("profile.leaves"))
                } footer: {
                    Text(T("profile.ai.body"))
                }
                if !core.purchases.hasAccess, core.gate.freeScans > 0 {
                    Section {
                        freeBoxes
                    } header: {
                        SectionLabel(T("profile.free"))
                    }
                }
                Section {
                    Picker(selection: $language) {
                        Text(T("profile.language.device")).tag("")
                        ForEach(AppLanguage.all, id: \.code) { Text($0.name).tag($0.code) }
                    } label: {
                        Text(T("profile.language"))
                    }
                    .accessibilityIdentifier("profile.language")
                } header: {
                    SectionLabel(T("profile.language"))
                } footer: {
                    Text(T("profile.language.footer"))
                }
                Section {
                    let housing = OnboardingStore.load()["housing"]
                    dataRow(T("profile.housing"), housing == "rent" ? T("q.housing.rent") : (housing == "own" ? T("q.housing.own") : "–"))
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                        .foregroundStyle(Grundriss.accent)
                } header: {
                    SectionLabel(T("profile.home"))
                }
                Section {
                    dataRow(T("profile.data.rooms"), "\(rooms.count)")
                    dataRow(T("profile.data.finished"), "\(rooms.filter(\.isFinished).count)")
                } header: {
                    SectionLabel(T("profile.data"))
                } footer: {
                    Text(T("profile.data.footer"))
                }
                Section {
                    BadgeGrid(store: badges).padding(.vertical, 6)
                } header: {
                    SectionLabel(T("profile.badges", badges.unlocked.count, badges.all.count))
                }
            }
            .listStyle(.grouped)
            .scrollContentBackground(.hidden)
            .background(Grundriss.bg.ignoresSafeArea())
            .navigationTitle(T("tab.profile"))
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Zeile wie im Datenblatt: links die Sache, rechts in Schreibmaschinenschrift, wohin sie geht.
    private func dataRow(_ key: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(key).font(.body).foregroundStyle(Grundriss.ink)
            Spacer(minLength: 8)
            Text(value)
                .font(Grundriss.label)
                .foregroundStyle(Grundriss.mute)
                .multilineTextAlignment(.trailing)
        }
        .listRowBackground(Grundriss.card)
        .accessibilityElement(children: .combine)
    }

    /// Gratis-Vorschläge als Kästchen: gefüllt = verbraucht, leer = noch übrig.
    private var freeBoxes: some View {
        let total = core.gate.freeScans
        let left = core.gate.freeScansLeft
        return HStack(spacing: 8) {
            ForEach(0..<total, id: \.self) { index in
                Rectangle()
                    .fill(index < total - left ? Grundriss.ink : Color.clear)
                    .overlay(Rectangle().strokeBorder(Grundriss.ink, lineWidth: 2))
                    .frame(width: 28, height: 28)
            }
            Text(T("profile.free.left", left, total))
                .font(Grundriss.figure)
                .foregroundStyle(Grundriss.ink)
                .padding(.leading, 8)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
        .listRowBackground(Grundriss.card)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("profile.free") + ": " + T("profile.free.left", left, total))
    }

    private func deleteAll() {
        try? context.delete(model: SavedRoom.self)
        try? context.save()
        badges.reset()
    }
}
