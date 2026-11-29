import SwiftUI
import SwiftData
import PhotoCore

/// Körpermaße im Fortschritt: letzte Werte und Veränderung seit der ersten Messung, ohne rote Zahlen.
struct MeasuresCard: View {
    @Environment(\.theme) private var theme
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]
    @State private var showSheet = false

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(T("measure.title"), systemImage: "ruler")
                        .font(theme.font(.headline, weight: .semibold))
                    Spacer()
                    if let last = measures.last {
                        Text(last.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                if let first = measures.first, let last = measures.last {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(MeasureChange.Part.allCases, id: \.self) { part in
                            tile(part, first: first, last: last)
                        }
                    }
                } else {
                    Text(T("measure.empty")).font(.subheadline).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button {
                    showSheet = true
                } label: {
                    Label(T("measure.add"), systemImage: "plus")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(theme.accent)
            }
        }
        .sheet(isPresented: $showSheet) {
            MeasureEntrySheet(previous: measures.last)
        }
    }

    @ViewBuilder
    private func tile(_ part: MeasureChange.Part, first: BodyMeasure, last: BodyMeasure) -> some View {
        let value = MeasureChange.value(last, part)
        let diff = MeasureChange.diff(first: MeasureChange.value(first, part), last: value)
        VStack(alignment: .leading, spacing: 2) {
            Text(partTitle(part)).font(.caption).foregroundStyle(.secondary)
            Text(value > 0 ? "\(value.oneDecimal) cm" : "–")
                .font(theme.font(.title3, weight: .bold)).monospacedDigit()
            if let diff, measures.count > 1 {
                Text(T("measure.since", diff >= 0 ? "+\(diff.oneDecimal)" : diff.oneDecimal))
                    .font(.caption.monospacedDigit()).foregroundStyle(theme.accent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(theme.accent.opacity(0.06), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func partTitle(_ part: MeasureChange.Part) -> String {
        switch part {
        case .arm: return T("measure.arm")
        case .chest: return T("measure.chest")
        case .waist: return T("measure.waist")
        case .thigh: return T("measure.thigh")
        }
    }
}

/// Maße eintragen, vorbelegt mit der letzten Messung. Leere Felder zählen als „nicht gemessen“.
struct MeasureEntrySheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var arm: Double?
    @State private var chest: Double?
    @State private var waist: Double?
    @State private var thigh: Double?
    @State private var date = Date()

    init(previous: BodyMeasure?) {
        func v(_ x: Double?) -> Double? { (x ?? 0) > 0 ? x : nil }
        _arm = State(initialValue: v(previous?.arm))
        _chest = State(initialValue: v(previous?.chest))
        _waist = State(initialValue: v(previous?.waist))
        _thigh = State(initialValue: v(previous?.thigh))
    }

    private var hasAny: Bool { [arm, chest, waist, thigh].contains { ($0 ?? 0) > 0 } }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    row(T("measure.arm"), $arm)
                    row(T("measure.chest"), $chest)
                    row(T("measure.waist"), $waist)
                    row(T("measure.thigh"), $thigh)
                    DatePicker(T("weight.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                } footer: {
                    Text(T("measure.hint"))
                }
            }
            .navigationTitle(T("measure.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        context.insert(BodyMeasure(date: date, arm: clean(arm), chest: clean(chest), waist: clean(waist), thigh: clean(thigh)))
                        try? context.save()
                        Haptics.success()
                        dismiss()
                    }
                    .disabled(!hasAny)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func row(_ title: String, _ value: Binding<Double?>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: value, format: .number.precision(.fractionLength(0...1)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            Text("cm").foregroundStyle(.secondary)
        }
    }

    /// Nur sinnvolle Werte (10 bis 250 cm), sonst „nicht gemessen“.
    private func clean(_ v: Double?) -> Double {
        guard let v, (10...250).contains(v) else { return 0 }
        return (v * 10).rounded() / 10
    }
}
