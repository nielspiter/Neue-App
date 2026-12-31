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
    /// Weiße Mitte für die Zahl („Heute“).
    var showsCenter: Bool = false
    @Environment(\.colorScheme) private var scheme
    @State private var filled: Double = 0

    private var well: CGFloat { radius * Z2BoldPlateLayout.well }
    private var food: CGFloat { well * 0.985 }

    var body: some View {
        ZStack {
            porcelain
            ZStack {
                // Erst alle weißen Kanten mit ihren Schatten, dann das Essen: So bleiben die Fugen dazwischen rein weiß.
                ForEach(plate.segments) { segment in pieceGround(segment) }
                ForEach(plate.segments) { segment in piece(segment) }
            }
            .frame(width: radius * 2, height: radius * 2)
            // Etwas über beide Kanten hinaus, damit die Schatten der Stücke nicht abgeschnitten sind.
            .mask { Z2PlatePiece(start: -0.012, end: filled + 0.012).z2FillAnimation(value: filled) }
            ForEach(plate.planned) { segment in plannedPiece(segment) }
            if showsCenter { middle }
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
        // Auf „Heute“ steht gleich darunter der Satz: kürzerer Schatten.
        let depth: CGFloat = showsCenter ? 13 : 22
        let wellFill = RadialGradient(colors: Z2BoldTone.well.map(\.color), center: UnitPoint(x: 0.4, y: 0.375),
                                      startRadius: 0, endRadius: well * 1.2)
        return ZStack {
            Circle()
                .fill(Self.light(Z2BoldTone.rim, middle: 0.55))
                .shadow(color: Z2BoldTone.shade.color.opacity(shade), radius: depth, x: 0, y: depth)
            Circle()
                .fill(Self.light(Z2BoldTone.edge, middle: 0.35))
                .frame(width: well * 2 + 6, height: well * 2 + 6)
            Circle()
                .fill(wellFill)
                .frame(width: well * 2 - 4, height: well * 2 - 4)
        }
    }

    /// Leicht erhabene Mitte, wie eine kleine Schale auf dem Teller.
    private var middle: some View {
        let side: CGFloat = radius * Z2BoldPlateLayout.center * 2
        return Circle()
            .fill(LinearGradient(colors: Z2BoldTone.well.map(\.color), startPoint: UnitPoint(x: 0.15, y: 0.15),
                                 endPoint: UnitPoint(x: 0.85, y: 0.85)))
            .frame(width: side, height: side)
            .shadow(color: Z2BoldTone.foodShade.color.opacity(0.32), radius: 7, x: 0, y: 4)
            .allowsHitTesting(false)
    }

    private static func light(_ colors: [SurfaceColor], middle: CGFloat) -> LinearGradient {
        let places: [CGFloat] = [0, middle, 1]
        let stops: [Gradient.Stop] = zip(colors, places).map { Gradient.Stop(color: $0.color, location: $1) }
        return LinearGradient(stops: stops, startPoint: UnitPoint(x: 0.15, y: 0.15), endPoint: UnitPoint(x: 0.85, y: 0.85))
    }

    // MARK: Stücke

    private func pieceGround(_ segment: Z2PlateDay.Segment) -> some View {
        Z2PlatePiece(start: segment.start, end: segment.end)
            .fill(Z2BoldTone.joint.color)
            .shadow(color: Z2BoldTone.foodShade.color.opacity(0.4), radius: 4.5, x: 0, y: 4)
            .frame(width: food * 2, height: food * 2)
            .allowsHitTesting(false)
    }

    private func piece(_ segment: Z2PlateDay.Segment) -> some View {
        let form = Z2PlatePiece(start: segment.start, end: segment.end, inset: Z2BoldPlateLayout.joint(radius: radius))
        return ZStack {
            form.fill(Z2BoldTone.piece.color)
            if let image = photos[segment.id] {
                photo(image, of: segment).clipShape(form)
                shading.clipShape(form)
            } else if showsWords, let word = Z2BoldPlateLayout.word(segment.name, from: segment.start, to: segment.end, radius: radius) {
                pieceWord(word.text, size: Z2BoldPlateLayout.pieceWordSize, at: word.center)
            }
        }
        .frame(width: food * 2, height: food * 2)
        .allowsHitTesting(false)
    }

    /// Wächst nicht mit der Schrift des iPhones, wie das Stück selbst. `center` zählt ab der Ecke des ganzen Tellers.
    private func pieceWord(_ text: String, size: CGFloat, at center: CGPoint) -> some View {
        Text(verbatim: text)
            .font(.system(size: size, weight: .semibold))
            .foregroundColor(Z2BoldTone.ink.color)
            .fixedSize()
            .position(x: center.x - radius + food, y: center.y - radius + food)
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
            if showsWords, let word = Z2BoldPlateLayout.word(T("gp374.plate.planned"), from: segment.start, to: segment.end, radius: radius,
                                                             size: Z2BoldPlateLayout.plannedWordSize) {
                pieceWord(word.text, size: Z2BoldPlateLayout.plannedWordSize, at: word.center)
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

/// Der Teller auf „Heute“ mit der einen Zahl in seiner Mitte, immer am selben Platz. Ein Stück antippen öffnet seine Mahlzeit, alles andere die Tagesübersicht.
struct Z2BoldDayPlate: View {
    let plate: Z2PlateDay
    let radius: CGFloat
    var photos: [UUID: UIImage] = [:]
    /// Zahl und Worte in der Mitte; `nil`, wenn sie über dem Teller stehen (Bedienungshilfen-Größen).
    var number: (text: String, words: String, fit: Z2BoldPlateLayout.NumberFit)? = nil
    let onOpenMeal: (UUID) -> Void
    let onOpenDay: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Z2BoldPlate(plate: plate, radius: radius, photos: photos, showsWords: !typeSize.isAccessibilitySize, showsCenter: number != nil)
            .overlay {
                if let number { figure(number.text, words: number.words, fit: number.fit) }
            }
            .contentShape(Circle())
            .gesture(SpatialTapGesture().onEnded { tap in
                let way: CGFloat = hypot(tap.location.x - radius, tap.location.y - radius)
                let isMiddle: Bool = number != nil && way < radius * Z2BoldPlateLayout.center
                if !isMiddle, let id = Z2PlateDayView.meal(at: tap.location, plate: plate, side: radius * 2) {
                    onOpenMeal(id)
                } else {
                    onOpenDay()
                }
            })
    }

    private func figure(_ text: String, words: String, fit: Z2BoldPlateLayout.NumberFit) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: text)
                .font(.system(size: fit.numberSize, weight: .regular))
                .tracking(-fit.numberSize * Z2BoldPlateLayout.tracking)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .fixedSize()
                .contentTransition(.numericText())
                // Zeilenhöhe wie in `Z2BoldPlateLayout.number` gerechnet.
                .frame(height: fit.numberSize * 1.05)
            Text(verbatim: words)
                .font(.system(size: fit.wordSize))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: fit.wordWidth)
        }
        .foregroundColor(Z2BoldTone.ink.color)
        .allowsHitTesting(false)
    }
}

