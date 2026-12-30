import SwiftUI
import SwiftData
import PhotoCore

/// Übung wählen: Suche, Filter nach Muskel und Gerät, Mehrfachauswahl, eigene Übung anlegen (gratis bis 7).
struct LiftPickerSheet: View {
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
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("workout.add")).padding(.horizontal, 20)
                    SearchField(text: $search).padding(.horizontal, 20).padding(.top, 12)
                    ChoiceStrip(all: T("picker.all"), items: MuscleGroup.allCases, selection: $muscle) { $0.title }
                        .padding(.top, 14)
                    ChoiceStrip(all: T("picker.equipment.all"), items: Equipment.allCases, selection: $equipment) { $0.title }
                        .padding(.top, 8)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel(T("lift.custom.equipment"))
                    rows
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                }
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.immediately)
            // Eine Auswahl aus mehreren Übungen geht nicht durch Wischen nach unten verloren.
            .interactiveDismissDisabled(!selected.isEmpty)
            .screenBackground()
            .navigationTitle("")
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
                    .buttonStyle(MainButtonStyle())
                    .thumbPanel()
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

    @ViewBuilder
    private var rows: some View {
        ForEach(lifts) { lift in
            let place = selected.firstIndex(of: lift.id)
            Button { choose(lift) } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lift.name.softHyphens)
                            .font(Brand.font(.body, weight: .medium))
                            .foregroundStyle(Brand.ink)
                        Text(detail(lift))
                            .font(Brand.font(.subheadline))
                            .foregroundStyle(Brand.muted)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if let place {
                        Text("\(place + 1)")
                            .font(Brand.font(.body, weight: .medium))
                            .foregroundStyle(Brand.onInk)
                            .frame(minWidth: 30, minHeight: 30)
                            .background(Brand.ink, in: Capsule())
                    }
                }
                .padding(.vertical, 8)
                .frame(minHeight: 64)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(place != nil ? .isSelected : [])
            Hairline()
        }
        Button { creating = true } label: { RegisterRow(title: T("lift.custom.new"), strong: true).frame(minHeight: 56) }
            .buttonStyle(.plain)
    }

    private func detail(_ lift: Lift) -> String {
        var parts = [lift.muscle.title, lift.equipment.title]
        if lift.technique != nil { parts.append(T("picker.hastechnique")) }
        return parts.joined(separator: ", ")
    }

    private func choose(_ lift: Lift) {
        Haptics.tick()
        if single {
            onAdd([lift.id])
            dismiss()
        } else if let index = selected.firstIndex(of: lift.id) {
            selected.remove(at: index)
        } else {
            selected.append(lift.id)
        }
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
    @State private var confirmClose = false
    @State private var saveFailed = false

    private var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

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
                    Text(T("limit.lifts.msg", FreeLimits.customLifts)).foregroundStyle(Brand.muted)
                }
            }
            .navigationTitle(T("lift.custom.new"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if cleanName.isEmpty { dismiss() } else { confirmClose = true } }
                }
                if canCreate {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.save")) { save() }.disabled(cleanName.isEmpty)
                    }
                }
            }
            .interactiveDismissDisabled(!cleanName.isEmpty)
            .closeQuestion($confirmClose) { dismiss() }
            .saveFailedAlert($saveFailed)
        }
    }

    private func save() {
        let lift = CustomLift(name: cleanName, muscle: muscle, equipment: equipment, measure: measure)
        let id = lift.liftID
        context.insert(lift)
        guard context.saveOrRestore() else {
            saveFailed = true
            return
        }
        onCreated(id)
        dismiss()
    }
}
