import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Tiere als runde Fotos, eigene Tierarztpraxis, Erinnerungen, Sprache; Abo, Daten und Rechtliches liegen eine Ebene tiefer.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @Query(sort: \HealthCheck.date, order: .reverse) private var checks: [HealthCheck]
    @AppStorage(CareReminders.weeklyKey) private var weekly = false
    @AppStorage(CareReminders.monthlyKey) private var monthly = false
    @AppStorage(CareReminders.checkupKey) private var checkup = false
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @AppStorage(Contact.nameKey) private var vetName = ""
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var editing: Pet?
    @State private var deleting: Pet?
    @State private var showAdd = false
    @State private var showVet = false
    @State private var refused = false
    @State private var path: [Page] = []
    /// Vorsorge-Erinnerung eingeschaltet, aber bei diesem Tier ist kein Datum bekannt.
    @State private var askDate: Pet?
    @Environment(\.dynamicTypeSize) private var typeSize

    enum Page: Hashable { case data, badges }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("tab.profile")).font(AppFont.text(.title, .semibold)).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        .padding(.bottom, 18)
                    animals
                    VStack(alignment: .leading, spacing: 0) {
                        Button(T("pet.add")) { showAdd = true }
                            .buttonStyle(QuietButtonStyle())
                            .accessibilityIdentifier("pet.add")
                            .padding(.vertical, 8)
                        Button { showVet = true } label: {
                            LinkRow(title: vetName.isEmpty ? T("vet.title") : vetName, detail: vetPhone.isEmpty ? T("vet.none") : vetPhone, minHeight: 58)
                        }
                        .buttonStyle(.plain)
                        care
                        languageRow
                        NavigationLink(value: Page.data) { LinkRow(title: T("profile.data"), minHeight: 58) }.buttonStyle(.plain)
                        if LookVariant.isTestBuild { lookRow }
                        Hairline()
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 28)
            }
            .paper()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .badges: BadgePage()
                case .data: settings
                }
            }
            .onAppear {
                // Bildschirmfoto (`-shotScrollTo subscription`): Abo-Block eine Ebene tiefer.
                if UserDefaults.standard.string(forKey: "shotScrollTo") != nil, path.isEmpty { path = [.data] }
            }
            .sheet(item: $editing) { PetEditor(pet: $0) }
            .sheet(isPresented: $showAdd) { PetEditor(pet: nil) }
            .sheet(item: $askDate) { CheckupDateSheet(pet: $0) }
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

    private var settings: some View {
        CoreSettingsView(appSectionFirst: false, onDeleteAllData: { PetStore.deleteEverything(context: context, badges: badges) }) {
            Section { NavigationLink(value: Page.badges) { Text(T("progress.badges")) } }
        }
        .navigationTitle(T("profile.data"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    // MARK: Tiere

    @ViewBuilder
    private var animals: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 22) {
                ForEach(pets) { animal($0, diameter: 164, alignment: .leading) }
            }
            .padding(.horizontal, 24)
        } else if pets.count > 2 {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 17) {
                    ForEach(pets) { animal($0, diameter: 140, alignment: .center).frame(width: 140) }
                }
                .padding(.horizontal, 24)
            }
        } else {
            HStack(alignment: .top, spacing: 17) {
                ForEach(pets) { animal($0, diameter: 156, alignment: .center).frame(maxWidth: 170) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
        }
    }

    private func animal(_ pet: Pet, diameter: CGFloat, alignment: HorizontalAlignment) -> some View {
        let state = PetState(pet, checks: checks)
        return Button { editing = pet } label: {
            VStack(alignment: alignment, spacing: 2) {
                PetStateFace(pet: pet, state: state, diameter: diameter).padding(.bottom, 6)
                Text(pet.displayName).font(AppFont.strong).foregroundStyle(Palette.ink)
                Text(pet.kind).font(AppFont.small).foregroundStyle(Palette.muted)
                if let state {
                    Text(state.text).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Palette.ink)
                }
            }
            .multilineTextAlignment(alignment == .leading ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("pet.edit"))
        // Erst fragen: Mit dem Tier geht seine ganze Akte.
        .contextMenu {
            Button(T("pet.edit")) { editing = pet }
            Button(T("pet.delete.short"), role: .destructive) { deleting = pet }
        }
    }

    // MARK: Erinnerungen und Sprache

    private var care: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            Text(T("profile.reminders")).font(AppFont.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 20)
                .padding(.bottom, 4)
            reminder(T("profile.reminder"), isOn: $weekly)
            Hairline()
            reminder(T("profile.reminder.monthly"), isOn: $monthly)
            Hairline()
            reminder(checkupTitle, isOn: $checkup) { askDate = pets.first { !$0.hasPassed && $0.lastCheckup == nil } }
            Text(T("profile.care.footer")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 16)
        }
    }

    /// „Vorsorge, nächste im Dezember“: der früheste Termin aller Tiere.
    private var checkupTitle: String {
        let next = pets.filter { !$0.hasPassed }.compactMap { Triage.nextCheckup(last: $0.lastCheckup, ageGroup: $0.ageGroup) }.filter { $0 > .now }.min()
        return next.map { T("profile.reminder.checkup.next", Dates.monthName($0)) } ?? T("profile.reminder.checkup")
    }

    private var languageRow: some View {
        Menu {
            Picker(T("profile.language"), selection: $language) {
                Text(T("profile.language.device")).tag("")
                ForEach(AppLang.codes, id: \.self) { code in
                    Text(verbatim: AppLang.nativeName(code)).tag(code)
                }
            }
        } label: {
            LinkRow(title: T("profile.language"), value: AppLang.nativeName(AppLang.current), minHeight: 58)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("profile.language")
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookRow: some View {
        Menu {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            LinkRow(title: T("look.title"), value: (LookVariant(rawValue: lookRaw) ?? .classic).title, minHeight: 58)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("profile.look")
    }

    /// Schalter, der erst beim Einschalten um Erlaubnis fragt und bei einem Nein ehrlich wieder ausgeht.
    private func reminder(_ title: String, isOn: Binding<Bool>, then: @escaping () -> Void = {}) -> some View {
        Toggle(isOn: Binding(get: { isOn.wrappedValue }, set: { on in
            isOn.wrappedValue = on
            Task { @MainActor in
                if on {
                    let allowed = await Reminders.requestPermission()
                    if !allowed {
                        isOn.wrappedValue = false
                        refused = true
                    } else {
                        then()
                    }
                }
                CareReminders.refresh(context)
            }
        })) {
            Text(title).font(AppFont.text(.body, .medium)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Palette.toggle)
        .padding(.trailing, 2)  // der Schalter zeichnet sonst über das Ende der Linie
        .padding(.vertical, 8)
        .frame(minHeight: 52)
    }
}

/// „Wann war die letzte Vorsorge?“ Ohne Datum kann nichts erinnern; „Weiß ich nicht“ ist erlaubt, dann fragt eine Mitteilung später nach.
struct CheckupDateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let pet: Pet
    @State private var date = Date.now
    @State private var notSaved = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(T("checkup.when", pet.displayName)).font(AppFont.title).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                DatePicker(T("pet.checkup"), selection: $date, in: ...Date.now, displayedComponents: .date)
                    .font(AppFont.body)
                Text(T("pet.checkup.footer")).font(AppFont.small).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(24)
            .padding(.top, 12)
        }
        .background(Palette.page.ignoresSafeArea())
        .bottomAction {
            Button(T("common.save")) {
                pet.lastCheckup = date
                guard context.keep(tells: false) else {
                    notSaved = true
                    return
                }
                CareReminders.refresh(context)
                dismiss()
            }
            .buttonStyle(.primary)
            Button(T("checkup.dontKnow")) { dismiss() }.buttonStyle(QuietButtonStyle())
        }
        .presentationDetents([.medium, .large])
        .onAppear { if let last = pet.lastCheckup { date = last } }
        .saveAlert($notSaved)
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
                    .font(AppFont.text(.footnote, .semibold)).foregroundStyle(date == nil ? Palette.muted : Palette.action)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 4)
        }
        .navigationTitle(T("progress.badges"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
