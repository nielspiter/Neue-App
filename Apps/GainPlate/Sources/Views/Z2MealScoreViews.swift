import SwiftUI
import PhotoCore

/// DA-Z2-0016: Karte „Gesundheitswert“ im Ergebnis nach dem Foto und im Eintrag-Detail (nur Stufe 2, nie im Schutzfall,
/// nie zahlenarm; der Aufrufer prüft `Z2MealScore.isAvailable`). Ruhige Farben aus `SurfaceStyle` (kein Rot), keine
/// Wörter wie gut oder schlecht, Balken nur als Beiwerk zur Zahl. Regel in `Z2MealScore`.
struct Z2MealScoreCard: View {
    let result: Z2MealScore.Result
    /// In einer Form-Zeile (Eintrag-Detail) ohne eigene Karte.
    var inForm: Bool = false
    @State private var showExplain = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Group {
            if inForm {
                content
            } else {
                content
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .surfaceCard()
            }
        }
        .sheet(isPresented: $showExplain) { Z2MealScoreExplainView() }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(T("z2.mealscore.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                Text(Z2MealScore.valueText(result.value))
                    .font(.title2.weight(.semibold))
                    .fontDesign(style.numberDesign)
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Z2MealScore.spoken(result.value))
            HStack(spacing: style.spacing.xs) {
                ForEach(Z2MealScore.lowest...Z2MealScore.highest, id: \.self) { step in
                    Capsule()
                        .fill(step <= result.value ? style.kcalAccent.color : style.cardBorder.color)
                        .frame(height: 8)
                }
            }
            .z2FillAnimation(value: result.value)
            .accessibilityHidden(true)
            Text(T(Z2MealScore.basisKey(result)))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                showExplain = true
            } label: {
                Label(T("z2.mealscore.how"), systemImage: "info.circle")
                    .font(.subheadline)
                    .frame(minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.borderless)
            .accessibilityHint(T("z2.mealscore.how.hint"))
        }
    }
}

/// GP-0339 (Vorschau „Eigener Ergebnis-Kopf“): Gesundheitswert als eine Satzzeile mit Link zur Erklärung,
/// ohne eigene Karte und ohne Stufen-Balken.
struct Z2MealScoreLine: View {
    let result: Z2MealScore.Result
    @State private var showExplain = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T("gp339.score.line", Z2MealScore.valueText(result.value), T(Z2MealScore.basisKey(result))))
                .font(.subheadline)
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Z2MealScore.spoken(result.value) + ". " + T(Z2MealScore.basisKey(result)))
            Button {
                showExplain = true
            } label: {
                Label(T("z2.mealscore.how"), systemImage: "info.circle")
                    .font(.subheadline)
                    .frame(minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.borderless)
            .accessibilityHint(T("z2.mealscore.how.hint"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, style.spacing.xs)
        .sheet(isPresented: $showExplain) { Z2MealScoreExplainView() }
    }
}

/// DA-Z2-0016: kurze Erklärseite mit eigenen Texten, je Satz eine Zeile; wächst mit der Schrift (scrollt).
struct Z2MealScoreExplainView: View {
    @Environment(\.dismiss) private var dismiss
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("z2.mealscore.ex.title"))
                    .font(.title2.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: style.spacing.s) {
                    ForEach(Z2MealScore.explainKeys, id: \.self) { key in
                        Text(T(key))
                            .font(.subheadline)
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
                Text(T("z2.mealscore.ex.note"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("z2.mealscore.done")) { dismiss() }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .padding(style.spacing.m)
            .gpReadableWidth()
        }
        .background(style.background.color)
        .presentationDetents([.large])
    }
}
