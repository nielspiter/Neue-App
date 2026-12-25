import SwiftUI
import PhotoCore

/// Allererste Seite: zwei Beispielpersonen, das iPhone zeichnet ihre Körperlinie ins Foto. Ein Satz, ein Knopf.
struct WelcomeView: View {
    static let key = "formwerk.welcomed"

    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    private let people = ExamplePerson.pictures

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    figure(width: geo.size.width, height: isLarge ? 230 : min(max(geo.size.height - 212, 260), 470))
                        .padding(.top, 8)
                    VStack(alignment: .leading, spacing: 12) {
                        PageTitle(T("welcome.title"))
                        Text(T("welcome.text")).font(.body).foregroundStyle(Ink.text)
                        if isLarge { foot }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 640, alignment: .leading)
                    .padding(.horizontal, FormLayout.margin)
                    .padding(.top, 14)
                    .padding(.bottom, 16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 12) {
                Button(T("welcome.continue"), action: onContinue).buttonStyle(.formMain)
                if !isLarge { foot.multilineTextAlignment(.center) }
            }
            .frame(maxWidth: 640)
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 10)
            .padding(.bottom, 14)
            .frame(maxWidth: .infinity)
            .background(Ink.ground)
            .softEdge()
        }
        .background(Ink.ground.ignoresSafeArea())
    }

    /// Zwei ganze Personen nebeneinander, nie größer als die Seite breit ist. Keine Zahl und kein Vergleich im Bild.
    private func figure(width: CGFloat, height: CGFloat) -> some View {
        let gap: CGFloat = 8
        let tall = min(height, (width - 2 * FormLayout.margin - gap) / 2 / ExamplePerson.aspect)
        return HStack(spacing: gap) {
            ForEach(people.indices, id: \.self) { index in
                PhotoWithContour(image: people[index].image, outline: people[index].outline)
                    .frame(width: tall * ExamplePerson.aspect, height: tall)
            }
        }
        .frame(width: width, height: tall)
    }

    private var foot: some View {
        Text(T("welcome.foot")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
    }
}
