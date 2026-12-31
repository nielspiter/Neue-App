import SwiftUI
import UIKit
import PhotoCore

/// Farbe einer Markierung in einem Buch. In „Alle 66 Bücher“ trägt das Buch dann einen Stift: Hier gibt es
/// eine Markierung, Notiz oder ein Lesezeichen.
struct BookTab: Hashable {
    /// Platz in `Bible.books`.
    let book: Int
    /// Index in `MarkColor.all`, -1 = Notiz oder Lesezeichen ohne Farbe.
    let color: Int

    /// Je Buch und Farbe ein Eintrag, in Bibel-Reihenfolge.
    static func make(_ marks: [VerseMark]) -> [BookTab] {
        var seen: Set<BookTab> = []
        for mark in marks where !mark.isEmpty {
            guard let index = Bible.order[mark.book] else { continue }
            seen.insert(BookTab(book: index, color: mark.isHighlighted ? min(mark.colorIndex, MarkColor.all.count - 1) : -1))
        }
        return seen.sorted { ($0.book, $0.color) < ($1.book, $1.color) }
    }
}

/// Ein stehendes Blatt im Buch: ein Kapitel des Tages.
struct BookLeaf: Hashable {
    enum State: String, Hashable {
        /// Gelesen (golden), jetzt dran (blau), noch offen. Die Namen sind zugleich die Endungen der Bilddateien.
        case read, now, open
    }
    let ref: ChapterRef
    let label: String
    var state: State = .open
    /// Steht das Blatt für einen ganzen Plan: dessen Kennung.
    var plan: String?

    /// Für so viele Kapitel gibt es Bilder.
    static let most = 7

    /// Die Kapitel eines Plan-Tags als Blätter. Liegt der Tag in einem Buch, reichen die Zahlen; sonst trägt das erste Blatt
    /// jedes Buchs auch dessen Kürzel.
    static func day(_ chapters: [ChapterRef], now: ChapterRef?, isRead: (ChapterRef) -> Bool) -> [BookLeaf] {
        let shown = chapters.prefix(most)
        let oneBook = Set(shown.map(\.book)).count <= 1
        var last: String?
        var result: [BookLeaf] = []
        for ref in shown {
            let isFirst = ref.book != last
            last = ref.book
            let short = Bible.book(ref.book)?.shortName ?? ref.book
            let label = oneBook || !isFirst ? "\(ref.chapter)" : "\(short) \(ref.chapter)".unbroken
            let state: State = isRead(ref) ? .read : (ref == now ? .now : .open)
            result.append(BookLeaf(ref: ref, label: label, state: state))
        }
        return result
    }
}

/// Lädt die Buchbilder aus dem App-Paket (WebP mit Transparenz, selbst gerechnet, siehe APP.md).
enum BookImage {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 18
        return cache
    }()

    /// `night`: Fassung für das dunkle Aussehen. Die großen Bilder mit Seiten und Einband liegen dafür eigens gerechnet bei
    /// (`<Name>-dunkel`), sonst entstünde an der Grenze ein heller Saum. Einfarbige Blätter, die Schrift, das Planbuch und die kleinen
    /// Planbücher werden umgerechnet (`BookPixels.toNight`).
    static func load(_ name: String, night: Bool = false) -> UIImage? {
        let key = (night ? name + "-dunkel" : name) as NSString
        if let known = cache.object(forKey: key) { return known }
        let own = night ? file(name + "-dunkel") : nil
        guard let image = own ?? file(name) else { return nil }
        let toned = night && own == nil ? BookPixels.night(name) : nil
        let ready = toned ?? image.preparingForDisplay() ?? image
        cache.setObject(ready, forKey: key)
        return ready
    }

    /// Die Datei, wie sie im App-Paket liegt.
    static func file(_ name: String) -> UIImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "webp"), let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data, scale: 3)
    }

    /// Bibeltext auf den Seiten eines großen Bildes (`buch-<name>`), je Sprache eine durchsichtige Ebene.
    static func text(_ name: String, language: String = AppLang.current) -> String { "buch-\(name)-text-\(language)" }
    /// Bibeltext auf den beiden liegenden Seiten, je Sprache eine durchsichtige Ebene (für alle Bilder mit 1 bis 7 Blättern dieselbe).
    static func pages(language: String = AppLang.current) -> String { "buch-text-\(language)" }
    static func ground(_ total: Int) -> String { "buch-\(total)-grund" }
    static func leaf(_ slot: Int, of total: Int, _ state: BookLeaf.State) -> String { "buch-\(total)-\(slot)-\(state.rawValue)" }
}

