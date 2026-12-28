import SwiftUI
import PhotoCore

/// Vor dem ersten „Aus Foto“ einmal nach dem Gewerk fragen, danach (und nach einem Tipp) gleich die Kamera.
struct TradeGate<Content: View>: View {
    @State private var needsTrade = TradeGateRule.needsTrade(OnboardingStore.load())
    let onClose: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        if needsTrade { question } else { content() }
    }

    private var question: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("q.trade.title"))
                    .font(.app(.title2, .semibold))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("q.trade.sub"))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 4)
                    .padding(.bottom, 10)
                ForEach(AppRecipe.trades, id: \.self) { trade in
                    row(trade)
                    Hairline()
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Palette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) { SheetHeader(title: "", onClose: onClose) }
    }

    private func row(_ trade: String) -> some View {
        Button {
            OnboardingStore.save(TradeGateRule.answered(trade, in: OnboardingStore.load()))
            needsTrade = false
        } label: {
            HStack(spacing: 14) {
                Text(T("q.trade.\(trade)")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                RowArrow()
            }
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

enum TradeGateRule {
    /// Einmal fragen; automatische Bildschirmfotos der Kamera nie.
    static func needsTrade(_ answers: OnboardingAnswers, isShot: Bool = UserDefaults.standard.bool(forKey: "shotScan")) -> Bool {
        answers["trade"] == nil && !isShot
    }

    /// Die übrigen Antworten bleiben, wie sie sind.
    static func answered(_ trade: String, in answers: OnboardingAnswers) -> OnboardingAnswers {
        var answers = answers
        answers["trade"] = trade
        return answers
    }
}
