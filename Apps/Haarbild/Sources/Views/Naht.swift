import SwiftUI
import UIKit
import PhotoCore

/// Fester Ausschnitt eines Fotos, damit jeder Streifen und jede Naht dieselbe Stelle zeigt.
struct PhotoCrop: Equatable {
    /// Wie viel vom Foto zu sehen ist: als Anteil seiner Breite oder seiner Höhe.
    enum Span: Equatable {
        case width(CGFloat)
        case height(CGFloat)
    }

    /// Mitte des Ausschnitts als Anteil des Fotos.
    let x: CGFloat
    let y: CGFloat
    let span: Span
}

extension HairZone {
    /// Hoher, schmaler Streifen je Check.
    var strip: PhotoCrop {
        switch self {
        case .hairline: return PhotoCrop(x: 0.14, y: 0.61, span: .height(0.453))
        case .top: return PhotoCrop(x: 0.5, y: 0.43, span: .height(0.453))
        case .crown: return PhotoCrop(x: 0.49, y: 0.45, span: .height(0.453))
        }
    }

    /// Kachel im Vergleich.
    var tile: PhotoCrop {
        switch self {
        case .hairline: return PhotoCrop(x: 0.165, y: 0.56, span: .height(0.193))
        case .top: return PhotoCrop(x: 0.5, y: 0.44, span: .height(0.283))
        case .crown: return PhotoCrop(x: 0.51, y: 0.458, span: .height(0.339))
        }
    }

    /// Wo der Bereich im Foto liegt (Anteile des Fotos). Alle Fotos entstehen mit derselben Vorlage.
    var spot: CGRect {
        switch self {
        case .hairline: return CGRect(x: 0.14, y: 0.42, width: 0.72, height: 0.27)
        case .top: return CGRect(x: 0.3, y: 0.3, width: 0.4, height: 0.4)
        case .crown: return CGRect(x: 0.27, y: 0.3, width: 0.46, height: 0.33)
        }
    }

    /// Kleines Feld zur Wahl des Bereichs.
    var thumb: PhotoCrop {
        switch self {
        case .hairline: return PhotoCrop(x: 0.5, y: 0.62, span: .width(0.74))
        case .top: return PhotoCrop(x: 0.5, y: 0.43, span: .width(0.74))
        case .crown: return PhotoCrop(x: 0.5, y: 0.5, span: .width(0.74))
        }
    }

    /// Großes Bild über die ganze Breite.
    var wide: PhotoCrop {
        switch self {
        case .hairline: return PhotoCrop(x: 0.5, y: 0.563, span: .width(0.96))
        case .top: return PhotoCrop(x: 0.5, y: 0.5, span: .width(0.96))
        case .crown: return PhotoCrop(x: 0.5, y: 0.46, span: .width(0.96))
        }
    }
}

extension HairZone {
    /// Ein Foto des Paars auf „Heute“: randbreit und flach, mit dem Haaransatz und einem Streifen Stirn darunter. Beide Fotos eines Paars
    /// nutzen immer genau denselben Ausschnitt (`Montage.crop`).
    var pair: PhotoCrop {
        switch self {
        case .hairline: return PhotoCrop(x: 0.5, y: 0.595, span: .width(1))
        case .top: return PhotoCrop(x: 0.5, y: 0.5, span: .width(1))
        case .crown: return PhotoCrop(x: 0.5, y: 0.46, span: .width(1))
        }
    }
}

/// Rechnung hinter Naht und Streifen (ohne Ansicht prüfbar).
enum SeamMath {
    /// Wo das ganze Foto liegen muss, damit im Rahmen genau der Ausschnitt zu sehen ist. Füllt den Rahmen immer ganz.
    static func imageRect(image: CGSize, crop: PhotoCrop, in frame: CGSize) -> CGRect {
        guard image.width > 0, image.height > 0, frame.width > 0, frame.height > 0 else { return .zero }
        let ratio = image.height / image.width
        let wanted: CGFloat
        switch crop.span {
        case .width(let part): wanted = frame.width / max(part, 0.05)
        case .height(let part): wanted = frame.height / max(part, 0.05) / ratio
        }
        let width = max(wanted, frame.width, frame.height / ratio)
        let height = width * ratio
        let x = min(max(frame.width / 2 - crop.x * width, frame.width - width), 0)
        let y = min(max(frame.height / 2 - crop.y * height, frame.height - height), 0)
        return CGRect(x: x, y: y, width: width, height: height)
    }

