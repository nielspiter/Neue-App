import SwiftUI
import SwiftData
import PhotoCore

/// Impfungen, Wurmkuren und Termine eines Tiers: Datum, nächste Fälligkeit laut Praxis, Erinnerung. Eigene Abstände schlägt die App nicht vor.
struct CareDates: View {
    let pet: Pet
    @State private var editing: CareDate?

    var body: some View {
        TextSection(title: T("care.title")) {
            let entries = pet.careDates
            if entries.isEmpty {
                Text(T("care.empty")).font(AppFont.body).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(spacing: 0) {
                    ForEach(entries) { entry in
                        Button { editing = entry } label: { LinkRow(title: entry.title, detail: entry.detail) }
                            .buttonStyle(.plain)
                            .disabled(pet.hasPassed)
                    }
                    Hairline()
                }
            }
            if !pet.hasPassed {
                Button(T("care.add")) { editing = CareDate(kind: .vaccination) }
                    .buttonStyle(QuietButtonStyle())
                    .accessibilityIdentifier("care.add")
            }
        }
        .sheet(item: $editing) { CareDateEditor(pet: pet, entry: $0) }
    }
}

struct CareDateEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let pet: Pet
    @State private var entry: CareDate
    @State private var hasLast: Bool
    @State private var hasNext: Bool
    @State private var last: Date
    @State private var next: Date
    @State private var refused = false
    @State private var notSaved = false
    /// Womit das Blatt begonnen hat; erst danach zählt etwas als geändert.
    private let original: CareDate

    init(pet: Pet, entry: CareDate) {
        self.pet = pet
        original = entry
        _entry = State(initialValue: entry)
        _hasLast = State(initialValue: entry.last != nil)
        _hasNext = State(initialValue: entry.next != nil)
        _last = State(initialValue: entry.last ?? .now)
        _next = State(initialValue: entry.next ?? .now)
    }

    private var exists: Bool { pet.careDates.contains { $0.id == entry.id } }
    private var isVisit: Bool { entry.kind == .visit }
    private var result: CareDate {
        var out = entry
        out.name = entry.name.trimmingCharacters(in: .whitespacesAndNewlines)
        out.last = hasLast && !isVisit ? last : nil
        out.next = hasNext || isVisit ? next : nil
        if out.next == nil { out.reminds = false }
        return out
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("care.kind"), selection: $entry.kind) {
                        ForEach(CareDate.Kind.allCases, id: \.self) { Text(T("care.kind.\($0.rawValue)")).tag($0) }
                    }
                    TextField(T("care.name"), text: $entry.name)
                }
                Section {
                    if !isVisit {
                        Toggle(T("care.hasLast"), isOn: $hasLast)
                        if hasLast { DatePicker(T("care.date"), selection: $last, in: ...Date.now, displayedComponents: .date) }
                        Toggle(T("care.hasNext"), isOn: $hasNext)
                    }
                    if hasNext || isVisit {
                        DatePicker(T("care.date"), selection: $next, displayedComponents: .date)
                        Toggle(T("care.remind"), isOn: Binding(get: { entry.reminds }, set: { on in
                            entry.reminds = on
                            guard on else { return }
                            // Um Erlaubnis gefragt wird erst hier.
                            Task { @MainActor in
                                if await !Reminders.requestPermission() {
                                    entry.reminds = false
                                    refused = true
                                }
                            }
                        }))
                    }
                } footer: {
                    Text(T(refused ? "rem.denied" : "care.footer"))
                }
                if exists {
                    Section {
                        Button(T("care.delete"), role: .destructive, action: delete)
                    }
                }
            }
            .navigationTitle(T("care.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { store(result) }.disabled(!result.isUsable)
                }
            }
            .keepsDraft(result != original)
            .saveAlert($notSaved)
        }
    }

    /// Ohne Nachfrage: Im Blatt dahinter steht danach „Rückgängig machen“. Zurück kommt der gesicherte Stand, nicht das gerade Getippte.
    private func delete() {
        if CheckActions.delete(original, of: pet, context: context) { dismiss() } else { notSaved = true }
    }

    private func store(_ new: CareDate) {
        pet.careDates = pet.careDates.filter { $0.id != entry.id } + [new]
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        CareReminders.refresh(context)
        dismiss()
    }
}

/// Gewicht im Verlauf, neueste Wägung zuerst.
struct WeightList: View {
    let entries: [CheckIn]

    var body: some View {
        if !entries.isEmpty {
            TextSection(title: T("care.weight")) {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(entries.suffix(12).reversed().enumerated()), id: \.offset) { _, entry in
                        HStack(alignment: .firstTextBaseline) {
                            Text(Dates.medium(entry.date)).font(AppFont.body).foregroundStyle(Palette.muted)
                            Spacer(minLength: 8)
                            Text(verbatim: Weight.text(entry.weightKg) + " kg").font(AppFont.strong).foregroundStyle(Palette.ink)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }
}
