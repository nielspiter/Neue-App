import SwiftUI

/// Was in den Kammern steht: je Thema ein Ding aus dem Haushalt des Fuchses, gezeichnet wie er selbst (flache Formen, kein Rand).
/// Feld 64 × 64, der Boden liegt bei 64. Koordinaten nicht von Hand ändern.
enum DenArt {
    enum Tone {
        case leaf, leafDark, wood, woodDark, woodLight, rock, rockDark, glass, glow, orange, cream, scarf

        var value: Color {
            switch self {
            case .leaf: return .adaptive(light: 0x4FAE5B, dark: 0x4FAE5B)
            case .leafDark: return .adaptive(light: 0x3C9449, dark: 0x2F7D46)
            case .wood: return .adaptive(light: 0xB9794A, dark: 0xB9794A)
            case .woodDark: return .adaptive(light: 0x8A5430, dark: 0x8A5430)
            case .woodLight: return .adaptive(light: 0xDDA873, dark: 0xDDA873)
            case .rock: return .adaptive(light: 0xB4BED2, dark: 0x98A5C6)
            case .rockDark: return .adaptive(light: 0x8E9BB8, dark: 0x7583AA)
            case .glass: return .adaptive(light: 0xE8F3FF, dark: 0x46527E)
            case .glow: return .adaptive(light: 0xFFC94D, dark: 0xFFC94D)
            case .orange: return .adaptive(light: 0xEE6A2C, dark: 0xEE6A2C)
            case .cream: return .adaptive(light: 0xFFF4E4, dark: 0xFFF4E4)
            case .scarf: return .adaptive(light: 0x2F5DA8, dark: 0x4A7BCB)
            }
        }
    }

    struct Part {
        let path: Path
        let tone: Tone

        init(_ outline: String, _ tone: Tone) {
            path = FoxArt.path(outline)
            self.tone = tone
        }
    }

    static let size = CGSize(width: 64, height: 64)
    /// Die Blätter reichen von 6 bis 207: Das Feld ist so breit, dass links und rechts keines angeschnitten wird.
    static let bedSize = CGSize(width: 213, height: 34)

    static func parts(for theme: FindCategory) -> [Part] {
        switch theme {
        case .animals: return animals
        case .plants: return plants
        case .vehicles: return vehicles
        case .nature: return nature
        case .home: return home
        case .food: return food
        case .tech: return tech
        case .buildings: return buildings
        case .toys: return toys
        }
    }

    static let animals: [Part] = [
        Part("M8 59 C13.3 49.4 28.1 46.6 37.1 51.7 C29.9 60.1 16.8 63.4 8 59 Z", .leaf),
        Part("M58 60 C48.7 65.8 34.4 61.1 29 52.2 C39.4 48.4 52.4 51.9 58 60 Z", .leafDark),
        Part("M18 55 C19.5 45.6 30.6 38.9 39.6 40.5 C36.2 49.5 26.5 56 18 55 Z", .leaf),
        Part("M48 57 C38.9 59.1 29 51.4 27.5 42.7 C36.9 42.4 46.1 48.8 48 57 Z", .leafDark),
        Part("M17.6 54.3 L35.2 43.4 L18.4 55.7 Z", .leafDark),
        Part("M47.5 57.7 L31.6 45.5 L48.5 56.3 Z", .leaf),
        Part("M12 61 C21.6 53.5 41.6 53.1 51.9 58.9 C40.3 65.1 22.3 66.1 12 61 Z", .woodLight),
        Part("M12 60.2 L44 59.3 L12 61.8 Z", .wood)
    ]

    static let plants: [Part] = [
        Part("M30.5 44 C30 34 30 28 31 18 L33.5 18 C33 28 33.5 34 33.5 44 Z", .leafDark),
        Part("M32 31 C31.4 21.3 40.6 15.2 49.3 17.5 C48.1 26.6 40.3 32.7 32 31 Z", .leaf),
        Part("M32 36 C23.6 39.6 15.1 33.4 14.2 24.9 C22.7 23.1 30.7 28.1 32 36 Z", .leafDark),
        Part("M32 20 C26.3 14.7 28.5 6.4 35 3.3 C39.2 9.2 37.9 16.7 32 20 Z", .leaf),
        Part("M17 45 L47 45 L43 61 C42.5 63 41 64 39 64 L25 64 C23 64 21.5 63 21 61 Z", .wood),
        Part("M17 40 L47 40 C48.6 40 50 41.4 50 43 L50 45 C50 46.6 48.6 48 47 48 L17 48 C15.3 48 14 46.6 14 45 L14 43 C14 41.4 15.3 40 17 40 Z", .woodLight)
    ]

