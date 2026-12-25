import SwiftUI
import PhotoCore

/// GP-0180: Karte „Bewegung“ auf „Fortschritt“ der Stufe 2 mit dem Knopf „Training eintragen“ (Regel `Z2TrainingEntry`).
/// Öffnet das vorhandene Blatt `NewTrainingSheet`. Farben und Maße nur über `SurfaceStyle.current`.
struct Z2TrainingEntryCard: View {
    let showsKcal: Bool
    @State private var showsSheet = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp180.training.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(T("gp180.training.d"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Button { showsSheet = true } label: {
                Label(T("gp180.training.add"), systemImage: "figure.run")
            }
            .buttonStyle(SurfaceSecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .sheet(isPresented: $showsSheet) { NewTrainingSheet(showsKcal: showsKcal) }
    }
}
