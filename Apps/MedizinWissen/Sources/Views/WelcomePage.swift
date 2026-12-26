import SwiftUI
import PhotoCore

/// Begrüßung: das Foto einer Skriptseite. Streifen legen sich nacheinander auf die Antworten, dann löst sich der erste wieder.
struct WelcomePage: View {
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// So viele Streifen kleben schon.
    @State private var laid = 0
    @State private var peeled: CGFloat = 0

    static let seenKey = "welcome.seen"

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    picture(width: geo.size.width, room: geo.size.height * 0.66)
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("sample.label")).font(.footnote).foregroundStyle(Palette.muted)
                        PageTitle(T("welcome.title"))
                        Text(T("welcome.body")).foregroundStyle(Palette.ink)
                        Text(T("disclaimer.short")).font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Palette.margin)
                    .padding(.top, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .topCover()
        .bottomArea { Button(CoreText.current("common.continue"), action: onContinue).buttonStyle(.ink) }
        .bogenHintergrund()
        .task {
            let count = SampleDeck.places("diabetes").count
            guard !reduceMotion else { laid = count; peeled = 0.5; return }
            try? await Task.sleep(for: .milliseconds(600))
            while laid < count, !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.3)) { laid += 1 }
                try? await Task.sleep(for: .milliseconds(140))
            }
            try? await Task.sleep(for: .milliseconds(500))
            withAnimation(.easeInOut(duration: 0.9)) { peeled = 0.5 }
        }
    }

    private var marks: [PageMark] {
        let count = SampleDeck.places("diabetes").count
        return SampleDeck.marks("diabetes", known: Set(min(laid, count)..<count), peeled: peeled > 0 ? [0: peeled] : [:])
    }

    /// Das Foto über die volle Breite, unten zwischen zwei Zeilen beendet. Größte Schrift: nur die ersten Zeilen.
    private func picture(width: CGFloat, room: CGFloat) -> some View {
        Group {
            if isLarge {
                if let first = SampleDeck.places("diabetes").first {
                    PageWindow(page: SampleDeck.ref("diabetes"), marks: marks, place: first, target: 180, zoom: 1.3)
                }
            } else {
                let full = max(width, 1) * SampleDeck.photoSize.height / SampleDeck.photoSize.width
                let height = SampleDeck.cut(SampleDeck.page()?.lines ?? [], upTo: room / full) * full
                PageLoader(page: SampleDeck.ref("diabetes"), height: height) { image in
                    ScriptPage(image: image, marks: marks, width: width)
                }
                .frame(width: width, height: height, alignment: .top)
                .clipped()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("sample.a11y"))
        .accessibilityAddTraits(.isImage)
    }
}
