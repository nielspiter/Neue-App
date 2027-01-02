import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`): Seiten, die randlos mit einem Foto bis unter die Uhr beginnen.

/// Platzrechnung (getestet): Das Foto bekommt, was der Text darunter übrig lässt.
struct LeadScreen: Equatable {
    /// Was oben steht: ein Foto nah auf den Mund, der Vergleich (zwei nahe untereinander), zwei mit breitem Blatt untereinander
    /// oder eines mit breitem Blatt.
    enum Kind { case single, pair, stacked, paper }

    let width: CGFloat
    /// Streifen hinter Uhr und Insel.
    let clock: CGFloat
    /// Vom oberen Bildschirmrand bis zum festen Knopf.
    let viewport: CGFloat
    var isLarge = false

    /// iPhone SE; bei größter Schrift fehlt der feste Knopf, der Ausschnitt ist dann höher.
    var isSmall: Bool { viewport > 0 && viewport < (isLarge ? 660 : 540) }
    /// Sehr hohe iPhones: etwas mehr Luft und eine höhere Leiste statt einer leeren Fläche unten.
    var isTall: Bool { !isLarge && viewport > 720 }

    /// Weiß zwischen zwei Fotos: Kante an Kante, aber klar zwei Fotos.
    static let gap: CGFloat = 2

    /// Höher zeigte ein Foto nur mehr Kinn, oder es müsste so vergrößert werden, dass Mundwinkel oder Blatt fehlen.
    func most(_ kind: Kind) -> CGFloat {
        switch kind {
        case .single: return width * 0.94
        case .pair: return clock + width * 1.12 + Self.gap
        case .stacked: return max(width * 1.41 - clock + Self.gap, 0)
        case .paper: return width * 0.78
        }
    }

    /// Beim Vergleich bleibt die ganze Zahnreihe über dem Schild zu sehen.
    func least(_ kind: Kind) -> CGFloat {
        switch kind {
        case .single, .paper: return min(clock + width * 0.34, most(kind))
        case .pair: return min(clock + width * 0.6 + Self.gap, most(kind))
        case .stacked: return min(clock + width * 0.5, most(kind))
        }
    }

    /// Größte Schrift: Datum und Stufe stehen unter jedem der zwei Fotos, die Höhe folgt dem Text.
    func isNatural(_ kind: Kind) -> Bool { isLarge && (kind == .pair || kind == .stacked) }

    /// Höhe des Fotos samt Streifen hinter der Uhr.
    /// - Parameter rest: gemessene Höhe des Textes darunter.
    /// - Parameter more: Höhe der Zeile zum Zahnarzt. Würde das Foto dafür zu klein, beginnt sie unter dem ersten Ausschnitt.
    func photo(_ kind: Kind, rest: CGFloat, more: CGFloat = 0) -> CGFloat {
        guard width > 0 else { return 0 }
        if isLarge {
            switch kind {
            case .single, .paper: return clock + (isSmall ? 84 : 120)
            case .pair, .stacked: return clock + 2 * (isSmall ? 88 : 110) + Self.gap
            }
        }
        let withMore: CGFloat = viewport - rest - more
        let free: CGFloat = withMore >= least(kind) ? withMore : viewport - rest
        return min(max(free, least(kind)), most(kind)).rounded(.down)
    }

    /// Zwei Fotos untereinander: das obere reicht zusätzlich hinter die Uhr, zu sehen ist von beiden gleich viel.
    func stacked(_ height: CGFloat) -> (top: CGFloat, bottom: CGFloat) {
        let each: CGFloat = max((height - clock - Self.gap) / 2, 0)
        return (clock + each, each)
    }

    /// Grobe Höhe des Textes, bis er gemessen ist.
    func usualRest(_ kind: Kind) -> CGFloat {
        if kind == .pair { return isSmall ? 206 : 236 }
        return isSmall ? 236 : 288
    }
}

/// Was das Foto über seinen Platz wissen muss.
struct LeadSlot {
    let screen: LeadScreen
    let height: CGFloat
    /// Das Foto liegt gerade hinter der Uhr (nicht weggerollt).
    let isUnderClock: Bool
}

/// Seite mit einem Foto ganz oben. `main` steht direkt darunter; `row` und `more` beginnen erst unter dem ersten Ausschnitt, wenn sie nicht
/// mehr ganz hineinpassen.
struct PhotoLeadPage<Photo: View, Main: View, Row: View, More: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let kind: LeadScreen.Kind
    @ViewBuilder let photo: (LeadSlot) -> Photo
    @ViewBuilder let main: (LeadScreen) -> Main
    @ViewBuilder let row: (LeadScreen) -> Row
    @ViewBuilder let more: (LeadScreen) -> More
    @State private var mainHeight: CGFloat = 0
    @State private var rowHeight: CGFloat = 0
    @State private var moreHeight: CGFloat = 0
    @State private var isPhotoUp = true

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ZStack(alignment: .top) {
            GeometryReader { geo in
                scroll(LeadScreen(width: geo.size.width, clock: geo.safeAreaInsets.top,
                                  viewport: geo.size.height + geo.safeAreaInsets.top, isLarge: isLarge))
            }
            if !isPhotoUp { StatusCover() }
            if isLarge { HomeCover() }
        }
        .background(Smile.page.ignoresSafeArea())
    }

    private func scroll(_ screen: LeadScreen) -> some View {
        ScrollView {
            WholeBlocks(viewport: screen.viewport) {
                VStack(alignment: .leading, spacing: 0) {
                    top(screen)
                    measured($mainHeight) { main(screen) }
                }
                measured($rowHeight) { row(screen) }
                measured($moreHeight) { more(screen) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .sharpTopEdge()
        .ignoresSafeArea(.container, edges: .top)
    }

    private func measured<Content: View>(_ height: Binding<CGFloat>, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) { content() }
            .frame(maxWidth: .infinity, alignment: .leading)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height.wrappedValue = $0 }
    }

    private func top(_ screen: LeadScreen) -> some View {
        let rest: CGFloat = mainHeight > 0 ? mainHeight + rowHeight : screen.usualRest(kind)
        let height: CGFloat = screen.photo(kind, rest: rest, more: moreHeight)
        let behindClock: CGFloat = screen.clock
        return photo(LeadSlot(screen: screen, height: height, isUnderClock: isPhotoUp))
            .frame(height: screen.isNatural(kind) ? nil : height)
            .frame(maxWidth: .infinity)
            // Beim Ziehen nach unten wächst das Foto, statt dass hinter der Uhr eine Lücke entsteht.
            .visualEffect { content, proxy in
                content.scaleEffect(LeadStretch.scale(proxy), anchor: .bottom)
            }
            .onGeometryChange(for: Bool.self) { $0.frame(in: .global).maxY > behindClock } action: { isPhotoUp = $0 }
    }
}

private enum LeadStretch {
    nonisolated static func scale(_ proxy: GeometryProxy) -> CGFloat {
        let pulled: CGFloat = proxy.frame(in: .global).minY
        let height: CGFloat = proxy.size.height
        return pulled > 0 && height > 0 ? 1 + pulled / height : 1
    }

    /// So weit ist das Foto hinter die Uhr gerollt.
    nonisolated static func rolled(_ proxy: GeometryProxy) -> CGFloat { max(0, -proxy.frame(in: .global).minY) }
}

/// Foto hinter Uhr und Insel: Dort wird es weich und dunkler, damit die Uhr lesbar ist und keine angeschnittene Nase ins Auge fällt.
/// Lippen und Zähne bleiben, wie sie fotografiert wurden.
struct UnderClock<Photo: View>: View {
    /// Höhe des Streifens hinter der Uhr; 0 = das Foto liegt nicht dort.
    let clock: CGFloat
    /// Oberkante der Lippen im Streifen; `nil` = nicht gefunden.
    let lipTop: CGFloat?
    /// Auf weißem Blatt braucht die Uhr einen dunkleren Grund als auf Haut.
    let shade: Double
    @ViewBuilder let photo: Photo

    /// So weit läuft der Übergang unter der Uhr aus, nie bis auf die Lippen (getestet).
    nonisolated static func fade(clock: CGFloat, lipTop: CGFloat?) -> CGFloat {
        guard let lipTop else { return 18 }
        return min(max(lipTop - clock - 4, 0), 18)
    }

    var body: some View {
        if clock > 0 {
            let fade: CGFloat = Self.fade(clock: clock, lipTop: lipTop)
            ZStack(alignment: .top) {
                photo
                photo.clipped().blur(radius: 14, opaque: true)
                    .mask(alignment: .top) { band(solid: clock * 0.7, soft: clock * 0.3 + fade) }
                band(solid: clock * 0.5, soft: clock * 0.5 + fade)
                    .opacity(shade)
                    .visualEffect { content, proxy in content.offset(y: LeadStretch.rolled(proxy)) }
            }
            .allowsHitTesting(false)
        } else {
            photo
        }
    }

    private func band(solid: CGFloat, soft: CGFloat) -> some View {
        VStack(spacing: 0) {
            Color.black.frame(height: solid)
            LinearGradient(colors: [Color.black, Color.black.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: soft)
            Spacer(minLength: 0)
        }
    }
}

/// Ausschnitt eines Fotos in der neuen Gestaltung.
enum HeroStyle {
    /// Der Mund füllt die Breite, das Blatt fällt weg.
    case close
    /// Blatt und Mund, für weiß gegen gelb: in zwei Fotos untereinander gleich groß.
    case paper
    /// Blatt und großer Mund, ein Foto allein.
    case alone

    func share(_ look: SmileLook) -> CGFloat {
        switch self {
        case .close: return look.hasPaper ? StripCrop.heroShare : 0.9
        case .paper: return 0.74
        case .alone: return 0.82
        }
    }

    var middleX: CGFloat {
        switch self {
        case .close: return 0.5
        case .paper: return StripCrop.mouthX
        case .alone: return 0.55
        }
    }
}

/// Ein Foto in der neuen Gestaltung: randlos, der Mund mittig, das Datum als kleines Schild unten links.
struct HeroPhoto: View {
    let picture: SmilePicture?
    let height: CGFloat
    var style: HeroStyle = .close
    /// Streifen hinter der Uhr, den dieses Foto mit füllt.
    var clock: CGFloat = 0
    var label: String?
    /// Geschätzte Stufe hinter dem Datum, gestaltet wie die Spanne auf der Farbleiste.
    var stage: StageMark?
    /// Auf dem Foto liegt ein weißes Blatt: Es wird beschriftet, damit der Streifen am Rand nicht wie ein Fehler aussieht.
    var namesPaper = false

    var body: some View {
        GeometryReader { geo in
            content(geo.size)
                .overlay(alignment: .topLeading) { paperName(geo.size) }
        }
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .background(Smile.soft)
            .clipped()
            .overlay(alignment: .bottomLeading) {
                if let label { PhotoTag(text: label, stage: stage) }
            }
            .contentShape(Rectangle())
    }

    private func placed(_ picture: SmilePicture, mouth: CGRect?, strip: CGSize) -> CGRect {
        StripCrop.heroFrame(image: picture.image.size, mouth: mouth, strip: strip, clock: clock,
                            share: style.share(picture.look), middleX: style.middleX)
    }

    /// Nur, wenn das iPhone links wirklich eine helle Fläche und den Mund gefunden hat und dazwischen Platz ist.
    @ViewBuilder
    private func paperName(_ strip: CGSize) -> some View {
        if namesPaper, let picture, picture.look.hasPaper, strip.width > 0, strip.height > 0, let mouth = StripCrop.mouth(of: picture) {
            let photo: CGRect = placed(picture, mouth: mouth, strip: strip)
            if PaperName.fits(mouthLeft: photo.minX + mouth.minX * photo.width, height: strip.height - clock) {
                PaperName().padding(.top, clock + (clock > 0 ? 22 : 12))
            }
        }
    }

    @ViewBuilder
    private func content(_ strip: CGSize) -> some View {
        if let picture, strip.width > 0, strip.height > 0 {
            let mouth: CGRect? = StripCrop.mouth(of: picture)
            let frame: CGRect = placed(picture, mouth: mouth, strip: strip)
            let isSkinOnly: Bool = style == .close && mouth != nil
            UnderClock(clock: clock, lipTop: mouth.map { frame.minY + $0.minY * frame.height }, shade: isSkinOnly ? 0.45 : 0.6) {
                Color.clear.overlay(alignment: .topLeading) {
                    Image(uiImage: picture.image)
                        .resizable()
                        .frame(width: frame.width, height: frame.height)
                        .scaleEffect(x: picture.look.isMirrored ? -1 : 1, y: 1)
                        .offset(x: frame.minX, y: frame.minY)
                }
            }
            .allowsHitTesting(false)
        }
    }
}

/// Geschätzte Stufe auf einem Foto.
struct StageMark: Equatable {
    /// „Stufe 7 bis 9“
    let text: String
    /// Mitte der Spanne: ihre Farbe auf der Leiste.
    let stage: Int
    /// Genau diese Spanne ist auf der Leiste darunter eingerahmt.
    let isFramed: Bool

    init(text: String, range: ClosedRange<Int>, framed: ClosedRange<Int>) {
        self.text = text
        stage = (range.lowerBound + range.upperBound) / 2
        isFramed = range == framed
    }
}

/// Schild unten links im Foto: dunkel der Tag, dahinter die Stufe in der Farbe der Leiste. Trägt sie denselben roten Rahmen wie dort, gehören
/// beide zusammen.
struct PhotoTag: View {
    let text: String
    var stage: StageMark?
    var isCompact = false

    var body: some View {
        if let stage {
            HStack(spacing: 0) {
                part(text, color: Color.white)
                part(stage.text, color: Smile.paperInk)
                    .background(Color.shade(stage.stage))
                    .overlay { ring(stage.isFramed) }
            }
            .background(Smile.paperInk)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .padding(.horizontal, Smile.margin)
            .padding(.bottom, isCompact ? 6 : 10)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        } else {
            CornerDate(text: text, isCompact: isCompact)
        }
    }

    private func part(_ text: String, color: Color) -> some View {
        Text(text)
            .font(isCompact ? Font.footnote.weight(.semibold) : Font.subheadline.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, isCompact ? 3 : 4)
    }

    @ViewBuilder
    private func ring(_ isShown: Bool) -> some View {
        if isShown { RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Smile.accent, lineWidth: 2.5) }
    }
}

/// „Weißes Blatt“ auf dem Blatt im Foto. Das Schild selbst ist reinweiß: Daneben sieht man sofort, ob das Blatt gelb wirkt.
struct PaperName: View {
    nonisolated static let left: CGFloat = 10
    nonisolated static let width: CGFloat = 58

    /// Neben dem Mund muss Platz sein und darunter noch das Datum (getestet).
    nonisolated static func fits(mouthLeft: CGFloat, height: CGFloat) -> Bool { mouthLeft >= left + width + 4 && height >= 84 }

    var body: some View {
        Text(T("correct.paper"))
            .font(.system(size: 12, weight: .semibold))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.75)
            .foregroundStyle(Smile.paperInk)
            .padding(.horizontal, 3)
            .padding(.vertical, 3)
            .frame(width: Self.width)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Smile.paperInk.opacity(0.35), lineWidth: 1) }
            .padding(.leading, Self.left)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Zwei Fotos untereinander mit schmaler Fuge, das obere bis unter die Uhr. Bei größter Schrift stehen die Schilder als Text darunter.
struct StackedPhotos<Top: View, Bottom: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let topLabel: String
    let bottomLabel: String
    /// Stufe hinter dem Tag; die Texte oben nennen sie dann für die größte Schrift mit.
    var topTag: (text: String, stage: StageMark)?
    var bottomTag: (text: String, stage: StageMark)?
    /// Sichtbare Höhe des unteren Fotos.
    let height: CGFloat
    @ViewBuilder let top: Top
    @ViewBuilder let bottom: Bottom

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Auf dem iPhone SE ein kleineres Schild, damit es unter der Zahnreihe bleibt.
    private var isCompact: Bool { height < 150 }

    var body: some View {
        VStack(alignment: .leading, spacing: isLarge ? 6 : LeadScreen.gap) {
            top.overlay(alignment: .bottomLeading) { tag(topLabel, mark: topTag) }
            caption(topLabel)
            bottom.overlay(alignment: .bottomLeading) { tag(bottomLabel, mark: bottomTag) }
            caption(bottomLabel)
        }
    }

    @ViewBuilder
    private func tag(_ text: String, mark: (text: String, stage: StageMark)?) -> some View {
        if !isLarge { PhotoTag(text: mark?.text ?? text, stage: mark?.stage, isCompact: isCompact) }
    }

    @ViewBuilder
    private func caption(_ text: String) -> some View {
        if isLarge {
            Text(text).font(.subheadline.weight(.semibold)).foregroundStyle(Smile.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, Smile.margin)
        }
    }
}

/// Ein gespeichertes Foto in der neuen Gestaltung. Sofort steht eine kleine Vorschau da (`SmileAlbum.load`).
struct CheckHero: View {
    let check: SmileCheck
    let height: CGFloat
    var style: HeroStyle = .close
    var clock: CGFloat = 0
    /// Das Foto liegt gerade hinter der Uhr: Dann ist sie weiß.
    var isUnderClock = false
    var label: String?
    var stage: StageMark?
    var namesPaper = false
    @State private var picture: SmilePicture?

    /// Gerade gelöscht: Bis die Liste ohne das Foto dasteht, bleibt nur sein Platz.
    var body: some View {
        if check.isGone { Color.clear.frame(height: height) } else { photo }
    }

    private var shown: SmilePicture? { SmileAlbum.cached(check.id.uuidString) ?? picture }

    private var photo: some View {
        HeroPhoto(picture: shown, height: height, style: style, clock: clock, label: label, stage: stage, namesPaper: namesPaper)
            .lightClock(isUnderClock && clock > 0 && shown != nil)
            .task(id: check.id) {
                await SmileAlbum.load(check, hasPreview: true) { found in
                    // Von der Vorschau zum gefundenen Mund gleitet das Bild, statt zu springen.
                    let isFirst: Bool = picture == nil
                    withAnimation(isFirst || UIAccessibility.isReduceMotionEnabled ? nil : .smooth(duration: 0.35)) { picture = found }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(check.spokenPhoto)
    }
}
