import SwiftUI
import PhotoCore

/// Kinder-Infos (Entwurf kinder-2 „Notfall-Ausweis“): Allergie als größtes Element, Medikament, Telefonnummern mit
/// großen Anruf-Flächen; darunter Alltag, Größen-Lineal (Idee aus kinder-3) und Änderungsspur (Idee aus kinder-4).
struct ChildrenScreen: View {
    @Environment(DataStore.self) private var store
    @State private var editing: Child?
    @State private var selected: UUID?
    @State private var showLarge = false
    @State private var shareItems: ShareItems?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    if store.data.children.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("children.empty")).font(Style.head(.title3)).foregroundStyle(Style.ink)
                            Text(T("children.empty.text")).font(Style.text(.body)).foregroundStyle(Style.mute)
                            Button(T("children.add")) { editing = Child(name: "") }.buttonStyle(BlockButtonStyle.ink)
                        }
                        .ticket()
                        .padding(.top, 12)
                    } else if let child = current {
                        EmergencyCard(child: child)
                            .padding(.top, 12)
                        ButtonPair {
                            Button(T("children.card.large")) { showLarge = true }
                                .buttonStyle(BlockButtonStyle.ink)
                        } second: {
                            Button(T("children.card.share")) { share(child) }
                                .buttonStyle(LineButtonStyle())
                        }
                        .padding(.top, 12)
                        everyday(child)
                            .padding(.top, 22)
                        SizeRulers(children: store.data.children, selected: child.id)
                            .padding(.top, 22)
                        ChangeTrail(child: child)
                            .padding(.top, 22)
                        ButtonPair {
                            Button(T("common.edit")) { editing = child }
                                .buttonStyle(LineButtonStyle())
                        } second: {
                            Button { editing = Child(name: "") } label: { Label(T("children.add"), systemImage: "plus") }
                                .buttonStyle(LineButtonStyle())
                        }
                        .padding(.top, 22)
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .timecardBackground()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $editing) { child in
                ChildEditor(child: child, isNew: !store.data.children.contains { $0.id == child.id })
            }
            .sheet(isPresented: $showLarge) {
                if let child = current { LargeCardSheet(child: child) }
            }
            .sheet(item: $shareItems) { items in ShareSheet(items: items.items) }
        }
    }

    private var current: Child? {
        store.data.children.first { $0.id == selected } ?? store.data.children.first
    }

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center) {
                title
                Spacer(minLength: 10)
                picker
            }
            VStack(alignment: .leading, spacing: 8) {
                title
                picker
            }
        }
    }

    private var title: some View {
        Text(T("tab.children"))
            .font(Style.hero)
            .foregroundStyle(Style.ink)
            .accessibilityAddTraits(.isHeader)
    }

    /// Umschalter „Leo 8 | Mia 5“ wie zwei Felder einer Karte.
    private var picker: some View {
        HStack(spacing: 0) {
            ForEach(store.data.children) { child in
                let isOn = child.id == current?.id
                Button { selected = child.id } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(child.name)
                            .font(Style.text(.body, weight: .bold))
                        if let age = child.age(on: .today) {
                            Text("\(age)").font(Style.number(.footnote, weight: .regular))
                        }
                    }
                    .foregroundStyle(isOn ? Style.onInk : Style.ink)
                    .lineLimit(1)
                    .padding(.horizontal, 14)
                    .frame(minHeight: Style.tap)
                    .background(isOn ? Style.inkFill : Style.card)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Style.radius))
        .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
        .fixedSize()
    }

    /// Alltag: Kita/Schule, Größen, Notizen.
    private func everyday(_ child: Child) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                FieldLabel(T("children.everyday"))
                Spacer(minLength: 8)
                Text(T("children.changed", Fmt.date(child.updatedAt)))
                    .font(Style.number(.footnote, weight: .regular))
                    .foregroundStyle(Style.mute)
            }
            .padding(.bottom, 4)
            if !child.school.isEmpty { fact(T("child.school"), child.school) }
            if !child.shoeSize.isEmpty || !child.clothingSize.isEmpty {
                fact(T("children.sizes"), [child.shoeSize, child.clothingSize].map { $0.isEmpty ? "–" : $0 }.joined(separator: " · "))
            }
            if !child.notes.isEmpty { fact(T("child.notes"), child.notes) }
        }
    }

    private func fact(_ label: String, _ value: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                Text(label).font(Style.text(.body)).foregroundStyle(Style.ink)
                Spacer(minLength: 10)
                Text(value).font(Style.text(.body, weight: .bold)).foregroundStyle(Style.ink)
                    .multilineTextAlignment(.trailing)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                Text(value).font(Style.text(.body, weight: .bold)).foregroundStyle(Style.ink)
            }
        }
        .textSelection(.enabled)
        .frame(minHeight: Style.tap)
        .rowRule()
        .accessibilityElement(children: .combine)
    }

    /// Ausweis als Bild teilen (wird nur auf diesem iPhone erzeugt, geteilt wird über das Teilen-Menü).
    @MainActor
    private func share(_ child: Child) {
        let renderer = ImageRenderer(content:
            EmergencyCard(child: child, showsLinks: false)
                .frame(width: 360)
                .padding(16)
                .background(Style.background)
                .environment(\.colorScheme, .light)
        )
        renderer.scale = 3
        if let image = renderer.uiImage {
            shareItems = ShareItems(items: [image])
        }
    }
}