    static let vehicles: [Part] = [
        Part("M55 41 C55 53.7 44.7 64 32 64 C19.3 64 9 53.7 9 41 C9 28.3 19.3 18 32 18 C44.7 18 55 28.3 55 41 Z", .woodDark),
        Part("M52 41 C52 52 43 61 32 61 C21 61 12 52 12 41 C12 30 21 21 32 21 C43 21 52 30 52 41 Z", .wood),
        Part("M47.5 41 C47.5 49.6 40.6 56.5 32 56.5 C23.4 56.5 16.5 49.6 16.5 41 C16.5 32.4 23.4 25.5 32 25.5 C40.6 25.5 47.5 32.4 47.5 41 Z", .woodLight),
        Part("M31 24 L33 24 C33.5 24 34 24.4 34 25 L34 57 C34 57.5 33.5 58 33 58 L31 58 C30.4 58 30 57.5 30 57 L30 25 C30 24.4 30.4 24 31 24 Z", .woodDark),
        Part("M16 39 L48 39 C48.5 39 49 39.5 49 40 L49 42 C49 42.5 48.5 43 48 43 L16 43 C15.4 43 15 42.5 15 42 L15 40 C15 39.5 15.4 39 16 39 Z", .woodDark),
        Part("M38 41 C38 44.3 35.3 47 32 47 C28.7 47 26 44.3 26 41 C26 37.7 28.7 35 32 35 C35.3 35 38 37.7 38 41 Z", .woodDark),
        Part("M34.6 41 C34.6 42.4 33.4 43.6 32 43.6 C30.6 43.6 29.4 42.4 29.4 41 C29.4 39.6 30.6 38.4 32 38.4 C33.4 38.4 34.6 39.6 34.6 41 Z", .glow)
    ]

    static let nature: [Part] = [
        Part("M56 56.5 C56 60.6 44.8 64 31 64 C17.2 64 6 60.6 6 56.5 C6 52.4 17.2 49 31 49 C44.8 49 56 52.4 56 56.5 Z", .rockDark),
        Part("M51 42.6 C51.2 46.1 43.3 49.5 33.3 50 C23.4 50.5 15.2 48 15 44.4 C14.8 40.9 22.7 37.5 32.7 37 C42.6 36.5 50.8 39 51 42.6 Z", .rock),
        Part("M43.5 32.9 C43.3 35.9 37.3 38 30.1 37.5 C23 37 17.3 34.1 17.5 31.1 C17.7 28.1 23.7 26 30.9 26.5 C38 27 43.7 29.9 43.5 32.9 Z", .rockDark),
        Part("M40.5 21.8 C40.7 24.2 37.1 26.6 32.4 27 C27.7 27.4 23.7 25.7 23.5 23.2 C23.3 20.8 26.9 18.4 31.6 18 C36.3 17.6 40.3 19.3 40.5 21.8 Z", .rock),
        Part("M52 64 C49.5 59.1 52.5 52.2 57.1 49.9 C58.6 55.2 56.3 61.6 52 64 Z", .leaf),
        Part("M54 64 C53.9 59.4 58.6 55.6 62.9 56 C62.1 60.5 58.1 64.1 54 64 Z", .leafDark)
    ]