/// Rechnet auf den Bildpunkten der Buchbilder (RGBA, Farben schon mit der Deckung malgenommen).
enum BookPixels {
    static func context(_ name: String) -> CGContext? {
        guard let image = BookImage.file(name)?.cgImage, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let canvas = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                     space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        canvas.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return canvas
    }

    static func bytes(_ context: CGContext) -> UnsafeMutablePointer<UInt8>? {
        context.data?.bindMemory(to: UInt8.self, capacity: context.bytesPerRow * context.height)
    }

    static func night(_ name: String) -> UIImage? {
        guard let canvas = context(name) else { return nil }
        toNight(canvas)
        return canvas.makeImage().map { UIImage(cgImage: $0, scale: 3, orientation: .up) }
    }

    static func toNight(_ context: CGContext) {
        guard let p = bytes(context) else { return }
        for y in 0..<context.height {
            var i = y * context.bytesPerRow
            for _ in 0..<context.width {
                let alpha = Int(p[i + 3])
                if alpha > 0 {
                    let c = nightColor(Int(p[i]), Int(p[i + 1]), Int(p[i + 2]), alpha: alpha)
                    p[i] = UInt8(c.red)
                    p[i + 1] = UInt8(c.green)
                    p[i + 2] = UInt8(c.blue)
                }
                i += 4
            }
        }
    }

    /// Einband, Bändchen und das Blatt „jetzt dran“ werden heller (mindestens 3:1 auf dem dunklen Grund), weiße Seiten zehn Prozent
    /// ruhiger, Gold bleibt, wie es ist.
    static func nightColor(_ r: Int, _ g: Int, _ b: Int, alpha: Int = 255) -> (red: Int, green: Int, blue: Int) {
        // Wie blau und wie golden der Bildpunkt ist, 0 bis 256, unabhängig von seiner Deckung.
        let toBlue: Int = (b - max(r, g)) * 255 / alpha
        let toGold: Int = (r - b) * 255 / alpha
        let blueness: Int = min(256, max(0, (toBlue - 16) * 256 / 36))
        let goldness: Int = min(256, max(0, (toGold - 20) * 256 / 40))
        // 230/256 sind 90 Prozent.
        let keep: Int = 230 + 26 * max(blueness, goldness) / 256
        func tone(_ value: Int, _ lift: Int) -> Int {
            let base: Int = value * keep / 256
            let plus: Int = lift * blueness * alpha / 65280
            return min(alpha, base + plus)
        }
        return (red: tone(r, 46), green: tone(g, 45), blue: tone(b, 58))
    }
}

/// Wo die Spitzen der stehenden Blätter im Bild liegen (393 × 330 pt, aus derselben Rechnung wie die Bilder), und wo ihre Zahlen stehen.
enum BookTips {
    struct Tip {
        let front: CGPoint
        let back: CGPoint

        init(_ frontX: Double, _ frontY: Double, _ backX: Double, _ backY: Double) {
            front = CGPoint(x: frontX, y: frontY)
            back = CGPoint(x: backX, y: backY)
        }
    }

    static let size = CGSize(width: 393, height: 330)

    /// Je Anzahl der Kapitel (1 bis 7) die Blätter von links nach rechts.
    static let all: [[Tip]] = [
        [Tip(254.3, 122.0, 151.6, 49.1)],
        [Tip(161.2, 191.9, 69.0, 114.1), Tip(335.2, 141.8, 230.8, 72.9)],
        [Tip(161.2, 191.9, 69.0, 114.1), Tip(254.3, 122.0, 151.6, 49.1), Tip(335.2, 141.8, 230.8, 72.9)],
        [Tip(161.2, 191.9, 69.0, 114.1), Tip(219.7, 136.5, 119.1, 62.2), Tip(287.2, 118.6, 183.5, 47.0),
         Tip(335.2, 141.8, 230.8, 72.9)],
        [Tip(161.2, 191.9, 69.0, 114.1), Tip(203.0, 147.6, 104.0, 72.5), Tip(254.3, 122.0, 151.6, 49.1),
         Tip(301.9, 120.9, 197.9, 50.1), Tip(335.2, 141.8, 230.8, 72.9)],
        [Tip(161.2, 191.9, 69.0, 114.1), Tip(193.5, 155.3, 95.6, 79.8), Tip(233.5, 129.5, 131.9, 55.7),
         Tip(274.5, 118.6, 171.1, 46.5), Tip(309.9, 123.5, 205.8, 53.2), Tip(335.2, 141.8, 230.8, 72.9)],
        [Tip(161.2, 191.9, 69.0, 114.1), Tip(187.4, 160.8, 90.3, 84.9), Tip(219.7, 136.5, 119.1, 62.2),
         Tip(254.3, 122.0, 151.6, 49.1), Tip(287.2, 118.6, 183.5, 47.0), Tip(314.9, 125.7, 210.8, 55.6),
         Tip(335.2, 141.8, 230.8, 72.9)]
    ]

