import SwiftUI
import SwiftData
import PhotoCore

/// Profil (Grundriss, gemeinsame Wahl Profil V2, frage-design-wohnidee-alle-4): oben der Gratis-Block als klar bedienbarer
/// Zugang zum Abo mit ehrlicher Folge, dann Sprache (sofort wirksam), Datenblatt „Was wird übertragen?“, Wohnsituation, Daten, Abzeichen;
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
                if !core.purchases.hasAccess, core.gate.freeScans > 0 {
                    Section {
                        quotaBlock.padding(.horizontal, Grundriss.gutter).padding(.vertical, 4)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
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
                    dataRow(T("profile.leaves.photo"), T("profile.leaves.photo.v"))
                    dataRow(T("profile.leaves.input"), T("profile.leaves.input.v"))
                    dataRow(T("profile.leaves.rooms"), T("profile.leaves.rooms.v"))
                } header: {
                    SectionLabel(T("profile.leaves"))
                } footer: {
                    Text(T("profile.ai.body"))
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

    /// Gratis-Block (Profil V2 + Astra-Verbesserung): Akzentrahmen, „2 von 3 Gratis-Vorschlägen übrig“, Kästchen,
    /// ehrliche Folge und ein sichtbarer Pfeil; tippen öffnet die Bezahlseite.
    private var quotaBlock: some View {
        Button { core.isPaywallPresented = true } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("profile.quota", core.gate.freeScansLeft, core.gate.freeScans))
                        .font(Grundriss.heading)
                        .foregroundStyle(Grundriss.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    Image(systemName: "arrow.right").foregroundStyle(Grundriss.accent)
                }
                freeBoxes
                Text(T("profile.quota.after"))
                    .font(Grundriss.note)
                    .foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("profile.quota.cta"))
                    .font(Grundriss.rowTitle)
                    .foregroundStyle(Grundriss.accent)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .grundrissBox(accented: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("profile.quota")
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
