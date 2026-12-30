import PhotoCore
import SwiftUI
import UIKit

/// Der Tag als großer Porzellanteller: Rand, Mulde, Licht von links oben, die Mahlzeiten als Fotostücke im Winkel ihrer
/// Kalorien und der Zielbereich als grüner Bogen am Rand. Dieselbe Rechnung (`Z2PlateDay`) wie der bisherige Teller.
/// Eine Bewegung: Der Teller füllt sich im Uhrzeigersinn bis zum Gegessenen (nicht bei „Bewegung reduzieren“).
struct Z2BoldPlate: View {
    let plate: Z2PlateDay
    let radius: CGFloat
    var photos: [UUID: UIImage] = [:]
    /// Name auf einem Stück ohne Foto und „geplant“; in Bedienungshilfen-Größen steht beides in der Liste.
    var showsWords: Bool = true
    @Environment(\.colorScheme) private var scheme
    @State private var filled: Double = 0

    private var well: CGFloat { radius * Z2BoldPlateLayout.well }
    private var food: CGFloat { well * 0.985 }

    var body: some View {
        ZStack {
            porcelain
            ZStack {
                ForEach(plate.segments) { segment in piece(segment) }
            }
            .frame(width: radius * 2, height: radius * 2)
            // Etwas über beide Kanten hinaus, damit die Schatten der Stücke nicht abgeschnitten sind.
            .mask { Z2PlatePiece(start: -0.012, end: filled + 0.012).z2FillAnimation(value: filled) }
            ForEach(plate.planned) { segment in plannedPiece(segment) }
            band
        }
        .frame(width: radius * 2, height: radius * 2)
        .onAppear { fill(to: plate.eatenEnd) }
        .onChange(of: plate.eatenEnd) { _, end in fill(to: end) }
    }

    private func fill(to end: Double) {
        filled = min(max(end, 0), 1)
    }

    // MARK: Porzellan

    private var porcelain: some View {
        let shade: Double = scheme == .dark ? 0.8 : 0.28
        let wellFill = RadialGradient(colors: Z2BoldTone.well.map(\.color), center: UnitPoint(x: 0.4, y: 0.375),
                                      startRadius: 0, endRadius: well * 1.2)
        return ZStack {
            Circle()
                .fill(Self.light(Z2BoldTone.rim, middle: 0.55))
                .shadow(color: Z2BoldTone.shade.color.opacity(shade), radius: 22, x: 0, y: 22)
            Circle()
                .fill(Self.light(Z2BoldTone.edge, middle: 0.35))
                .frame(width: well * 2 + 6, height: well * 2 + 6)
            Circle()
                .fill(wellFill)
                .frame(width: well * 2 - 4, height: well * 2 - 4)
        }
    }

    private static func light(_ colors: [SurfaceColor], middle: CGFloat) -> LinearGradient {
        let places: [CGFloat] = [0, middle, 1]
        let stops: [Gradient.Stop] = zip(colors, places).map { Gradient.Stop(color: $0.color, location: $1) }
        return LinearGradient(stops: stops, startPoint: UnitPoint(x: 0.15, y: 0.15), endPoint: UnitPoint(x: 0.85, y: 0.85))
    }

    // MARK: Stücke

    private func piece(_ segment: Z2PlateDay.Segment) -> some View {
        let form = Z2PlatePiece(start: segment.start, end: segment.end, inset: 1.1)
        return ZStack {
            form.fill(Z2BoldTone.piece.color)
                .shadow(color: Z2BoldTone.foodShade.color.opacity(0.4), radius: 4.5, x: 0, y: 4)
            if let image = photos[segment.id] {
                photo(image, of: segment).clipShape(form)
                shading.clipShape(form)
            } else if showsWords, let word = Z2PlateRing.word(for: segment, side: radius * 2) {
                Text(verbatim: word.text)
                    .font(.footnote.weight(.semibold))
                    .dynamicTypeSize(.large) // 13 pt, passend zu `Z2PlateRing.width(of:)`
                    .foregroundColor(Z2BoldTone.ink.color)
                    .fixedSize()
                    .position(word.center)
            }
        }
        .frame(width: food * 2, height: food * 2)
        .allowsHitTesting(false)
    }

