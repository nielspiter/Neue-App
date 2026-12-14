import SwiftUI
import SwiftData
import PhotoCore

/// Kernablauf „Wert eintragen“ (Entwurf Eintragen-A1): drei Felder nebeneinander, springt nach jeder Zahl selbst weiter,
/// Stichworte, Zeit = jetzt (änderbar), optional Gewicht und Notiz. Ziel: 3 Zahlen + 1 Tipp bis gespeichert.
struct EntryView: View {
    let existing: Reading?
    var onSaved: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core

    enum Field: Hashable { case systolic, diastolic, pulse, weight, note }
    @FocusState private var focus: Field?
    @State private var systolic = ""
    @State private var diastolic = ""
    @State private var pulse = ""
    @State private var weight = ""
    @State private var note = ""
    @State private var tags: Set<ReadingTag> = []
    @State private var date = Date()
    @State private var showExtras = false
    @State private var confirmDelete = false

    private var check: EntryCheck { Insights.check(systolic: Int(systolic), diastolic: Int(diastolic), pulse: Int(pulse)) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    HStack(spacing: PremiumMetrics.tight) {
                        numberField(T("entry.sys"), "mmHg", $systolic, .systolic, next: .diastolic)
                        numberField(T("entry.dia"), "mmHg", $diastolic, .diastolic, next: .pulse)
                        numberField(T("entry.pulse"), T("unit.perMinute"), $pulse, .pulse, next: nil)
                    }
                    if check == .implausible {
                        Label(T("entry.check"), systemImage: "exclamationmark.circle")
                            .textRole(.note).foregroundStyle(Color(hex: 0x7A5200))
                    } else {
                        Text(T("entry.autoadvance")).textRole(.note).foregroundStyle(Color.readableSecondary)
                    }

                    FlowLayout(spacing: PremiumMetrics.tight) {
                        ForEach(ReadingTag.allCases) { tag in
                            let on = tags.contains(tag)
                            Button { tags = ReadingTag.toggle(tag, in: tags) } label: {
                                Text(tag.title).textRole(.body)
                                    .padding(.horizontal, 12).frame(minHeight: 40)
                                    .foregroundStyle(on ? .white : .primary)
                                    .background(on ? AppRecipe.theme.accent : Color.cardBackground,
                                                in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
                            DatePicker(T("entry.time"), selection: $date, in: ...Date.now.addingTimeInterval(300))
                                .textRole(.body)
                            Text(Daypart(date: date).title).textRole(.note).foregroundStyle(Color.readableSecondary)
                            if showExtras || !weight.isEmpty || !note.isEmpty {
                                Divider()
                                HStack {
                                    Text(T("entry.weight")).textRole(.body)
                                    Spacer()
                                    TextField("kg", text: $weight).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                                        .focused($focus, equals: .weight).frame(maxWidth: 120)
                                    Text("kg").foregroundStyle(Color.readableSecondary)
                                }
                                TextField(T("entry.note"), text: $note, axis: .vertical).focused($focus, equals: .note)
                            } else {
                                Button(T("entry.extras")) { showExtras = true }.textRole(.body)
                            }
                        }
                    }

                    Button {
                        save()
                    } label: {
                        Label(T("entry.save"), systemImage: "checkmark")
                    }
                    .buttonStyle(ApricotButtonStyle())
                    .disabled(check != .ok)
                    .opacity(check == .ok ? 1 : 0.5)
                    .accessibilityIdentifier("entry.save")

                    if existing != nil {
                        Button(T("entry.delete"), role: .destructive) { confirmDelete = true }
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(PremiumMetrics.outer)
            }
            .screenBackground()
            .navigationTitle(existing == nil ? T("entry.title.new") : T("entry.title.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("entry.save.short")) { save() }.disabled(check != .ok)
                }
            }
            .confirmationDialog(T("entry.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("entry.delete"), role: .destructive) {
                    if let existing { context.delete(existing); try? context.save() }
                    dismiss()
                }
            }
            .onAppear(perform: load)
        }
    }

    private func numberField(_ title: String, _ unit: String, _ text: Binding<String>, _ field: Field, next: Field?) -> some View {
        VStack(spacing: 2) {
            Text(title).textRole(.note).foregroundStyle(Color.readableSecondary)
            TextField("–", text: text)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .font(.system(size: 40, weight: .semibold, design: .rounded)).monospacedDigit()
                .focused($focus, equals: field)
                .onChange(of: text.wrappedValue) { _, value in
                    let digits = String(value.filter(\.isNumber).prefix(3))
                    if digits != value { text.wrappedValue = digits }
                    // Selbst weiterspringen: drei Ziffern, oder zwei, wenn eine dritte nicht mehr möglich ist.
                    if let next, Self.isComplete(digits, field: field) { focus = next }
                }
                .accessibilityLabel(title)
            Text(unit).textRole(.note).foregroundStyle(Color.readableSecondary)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(focus == field ? AppRecipe.theme.accent : .clear, lineWidth: 2)
        }
        .onTapGesture { focus = field }
    }

    /// Eingabe vollständig? Oberer Wert: drei Ziffern oder zweistellig ab 40 (unter 50 nicht möglich, also kommt keine dritte).
    static func isComplete(_ digits: String, field: Field) -> Bool {
        guard let value = Int(digits) else { return false }
        if digits.count >= 3 { return true }
        switch field {
        case .systolic: return digits.count == 2 && value >= 31  // 31… → 310+ unmöglich
        case .diastolic: return digits.count == 2 && value >= 21
        default: return false
        }
    }

    private func load() {
        if let existing {
            systolic = "\(existing.systolic)"
            diastolic = "\(existing.diastolic)"
            pulse = "\(existing.pulse)"
            weight = existing.weightKg.map { $0.oneDecimal } ?? ""
            note = existing.note
            tags = existing.tags
            date = existing.date
        } else {
            // Stichworte der letzten Messung vorschlagen (Arm und Lage bleiben meist gleich), Medikament nicht.
            let last = (try? context.fetch(FetchDescriptor<Reading>(sortBy: [SortDescriptor(\.date, order: .reverse)])))?.first
            tags = (last?.tags ?? [.sitting]).filter { $0.group != nil }
            focus = .systolic
        }
    }

    private func save() {
        guard check == .ok, let s = Int(systolic), let d = Int(diastolic), let p = Int(pulse) else { return }
        let w = Double(weight.replacingOccurrences(of: ",", with: ".")).flatMap { Insights.weightRange.contains($0) ? $0 : nil }
        if let existing {
            existing.systolic = s
            existing.diastolic = d
            existing.pulse = p
            existing.weightKg = w
            existing.note = note
            existing.tags = tags
            existing.date = date
        } else {
            context.insert(Reading(date: date, systolic: s, diastolic: d, pulse: p, weightKg: w, tags: tags, note: note))
        }
        try? context.save()
        let all = ((try? context.fetch(FetchDescriptor<Reading>())) ?? []).map(\.value)
        Achievements.evaluate(readings: all, badges: badges)
        core.notePositiveMoment()
        onSaved()
        dismiss()
    }
}