    static let home: [Part] = [
        Part("M24 16 L42 16 C42 24 39 28 36 28 L30 28 C27 28 24 24 24 16 Z", .scarf),
        Part("M41.5 18 C49 17 48 26 40 25.5 L40.5 23.3 C45 23.6 45.5 20 41.3 20.3 Z", .scarf),
        Part("M25 16 L41 16 C41.5 16 42 16.4 42 17 L42 17.5 C42 18.1 41.5 18.5 41 18.5 L25 18.5 C24.4 18.5 24 18.1 24 17.5 L24 17 C24 16.4 24.4 16 25 16 Z", .scarf),
        Part("M9 28 L55 28 C56.6 28 58 29.4 58 31 L58 32 C58 33.6 56.6 35 55 35 L9 35 C7.3 35 6 33.6 6 32 L6 31 C6 29.4 7.3 28 9 28 Z", .wood),
        Part("M12 35 L18 35 L16 64 L10 64 Z", .woodDark),
        Part("M46 35 L52 35 L54 64 L48 64 Z", .woodDark),
        Part("M15.5 46 L48.5 46 C49.3 46 50 46.7 50 47.5 L50 48.5 C50 49.3 49.3 50 48.5 50 L15.5 50 C14.7 50 14 49.3 14 48.5 L14 47.5 C14 46.7 14.7 46 15.5 46 Z", .woodLight)
    ]

    static let food: [Part] = [
        Part("M13.1 32.7 C11.6 43.6 16.8 49.4 19.4 52.8 C22.7 50.3 29.4 46.1 30.9 35.3 Z", .woodLight),
        Part("M21.3 27.8 L23.3 21.1 L26.2 22 L24.3 28.3 Z", .woodDark),
        Part("M11 33.5 C12.5 22.6 34.3 25.6 32.8 36.5 C27.5 38.3 15.6 36.6 11 33.5 Z", .wood),
        Part("M34.1 36.6 C36 47.4 42.8 51.3 46.3 53.7 C48.7 50.2 53.8 44.3 51.9 33.4 Z", .woodLight),
        Part("M40.5 29.4 L40.3 22.3 L43.3 22.3 L43.4 28.8 Z", .woodDark),
        Part("M32.3 37.9 C30.4 27.1 52.1 23.2 54 34.1 C49.5 37.4 37.7 39.5 32.3 37.9 Z", .wood),
        Part("M8 44 L56 44 C56 57 47 64 38 64 L26 64 C17 64 8 57 8 44 Z", .woodDark),
        Part("M8.5 41 L55.5 41 C57.4 41 59 42.6 59 44.5 L59 44.5 C59 46.4 57.4 48 55.5 48 L8.5 48 C6.6 48 5 46.4 5 44.5 L5 44.5 C5 42.6 6.6 41 8.5 41 Z", .wood)
    ]

    static let tech: [Part] = [
        Part("M29 8 L35 8 L36 16 L42 18.5 L48 13.5 L52.5 18 L47.5 24 L50 30 L58 31 L58 37 L50 38 L6 38 L6 31 L14 30 L16.5 24 L11.5 18 L16 13.5 L22 18.5 L28 16 Z", .rockDark),
        Part("M40 33 C40 37.4 36.4 41 32 41 C27.6 41 24 37.4 24 33 C24 28.6 27.6 25 32 25 C36.4 25 40 28.6 40 33 Z", .glass),
        Part("M11 38 L53 38 C54.6 38 56 39.4 56 41 L56 61 C56 62.6 54.6 64 53 64 L11 64 C9.3 64 8 62.6 8 61 L8 41 C8 39.4 9.3 38 11 38 Z", .wood),
        Part("M9 46 L55 46 C55.5 46 56 46.5 56 47 L56 47.5 C56 48 55.5 48.5 55 48.5 L9 48.5 C8.4 48.5 8 48 8 47.5 L8 47 C8 46.5 8.4 46 9 46 Z", .woodDark),
        Part("M9 55 L55 55 C55.5 55 56 55.5 56 56 L56 56.5 C56 57 55.5 57.5 55 57.5 L9 57.5 C8.4 57.5 8 57 8 56.5 L8 56 C8 55.5 8.4 55 9 55 Z", .woodDark),
        Part("M14 36 L16 36 C17.1 36 18 36.9 18 38 L18 62 C18 63.1 17.1 64 16 64 L14 64 C12.9 64 12 63.1 12 62 L12 38 C12 36.9 12.9 36 14 36 Z", .woodLight),
        Part("M48 36 L50 36 C51.1 36 52 36.9 52 38 L52 62 C52 63.1 51.1 64 50 64 L48 64 C46.9 64 46 63.1 46 62 L46 38 C46 36.9 46.9 36 48 36 Z", .woodLight)
    ]

