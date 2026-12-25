import SwiftUI
import SwiftData
import PhotoCore

/// Notfall-Bereich: immer frei, ohne Abo und ohne Foto. Warnzeichen je Tierart, Praxis anrufen, Notdienst finden.
struct EmergencyView: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @State private var species: Species?
    @State private var showFood = false

    private var shown: Species { species ?? pets.first?.species ?? .dog }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(T("emergency.headline"), systemImage: "light.beacon.max.fill")
                            .font(theme.heading(.title3))
                            .foregroundStyle(Urgency.emergency.color)
                        Text(T("emergency.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Urgency.emergency.color.opacity(0.10), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))

                    EmergencyActions()
                    VetContactHint()

                    Button { showFood = true } label: {
                        Card {
                            HStack(spacing: 14) {
                                Image(systemName: "fork.knife.circle.fill")
                                    .font(.largeTitle)
                                    .foregroundStyle(theme.accent)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(T("food.title")).font(theme.font(.headline, weight: .semibold))
                                    Text(T("food.entry")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    SectionHeader(T("emergency.signs"))
                    Picker(T("emergency.species"), selection: Binding(get: { shown }, set: { species = $0 })) {
                        ForEach(Species.allCases) { item in
                            Text(T("species.\(item.rawValue)")).tag(item)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(theme.accent)
                    Card(padding: 6) {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(Triage.redFlags(for: shown)) { flag in
                                HStack(spacing: 12) {
                                    Image(systemName: flag.systemImage)
                                        .foregroundStyle(Urgency.emergency.color)
                                        .frame(width: 28)
                                    Text(flag.title).font(theme.font(.subheadline))
                                    Spacer(minLength: 0)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                            }
                        }
                    }

                    SectionHeader(T("emergency.onTheWay"))
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(1...4, id: \.self) { index in
                                Label(T("emergency.way.\(index)"), systemImage: "checkmark")
                                    .font(theme.font(.subheadline))
                            }
                        }
                    }
                    VetDisclaimer()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.emergency"))
            .sheet(isPresented: $showFood) { FoodCheckView() }
            .onAppear { if UserDefaults.standard.bool(forKey: "shotFood") { showFood = true } }
        }
    }
}

/// Hinweis, die eigene Praxis zu hinterlegen, solange keine Nummer gespeichert ist.
struct VetContactHint: View {
    @Environment(\.theme) private var theme
    @AppStorage("pfote.vetPhone") private var vetPhone = ""
    @State private var showEditor = false

    var body: some View {
        if Contact.phoneURL(vetPhone) == nil {
            Button { showEditor = true } label: {
                Label(T("emergency.addVet"), systemImage: "plus.circle.fill")
                    .font(theme.font(.subheadline, weight: .semibold))
            }
            .tint(theme.accent)
            .sheet(isPresented: $showEditor) { VetContactEditor() }
        }
    }
}

/// Name und Telefonnummer der eigenen Tierarztpraxis (nur auf dem iPhone gespeichert).
struct VetContactEditor: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("pfote.vetPhone") private var vetPhone = ""
    @AppStorage("pfote.vetName") private var vetName = ""
    @State private var name = ""
    @State private var phone = ""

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
                    Text(T("vet.footer"))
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
                }
            }
            .onAppear {
                name = vetName
                phone = vetPhone
            }
        }
        .presentationDetents([.medium])
    }
}
