import SwiftUI
import UIKit
import PhotoCore

// Echte Papiere: die geteilte Seite mit der Fundstelle in der Klammer (`FoundLine`), kleine ganze Seiten (`PageMini`) und leere
// Plätze (`PageGap`).

/// Eine Seite der Klammer: offene eckige Klammer mit runden Ecken.
struct BracketShape: Shape {
    var leading = true
    var radius: CGFloat = 6

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let r = min(radius, rect.width, rect.height / 2)
        let edge = leading ? rect.minX : rect.maxX
        let open = leading ? rect.maxX : rect.minX
        let dir: CGFloat = leading ? 1 : -1
        p.move(to: CGPoint(x: open, y: rect.minY))
        p.addLine(to: CGPoint(x: edge + dir * r, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: edge, y: rect.minY + r), control: CGPoint(x: edge, y: rect.minY))
        p.addLine(to: CGPoint(x: edge, y: rect.maxY - r))
        p.addQuadCurve(to: CGPoint(x: edge + dir * r, y: rect.maxY), control: CGPoint(x: edge, y: rect.maxY))
        p.addLine(to: CGPoint(x: open, y: rect.maxY))
        return p
    }
}

/// Schloss aus der eigenen Klammer: Ihre beiden Hälften sind geschlossen, darüber der Bügel.
struct BracketLock: View {
    var width: CGFloat = 40

    private var line: CGFloat { width * 0.1 }

    var body: some View {
        VStack(spacing: 0) {
            Shackle().stroke(Palette.mark, lineWidth: line)
                .frame(width: width * 0.5, height: width * 0.4)
            HStack(spacing: 0) {
                BracketShape(leading: true, radius: width * 0.14).stroke(Palette.mark, lineWidth: line)
                BracketShape(leading: false, radius: width * 0.14).stroke(Palette.mark, lineWidth: line)
            }
            .frame(width: width, height: width * 0.72)
        }
        .padding(line / 2)
        .accessibilityHidden(true)
    }

    private struct Shackle: Shape {
        func path(in rect: CGRect) -> Path {
            let r = rect.width / 2
            var p = Path()
            p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
            p.addArc(center: CGPoint(x: rect.midX, y: rect.minY + r), radius: r, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            return p
        }
    }
}

/// Die Klammer um eine Zeile. Der Grund hat denselben Eckradius, damit in den Ecken nichts Dunkles durchscheint.
struct LensCard: ViewModifier {
    enum Size { case normal, small }
    var size: Size = .normal
    /// Zu = um die Zeile gelegt; offen steht sie links und rechts daneben.
    var closed = true
    /// Liegt auf einem Papier. Dann bleibt der Streifen auch im Dunkeln hell (`onPaper`) und wirft dort keinen Schatten.
    var hasShadow = true
    @Environment(\.colorScheme) private var scheme

    private var radius: CGFloat { size == .small ? 5 : 6 }
    private var stroke: CGFloat { size == .small ? 2.25 : 3 }
    private var arm: CGFloat { size == .small ? 7 : 11 }

    func body(content: Content) -> some View {
        let isDark = scheme == .dark
        let shape = RoundedRectangle(cornerRadius: radius, style: .circular)
        content
            .background {
                // Frei stehend im Dunkeln dunkelviolett; die Schrift darauf ist hell (`LensInk`).
                shape.fill(Palette.tint)
                .shadow(color: isDark || !hasShadow ? .clear : Color(red: 60 / 255, green: 30 / 255, blue: 90 / 255).opacity(0.17), radius: 11, y: 8)
            }
            .overlay {
                HStack(spacing: 0) {
                    BracketShape(leading: true, radius: radius).stroke(Palette.mark, lineWidth: stroke).frame(width: arm)
                    Spacer(minLength: 0)
                    BracketShape(leading: false, radius: radius).stroke(Palette.mark, lineWidth: stroke).frame(width: arm)
                }
                .padding(.horizontal, closed ? 0 : -16)
                .opacity(closed ? 1 : 0)
                .accessibilityHidden(true)
            }
    }
}

/// Der Ausschnitt in der Klammer: im Hellen gedruckt auf Hellviolett, im Dunkeln helle Schrift auf Dunkelviolett.
private struct LensInk: ViewModifier {
    /// Dunkle Schrift auf hellem Papier.
    let isLight: Bool
    @Environment(\.colorScheme) private var scheme

