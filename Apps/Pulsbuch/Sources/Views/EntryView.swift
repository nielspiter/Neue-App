import SwiftUI
import SwiftData
import PhotoCore

/// Kernablauf „Wert eintragen“: drei Zahlen, das Feld springt nach jeder selbst weiter, Zeit = jetzt (änderbar), Arm und Haltung
/// als Auswahlreihen, alles Weitere hinter einem Knopf. Ziel: 3 Zahlen + 1 Tipp bis gespeichert.
struct EntryView: View {
    let existing: Reading?
    var onSaved: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(People.self) private var people

    enum Field: Hashable { case systolic, diastolic, pulse, weight, note }
    @FocusState private var focus: Field?
    @State private var systolic = ""
    @State private var diastolic = ""
    @State private var pulse = ""
    @State private var weight = ""
    @State private var note = ""
    @State private var tags: Set<ReadingTag> = []
    @State private var date = Date()
    /// Hat der Nutzer die Zeit selbst gestellt? Sonst zählt der Augenblick des Speicherns.
    @State private var dateChosen = false
    @State private var showExtras = false
    @State private var confirmDelete = false
    @State private var confirmDiscard = false
    @State private var saveFailed = false
    @State private var isDone = false

    private var numbersCheck: EntryCheck {
        Insights.check(systolic: Int(systolic), diastolic: Int(diastolic), pulse: Int(pulse))
    }
    private var weightIsFine: Bool {
        if case .failure = Insights.weight(weight) { return false }
        return true
    }
    private var canSave: Bool { numbersCheck == .ok && weightIsFine && !isDone }
    /// Es ginge etwas verloren, wenn die Seite jetzt zuginge.
    private var hasInput: Bool {
        if let existing {
            if systolic != String(existing.systolic) || diastolic != String(existing.diastolic) { return true }
            if pulse != Self.pulseText(existing.pulse) || weight != Self.weightText(existing.weightKg) { return true }
            return note != existing.note || tags != existing.tags || dateChosen
        }
        return ![systolic, diastolic, pulse, weight, note].allSatisfy(\.isEmpty)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    PraxisTitle(text: existing == nil ? T("entry.add") : T("entry.title.edit"),
                                sub: people.hasSeveral ? T("entry.for", people.active.title) : nil)
                    numberFields
                    message
                    if numbersCheck == .ok, let s = Int(systolic), let d = Int(diastolic),
                       Insights.isVeryHigh(systolic: s, diastolic: d) { VeryHighNotice() }
                    DatePicker(T("entry.time"), selection: chosenDate, in: ...Date.now)
                        .font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    ChoiceRow(label: T("entry.arm"), options: ReadingTag.arms, tags: $tags)
                    ChoiceRow(label: T("entry.posture"), options: ReadingTag.postures, tags: $tags)
                    if showExtras {
                        extras
                    } else {
                        Button(T("entry.extras")) { showExtras = true }.buttonStyle(QuietButtonStyle())
                    }
                    if existing != nil {
                        Button(T("entry.delete"), role: .destructive) { confirmDelete = true }
                            .font(Praxis.text(17)).frame(minHeight: 44)
                    }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 8)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Praxis.paper)
            // Der Knopf bleibt über dem Zahlenfeld stehen, auf deckendem Grund.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Button { save() } label: { Text(T("entry.save")) }
                    .buttonStyle(ActionButtonStyle())
                    .disabled(!canSave)
                    .accessibilityIdentifier("entry.save")
                    .padding(.horizontal, Praxis.gutter)
                    .padding(.vertical, 10)
                    .background(Praxis.paper)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if hasInput { confirmDiscard = true } else { dismiss() } }
                }
            }
            .interactiveDismissDisabled(hasInput)
            .confirmationDialog(T("entry.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("entry.discard"), role: .destructive) { dismiss() }
                Button(T("entry.discard.keep"), role: .cancel) {}
            }
            .confirmationDialog(T("entry.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("entry.delete"), role: .destructive) { remove() }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .alert(T("entry.failed"), isPresented: $saveFailed) {
                Button(T("common.ok"), role: .cancel) {}
            } message: { Text(T("entry.failed.message")) }
            .onAppear(perform: load)
        }
    }

    // MARK: Zahlen

    /// Mitten in einer Zahl: noch nicht meckern.
    private var isTyping: Bool {
        switch focus {
        case .systolic: return !Self.isComplete(systolic, field: .systolic)
        case .diastolic: return !Self.isComplete(diastolic, field: .diastolic)
        case .pulse: return pulse.count < 3 && (Int(pulse) ?? 0) < Insights.pulseRange.lowerBound
        default: return false
        }
    }

    @ViewBuilder
    private var numberFields: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 10) { fields }
        } else {
            HStack(spacing: 10) { fields }
        }
    }

    @ViewBuilder
    private var fields: some View {
        numberField(T("value.top"), "mmHg", $systolic, .systolic, next: .diastolic)
        numberField(T("value.bottom"), "mmHg", $diastolic, .diastolic, next: .pulse)
        numberField(T("value.pulse"), T("unit.perMinute"), $pulse, .pulse, next: nil)
    }

    @ViewBuilder
    private var message: some View {
        if numbersCheck == .implausible, !isTyping {
            Label(T("entry.check"), systemImage: "exclamationmark.circle")
                .font(Praxis.text(16, .semibold)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Text(T("entry.autoadvance")).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func numberField(_ title: String, _ unit: String, _ text: Binding<String>, _ field: Field, next: Field?) -> some View {
        let isFocused = focus == field
        return VStack(spacing: 2) {
            Text(title).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
            TextField("–", text: text)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .font(Praxis.number(40, .regular, relativeTo: .largeTitle, max: 72))
                .foregroundStyle(Praxis.ink)
                .focused($focus, equals: field)
                .onChange(of: text.wrappedValue) { _, value in
                    let digits = Self.digits(value)
                    if digits != value { text.wrappedValue = digits }
                    // Nur beim Tippen weiterspringen, nicht wenn die Seite vorhandene Werte einsetzt.
                    if let next, focus == field, Self.isComplete(digits, field: field) { focus = next }
                }
                .accessibilityLabel(title)
                .accessibilityIdentifier("entry.\(field)")
            Text(unit).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(Praxis.card, in: RoundedRectangle(cornerRadius: Praxis.radius))
        .overlay {
            RoundedRectangle(cornerRadius: Praxis.radius)
                .strokeBorder(isFocused ? Praxis.ink : Praxis.line, lineWidth: isFocused ? 2 : Praxis.border)
        }
        .contentShape(Rectangle())
        .onTapGesture { focus = field }
    }

    /// Höchstens drei Ziffern, alles andere fällt weg (auch eingefügter Text).
    static func digits(_ text: String) -> String {
        String(text.filter { ("0"..."9").contains($0) }.prefix(3))
    }

    /// Eingabe vollständig? Drei Ziffern, oder zwei, wenn eine dritte über den möglichen Bereich hinausginge.
    static func isComplete(_ digits: String, field: Field) -> Bool {
        guard let value = Int(digits) else { return false }
        if digits.count >= 3 { return true }
        switch field {
        case .systolic: return digits.count == 2 && value >= 31
        case .diastolic: return digits.count == 2 && value >= 21
        default: return false
        }
    }

    // MARK: Weitere Angaben

    private var extras: some View {
        VStack(alignment: .leading, spacing: 14) {
            FlowLayout(spacing: 8) {
                ForEach(ReadingTag.circumstances) { circumstance($0) }
            }
            PraxisSheet {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("entry.weight")).foregroundStyle(Praxis.ink)
                        Spacer(minLength: 12)
                        TextField("–", text: $weight).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                            .focused($focus, equals: .weight).frame(minWidth: 60, maxWidth: 140)
                            .accessibilityLabel(T("entry.weight"))
                        Text(verbatim: "kg").foregroundStyle(Praxis.mute)
                    }
                    if !weightIsFine {
                        Text(T("entry.weight.check")).font(Praxis.text(15, .semibold)).foregroundStyle(Praxis.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Rectangle().fill(Praxis.line).frame(height: 1)
                    TextField(T("entry.note"), text: $note, axis: .vertical).focused($focus, equals: .note)
                }
                .font(Praxis.text(17))
            }
        }
    }

    private func circumstance(_ tag: ReadingTag) -> some View {
        let on = tags.contains(tag)
        return Button { tags = ReadingTag.toggle(tag, in: tags) } label: {
            HStack(spacing: 6) {
                Image(systemName: on ? "checkmark.circle.fill" : "circle").foregroundStyle(on ? Praxis.accent : Praxis.mute)
                Text(tag.title).foregroundStyle(Praxis.ink)
            }
            .font(Praxis.text(16))
            .padding(.trailing, 10)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    // MARK: Laden, Speichern, Löschen

    private var chosenDate: Binding<Date> {
        Binding(get: { date }, set: { date = $0; dateChosen = true })
    }

    static func pulseText(_ pulse: Int) -> String { pulse > 0 ? "\(pulse)" : "" }
    static func weightText(_ weight: Double?) -> String { weight.map(\.oneDecimal) ?? "" }

    private func load() {
        if let existing {
            systolic = "\(existing.systolic)"
            diastolic = "\(existing.diastolic)"
            pulse = Self.pulseText(existing.pulse)
            weight = Self.weightText(existing.weightKg)
            note = existing.note
            tags = existing.tags
            date = existing.wallDate
            showExtras = existing.weightKg != nil || !note.isEmpty || !tags.isDisjoint(with: ReadingTag.circumstances)
        } else {
            // Arm und Haltung der letzten Messung dieser Person vorschlagen: Beides bleibt meist gleich.
            let person = people.activeID
            var request = FetchDescriptor<Reading>(predicate: #Predicate { $0.person == person },
                                                   sortBy: [SortDescriptor(\.date, order: .reverse)])
            request.fetchLimit = 1
            let last = (try? context.fetch(request))?.first
            tags = (last?.tags ?? [.sitting]).filter { $0.group != nil }
            focus = .systolic
        }
    }

    private func save() {
        guard canSave, let s = Int(systolic), let d = Int(diastolic), case .success(let kilograms) = Insights.weight(weight) else { return }
        let p = Int(pulse) ?? 0
        let text = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let saved: Reading
        if let existing {
            existing.systolic = s
            existing.diastolic = d
            existing.pulse = p
            existing.weightKg = kilograms
            existing.note = text
            existing.tags = tags
            if dateChosen {
                existing.date = min(date, .now)
                existing.utcOffset = TimeZone.current.secondsFromGMT(for: existing.date)
            }
            saved = existing
        } else {
            saved = Reading(date: dateChosen ? min(date, .now) : .now, systolic: s, diastolic: d, pulse: p, weightKg: kilograms,
                            tags: tags, note: text, person: people.activeID)
            context.insert(saved)
        }
        // Nur Messungen der Hauptperson, die nicht selbst aus Apple Health stammen, gehen dorthin.
        let exports = HealthSync.writes && saved.person == Person.mainID && saved.healthID.isEmpty
        if exports, saved.exportID.isEmpty { saved.exportID = UUID().uuidString }
        do {
            try context.save()
        } catch {
            context.rollback()
            saveFailed = true
            return
        }
        isDone = true
        Haptics.success()
        if exports {
            let item = HealthSync.Export(id: saved.exportID, date: saved.date, systolic: s, diastolic: d, pulse: p)
            Task { await HealthSync.write(item) }
        }
        let all = ((try? context.fetch(FetchDescriptor<Reading>())) ?? []).filter { $0.person == people.activeID }.map(\.value)
        Achievements.evaluate(readings: all, badges: badges)
        core.notePositiveMoment()
        onSaved()
        dismiss()
    }

    private func remove() {
        guard let existing, !isDone else { return }
        let healthID = existing.healthID
        let exportID = existing.exportID
        context.delete(existing)
        do {
            try context.save()
        } catch {
            context.rollback()
            saveFailed = true
            return
        }
        isDone = true
        HealthSync.ignore(healthID)
        Task { await HealthSync.remove(exportID) }
        dismiss()
    }
}
