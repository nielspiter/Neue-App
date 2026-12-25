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
    /// Nummer des Bildes in seiner Serie: leicht anderer Ausschnitt.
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

    /// "demo-ser-0-3" → 3; alles andere → 0 (Kopien sind gleich, Fotos im Durchgang ganz).
    static func variant(_ id: String) -> Int {
        guard id.hasPrefix("demo-ser-"), let last = id.split(separator: "-").last else { return 0 }
        return Int(last) ?? 0
    }

    var body: some View {
        if look.head.isEmpty {
            GeometryReader { geo in
                if let photo = Self.photo(look.palette) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        // Aus der Hand geschossen: Ausschnitt und Neigung wandern ein wenig.
                        .scaleEffect(1 + CGFloat(variant % 4) * 0.06)
                        .rotationEffect(.degrees(Double(variant % 4) * (variant % 2 == 0 ? 1.4 : -1.1)))
                        .blur(radius: look.flaw == .blurry ? geo.size.width * 0.03 : 0)
                        .brightness(look.flaw == .tooDark ? -0.42 : (look.flaw == .tooBright ? 0.36 : 0))
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else {
                    LStyle.tint
                }
            }
        } else {
            GeometryReader { geo in
                if look.head.contains(" ") {
                    DemoTicket(head: look.head, width: geo.size.width, height: geo.size.height)
                } else {
                    DemoOldScreenshot(kind: look.head, width: geo.size.width, height: geo.size.height)
                }
            }
        }
    }
}

/// Gezeichneter Beispiel-Screenshot. Jede Art hat ihre eigene Form und Farbe, damit man sie auch als kleines Bild auseinanderhält:
/// Bordkarte, Zug, Kino, Konzert, Code, Paket, Sendung, Tisch, Hotel, Gutschein, Packstation, Parken, Museum. Maße wachsen mit der Breite.
private struct DemoTicket: View {
    let head: String
    let width: CGFloat
    let height: CGFloat

    private var kind: String { head.split(separator: " ").first.map(String.init) ?? "" }
    private var u: CGFloat { width / 100 }
    private static func c(_ hex: UInt32) -> Color { DemoThumb.color(hex) }

    var body: some View {
        content
            .frame(width: width, height: height)
            .clipped()
    }

    @ViewBuilder private var content: some View {
        switch kind {
        case "OS": boardingPass
        case "ÖBB": train
        case "KINO": cinema
        case "STADTHALLE": concert
        case "CODE": code
        case "PAKETSHOP": parcel
        case "SENDUNG": tracking
        case "TISCH": table
        case "HOTEL": hotel
        case "GUTSCHEIN": voucher
        case "PACKSTATION": lockers
        case "PARKSCHEIN": parking
        default: museum
        }
    }