    @ViewBuilder func body(content: Content) -> some View {
        if scheme != .dark {
            content.blendMode(.multiply)
        } else if isLight {
            content.colorInvert().grayscale(1).blendMode(.screen)
        } else {
            content.grayscale(1).blendMode(.screen)
        }
    }
}

extension View {
    func lensCard(_ size: LensCard.Size = .normal, closed: Bool = true, hasShadow: Bool = true) -> some View {
        modifier(LensCard(size: size, closed: closed, hasShadow: hasShadow))
    }

    /// Papier ist auch im Dunkeln hell. Was darauf liegt, sieht deshalb immer aus wie im Hellen: Ein dunkler Streifen wirkte dort wie geschwärzt.
    func onPaper() -> some View { environment(\.colorScheme, .light) }

    /// Läuft unten auf dieser Höhe weich aus; Schatten und Rand oben und an den Seiten bleiben.
    func fadesOut(_ height: CGFloat) -> some View {
        mask {
            VStack(spacing: 0) {
                Color.black
                if height > 0 { LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: height) }
            }
            .padding(.horizontal, -20).padding(.top, -20).padding(.bottom, height > 0 ? 0 : -20)
        }
    }

    /// Ein Blatt Papier: feiner Rand und weicher Schatten; im Dunkeln etwas gedämpft und ohne Schatten.
    func paperSheet(_ radius: CGFloat, isMini: Bool = false, dims: Bool = true) -> some View {
        modifier(PaperLook(radius: radius, isMini: isMini, dims: dims))
    }
}

enum Paper {
    /// Höhe zu Breite von DIN A4.
    static let ratio: CGFloat = 842.0 / 595.0
}

private struct PaperLook: ViewModifier {
    let radius: CGFloat
    let isMini: Bool
    /// `false`, wenn das Bild schon für das Dunkle gezeichnet ist (Fundstelle heller als das Papier darum).
    let dims: Bool
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let isDark = scheme == .dark
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .clipShape(shape)
            .overlay(shape.stroke(Color.black.opacity(isDark ? 0 : isMini ? 0.16 : 0.1), lineWidth: isMini ? 0.75 : 0.5))
            .brightness(isDark && dims ? -0.07 : 0)
            .shadow(color: .black.opacity(isDark ? 0 : isMini ? 0.08 : 0.06), radius: isMini ? 1.5 : 7, y: isMini ? 1 : 4)
    }
}

/// Maße der geteilten Seite: was über und unter der Klammer zu sehen ist (Papierpunkte) und wie groß die Klammer wird. Ohne
/// Oberfläche, damit es sich prüfen lässt.
struct FoundLayout: Equatable {
    enum Frame: Equatable {
        /// Zwei Zeilen davor, eine danach (Start).
        case tight
        /// Vom Briefkopf bis kurz unter die Fundstelle, höchstens so hoch (Ablegen).
        case top(CGFloat)
        /// Nur die Klammer mit der Zeile, ohne Papier darum („Fristen“).
        case line
        /// Ganze Seite, die Klammer breiter als das Papier.
        case page(lens: CGFloat)
    }

    /// So viel darf ein Papier mit `.top` höher werden, damit der Briefkopf ganz bleibt. Mehr nie: Die Ablegen-Seite hält genau
    /// diesen Platz von Anfang an frei.
    static let slack: CGFloat = 28

    var scale: CGFloat
    var from: CGFloat
    var to: CGFloat
    var cutTop: CGFloat
    var cutBottom: CGFloat
    var lens: CGSize
    var air: CGFloat
    /// So groß steht die Fundstelle in der Klammer.
    var line: CGSize

