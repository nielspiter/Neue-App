import SwiftUI

/// Vier Beispielmenschen (mit KI erzeugt, es gibt sie nicht; siehe QUELLEN.md). Jedes Bild zeigt dasselbe Gesicht mit einem Strickpullover oder Tuch,
/// dessen Umriss und Falten eigene Bilder sind: So bekommt das Tuch jede Farbe, das Gesicht bleibt unverändert.
enum SamplePerson: Int, CaseIterable, Identifiable {
    case one = 1, two, three, four

    var id: Int { rawValue }
    var photo: String { "person-\(rawValue)" }
    /// Umriss des Tuchs als Deckkraft: Kinn, Hals und Haar sind ausgespart.
    var cloth: String { "tuch-\(rawValue)" }
    /// Schatten (schwarz) und Licht (weiß) der Falten; dazwischen durchsichtig, dort steht die reine Farbe.
    var folds: String { "falten-\(rawValue)" }

    /// Alle Bilder haben das Seitenverhältnis 2 zu 3.
    static let imageSize = CGSize(width: 1024, height: 1536)

    /// Vermessene Lage des Gesichts, wie sie Vision für ein eigenes Foto liefert.
    var face: FaceSpot {
        switch self {
        case .one: return FaceSpot(chin: CGPoint(x: 0.527, y: 0.622), height: 0.316)
        case .two: return FaceSpot(chin: CGPoint(x: 0.510, y: 0.642), height: 0.372)
        case .three: return FaceSpot(chin: CGPoint(x: 0.525, y: 0.643), height: 0.332)
        case .four: return FaceSpot(chin: CGPoint(x: 0.530, y: 0.668), height: 0.353)
        }
    }

    /// Mitte des Halsausschnitts, Anteil der Bildhöhe: Darunter ist in der Bildmitte nur noch Tuch.
    var collar: CGFloat {
        switch self {
        case .one: return 0.773
        case .two: return 0.701
        case .three: return 0.694
        case .four: return 0.754
        }
    }
}

/// Ein Beispielmensch mit einem Tuch in einer Farbe oder mehreren nebeneinander.
struct SampleFace: View {
    var person: SamplePerson = .one
    let colors: [UInt32]
    let size: CGSize

    var body: some View {
        let frame = DrapeLayout.sample(person, view: size).imageFrame
        ZStack(alignment: .topLeading) {
            placed(person.photo, frame)
            cloth
                .overlay(alignment: .topLeading) { placed(person.folds, frame) }
                .mask(alignment: .topLeading) { placed(person.cloth, frame) }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .animation(.easeInOut(duration: 0.2), value: colors)
        .accessibilityHidden(true)
    }

    private func placed(_ name: String, _ frame: CGRect) -> some View {
        Image(name)
            .resizable()
            .frame(width: frame.width, height: frame.height)
            .offset(x: frame.minX, y: frame.minY)
    }

    /// Jede Farbe beginnt an ihrer Kante und reicht bis rechts; die nächste liegt darüber. So bleibt keine Fuge.
    private var cloth: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                Color(hex: color).padding(.leading, size.width * CGFloat(index) / CGFloat(max(colors.count, 1)))
            }
        }
        .frame(width: size.width, height: size.height)
    }
}

/// Kennzeichnet ein mitgeliefertes Bild; ein eigenes Foto trägt das Schild nie.
struct SampleTag: View {
    var body: some View {
        Text(T("common.example"))
            .font(Face.fixed(13, .medium))
            .foregroundStyle(Color(hex: 0x16161A))
            .lineLimit(1)
            .padding(.horizontal, 9)
            .frame(height: 25)
            .background(Color.white.opacity(0.88), in: Capsule())
    }
}

/// Begrüßung (dort als Beispielbilder benannt): vier Menschen mit verschiedener Haut, jeder mit einem Tuch der Jahreszeit, deren Streifen darunter hängen.
struct SampleFaces: View {
    let height: CGFloat

    /// Dieselbe Reihenfolge wie `Season.allCases`.
    static let row: [SamplePerson] = [.three, .four, .one, .two]
    static let types: [SeasonType] = [.brightSpring, .coolSummer, .softAutumn, .coolWinter]

    var body: some View {
        GeometryReader { proxy in
            let gap: CGFloat = 6
            let width = max(1, (proxy.size.width - gap * 3) / 4)
            HStack(spacing: gap) {
                ForEach(Array(Self.row.enumerated()), id: \.element) { index, person in
                    SampleFace(person: person, colors: [Self.types[index].signature], size: CGSize(width: width, height: height))
                }
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}
