import SwiftUI

/// GP-0355 Stufe 3 (Video 10.12., I37): was aus „Einstellungen“ ins Archiv ging, auf einer Seite: Widgets,
/// „Übersicht anpassen“, Live-Aktivität, Erscheinungsbild und Übertrag übriger Kalorien. Dieselben Abschnitte wie bisher
/// unter „Darstellung und Einheiten“ (`NewProfileSubpage`); jeder prüft seine Schutzregeln selbst. Erreichbar über
/// Archiv → „Darstellung, Widgets und mehr“ oder solange eine dieser Einstellungen an ist (`Z2ProfileTen`).
struct Z2SettingsExtrasPage: View {
    var body: some View {
        List {
            ForEach([SettingsPage.widgets, .todayLayout]) { page in
                NavigationLink {
                    SettingsDestination(page: page, anchor: nil)
                } label: {
                    PurposeRow(title: page.title, purpose: page.purpose, systemImage: page.symbol)
                }
            }
            Z2LiveActivitySection()
            if Z2Appearance.isActive() {
                Z2AppearancePicker()
            }
            Z2RolloverSection()
        }
        .navigationTitle(T("gp355c.profile.extras"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// GP-0379 (Wahl des Inhabers 13.12., Punkt 6): „Darstellung und Einheiten“ unter „Oft gebraucht“: Erscheinungsbild, darunter die
/// Einheiten.
struct Z2DisplayUnitsPage: View {
    var body: some View {
        List {
            if Z2Appearance.isActive() {
                Z2AppearancePicker()
            }
            UnitsSettingsSection()
        }
        .listSectionSpacing(.compact)
        .tint(SurfaceStyle.current.accentTint.color)
        .navigationTitle(T("gp296.row.settings"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
