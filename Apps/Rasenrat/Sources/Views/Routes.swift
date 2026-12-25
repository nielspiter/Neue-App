import SwiftUI
import SwiftData
import PhotoCore

/// Alle Unterseiten der App.
enum Route: Hashable {
    /// Ein Pflegeschritt in einem Monat.
    case step(String, month: Int, year: Int)
    case month(Int, year: Int)
    /// Alle zwölf Monate.
    case year
    case spot(String)
    case check(UUID)
    /// Alles zu einem Befund: weitere Ursachen, Merkmale, Vergleich.
    case details(UUID)
    case weed(String)
    case findings
    case diary
}

private struct RasenRoutes: ViewModifier {
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    let onScan: (CheckMode, String) -> Void

    func body(content: Content) -> some View {
        content.navigationDestination(for: Route.self) { route in
            page(route)
        }
    }

    @ViewBuilder private func page(_ route: Route) -> some View {
        switch route {
        case .step(let id, let month, let year): StepView(taskID: id, month: month, year: year)
        case .month(let month, let year): MonthView(month: month, year: year)
        case .year: YearListView()
        case .spot(let spot): SpotDetailView(spot: spot, onScan: { onScan(.lawn, spot) })
        case .check(let id):
            if let check = checks.first(where: { $0.id == id }) { CheckDetailView(check: check) }
        case .details(let id):
            if let check = checks.first(where: { $0.id == id }) { FindingDetailsView(check: check) }
        case .weed(let id):
            if let find = WeedFind.collect(checks).first(where: { $0.id == id }) { WeedDetailView(find: find) }
        case .findings: FindingsView()
        case .diary: DiaryView()
        }
    }
}

extension View {
    /// Ziele für alle `Route`-Verweise; einmal je `NavigationStack`.
    func rasenRoutes(onScan: @escaping (CheckMode, String) -> Void) -> some View {
        modifier(RasenRoutes(onScan: onScan))
    }

    /// Unterseite: kleiner Titel, weißer Grund.
    func rasenSubpage(_ title: String) -> some View {
        rasenPage()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
            .toolbarBackground(Rasen.bg, for: .navigationBar)
    }
}
