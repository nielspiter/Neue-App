import SwiftUI
import PhotoCore

/// Stoffstreifen, wie mit der Zickzackschere geschnitten: Er hängt, der Zackenrand ist unten (oder rechts bei liegenden Bändern).
struct SwatchShape: Shape {
    enum Cut { case bottom, trailing }
    var cut: Cut = .bottom
    /// Zahl der Zacken; `nil` = etwa alle 6,5 Punkte einer.
    var teeth: Int? = nil

    func path(in rect: CGRect) -> Path {
        let side = cut == .bottom ? rect.width : rect.height
        let length = cut == .bottom ? rect.height : rect.width
        let count = max(teeth ?? Int((side / 6.5).rounded()), 2)
        let step = side / CGFloat(count)
        let depth = min(step * 0.62, length * 0.4)
        var path = Path()
        switch cut {
        case .bottom:
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - depth))
            for index in stride(from: count, to: 0, by: -1) {
                path.addLine(to: CGPoint(x: rect.minX + (CGFloat(index) - 0.5) * step, y: rect.maxY))
                path.addLine(to: CGPoint(x: rect.minX + CGFloat(index - 1) * step, y: rect.maxY - depth))
            }
        case .trailing:
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - depth, y: rect.minY))
            for index in 0..<count {
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + (CGFloat(index) + 0.5) * step))
                path.addLine(to: CGPoint(x: rect.maxX - depth, y: rect.minY + CGFloat(index + 1) * step))
            }
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        }
        path.closeSubpath()
        return path
    }
}

