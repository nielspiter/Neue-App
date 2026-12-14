import SwiftUI
import PhotoCore

/// Kinder-Infos je Kind: Ärzte, Allergien, Medikamente, Schule/Kita, Größen, Kontakte.
struct ChildrenScreen: View {
    @Environment(DataStore.self) private var store
    @State private var editing: Child?
    @State private var selected: UUID?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if store.data.children.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("children.empty")).font(Style.head(.title3)).foregroundStyle(Style.ink)
                            Text(T("children.empty.text")).font(Style.text(.body)).foregroundStyle(Style.mute)
                            Button(T("children.add")) { editing = Child(name: "") }.buttonStyle(BlockButtonStyle())
                        }
                        .ticket()
                    } else {
                        picker
                        if let child = current {
                            ChildCard(child: child, onEdit: { editing = child })
                        }
                        Button { editing = Child(name: "") } label: { Label(T("children.add"), systemImage: "plus") }
                            .buttonStyle(LineButtonStyle())
                    }
                }
                .padding(16)
            }
            .timecardBackground()
            .navigationTitle(T("tab.children"))
            .sheet(item: $editing) { child in
                ChildEditor(child: child, isNew: !store.data.children.contains { $0.id == child.id })
            }
        }
    }

    private var current: Child? {
        store.data.children.first { $0.id == selected } ?? store.data.children.first
    }

    private var picker: some View {
        HStack(spacing: 8) {
            ForEach(store.data.children) { child in
                let isOn = child.id == current?.id
                Button { selected = child.id } label: {
                    Text(child.name)
                        .font(Style.text(.body, weight: .semibold))
                        .foregroundStyle(isOn ? Color.white : Style.ink)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 44)
                        .background(isOn ? Style.ink : Color.clear, in: RoundedRectangle(cornerRadius: Style.radius))
                        .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }
}

/// Karteikarte eines Kindes.
struct ChildCard: View {
    let child: Child
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(child.name).font(Style.head(.largeTitle)).foregroundStyle(Style.ink)
                if let age = child.age(on: .today) {
                    Text(T("children.age", "\(age)")).font(Style.number(.title3, weight: .regular)).foregroundStyle(Style.mute)
                }
                Spacer()
                Button(T("common.edit"), action: onEdit)
                    .font(Style.text(.body, weight: .semibold))
                    .frame(minHeight: 44)
            }
            if !child.allergies.isEmpty {
                // Allergien stehen oben und auffällig: im Notfall zählt das zuerst.
                VStack(alignment: .leading, spacing: 2) {
                    FieldLabel(T("child.allergies"))
                    Text(child.allergies).font(Style.text(.title3, weight: .semibold)).foregroundStyle(Style.homeA)
                }
            }
            field(T("child.medications"), child.medications)
            field(T("child.school"), child.school)
            HStack(spacing: 24) {
                field(T("child.shoes"), child.shoeSize, number: true)
                field(T("child.clothing"), child.clothingSize, number: true)
            }
            contacts(T("child.doctors"), child.doctors)
            contacts(T("child.contacts"), child.contacts)
            field(T("child.notes"), child.notes)
            Text(T("children.updated", Fmt.dateTime(child.updatedAt)))
                .font(Style.text(.caption))
                .foregroundStyle(Style.mute)
        }
        .ticket()
    }

    @ViewBuilder
    private func field(_ label: String, _ value: String, number: Bool = false) -> some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                FieldLabel(label)
                Text(value)
                    .font(number ? Style.number(.title2) : Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .textSelection(.enabled)
            }
        }
    }

    @ViewBuilder
    private func contacts(_ label: String, _ list: [CareContact]) -> some View {
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel(label)
                ForEach(list) { contact in
                    HStack {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(contact.name).font(Style.text(.body, weight: .semibold))
                            Text(contact.role).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                        }
                        Spacer()
                        if let url = URL(string: "tel:" + contact.phone.filter { $0.isNumber || $0 == "+" }), !contact.phone.isEmpty {
                            Link(destination: url) {
                                Text(contact.phone).font(Style.number(.subheadline))
                            }
                            .frame(minHeight: 44)
                        }
                    }
                    .foregroundStyle(Style.ink)
                }
            }
        }
    }
}

/// Kinder-Infos bearbeiten.
struct ChildEditor: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var child: Child
    let isNew: Bool
    @State private var hasBirthday = false
    @State private var birthday: CivilDay = CivilDay(CivilDay.today.year - 6, 1, 1)
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("child.name"), text: $child.name)
                        .textContentType(.givenName)
                    Toggle(T("child.birthday.known"), isOn: $hasBirthday)
                    if hasBirthday { DayPicker(title: T("child.birthday"), day: $birthday) }
                }
                Section {
                    TextField(T("child.allergies"), text: $child.allergies, axis: .vertical)
                    TextField(T("child.medications"), text: $child.medications, axis: .vertical)
                    TextField(T("child.school"), text: $child.school)
                    TextField(T("child.shoes"), text: $child.shoeSize)
                    TextField(T("child.clothing"), text: $child.clothingSize)
                    TextField(T("child.notes"), text: $child.notes, axis: .vertical)
                }
                contactSection(T("child.doctors"), list: $child.doctors, defaultRole: T("child.doctor.role"))
                contactSection(T("child.contacts"), list: $child.contacts, defaultRole: T("child.contact.role"))
                if !isNew {
                    Section {
                        Button(T("common.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .navigationTitle(isNew ? T("children.add") : child.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save)
                        .disabled(child.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .confirmationDialog(T("child.delete.confirm", child.name), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) {
                    let id = child.id
                    store.update { $0.children.removeAll { $0.id == id } }
                    dismiss()
                }
            }
            .onAppear {
                if let day = child.birthday {
                    hasBirthday = true
                    birthday = day
                }
            }
        }
    }

    private func contactSection(_ title: String, list: Binding<[CareContact]>, defaultRole: String) -> some View {
        Section {
            ForEach(list) { $contact in
                VStack(alignment: .leading) {
                    TextField(T("contact.role"), text: $contact.role)
                    TextField(T("contact.name"), text: $contact.name)
                    TextField(T("contact.phone"), text: $contact.phone)
                        .keyboardType(.phonePad)
                }
            }
            .onDelete { list.wrappedValue.remove(atOffsets: $0) }
            Button { list.wrappedValue.append(CareContact(role: defaultRole, name: "")) } label: {
                Label(T("contact.add"), systemImage: "plus")
            }
        } header: {
            Text(title)
        }
    }

    private func save() {
        var saved = child
        saved.name = saved.name.trimmingCharacters(in: .whitespaces)
        saved.birthday = hasBirthday ? birthday : nil
        saved.updatedAt = Date()
        store.update { data in
            if let index = data.children.firstIndex(where: { $0.id == saved.id }) {
                data.children[index] = saved
            } else {
                data.children.append(saved)
            }
        }
        dismiss()
    }
}
