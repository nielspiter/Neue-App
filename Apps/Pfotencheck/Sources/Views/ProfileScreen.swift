import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Tiere, eigene Tierarztpraxis, Erinnerungen, Sprache, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @AppStorage(CareReminders.weeklyKey) private var weekly = false
    @AppStorage(CareReminders.monthlyKey) private var monthly = false
    @AppStorage(CareReminders.checkupKey) private var checkup = false
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @AppStorage(Contact.nameKey) private var vetName = ""
    @AppStorage(AppLang.key) private var language = ""
    @State private var editing: Pet?
    @State private var deleting: Pet?
    @State private var showAdd = false
    @State private var showVet = false
    @State private var refused = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: { PetStore.deleteEverything(context: context, badges: badges) }) {
                petSection
                careSection
                languageSection
            }
            .navigationTitle(T("tab.profile"))
            .sheet(item: $editing) { PetEditor(pet: $0) }
            .sheet(isPresented: $showAdd) { PetEditor(pet: nil) }
            .sheet(isPresented: $showVet) { VetContactEditor() }
            .confirmationDialog(T("pet.delete.confirm", deleting?.displayName ?? ""),
                                isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                                titleVisibility: .visible) {
                Button(T("pet.delete"), role: .destructive) {
                    let pet = deleting
                    deleting = nil
                    if let pet { PetStore.delete(pet, context: context) }
                }
                Button(T("common.cancel"), role: .cancel) { deleting = nil }
            } message: {
                Text(T("pet.delete.message"))
            }
            .alert(T("rem.denied.title"), isPresented: $refused) {
                Button(T("rem.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("rem.denied"))
            }
        }
    }

    private var petSection: some View {
        Section {
            ForEach(pets) { pet in
                Button { editing = pet } label: {
                    HStack(spacing: 14) {
                        BodyFigure(species: pet.species, coat: pet.coat).frame(width: 58)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(pet.displayName).font(AppFont.strong).foregroundStyle(Palette.ink)
                            Text("\(T("species.\(pet.speciesRaw)")), \(T("age.\(pet.ageGroupRaw)"))")
                                .font(AppFont.small).foregroundStyle(Palette.muted)
                        }
                    }
                }
                .swipeActions {
                    // Erst fragen: Mit dem Tier geht seine ganze Akte.
                    Button(T("pet.delete.short")) { deleting = pet }.tint(Palette.alarm)
                }
            }
            Button(T("pet.add")) { showAdd = true }
        } header: {
            Text(T("profile.pets"))
        }
    }

    private var careSection: some View {
        Section {
            Button { showVet = true } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(vetName.isEmpty ? T("vet.title") : vetName).foregroundStyle(Palette.ink)
                    Text(vetPhone.isEmpty ? T("vet.none") : vetPhone).font(AppFont.small).foregroundStyle(Palette.muted)
                }
            }
            reminder(T("profile.reminder"), isOn: $weekly)
            reminder(T("profile.reminder.monthly"), isOn: $monthly)
            reminder(T("profile.reminder.checkup"), isOn: $checkup)
            NavigationLink { BadgePage() } label: { Text(T("progress.badges")) }
        } header: {
            Text(T("profile.care"))
        } footer: {
            Text(T("profile.care.footer"))
        }
    }

    private var languageSection: some View {
        Section {
            Picker(T("profile.language"), selection: $language) {
                Text(T("profile.language.device")).tag("")
                ForEach(AppLang.codes, id: \.self) { code in
                    Text(verbatim: AppLang.nativeName(code)).tag(code)
                }
            }
            .accessibilityIdentifier("profile.language")
        }
    }

    /// Schalter, der erst beim Einschalten um Erlaubnis fragt und bei einem Nein ehrlich wieder ausgeht.
    private func reminder(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: Binding(get: { isOn.wrappedValue }, set: { on in
            isOn.wrappedValue = on
            Task { @MainActor in
                if on {
                    let allowed = await Reminders.requestPermission()
                    if !allowed {
                        isOn.wrappedValue = false
                        refused = true
                    }
                }
                CareReminders.refresh(context)
            }
        }))
    }
}

/// Abzeichen als ruhige Liste: was geschafft ist, mit Datum, und was noch kommt.
struct BadgePage: View {
    @Environment(BadgeStore.self) private var badges

    var body: some View {
        List(badges.all) { badge in
            let date = badges.unlocked[badge.id]
            VStack(alignment: .leading, spacing: 3) {
                Text(badge.title).font(AppFont.strong).foregroundStyle(date == nil ? Palette.muted : Palette.ink)
                Text(badge.detail).font(AppFont.small).foregroundStyle(Palette.muted)
                Text(date.map { T("badge.since", Dates.medium($0)) } ?? T("badge.open"))
                    .font(AppFont.rounded(.footnote, .semibold)).foregroundStyle(date == nil ? Palette.muted : Palette.action)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 4)
        }
        .navigationTitle(T("progress.badges"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
