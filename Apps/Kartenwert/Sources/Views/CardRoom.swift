import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von Ergebnis und Bezahlseite (`LookVariant.bold`): eine randlose Seite, deren Bild bis unter die Uhr reicht.

// MARK: Farbiger Grund

private struct KWOnColorKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Der Inhalt steht auf einem dunklen farbigen Grund: Linien und kleine Flächen sind dann durchscheinend weiß.
    var kwOnColor: Bool {
        get { self[KWOnColorKey.self] }
        set { self[KWOnColorKey.self] = newValue }
    }
}

/// Randlose Seite mit festem Knopf unten. Der Hintergrund bleibt stehen, der Inhalt rollt; beim Rollen deckt die Kopfleiste.
struct RoomPage<Backdrop: View, Content: View, Dock: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Für die Farbe der Knöpfe in der Kopfleiste.
    @Binding var isRolled: Bool
    /// Farbe der gerollten Kopfleiste und des festen Knopfs.
    let bar: Color
    /// Die ganze Seite ist dunkel; sonst nur ihr oberer Teil, solange nicht gerollt wurde.
    let isOnColor: Bool
    /// So weit beginnt der Inhalt schon in der Höhe der Kopfleiste. Nicht in großer Schrift.
    var lift: CGFloat = 0
    @ViewBuilder var backdrop: Backdrop
    @ViewBuilder var content: Content
    @ViewBuilder var dock: Dock

    var body: some View {
        let top: CGFloat = typeSize.isAccessibilitySize ? 0 : -lift
        GeometryReader { proxy in
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) { content }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(KWStyle.fg)
                        .environment(\.kwPage, KWPageSpace(height: max(proxy.size.height - top, 0), reader: reader, width: proxy.size.width,
                                                           inset: proxy.safeAreaInsets.top))
                        .padding(.horizontal, KWStyle.side)
                        .padding(.top, top)
                        .padding(.bottom, KWFirstScreenLayout.pageEnd)
                        .kwRolled($isRolled)
                }
                .kwRollSpace()
                .kwClearTop(!isRolled)
                .defaultScrollAnchor(ScreenshotSupport.showsEnd ? .bottom : nil)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            dock
                .padding(.horizontal, KWStyle.side)
                .padding(.top, 12)
                .padding(.bottom, 4)
                .frame(maxWidth: .infinity)
                .background(bar.ignoresSafeArea(edges: .bottom))
                .overlay(alignment: .top) { if isRolled || !isOnColor { KWHairline() } }
        }
        .overlay(alignment: .top) {
            Color.clear.frame(height: 8)
                .background(bar, ignoresSafeAreaEdges: .top)
                .overlay(alignment: .bottom) { KWHairline() }
                .opacity(isRolled ? 1 : 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .environment(\.kwOnColor, isOnColor)
        .environment(\.colorScheme, isOnColor ? .dark : colorScheme)
        // Nach dem Umschalten auf dunkel: Der Hintergrund kennt so noch das wirkliche Aussehen des iPhones.
        .background { backdrop }
        // iOS achtet nur dann auf helle Uhr und Zeichen, wenn die Leiste einen sichtbaren Grund hat; er ist oben durchsichtig.
        .toolbarBackground(isRolled ? bar : Color.clear, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(isOnColor || !isRolled ? .dark : nil, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }
}

// MARK: Raum in der Farbe der Karte

/// Farbe des Raums um eine Karte: oben ihr eigenes Bild, stark verschwommen, unten ein tiefer Ton derselben Farbe, auf dem weiße Schrift
/// immer lesbar ist, auch bei einer weißen Karte.
struct CardRoom: Equatable {
    var hue: Double
    var saturation: Double
    /// Abdunkeln heller Bilder, damit Uhr und Knöpfe weiß bleiben können; 1 = unverändert.
    var dim: Double
    var picture: UIImage?

    static let plain = CardRoom(hue: 0.64, saturation: 0.35, dim: 1)
    /// So dunkel ist der Grund unter der Schrift.
    static let floorBrightness = 0.21

    var floor: Color { Color(hue: hue, saturation: saturation, brightness: Self.floorBrightness) }

    /// Weicher Übergang in den tiefen Grund: beginnt und endet ohne sichtbare Kante, anders als ein gleichmäßiger Verlauf.
    var fade: Gradient {
        let steps = 10
        return Gradient(stops: (0...steps).map { step in
            let place = Double(step) / Double(steps)
            return Gradient.Stop(color: floor.opacity(Self.eased(place)), location: CGFloat(place))
        })
    }

    static func eased(_ place: Double) -> Double {
        let x = min(max(place, 0), 1)
        return x * x * (3 - 2 * x)
    }

    /// Aus dem mittleren Farbwert (0 bis 1). Graue Karten bleiben grau.
    static func of(red: Double, green: Double, blue: Double) -> CardRoom {
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        UIColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: 1)
            .getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        let mean = (red + green + blue) / 3
        return CardRoom(hue: Double(hue), saturation: min(Double(saturation) * 1.5, 0.85), dim: min(0.46 / max(mean, 0.01), 1))
    }

    /// Farbwerte, kräftige Farben zählen mehr als graue: Der Rand eines Fotos soll nicht den Ton angeben.
    static func mean(_ pixels: [UInt8]) -> (red: Double, green: Double, blue: Double) {
        var sum = (red: 0.0, green: 0.0, blue: 0.0), total = 0.0
        for start in stride(from: 0, to: pixels.count - 3, by: 4) {
            let red = Double(pixels[start]) / 255, green = Double(pixels[start + 1]) / 255, blue = Double(pixels[start + 2]) / 255
            let highest = max(red, green, blue), lowest = min(red, green, blue)
            let weight = 0.15 + (highest - lowest) / max(highest, 0.01)
            sum.red += red * weight
            sum.green += green * weight
            sum.blue += blue * weight
            total += weight
        }
        guard total > 0 else { return (0, 0, 0) }
        return (sum.red / total, sum.green / total, sum.blue / total)
    }

    /// `image`: am besten schon klein. Das Bild des Raums hat nur 9 × 12 Punkte.
    static func of(_ image: UIImage) -> CardRoom? {
        let size = CGSize(width: 9, height: 12)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let small = UIGraphicsImageRenderer(size: size, format: format).image { context in
            context.cgContext.interpolationQuality = .high
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        guard let source = small.cgImage else { return nil }
        var pixels = [UInt8](repeating: 0, count: 9 * 12 * 4)
        let isDrawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: 9, height: 12, bitsPerComponent: 8, bytesPerRow: 36,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(source, in: CGRect(origin: .zero, size: size))
            return true
        }
        guard isDrawn else { return nil }
        let color = mean(pixels)
        var room = of(red: color.red, green: color.green, blue: color.blue)
        room.picture = small
        return room
    }
}

struct CardRoomView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Aussehen des iPhones; im Dunkelmodus ist auch der Raum dunkler.
    @Environment(\.colorScheme) private var colorScheme
    let room: CardRoom
    /// Sehr große Schrift beginnt schon neben der Karte: Dann ist der ganze Grund tief.
    let isFlat: Bool

    var body: some View {
        ZStack {
            room.floor
            if let picture = room.picture, !isFlat {
                ZStack {
                    Image(uiImage: picture).resizable().interpolation(.high)
                        .saturation(1.2)
                        .colorMultiply(Color(white: room.dim * (colorScheme == .dark ? 0.6 : 1)))
                        .blur(radius: 36)
                        .scaleEffect(1.3)
                    // Licht hinter der Karte.
                    RadialGradient(colors: [.white.opacity(colorScheme == .dark ? 0.08 : 0.18), .clear], center: UnitPoint(x: 0.5, y: 0.3),
                                   startRadius: 0, endRadius: 260)
                    LinearGradient(gradient: room.fade, startPoint: UnitPoint(x: 0.5, y: 0.2), endPoint: UnitPoint(x: 0.5, y: 0.74))
                }
                .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.4), value: room)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Der tiefe Grund unter der Schrift. Er beginnt weich hinter der Karte und rollt mit, darum steht nie Text auf dem hellen Teil.
struct RoomFloor: View {
    let room: CardRoom
    /// So lang ist der Übergang über dem Text; er liegt hinter der Karte.
    private static let fade: CGFloat = 260

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(gradient: room.fade, startPoint: .top, endPoint: .bottom).frame(height: Self.fade)
            room.floor
        }
        .padding(.top, -Self.fade - 2)
        // Auch alles, was beim Rollen folgt, steht auf diesem Grund.
        .padding(.bottom, -4_000)
        .padding(.horizontal, -KWStyle.side)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Die eben umgedrehte Karte, leicht geneigt, mit Kante und Glanz. Nur glänzende Ausgaben (Holo, Foil) schimmern in Farben.
struct TiltedCard: View {
    @Environment(\.kwPage) private var page
    let image: UIImage?
    let name: String
    let width: CGFloat
    /// Drehung beim Umdrehen in Grad; 0 = liegt offen.
    let angle: Double
    let showsFront: Bool
    let isFoil: Bool
    let onPicture: () -> Void

    /// Ruhelage, nach links gedreht.
    static let turn: Double = 14

    /// Drehung um die Hochachse. Bei 90 Grad, wo Rückseite und Vorderseite wechseln, ist die Neigung null, darum springt nichts.
    static func tilt(_ angle: Double) -> Double { angle - turn * (1 - min(abs(angle), 90) / 90) }

    /// Zwischen den runden Knöpfen der Kopfleiste bleibt die Karte so schmal, dass keiner ihre Ecke verdeckt.
    static func width(_ wanted: CGFloat, page: CGFloat) -> CGFloat { page > 0 ? min(wanted, page - 150) : wanted }

    var body: some View {
        let width = Self.width(self.width, page: page.width)
        let shape = RoundedRectangle(cornerRadius: max(width * 0.05, 2), style: .continuous)
        return Button(action: onPicture) {
            Group {
                if showsFront {
                    CardFace(image: image, name: name, width: width)
                        .overlay { CardGloss(isFoil: isFoil) }
                        .overlay { shape.strokeBorder(.white.opacity(0.28), lineWidth: 0.7) }
                        .compositingGroup()
                        .clipShape(shape)
                } else {
                    CardBack(width: width)
                }
            }
            // Kante der Karte.
            .background { shape.fill(Color(white: 0.8)).offset(x: -1.5, y: 1) }
            .rotation3DEffect(.degrees(6), axis: (x: 1, y: 0, z: 0), perspective: 0.45)
            .rotation3DEffect(.degrees(Self.tilt(angle)), axis: (x: 0, y: 1, z: 0), perspective: 0.45)
            .rotationEffect(.degrees(1.5))
            .shadow(color: .black.opacity(0.45), radius: 22, x: -4, y: 20)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .padding(.top, 10)
        .padding(.bottom, 24)
    }
}

/// Glanz auf der Karte; er wandert, wenn man das iPhone kippt.
private struct CardGloss: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var monitor = TiltMonitor.shared
    /// Nur wer den Sensor angemeldet hat, meldet ihn wieder ab.
    @State private var listens = false
    let isFoil: Bool

    init(isFoil: Bool) { self.isFoil = isFoil }

    var body: some View {
        let shift = reduceMotion ? 0 : CGFloat(monitor.tilt) * 0.35
        let start = UnitPoint(x: shift, y: 0.1), end = UnitPoint(x: 1 + shift, y: 0.55)
        ZStack {
            if isFoil {
                LinearGradient(stops: Self.rainbow, startPoint: start, endPoint: end)
                    .opacity(0.45)
                    .blendMode(.colorDodge)
            }
            LinearGradient(stops: [
                Gradient.Stop(color: .white.opacity(0), location: 0.24),
                Gradient.Stop(color: .white.opacity(isFoil ? 0.3 : 0.2), location: 0.44),
                Gradient.Stop(color: .white.opacity(0), location: 0.6)
            ], startPoint: start, endPoint: end)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion, !listens else { return }
            listens = true
            monitor.start()
        }
        .onDisappear {
            guard listens else { return }
            listens = false
            monitor.stop()
        }
    }

    private static let rainbow: [Gradient.Stop] = [
        Gradient.Stop(color: .clear, location: 0.16),
        Gradient.Stop(color: Color(red: 1, green: 0.37, blue: 0.63), location: 0.28),
        Gradient.Stop(color: Color(red: 1, green: 0.83, blue: 0.42), location: 0.38),
        Gradient.Stop(color: Color(red: 0.49, green: 1, blue: 0.8), location: 0.47),
        Gradient.Stop(color: Color(red: 0.42, green: 0.72, blue: 1), location: 0.56),
        Gradient.Stop(color: Color(red: 0.79, green: 0.55, blue: 1), location: 0.65),
        Gradient.Stop(color: .clear, location: 0.8)
    ]
}
