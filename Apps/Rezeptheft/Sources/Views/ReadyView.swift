import SwiftUI
import PhotoCore

/// Kurze Seite nach dem Fragebogen: drei Schritte und der schnellste Weg zum Speichern.
struct ReadyView: View {
    let onContinue: () -> Void
    @State private var tapped = false

    /// Weg passend zur Antwort „Woher kommen Ihre Rezepte?“.
    private var fast: (symbol: String, text: String) {
        switch Prefs.source {
        case "books": return ("camera", T("ready.fast.books"))
        case "head": return ("pencil", T("ready.fast.head"))
        case "social": return ("square.and.arrow.up", T("ready.fast.social"))
        default: return ("square.and.arrow.up", T("ready.fast.text"))
        }
    }

    private var steps: [(String, String, String)] {
        [
            ("square.and.arrow.down", T("ready.step1.title"), T("ready.step1.text")),
            ("calendar", T("ready.step2.title"), T("ready.step2.text")),
            ("basket", T("ready.step3.title"), T("ready.step3.text"))
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Kicker(T("ready.kicker"))
                    Text(T("ready.title"))
                        .titleStyle()
                    Text(T("ready.sub"))
                        .font(Typo.body())
                        .foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 24)

                VStack(spacing: 0) {
                    ForEach(steps.indices, id: \.self) { i in
                        let step = steps[i]
                        HStack(alignment: .top, spacing: 14) {
                            Text("\(i + 1)")
                                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                                .font(Typo.bodyBold().monospacedDigit())
                                .foregroundStyle(i == 0 ? Palette.onAccent : Palette.ink)
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(i == 0 ? Palette.accent : Palette.soft))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(step.1)
                                    .font(Typo.rowTitle())
                                    .foregroundStyle(Palette.ink)
                                Text(step.2)
                                    .font(Typo.note())
                                    .foregroundStyle(Palette.sub)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 12)
                        .accessibilityElement(children: .combine)
                        if i < steps.count - 1 {
                            Hairline()
                        }
                    }
                }
                .panel(padding: 18)

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: fast.symbol)
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(Palette.ink)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("ready.fast.title"))
                            .font(Typo.bodyBold())
                            .foregroundStyle(Palette.ink)
                        Text(fast.text)
                            .font(Typo.note())
                            .foregroundStyle(Palette.sub)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .softFill(Palette.tint, radius: 16)
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                guard !tapped else { return }
                tapped = true
                Haptics.tap()
                onContinue()
            } label: {
                Text(T("ready.continue"))
            }
            .buttonStyle(FilledButtonStyle())
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Palette.bg)
        }
        .clearStatusBar()
        .screenBg()
    }
}