    var upper: CGFloat { max(0, cutTop - from) * scale }
    var lower: CGFloat { max(0, to - cutBottom) * scale }
    var gap: CGFloat { lens.height + 2 * air }
    var height: CGFloat { upper + gap + lower }

    static func make(_ sheet: SheetGeometry, line pixels: CGSize, rows: Int, frame: Frame, width: CGFloat, minLens: CGFloat = 48) -> FoundLayout {
        let scale = width / SheetGeometry.width
        var lensWidth = width + 16
        if case .page(let wide) = frame { lensWidth = wide }
        let isSmall = lensWidth < 240
        let pad: CGFloat = isSmall ? 11 : 22, air: CGFloat = isSmall ? 3 : 7
        // Die Zeile füllt die Klammer, aber nie größer als rund 26 Punkt Schrift.
        let tallest = CGFloat(max(rows, 1)) * 36
        let ratio = pixels.height / max(pixels.width, 1)
        var line = CGSize(width: lensWidth - 2 * pad, height: (lensWidth - 2 * pad) * ratio)
        if line.height > tallest { line = CGSize(width: tallest / ratio, height: tallest) }
        let lens = CGSize(width: lensWidth, height: max(isSmall ? 25 : minLens, line.height + (isSmall ? 6 : 14)))
        var from: CGFloat = 0, to = sheet.height
        switch frame {
        case .page: break
        case .line:
            from = sheet.cutTop
            to = sheet.cutBottom
        case .tight:
            from = sheet.belowHead(sheet.airy(max(0, sheet.line.minY - 56)))
            to = sheet.airy(min(sheet.height, sheet.cutBottom + 26))
        case .top(let limit):
            let taken = lens.height + 2 * air
            let free = max(0, limit - taken) / max(scale, 0.01), most = max(0, limit + slack - taken) / max(scale, 0.01)
            // Der Briefkopf ist ganz zu sehen oder gar nicht: Wo es passt, beginnt der Ausschnitt am Blattrand, sonst erst unter ihm.
            from = sheet.belowHead(sheet.airy(max(0, sheet.cutTop - max(0, free - 27))))
            if sheet.cutTop + 12 <= most { from = 0 }
            to = sheet.airy(min(sheet.height, sheet.cutBottom + max(12, free - (sheet.cutTop - from))))
            let last = sheet.cutBottom + max(0, most - (sheet.cutTop - from))
            if to > last { to = sheet.lastBlank(from: sheet.cutBottom, through: last) }
        }
        return FoundLayout(scale: scale, from: min(from, sheet.cutTop), to: max(to, sheet.cutBottom), cutTop: sheet.cutTop, cutBottom: sheet.cutBottom,
                           lens: lens, air: air, line: line)
    }
}

