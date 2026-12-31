import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung der Sammlung (`LookVariant.bold`): eine dunkle Albumseite mit neun Klarsichttaschen auf ruhigem Grund.

/// Maße der Albumseite.
enum AlbumPage {
    /// Rand der Seite zum Bildschirm.
    static let margin: CGFloat = 12
    static let radius: CGFloat = 18
    /// Platz im Fach: über der Karte, zwischen Karte und Preis, unter dem Preis bis zur Naht, links und rechts.
    static let top: CGFloat = 8, priceGap: CGFloat = 6, bottom: CGFloat = 8, aside: CGFloat = 12

    static func cellWidth(_ width: CGFloat) -> CGFloat { max((width - 2 * margin) / 3, 40) }

    static func cellHeight(pocket: CGFloat, caption: CGFloat) -> CGFloat {
        top + pocket / cardAspect + priceGap + caption + bottom
    }

    /// So breit ist eine Karte höchstens, wenn drei Reihen in `height` passen sollen. Nie winzig: Dann rollt die Seite.
    static func pocketWidth(width: CGFloat, height: CGFloat, caption: CGFloat) -> CGFloat {
        let byWidth: CGFloat = cellWidth(width) - 2 * aside
        let room: CGFloat = height / 3 - cellHeight(pocket: 0, caption: caption)
        let byHeight: CGFloat = room * cardAspect
        return max(min(byWidth, byHeight), min(byWidth, 74), 30)
    }

    /// Grund hinter der Albumseite; im Dunkeln der gewohnte.
    static let ground = KWStyle.dynamic(0xE9EDF4, 0x0B0B0F)
    /// Knöpfe auf diesem Grund.
    static let surface = KWStyle.dynamic(0xFFFFFF, 0x1C1D23)
    /// Leere Tasche im Streifen auf diesem Grund.
    static let mark = KWStyle.dynamic(0xC3C9D6, 0x3A3D47)

    static let paper = LinearGradient(colors: [Color(uiColor: KWStyle.uiColor(0x2B3052)), Color(uiColor: KWStyle.uiColor(0x1B1F3A))],
                                      startPoint: .topLeading, endPoint: .bottomTrailing)
    static let sheen = Gradient(stops: [
        Gradient.Stop(color: .white.opacity(0), location: 0.3),
        Gradient.Stop(color: .white.opacity(0.08), location: 0.42),
        Gradient.Stop(color: .white.opacity(0.02), location: 0.56),
        Gradient.Stop(color: .white.opacity(0), location: 0.57)
    ])
}

extension View {
    /// Grund der Sammlung. Die Ansicht bleibt beim Umschalten dieselbe, nur ihre Farbe wechselt.
    func binderGround(isAlbum: Bool) -> some View {
        let color = isAlbum ? AlbumPage.ground : KWStyle.bg
        return background(color.ignoresSafeArea())
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1)
                    .background(color, ignoresSafeAreaEdges: .top)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

/// Eine Seite des Albums: neun Fächer mit feinen Nähten.
struct AlbumSheet<Pocket: View>: View {
    let cell: CGSize
    @ViewBuilder let pocket: (Int) -> Pocket

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: AlbumPage.radius, style: .continuous)
        VStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { column in
                        pocket(row * 3 + column)
                            .frame(width: cell.width, height: cell.height, alignment: .top)
                            .clipped()
                            .overlay { foil }
                    }
                }
            }
        }
        .background(AlbumPage.paper)
        .overlay { seams }
        .clipShape(shape)
        .background { shape.fill(AlbumPage.paper).shadow(color: KWStyle.shade.opacity(0.22), radius: 9, y: 5) }
    }

    /// Lichtstreifen der Klarsichtfolie.
    private var foil: some View {
        LinearGradient(gradient: AlbumPage.sheen, startPoint: .topLeading, endPoint: .bottomTrailing)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var seams: some View {
        let size = cell
        return Path { path in
            for step in 1...2 {
                let x = size.width * CGFloat(step), y = size.height * CGFloat(step)
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height * 3))
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width * 3, y: y))
            }
        }
        .stroke(.white.opacity(0.13), lineWidth: 1)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Karte im Fach, darunter mit klarem Abstand ihr Preis. Dahinter leuchtet leise die Farbe der Karte.
struct AlbumCard: View {
    let card: CollectedCard
    let width: CGFloat
    let cell: CGSize
    @State private var glow: Color?

    var body: some View {
        NavigationLink(value: CardStep.card(card)) {
            VStack(spacing: AlbumPage.priceGap) {
                FilledPocket(card: card, width: width)
                    .shadow(color: .black.opacity(0.4), radius: 5, y: 3)
                Text(BinderBook.caption(card))
                    .font(.system(size: BinderBook.captionSize, weight: .semibold)).monospacedDigit()
                    .foregroundStyle(card.priceBasis.isProven ? Color.white : KWStyle.muteOnColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: max(cell.width - 12, 30), height: BinderBook.captionHeight)
                    .accessibilityHidden(true)
            }
            .padding(.top, AlbumPage.top)
            .frame(width: cell.width, height: cell.height, alignment: .top)
            .background { light }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .task(id: card.id) { readColor() }
    }

    @ViewBuilder
    private var light: some View {
        if let glow {
            RadialGradient(colors: [glow.opacity(0.75), glow.opacity(0)], center: UnitPoint(x: 0.5, y: 0.45),
                           startRadius: 0, endRadius: max(cell.height * 0.56, 1))
        }
    }

    /// Die Farbe kommt aus dem kleinen gespeicherten Bild; graue Karten leuchten nicht.
    private func readColor() {
        guard let data = card.photo, let image = UIImage(data: data), let room = CardRoom.of(image) else {
            glow = nil
            return
        }
        glow = room.saturation > 0.2 ? Color(hue: room.hue, saturation: room.saturation, brightness: 0.55) : nil
    }
}

/// Leeres Fach: vertieft, in der Mitte die fehlende Nummer.
struct AlbumGap: View {
    var number: String?
    let width: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        shape
            .fill(Color(uiColor: KWStyle.uiColor(0x050718)).opacity(0.36))
            .overlay { shape.strokeBorder(.white.opacity(0.08), lineWidth: 1) }
            .overlay {
                if let number {
                    // Die Nummer wächst mit der Schrift, höchstens so weit, wie sie in die Tasche passt.
                    Text(number)
                        .font(.system(size: min(KWStyle.scaled(28, .title), width * 0.36), weight: .light)).monospacedDigit()
                        .foregroundStyle(KWStyle.muteOnColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(4)
                }
            }
            .frame(width: width, height: width / cardAspect)
            .padding(.top, AlbumPage.top)
    }
}
