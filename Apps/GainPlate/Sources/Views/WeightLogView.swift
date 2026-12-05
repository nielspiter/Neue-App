import SwiftUI
import SwiftData
import PhotoCore

/// Alle Wiegungen (G-21): neueste zuerst, antippen zum Berichtigen (Wert und Datum), wischen zum Löschen,
/// „+“ trägt eine Wiegung für einen früheren Tag nach. Trend und Wochen-Abgleich rechnen sofort mit den neuen Werten.
struct WeightLogView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]

    @State private var editing: WeightEntry?
    @State private var adding = false

    var body: some View {
        List {
            if weights.isEmpty {
                Text(T("weight.list.empty"))
                    .foregroundStyle(.secondary)
            } else {
                Section {
                    ForEach(Array(weights.enumerated()), id: \.element.persistentModelID) { index, entry in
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
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    // D88: Einheit aus den Einstellungen statt fest „kg“.
                                    Text(Units.massText(entry.kg))
                                        .monospacedDigit()
                                        .foregroundStyle(.secondary)
                                    if NewSurface.isOn, let delta = WeightLogLogic.delta(at: index, in: weights.map(\.kg)) {
                                        Text(Units.massText(delta, signed: true))
                                            .font(.caption)
                                            .monospacedDigit()
                                            .foregroundStyle(.secondary)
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
                        EntryService(context: context).removeAllAndSave(offsets.map { weights[$0] })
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
    }
}

/// D88: Veränderung einer Wiegung gegenüber der Wiegung davor (Liste neueste zuerst); `nil` für die älteste.
enum WeightLogLogic {
    static func delta(at index: Int, in kgNewestFirst: [Double]) -> Double? {
        guard kgNewestFirst.indices.contains(index), kgNewestFirst.indices.contains(index + 1) else { return nil }
        return ((kgNewestFirst[index] - kgNewestFirst[index + 1]) * 10).rounded() / 10
    }
}