/// Notfall-Ausweis eines Kindes: Kopf wie eine Fahrkarte, Allergie groß und farbig, Medikament, Telefonnummern.
struct EmergencyCard: View {
    let child: Child
    var showsLinks = true

    private var contacts: [CareContact] {
        (child.doctors + child.contacts).filter { !$0.name.isEmpty || !$0.phone.isEmpty }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("children.card.title").uppercased())
                    .font(Style.number(.footnote, weight: .bold))
                    .tracking(1.4)
                Spacer(minLength: 8)
                Text(ageLine.uppercased())
                    .font(Style.number(.footnote, weight: .bold))
                    .tracking(1.2)
            }
            .foregroundStyle(Style.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .overlay(alignment: .bottom) { DashedRule() }
            if !child.allergies.isEmpty {
                allergy
            }
            if !child.medications.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("children.card.medication")).font(Style.text(.body)).foregroundStyle(Style.ink)
                    Text(child.medications).font(Style.text(.footnote)).foregroundStyle(Style.ink.opacity(0.8))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .rowRule(Style.line.opacity(0.5))
            }
            ForEach(contacts) { contact in
                ContactRow(contact: contact, showsLink: showsLinks)
            }
            if child.allergies.isEmpty && child.medications.isEmpty && contacts.isEmpty {
                Text(T("children.card.empty"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
                    .padding(14)
            }
            footer
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
        .clipShape(RoundedRectangle(cornerRadius: Style.radius))
        .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
    }

    private var ageLine: String {
        guard let age = child.age(on: .today) else { return child.name }
        return T("children.card.age", child.name, "\(age)")
    }

    /// Erste Zeile groß, weitere Zeilen (z. B. „Notfallset liegt im Kita-Fach“) darunter.
    private var allergy: some View {
        let lines = child.allergies.split(separator: "\n", maxSplits: 1).map(String.init)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("child.allergies"))
                .font(Style.text(.footnote, weight: .semibold))
            Text(lines.first ?? child.allergies)
                .font(Style.head(.title))
                .fixedSize(horizontal: false, vertical: true)
            if lines.count > 1 {
                Text(lines[1]).font(Style.text(.subheadline))
            }
        }
        .foregroundStyle(Style.onInk)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Style.uncertain)
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        let history = child.history
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("children.changed", Fmt.date(child.updatedAt)))
            if let oldest = history.last {
                Text(T("children.changes.count", "\(history.count)", Fmt.date(oldest.date)))
            }
        }
        .font(Style.number(.footnote, weight: .regular))
        .foregroundStyle(Style.mute)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }
}

/// Eine Telefonnummer: die ganze Zeile ist antippbar, rechts zusätzlich ein großer Hörer.
struct ContactRow: View {
    let contact: CareContact
    var showsLink = true

    private var url: URL? {
        let digits = contact.phone.filter { $0.isNumber || $0 == "+" }
        return digits.isEmpty ? nil : URL(string: "tel:" + digits)
    }