    static let buildings: [Part] = [
        Part("M10 34 L20 34 C21.1 34 22 34.9 22 36 L22 62 C22 63.1 21.1 64 20 64 L10 64 C8.9 64 8 63.1 8 62 L8 36 C8 34.9 8.9 34 10 34 Z", .wood),
        Part("M44 34 L54 34 C55.1 34 56 34.9 56 36 L56 62 C56 63.1 55.1 64 54 64 L44 64 C42.9 64 42 63.1 42 62 L42 36 C42 34.9 42.9 34 44 34 Z", .wood),
        Part("M6 34 C6 17 18 12 32 12 C46 12 58 17 58 34 L43 34 C43 27 38 24 32 24 C26 24 21 27 21 34 Z", .rock),
        Part("M7 32 L20 32 C21.1 32 22 32.9 22 34 L22 35 C22 36.1 21.1 37 20 37 L7 37 C5.9 37 5 36.1 5 35 L5 34 C5 32.9 5.9 32 7 32 Z", .rockDark),
        Part("M44 32 L57 32 C58.1 32 59 32.9 59 34 L59 35 C59 36.1 58.1 37 57 37 L44 37 C42.9 37 42 36.1 42 35 L42 34 C42 32.9 42.9 32 44 32 Z", .rockDark),
        Part("M9 48 L21 48 C21.6 48 22 48.5 22 49 L22 49.5 C22 50 21.6 50.5 21 50.5 L9 50.5 C8.4 50.5 8 50 8 49.5 L8 49 C8 48.5 8.4 48 9 48 Z", .woodDark),
        Part("M43 48 L55 48 C55.5 48 56 48.5 56 49 L56 49.5 C56 50 55.5 50.5 55 50.5 L43 50.5 C42.5 50.5 42 50 42 49.5 L42 49 C42 48.5 42.5 48 43 48 Z", .woodDark)
    ]

    static let toys: [Part] = [
        Part("M54 42 C54 54.2 44.2 64 32 64 C19.8 64 10 54.2 10 42 C10 29.8 19.8 20 32 20 C44.2 20 54 29.8 54 42 Z", .scarf),
        Part("M12.5 32 C25 38 39 38 51.5 32 C53.5 36.5 54.3 41 53.8 46 C40 52 24 52 10.2 46 C9.7 41 10.5 36.5 12.5 32 Z", .cream),
        Part("M32 28.6 L35.5 37.6 L45 38.2 L37.7 44.3 L40 53.6 L32 48.5 L24 53.6 L26.3 44.3 L19 38.2 L28.5 37.6 Z", .glow)
    ]

    static let lantern: [Part] = [
        Part("M22 18 C22 4 42 4 42 18 L39.5 18 C39.5 7.5 24.5 7.5 24.5 18 Z", .woodDark),
        Part("M24 22 L40 22 C43.3 22 46 24.7 46 28 L46 50 C46 53.3 43.3 56 40 56 L24 56 C20.7 56 18 53.3 18 50 L18 28 C18 24.7 20.7 22 24 22 Z", .glass),
        Part("M32 28 C37 35 40 39 40 44 C40 49 36.5 52 32 52 C27.5 52 24 49 24 44 C24 39 27 35 32 28 Z", .glow),
        Part("M32 37 C35 41 36.5 43.5 36.5 46.5 C36.5 50 34.5 52 32 52 C29.5 52 27.5 50 27.5 46.5 C27.5 43.5 29 41 32 37 Z", .orange),
        Part("M18 17 L46 17 C47.6 17 49 18.4 49 20 L49 21 C49 22.6 47.6 24 46 24 L18 24 C16.4 24 15 22.6 15 21 L15 20 C15 18.4 16.4 17 18 17 Z", .wood),
        Part("M16 55 L48 55 C49.6 55 51 56.4 51 58 L51 61 C51 62.6 49.6 64 48 64 L16 64 C14.3 64 13 62.6 13 61 L13 58 C13 56.4 14.3 55 16 55 Z", .wood),
        Part("M18 23 L19 23 C19.6 23 20 23.4 20 24 L20 55 C20 55.5 19.6 56 19 56 L18 56 C17.4 56 17 55.5 17 55 L17 24 C17 23.4 17.4 23 18 23 Z", .woodDark),
        Part("M45 23 L46 23 C46.5 23 47 23.4 47 24 L47 55 C47 55.5 46.5 56 46 56 L45 56 C44.5 56 44 55.5 44 55 L44 24 C44 23.4 44.5 23 45 23 Z", .woodDark)
    ]

