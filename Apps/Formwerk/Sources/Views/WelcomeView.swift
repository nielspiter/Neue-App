import SwiftUI
import PhotoCore

/// Allererste Seite: ein gezeichneter Oberkörper im Trägerhemd mit den zwei Zeichen der App, ein Satz, ein Knopf.
struct WelcomeView: View {
    static let key = "formwerk.welcomed"

    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    private let first = ExampleBody.curve(.init(waist: 0.0055))
    private let newest = ExampleBody.curve(.init(shoulders: 0.0052))

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    figure(width: geo.size.width, height: isLarge ? 230 : min(max(geo.size.height - 196, 260), 470))
                    VStack(alignment: .leading, spacing: 12) {
                        PageTitle(T("welcome.title"))
                        Text(T("welcome.text")).font(.body).foregroundStyle(Ink.text)
                        if isLarge {
                            legend
                            foot
                        }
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

    private func figure(width: CGFloat, height: CGFloat) -> some View {
        GapFigure(first: first, newest: newest, sides: LineGap.Sides(shoulders: .wider, waist: .narrower),
                  place: FigurePlace(height: 1180, axisX: width / 2, crownY: isLarge ? -150 : -88), lineWidth: 2.6, wearsShirt: true)
            .frame(width: width, height: height)
            .fadesOut(top: 44, bottom: 90)
            .overlay(alignment: .top) {
                if !isLarge {
                    legend
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: 196)
                        .padding(.top, 176)
                        // Die zwei Zeichen stehen auf dem Hemd und müssen zwischen die Arme passen.
                        .dynamicTypeSize(...DynamicTypeSize.xLarge)
                }
            }
    }

    private var legend: some View {
        VStack(alignment: isLarge ? .leading : .center, spacing: 2) {
            Text(T("legend.wider")).foregroundStyle(Ink.gapText)
            Text(T("legend.narrower")).foregroundStyle(Ink.text)
        }
        .font(.subheadline.weight(.semibold))
    }

    private var foot: some View {
        Text(T("welcome.foot")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
    }
}
