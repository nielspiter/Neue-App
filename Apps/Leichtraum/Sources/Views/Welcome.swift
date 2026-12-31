import SwiftUI
import SwiftData
import PhotoCore

/// Erste Seite: Von rechts her verschwindet, was herumlag, bis links vorher und rechts nachher zu sehen ist. Danach folgen die zwei Fragen.
struct WelcomePage: View {
    static let key = "leichtraum.welcomed"

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onNext: () -> Void
    /// So viel der Breite zeigt noch das volle Foto.
    @State private var split: CGFloat = 1
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            // Kleines iPhone (SE: rund 570 Punkte über dem Knopf) und größte Schrift: flacheres Foto, damit Überschrift und Text im ersten Bild stehen.
            let isTight = isLarge || geo.size.height < 620
            ScrollView {
                WholeBlocks(viewport: isTight ? geo.size.height - 20 : .infinity) { content(geo.size, isTight: isTight) }
                    .padding(.bottom, 28)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .leichtPage()
        .bottomArea {
            Button(CoreText.current("common.continue"), action: onNext).buttonStyle(.yellow)
        }
        .onAppear {
            if reduceMotion {
                split = Demo.split
            } else {
                withAnimation(.easeInOut(duration: 0.9).delay(0.7)) { split = Demo.split }
            }
        }
    }

    @ViewBuilder
    private func content(_ size: CGSize, isTight: Bool) -> some View {
        if let image = Demo.image(.cornerBefore) {
            let part: Double = isTight ? Self.photoPart(image.size, page: size, isLarge: isLarge) : 1
            let top: Double = Self.photoTop(part)
            PhotoSlice(image: image, top: top, height: part)
                .overlay { tidySide(top: top, height: part) }
                .overlay(alignment: .bottomLeading) { PhotoTag(text: T("compare.before")).padding(12) }
                .overlay(alignment: .bottomTrailing) { PhotoTag(text: T("compare.after")).padding(12).opacity(split < 1 ? 1 : 0) }
                .exampleTag()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("welcome.photo.a11y"))
        }
        PageTitle(text: T("q.welcome.title"), size: isTight ? 36 : 42, tallest: isTight ? 44 : 56).padding(.horizontal, Style.gutter).padding(.top, 14)
        Text(T("q.welcome.sub")).font(.body).foregroundStyle(Style.ink)
            // Größer stünde neben Foto und Überschrift kein ganzer Absatz mehr im ersten Bild.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Style.gutter)
            .padding(.top, 10)
    }

    /// Anteil des Fotos, der neben Überschrift und Text noch Platz hat.
    static func photoPart(_ photo: CGSize, page: CGSize, isLarge: Bool) -> Double {
        let full: CGFloat = page.width * CGFloat(PhotoCrop(size: photo).ratio)
        guard full > 0 else { return 1 }
        let wanted: CGFloat = isLarge ? min(page.height * 0.27, 220) : page.height - 230
        return Double(min(1, max(120, wanted) / full))
    }

    /// Der Ausschnitt liegt um den Stuhl, etwas unter der Mitte des Fotos.
    static func photoTop(_ part: Double) -> Double { min(1 - part, max(0, 0.53 - part / 2)) }

    /// Rechts der Linie dieselbe Ecke aufgeräumt.
    @ViewBuilder private func tidySide(top: Double, height: Double) -> some View {
        if let after = Demo.image(.cornerAfter) {
            GeometryReader { geo in
                let edge = geo.size.width * split
                PhotoSlice(image: after, top: top, height: height)
                    .mask(alignment: .leading) { Rectangle().padding(.leading, edge) }
                Rectangle().fill(.white).frame(width: 3).offset(x: edge - 1.5)
            }
            .clipped()
        }
    }
}

/// Nach den Fragen: so läuft es ab, dazu der Satz, was übertragen wird.
struct PlanIntroView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Query private var spaces: [Space]
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var showsPrivacy = false

    private var minutes: Int { answers.int("minutes") ?? 15 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("intro.title")).padding(.top, 20)
                Text(T("intro.example")).font(.body).foregroundStyle(Style.mute).padding(.top, 8).padding(.bottom, 12)
                step(T("intro.s1"), T("intro.s1.d")) { slice }
                step(T("intro.s2"), T("intro.s2.d")) { fourThings }
                step(T("intro.s3", TimeText.spoken(minutes)), T("intro.s3.d")) { ItemThumb(image: photo, box: Self.block, side: 72, corner: 0) }
                step(T("intro.s4"), T("intro.s4.d")) { doneCorner }
                Text(T("intro.note")).font(.footnote).foregroundStyle(Style.mute).padding(.top, 16)
                // Der volle Wortlaut steht einen Tipp tiefer und noch einmal vor dem ersten Foto.
                Button { showsPrivacy = true } label: {
                    Text(T("intro.note.more")).font(.footnote.weight(.semibold)).foregroundStyle(Style.ink).underline()
                        .multilineTextAlignment(.leading)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.bottom, 12)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Style.gutter)
        }
        .leichtPage()
        .bottomArea {
            // Beim ersten Mal geht es gleich zur Kamera (davor die Zustimmung); „Abbrechen“ dort führt nach „Heute“.
            Button(T(spaces.isEmpty ? "scan.title" : "intro.cta")) {
                Self.finish(core, hasSpaces: !spaces.isEmpty, next: onContinue)
            }
            .buttonStyle(.yellow)
        }
        .sheet(isPresented: $showsPrivacy) { NavigationStack { ConsentPage(isSheet: true) }.tint(Style.ink) }
    }

    /// Wer schon Räume hat und nur die Fragen neu beantwortet, landet wie bisher auf „Heute“.
    static func finish(_ core: CoreServices, hasSpaces: Bool, next: () -> Void) {
        core.wantsImmediateScan = !hasSpaces
        next()
    }

    // MARK: Die Beispiel-Ecke zeigt jeden Schritt

    /// Korb, Strickpullover, Bücher, grauer Pullover: ein Ding je Stapel.
    private static let things: [PhotoBox] = [
        PhotoBox(left: 0.841, top: 0.091, width: 0.093, height: 0.067),
        PhotoBox(left: 0.285, top: 0.409, width: 0.179, height: 0.118),
        PhotoBox(left: 0.173, top: 0.686, width: 0.159, height: 0.088),
        PhotoBox(left: 0.265, top: 0.755, width: 0.196, height: 0.082)
    ]
    /// Bücher und Pullover am Boden: so viel, wie in einen Block passt.
    private static let block = PhotoBox(left: 0.17, top: 0.68, width: 0.3, height: 0.16)

    private var photo: UIImage? { Demo.image(.cornerBefore) }

    @ViewBuilder private var slice: some View {
        if let photo { PhotoSlice(image: photo).frame(width: 72) }
    }

    private var fourThings: some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) { thing(0); thing(1) }
            HStack(spacing: 2) { thing(2); thing(3) }
        }
    }

    private func thing(_ index: Int) -> some View {
        ItemThumb(image: photo, box: Self.things[index], side: 35, corner: 0)
    }

    /// Dieselbe Ecke, der Boden ist schon aufgeräumt.
    private var doneCorner: some View {
        slice
            .overlay { if let photo, let tidy = Demo.floorDone { TidySlice(before: photo, tidy: tidy) } }
            .overlay(alignment: .bottom) {
                DoneMark().padding(.bottom, 6)
            }
    }

    private func step<Picture: View>(_ title: String, _ detail: String, @ViewBuilder picture: () -> Picture) -> some View {
        let shape = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 16))
        return shape {
            picture().accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                Text(detail).font(.subheadline).foregroundStyle(Style.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