    static let bed: [Part] = [
        Part("M6 27 C12.6 18.2 29.2 14.7 39 18.8 C30.4 26.7 15.6 30.4 6 27 Z", .leaf),
        Part("M27 28 C34.6 20 51.5 18.6 60.7 23.9 C51.3 30.7 36.1 32.5 27 28 Z", .leafDark),
        Part("M48 29 C54.6 20.2 71.2 16.7 81 20.8 C72.4 28.7 57.6 32.4 48 29 Z", .leaf),
        Part("M69 27 C76.6 19 93.5 17.6 102.7 22.9 C93.3 29.7 78.1 31.5 69 27 Z", .leafDark),
        Part("M90 28 C96.6 19.2 113.2 15.7 123 19.8 C114.4 27.7 99.6 31.4 90 28 Z", .leaf),
        Part("M111 29 C118.6 21 135.5 19.6 144.7 24.9 C135.3 31.7 120.1 33.5 111 29 Z", .leafDark),
        Part("M132 27 C138.6 18.2 155.2 14.7 165 18.8 C156.4 26.7 141.6 30.4 132 27 Z", .leaf),
        Part("M153 28 C160.6 20 177.5 18.6 186.7 23.9 C177.3 30.7 162.1 32.5 153 28 Z", .leafDark),
        Part("M174 29 C180.6 20.2 197.2 16.7 207 20.8 C198.4 28.7 183.6 32.4 174 29 Z", .leaf),
        Part("M10 30 C17.4 23.7 33.4 22.6 41.8 26.7 C32.7 32 18.4 33.5 10 30 Z", .leaf),
        Part("M32 30 C40.4 25.2 56.3 27.2 63.9 32.8 C53.9 36.3 39.6 35.1 32 30 Z", .woodLight),
        Part("M54 30 C62.4 25.1 78.3 26.7 85.9 32.2 C76 36 61.7 34.9 54 30 Z", .leafDark),
        Part("M76 30 C84.3 24.9 100.2 26.3 108 31.7 C98.1 35.6 83.8 34.8 76 30 Z", .leaf),
        Part("M98 30 C106.2 24.8 122.2 25.9 130 31.1 C120.2 35.2 105.8 34.7 98 30 Z", .leaf),
        Part("M120 30 C128.1 24.6 144.1 25.5 152 30.6 C142.3 34.8 127.9 34.5 120 30 Z", .woodLight),
        Part("M142 30 C150 24.5 166 25.1 174 30 C164.4 34.4 150 34.4 142 30 Z", .leafDark),
        Part("M164 30 C171.9 24.4 187.9 24.6 196 29.4 C186.5 34 172.1 34.3 164 30 Z", .leaf)
    ]
}

/// Zeichnet ein Ding des Fuchses; die Höhe folgt der Breite.
struct DenDrawing: View {
    let parts: [DenArt.Part]
    var box = DenArt.size
    let width: CGFloat
    /// Beim Wechsel zwischen hell und dunkel neu zeichnen.
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let _ = scheme
        let scale = width / box.width
        Canvas { context, _ in
            context.scaleBy(x: scale, y: scale)
            for part in parts { context.fill(part.path, with: .color(part.tone.value)) }
        }
        .frame(width: width, height: box.height * scale)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Boden einer Kammer: Darauf steht alles, was in ihr liegt.
struct DenFloor: View {
    static let height: CGFloat = 3

    var body: some View {
        Capsule()
            .fill(Color.denFloor)
            .frame(height: Self.height)
            .accessibilityHidden(true)
    }
}

/// Der Fuchs schläft eingerollt auf seinem Blattlager, daneben brennt die Laterne.
struct FoxBed: View {
    var width: CGFloat = 128

    var body: some View {
        ZStack(alignment: .bottom) {
            DenDrawing(parts: DenArt.bed, box: DenArt.bedSize, width: width * 1.49)
            FoxView(pose: .curl, width: width)
                .padding(.bottom, width * 0.07)
        }
        .accessibilityHidden(true)
    }
}
