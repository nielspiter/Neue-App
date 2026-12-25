import SwiftUI
import PhotoCore

/// GP-0194: Unterseite „Weitere Einstellungen“ (Regel `Z2MoreSettings`). Öffnet die vorhandenen Seiten.
struct Z2MoreSettingsView: View {
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        let groups = Z2MoreSettings.groups(for: SettingsAudience.current(plan: planStore.plan))
        List {
            ForEach(groups, id: \.area) { group in
                Section(group.area.title) {
                    ForEach(group.pages) { page in
                        NavigationLink {
                            SettingsDestination(page: page, anchor: nil)
                        } label: {
                            PurposeRow(title: page.title, purpose: page.purpose, systemImage: page.symbol)
                        }
                    }
                }
            }
        }
        .navigationTitle(T("gp194.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
