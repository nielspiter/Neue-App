import SwiftUI
import PhotoCore

/// Letzte Seite des Fragebogens für alle, die „Aufhellung verfolgen“ gewählt haben und noch nicht sicher 18 sind: warum das Ziel wegfällt.
struct MinorView: View {
    let onBack: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            header
            // Die Begründung steht immer ganz da: In sehr großer Schrift wird sie nur so weit kleiner, dass sie über den Knopf passt.
            ViewThatFits(in: .vertical) {
                words
                words.dynamicTypeSize(...DynamicTypeSize.accessibility3)
                words.dynamicTypeSize(...DynamicTypeSize.accessibility2)
                words.dynamicTypeSize(...DynamicTypeSize.accessibility1)
                ScrollView { words.dynamicTypeSize(...DynamicTypeSize.accessibility1) }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            Button(T("q.finish")) {
                Haptics.tap()
                onContinue()
            }
            .buttonStyle(PillStyle())
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, Smile.margin)
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
        .background(Smile.page.ignoresSafeArea())
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 14) {
            TitleText(T("whitening.minor.title"))
            Text(T("whitening.minor.detail")).font(.body).foregroundStyle(Smile.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Smile.margin)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    /// Zurück zum Geburtsjahr, daneben der volle Balken in der Lage wie im Fragebogen.
    private var header: some View {
        HStack(spacing: 10) {
            RoundButton(symbol: "chevron.left", label: CoreText.current("common.back"), action: onBack)
            Capsule().fill(Smile.accent).frame(height: 8).accessibilityHidden(true)
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }
}