/// Köpergewebe über einer Farbe: halbdurchsichtige Kachel, hell und dunkel gleichen sich aus, der Farbton bleibt derselbe.
struct Weave: View {
    var body: some View {
        Image("stoff")
            .resizable(resizingMode: .tile)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Ein Stück Stoff in einer Farbe: das Grundmotiv der ganzen App.
struct SwatchFace: View {
    let color: UInt32
    var cut: SwatchShape.Cut = .bottom
    var teeth: Int? = nil
    var isWoven = true

    var body: some View {
        let shape = SwatchShape(cut: cut, teeth: teeth)
        shape
            .fill(Color(hex: color))
            .overlay { if isWoven { Weave().clipShape(shape) } }
            .overlay { shape.stroke(edge, lineWidth: 0.5) }
    }

    /// Feine Kante, damit fast gleiche Nachbarn und Schwarz auf dunklem Grund getrennt bleiben.
    private var edge: Color {
        ColorMath.luminance(color) > 0.25 ? Color.black.opacity(0.1) : Color.white.opacity(0.26)
    }
}

extension View {
    /// Hängt frei oder liegt auf einem Foto auf.
    func clothShadow(lies: Bool = false) -> some View {
        shadow(color: .black.opacity(0.22), radius: 1.2, y: 1)
            .shadow(color: .black.opacity(lies ? 0.3 : 0), radius: lies ? 8 : 0, x: lies ? 1 : 0, y: lies ? 7 : 0)
    }
}

/// Senkrecht laufender Name auf einem Streifen, von oben nach unten.
private struct StripName: View {
    let text: String
    let size: CGFloat
    let weight: Font.Weight
    let color: UInt32
    let strip: CGSize
    let top: CGFloat

    var body: some View {
        let length = max(0, strip.height - top - 12)
        Text(text)
            .font(Face.font(size, weight, relativeTo: .subheadline))
            .foregroundStyle(Ink.on(color))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(width: length, height: strip.width, alignment: .leading)
            .rotationEffect(.degrees(90))
            .frame(width: strip.width, height: length)
            .padding(.top, top)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// Das Markenzeichen: Alle Farben hängen als Stoffstreifen nebeneinander. Ein verlängerter Streifen liegt auf einem Foto und
/// heißt „passt“. Antippen zeigt die Farbe bildschirmfüllend.
struct StripRail: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let colors: [NamedColor]
    var height: CGFloat = 298
    /// Verlängerte Streifen: Lage in `colors` und ganze Länge.
    var drops: [Int: CGFloat] = [:]
    /// Ein breiter Streifen, der als einziger seinen Namen trägt.
    var wide: Int? = nil
    var wideWidth: CGFloat = 72
    var showsNames = true
    /// Platz für ein Schließen-Kreuz rechts oben: Die Namen darunter beginnen tiefer.
    var clearsCorner = false
    /// `true`: Die Streifen rollen beim Erscheinen nacheinander herab.
    var rolls = false
    var onTap: ((NamedColor) -> Void)? = nil
    @State private var isDown = false

    private var isSettled: Bool { isDown || reduceMotion }

    /// Beim Erscheinen: nacheinander herabrollen oder den passenden Streifen fallen lassen.
    private func entrance(_ index: Int) -> Animation? {
        if reduceMotion { return nil }
        if rolls { return .spring(response: 0.5, dampingFraction: 0.86).delay(Double(index) * 0.03) }
        return .spring(response: 0.45, dampingFraction: 0.8).delay(0.25)
    }

    private func length(_ index: Int) -> CGFloat {
        if rolls, !isSettled { return 24 }
        guard isSettled, let drop = drops[index] else { return height }
        return max(height, drop)
    }

    var body: some View {
        GeometryReader { proxy in
            let layout = RailLayout(count: colors.count, width: proxy.size.width, wide: wide, wideWidth: wideWidth)
            ZStack(alignment: .topLeading) {
                ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                    let frame = layout.frames.indices.contains(index) ? layout.frames[index] : 0...0
                    strip(color, index: index, width: frame.upperBound - frame.lowerBound,
                          isCorner: clearsCorner && frame.upperBound > proxy.size.width - 72)
                        .offset(x: frame.lowerBound)
                        .zIndex(index == wide ? 2 : drops[index] == nil ? 0 : 1)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .frame(height: max(height, drops.values.max() ?? 0), alignment: .top)
        .onAppear {
            isDown = true
        }
        .accessibilityElement(children: onTap == nil ? .ignore : .contain)
        .accessibilityLabel(onTap == nil ? colors.map(\.name).joined(separator: ", ") : T("rail.a11y"))
    }

    @ViewBuilder
    private func strip(_ color: NamedColor, index: Int, width: CGFloat, isCorner: Bool) -> some View {
        let size = CGSize(width: width + 0.3, height: length(index))
        let cloth = face(color, index: index, size: size, isCorner: isCorner)
            .animation(entrance(index), value: isDown)
        if let onTap {
            Button {
                Haptics.tick()
                onTap(color)
            } label: {
                cloth
            }
            .buttonStyle(.plain)
            .accessibilityElement()
            .accessibilityLabel(color.name)
            .accessibilityHint(T("swatch.hint"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onTap(color) }
        } else {
            cloth
        }
    }

    private func face(_ color: NamedColor, index: Int, size: CGSize, isCorner: Bool) -> some View {
        let isWide = index == wide
        return SwatchFace(color: color.hex)
            .clothShadow(lies: isWide)
            .overlay(alignment: .top) {
                if showsNames, wide == nil || isWide, isSettled || !rolls {
                    StripName(text: color.name, size: isWide ? 26 : 15, weight: isWide ? .semibold : .medium,
                              color: color.hex, strip: size, top: isCorner ? 60 : 16)
                }
            }
            .frame(width: size.width, height: size.height)
            .contentShape(Rectangle())
    }
}

extension View {
    /// Zieht die Leiste über den Seitenrand hinaus, bis an beide Bildschirmkanten.
    func edgeToEdge() -> some View { padding(.horizontal, -Ink.margin) }
}

/// Alle zwölf Farbtypen in vier Jahreszeiten zu je drei Streifen: Einstieg und Seiten ohne eigenen Farbtyp.
struct SeasonRails: View {
    var height: CGFloat = 404

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            ForEach(Season.allCases) { season in
                VStack(spacing: 11) {
                    StripRail(colors: season.words, height: height, rolls: true)
                    Text(season.title)
                        .font(Face.font(15, .medium, relativeTo: .subheadline))
                        .foregroundStyle(Ink.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .padding(.horizontal, 2)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(SeasonType.allCases.map(\.title).joined(separator: ", "))
    }
}

extension Season {
    /// Die drei Typen der Jahreszeit mit Kurznamen („Hell“, „Warm“, „Klar“).
    var words: [NamedColor] {
        SeasonType.allCases.filter { $0.season == self }.map { NamedColor("\($0.rawValue).word", $0.signature) }
    }
}

/// Liegendes Farbband mit Namen, Zackenrand rechts.
struct ColorBand: View {
    let color: NamedColor
    var isFavorite = false

    var body: some View {
        HStack(spacing: 8) {
            Text(color.name)
                .font(Face.font(17, .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if isFavorite { Image(systemName: "heart.fill").font(.footnote).accessibilityHidden(true) }
        }
        .foregroundStyle(Ink.on(color.hex))
        .padding(.leading, Ink.margin)
        .padding(.trailing, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background { SwatchFace(color: color.hex, cut: .trailing).clothShadow() }
        .contentShape(Rectangle())
    }
}

/// Bei sehr großer Schrift: alle Farben als waagerechte Bänder untereinander.
struct BandList: View {
    let colors: [NamedColor]
    let favorites: String
    let onTap: (NamedColor) -> Void
    @ScaledMetric(relativeTo: .body) private var rowHeight: CGFloat = 26

    var body: some View {
        VStack(spacing: 0) {
            ForEach(colors) { color in
                let isFavorite = FavoriteColors.contains(color, in: favorites)
                Button {
                    Haptics.tick()
                    onTap(color)
                } label: {
                    ColorBand(color: color, isFavorite: isFavorite).frame(height: max(44, rowHeight))
                }
                .buttonStyle(.plain)
                .accessibilityElement()
                .accessibilityLabel(isFavorite ? "\(color.name), \(T("favorite.on"))" : color.name)
                .accessibilityHint(T("swatch.hint"))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { onTap(color) }
            }
        }
        .padding(.leading, -Ink.margin)
    }
}

/// Farben zum Meiden: kurze Streifen mit Namen. Hängt ein Teil daran, ist der Streifen länger.
struct AvoidStrips: View {
    let colors: [NamedColor]
    /// Streifen, an dem ein Teil hängt.
    var dropped: Int? = nil

    static let height: CGFloat = 44
    static let drop: CGFloat = 66
    static let gap: CGFloat = 4

    var body: some View {
        HStack(alignment: .top, spacing: Self.gap) {
            ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                SwatchFace(color: color.hex)
                    .clothShadow()
                    .overlay(alignment: .topLeading) { AvoidName(color: color) }
                    .frame(height: index == dropped ? Self.drop : Self.height)
                    .accessibilityElement()
                    .accessibilityLabel(color.name)
            }
        }
    }
}

/// Name auf einem Meide-Streifen; lange Wörter werden kleiner statt geteilt.
private struct AvoidName: View {
    let color: NamedColor

    var body: some View {
        GeometryReader { proxy in
            Text(color.name)
                .font(Face.fixed(Face.size(14, fitting: color.name, in: proxy.size.width - 14, weight: .medium), .medium))
                .foregroundStyle(Ink.on(color.hex))
                .lineLimit(2)
                .padding(.horizontal, 7)
                .padding(.top, 5)
        }
    }
}

/// Die letzten Selfies als Stoffstücke: Datum und erkannter Typ. Ein abweichender Tag hängt kürzer.
struct DayStrips: View {
    struct Day: Identifiable, Equatable {
        let id: Int
        let date: Date
        let type: SeasonType
        let differs: Bool
    }

    let days: [Day]
    var showsOpen = false
    var height: CGFloat = 178

    /// Die letzten drei Selfies, das älteste zuerst. Selbst gewählte Einträge zählen nicht.
    static func days(from readings: [TypeReading]) -> [Day] {
        guard let current = readings.first?.type else { return [] }
        let newest = readings.filter { !$0.isManual }.sorted { $0.date > $1.date }.prefix(3)
        let recent: [TypeReading] = newest.sorted { $0.date < $1.date }
        return recent.enumerated().map { index, reading in
            Day(id: index, date: reading.date, type: reading.detected, differs: reading.detected != current)
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(days) { day in
                piece(day.date.dayMonth, day.type.title, tint: Ink.on(day.type.signature))
                    .background { SwatchFace(color: day.type.signature).clothShadow() }
                    .frame(height: day.differs ? height - 26 : height)
            }
            if showsOpen {
                piece(T("paywall.open"), "", tint: Ink.quiet)
                    .background { SwatchShape().fill(Ink.second) }
                    .frame(height: height)
            }
        }
    }

    private func piece(_ top: String, _ bottom: String, tint: Color) -> some View {
        GeometryReader { proxy in
            let width = proxy.size.width - 18
            VStack(alignment: .leading, spacing: 0) {
                Text(top).font(Face.fixed(Face.size(15, fitting: top, in: width), .semibold))
                Spacer(minLength: 4)
                Text(bottom).font(Face.fixed(Face.size(15, fitting: bottom, in: width, weight: .regular)))
            }
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .foregroundStyle(tint)
            .padding(.horizontal, 9)
            .padding(.top, 13)
            .padding(.bottom, 16)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Foto eines Teils mit feiner Kante; ohne Bild die gemessene Farbe.
struct ItemPhoto: View {
    let item: CheckedItem

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)
        Color(hex: item.color)
            .overlay {
                if let data = item.thumbnail, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                }
            }
            .clipShape(shape)
            .overlay { shape.strokeBorder(Ink.text.opacity(0.16), lineWidth: 0.5) }
            .contentShape(shape)
    }
}