    /// Das Essen liegt in der Mulde: zum Rand hin etwas dunkler, im Dunkeln insgesamt eine Spur.
    private var shading: some View {
        let far: Color = Z2BoldTone.foodEdge.color
        return ZStack {
            RadialGradient(colors: [far.opacity(0), far.opacity(0.28)], center: .center, startRadius: food * 0.82, endRadius: food)
            if scheme == .dark { far.opacity(0.12) }
        }
    }

    /// Derselbe Ausschnitt wie auf dem bisherigen Teller (`Z2PlateDay.fit`).
    private func photo(_ image: UIImage, of segment: Z2PlateDay.Segment) -> some View {
        let fit = Z2PlateDay.fit(degrees: segment.length * 360)
        let edge: CGFloat = food * CGFloat(fit.half) * 2 * 1.03
        let zoomed: CGFloat = edge * Z2PlateImages.zoom(image.size)
        let middle: CGPoint = Z2PlateRing.point(turn: segment.middle, distance: food * CGFloat(fit.distance), middle: food)
        return Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: zoomed, height: zoomed)
            .frame(width: edge, height: edge)
            .clipped()
            .position(middle)
            .frame(width: food * 2, height: food * 2)
    }

    /// Geplantes: nur eine Strichlinie, das Bild sehr zart. Es zählt nicht mit.
    private func plannedPiece(_ segment: Z2PlateDay.Segment) -> some View {
        let form = Z2PlatePiece(start: segment.start, end: segment.end, inset: 4)
        return ZStack {
            if let image = photos[segment.id] { photo(image, of: segment).clipShape(form).opacity(0.3) }
            form.stroke(Z2BoldTone.dash.color, style: StrokeStyle(lineWidth: 1.8, lineJoin: .round, dash: [6, 6]))
            if showsWords, segment.length * 360 >= 50 {
                Text(T("gp374.plate.planned"))
                    .font(.subheadline.weight(.semibold))
                    .dynamicTypeSize(.large) // feste Größe auf dem Stück
                    .foregroundColor(Z2BoldTone.ink.color)
                    .fixedSize()
                    .position(Z2PlateRing.point(turn: segment.middle, distance: food * 0.62, middle: food))
            }
        }
        .frame(width: food * 2, height: food * 2)
        .allowsHitTesting(false)
    }

    // MARK: Zielbereich

    /// Offen: ein grüner Bogen von der Unter- bis zur Obergrenze. Erreicht: der ganze Rand grün. Darüber: grün bis zum Ende des
    /// Bereichs, der Überschuss orange. Ohne Zielbereich kein Bogen.
    @ViewBuilder private var band: some View {
        if plate.level == .inside {
            arc(0...1, color: Z2BoldTone.range.color)
        } else if let rim = Z2PlateRing.overRim(plate: plate, side: radius * 2) {
            arc(rim.green, color: Z2BoldTone.range.color)
            arc(rim.over, color: Z2BoldTone.over.color)
        } else if plate.level == .over {
            arc(0...1, color: Z2BoldTone.over.color)
        } else if let part = Self.openBand(plate) {
            arc(part, color: Z2BoldTone.range.color)
        }
    }

    /// Der Bogen ohne seine runden Enden, damit er mit ihnen genau so lang ist wie der Zielbereich.
    static func openBand(_ plate: Z2PlateDay) -> ClosedRange<Double>? {
        guard let start = plate.bandStart, let end = plate.bandEnd, end > start else { return nil }
        let cap: Double = Double(Z2BoldPlateLayout.bandWidth / 2 / Z2BoldPlateLayout.band) / (2 * .pi)
        let from: Double = min(start + cap, (start + end) / 2)
        return from...max(end - cap, from + 0.0005)
    }

    private func arc(_ part: ClosedRange<Double>, color: Color) -> some View {
        let line = StrokeStyle(lineWidth: radius * Z2BoldPlateLayout.bandWidth, lineCap: .round)
        return Circle()
            .inset(by: radius * (1 - Z2BoldPlateLayout.band))
            .trim(from: CGFloat(part.lowerBound), to: CGFloat(part.upperBound))
            .stroke(color, style: line)
            // Ein Kreis beginnt rechts, der Teller oben.
            .rotationEffect(.degrees(-90))
    }
}

