import SwiftUI
import PhotoCore

/// Die Wege ohne KI als Tasten (`NoEstimateWay`): „Von Hand eintragen“ betont, dazu Strichcode und Suche. Ein Tipp, und
/// das Blatt „Eintragen“ steht am passenden Reiter. Gleich auf der Tagesgrenze, der Premium-Erklärung und nach einem
/// Fehler, damit es überall derselbe Ausweg ist.
struct NoEstimateWaysView: View {
    @Environment(\.theme) private var theme
    var ways: [NoEstimateWay] = NoEstimateWay.allCases
    let onWay: (NoEstimateWay) -> Void

    var body: some View {
        VStack(spacing: 10) {
            ForEach(ways) { way in
                wayButton(way)
            }
        }
    }

    @ViewBuilder
    private func wayButton(_ way: NoEstimateWay) -> some View {
        if way == .manual {
            Button {
                onWay(way)
            } label: {
                wayLabel(way)
            }
            .buttonStyle(.borderedProminent)
            .tint(theme.accent)
        } else {
            Button {
                onWay(way)
            } label: {
                wayLabel(way)
            }
            .buttonStyle(.bordered).tint(Color.primary)
        }
    }

    private func wayLabel(_ way: NoEstimateWay) -> some View {
        Label(way.title, systemImage: way.symbol)
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 44)
    }
}
