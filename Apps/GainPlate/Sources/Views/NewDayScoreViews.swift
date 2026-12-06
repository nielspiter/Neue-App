import SwiftUI
import PhotoCore

/// GP-0118: Karte „Tageswertung“ oben in der Tagesübersicht (nur Stufe 2 der neuen Oberfläche, nie im Schutzfall).
/// Ruhige Farben aus `SurfaceStyle` (kein Rot), keine Wörter wie gut oder schlecht; Regel in `NewDayScore`.
struct NewDayScoreCard: View {
    /// `nil`: zu wenig Daten, dann steht ein ruhiger Satz statt einer Zahl.
    let score: Int?
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("ns.day.score.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            if let score {
                Text(T("ns.day.score.value", score))
                    .font(.title.weight(.semibold))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                    .accessibilityLabel(NewDayScore.spoken(score))
                HStack(spacing: 3) {
                    ForEach(NewDayScore.lowest...NewDayScore.highest, id: \.self) { step in
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(step <= score ? style.kcalAccent.color : style.cardBorder.color)
                            .frame(height: 8)
                    }
                }
                .accessibilityHidden(true)
            } else {
                Text(T("ns.day.score.none"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            NavigationLink {
                NewDayScoreExplainedView()
            } label: {
                Label(T("ns.day.score.how"), systemImage: "info.circle")
                    .font(.subheadline)
                    .frame(minHeight: 44, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}

/// GP-0118: kurze Erklärseite, wie die Tageswertung entsteht. Eigene Texte, je Satz eine Zeile.
struct NewDayScoreExplainedView: View {
    private var style: SurfaceStyle { SurfaceStyle.current }

    static let lineKeys: [String] = [
        "ns.day.score.ex.what", "ns.day.score.ex.parts", "ns.day.score.ex.gain", "ns.day.score.ex.budget",
        "ns.day.score.ex.over", "ns.day.score.ex.missing", "ns.day.score.ex.morning"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                VStack(alignment: .leading, spacing: style.spacing.s) {
                    ForEach(Self.lineKeys, id: \.self) { key in
                        Text(T(key))
                            .font(.subheadline)
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                Text(T("ns.day.score.ex.note"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(style.spacing.m)
        }
        .background(style.background.color)
        .navigationTitle(T("ns.day.score.ex.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
