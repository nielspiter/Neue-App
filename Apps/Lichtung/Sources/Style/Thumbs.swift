import SwiftUI
import UIKit

/// Vorschaubild eines Bildes oder Videos: echtes Bild aus der Mediathek oder (Demo) ein Beispiel.
struct AssetThumb: View {
    let item: LibItem
    var contentMode: ContentMode = .fill
    @State private var image: UIImage?
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let demo = item.demo {
                    DemoThumb(look: demo, variant: DemoThumb.variant(item.id))
                } else if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else {
                    LStyle.tint
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            .task(id: item.id) {
                guard item.demo == nil else { return }
                let side = max(geo.size.width, geo.size.height) * displayScale
                image = await ThumbLoader.image(id: item.id, side: max(120, side))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Beispielbild für den Demo-Modus: gemeinfreies Foto (Resources/DemoPhotos/LIZENZEN.md) oder gezeichneter Screenshot.
struct DemoThumb: View {
    let look: DemoLook
    /// Nummer des Bildes in seiner Serie: leicht anderer Ausschnitt, manche unscharf.
    var variant = 0

    static let photos = ["demo-pasta", "demo-kaefer", "demo-fruehstueck", "demo-hund", "demo-salat", "demo-katze", "demo-pusteblume"]
    private static var cache: [String: UIImage] = [:]

    static func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    @MainActor static func photo(_ palette: Int) -> UIImage? {
        let name = photos[((palette % photos.count) + photos.count) % photos.count]
        if let hit = cache[name] { return hit }
        guard let path = Bundle.main.path(forResource: name, ofType: "jpg"), let image = UIImage(contentsOfFile: path) else { return nil }
        cache[name] = image
        return image
    }

    /// "demo-ser-0-3" → 3, bei den übrigen Serien nur 0…2 (nie unscharf); alles andere → 0 (Kopien sind gleich, Fotos im Durchgang ganz).
    static func variant(_ id: String) -> Int {
        guard id.hasPrefix("demo-ser-"), let last = id.split(separator: "-").last else { return 0 }
        let n = Int(last) ?? 0
        return id.hasPrefix("demo-ser-0-") ? n : n % 3
    }

    var body: some View {
        if look.head.isEmpty {
            GeometryReader { geo in
                if let photo = Self.photo(look.palette) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .scaleEffect(1.06 + CGFloat(variant % 3) * 0.05)
                        .offset(x: CGFloat(variant % 4) * geo.size.width * 0.012, y: CGFloat(variant % 3) * geo.size.height * -0.01)
                        .blur(radius: variant == 3 || variant == 6 ? geo.size.width * 0.008 : 0)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else {
                    LStyle.tint
                }
            }
        } else {
            GeometryReader { geo in
                if look.head.contains(" ") {
                    DemoScreenshot(head: look.head, width: geo.size.width, height: geo.size.height)
                } else {
                    DemoOldScreenshot(kind: look.head, width: geo.size.width, height: geo.size.height)
                }
            }
        }
    }
}

/// Gezeichneter Beispiel-Screenshot: oben die Kopfzeile, groß der Inhalt, unten ein Strichcode. Maße wachsen mit der Breite.
private struct DemoScreenshot: View {
    let head: String
    let width: CGFloat
    let height: CGFloat

    private var parts: [String] { head.split(separator: " ").map(String.init) }
    /// „OS 211 VIE-BER“ → („VIE“, „BER“)
    private var route: (String, String)? {
        guard let last = parts.last, last.contains("-"), last.count == 7 else { return nil }
        let r = last.split(separator: "-").map(String.init)
        return r.count == 2 ? (r[0], r[1]) : nil
    }

    var body: some View {
        let u = width / 100
        VStack(alignment: .leading, spacing: 5 * u) {
            Text(route == nil ? (parts.first ?? "") : parts.dropLast().joined(separator: " "))
                .font(.system(size: 7 * u, weight: .semibold))
                .foregroundStyle(Color(white: 0.35))
                .padding(.top, 9 * u)
            if let route {
                HStack(spacing: 3 * u) {
                    Text(route.0)
                    Image(systemName: "airplane").font(.system(size: 9 * u))
                    Text(route.1)
                }
                .font(.system(size: 18 * u, weight: .bold))
                .minimumScaleFactor(0.6)
                HStack {
                    ForEach(["Gate C36", "14A", "06:55"], id: \.self) { Text($0); if $0 != "06:55" { Spacer(minLength: 0) } }
                }
                .font(.system(size: 6.5 * u, weight: .medium))
            } else {
                Text(parts.dropFirst().joined(separator: " ")).font(.system(size: 13 * u, weight: .bold)).lineLimit(2).minimumScaleFactor(0.5)
            }
            Spacer(minLength: 0)
            HStack(spacing: 0) {
                ForEach(0..<34, id: \.self) { i in
                    Rectangle().fill((i * 7 + i / 3) % 5 < 2 ? Color.clear : Color(white: 0.08))
                }
            }
            .frame(height: max(4, min(26 * u, height * 0.22)))
            .padding(.bottom, 12 * u)
        }
        .lineLimit(1)
        .foregroundStyle(Color(white: 0.08))
        .padding(.horizontal, 7 * u)
        .frame(width: width, height: height, alignment: .topLeading)
        .background(Color(red: 0.80, green: 0.89, blue: 0.99))
        .clipped()
    }
}

/// Gezeichneter alter Screenshot ohne Datum: Notiz, Karte, Chat, Rezept, Shop, Spiel, Wetter.
private struct DemoOldScreenshot: View {
    let kind: String
    let width: CGFloat
    let height: CGFloat

    private func bar(_ share: CGFloat, _ h: CGFloat = 5, _ color: Color = Color(white: 0.80)) -> some View {
        RoundedRectangle(cornerRadius: h * width / 200, style: .continuous).fill(color)
            .frame(width: width * share, height: h * width / 100)
    }

    var body: some View {
        let u = width / 100
        content(u)
            .frame(width: width, height: height, alignment: .top)
            .background(ground)
            .clipped()
    }

    private static let dots: [UInt32] = [0xF2B134, 0xE5484D, 0x4CC38A, 0x5B8DEF]
    private static func dot(_ row: Int, _ column: Int) -> Color { DemoThumb.color(dots[(row * 3 + column * 2) % 4]) }

    /// Breite einer Chat-Blase in Hundertsteln.
    private static func bubble(_ i: Int) -> CGFloat { CGFloat(48 + (i * 17) % 24) }

    private var ground: Color {
        switch kind {
        case "KARTE": return DemoThumb.color(0xDCEBDD)
        case "SPIEL": return DemoThumb.color(0x2B2F4A)
        case "WETTER": return DemoThumb.color(0x7DB3E8)
        default: return .white
        }
    }

    @ViewBuilder private func content(_ u: CGFloat) -> some View {
        switch kind {
        case "KARTE":
            ZStack {
                Rectangle().fill(Color.white).frame(width: 9 * u, height: height * 1.4).rotationEffect(.degrees(28))
                Rectangle().fill(Color.white).frame(width: 6 * u, height: height * 1.4).rotationEffect(.degrees(-50))
                Rectangle().fill(DemoThumb.color(0xA9CDF2)).frame(width: 130 * u, height: 16 * u).rotationEffect(.degrees(-14)).offset(y: 42 * u)
                Image(systemName: "mappin.circle.fill").font(.system(size: 22 * u)).foregroundStyle(DemoThumb.color(0xE5484D))
            }
            .frame(width: width, height: height)
        case "CHAT":
            VStack(spacing: 6 * u) {
                ForEach(0..<5, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 7 * u, style: .continuous)
                        .fill(i % 2 == 0 ? Color(white: 0.91) : DemoThumb.color(0x5BB974))
                        .frame(width: Self.bubble(i) * u, height: 14 * u)
                        .frame(maxWidth: .infinity, alignment: i % 2 == 0 ? .leading : .trailing)
                }
            }
            .padding(.horizontal, 8 * u).padding(.top, 18 * u)
        case "SPIEL":
            VStack(spacing: 4 * u) {
                ForEach(0..<6, id: \.self) { r in
                    HStack(spacing: 4 * u) {
                        ForEach(0..<5, id: \.self) { c in
                            Circle().fill(Self.dot(r, c)).frame(width: 12 * u, height: 12 * u)
                        }
                    }
                }
            }
            .padding(.top, 20 * u)
        case "WETTER":
            VStack(spacing: 4 * u) {
                Image(systemName: "cloud.sun.fill").font(.system(size: 26 * u)).foregroundStyle(.white)
                Text("17°").font(.system(size: 30 * u, weight: .light)).foregroundStyle(.white)
                ForEach(0..<3, id: \.self) { _ in bar(0.7, 4, Color.white.opacity(0.5)) }
            }
            .padding(.top, 18 * u)
        case "REZEPT", "SHOP":
            VStack(alignment: .leading, spacing: 6 * u) {
                if let photo = DemoThumb.photo(kind == "REZEPT" ? 4 : 0), kind == "REZEPT" {
                    Image(uiImage: photo).resizable().scaledToFill().frame(width: width, height: 62 * u).clipped()
                } else {
                    Image(systemName: "handbag.fill").font(.system(size: 34 * u)).foregroundStyle(DemoThumb.color(0xB98A5E))
                        .frame(width: width, height: 62 * u).background(Color(white: 0.95))
                }
                Group { bar(0.7, 7, Color(white: 0.35)); bar(0.5); bar(0.8); bar(0.62) }.padding(.leading, 8 * u)
            }
        default:
            VStack(alignment: .leading, spacing: 7 * u) {
                bar(0.55, 8, Color(white: 0.25))
                ForEach(0..<7, id: \.self) { i in bar(0.5 + CGFloat((i * 13) % 32) / 100) }
            }
            .padding(.horizontal, 8 * u).padding(.top, 16 * u)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
