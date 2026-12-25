import SwiftUI

/// D54 (Leitbild Nr. 68): drei kurze Seiten vor dem ersten Foto, eigene Texte und SF-Symbole, danach nie wieder.
/// Schließen ohne „Verstanden“ zeigt sie beim nächsten Foto noch einmal.
struct NewPhotoIntroView: View {
    let onDone: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var page = 0

    private var style: SurfaceStyle { SurfaceStyle.current }

    private struct Page { let symbol: String; let title: String; let text: String }

    private var pages: [Page] {
        [Page(symbol: "camera.viewfinder", title: T("ns.photoIntro.1.title"), text: T("ns.photoIntro.1.text")),
         Page(symbol: "light.max", title: T("ns.photoIntro.2.title"), text: T("ns.photoIntro.2.text")),
         Page(symbol: "slider.horizontal.3", title: T("ns.photoIntro.3.title"), text: T("ns.photoIntro.3.text"))]
    }

    var body: some View {
        VStack(spacing: style.spacing.l) {
            HStack {
                Spacer()
                Button(T("common.close")) { dismiss() }
                    .foregroundColor(style.secondaryText.color)
            }
            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                    VStack(spacing: style.spacing.m) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 56, weight: .regular))
                            .foregroundColor(style.primaryText.color)
                            .accessibilityHidden(true)
                        Text(item.title)
                            .font(.title2.weight(.bold))
                            .multilineTextAlignment(.center)
                            .foregroundColor(style.primaryText.color)
                        Text(item.text)
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, style.spacing.l)
                    .accessibilityElement(children: .combine)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            Button(page < pages.count - 1 ? T("ns.photoIntro.next") : T("ns.photoIntro.done")) {
                if page < pages.count - 1 {
                    Z2Motion.change { page += 1 }
                } else {
                    onDone()
                }
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
        }
        .padding(style.spacing.m)
        .background(style.background.color.ignoresSafeArea())
        .presentationDetents([.large])
    }
}
