import SwiftUI
import PhotoCore

// Ein Tal von der Nacht bis zum Morgen, nur hinter der Weckersonne: Einstieg, Nachtbildschirm und Wecken. Die übrigen Seiten
// bleiben ohne Bild, dort liegt höchstens etwas Licht über dem Horizont (`HorizonGlow`). Die vier Fotos sind deckungsgleich, deshalb blenden sie ineinander, ohne dass sich ein Hügel bewegt.

/// Ein Foto des Tals.
enum SkyPhoto: String, CaseIterable {
    case night = "LichtNacht", blue = "LichtBlau", first = "LichtErstes", morning = "LichtMorgen"

    /// Farbe der untersten Bildzeile: Darunter geht das Bild ohne Kante weiter.
    var foot: Color {
        switch self {
        case .night: return Color(hex: 0x020405)
        case .blue: return Color(hex: 0x040F15)
        case .first: return Color(hex: 0x151C1C)
        case .morning: return Color(hex: 0x202825)
        }
    }
}

/// Maße des Tals, gemessen an den Fotos (1024 × 1536 Bildpunkte).
enum Valley {
    static let photo = CGSize(width: 1024, height: 1536)
    /// Höhe des hintersten Kamms und die Stelle, an der das Morgenlicht am hellsten ist.
    static let horizon: CGFloat = 968
    static let middle: CGFloat = 535
    /// So weit reicht der Kamm an seiner tiefsten Stelle unter den Horizont.
    static let dip: CGFloat = 8
    /// Deckend, wo Hügel stehen, mit weicher Kante. Davon verdeckt, geht die Sonne wirklich hinter den Hügeln auf.
    static let hills = "LichtKamm"
}

/// Weckersonne und Tonringe vor dem Himmel und hinter den Hügeln. Die Fläche reicht von ganz oben bis `room` unter den Horizont.
/// Nach unten verlieren sich Ringe und Sonne im Dunst, ihr Schein liegt auf den Hügeln.
struct LightScene: View {
    struct Layer: Identifiable {
        let photo: SkyPhoto
        var opacity = 1.0
        var id: String { photo.rawValue }
    }

    /// Von unten nach oben; bei Deckkraft 0 steht die Sonne auf einer geraden Linie (`line`) wie auf der Startseite.
    let layers: [Layer]
    var visible: Double
    let radius: CGFloat
    var rings = 0
    var ringScale: CGFloat?
    var glow = 0.0
    /// Wie hell die Sonne Himmel und Hügel anstrahlt, 0…1.
    var warmth = 1.0
    var top: Color?
    var line: Color = .clear
    /// Morgenlicht der hellen Startseite, 0…1; nur am Anfang des Übergangs in die Nacht.
    var day = 0.0
    /// Höhe des Bildes mit Sonne und Ringen über dem Horizont.
    let height: CGFloat
    /// Platz unter dem Horizont.
    var room: CGFloat = LightScene.below

    static let below: CGFloat = 400
    private static let shine = Color(hex: 0xFFB95A)

    /// Punkt je Bildpunkt: Der Himmel reicht immer bis ganz oben, das Bild immer über beide Seitenränder.
    static func scale(width: CGFloat, above: CGFloat) -> CGFloat {
        let tall = above / (Valley.horizon - 8)
        let wide = (width / 2 + 2) / (Valley.photo.width - Valley.middle)
        return max(0.5, tall, wide)
    }

    /// Sichtbarer Anteil, wenn die Sonne `drop` tiefer abgeschnitten wird, ihre Mitte aber bleibt, wo sie ist.
    static func lifted(_ visible: Double, drop: CGFloat, radius: CGFloat) -> Double {
        // Ganz untergegangen bleibt untergegangen: kein Splitter über dem Kamm.
        guard drop > 0, radius > 0, visible > 0 else { return visible }
        return min(0.99, visible + Double(drop / (2 * radius)))
    }

    /// So deutlich ist das Tal gerade zu sehen; ohne Tal kein Dunst und kein Schein.
    private var presence: Double { layers.map(\.opacity).max() ?? 0 }