    /// Mitte der Zahl: über der hinteren Ecke, beim letzten Blatt über der vorderen, damit sie frei steht.
    static func label(_ slot: Int, of total: Int, isNow: Bool = false) -> CGPoint {
        guard all.indices.contains(total - 1), all[total - 1].indices.contains(slot) else { return .zero }
        let tip = all[total - 1][slot]
        let isLast = total > 1 && slot == total - 1
        let place: CGFloat = total > 1 ? CGFloat(slot) / CGFloat(total - 1) * 2 - 1 : 0
        let corner = isLast ? tip.front : tip.back
        let lift: CGFloat = isLast || isNow ? 21 : 17
        return CGPoint(x: corner.x + place * 5, y: corner.y - lift)
    }

    /// Steht ein Blatt für einen ganzen Plan („30 Tage“), beginnt seine Beschriftung immer gleich weit links von der hinteren Ecke und
    /// endet gleich hoch darüber. So sitzen alle gleich zu ihrem Blatt und bleiben auf der Buchseite.
    static let planShift: CGFloat = 20
    static let planLift: CGFloat = 8
    static let planBox = CGSize(width: 110, height: 44)

    /// Mitte des Felds für die Beschriftung eines Plans, in Punkten des gezeigten Bilds.
    static func planLabel(_ slot: Int, of total: Int, scale: CGFloat) -> CGPoint {
        guard all.indices.contains(total - 1), all[total - 1].indices.contains(slot) else { return .zero }
        let corner = all[total - 1][slot].back
        return CGPoint(x: corner.x * scale - planShift + planBox.width / 2, y: corner.y * scale - planLift - planBox.height / 2)
    }

    /// So breit darf eine Beschriftung sein, ohne die nächste auf gleicher Höhe zu berühren.
    static func labelWidth(_ slot: Int, of total: Int) -> CGFloat {
        let own = label(slot, of: total)
        var room: CGFloat = 110
        for other in 0..<total where other != slot {
            let spot = label(other, of: total)
            if abs(spot.y - own.y) < 20 { room = min(room, abs(spot.x - own.x) * 1.5) }
        }
        return max(24, room)
    }
}

