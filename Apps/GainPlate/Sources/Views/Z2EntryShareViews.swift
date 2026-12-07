import SwiftUI
import PhotoCore

/// GP-0158 (D310): Zeile „Eintrag teilen“ im Eintrag-Detail (nur Stufe 2). Öffnet das iOS-Teilen-Blatt; gesendet wird erst,
/// wenn die Person dort selbst etwas wählt. Die Logik steht in `Z2EntryShare`.
struct Z2EntryShareSection: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    let meal: Meal

    var body: some View {
        if Z2EntryShare.isOffered(for: meal) {
            let gate = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
            Section {
                ShareLink(item: Z2EntryShare.text(for: meal, gate: gate)) {
                    Label(T("z2.share.action"), systemImage: "square.and.arrow.up")
                        .frame(minHeight: 44, alignment: .leading)
                }
                .accessibilityHint(T("z2.share.hint"))
            }
        }
    }
}