/// Zeichen eines Tages in der Wochenleiste der neuen Gestaltung: grüner Ring mit Haken, oranger mit Pfeil, grauer mit Pfeil nach unten.
/// Heute folgt dem Stand: leer, dann ein blauer Bogen, der mit dem Gegessenen wächst, im Zielbereich der Haken und darüber der Pfeil.
/// Dieselbe Wertung wie `Z2DaySign`; ohne Wertung (Schutzfall, zahlenarm) nur dessen blauer Punkt für „eingetragen“.
struct Z2BoldDaySign: View {
    let mark: Z2DayMark?
    var isToday: Bool = false
    /// Anteil bis zum Zielbereich, nur für heute; `nil` ohne Zahlen.
    var progress: Double? = nil
    private let side: CGFloat = 20

    enum Look: Equatable { case empty, dot, arc(Double), rated(Z2PlateDay.Level) }

    static func look(has: Bool, level: Z2PlateDay.Level?, isToday: Bool, progress: Double?) -> Look {
        guard has else { return .empty }
        // „Darunter“ gilt erst, wenn der Tag vorbei ist.
        if let level, !(isToday && level == .below) { return .rated(level) }
        guard isToday, let progress, progress.isFinite else { return .dot }
        // Auch die erste kleine Mahlzeit ist zu sehen; ganz geschlossen ist der Ring erst im Zielbereich.
        return .arc(min(max(progress, 0.08), 0.95))
    }

    private var look: Look { Self.look(has: mark?.has == true, level: mark?.level, isToday: isToday, progress: progress) }

    var body: some View {
        ZStack {
            switch look {
            case .empty: ring(Z2PlateTone.ring.color)
            case .dot:
                ring(Z2PlateTone.ring.color)
                Circle().fill(SurfaceStyle.current.accentTint.color).frame(width: 7, height: 7)
            case .arc(let part):
                ring(Z2PlateTone.ring.color)
                Circle().inset(by: 2)
                    .trim(from: 0, to: CGFloat(part))
                    .stroke(SurfaceStyle.current.accentTint.color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            case .rated(let level):
                ring(Z2PlateRing.smallRim(level).color)
                Z2LevelMark.Glyph(level: level)
                    .stroke(Z2PlateRing.smallRim(level).color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .frame(width: side * 0.8, height: side * 0.8)
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    private func ring(_ color: Color) -> some View { Circle().inset(by: 2).stroke(color, lineWidth: 2.5) }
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