    private func word(_ text: String, _ size: CGFloat, _ color: Color, _ weight: Font.Weight = .bold) -> some View {
        Text(text).font(.system(size: size * u, weight: weight)).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.5)
    }

    private func sign(_ name: String, _ size: CGFloat, _ color: Color) -> some View {
        Image(systemName: name).font(.system(size: size * u)).foregroundStyle(color)
    }

    private func line(_ share: CGFloat, _ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 2 * u, style: .continuous).fill(color).frame(width: share * u, height: 5 * u)
    }

    private func bars(_ color: Color) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<26, id: \.self) { i in Rectangle().fill((i * 7 + i / 3) % 5 < 2 ? Color.clear : color) }
        }
    }

    /// „OS 211 VIE-BER“ → („VIE“, „BER“)
    private var route: [String] {
        (head.split(separator: " ").last ?? "").split(separator: "-").map(String.init)
    }

    private var boardingPass: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2 * u) {
                word(route.first ?? "", 30, .white)
                HStack(spacing: 6 * u) {
                    word(route.last ?? "", 30, .white)
                    sign("airplane", 15, Color.white.opacity(0.75))
                }
            }
            .padding(10 * u)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background(Self.c(0x1F4E5F))
            bars(Color(white: 0.1)).frame(height: height * 0.2).padding(10 * u).background(Color.white)
        }
    }

    private var train: some View {
        HStack(alignment: .center, spacing: 9 * u) {
            VStack(spacing: 0) {
                Circle().strokeBorder(Self.c(0x9C2F24), lineWidth: 4 * u).frame(width: 16 * u, height: 16 * u)
                Rectangle().fill(Self.c(0x9C2F24)).frame(width: 4 * u)
                Circle().fill(Self.c(0x9C2F24)).frame(width: 16 * u, height: 16 * u)
            }
            VStack(alignment: .leading, spacing: 0) {
                word("Wien", 19, Self.c(0x3A2521))
                line(30, Self.c(0xD5C4B4)).padding(.top, 4 * u)
                Spacer(minLength: 0)
                word("Graz", 19, Self.c(0x3A2521))
                line(36, Self.c(0xD5C4B4)).padding(.top, 4 * u)
            }
        }
        .padding(.vertical, 18 * u).padding(.horizontal, 9 * u)
        .frame(width: width, height: height, alignment: .leading)
        .background(Self.c(0xF5ECE1))
    }

    private var cinema: some View {
        VStack(spacing: 5 * u) {
            RoundedRectangle(cornerRadius: 2 * u).fill(Color.white).frame(width: 72 * u, height: 7 * u).padding(.bottom, 7 * u)
            ForEach(0..<5, id: \.self) { r in
                HStack(spacing: 5 * u) {
                    ForEach(0..<6, id: \.self) { c in
                        RoundedRectangle(cornerRadius: 2 * u).fill(r == 3 && (c == 2 || c == 3) ? Self.c(0xE8B04A) : Self.c(0x5E4A55))
                            .frame(width: 9 * u, height: 9 * u)
                    }
                }
            }
        }
        .frame(width: width, height: height)
        .background(Self.c(0x2B2028))
    }

    private var concert: some View {
        VStack(alignment: .leading, spacing: 0) {
            sign("music.mic", 34, Color.white.opacity(0.92))
            Spacer(minLength: 0)
            word("LIVE", 28, .white, .black)
            word("Reihe 7", 13, Color.white.opacity(0.85), .semibold)
        }
        .padding(11 * u)
        .frame(width: width, height: height, alignment: .leading)
        .background(LinearGradient(colors: [Self.c(0xD0593B), Self.c(0x6A2A55)], startPoint: .topLeading, endPoint: .bottomTrailing))
    }

    private var code: some View {
        VStack(alignment: .leading, spacing: 7 * u) {
            line(40, Color(white: 0.8))
            word("482 913", 22, Color(white: 0.1)).padding(9 * u)
                .background(RoundedRectangle(cornerRadius: 10 * u, style: .continuous).fill(Color(white: 0.89)))
        }
        .padding(.horizontal, 7 * u)
        .frame(width: width, height: height, alignment: .leading)
        .background(Color.white)
    }

    private var parcel: some View {
        VStack(spacing: 9 * u) {
            sign("shippingbox.fill", 42, Self.c(0x8A5A2B))
            bars(Self.c(0x3D2A17)).frame(width: 70 * u, height: height * 0.18)
        }
        .frame(width: width, height: height)
        .background(Self.c(0xF1D9A8))
    }

    private var tracking: some View {
        HStack(alignment: .top, spacing: 8 * u) {
            VStack(spacing: 0) {
                ForEach(0..<4, id: \.self) { i in
                    Circle().fill(i < 3 ? Self.c(0x3E7D5A) : Color(white: 0.82)).frame(width: 13 * u, height: 13 * u)
                    if i < 3 { Rectangle().fill(Self.c(0x3E7D5A).opacity(0.4)).frame(width: 3 * u, height: 14 * u) }
                }
            }
            VStack(alignment: .leading, spacing: 22 * u) {
                ForEach(0..<4, id: \.self) { i in line(i % 2 == 0 ? 54 : 38, Color(white: i == 0 ? 0.35 : 0.8)) }
            }
            .padding(.top, 4 * u)
        }
        .frame(width: width, height: height)
        .background(Color.white)
    }

    private var table: some View {
        VStack(spacing: 8 * u) {
            sign("fork.knife", 34, Self.c(0xF6EBDD))
            word("19:30", 26, Self.c(0xF6EBDD))
        }
        .frame(width: width, height: height)
        .background(Self.c(0x6B2F2A))
    }

    private var hotel: some View {
        VStack(spacing: 0) {
            sign("bed.double.fill", 38, .white).frame(width: width, height: height * 0.52).background(Self.c(0x5C7F8E))
            VStack(alignment: .leading, spacing: 6 * u) {
                line(64, Color(white: 0.3))
                line(46, Color(white: 0.8))
                line(54, Color(white: 0.8))
            }
            .frame(width: width, height: height * 0.48)
            .background(Color.white)
        }
    }

    private var voucher: some View {
        VStack(spacing: 2 * u) {
            word("−20", 34, Self.c(0x7A5410), .heavy)
            word("%", 26, Self.c(0x7A5410), .heavy)
        }
        .frame(width: 78 * u, height: height * 0.72)
        .overlay(RoundedRectangle(cornerRadius: 5 * u).strokeBorder(Self.c(0x7A5410), style: StrokeStyle(lineWidth: max(1, 3 * u), dash: [7 * u, 5 * u])))
        .frame(width: width, height: height)
        .background(Self.c(0xF6DD8E))
    }

    private var lockers: some View {
        VStack(spacing: 4 * u) {
            ForEach(0..<4, id: \.self) { r in
                HStack(spacing: 4 * u) {
                    ForEach(0..<3, id: \.self) { c in
                        RoundedRectangle(cornerRadius: 2 * u).fill(r == 1 && c == 1 ? Self.c(0xD8402F) : Self.c(0xF3C73E))
                    }
                }
            }
        }
        .padding(9 * u)
        .frame(width: width, height: height)
        .background(Self.c(0x4A4334))
    }

    private var parking: some View {
        VStack(spacing: 8 * u) {
            word("P", 58, .white).frame(width: 72 * u, height: 72 * u)
                .background(RoundedRectangle(cornerRadius: 9 * u, style: .continuous).fill(Self.c(0x2F62A8)))
            line(48, Color(white: 0.75))
        }
        .frame(width: width, height: height)
        .background(Color(white: 0.96))
    }

    private var museum: some View {
        VStack(spacing: 8 * u) {
            sign("building.columns.fill", 46, Self.c(0x4C5B3F))
            line(56, Self.c(0x4C5B3F).opacity(0.5))
        }
        .frame(width: width, height: height)
        .background(Self.c(0xDDE3D0))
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
