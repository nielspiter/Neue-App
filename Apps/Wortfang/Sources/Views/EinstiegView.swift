import SwiftUI
import PhotoCore

/// Erste Seite der App: ein Frühstück mit drei Wörtern und einer Lücke, ein Satz, „Weiter“. Liegt vor dem Fragebogen des Kerns.
struct EinstiegView: View {
    let onNext: () -> Void
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    nonisolated static let storageKey = "wortfang.intro"
    /// Nur vor der ersten Frage und nur, solange der Einstieg nicht gesehen wurde.
    nonisolated static func faellig(stage: Int, gesehen: Bool) -> Bool { stage == 0 && !gesehen }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            let oben = geo.safeAreaInsets.top
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BeispielFoto(szene: "fruehstueck", zustand: ["uovo": .wort, "piatto": .wort, "tovagliolo": .wort, "forchetta": .leer],
                                 ausschnitt: .mitte(CGPoint(x: 0.62, y: 0.7), zoom: 1.2), schrift: gross ? 24 : 18,
                                 sperre: [CGRect(x: 0, y: 0, width: geo.size.width, height: oben)])
                        .frame(minHeight: 260, maxHeight: gross ? 320 : .infinity)
                    Text(T("intro.title"))
                        .schrift(.kopf)
                        .foregroundStyle(Stil.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.horizontal, Stil.rand)
                        .padding(.top, 28)
                    if gross {
                        // Größte Schrift: Der Knopf steht über der Erklärung, damit er ohne Rollen zu sehen ist.
                        weiter.padding(.top, 20)
                        erklaerung.padding(.top, 20).padding(.bottom, 24)
                    } else {
                        erklaerung.padding(.top, 12)
                        weiter.padding(.top, 28).padding(.bottom, 8)
                    }
                }
                .frame(minHeight: geo.size.height + oben, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
        }
        .wortGrund()
        // Das Foto reicht bis an den Rand; die Uhr wäre darauf nicht lesbar.
        .statusBarHidden(true)
    }

    private var erklaerung: some View {
        Text(T("intro.text"))
            .schrift(.text)
            .foregroundStyle(Stil.leise)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Stil.rand)
    }

    private var weiter: some View {
        Button(T("round.next"), action: onNext)
            .buttonStyle(WortTaste())
            .accessibilityIdentifier("intro.next")
            .padding(.horizontal, Stil.rand)
    }
}
