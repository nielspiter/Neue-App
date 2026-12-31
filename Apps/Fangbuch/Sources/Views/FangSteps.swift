import PhotoCore
import SwiftUI

/// Unterseiten von „Heute“ und „Gewässer“ als Schritte im Pfad ihres `NavigationStack`. Öffnete eine schon geöffnete Seite die nächste mit
/// `navigationDestination(item:)`, erzeugte SwiftUI sie unter Last endlos neu, sie blieb weiß. Darum hält die Wurzel den Pfad und kennt
/// alle Ziele (`fangSteps`); die Seiten melden nur, was sich öffnen soll.
enum FangStep: Hashable {
    case entry(Catch)
    case water(WaterStat)
    case map
    case spot(CatchSpot)
    case log
    case backup
    case calendar

    /// Legt eine Seite über die offene; ein Doppeltipp legt keine zweite gleiche darüber.
    static func path(_ path: [FangStep], adding step: FangStep) -> [FangStep] {
        path.last == step ? path : path + [step]
    }
}

extension View {
    /// Gehört an den Inhalt der Wurzel eines `NavigationStack(path:)`.
    func fangSteps(_ path: Binding<[FangStep]>, onScan: @escaping () -> Void) -> some View {
        navigationDestination(for: FangStep.self) { step in
            FangStepView(step: step, onScan: onScan) { path.wrappedValue = FangStep.path(path.wrappedValue, adding: $0) }
        }
    }
}

private struct FangStepView: View {
    let step: FangStep
    let onScan: () -> Void
    let open: (FangStep) -> Void

    var body: some View {
        switch step {
        case .entry(let item): CatchDetailView(item: item)
        case .water(let stat): WaterCatchesView(stat: stat) { open(.entry($0)) }
        case .map: SpotMapView { open(.spot($0)) }
        case .spot(let spot): SpotCatchesView(spot: spot) { open(.entry($0)) }
        case .log: LogView(onScan: onScan, embedded: true, onEntry: { open(.entry($0)) }, onBackup: { open(.backup) })
        case .backup: BackupView()
        case .calendar: SeasonCalendarView(region: profile.region, targets: profile.targets)
        }
    }

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }
}
