import SwiftUI
import PhotoCore

/// Kinder: oben alle Kinder nebeneinander, darunter für jedes dieselbe Seite: wo es heute Nacht schläft, Allergie und
/// Medikamente, Kontakte zum Antippen, Alltag. Leere Angaben sind Zeilen zum Eintragen, nie „keine Angabe“.
/// „Groß zeigen“ und das geteilte Bild zeigen den Notfall-Ausweis; vor dem Teilen steht, was das Bild enthält.
struct ChildrenScreen: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var editing: Child?
    @State private var selected: UUID?
    @State private var showLarge = false
    @State private var showTrail = false
    @State private var shareItems: ShareItems?
    @State private var confirmShare: Child?

    var body: some View {
        Group {
            if let child = current { page(child) } else { empty }
        }
        .pageBackground()
        .statusBarCover()
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotChild 0` = erstes Kind).
            guard selected == nil, UserDefaults.standard.object(forKey: "shotChild") != nil else { return }
            let index = UserDefaults.standard.integer(forKey: "shotChild")
            if store.data.children.indices.contains(index) { selected = store.data.children[index].id }
        }
        .sheet(item: $editing) { child in
            ChildEditor(child: child, isNew: !store.data.children.contains { $0.id == child.id })
        }
        .sheet(isPresented: $showLarge) {
            if let child = current { LargeCardSheet(child: child) }
        }
        .sheet(isPresented: $showTrail) {
            if let child = current { ChangeTrail(child: child) }
        }
        .sheet(item: $shareItems) { items in ShareSheet(items: items.items) }
        .confirmationDialog(T("children.share.title"), isPresented: Binding(
            get: { confirmShare != nil },
            set: { if !$0 { confirmShare = nil } }
        ), titleVisibility: .visible, presenting: confirmShare) { child in
            Button(T("children.share.confirm")) { share(child) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: { child in
            Text(EmergencyCard.shareSummary(child))
        }
    }

    private var current: Child? {
        store.data.children.first { $0.id == selected } ?? store.data.children.first
    }

    // MARK: Seite eines Kindes

    private func page(_ child: Child) -> some View {
        FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                picker
                about(child)
                if let calculator = store.calculator, store.today >= calculator.firstDay {
                    TonightHouse(calculator: calculator)
                        .padding(.top, 16)
                }
                health(child)
                    .padding(.top, 20)
                contacts(child)
                    .padding(.top, 10)
                everyday(child)
                    .padding(.top, 28)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 10)
        } footer: {
            ButtonPair {
                Button(T("children.card.share")) { confirmShare = child }.buttonStyle(.soft)
            } second: {
                Button(T("children.card.large")) { showLarge = true }.buttonStyle(.ink)
            }
        }
    }

    /// Alle Kinder nebeneinander; das gezeigte trägt einen gefüllten Kreis. Bei vielen Kindern seitlich schiebbar.
    private var picker: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 22) {
                ForEach(store.data.children) { child in
                    ChildTab(name: child.name, isOn: child.id == current?.id) {
                        Haptics.tick()
                        selected = child.id
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// „5 Jahre, Kita Sonnenblume“
    @ViewBuilder
    private func about(_ child: Child) -> some View {
        let age = child.age(on: store.today).flatMap { $0 > 0 ? TN("count.years", $0) : nil }
        let text = [age, child.school.isEmpty ? nil : child.school].compactMap { $0 }.joined(separator: ", ")
        if !text.isEmpty {
            Text(text)
                .font(Style.text(.body))
                .foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
    }

    private func health(_ child: Child) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if child.allergies.isEmpty {
                AddRow(text: T("children.add.allergies")) { editing = child }.rowRule()
            } else {
                AllergyBox(text: child.allergies)
            }
            if child.medications.isEmpty {
                AddRow(text: T("children.add.medications")) { editing = child }.rowRule()
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("child.medications")).font(Style.text(.subheadline)).foregroundStyle(Style.mute)
                    Text(child.medications).font(Style.text(.body, weight: .semibold)).foregroundStyle(Style.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .rowRule()
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func contacts(_ child: Child) -> some View {
        let list = EmergencyCard.contacts(child)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(list) { ContactRow(contact: $0) }
            if list.isEmpty {
                AddRow(text: T("children.add.contacts")) { editing = child }.rowRule()
            }
        }
    }

    // MARK: Alltag

    private func everyday(_ child: Child) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("children.everyday"))
            if let day = child.sizesMeasured, !(child.shoeSize.isEmpty && child.clothingSize.isEmpty) {
                Text(T("children.measured", Fmt.dayMonth(day)))
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
            }
            VStack(spacing: 0) {
                if !child.shoeSize.isEmpty { fact(T("children.shoes"), child.shoeSize) }
                if !child.clothingSize.isEmpty { fact(T("children.clothing"), child.clothingSize) }
                if !child.notes.isEmpty { fact(T("child.notes"), child.notes) }
                ArrowRow(text: T("children.card.edit"), detail: T("children.changed", Fmt.date(child.updatedAt))) { editing = child }
                    .rowRule()
                if !child.history.isEmpty {
                    ArrowRow(text: T("children.trail")) { showTrail = true }.rowRule()
                }
                AddRow(text: T("children.add")) { editing = Child(name: "") }
            }
            .padding(.top, 4)
        }
    }

    private func fact(_ label: String, _ value: String) -> some View {
        RowFace(text: label, value: value, showsArrow: false)
            .textSelection(.enabled)
            .rowRule()
            .accessibilityElement(children: .combine)
    }

    // MARK: Leer

    private var empty: some View {
        FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    ScreenTitle(T("children.empty"))
                    Text(T("children.empty.text"))
                        .font(Style.text(.body))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 12)
                .padding(.bottom, 32)
                EmptyHouses(height: typeSize.isAccessibilitySize ? 150 : 230)
            }
        } footer: {
            Button(T("children.add")) { editing = Child(name: "") }.buttonStyle(.ink)
        }
    }

    /// Ausweis als Bild teilen (wird nur auf diesem iPhone erzeugt, geteilt wird über das Teilen-Menü).
    @MainActor
    private func share(_ child: Child) {
        let renderer = ImageRenderer(content:
            EmergencyCard(child: child, today: store.today, showsLinks: false)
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

/// Kreis mit Anfangsbuchstabe und Name; bewusst ohne eigene Farbe, denn Farbe bedeutet hier immer ein Zuhause.
private struct ChildTab: View {
    let name: String
    let isOn: Bool
    let action: () -> Void
    @ScaledMetric(relativeTo: .title) private var side: CGFloat = 42

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(name.first.map { String($0).uppercased() } ?? "")
                    .font(Style.text(.headline, weight: .semibold))
                    .foregroundStyle(isOn ? Style.onInk : Style.mute)
                    .frame(width: side, height: side)
                    .background { if isOn { Circle().fill(Style.ink) } }
                    .overlay { if !isOn { Circle().strokeBorder(Style.quiet, lineWidth: 1.6) } }
                    .accessibilityHidden(true)
                Text(name)
                    .font(Style.hero)
                    .foregroundStyle(isOn ? Style.ink : Style.mute)
                    .lineLimit(1)
            }
            .frame(minHeight: Style.tap)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isOn ? [.isSelected, .isHeader] : [])
    }
}

/// Das Haus von heute Nacht in voller Breite: bei wem, bis wann, und ein Fenster je Nacht (höchstens drei), das erste leuchtet.
private struct TonightHouse: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let calculator: PlanCalculator

    private var role: ParentRole { calculator.caretaker(on: store.today) }
    private var next: Changeover? { calculator.nextChangeover(after: store.today, nowMinutes: store.nowMinutes) }

    private var nights: Int {
        (1..<3).first { calculator.caretaker(on: store.today.adding(days: $0)) != role } ?? 3
    }

    private var title: String { T("children.tonight", store.place(role)) }

    private var detail: String? {
        guard let next else { return nil }
        let time = Fmt.time(next.minutes)
        switch store.today.days(until: next.day) {
        case 0: return T("plan.handover", time)
        case 1: return T("children.from.tomorrow", time, store.place(next.to))
        default: return T("children.from.day", Fmt.dayShort(next.day), time, store.place(next.to))
        }
    }

    var body: some View {
        let large = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            HouseBody(role: role, roof: 36)
                .frame(height: 104)
                .overlay(alignment: .bottomLeading) {
                    HStack(spacing: 10) {
                        if !large { words.foregroundStyle(Style.onHome(role)) }
                        Spacer(minLength: 0)
                        windows
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 66)
                }
            GroundLine().padding(.horizontal, -Style.gutter)
            if large { words.foregroundStyle(Style.ink).padding(.top, 14) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([title, detail].compactMap { $0 }.joined(separator: ", "))
    }

    private var words: some View {
        let large = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Style.text(.body, weight: .semibold))
            if let detail { Text(detail).font(Style.text(.subheadline)) }
        }
        .lineLimit(large ? nil : 1)
        .minimumScaleFactor(large ? 1 : 0.7)
        .dynamicTypeSize(...(large ? Style.largestType : DynamicTypeSize.xLarge))
        .fixedSize(horizontal: false, vertical: large)
    }

    private var windows: some View {
        HStack(spacing: 8) {
            ForEach(0..<nights, id: \.self) { index in
                NightWindow(role: role, width: 24, isLit: index == 0)
            }
        }
    }
}

/// Allergie auf ruhiger roter Fläche: erste Zeile groß, weitere Zeilen („Notfall-Set liegt in der Kita-Tasche“) darunter.
struct AllergyBox: View {
    let text: String

    var body: some View {
        let lines = text.split(separator: "\n", maxSplits: 1).map(String.init)
        let first = lines.first ?? text
        VStack(alignment: .leading, spacing: 4) {
            Text(T("children.card.allergy"))
                .font(Style.text(.subheadline, weight: .semibold))
                .foregroundStyle(Style.alert)
            Text(first)
                .font(Style.head(.title))
                .foregroundStyle(Style.alert)
                .keepsWords(first, kind: .title, width: 300)
            if lines.count > 1 {
                Text(lines[1]).font(Style.text(.body)).foregroundStyle(Style.ink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Style.alertTint, in: RoundedRectangle(cornerRadius: Style.radius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Notfall-Ausweis eines Kindes: Kopf mit Stand, Allergie groß auf ruhiger roter Tönung, Medikament und Hinweis gut
/// lesbar, Telefonnummern. Alles sind Angaben der Eltern, keine Empfehlung der App; leere Felder heißen „keine Angabe“.
/// Dieselbe Ansicht dient für Großansicht und geteiltes Bild.
struct EmergencyCard: View {
    let child: Child
    let today: CivilDay
    var showsLinks = true

    private var contacts: [CareContact] { Self.contacts(child) }

    static func contacts(_ child: Child) -> [CareContact] {
        (child.doctors + child.contacts).filter { !$0.name.isEmpty || !$0.phone.isEmpty }
    }

    /// Was das geteilte Bild enthält (vor dem Teilen gezeigt).
    static func shareSummary(_ child: Child) -> String {
        var parts: [String] = [child.name]
        if !child.allergies.isEmpty { parts.append(T("child.allergies")) }
        if !child.medications.isEmpty { parts.append(T("child.medications")) }
        let phones = contacts(child).filter { !$0.phone.isEmpty }.count
        if phones > 0 { parts.append(TN("children.share.phones", phones)) }
        parts.append(T("children.share.stand", Fmt.date(child.updatedAt)))
        return T("children.share.message", parts.joined(separator: ", "))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(ageLine)
                .font(Style.head(.title))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 10)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    SectionTitle(T("children.card.title"))
                    Spacer(minLength: 8)
                    stand
                }
                VStack(alignment: .leading, spacing: 2) {
                    SectionTitle(T("children.card.title"))
                    stand
                }
            }
            .padding(.bottom, 10)
            allergy
            medication
            ForEach(contacts) { contact in
                ContactRow(contact: contact, showsLink: showsLinks)
            }
            footer
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var stand: some View {
        Text(T("children.card.stand", Fmt.date(child.updatedAt)))
            .font(Style.text(.subheadline))
            .foregroundStyle(Style.mute)
    }

    /// „Mia, 5 Jahre“
    private var ageLine: String {
        guard let age = child.age(on: today), age > 0 else { return child.name }
        return child.name + ", " + TN("count.years", age)
    }

    /// Leer: „keine Angabe“, ohne Rot.
    @ViewBuilder
    private var allergy: some View {
        if child.allergies.isEmpty {
            missing(T("child.allergies"))
        } else {
            AllergyBox(text: child.allergies)
        }
    }

    /// Medikament und Notfallhinweis so groß wie Lesetext, fett; kein Fußnoten-Grau.
    @ViewBuilder
    private var medication: some View {
        if child.medications.isEmpty {
            missing(T("child.medications"))
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("child.medications"))
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
                Text(child.medications)
                    .font(Style.text(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Style.ink)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .rowRule()
            .accessibilityElement(children: .combine)
        }
    }

    /// „Medikamente: keine Angabe“ – nicht dasselbe wie „keine Medikamente“.
    private func missing(_ label: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                Spacer(minLength: 8)
                Text(T("children.card.none")).foregroundStyle(Style.mute)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                Text(T("children.card.none")).foregroundStyle(Style.mute)
            }
        }
        .font(Style.text(.body))
        .foregroundStyle(Style.ink)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .rowRule()
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        let history = child.history
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("children.card.source"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
            if let oldest = history.last {
                Text(TN("children.changes.count", history.count, Fmt.date(oldest.date)))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
            }
        }
        .padding(.top, 12)
    }
}

/// Ein Kontakt: Name, darunter Rolle und Nummer; die ganze Zeile ruft an.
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
            VStack(alignment: .leading, spacing: 2) {
                Text(contact.name.isEmpty ? contact.role : contact.name)
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.ink)
                if !contact.name.isEmpty, !contact.role.isEmpty {
                    Text(contact.role).font(Style.text(.subheadline)).foregroundStyle(Style.mute)
                }
                if !contact.phone.isEmpty {
                    Text(contact.phone)
                        .font(Style.number(.subheadline))
                        .foregroundStyle(Style.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if phone {
                Image(systemName: "phone")
                    .font(Style.text(.title3))
                    .foregroundStyle(Style.ink)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 58)
        .rowRule()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Ausweis groß (zum Zeigen, z. B. in der Kita).
struct LargeCardSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let child: Child

    var body: some View {
        VStack(spacing: 0) {
            FlowBar(leading: .close, onLeading: { dismiss() })
            ScrollView {
                EmergencyCard(child: child, today: store.today)
                    .dynamicTypeSize(DynamicTypeSize.accessibility1...Style.largestType)
                    .padding(.horizontal, Style.gutter)
                    .padding(.bottom, 32)
            }
        }
        .pageBackground()
    }
}

/// Was sich wann geändert hat, alter Wert durchgestrichen.
struct ChangeTrail: View {
    @Environment(\.dismiss) private var dismiss
    let child: Child

    var body: some View {
        VStack(spacing: 0) {
            FlowBar(leading: .close, onLeading: { dismiss() })
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenTitle(T("children.trail")).padding(.bottom, 16)
                    ForEach(child.history) { change in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Fmt.date(change.date)).font(Style.number(.footnote)).foregroundStyle(Style.mute)
                            changeText(change).font(Style.text(.body)).foregroundStyle(Style.ink)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .rowRule()
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, 32)
            }
        }
        .pageBackground()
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
    @State private var birthday = CivilDay(2020, 1, 1)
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
                Button(T("common.cancel"), role: .cancel) {}
            }
            .onAppear {
                if let day = child.birthday {
                    hasBirthday = true
                    birthday = day
                } else {
                    birthday = CivilDay(store.today.year - 6, 1, 1)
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
            saved = previous.recordingChanges(to: saved, at: saved.updatedAt, today: store.today)
        } else if !saved.shoeSize.isEmpty || !saved.clothingSize.isEmpty {
            saved.sizesMeasured = store.today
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