/// Erkennungszeichen der App: Das echte Papier öffnet sich an der Fundstelle, sie steht vergrößert in der violetten Klammer.
/// Nichts wird verdeckt. Bei sehr großer Schrift steht die Stelle als Text in derselben Klammer; lässt sie sich im Bild nicht
/// finden, auch.
struct FoundLine: View {
    let source: PaperSource
    let quote: String
    var page = 1
    var frame: FoundLayout.Frame = .tight
    let width: CGFloat
    /// Lesarten des Namens: Ihre unsicheren Buchstaben werden im Bild gesucht und genau dort unterstrichen (Namensfrage).
    var readings: [LineInk.Reading] = []
    var minLens: CGFloat = 48
    /// Läuft unten weich aus statt mit einer Kante (Ablegen).
    var fades = false
    /// Auch bei sehr großer Schrift das Bild zeigen, dann nur die Klammer ohne Seite.
    var keepsImage = false
    /// Das Papier, solange die Stelle gesucht wird; ohne Angabe wird es selbst geladen (`paper`).
    var waiting: UIImage?
    /// Meldet, ob die Stelle im Bild liegt, unmittelbar bevor sie erscheint.
    var onLocated: ((Bool) -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    @State private var paper: UIImage?
    @State private var found: QuoteLocator.Found?
    @State private var missing = false
    @State private var open = false
    @State private var mark: CGRect?

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Group {
            if isLarge && !keepsImage || missing {
                fallback
            } else if let found {
                if isLarge { lensOnly(found) } else if frame == .line { strip(found) } else { split(found) }
            } else if !isLarge, let image = placeholder {
                switch frame {
                case .page:
                    // Die ganze Seite, an der sich gleich die Fundstelle öffnet: nie ein leeres Blatt.
                    Image(uiImage: image).resizable().interpolation(.high).aspectRatio(contentMode: .fit)
                        .frame(width: width, height: width * Paper.ratio)
                        .background(Color.white)
                        .paperSheet(sheetRadius)
                        .frame(height: waitingHeight, alignment: .top)
                default:
                    PageTop(image: image, height: waitingHeight, width: width).frame(height: waitingHeight, alignment: .top)
                }
            } else {
                (frame == .line ? Palette.tint : Color.white).frame(width: width, height: waitingHeight).paperSheet(sheetRadius)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("found.spoken", quote))
        .task(id: "\(source.key)|\(page)|\(quote)|\(isLarge)") { await ShotSignal.during { await load() } }
    }

    /// Solange die Stelle gesucht wird, ist schon das Papier zu sehen. Die frei stehende Zeile zeigt keins.
    private var placeholder: UIImage? {
        if frame == .line { return nil }
        return waiting ?? paper ?? (page == 1 ? PageThumbs.known(source, pixels: Self.paperPixels) : nil)
    }

    private static let paperPixels: CGFloat = 760

    @ViewBuilder private var fallback: some View {
        if case .page = frame, !isLarge, case .file(let url) = source {
            VStack(spacing: 14) {
                PageMini(url: url, width: width, radius: sheetRadius)
                if !isSmall { QuoteText(text: quote) }
            }
        } else {
            QuoteText(text: quote)
        }
    }

    /// In der Mappe: kleine Seite mit kleiner Klammer.
    private var isSmall: Bool {
        if case .page(let lens) = frame { return lens < 240 }
        return false
    }

    private var sheetRadius: CGFloat {
        switch frame {
        case .page: return isSmall ? 5 : 6
        case .line: return 6
        case .top: return 8
        case .tight: return 14
        }
    }

    /// Solange die Stelle gesucht wird, steht schon ein leeres Blatt in etwa dieser Höhe da.
    private var waitingHeight: CGFloat {
        if isLarge { return 72 }
        switch frame {
        case .tight: return 118
        case .line: return minLens
        case .top(let limit): return limit
        case .page: return width * Paper.ratio + (isSmall ? 24 : 62)
        }
    }

    private func split(_ found: QuoteLocator.Found) -> some View {
        let l = FoundLayout.make(found.sheet, line: found.line.size, rows: found.rows, frame: frame, width: width, minLens: minLens)
        return ZStack(alignment: .top) {
            VStack(spacing: 0) {
                piece(found, l, from: l.from, to: l.cutTop)
                Color.white.frame(width: width, height: open ? l.gap : 0)
                piece(found, l, from: l.cutBottom, to: l.to)
            }
            .background(Color.white)
            .paperSheet(sheetRadius)
            .fadesOut(fades ? min(38, l.lower) : 0)
            lens(found, l.line)
                .frame(width: l.lens.width, height: l.lens.height)
                .lensCard(l.lens.width < 240 ? .small : .normal, closed: open, hasShadow: scheme != .dark)
                .onPaper()
                .opacity(open ? 1 : 0)
                .offset(y: l.upper + l.air)
        }
        .frame(width: width, height: l.height, alignment: .top)
    }

    /// Nur die Zeile in der Klammer.
    private func strip(_ found: QuoteLocator.Found) -> some View {
        let l = FoundLayout.make(found.sheet, line: found.line.size, rows: found.rows, frame: frame, width: width, minLens: minLens)
        return lens(found, l.line)
            .frame(width: l.lens.width, height: l.lens.height)
            .lensCard(closed: open)
            .frame(width: width, height: l.lens.height)
    }

    private func piece(_ found: QuoteLocator.Found, _ l: FoundLayout, from: CGFloat, to: CGFloat) -> some View {
        Image(uiImage: found.page).resizable().interpolation(.high)
            .frame(width: width, height: found.sheet.height * l.scale)
            .offset(y: -from * l.scale)
            .frame(width: width, height: max(0, to - from) * l.scale, alignment: .top)
            .clipped()
    }

    /// Nur die Klammer mit dem Ausschnitt des Namens (Namensfrage bei sehr großer Schrift).
    private func lensOnly(_ found: QuoteLocator.Found) -> some View {
        let ratio = found.line.size.height / max(found.line.size.width, 1)
        let size = CGSize(width: width - 36, height: (width - 36) * ratio)
        return lens(found, size)
            .frame(width: width, height: max(72, size.height + 20))
            .lensCard(closed: open)
    }

    private func lens(_ found: QuoteLocator.Found, _ size: CGSize) -> some View {
        Image(uiImage: found.line).resizable().interpolation(.high)
            .frame(width: size.width, height: size.height)
            .modifier(LensInk(isLight: found.isLight))
            .overlay(alignment: .topLeading) {
                if let mark {
                    Capsule().fill(Palette.mark)
                        .frame(width: max(8, mark.width * size.width), height: 2.5)
                        .offset(x: mark.minX * size.width, y: mark.maxY * size.height + 2)
                }
            }
    }

    private func load() async {
        guard !isLarge || keepsImage else { return }
        if !isLarge, frame != .line, page == 1, waiting == nil, found == nil {
            paper = await PageThumbs.page(for: source, pixels: Self.paperPixels)
        }
        let hit = await QuoteLocator.find(source, quote: quote, page: page)
        var letters: CGRect?
        if let hit, hit.rows == 1, !readings.isEmpty {
            let picture = hit.line, readings = self.readings
            letters = await Task.detached(priority: .userInitiated) { () -> CGRect? in
                LineInk(picture, area: CGRect(x: 0, y: 0, width: 1, height: 1))?.mark(readings)
            }.value
        }
        guard !Task.isCancelled else { return }
        onLocated?(hit != nil)
        mark = letters
        found = hit
        missing = hit == nil
        guard hit != nil, !open else { return }
        if reduceMotion { open = true } else { withAnimation(.easeOut(duration: 0.3)) { open = true } }
    }
}

/// Die Fundstelle als Text in der Klammer.
struct QuoteText: View {
    let text: String

