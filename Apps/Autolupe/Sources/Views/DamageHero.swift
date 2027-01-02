import SwiftUI
import UIKit
import PhotoCore

/// Neue Gestaltung der Garage nach dem Rundgang: das Foto des gewählten Schadens, zuerst des wichtigsten, randlos bis unter die Uhr. Ein roter
/// Ring liegt um die Stelle, am unteren Rand steht auf Rot, was es ist. Ohne Foto steht dort klein das Auto mit seinen Stellen.
struct DamageHero: View {
    /// Der gezeigte Schaden.
    let finding: Finding
    let paint: CarPaint?
    let form: CarForm
    /// Alle Funde am Auto, der wichtigste zuerst.
    let items: [LensItem]
    let image: UIImage?
    let size: CGSize
    /// Höhe hinter Uhr und Batterie.
    let clock: CGFloat
    let onTap: () -> Void

    /// Abstand der Kapseln von der Uhr und der ganze Streifen, den sie brauchen.
    static let headGap: CGFloat = 6
    static let head: CGFloat = 56

    /// Höhe des Schilds; danach richtet sich, wo Platz für den Ring ist.
    @State private var tag: CGFloat = 40
    @ScaledMetric(relativeTo: .body) private var wordSize: CGFloat = 17

    /// „Unsicher · und 2 weitere“
    static func detail(_ finding: Finding, others: Int) -> String? {
        let more: String? = others > 0 ? T("garage.more", others) : nil
        let parts: [String] = [finding.listDoubt, more].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// So viele weitere Funde nennt die Liste mit Nummer.
    static func named(others: Int) -> Int { min(max(0, others), 2) }

    /// Was nicht mit Nummer genannt ist, bleibt als Zahl stehen.
    private var detail: String? { Self.detail(finding, others: items.count - 1 - Self.named(others: items.count - 1)) }

    var body: some View {
        Button {
            Haptics.tick()
            onTap()
        } label: {
            picture
                .frame(width: size.width, height: size.height, alignment: .topLeading)
                .overlay(alignment: .bottomLeading) { label }
                .clipped()
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Beim Ziehen nach unten bleibt es hinter der Uhr dunkel statt weiß.
        .background(alignment: .top) { (image == nil ? Lupe.soft : Lupe.plate).frame(height: 600).offset(y: -600) }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel([finding.title, detail].compactMap { $0 }.joined(separator: ", "))
        .accessibilityAction { onTap() }
    }

    @ViewBuilder
    private var picture: some View {
        if let image { photo(image) } else { drawing }
    }

    private func photo(_ image: UIImage) -> some View {
        let frame = SpotFrame(image: image.size, box: size, spot: finding.spot, top: clock + Self.head, bottom: tag)
        return ZStack(alignment: .topLeading) {
            Lupe.plate
            SmallPhoto(image: image, pixels: 1400)
                // Je Schaden neu: Sonst stünde kurz das vorige Foto im neuen Ausschnitt.
                .id(finding.id)
                .frame(width: frame.photo.width, height: frame.photo.height)
                .offset(x: frame.photo.minX, y: frame.photo.minY)
            veil
            if let center = frame.ring { ring.position(center) }
        }
    }

    /// Sanft dunkel hinter der Uhr: Weiße Zeichen bleiben auch auf einem weißen Auto zu lesen.
    private var veil: some View {
        let height: CGFloat = clock + Self.head + 16
        let stops: [Gradient.Stop] = [
            .init(color: .black.opacity(0.6), location: 0),
            .init(color: .black.opacity(0.5), location: clock * 0.8 / height),
            .init(color: .black.opacity(0), location: 1),
        ]
        return LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
            .frame(width: size.width, height: height)
    }

    /// Weiß unterlegt: So bleibt der Ring auf jedem Lack zu sehen.
    private var ring: some View {
        ZStack {
            Circle().strokeBorder(Color.white, lineWidth: 8)
            Circle().strokeBorder(LupeHex(Lupe.pinHex.light).color, lineWidth: 4).padding(2)
        }
        .frame(width: SpotFrame.ring, height: SpotFrame.ring)
    }

    /// Ohne Foto: klein das Auto, die Stellen mit denselben Nummern wie in der Liste.
    private var drawing: some View {
        let top: CGFloat = clock + Self.head
        let room: CGFloat = max(1, size.height - top - tag)
        return ZStack(alignment: .topLeading) {
            Lupe.soft
            NumberedCar(paint: paint, form: form, items: items, height: max(40, room - 20))
                .position(x: size.width / 2, y: top + room / 2)
        }
    }

    private var label: some View {
        let widest: CGFloat = max(1, size.width - Lupe.margin - 16 - 24)
        let font: CGFloat = Self.wordSize(finding.title, width: widest, largest: wordSize)
        return VStack(alignment: .leading, spacing: 2) {
            Text(finding.title).font(.system(size: font, weight: .semibold)).lineLimit(4)
            if let detail { Text(detail).font(.system(size: min(font, 14))) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Lupe.onAc)
        .padding(.leading, Lupe.margin)
        .padding(.trailing, 16)
        .padding(.vertical, 9)
        .background(Lupe.warn, in: UnevenRoundedRectangle(topTrailingRadius: 12, style: .continuous))
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tag = $0 }
        .padding(.trailing, 24)
    }

    /// So groß, dass auch das längste Wort mit 6 Prozent Luft in eine Zeile passt: Kein Wort bricht im Wort.
    static func wordSize(_ text: String, width: CGFloat, largest: CGFloat) -> CGFloat {
        let words: [String] = text.split { $0 == " " || $0 == "-" }.map(String.init)
        let smallest: CGFloat = 9
        var size: CGFloat = largest
        while size > smallest {
            let font = UIFont.systemFont(ofSize: size, weight: .semibold)
            let widths: [CGFloat] = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }
            let longest: CGFloat = widths.max() ?? 0
            if longest * 1.06 <= width { return size }
            size -= 1
        }
        return smallest
    }
}

/// Das Auto mit seinen Stellen: bei mehreren Schäden mit Nummern, bei einem mit einem roten Punkt.
struct NumberedCar: View {
    let paint: CarPaint?
    let form: CarForm
    let items: [LensItem]
    let height: CGFloat