/// Das aufgeschlagene Buch (Markenzeichen): Die stehenden Blätter sind die Kapitel des Tages, golden = gelesen, blau = jetzt dran.
/// Gebaut aus einem Grundbild, dem Bibeltext der liegenden Seiten in der Sprache der App und einem durchsichtigen Bild je Blatt,
/// gezeichnet von rechts nach links.
struct BookPicture: View {
    let leaves: [BookLeaf]
    var showsLabels = true
    var isLarge = false
    /// Steht klein über der Zahl des Blatts, das jetzt dran ist („Psalm“, „Kapitel“): sagt, was die Zahlen sind.
    var word: String?
    /// Auswahl beim Tippen auf ein Blatt (lesen, abhaken).
    var menu: ((BookLeaf) -> AnyView)?
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Color.clear
            .aspectRatio(BookTips.size.width / BookTips.size.height, contentMode: .fit)
            .overlay {
                GeometryReader { geo in
                    let scale = geo.size.width / BookTips.size.width
                    ZStack(alignment: .topLeading) {
                        GroundGlow(middle: 0.72, height: 0.72)
                        picture
                        if showsLabels { labels(scale) }
                        if let menu { menus(menu, scale: scale) }
                    }
                }
            }
    }

    private var picture: some View {
        ZStack {
            if !leaves.isEmpty {
                layer(BookImage.ground(leaves.count))
                layer(BookImage.pages())
                ForEach(Array(leaves.indices.reversed()), id: \.self) { slot in
                    leafLayer(slot)
                }
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: GiltRise.time), value: leaves)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        // Mit Auswahl spricht jedes Blatt für sich.
        .accessibilityHidden(menu != nil)
    }

    private func leafLayer(_ slot: Int) -> some View {
        let state = leaves[slot].state
        return layer(BookImage.leaf(slot, of: leaves.count, state))
            .id("\(slot)-\(state.rawValue)")
            .transition(change(to: state))
            // Von rechts nach links gezeichnet; Gold liegt über dem Blau, das es ablöst.
            .zIndex(Double(leaves.count - slot) * 2 + (state == .read ? 1 : 0))
    }

    /// Der eine große Moment der App: Gelesenes wird golden. Das Gold steigt vom Buch her am Blatt hinauf, das Blau bleibt so lange darunter.
    private func change(to state: BookLeaf.State) -> AnyTransition {
        guard !reduceMotion else { return .identity }
        if state == .read {
            return .asymmetric(insertion: .modifier(active: GiltRise(share: 0), identity: GiltRise(share: 1)), removal: .opacity)
        }
        return .asymmetric(insertion: .opacity, removal: .opacity.animation(.linear(duration: 0.05).delay(GiltRise.time)))
    }

    private var spoken: String {
        let read = T("week.read")
        return leaves.map { $0.state == .read ? "\($0.ref.label), \(read)" : $0.ref.label }.joined(separator: ", ")
    }

    @ViewBuilder
    private func layer(_ name: String) -> some View {
        if let image = BookImage.load(name, night: colorScheme == .dark) { Image(uiImage: image).resizable() }
    }

    private func labels(_ scale: CGFloat) -> some View {
        ForEach(leaves.indices, id: \.self) { slot in
            if leaves[slot].plan == nil { label(slot, scale: scale) } else { planLabel(slot, scale: scale) }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func label(_ slot: Int, scale: CGFloat) -> some View {
        let leaf = leaves[slot]
        let isNow = leaf.state == .now
        let spot = BookTips.label(slot, of: leaves.count, isNow: isNow)
        let color: Color = isNow ? Palette.accent : (leaf.state == .read ? Palette.ink : Palette.muted)
        let size: CGFloat = isLarge ? 30 : (isNow ? 24 : 18)
        let hasWord = slot == wordSlot
        return Text(leaf.label)
            .font(.system(size: size, weight: isNow ? .bold : .medium))
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(11 / size)
            .frame(width: BookTips.labelWidth(slot, of: leaves.count) * scale)
            .overlay(alignment: .top) {
                if hasWord, let word {
                    Text(word).font(.system(size: 14, weight: .semibold)).foregroundStyle(color)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(height: 17)
                        .offset(y: -15)
                }
            }
            .position(x: spot.x * scale, y: spot.y * scale)
    }

    /// Das Blatt, über dessen Zahl das Wort steht: das jetzt dran ist, sonst das mittlere.
    private var wordSlot: Int { leaves.firstIndex { $0.state == .now } ?? leaves.count / 2 }

    /// „5 Tage“ über dem Blatt eines Plans; über dem blauen steht „Empfohlen“.
    private func planLabel(_ slot: Int, scale: CGFloat) -> some View {
        let leaf = leaves[slot]
        let isNow = leaf.state == .now
        return VStack(alignment: .leading, spacing: 0) {
            if isNow { Text(T("plan.recommended")).font(.system(size: 14, weight: .semibold)) }
            Text(leaf.label).font(.system(size: 17, weight: isNow ? .bold : .medium))
        }
        .foregroundStyle(isNow ? Palette.accent : Palette.muted)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(width: BookTips.planBox.width, height: BookTips.planBox.height, alignment: .bottomLeading)
        .position(BookTips.planLabel(slot, of: leaves.count, scale: scale))
    }

    /// Unsichtbare Tippflächen über Zahl und Oberkante jedes Blatts.
    private func menus(_ content: @escaping (BookLeaf) -> AnyView, scale: CGFloat) -> some View {
        ForEach(leaves.indices, id: \.self) { slot in
            let leaf = leaves[slot]
            let spot = BookTips.label(slot, of: leaves.count)
            let place = BookTips.planLabel(slot, of: leaves.count, scale: scale)
            let isPlan = leaf.plan != nil
            // Bei einem Plan liegt die Fläche über seiner Beschriftung und der Ecke des Blatts darunter.
            let x: CGFloat = isPlan ? place.x - BookTips.planBox.width / 2 + 28 : spot.x * scale
            let y: CGFloat = isPlan ? place.y + 26 : spot.y * scale + 20
            Menu {
                content(leaf)
            } label: {
                Color.clear.frame(width: 44, height: 76).contentShape(Rectangle())
            }
            .accessibilityLabel(leaf.plan.flatMap { PlanCatalog.plan($0)?.title } ?? leaf.ref.label)
            .accessibilityValue(leaf.state == .read ? T("week.read") : (isPlan && leaf.state == .now ? T("plan.recommended") : ""))
            .position(x: x, y: y)
        }
    }
}

/// Gold steigt am Blatt hinauf: Von unten ist das Bild schon zu sehen, mit weicher Kante. `share`: 0 = noch nichts, 1 = ganz.
struct GiltRise: ViewModifier, Animatable {
    /// Dauer in Sekunden.
    nonisolated static let time: Double = 0.6
    var share: Double

    var animatableData: Double {
        get { share }
        set { share = newValue }
    }

    /// Ober- und Unterkante des weichen Rands als Anteil der Bildhöhe. Die Blätter stehen zwischen 0,14 und 0,8.
    nonisolated static func edge(_ share: Double) -> (top: Double, bottom: Double) {
        let bottom: Double = 0.82 - 0.92 * share
        return (top: min(1, max(0, bottom - 0.1)), bottom: min(1, max(0, bottom)))
    }

    func body(content: Content) -> some View {
        let edge = Self.edge(share)
        content.mask {
            LinearGradient(stops: [.init(color: .clear, location: edge.top), .init(color: .black, location: edge.bottom)],
                           startPoint: .top, endPoint: .bottom)
        }
    }
}

/// Dunkles Aussehen: ein schwacher Lichtfleck auf dem Boden unter dem Buch. Erst darauf ist der Schatten des Buchs zu sehen, der sonst im
/// fast schwarzen Grund verschwindet. Die geschlossene Bibel bringt ihren Lichtfleck im Bild mit.
struct GroundGlow: View {
    /// Mitte und Höhe des Flecks als Anteil der Bildhöhe.
    let middle: CGFloat
    let height: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if colorScheme == .dark {
            GeometryReader { geo in
                EllipticalGradient(stops: [.init(color: Self.light.opacity(0.34), location: 0), .init(color: Self.light.opacity(0.2), location: 0.5),
                                           .init(color: Self.light.opacity(0), location: 1)], center: .center)
                    .frame(width: geo.size.width, height: geo.size.height * height)
                    .position(x: geo.size.width / 2, y: geo.size.height * middle)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private static let light = Color(red: 0.62, green: 0.68, blue: 0.95)
}

/// Ein fertiges Buchbild über die volle Breite (Begrüßung, Tag geschafft, Plus). Reine Zierde, der Text daneben sagt dasselbe.
struct BookScene: View {
    let name: String
    /// Durchsichtige Ebene mit dem Bibeltext der Seiten, genauso groß wie das Bild.
    var text: String?
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if let image = BookImage.load(name, night: colorScheme == .dark) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .overlay { words }
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private var words: some View {
        if let text, let image = BookImage.load(text) { Image(uiImage: image).resizable() }
    }
}

/// Großes Buchbild mit dem Bibeltext der App-Sprache am Seitenanfang: ragt über den sicheren Rand nach oben, erscheint ruhig, und ist auf
/// kleinen iPhones oben beschnitten, damit der Text darunter ohne Rollen zu sehen ist.
struct RisingScene: View {
    /// „einstieg“ oder „geschafft“.
    let name: String
    /// Maß des Bildes in Punkt.
    let size: CGSize
    let width: CGFloat
    /// So hoch darf es unter dem sicheren Rand sein.
    let room: CGFloat
    /// So weit ragt es über den sicheren Rand.
    let lift: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    var body: some View {
        let full = size.width > 0 ? width * size.height / size.width : 0
        let height = min(full, max(180, room + lift))
        // Auf Bildschirmfotos (`-seedDemo YES`) sofort fertig.
        let isStill = reduceMotion || UserDefaults.standard.bool(forKey: "seedDemo")
        BookScene(name: "buch-\(name)", text: BookImage.text(name))
            .frame(width: width, height: full)
            .frame(height: height, alignment: .bottom)
            .clipped()
            .scaleEffect(isShown || isStill ? 1 : 0.96, anchor: .bottom)
            .opacity(isShown || isStill ? 1 : 0)
            .padding(.top, -lift)
            .onAppear { withAnimation(.easeOut(duration: 0.7)) { isShown = true } }
    }
}