    var body: some View {
        Text(text).font(Typo.fitting(text, 15, .medium, .subheadline, inset: 84)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 18).padding(.vertical, 12)
            .lensCard()
            // So breit wie die Klammer um den Ausschnitt (`FoundLayout`).
            .padding(.horizontal, -8)
    }
}

/// Ganze erste Seite, nie beschnitten. Klein (unter 100) steht ein Ausweis als Karte da, ohne den weißen Bogen, auf dem er winzig wäre.
struct PageMini: View {
    let source: PaperSource
    let width: CGFloat
    var radius: CGFloat = 2.5
    /// Mehrere Seiten: Dann bleibt der Bogen, denn dahinter schauen weitere hervor.
    var isStack = false
    /// Steht da, bis die Seite gezeichnet ist.
    var waiting: UIImage?
    @State private var image: UIImage?

    init(source: PaperSource, width: CGFloat, radius: CGFloat = 2.5, isStack: Bool = false, waiting: UIImage? = nil) {
        self.waiting = waiting
        self.source = source
        self.width = width
        self.radius = radius
        self.isStack = isStack
    }

    init(url: URL, width: CGFloat, radius: CGFloat = 2.5, isStack: Bool = false, waiting: UIImage? = nil) {
        self.init(source: .file(url), width: width, radius: radius, isStack: isStack, waiting: waiting)
    }

