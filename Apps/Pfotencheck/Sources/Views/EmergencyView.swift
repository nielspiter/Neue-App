import SwiftUI
import SwiftData
import PhotoCore

/// Notfall: zuerst die zwei Knöpfe, dann die Warnzeichen. Immer frei, ohne Abo, ohne Foto, ohne Netz lesbar.
struct EmergencyView: View {
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""
    @State private var species: Species?

    private var shown: Species {
        species ?? (pets.first { $0.id.uuidString == selectedRaw } ?? pets.first)?.species ?? .dog
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("emergency.headline")).font(AppFont.rounded(.largeTitle, .bold)).foregroundStyle(Palette.ink)
                            .accessibilityAddTraits(.isHeader)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        Text(T("emergency.sub")).font(AppFont.body).foregroundStyle(Palette.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                    VStack(spacing: 6) {
                        EmergencyActions()
                        VetContactHint()
                    }
                    signs
                    TextSection(title: T("emergency.onTheWay")) {
                        Sentences(items: (1...4).map { T("emergency.way.\($0)") })
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        VetDisclaimer()
                        SourceLink(title: T("emergency.source"), url: Triage.sourceURL)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .paper()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var signs: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("emergency.signs")).font(AppFont.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: 8) {
                ForEach(Species.allCases) { item in
                    WordChip(title: T("species.\(item.rawValue)"), selected: item == shown) { species = item }
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Triage.redFlags(for: shown)) { flag in
                    Hairline()
                    Text(flag.title).font(AppFont.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 12)
                }
            }
            .padding(.top, 4)
        }
    }
}

/// Eigene Praxis hinterlegen, solange keine brauchbare Nummer gespeichert ist.
struct VetContactHint: View {
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @State private var showEditor = false

    var body: some View {
        if Contact.phoneURL(vetPhone) == nil {
            Button(T("emergency.addVet")) { showEditor = true }
                .buttonStyle(QuietButtonStyle())
                .sheet(isPresented: $showEditor) { VetContactEditor() }
        }
    }
}

/// Name und Telefonnummer der eigenen Tierarztpraxis (nur auf dem iPhone gespeichert).
struct VetContactEditor: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @AppStorage(Contact.nameKey) private var vetName = ""
    @State private var name = ""
    @State private var phone = ""

    /// Leer ist erlaubt (Nummer entfernen), eine unbrauchbare Nummer nicht: Sie fällt sonst erst im Notfall auf.
    private var isUsable: Bool { phone.trimmingCharacters(in: .whitespaces).isEmpty || Contact.phoneURL(phone) != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("vet.name"), text: $name)
                        .textContentType(.organizationName)
                    TextField(T("vet.phone"), text: $phone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                } footer: {
                    Text(isUsable ? T("vet.footer") : T("vet.invalid"))
                }
            }
            .navigationTitle(T("vet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        vetName = name.trimmingCharacters(in: .whitespaces)
                        vetPhone = phone.trimmingCharacters(in: .whitespaces)
                        dismiss()
                    }
                    .disabled(!isUsable)
                }
            }
            .onAppear {
                name = vetName
                phone = vetPhone
            }
        }
        .presentationDetents([.medium, .large])
    }
}