/// Der Teller auf „Heute“ mit der einen Zahl darin. Ein Stück antippen öffnet seine Mahlzeit, alles andere die Tagesübersicht.
struct Z2BoldDayPlate: View {
    let plate: Z2PlateDay
    let radius: CGFloat
    var photos: [UUID: UIImage] = [:]
    /// Zahl und Worte auf der freien Fläche; `nil`, wenn sie über dem Teller stehen.
    var number: (text: String, words: String, fit: Z2BoldPlateLayout.NumberFit)? = nil
    let onOpenMeal: (UUID) -> Void
    let onOpenDay: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Z2BoldPlate(plate: plate, radius: radius, photos: photos, showsWords: !typeSize.isAccessibilitySize)
            .overlay {
                if let number { figure(number.text, words: number.words, fit: number.fit) }
            }
            .contentShape(Circle())
            .gesture(SpatialTapGesture().onEnded { tap in
                if let id = Z2PlateDayView.meal(at: tap.location, plate: plate, side: radius * 2) {
                    onOpenMeal(id)
                } else {
                    onOpenDay()
                }
            })
    }

    private func figure(_ text: String, words: String, fit: Z2BoldPlateLayout.NumberFit) -> some View {
        let field: CGRect = Z2BoldPlateLayout.box(fit.place)
        let isMiddle: Bool = fit.place == .middle
        let side: Alignment = isMiddle ? .center : (fit.place == .corner ? .bottomTrailing : .trailing)
        return VStack(alignment: isMiddle ? .center : .trailing, spacing: 0) {
            Text(verbatim: text)
                .font(.system(size: fit.numberSize, weight: .regular))
                .tracking(-fit.numberSize * Z2BoldPlateLayout.tracking)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
            Text(verbatim: words)
                .font(.system(size: fit.wordSize))
                .multilineTextAlignment(isMiddle ? .center : .trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundColor(Z2BoldTone.ink.color)
        .frame(width: field.width * radius, height: field.height * radius, alignment: side)
        .position(x: radius * (1 + field.midX), y: radius * (1 + field.midY))
        .allowsHitTesting(false)
    }
}

/// Ein Tag in der Wochenleiste der neuen Gestaltung: Ring mit Haken, Pfeil oder nichts; heute ein halber blauer Ring.
/// Dieselbe Wertung wie `Z2DaySign`; ein Tag ohne Wertung, an dem etwas eingetragen ist, behält dessen blauen Punkt.
struct Z2BoldDaySign: View {
    let mark: Z2DayMark?
    var isToday: Bool = false
    private let side: CGFloat = 22

    private var level: Z2PlateDay.Level? { isToday ? nil : mark?.level }
    private var color: Color { level.map { Z2PlateRing.smallRim($0).color } ?? Z2PlateTone.ring.color }

    var body: some View {
        ZStack {
            Circle().inset(by: 2).stroke(color, lineWidth: 2.5)
            if isToday {
                Circle().inset(by: 2)
                    .trim(from: 0, to: 0.5)
                    .stroke(SurfaceStyle.current.accentTint.color, lineWidth: 2.5)
                    .rotationEffect(.degrees(-90))
            } else if let level {
                Z2LevelMark.Glyph(level: level)
                    .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .frame(width: side * 0.8, height: side * 0.8)
            } else if mark?.has == true {
                Circle().fill(SurfaceStyle.current.accentTint.color).frame(width: 8, height: 8)
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

/// „Gestaltung zum Testen: Bisher / Neu“ unten im Profil, nur in Testfassungen.
struct Z2LookRow: View {
    @AppStorage(LookVariant.defaultsKey) private var stored = LookVariant.classic.rawValue
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("look.test.title"))
                .font(.body.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Z2Segments(items: LookVariant.allCases.map { Z2Segments<LookVariant>.Item(value: $0, title: $0.title) },
                       selection: LookVariant(rawValue: stored) ?? .classic) { picked in
                Haptics.tick()
                stored = picked.rawValue
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