    private var showsCard: Bool { width < 100 && !isStack }
    private var pixels: CGFloat { width > 60 ? 760 : 360 }
    /// Schon gezeichnete Seiten stehen sofort da, ohne einen Moment leeres Papier.
    private var shown: UIImage? { image ?? PageThumbs.known(source, pixels: pixels, isCard: showsCard) ?? waiting }

    /// Höhe des Papiers: eine Seite A4, eine Karte so flach, wie sie ist.
    private var sheetHeight: CGFloat {
        guard showsCard, let size = shown?.size, size.width > size.height else { return width * Paper.ratio }
        return width * size.height / size.width
    }

    var body: some View {
        ZStack {
            Color.white
            if let shown {
                Image(uiImage: shown).resizable().interpolation(.high).aspectRatio(contentMode: .fit)
            }
        }
        .frame(width: width, height: sheetHeight)
        .paperSheet(radius, isMini: width < 200)
        .frame(width: width, height: width * Paper.ratio)
        .accessibilityHidden(true)
        .task(id: source.key) {
            await ShotSignal.during { image = await PageThumbs.page(for: source, pixels: pixels, isCard: showsCard) }
        }
    }
}

/// Vorschau eines Papiers im Querformat: sein Merkmal groß, also Passfoto oder farbiges Firmenzeichen (`PaperFeature`). Mit `quote` das Papier um die
/// Fundstelle, sie selbst vergrößert in der Klammer („Fristen“).
struct PaperPreview: View {
    let url: URL
    let width: CGFloat
    var radius: CGFloat = 6
    var quote: String?
    var page = 1
    @Environment(\.colorScheme) private var scheme
    @State private var image: UIImage?
    /// Zeigt das Bild schon die Fundstelle? Sie ist für das Dunkle eigens gezeichnet.
    @State private var isSpot = false

    var body: some View {
        ZStack {
            Color.white
            if let image { Image(uiImage: image).resizable().interpolation(.high) }
        }
        .frame(width: width, height: width * PaperHead.ratio)
        .paperSheet(radius, isMini: true, dims: !isSpot)
        .accessibilityHidden(true)
        .task(id: "\(url.path)|\(page)|\(quote ?? "")|\(scheme == .dark)") {
            await ShotSignal.during {
                if let quote {
                    await PageThumbs.preview(for: url, quote: quote, page: page, isDark: scheme == .dark, isEmpty: image == nil) {
                        image = $0
                        isSpot = $1
                    }
                } else {
                    image = await PageThumbs.head(for: url)
                }
            }
        }
    }
}

/// Vorschau einer Mappe in der neuen Gestaltung von „Akte“: der obere Ausschnitt der echten Seite (`TileFace`), flach und ohne Schatten.
/// Ohne Papier oder ohne lesbares Bild überall dasselbe Zeichen.
struct PaperTile: View {
    /// `nil`: In der Mappe liegt noch nichts.
    let url: URL?
    let width: CGFloat
    @Environment(\.colorScheme) private var scheme
    @State private var image: UIImage?
    @State private var isUnreadable = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        ZStack {
            Palette.surface
            if let image {
                Image(uiImage: image).resizable().interpolation(.high).brightness(scheme == .dark ? -0.07 : 0)
            } else if url == nil || isUnreadable {
                GlyphView(glyph: .shelf, size: 26, weight: 1.6).foregroundStyle(Palette.sub)
            }
        }
        .frame(width: width, height: width * TileFace.ratio)
        .clipShape(shape)
        .overlay(shape.strokeBorder(Palette.hair, lineWidth: 1))
        .accessibilityHidden(true)
        .task(id: url) {
            guard let url else {
                image = nil
                return
            }
            await ShotSignal.during {
                let found = await PageThumbs.tile(for: url)
                image = found
                isUnreadable = found == nil
            }
        }
    }
}