    var body: some View {
        if let url, showsLink {
            Link(destination: url) { content(phone: true) }
                .accessibilityHint(T("children.call.hint"))
        } else {
            content(phone: url != nil)
        }
    }

    private func content(phone: Bool) -> some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(contact.name).font(Style.text(.body)).foregroundStyle(Style.ink)
                Text(contact.role).font(Style.text(.footnote)).foregroundStyle(Style.ink.opacity(0.75))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !contact.phone.isEmpty {
                Text(contact.phone)
                    .font(Style.number(.subheadline, weight: .regular))
                    .foregroundStyle(Style.ink)
                    .multilineTextAlignment(.trailing)
            }
            if phone {
                Image(systemName: "phone")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(Style.ink)
                    .frame(width: Style.tap, height: Style.tap)
                    .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .rowRule(Style.line.opacity(0.5))
    }
}

/// Ausweis groß (zum Zeigen, z. B. in der Kita).
struct LargeCardSheet: View {
    @Environment(\.dismiss) private var dismiss
    let child: Child

    var body: some View {
        NavigationStack {
            ScrollView {
                EmergencyCard(child: child)
                    .dynamicTypeSize(.accessibility1)
                    .padding(Style.gutter)
            }
            .timecardBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }
}

/// Größen-Lineal (Idee aus kinder-3): alle Kinder auf einem Maßband, mit Messdatum.
struct SizeRulers: View {
    let children: [Child]
    let selected: UUID

    var body: some View {
        let clothing = marks(\.clothingSize)
        let shoes = marks(\.shoeSize)
        if !clothing.isEmpty || !shoes.isEmpty {
            VStack(alignment: .leading, spacing: 18) {
                if !clothing.isEmpty {
                    SizeRuler(title: T("child.clothing"), note: measuredNote(\.clothingSize), marks: clothing, step: 6)
                }
                if !shoes.isEmpty {
                    SizeRuler(title: T("child.shoes"), note: measuredNote(\.shoeSize), marks: shoes, step: 1)
                }
            }
        }
    }

    private func marks(_ field: KeyPath<Child, String>) -> [SizeRuler.Mark] {
        children.compactMap { child in
            guard let value = Child.sizeNumber(child[keyPath: field]) else { return nil }
            return SizeRuler.Mark(id: child.id, label: "\(child.name) \(child[keyPath: field])", value: value,
                                  selected: child.id == selected)
        }
    }

    /// „gemessen 28. Nov.“ (jüngstes Messdatum der Kinder mit diesem Wert).
    private func measuredNote(_ field: KeyPath<Child, String>) -> String? {
        let days = children.filter { !$0[keyPath: field].isEmpty }.compactMap(\.sizesMeasured)
        guard let latest = days.max() else { return nil }
        return T("children.measured", Fmt.dayMonth(latest))
    }
}

struct SizeRuler: View {
    struct Mark: Identifiable {
        let id: UUID
        let label: String
        let value: Double
        let selected: Bool
    }

    let title: String
    let note: String?
    let marks: [Mark]
    let step: Double
    @ScaledMetric(relativeTo: .footnote) private var tagHeight: CGFloat = 24
    @ScaledMetric(relativeTo: .footnote) private var labelHeight: CGFloat = 18
    private let boxHeight: CGFloat = 34