    var body: some View {
        GeometryReader { proxy in
            let above = proxy.size.height - room
            let scale = Self.scale(width: proxy.size.width, above: above)
            ZStack(alignment: .topLeading) {
                HorizonGlow().frame(width: proxy.size.width, height: NightHomeView.glowHeight)
                    .opacity(day)
                    .offset(y: above - NightHomeView.glowHeight)
                valley(scale: scale, size: proxy.size, above: above)
                halo(width: proxy.size.width, above: above)
                sun(scale: scale, width: proxy.size.width, above: above)
                hills(scale: scale, size: proxy.size, above: above)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Sonne

    private func sun(scale: CGFloat, width: CGFloat, above: CGFloat) -> some View {
        // Ohne Foto gibt es keinen Kamm, der den unteren Rand der Sonne verdeckt: Dann sitzt sie genau auf der Linie.
        let drop = (Valley.dip + 1) * scale * CGFloat(presence)
        let shown = Self.lifted(visible, drop: drop, radius: radius)
        return SunScene(visible: shown, radius: radius, rings: rings, ringScale: ringScale, haze: presence,
                        glow: glow, top: top, line: line, height: height + drop)
            .frame(width: width)
            .offset(y: above - height)
    }

    /// Weicher Schein am Himmel um die Sonne.
    private func halo(width: CGFloat, above: CGFloat) -> some View {
        let reach = radius * 2.3
        let lift = 2 * radius * CGFloat(visible) - radius
        let strength = presence * warmth
        let gradient = Gradient(stops: [.init(color: Self.shine.opacity(0.75 * strength), location: 0),
                                        .init(color: Self.shine.opacity(0.4 * strength), location: 0.35),
                                        .init(color: Self.shine.opacity(0), location: 1)])
        return RadialGradient(gradient: gradient, center: .center, startRadius: 0, endRadius: reach)
            .frame(width: reach * 2, height: reach * 2)
            .offset(x: width / 2 - reach, y: above - lift - reach)
    }

    // MARK: Tal

    private func photoSize(_ scale: CGFloat) -> CGSize {
        CGSize(width: Valley.photo.width * scale, height: Valley.photo.height * scale)
    }

    /// Das ganze Foto.
    private func valley(scale: CGFloat, size: CGSize, above: CGFloat) -> some View {
        let full = CGSize(width: Valley.photo.width * scale, height: Valley.horizon * scale + room)
        return photos(scale: scale)
            .frame(width: full.width, height: full.height)
            .clipped()
            .offset(x: size.width / 2 - Valley.middle * scale, y: above - Valley.horizon * scale)
    }

    /// Nur, was vor der Sonne liegt, mit warmem Licht auf Kamm und Dunst.
    private func hills(scale: CGFloat, size: CGSize, above: CGFloat) -> some View {
        let full = CGSize(width: Valley.photo.width * scale, height: Valley.horizon * scale + room)
        return photos(scale: scale)
            .overlay(alignment: .topLeading) { warmLight(scale: scale) }
            .compositingGroup()
            .frame(width: full.width, height: full.height)
            .mask(alignment: .top) { ridge(scale: scale, height: full.height) }
            .offset(x: size.width / 2 - Valley.middle * scale, y: above - Valley.horizon * scale)
    }

    private func ridge(scale: CGFloat, height: CGFloat) -> some View {
        let photo = photoSize(scale)
        return VStack(spacing: 0) {
            Image(Valley.hills).resizable().frame(width: photo.width, height: photo.height)
            Rectangle().frame(width: photo.width, height: max(0, height - photo.height))
        }
        .frame(height: height, alignment: .top)
    }

    private func warmLight(scale: CGFloat) -> some View {
        let strength = presence * warmth
        let reach = CGSize(width: 460, height: 190)
        let gradient = Gradient(stops: [.init(color: Self.shine.opacity(0.55 * strength), location: 0),
                                        .init(color: Self.shine.opacity(0.2 * strength), location: 0.5),
                                        .init(color: Self.shine.opacity(0), location: 1)])
        return EllipticalGradient(gradient: gradient, center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
            .frame(width: reach.width, height: reach.height)
            .offset(x: Valley.middle * scale - reach.width / 2, y: Valley.horizon * scale + 6 - reach.height / 2)
            .blendMode(.screen)
    }

    private func photos(scale: CGFloat) -> some View {
        ZStack(alignment: .top) {
            ForEach(layers) { layer in
                Rectangle().fill(layer.photo.foot)
                    .overlay(alignment: .top) { picture(layer.photo, scale: scale) }
                    // Erst zusammen malen, dann durchscheinen lassen: Sonst deckt das Foto stärker als die Farbe darunter und es bleibt eine Kante.
                    .compositingGroup()
                    .opacity(layer.opacity)
            }
        }
        .frame(width: Valley.photo.width * scale, height: Valley.horizon * scale + room)
    }

    private func picture(_ photo: SkyPhoto, scale: CGFloat) -> some View {
        let size = photoSize(scale)
        return Image(photo.rawValue).resizable()
            .frame(width: size.width, height: size.height)
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [photo.foot.opacity(0), photo.foot], startPoint: .top, endPoint: .bottom).frame(height: 60)
            }
    }
}

extension View {
    /// Legt das Licht hinter eine Fläche, deren unterer Rand der Horizont ist. Es reicht oben unter die Statusleiste, unten hinter die Knöpfe.
    func lightBehind<Light: View>(_ proxy: GeometryProxy, horizon: CGFloat? = nil, @ViewBuilder _ light: () -> Light) -> some View {
        let top = proxy.safeAreaInsets.top
        let content = light()
            .frame(width: proxy.size.width, height: top + (horizon ?? proxy.size.height) + LightScene.below)
            .offset(y: -top)
        return background(alignment: .top) { content }
    }
}