/// Aufgefächerte Papiere der Bezahlseite: vorn das neueste mit Fundstelle in der Klammer, dahinter höchstens zwei je Seite. Unten läuft
/// der Fächer weich aus.
struct PaperFan: View {
    struct Front {
        let source: PaperSource
        var quote: String?
    }

    let front: Front
    /// Von innen nach außen, abwechselnd rechts und links.
    let others: [PaperSource]
    var sheet: CGFloat = 150
    let height: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isOpen = false

    var body: some View {
        // Gedreht wird um einen Punkt weit unter dem Papier, damit der Fächer wie in einer Hand liegt.
        let anchor = UnitPoint(x: 0.5, y: 2)
        ZStack(alignment: .top) {
            ForEach(Array(others.enumerated().reversed()), id: \.offset) { i, source in
                PageMini(source: source, width: sheet, radius: 5)
                    .rotationEffect(.degrees(isOpen ? Self.angle(i) : 0), anchor: anchor)
                    .padding(.top, 14)
            }
            Group {
                if let quote = front.quote {
                    FoundLine(source: front.source, quote: quote, frame: .page(lens: sheet + 32), width: sheet)
                } else {
                    PageMini(source: front.source, width: sheet, radius: 5)
                }
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height, alignment: .top)
        .mask {
            LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.8), .init(color: .clear, location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .padding(.horizontal, -20)
        }
        .accessibilityHidden(true)
        .onAppear {
            if reduceMotion { isOpen = true } else { withAnimation(.easeOut(duration: 0.5)) { isOpen = true } }
        }
    }

    /// 7,5° und 15°, abwechselnd nach rechts und links.
    static func angle(_ i: Int) -> Double { (i % 2 == 0 ? 7.5 : -7.5) * Double(i / 2 + 1) }
}

/// Leerer Platz für ein Papier: gestrichelt, ohne Zeichen.
struct PageGap: View {
    let width: CGFloat
    var radius: CGFloat = 3

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(Palette.empty, style: StrokeStyle(lineWidth: width < 25 ? 1 : 1.25, dash: width < 25 ? [2.5, 2] : [3.5, 3]))
            .frame(width: width, height: width * Paper.ratio)
            .accessibilityHidden(true)
    }
}

/// Ein Name, in dem die unsicheren Buchstaben violett unterstrichen sind. Bricht zwischen Wörtern um, nie in ihnen.
struct MarkedName: View {
    let name: String
    let mark: Range<Int>?
    var size: CGFloat = 19
    var weight: Font.Weight = .medium
    /// Was neben dem Namen schon belegt ist, samt Rändern der Seite.
    var inset: CGFloat = 130

    private struct Word: Identifiable {
        let id: Int
        let before: String, marked: String, after: String
    }

    private var words: [Word] {
        var out: [Word] = [], at = 0
        for part in name.components(separatedBy: " ") {
            let letters = Array(part)
            let whole = 0..<letters.count
            let hit = mark.map { ($0.lowerBound - at)..<($0.upperBound - at) }?.clamped(to: whole) ?? 0..<0
            out.append(Word(id: at, before: String(letters[0..<hit.lowerBound]), marked: String(letters[hit]),
                            after: String(letters[hit.upperBound...])))
            at += letters.count + 1
        }
        return out
    }

    var body: some View {
        let font = Typo.fitting(name, size, weight, inset: inset)
        FlowRow(spacing: 6) {
            ForEach(words) { word in
                HStack(spacing: 0) {
                    Text(word.before)
                    if !word.marked.isEmpty {
                        Text(word.marked).overlay(alignment: .bottom) {
                            Rectangle().fill(Palette.mark).frame(height: 3).offset(y: 2)
                        }
                    }
                    Text(word.after)
                }
                .font(font).foregroundStyle(Palette.ink)
                .fixedSize()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
    }
}
