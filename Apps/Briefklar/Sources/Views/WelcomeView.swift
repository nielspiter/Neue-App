import SwiftUI
import UIKit
import PhotoCore

/// Einstieg: erst die Begrüßung, dann Sprache und Land (`FirstQuestions`), danach das erste Foto.
struct WelcomeView: View {
    let onFinish: () -> Void
    // Nur für Bildschirmfotos (`-shotQuestion 0|1`): direkt zu einer Frage.
    @State private var showsQuestions = UserDefaults.standard.object(forKey: "shotQuestion") != nil

    var body: some View {
        if showsQuestions {
            FirstQuestions(onBack: { withAnimation(.easeInOut) { showsQuestions = false } }, onFinish: onFinish)
            .transition(.opacity)
        } else {
            WelcomePage { withAnimation(.easeInOut) { showsQuestions = true } }
                .transition(.opacity)
        }
    }
}

/// Aus dem Satz im Amtsbrief wird „bis wann“: Der Marker läuft vom Satz im Foto am Rand hinab bis zur Antwort.
struct WelcomePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        if isLarge {
            // Größte Schrift: nur Worte, sonst schiebt das Foto alles aus dem ersten Bild.
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    largeHeadline.padding(.top, 8)
                    // Etwas weniger groß, damit der erste Satz ganz über den Knopf passt.
                    mainSentence.padding(.top, 16).dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    privacySentence.padding(.top, 12).dynamicTypeSize(...DynamicTypeSize.accessibility3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Post.margin)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { FootBar { next } }
            .coversStatusBar()
            .background(Palette.surface.ignoresSafeArea())
        } else {
            GeometryReader { geo in
                let top = geo.safeAreaInsets.top
                // Kleines iPhone: Das Foto rückt ein Stück nach oben aus dem Bild, damit der erste Satz ganz über dem Knopf steht.
                let isShort = geo.size.height < 620
                let room: CGFloat = geo.size.height + top
                ScrollView {
                    FoldStack(fold: isShort ? PostFold(limit: room, next: room) : nil, gap: .greatestFiniteMagnitude) {
                        WelcomeDrawing().padding(.top, isShort ? -34 : 0)
                        mainSentence.padding(.horizontal, Post.margin).padding(.top, isShort ? 10 : 16)
                        privacySentence.padding(.horizontal, Post.margin).padding(.top, 12)
                    }
                    .padding(.bottom, 16)
                }
                .scrollBounceBehavior(.basedOnSize)
                // Das Foto reicht bis hinter die Uhr.
                .ignoresSafeArea(edges: .top)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                next.padding(.horizontal, Post.margin).padding(.vertical, 10).background(Palette.surface, ignoresSafeAreaEdges: .bottom)
            }
            .background(Palette.surface.ignoresSafeArea())
        }
    }

    private var largeHeadline: some View {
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
        .accessibilityAddTraits(.isHeader)
    }

    private var mainSentence: some View {
        Text(T("q.welcome.sub")).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var privacySentence: some View {
        Text(T("q.welcome.b4")).font(.post(size: 14, like: .subheadline)).foregroundStyle(Palette.soft).lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var next: some View {
        Button(CoreText.current("common.continue"), action: onNext).buttonStyle(.ink).accessibilityIdentifier("welcome.next")
    }
}

/// Oberer Teil der Begrüßung: Foto des Beispielbriefs, darunter die Überschrift, verbunden durch den Marker.
/// Der Brief ist in jeder App-Sprache deutsch, denn Briefklar erklärt Post aus Deutschland, Österreich und der Schweiz.
struct WelcomeDrawing: View {
    /// Der Fristsatz in `welcome-letter.jpg` als Anteile des Bilds, gerechnet mit denselben Ecken wie in `beispielbrief.py`.
    static let lines = [CGRect(x: 0.072, y: 0.920, width: 0.646, height: 0.024), CGRect(x: 0.070, y: 0.955, width: 0.545, height: 0.024)]
    /// Höhe durch Breite des Fotos (1290 × 1298).
    static let ratio: CGFloat = 1298.0 / 1290.0
    static var headline: [String] { T("q.welcome.title").components(separatedBy: "\n") }
    private static let photo = UIImage(named: "welcome-letter.jpg")
    /// Auf dem schmalen iPhone etwas enger, damit darunter der erste Satz ganz passt.
    private var rowHeight: CGFloat { width < 380 ? 43 : 46 }

    @Environment(\.colorScheme) private var colorScheme
    @State private var width: CGFloat = 393

    private var photoHeight: CGFloat { (width * Self.ratio).rounded() }
    private var headlineTop: CGFloat { photoHeight + 22 }
    private var height: CGFloat { headlineTop + CGFloat(Self.headline.count) * rowHeight + 4 }

    private func box(_ index: Int) -> CGRect {
        let line = Self.lines[index]
        return CGRect(x: line.minX * width, y: line.minY * photoHeight, width: line.width * width, height: line.height * photoHeight)
    }

    private static func textWidth(_ text: String, size: CGFloat) -> CGFloat {
        let used = UIFont(name: PostFont.bold, size: size) ?? .boldSystemFont(ofSize: size)
        return ceil((text as NSString).size(withAttributes: [.font: used]).width)
    }

    /// Alle Zeilen gleich groß, so groß, dass keine unter den Strich am rechten Rand läuft.
    private var headlineSize: CGFloat {
        let widest: CGFloat = Self.headline.dropLast().map { Self.textWidth($0, size: 35) }.max() ?? 1
        let room: CGFloat = width - Post.margin - 82
        return min(35, 35 * room / max(widest, 1))
    }

    private var way: Path {
        let last = box(1)
        let endY: CGFloat = headlineTop + (CGFloat(Self.headline.count) - 0.5) * rowHeight
        return MarkerPath.way(from: CGPoint(x: last.minX - 3, y: last.midY), right: width - 41, to: endY,
                              endX: -Post.margin, width1: last.height * 1.75, width2: 50, radius: 56, seed: 3)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            drawing
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(T("q.example")): \(T("hero.photo.marked"))")
                .accessibilityAddTraits(.isImage)
            // Steht auf der Tischplatte links neben dem Umschlag.
            Text(T("q.example")).font(.post(fixed: 14, strong: false)).foregroundStyle(Palette.ink)
                .lineLimit(1)
                .frame(width: 76, height: 18, alignment: .leading)
                .minimumScaleFactor(0.7)
                .offset(x: Post.margin, y: photoHeight * 0.215 - 23)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(Self.headline.enumerated()), id: \.offset) { index, text in
                    Text(text)
                        .font(.post(fixed: headlineSize))
                        .foregroundStyle(index == Self.headline.count - 1 ? Palette.markerInk : Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: max(width - Post.margin * 2 - 40, 1), minHeight: rowHeight, maxHeight: rowHeight, alignment: .leading)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            .offset(x: Post.margin, y: headlineTop)
        }
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: height, alignment: .topLeading)
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { width = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, new in width = new }
            }
        }
    }

    /// Weiß, darüber Gelb, darüber das Foto (unten rein weiß, siehe `fade_to_page` in `beispielbrief.py`): So liegt der Marker auf dem Papier unter der Schrift und läuft unten aus dem Bild hinaus.
    private var drawing: some View {
        let first = box(0)
        return ZStack(alignment: .topLeading) {
            Color.white.frame(width: width, height: photoHeight)
            MarkerPath.line(from: first.minX - 3, to: first.maxX + 4, midY: first.midY, width: first.height * 1.75, seed: 2).fill(Palette.marker)
            way.fill(Palette.marker)
            if let photo = Self.photo {
                Image(uiImage: photo).resizable().frame(width: width, height: photoHeight).blendMode(.multiply)
            }
            if colorScheme == .dark {
                // Abends gedämpft; oben dunkler, damit Uhr und Akku lesbar bleiben. Beim Marker klar, damit sein Gelb gleich bleibt.
                LinearGradient(stops: [.init(color: .black.opacity(0.62), location: 0), .init(color: .black.opacity(0.45), location: 0.2),
                                       .init(color: .black.opacity(0.1), location: 0.38), .init(color: .clear, location: 0.88)],
                               startPoint: .top, endPoint: .bottom)
                    .frame(width: width, height: photoHeight)
            }
        }
        .compositingGroup()
    }
}
