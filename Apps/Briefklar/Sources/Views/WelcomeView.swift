import SwiftUI
import UIKit
import PhotoCore

/// Einstieg: erst die Begrüßung, dann Sprache und Land (Fragen des Kerns), danach das erste Foto.
struct WelcomeView: View {
    let onFinish: () -> Void
    // Nur für Bildschirmfotos (`-shotQuestion 0|1`): direkt zu einer Frage.
    @State private var showsQuestions = UserDefaults.standard.object(forKey: "shotQuestion") != nil

    var body: some View {
        if showsQuestions {
            OnboardingFlow(questions: AppRecipe.questions, minimumAge: AppRecipe.config.minimumAge, initial: OnboardingStore.load(),
                           finishTitle: T("q.finish")) { answers in
                OnboardingStore.save(answers)
                onFinish()
            }
            .transition(.opacity)
        } else {
            WelcomePage { withAnimation(.easeInOut) { showsQuestions = true } }
                .transition(.opacity)
        }
    }
}

/// Aus dem Satz im Amtsbrief wird „bis wann“: Der Marker läuft vom Satz am Rand hinab bis zur Antwort.
struct WelcomePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLarge {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(WelcomeDrawing.headline.enumerated()), id: \.offset) { index, line in
                            if index == WelcomeDrawing.headline.count - 1 {
                                BigText(line, color: Palette.markerInk).marked()
                            } else {
                                BigText(line)
                            }
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .padding(.top, 24)
                } else {
                    WelcomeDrawing().padding(.horizontal, -Post.margin).padding(.top, 28)
                }
                Text(T("q.welcome.sub")).font(.post(size: 18)).foregroundStyle(Palette.ink).lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 22)
                Text(T("q.welcome.b4")).font(.post(size: 15, like: .subheadline)).foregroundStyle(Palette.soft).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                if isLarge { next.padding(.top, 28) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Post.margin)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .coversStatusBar()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge {
                next.padding(.horizontal, Post.margin).padding(.vertical, 10).background(Palette.surface, ignoresSafeAreaEdges: .bottom)
            }
        }
        .background(Palette.surface.ignoresSafeArea())
    }

    private var next: some View {
        Button(CoreText.current("common.continue"), action: onNext).buttonStyle(.ink).accessibilityIdentifier("welcome.next")
    }
}

/// Gezeichneter Teil der Begrüßung. Feste Größen wie im Entwurf, denn der Strich muss genau auf die Zeilen treffen.
struct WelcomeDrawing: View {
    /// Wortlaut aus dem Beispielbrief; Amtsbriefe bleiben in jeder Sprache deutsch.
    private static let quote = ["Die Abschlusszahlung ist", "innerhalb eines Monats", "zu entrichten."]
    static var headline: [String] { T("q.welcome.title").components(separatedBy: "\n") }

    @State private var width: CGFloat = 393

    private static func y(quote index: Int) -> CGFloat { 66 + CGFloat(index) * 40 }
    private static func y(headline index: Int) -> CGFloat { 424 - CGFloat(headline.count - 1 - index) * 54 }
    private static let height: CGFloat = 460

    private static func textWidth(_ text: String, font: String, size: CGFloat) -> CGFloat {
        let used = UIFont(name: font, size: size) ?? .systemFont(ofSize: size)
        return ceil((text as NSString).size(withAttributes: [.font: used]).width)
    }

    /// Alle Zeilen gleich groß, so groß, dass keine unter den Strich am rechten Rand läuft.
    private var headlineSize: CGFloat {
        let widest: CGFloat = Self.headline.dropLast().map { Self.textWidth($0, font: PostFont.bold, size: 36) }.max() ?? 1
        let room: CGFloat = width - Post.margin - 82
        return min(36, 36 * room / max(widest, 1))
    }

    private var way: Path {
        MarkerPath.way(from: CGPoint(x: 12, y: Self.y(quote: 2)), right: width - 40, to: Self.y(headline: Self.headline.count - 1),
                       endX: -Post.margin, width1: 34, width2: 56, radius: 56, seed: 3)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                way.fill(Palette.marker)
                ForEach(0..<2, id: \.self) { index in
                    MarkerPath.line(from: 12, to: Post.margin + Self.textWidth(Self.quote[index], font: "Helvetica", size: 24) + 13,
                                    midY: Self.y(quote: index), width: 34, seed: CGFloat(index + 1))
                        .fill(Palette.marker)
                }
                line("180 Tage wurden anerkannt.", y: 26, color: Palette.soft)
                ForEach(Self.quote.indices, id: \.self) { index in
                    line(Self.quote[index], y: Self.y(quote: index), color: Palette.markerInk)
                }
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(Self.headline.enumerated()), id: \.offset) { index, text in
                    Text(text)
                        .font(.post(fixed: headlineSize))
                        .foregroundStyle(index == Self.headline.count - 1 ? Palette.markerInk : Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: width - Post.margin * 2 - 40, minHeight: 54, maxHeight: 54, alignment: .leading)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .offset(x: Post.margin, y: Self.y(headline: 0) - 27)
        }
        .frame(maxWidth: .infinity, minHeight: Self.height, maxHeight: Self.height, alignment: .topLeading)
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { width = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, new in width = new }
            }
        }
    }

    private func line(_ text: String, y: CGFloat, color: Color) -> some View {
        Text(verbatim: text)
            .font(.custom("Helvetica", fixedSize: 24))
            .foregroundStyle(color)
            .lineLimit(1)
            .fixedSize()
            .frame(height: 40)
            .offset(x: Post.margin, y: y - 20)
    }
}
