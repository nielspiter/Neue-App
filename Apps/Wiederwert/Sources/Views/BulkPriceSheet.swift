import SwiftUI
import SwiftData
import PhotoCore

/// WW-0091 (nur mit `NewSurface.isOn`): Stapel › „Mehr“ › „Preise anpassen“. Teile wählen, Änderung wählen, übernehmen.
/// Ladenhüter sind mit ihrem Vorschlag vorausgewählt. Regeln in `BulkPrice`. Ohne eigene Animation.
struct BulkPriceSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let items: [ClosetItem]
    let now: Date

    @State private var selected: Set<UUID> = []
    @State private var percent: Int? = nil
    @State private var useSuggestions = true
    @State private var doneNote: String?
    /// WW-0106: Bestätigung vor dem Ändern und gemerkter Stand für „Rückgängig“.
    @State private var confirming = false
    @State private var before: [UUID: BulkPrice.Before]?

    private var candidates: [ClosetItem] { BulkPrice.candidates(items) }
    private var suggestions: [UUID: Double] { BulkPrice.suggestions(items, now: now) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("bulkPrice.change"), selection: $percent) {
                        Text(T("bulkPrice.none")).tag(Int?.none)
                        ForEach(BulkPrice.steps, id: \.self) { step in
                            Text(step > 0 ? "+\(step) %" : "\(step) %").tag(Int?.some(step))
                        }
                    }
                    if !suggestions.isEmpty {
                        Toggle(isOn: $useSuggestions) {
                            ProfileToggleLabel(title: T("bulkPrice.suggest"), note: T("bulkPrice.suggest.note", suggestions.count))
                        }
                    }
                } footer: {
                    Text(T("bulkPrice.lead"))
                }
                Section {
                    ForEach(candidates) { item in
                        row(item)
                    }
                }
                if let doneNote {
                    Section {
                        Text(doneNote).textRole(.note)
                        if before != nil {
                            Button(T("bulkPrice.undo")) { undo() }
                        }
                    }
                }
            }
            .navigationTitle(T("bulkPrice.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Group { Button { dismiss() } label: { BarCloseLabel(T("common.close")) } }.barInk() }
                ToolbarItem(placement: .confirmationAction) {
                    Group {
                        Button(T("bulkPrice.apply")) { confirming = true }
                            .disabled(selected.isEmpty || (percent == nil && !(useSuggestions && !suggestions.isEmpty)))
                    }
                    .barInk()
                }
            }
            .confirmationDialog(T("bulkPrice.confirm", pendingCount), isPresented: $confirming, titleVisibility: .visible) {
                Button(T("bulkPrice.confirm.yes", pendingCount)) { apply() }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .onAppear {
                // Vorschlag von selbst: Ladenhüter vorausgewählt.
                if selected.isEmpty { selected = Set(suggestions.keys) }
            }
        }
    }

    private func row(_ item: ClosetItem) -> some View {
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        let suggestion = useSuggestions ? suggestions[item.id] : nil
        let new = BulkPrice.newPrice(of: item, percent: percent, suggestion: suggestion)
        return Toggle(isOn: Binding(get: { selected.contains(item.id) },
                                    set: { on in if on { selected.insert(item.id) } else { selected.remove(item.id) } })) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Selling.safeTitle(of: item)).textRole(.body)
                Text(new != item.askingPrice && selected.contains(item.id)
                     ? T("bulkPrice.from.to", Money.format(item.askingPrice, currency: currency), Money.format(new, currency: currency))
                     : Money.format(item.askingPrice, currency: currency))
                    .textRole(.note).foregroundStyle(Color.quietText)
                if suggestion != nil { Text(T("bulkPrice.stale")).textRole(.note).foregroundStyle(Color.openText) }
            }
        }
    }

    private var pendingCount: Int {
        BulkPrice.pending(in: items, selected: selected, percent: percent, suggestions: suggestions, useSuggestions: useSuggestions)
    }

    private func undo() {
        guard let before else { return }
        BulkPrice.undo(before, in: items)
        try? context.save()
        Haptics.tick()
        self.before = nil
        doneNote = T("bulkPrice.undone")
        Announce.say(T("bulkPrice.undone"))  // WW-0153
    }

    private func apply() {
        before = BulkPrice.snapshot(items, selected: selected)
        let online = BulkPrice.apply(to: items, selected: selected, percent: percent, suggestions: suggestions,
                                     useSuggestions: useSuggestions)
        try? context.save()
        Haptics.tap()
        doneNote = online > 0 ? T("bulkPrice.done.online", online) : T("bulkPrice.done")
        // WW-0104: „Preise übernommen“ auch für VoiceOver.
        Announce.say(doneNote ?? "")
    }
}
