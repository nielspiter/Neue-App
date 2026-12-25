import SwiftUI
import SwiftData
import PhotoCore

/// Alle Wiegungen (G-21): neueste zuerst, antippen zum Berichtigen (Wert und Datum), wischen zum Löschen,
/// „+“ trägt eine Wiegung für einen früheren Tag nach. Trend und Wochen-Abgleich rechnen sofort mit den neuen Werten.
struct WeightLogView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var editing: WeightEntry?
    @State private var adding = false
    /// D111: gelöschte Wiegungen bleiben auf der neuen Oberfläche 5 Sekunden zurückholbar.
    @State private var pendingRemoval: [WeightEntry] = []
    /// D199: bei Stufe 2 blendet die eine Rückgängig-Leiste (`UndoBar`) gelöschte Wiegungen bis zum Ablauf aus.
    private var shown: [WeightEntry] {
        weights.filter { w in !pendingRemoval.contains { $0 === w } && !UndoBar.shared.hides(w) }
    }

    var body: some View {
        List {
            if !pendingRemoval.isEmpty {
                HStack {
                    Text(T("ns.weight.removed"))
                    Spacer(minLength: 8)
                    Button(T("ns.saved.undo")) { withAnimation { pendingRemoval = [] } }
                        .font(.subheadline.weight(.semibold))
                        .buttonStyle(.borderless)
                }
            }
            if shown.isEmpty {
                let stage2: Bool = SurfaceStyle.isStage2()
                if stage2 {
                    // GP-0143 (D297): Stufe 2 als Karte mit Schatten und Kapsel-Knopf; Satz und Knopf wie in D248.
                    let showsButton: Bool = Z2EmptyStates.historyShowsButton(gate: GateState.current(plan: planStore.plan))
                    Z2EmptyStateCard(symbol: "scalemass", sentence: T(Z2EmptyStates.historyKey(stage2: true)),
                                     buttonTitle: showsButton ? T("weight.add") : nil, buttonSymbol: "scalemass",
                                     action: showsButton ? { adding = true } : nil)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16)).listRowSeparator(.hidden).listRowBackground(Color.clear)
                } else {
                    Text(T(Z2EmptyStates.historyKey(stage2: false)))
                        .foregroundStyle(Color.surfaceSecondary)
                }
            } else {
                Section {
                    ForEach(Array(shown.enumerated()), id: \.element.persistentModelID) { index, entry in
                        Button {
                            editing = entry
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                                        .foregroundStyle(.primary)
                                    // D88: Wochentag klein darunter (neue Oberfläche).
                                    if NewSurface.isOn {
                                        Text(entry.date.formatted(.dateTime.weekday(.wide)))
                                            .font(.caption)
                                            .foregroundStyle(Color.surfaceSecondary)
                                    }
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    // D88: Einheit aus den Einstellungen statt fest „kg“.
                                    Text(Units.massText(entry.kg))
                                        .monospacedDigit()
                                        .foregroundStyle(Color.surfaceSecondary)
                                    if NewSurface.isOn, let delta = WeightLogLogic.delta(at: index, in: shown.map(\.kg)) {
                                        Text(Units.massText(delta, signed: true))
                                            .font(.caption)
                                            .monospacedDigit()
                                            .foregroundStyle(Color.surfaceSecondary)
                                    }
                                }
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("weight.edit"))
                    }
                    .onDelete { offsets in
                        let removed: [WeightEntry] = offsets.map { shown[$0] }
                        if NewSurface.isOn {
                            removeLater(removed)
                        } else {
                            EntryService(context: context).removeAllAndSave(removed)
                        }
                    }
                } footer: {
                    Text(T("weight.list.footer"))
                }
            }
        }
        .surfaceFormBackground()
        .navigationTitle(T("weight.list.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(T("common.close")) { dismiss() }
            }
            ToolbarItem(placement: .primaryAction) {
                Button { adding = true } label: { Image(systemName: "plus") }
                    .accessibilityLabel(T("insight.weight.past"))
            }
        }
        .sheet(item: $editing) { entry in
            WeightEntrySheet(initial: entry.kg, entry: entry)
        }
        .sheet(isPresented: $adding) {
            WeightEntrySheet(initial: weights.first?.kg ?? 70)
        }
        .onDisappear { commitRemoval() }
        // D199: Stufe 2 zeigt die eine Rückgängig-Leiste auch in diesem Blatt.
        .undoBarInSheet()
    }

    private func removeLater(_ removed: [WeightEntry]) {
        commitRemoval()
        // D199: Stufe 2 nutzt die eine Leiste unten (8 Sekunden) statt der Zeile in der Liste.
        if UndoBar.isActive() {
            withAnimation { UndoBar.deleteLater(removed, text: T("ns.weight.removed"), in: context) }
            return
        }
        withAnimation { pendingRemoval = removed }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            if let first = removed.first, pendingRemoval.contains(where: { $0 === first }) { commitRemoval() }
        }
    }

    private func commitRemoval() {
        guard !pendingRemoval.isEmpty else { return }
        let removed: [WeightEntry] = pendingRemoval
        pendingRemoval = []
        EntryService(context: context).removeAllAndSave(removed)
    }
}

/// D88: Veränderung einer Wiegung gegenüber der Wiegung davor (Liste neueste zuerst); `nil` für die älteste.
enum WeightLogLogic {
    static func delta(at index: Int, in kgNewestFirst: [Double]) -> Double? {
        guard kgNewestFirst.indices.contains(index), kgNewestFirst.indices.contains(index + 1) else { return nil }
        return ((kgNewestFirst[index] - kgNewestFirst[index + 1]) * 10).rounded() / 10
    }
}
