import SwiftUI
import PhotoCore

/// Erste Seite: Ein Wort steht auf dem Brett und kippt über die Kante ins Rot. Danach folgen die Fragen zur Küche.
struct WelcomePage: View {
    static let key = "restlos.welcomed"

    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    scene(height: geo.size.height * (isLarge ? 0.36 : 0.58))
                    VStack(alignment: .leading, spacing: 0) {
                        Titel(text: T("welcome.title"), size: 36)
                        Text(T("welcome.body")).padding(.top, 12)
                        Text(T("welcome.privacy")).font(.subheadline).foregroundStyle(Kante.grau).padding(.top, 14)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Kante.rand)
                    .padding(.top, 28)
                    .padding(.bottom, 20)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .seite()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(CoreText.current("common.continue"), action: onNext)
                .buttonStyle(KantenKnopf())
                .padding(.horizontal, Kante.rand)
                .padding(.vertical, 12)
                .background(Kante.grund)
        }
    }

    /// Nur Zierde: Das Wort sagt dasselbe wie die Überschrift.
    private func scene(height: CGFloat) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            KippWort(name: T("welcome.word"), groesse: isLarge ? 96 : 134, kante: 120, hoechsterUeberstand: 92, grad: 13)
            Brett(dicke: 7).padding(.trailing, 120)
            Color.clear.frame(height: height * 0.36)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .background(alignment: .trailing) { Kante.rot.frame(width: 120) }
        .clipped()
        .accessibilityHidden(true)
    }
}
