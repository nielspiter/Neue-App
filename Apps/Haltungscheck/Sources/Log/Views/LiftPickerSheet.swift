import SwiftUI
import SwiftData
import PhotoCore

/// Übung wählen: Suche, Filter nach Muskel und Gerät, Mehrfachauswahl, eigene Übung anlegen (gratis bis 7).
struct LiftPickerSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @Query(sort: \CustomLift.created) private var custom: [CustomLift]
    /// Nur eine Übung wählen (Übung tauschen): Tippen übernimmt sofort.
    var single = false
    /// Filter beim Öffnen (nur Bildschirmfotos, `-shotFilter`); sonst ohne Filter.
    var initialMuscle: MuscleGroup? = nil
    var initialEquipment: Equipment? = nil
    let onAdd: ([String]) -> Void

    @State private var search = ""
    @State private var muscle: MuscleGroup?
    @State private var equipment: Equipment?
    @State private var selected: [String] = []
    @State private var creating = false
    @State private var appliedInitialFilter = false

    private var lifts: [Lift] {
        // Suche, Muskel und Gerät wirken zusammen (LiftLibrary.filtered, getestet).
        LiftLibrary.filtered(own: custom.filter { !$0.hidden }.map(\.lift), query: search, muscle: muscle, equipment: equipment)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip(T("picker.all"), active: muscle == nil) { muscle = nil }
                            ForEach(MuscleGroup.allCases, id: \.self) { m in
                                filterChip(m.title, active: muscle == m) { muscle = m }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip(T("picker.equipment.all"), active: equipment == nil) { equipment = nil }
                            ForEach(Equipment.allCases, id: \.self) { e in
                                filterChip(e.title, active: equipment == e) { equipment = e }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(T("lift.custom.equipment"))
                }
                Section {
                    Button {
                        creating = true
                    } label: {
                        Label(T("lift.custom.new"), systemImage: "plus.circle")
                    }
                }
                Section {
                    ForEach(lifts) { lift in
                        Button {
                            Haptics.tick()
                            if single {
                                onAdd([lift.id])
                                dismiss()
                            } else if let index = selected.firstIndex(of: lift.id) {
                                selected.remove(at: index)
                            } else {
                                selected.append(lift.id)
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: lift.symbol)
                                    .foregroundStyle(Brand.accentText)
                                    .frame(width: 32, height: 32)
                                    .background(theme.accent.opacity(0.12), in: Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lift.name).foregroundStyle(.primary)
                                    Text(lift.muscle.title + " · " + lift.equipment.title + (lift.technique != nil ? " · " + T("picker.hastechnique") : ""))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let index = selected.firstIndex(of: lift.id) {
                                    Text("\(index + 1)")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(theme.onAccent)
                                        .frame(width: 24, height: 24)
                                        .background(theme.accent, in: Circle())
                                }
                            }
                        }
                        .accessibilityAddTraits(selected.contains(lift.id) ? .isSelected : [])
                    }
                }
            }
            .searchable(text: $search, prompt: T("picker.search"))
            .navigationTitle(T("workout.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !selected.isEmpty {
                    Button(T("picker.add", selected.count)) {
                        onAdd(selected)
                        dismiss()
                    }
                    .buttonStyle(.primary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(.bar)
                }
            }
            .sheet(isPresented: $creating) {
                CustomLiftEditor(canCreate: core.purchases.hasAccess || custom.filter { !$0.hidden }.count < FreeLimits.customLifts) { id in
                    selected.append(id)
                }
            }
        }
        .onAppear {
            guard !appliedInitialFilter else { return }
            appliedInitialFilter = true
            if let initialMuscle { muscle = initialMuscle }
            if let initialEquipment { equipment = initialEquipment }
        }
    }

    private func filterChip(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Text(title)
                .font(Brand.font(.subheadline, weight: active ? .semibold : .regular))
                .foregroundStyle(active ? theme.onAccent : Color.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(active ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.12)), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? .isSelected : [])
    }
}

/// Eigene Übung anlegen.
struct CustomLiftEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let canCreate: Bool
    let onCreated: (String) -> Void

    @State private var name = ""
    @State private var muscle: MuscleGroup = .chest
    @State private var equipment: Equipment = .barbell
    @State private var measure: Measure = .weightReps

    var body: some View {
        NavigationStack {
            Form {
                if canCreate {
                    TextField(T("lift.custom.name"), text: $name)
                    Picker(T("lift.custom.muscle"), selection: $muscle) {
                        ForEach(MuscleGroup.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    Picker(T("lift.custom.equipment"), selection: $equipment) {
                        ForEach(Equipment.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    Picker(T("lift.custom.measure"), selection: $measure) {
                        Text(T("lift.measure.weight")).tag(Measure.weightReps)
                        Text(T("lift.measure.reps")).tag(Measure.reps)
                        Text(T("lift.measure.time")).tag(Measure.time)
                    }
                } else {
                    Text(T("limit.lifts.msg", FreeLimits.customLifts)).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(T("lift.custom.new"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                if canCreate {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.save")) {
                            let lift = CustomLift(name: name.trimmingCharacters(in: .whitespaces), muscle: muscle, equipment: equipment, measure: measure)
                            context.insert(lift)
                            try? context.save()
                            onCreated(lift.liftID)
                            dismiss()
                        }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
    }
}
