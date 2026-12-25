import SwiftUI
import SwiftData
import PhotoCore

/// Monatsblick „Wie geht es …?“: drei Fragen zum Antippen, optional das Gewicht. Bleibt auf dem iPhone.
struct MonthlyCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Bindable var pet: Pet

    @State private var appetite = "normal"
    @State private var drinking = "normal"
    @State private var energy = "normal"
    @State private var weight: Double?
    @State private var saved: [String]?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let saved {
                        resultCard(saved)
                    } else {
                        Text(T("checkin.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        question(T("checkin.appetite"), values: ["less", "normal", "more"], prefix: "checkin.amount.", selection: $appetite)
                        question(T("checkin.drinking"), values: ["less", "normal", "more"], prefix: "checkin.amount.", selection: $drinking)
                        question(T("checkin.energy"), values: ["calmer", "normal", "restless"], prefix: "checkin.energy.", selection: $energy)
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("checkin.weight")).font(theme.font(.headline))
                            TextField(pet.weightKg > 0 ? String(format: "%.1f kg", pet.weightKg) : T("checkin.weight.placeholder"),
                                      value: $weight, format: .number)
                                .keyboardType(.decimalPad)
                                .padding(12)
                                .background(theme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        Button(T("checkin.save"), action: save).buttonStyle(.primary)
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("checkin.title", pet.name.isEmpty ? T("pet.yours") : pet.name))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
        .presentationDetents([.large])
    }

    private func question(_ title: String, values: [String], prefix: String, selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(theme.font(.headline))
            HStack(spacing: 8) {
                ForEach(values, id: \.self) { value in
                    let selected = selection.wrappedValue == value
                    Button {
                        Haptics.tick()
                        selection.wrappedValue = value
                    } label: {
                        Text(T(prefix + value))
                            .font(theme.font(.subheadline, weight: selected ? .semibold : .regular))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(selected ? theme.onAccent : .primary)
                            .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.08)),
                                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    private func resultCard(_ findings: [String]) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                if findings.isEmpty {
                    Label(T("checkin.allGood"), systemImage: "checkmark.seal.fill")
                        .font(theme.heading(.title3)).foregroundStyle(.green)
                } else {
                    Label(T("checkin.noticed"), systemImage: "exclamationmark.circle.fill")
                        .font(theme.heading(.title3)).foregroundStyle(Urgency.soon.color)
                    ForEach(findings, id: \.self) { key in
                        Label(T(key), systemImage: "circle.fill")
                            .font(theme.font(.subheadline))
                            .labelStyle(BulletLabelStyle(color: Urgency.soon.color))
                    }
                    Text(T("checkin.noticed.next")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(T("common.close")) { dismiss() }.buttonStyle(.primary)
            }
        }
    }

    private func save() {
        let entry = CheckIn(date: .now, appetite: appetite, drinking: drinking, energy: energy, weightKg: weight ?? 0)
        var all = pet.checkIns
        all.append(entry)
        pet.checkIns = all
        if let weight, weight > 0 { pet.weightKg = weight }
        try? context.save()
        Haptics.success()
        withAnimation { saved = MonthlyCheck.findings(all) }
    }
}