    /// Bereich des Lineals: zwei Teilstriche Luft links und rechts, auf Teilstriche gerundet.
    private var bounds: (low: Double, high: Double) {
        let values = marks.map(\.value)
        let low = ((values.min() ?? 0) - 2 * step) / step
        let high = ((values.max() ?? 0) + 2 * step) / step
        return (low.rounded(.down) * step, max(high.rounded(.up), low.rounded(.down) + 4) * step)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(Style.text(.body, weight: .bold)).foregroundStyle(Style.ink)
                Spacer(minLength: 8)
                if let note {
                    Text(note).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                }
            }
            GeometryReader { proxy in
                let width = proxy.size.width
                let range = bounds
                let span = max(range.high - range.low, step)
                let ticks = Int((span / step).rounded())
                ZStack(alignment: .topLeading) {
                    Rectangle()
                        .fill(Style.card)
                        .overlay(Rectangle().stroke(Style.line, lineWidth: Style.lineWidth))
                        .frame(width: width, height: boxHeight)
                        .offset(y: tagHeight + 4)
                    ForEach(0...ticks, id: \.self) { index in
                        let x = width * CGFloat(Double(index) * step / span)
                        Rectangle()
                            .fill(Style.ink)
                            .frame(width: 1, height: index % 2 == 0 ? 12 : 7)
                            .position(x: x, y: tagHeight + 4 + (index % 2 == 0 ? 6 : 3.5))
                        if index % 2 == 0 {
                            Text(Self.format(range.low + Double(index) * step))
                                .font(Style.number(.footnote, weight: .regular))
                                .foregroundStyle(Style.mute)
                                .fixedSize()
                                .position(x: min(max(x, 12), width - 12), y: tagHeight + 4 + boxHeight + labelHeight / 2 + 2)
                        }
                    }
                    ForEach(marks) { mark in
                        let x = width * CGFloat((mark.value - range.low) / span)
                        Rectangle()
                            .fill(Style.ink)
                            .frame(width: 4, height: boxHeight + 4)
                            .position(x: x, y: tagHeight + 2 + boxHeight / 2 + 2)
                        Text(mark.label)
                            .font(Style.number(.footnote))
                            .foregroundStyle(mark.selected ? Style.onInk : Style.ink)
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(mark.selected ? Style.inkFill : Style.card, in: RoundedRectangle(cornerRadius: 2))
                            .overlay(RoundedRectangle(cornerRadius: 2).stroke(Style.line, lineWidth: 1))
                            .position(x: min(max(x, 40), max(width - 40, 40)), y: tagHeight / 2)
                    }
                }
            }
            .frame(height: tagHeight + 4 + boxHeight + labelHeight + 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): " + marks.map(\.label).joined(separator: ", ") + (note.map { ", " + $0 } ?? ""))
    }

    static func format(_ value: Double) -> String {
        value == value.rounded() ? "\(Int(value))" : String(format: "%.1f", value)
    }
}

/// Änderungsspur (Idee aus kinder-4): was sich wann geändert hat, alter Wert durchgestrichen.
struct ChangeTrail: View {
    let child: Child

    var body: some View {
        let history = Array(child.history.prefix(6))
        if !history.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                FieldLabel(T("children.trail"))
                    .padding(.bottom, 8)
                ForEach(Array(history.enumerated()), id: \.element.id) { index, change in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(spacing: 0) {
                            Rectangle()
                                .fill(index == 0 ? Style.ink : Style.card)
                                .frame(width: 14, height: 14)
                                .overlay(Rectangle().stroke(Style.ink, lineWidth: 2))
                                .padding(.top, 3)
                            Rectangle()
                                .fill(Style.ink)
                                .frame(width: 2)
                                .frame(maxHeight: .infinity)
                                .opacity(index == history.count - 1 ? 0 : 1)
                        }
                        .frame(width: 14)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Fmt.date(change.date).uppercased())
                                .font(Style.number(.footnote, weight: .regular))
                                .foregroundStyle(Style.mute)
                            changeText(change)
                                .font(Style.text(.body))
                                .foregroundStyle(Style.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.bottom, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func changeText(_ change: ChildChange) -> Text {
        let label = Text(T(change.labelKey) + ": ")
        if change.old.isEmpty {
            return label + Text(T("children.trail.new") + " ") + Text(change.new).bold()
        }
        if change.new.isEmpty {
            return label + Text(change.old).strikethrough() + Text(" " + T("children.trail.removed"))
        }
        return label + Text(change.old).strikethrough() + Text(" ") + Text(change.new).bold()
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
                        .accessibilityHint(T("child.allergies.hint"))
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
        if let previous = store.data.children.first(where: { $0.id == saved.id }) {
            saved = previous.recordingChanges(to: saved, at: saved.updatedAt, today: .today)
        } else if !saved.shoeSize.isEmpty || !saved.clothingSize.isEmpty {
            saved.sizesMeasured = .today
        }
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
