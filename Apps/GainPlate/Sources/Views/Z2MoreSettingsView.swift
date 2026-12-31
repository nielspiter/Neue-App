import SwiftUI
import PhotoCore

/// GP-0194: Unterseite „Weitere Einstellungen“ (Regel `Z2MoreSettings`). Öffnet die vorhandenen Seiten.
struct Z2MoreSettingsView: View {
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        // GP-0355 (I32): Programmstil und Zielverlauf ab Werk der Testversion im Archiv (`Z2ProfileTen.hiddenMorePages`).
        let hidden: Set<SettingsPage> = Z2ProfileTen.hiddenMorePages(plan: planStore.plan)
        let groups = Z2MoreSettings.groups(for: SettingsAudience.current(plan: planStore.plan))
            .compactMap { group -> Z2MoreSettings.Group? in
                let pages: [SettingsPage] = group.pages.filter { !hidden.contains($0) }
                return pages.isEmpty ? nil : Z2MoreSettings.Group(area: group.area, pages: pages)
            }
        List {
            ForEach(groups, id: \.area) { group in
                Section(group.area.title) {
                    ForEach(group.pages) { page in
                        // Als Schritt im Pfad: Wochenplan und eigene Lebensmittel öffnen darüber weitere Seiten.
                        NavigationLink(value: PageStep.settings(SettingsRoute(page: page))) {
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