    /// Lage der Markierung im Rahmen: der Bereich im Foto, aber nie unter der Schrift oben oder dem Griff unten.
    static func spotRect(image: CGSize, zone: HairZone, in frame: CGSize, top: CGFloat, bottom: CGFloat) -> CGRect {
        let photo = imageRect(image: image, crop: zone.wide, in: frame)
        let spot = zone.spot
        let left = photo.minX + spot.minX * photo.width
        let right = photo.minX + spot.maxX * photo.width
        let upper = max(photo.minY + spot.minY * photo.height, top)
        let lower = min(photo.minY + spot.maxY * photo.height, frame.height - bottom)
        guard right > left, lower - upper > 48 else { return .zero }
        return CGRect(x: left, y: upper, width: right - left, height: lower - upper)
    }

    /// Die Naht bleibt so weit im Bild, dass man sie immer wieder greifen kann.
    static func clamp(_ position: CGFloat) -> CGFloat { min(max(position, 0.08), 0.92) }
}

/// Foto im festen Ausschnitt.
struct CropPhoto: View {
    let image: UIImage
    let crop: PhotoCrop

    var body: some View {
        GeometryReader { geo in
            let rect = SeamMath.imageRect(image: image.size, crop: crop, in: geo.size)
            Image(uiImage: image)
                .resizable()
                .frame(width: rect.width, height: rect.height)
                .offset(x: rect.minX, y: rect.minY)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .clipped()
        }
        // Der abgeschnittene Teil des Fotos darf keine Tipps abfangen.
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Zwei Fotos derselben Stelle: links das alte, ab der Naht das neue.
struct SeamImage: View, Animatable {
    let before: UIImage
    let after: UIImage
    let crop: PhotoCrop
    /// Lage der Naht, 0 bis 1 von links.
    var position: CGFloat = 0.5
    /// Höhe des dunklen Verlaufs für weiße Schrift oben. Er liegt unter der Kante, damit sie überall gleich hell bleibt.
    var shade: CGFloat = 0

    var animatableData: CGFloat {
        get { position }
        set { position = newValue }
    }

    var body: some View {
        GeometryReader { geo in
            let x = geo.size.width * position
            ZStack(alignment: .topLeading) {
                CropPhoto(image: before, crop: crop)
                CropPhoto(image: after, crop: crop)
                    .mask(alignment: .topTrailing) {
                        Rectangle().frame(width: max(geo.size.width - x, 0))
                    }
                if shade > 0 { PhotoShade(height: shade) }
                Rectangle().fill(Ink.signal)
                    .frame(width: 3)
                    .offset(x: x - 1.5)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Vier feine weiße Ecken um die Stelle, an der sich etwas verändert hat. Sie zeigen den Bereich, kein einzelnes Haar.
struct SpotMark: View {
    let image: CGSize
    let zone: HairZone
    /// Freier Platz für die Schrift oben.
    let top: CGFloat
    /// Freier Platz für den Griff oder die Schrift unten.
    var bottom: CGFloat = 74

    private struct Corners: Shape {
        let box: CGRect

        func path(in rect: CGRect) -> Path {
            var path = Path()
            guard box.width > 0 else { return path }
            let arm: CGFloat = 16
            for x in [box.minX, box.maxX] {
                for y in [box.minY, box.maxY] {
                    let inX = x == box.minX ? arm : -arm
                    let inY = y == box.minY ? arm : -arm
                    path.move(to: CGPoint(x: x + inX, y: y))
                    path.addLine(to: CGPoint(x: x, y: y))
                    path.addLine(to: CGPoint(x: x, y: y + inY))
                }
            }
            return path
        }
    }

    var body: some View {
        GeometryReader { geo in
            let box = SeamMath.spotRect(image: image, zone: zone, in: geo.size, top: top, bottom: bottom)
            Corners(box: box)
                .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                .shadow(color: .black.opacity(0.45), radius: 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Dunkler Verlauf oben, damit weiße Schrift auf jedem Foto lesbar ist.
struct PhotoShade: View {
    let height: CGFloat

    var body: some View {
        LinearGradient(stops: [.init(color: .black.opacity(0.62), location: 0),
                               .init(color: .black.opacity(0.55), location: 0.55),
                               .init(color: .black.opacity(0), location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .frame(height: height)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Weiße Schrift auf einem Foto.
struct PhotoLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.5), radius: 5)
            .lineLimit(1)
            .fixedSize()
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}

/// Fahrt der Naht beim Ergebnis: links, rechts, Mitte. Zusammen eine Sekunde.
enum SeamPlay {
    static let steps: [(to: CGFloat, seconds: Double)] = [(0.2, 0.3), (0.8, 0.4), (0.5, 0.3)]
}

/// Die ziehbare Naht mit Griff und Beschriftung.
struct SeamView<Before: View, After: View>: View {
    let before: UIImage
    let after: UIImage
    let zone: HairZone
    /// Abstand der Beschriftung vom oberen Bildrand.
    let labelTop: CGFloat
    /// Die Stelle im Bild markieren.
    let marks: Bool
    /// Beim Erscheinen einmal hin und her fahren.
    let plays: Bool
    let leading: Before
    let trailing: After

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var position: CGFloat = 0.5
    @State private var touched = false

    init(before: UIImage, after: UIImage, zone: HairZone, labelTop: CGFloat, marks: Bool = false, plays: Bool = false,
         @ViewBuilder leading: () -> Before, @ViewBuilder trailing: () -> After) {
        self.before = before
        self.after = after
        self.zone = zone
        self.labelTop = labelTop
        self.marks = marks
        self.plays = plays
        self.leading = leading()
        self.trailing = trailing()
    }

    var body: some View {
        GeometryReader { geo in
            let x = geo.size.width * position
            ZStack(alignment: .topLeading) {
                SeamImage(before: before, after: after, crop: zone.wide, position: position, shade: labelTop + 108)
                if marks { SpotMark(image: after.size, zone: zone, top: labelTop + 48) }
                handle(width: geo.size.width, height: geo.size.height)
                    .offset(x: x - 32)
                // Beschriftungen weichen, sobald die Naht über sie läuft.
                leading
                    .padding(.leading, Ink.margin)
                    .padding(.top, labelTop)
                    .opacity(position >= 0.42 ? 1 : 0)
                    .allowsHitTesting(position >= 0.42)
                trailing
                    .padding(.top, labelTop)
                    .offset(x: x + 16)
                    .opacity(position <= 0.66 ? 1 : 0)
                    .allowsHitTesting(position <= 0.66)
                if reduceMotion, plays, !touched {
                    PhotoLabel(text: T("seam.hint"))
                        .frame(width: geo.size.width, height: geo.size.height - 92, alignment: .bottom)
                        .allowsHitTesting(false)
                }
            }
            .coordinateSpace(name: "naht")
        }
        .clipped()
        .task { await play() }
    }

    private func handle(width: CGFloat, height: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            Color.clear
            HStack(spacing: 5) {
                Image(systemName: "chevron.left")
                Image(systemName: "chevron.right")
            }
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(Color(red: 0.09, green: 0.094, blue: 0.11))
            .frame(width: 44, height: 44)
            .background(.white, in: Circle())
            .shadow(color: .black.opacity(0.25), radius: 8, y: 2)
            .padding(.bottom, 18)
        }
        .frame(width: 64, height: height)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 5, coordinateSpace: .named("naht"))
                .onChanged { move(to: $0.location.x / max(width, 1)) }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("seam.a11y", zone.title))
        .accessibilityValue("\(Int((position * 100).rounded())) %")
        .accessibilityAdjustableAction { direction in
            touched = true
            switch direction {
            case .increment: position = SeamMath.clamp(position + 0.1)
            case .decrement: position = SeamMath.clamp(position - 0.1)
            @unknown default: break
            }
        }
        .accessibilityIdentifier("seam.handle")
    }

    private func move(to value: CGFloat) {
        let next = SeamMath.clamp(value)
        if (position < 0.5) != (next < 0.5) { Haptics.tick() }
        touched = true
        position = next
    }

    /// Einmal nach links, nach rechts und zurück zur Mitte: So sieht man ohne Erklärung, dass sich die Naht ziehen lässt.
    @MainActor
    private func play() async {
        guard plays, !reduceMotion, !ScreenshotSupport.isShot else { return }
        let steps = SeamPlay.steps
        try? await Task.sleep(nanoseconds: 450_000_000)
        for step in steps {
            guard !touched, !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: step.seconds)) { position = step.to }
            try? await Task.sleep(nanoseconds: UInt64(step.seconds * 1_000_000_000))
        }
        // Ein leiser Klick, wenn die Naht zur Ruhe kommt. Wer selbst zieht, hat schon seinen eigenen.
        if !touched, !Task.isCancelled { Haptics.tick() }
    }
}

/// Großes Bild eines Bereichs: die Naht, wenn beide Fotos vergleichbar sind. Sonst zwei Fotos mit Abstand und ohne
/// hellblaue Kante, ein einzelnes Foto oder der Hinweis, dass keines da ist.
struct ZoneCompare<Before: View, After: View>: View {
    let zone: HairZone
    let before: UIImage?
    let after: UIImage?
    let joined: Bool
    let labelTop: CGFloat
    /// Nur an der Naht: Hier hat sich etwas verändert.
    let marks: Bool
    let plays: Bool
    let leading: Before
    let trailing: After

    init(zone: HairZone, before: UIImage?, after: UIImage?, joined: Bool, labelTop: CGFloat, marks: Bool = false, plays: Bool = false,
         @ViewBuilder leading: () -> Before, @ViewBuilder trailing: () -> After) {
        self.zone = zone
        self.before = before
        self.after = after
        self.joined = joined
        self.labelTop = labelTop
        self.marks = marks
        self.plays = plays
        self.leading = leading()
        self.trailing = trailing()
    }

    var body: some View {
        if let before, let after {
            if joined {
                SeamView(before: before, after: after, zone: zone, labelTop: labelTop, marks: marks, plays: plays) { leading } trailing: { trailing }
            } else {
                HStack(spacing: 12) {
                    single(before) { leading }
                    single(after) { trailing }
                }
            }
        } else if let image = after ?? before {
            single(image) {
                if after == nil { leading } else { trailing }
            }
        } else {
            ZStack(alignment: .topLeading) {
                Ink.slot
                Text(T("result.missing")).font(.body).foregroundStyle(Ink.muted)
                    .multilineTextAlignment(.center)
                    .padding(Ink.margin)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private func single<Label: View>(_ image: UIImage, @ViewBuilder label: () -> Label) -> some View {
        CropPhoto(image: image, crop: zone.wide)
            .overlay(alignment: .top) { PhotoShade(height: labelTop + 108) }
            .overlay(alignment: .topLeading) {
                label().padding(.leading, Ink.margin).padding(.top, labelTop)
            }
            .clipped()
    }
}

/// Was ein Bereichs-Feld zeigt.
struct ZoneTile: Identifiable {
    let zone: HairZone
    var before: UIImage?
    var after: UIImage?
    var joined = false
    /// Was sich seit dem Vergleichsfoto getan hat; steht vor der Stufe.
    var change: String?
    /// Stufe für die Skala; `nil` ohne Einschätzung.
    var step: DensityLevel?
    var level: String?
    var note: String?

    var id: HairZone { zone }
}

/// Drei Bereiche zur Wahl. Bei sehr großer Schrift untereinander, damit kein Wort bricht.
struct ZoneTiles: View {
    let tiles: [ZoneTile]
    @Binding var selection: HairZone
    var height: CGFloat = 72
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(tiles) { tile in
                    button(tile) {
                        VStack(alignment: .leading, spacing: 8) {
                            photo(tile).frame(width: 150, height: 96)
                            words(tile)
                        }
                    }
                }
            }
        } else {
            HStack(alignment: .top, spacing: 10) {
                ForEach(tiles) { tile in
                    button(tile) {
                        VStack(alignment: .leading, spacing: 8) {
                            photo(tile).frame(height: height)
                            words(tile)
                        }
                    }
                }
            }
        }
    }

    private func button<Content: View>(_ tile: ZoneTile, @ViewBuilder content: () -> Content) -> some View {
        Button {
            Haptics.tick()
            selection = tile.zone
        } label: {
            content()
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selection == tile.zone ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("zone.\(tile.zone.rawValue)")
    }

    private func photo(_ tile: ZoneTile) -> some View {
        Group {
            if let before = tile.before, let after = tile.after, tile.joined {
                SeamImage(before: before, after: after, crop: tile.zone.thumb)
            } else if let image = tile.after ?? tile.before {
                CropPhoto(image: image, crop: tile.zone.thumb)
            } else {
                Ink.slot
            }
        }
        .clipped()
        .overlay {
            if selection == tile.zone {
                Rectangle().strokeBorder(Ink.text, lineWidth: 2).padding(-4)
            }
        }
        .accessibilityHidden(true)
    }

    private func words(_ tile: ZoneTile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(tile.zone.title).fontWeight(.semibold).foregroundStyle(Ink.text)
            if let change = tile.change {
                // Bricht das Wort um, steht es erst etwas kleiner in einer Zeile, nie abgeschnitten.
                ViewThatFits(in: .horizontal) {
                    Text(change).lineLimit(1)
                    Text(change).font(.footnote).lineLimit(1)
                    Text(change)
                }
                .foregroundStyle(Ink.text)
            }
            if let step = tile.step { LevelBar(level: step).padding(.top, 6).padding(.bottom, 3) }
            if let level = tile.level { Text(level).foregroundStyle(Ink.muted) }
            if let note = tile.note, note != tile.change { Text(note).foregroundStyle(Ink.muted) }
        }
        .font(.subheadline)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Blasser Kopfumriss auf einem leeren Platz, solange es noch gar kein Foto gibt: dieselbe Zeichnung wie in der Kamera.
struct ZoneOutline: View {
    let zone: HairZone
    /// Gestrichelt und kräftiger: der leere Rahmen auf „Heute“ (neue Gestaltung).
    var isDashed = false

    private struct Outline: Shape {
        let zone: HairZone

        func path(in rect: CGRect) -> Path {
            let path = HeadOutline.path(zone)
            let box = path.boundingRect
            guard box.width > 0, box.height > 0 else { return Path() }
            let scale = min(rect.width / box.width, rect.height / box.height)
            var move = CGAffineTransform(translationX: rect.midX, y: rect.midY)
            move = move.scaledBy(x: scale, y: scale)
            move = move.translatedBy(x: -box.midX, y: -box.midY)
            return path.applying(move)
        }
    }

    var body: some View {
        Outline(zone: zone)
            .stroke(Ink.quiet.opacity(isDashed ? 1 : 0.55),
                    style: StrokeStyle(lineWidth: isDashed ? 1.6 : 1.4, lineCap: .round, lineJoin: .round, dash: isDashed ? [5, 5] : []))
            .padding(8)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Dieselbe Stelle, ein Streifen je Check. Leere Plätze sind Checks, die es noch nicht gibt.
struct StripBand: View {
    let images: [UIImage?]
    let zone: HairZone
    let height: CGFloat
    /// Platz, der heute dran ist: Dann beginnt dort das neueste Foto.
    var due: Int?
    /// Ohne ein einziges Foto zeigen die leeren Plätze blass, was dort hinkommt. Neben Fotos wird nichts gezeichnet.
    var outlines = true

    private var isEmpty: Bool { images.allSatisfy { $0 == nil } }

    /// Der Streifen mit der hellblauen Kante. Beim allerersten Foto gibt es kein „neuer als“.
    private var marked: Int? {
        if let due { return due }
        guard let last = images.lastIndex(where: { $0 != nil }), last > 0 else { return nil }
        return last
    }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(images.indices, id: \.self) { index in
                ZStack(alignment: .leading) {
                    if let image = images[index] {
                        CropPhoto(image: image, crop: zone.strip)
                    } else {
                        Ink.slot
                        if outlines, isEmpty { ZoneOutline(zone: zone) }
                    }
                    if index == marked { Rectangle().fill(Ink.signal).frame(width: 3) }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: height)
        .padding(.horizontal, Ink.margin)
        .accessibilityHidden(true)
    }
}

/// Tag und Monat unter den Streifen eines Halbjahres.
struct StripDates: View {
    let dates: [Date]
    var newest: Int?

    var body: some View {
        HStack(alignment: .top, spacing: 2) {
            ForEach(dates.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 0) {
                    Text(dates[index].formatted(AppLang.dates(.dateTime.day())))
                    Text(dates[index].formatted(AppLang.dates(.dateTime.month(.abbreviated))))
                }
                .fontWeight(index == newest ? .semibold : .regular)
                .foregroundStyle(index == newest ? Ink.text : Ink.muted)
                .padding(.trailing, 2)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, Ink.margin)
        .font(.footnote)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }
}

/// Die Termine eines Halbjahres mit den Checks, die dazu gemacht wurden.
struct HalfYear {
    let dates: [Date]
    /// Je Termin der belastbare Check dazu, sonst `nil`.
    let checks: [HairCheck?]
    /// Termine, zu denen noch ein Check gemacht werden kann.
    let open: Int

    var done: Int { checks.filter { $0 != nil }.count }

    init(plan: HairPlan, checks all: [HairCheck], now: Date, calendar: Calendar = TextLanguage.calendar) {
        let dates = plan.currentDates(now: now)
        let trend = all.filter(\.countsForTrend)
        let windows = dates.indices.map { HairPlan.window(of: $0, in: dates, calendar: calendar) }
        self.dates = dates
        checks = windows.map { window in
            trend.filter { $0.date >= window.start && $0.date < window.end }.max { $0.date < $1.date }
        }
        open = zip(checks, windows).filter { $0.0 == nil && $0.1.end > now }.count
    }

    /// Bereich für das Band: der gewünschte, wenn es davon ein Foto gibt, sonst der Ansatz.
    func zone(preferring wanted: HairZone) -> HairZone {
        checks.contains { $0?.zonePhoto(wanted) != nil } ? wanted : .hairline
    }

    func images(_ zone: HairZone) -> [UIImage?] { checks.map { $0?.zoneImage(zone) } }
}
