import SwiftUI

/// Vier Beispielmenschen (mit KI erzeugt, es gibt sie nicht; siehe QUELLEN.md). Jedes Bild zeigt dasselbe Gesicht im Strickpullover,
/// dessen Umriss und Falten eigene Bilder sind: So bekommt der Pullover jede Farbe, das Gesicht bleibt unverändert.
enum SamplePerson: Int, CaseIterable, Identifiable {
    case one = 1, two, three, four

    var id: Int { rawValue }
    var photo: String { "person-\(rawValue)" }
    /// Umriss des Pullovers als Deckkraft: Kinn, Hals und Haar sind ausgespart.
    var cloth: String { "tuch-\(rawValue)" }
    /// Schatten (schwarz) und Licht (weiß) der Falten; dazwischen durchsichtig, dort steht die reine Farbe.
    var folds: String { "falten-\(rawValue)" }

    /// Alle Bilder haben das Seitenverhältnis 2 zu 3.
    static let imageSize = CGSize(width: 1024, height: 1536)

    /// Vermessene Lage des Gesichts, wie sie Vision für ein eigenes Foto liefert.
    var face: FaceSpot {
        switch self {
        case .one: return FaceSpot(chin: CGPoint(x: 0.522, y: 0.610), height: 0.217)
        case .two: return FaceSpot(chin: CGPoint(x: 0.510, y: 0.642), height: 0.372)
        case .three: return FaceSpot(chin: CGPoint(x: 0.525, y: 0.643), height: 0.332)
        case .four: return FaceSpot(chin: CGPoint(x: 0.530, y: 0.668), height: 0.353)
        }
    }

    /// Scheitel, Anteil der Bildhöhe. Nur bei der ersten Person: Sie allein steht groß in Ergebnis, Anprobe und Tücher-Test, und ihr
    /// Pullover berührt die Seiten des Bildes nicht.
    var crown: CGFloat? { self == .one ? 0.195 : nil }

    /// Mitte des Halsausschnitts, Anteil der Bildhöhe: Darunter ist in der Bildmitte nur noch Stoff.
    var collar: CGFloat {
        switch self {
        case .one: return 0.724
        case .two: return 0.794
        case .three: return 0.800
        case .four: return 0.824
        }
    }
}

/// Ein Beispielmensch im Pullover in einer Farbe oder mehreren nebeneinander.
struct SampleFace: View {
    var person: SamplePerson = .one
    let colors: [UInt32]
    let size: CGSize
    /// Kante zwischen zwei Farben, Anteil der Breite; `nil` = zwei Hälften ohne Naht.
    var split: CGFloat? = nil
    /// Luft über dem Scheitel, wenn das Gesicht so groß wie möglich sein soll.
    var headroom: CGFloat? = nil

    var body: some View {
        let frame = DrapeLayout.sample(person, view: size, headroom: headroom).imageFrame
        ZStack(alignment: .topLeading) {
            // Ist das Bild schmaler als die Fläche, läuft sein Hintergrund an beiden Seiten weiter.
            if frame.minX > 0 { side(frame, at: frame.minX - frame.width * Self.stretch + 1) }
            if frame.maxX < size.width { side(frame, at: frame.maxX - 1) }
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

    private static let stretch: CGFloat = 8

    /// Dasselbe Bild gespiegelt und so breit gezogen, dass nur sein äußerster Rand zu sehen ist: reiner Hintergrund ohne Kante.
    private func side(_ frame: CGRect, at x: CGFloat) -> some View {
        Image(person.photo)
            .resizable()
            .frame(width: frame.width * Self.stretch, height: frame.height)
            .scaleEffect(x: -1, y: 1)
            .offset(x: x, y: frame.minY)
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
                Color(hex: color).padding(.leading, start(index))
            }
            // Die Naht liegt nur auf dem Stoff, nie auf dem Gesicht.
            if split != nil, colors.count == 2 {
                Color.white.frame(width: 3).offset(x: start(1) - 1.5)
            }
        }
        .frame(width: size.width, height: size.height)
    }

    private func start(_ index: Int) -> CGFloat { ClothSplit.start(index, of: colors.count, split: split, width: size.width) }
}

/// Kennzeichnet ein mitgeliefertes Bild; ein eigenes Foto trägt das Schild nie.
struct SampleTag: View {
    /// Neben einem Kopf: schmal, lange Wörter in zwei Zeilen, damit das Schild das Haar nicht berührt.
    var isNarrow = false

    var body: some View {
        Text(T("common.example"))
            .font(Face.fixed(13, .medium))
            .foregroundStyle(Color(hex: 0x16161A))
            .lineLimit(isNarrow ? 2 : 1)
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.center)
            .frame(maxWidth: isNarrow ? 86 : nil)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .frame(minHeight: 25)
            .fixedSize(horizontal: false, vertical: true)
            .background(Color.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 12.5, style: .continuous))
    }
}

/// Begrüßung (dort als Beispielbilder benannt): vier Menschen mit verschiedener Haut, jeder im Pullover in einer Farbe der Jahreszeit, deren Streifen darunter hängen.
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