    var body: some View {
        let width: CGFloat = height * CarPlace.aspect + 24
        let center = CGPoint(x: width / 2, y: height / 2)
        ZStack(alignment: .topLeading) {
            CarPicture(paint: paint, form: form, height: height).position(center)
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                pin(index + 1).position(CarPlace.point(item.map, center: center, height: height))
            }
        }
        .frame(width: width, height: height)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func pin(_ number: Int) -> some View {
        if items.count > 1 {
            FindingNumber(number: number)
        } else {
            Circle().fill(Lupe.pin).padding(2).background(Color.white, in: Circle()).frame(width: 18, height: 18)
        }
    }
}

/// Prüfbericht in der neuen Gestaltung: wo am Auto die Schäden sitzen, daneben jede Nummer mit ihrem Namen.
struct DamageMap: View {
    let findings: [Finding]
    let paint: CarPaint?
    let form: CarForm
    let items: [LensItem]

    var body: some View {
        LupeStack(spacing: 20) {
            NumberedCar(paint: paint, form: form, items: items, height: 210)
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(findings.enumerated()), id: \.element.id) { index, finding in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        if findings.count > 1 { FindingNumber(number: index + 1) }
                        Text(finding.title).font(.body).foregroundStyle(Lupe.fg)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            LupeSpacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Nummer eines Funds, am Auto und vor seiner Zeile gleich: So ist jeder Punkt benannt.
struct FindingNumber: View {
    let number: Int
    @Environment(\.quietFindings) private var isQuiet

    var body: some View {
        Text(String(number))
            .font(.system(size: 13, weight: .bold).monospacedDigit())
            .foregroundStyle(isQuiet ? Color.white : Lupe.onAc)
            .frame(width: 21, height: 21)
            .background(isQuiet ? Lupe.plate : Lupe.warn, in: Circle())
            .padding(2)
            .background(Color.white, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Ausschnitt des randlosen Fotos und Lage des Rings. Der Ring liegt möglichst frei zwischen den Kapseln oben und dem Schild unten; dafür
/// rückt das Foto und kommt höchstens etwas näher. Die Stelle selbst liegt immer im Ring. Reine Rechnung (getestet).
struct SpotFrame: Equatable {
    static let ring: CGFloat = 78
    /// Näher heran würde das Foto unscharf und zeigte zu wenig vom Auto.
    static let closest: CGFloat = 1.6

    /// Lage des ganzen Fotos in seiner Fläche.
    let photo: CGRect
    /// Mitte des Rings; `nil`, wenn die Stelle auf dem Foto nicht bekannt ist.
    let ring: CGPoint?

    /// `top`, `bottom`: von Kapseln und Schild verdeckt.
    init(image: CGSize, box: CGSize, spot: CGPoint?, top: CGFloat, bottom: CGFloat) {
        guard image.width > 0, image.height > 0, box.width > 0, box.height > 0 else {
            photo = CGRect(origin: .zero, size: box)
            ring = nil
            return
        }
        let half: CGFloat = Self.ring / 2
        let edge: CGFloat = half + 4
        let low: CGFloat = top + edge
        let high: CGFloat = max(low, box.height - bottom - edge)
        let at: CGPoint = spot ?? CGPoint(x: 0.5, y: 0.5)
        let fill: CGFloat = max(box.width / image.width, box.height / image.height)
        var zoom: CGFloat = 1
        if spot != nil {
            let tall: CGFloat = image.height * fill
            let down: CGFloat = low / max(at.y * tall, 1)
            let up: CGFloat = (box.height - high) / max((1 - at.y) * tall, 1)
            zoom = min(Self.closest, max(1, down, up))
        }
        let size = CGSize(width: image.width * fill * zoom, height: image.height * fill * zoom)
        let x: CGFloat = min(0, max(box.width - size.width, box.width / 2 - at.x * size.width))
        let y: CGFloat = min(0, max(box.height - size.height, (low + high) / 2 - at.y * size.height))
        photo = CGRect(x: x, y: y, width: size.width, height: size.height)
        guard let spot else {
            ring = nil
            return
        }
        let across: CGFloat = Self.near(x + spot.x * size.width, from: edge, to: box.width - edge)
        let level: CGFloat = Self.near(y + spot.y * size.height, from: low, to: high)
        ring = CGPoint(x: across, y: level)
    }

    /// In den freien Bereich gerückt, aber nur so weit, dass die Stelle im Ring bleibt.
    private static func near(_ value: CGFloat, from low: CGFloat, to high: CGFloat) -> CGFloat {
        let slack: CGFloat = Self.ring / 2 * 0.7
        let wanted: CGFloat = min(max(value, low), max(low, high))
        return min(max(wanted, value - slack), value + slack)
    }
}

/// Höhe des randlosen Schadensfotos: der Rest über dem gemessenen Text. Reine Rechnung (getestet).
struct DamageFit: Equatable {
    /// Ohne den Streifen hinter der Uhr: Kapseln, Ring und Schild passen noch übereinander.
    static let lowest: CGFloat = 174
    /// Höchstens so hoch im Verhältnis zur Breite; der Rest bleibt Luft über dem Knopf.
    static let tallest: CGFloat = 1.14

    let height: CGFloat
    /// `false`: Lange Hinweise brauchen mehr als den ersten Blick; dann rollt der Text, der Knopf bleibt stehen.
    let isWhole: Bool

    init(viewport: CGFloat, texts: CGFloat, width: CGFloat, clock: CGFloat) {
        let least: CGFloat = Self.lowest + clock
        let free: CGFloat = viewport - texts
        isWhole = free >= least
        height = min(max(free, least), max(least, width * Self.tallest))
    }
}

/// Höhe von Tafel oder Karte in der neuen Garage. Text und Hinweise sind gemessen, das Bild bekommt den Rest. Reine Rechnung (getestet).
struct GarageFit: Equatable {
    /// Flacher wären die Reihen der Tafel keine 44 Punkt mehr hoch.
    static let lowest: CGFloat = 232
    static let highest: CGFloat = 424
    /// Kopf und Abstände.
    static let rest: CGFloat = 80

    /// Niedriges iPhone mit Home-Taste.
    static func isShort(_ screen: CGFloat) -> Bool { screen < 640 }

    let height: CGFloat
    /// `false`: Lange Hinweise lassen dem Bild keinen Platz. Dann steht es unter Rat und Betrag.
    let isWhole: Bool

    /// `viewport`: sichtbare Höhe über dem festen Knopf. `texts`: Höhe von allem Text darin.
    init(viewport: CGFloat, texts: CGFloat) {
        let free: CGFloat = viewport - Self.rest - texts
        isWhole = free >= Self.lowest
        height = isWhole ? min(free, Self.highest) : min(max(viewport * 0.48, Self.lowest), 320)
    }
}

/// „Nicht weiterfahren“: Rote Fläche, Taste und Warnungen gehen vor. Tafel oder Karte stehen darunter und bekommen den Rest; ist zu wenig
/// übrig, beginnen sie erst unterhalb des ersten Blicks. Ein Schadenfoto gibt es hier nicht. Reine Rechnung (getestet).
struct StopFit: Equatable {
    static let gap: CGFloat = 12
    /// Kopfzeile mit Autowahl.
    static let head: CGFloat = 44
    static let air: CGFloat = 8

    let height: CGFloat
    /// Steht das Bild noch ganz im ersten Blick?
    let isWhole: Bool

    /// `texts`: alles über dem Bild, je mit Abstand.
    init(screen: CGFloat, texts: CGFloat) {
        let free: CGFloat = screen - Self.head - texts - Self.gap - Self.air
        isWhole = free >= GarageFit.lowest
        height = isWhole ? min(free, GarageFit.highest) : min(max(screen * 0.42, GarageFit.lowest), 320)
    }
}

/// Foto, verkleinert geladen: Volle Größe wäre für kleine Flächen zu viel.
struct SmallPhoto: View {
    let image: UIImage
    /// Kürzere Seite in Bildpunkten.
    let pixels: CGFloat
    @State private var small: UIImage?

    var body: some View {
        ZStack {
            Color.clear
            if let small { Image(uiImage: small).resizable() }
        }
        .accessibilityHidden(true)
        .task(id: ObjectIdentifier(image)) { await load() }
    }

    private func load() async {
        let full: CGSize = image.size
        let short: CGFloat = min(full.width, full.height)
        guard short > pixels else {
            small = image
            return
        }
        let factor: CGFloat = pixels / short
        let target = CGSize(width: full.width * factor, height: full.height * factor)
        let made = await image.byPreparingThumbnail(ofSize: target)
        small = made ?? image
    }
}
