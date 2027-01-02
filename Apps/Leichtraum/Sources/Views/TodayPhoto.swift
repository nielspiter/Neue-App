import SwiftUI
import PhotoCore

/// Das Raumfoto in der neuen Gestaltung von „Heute“: randlos bis unter die Uhr, darunter liegt die Karte. Welcher Ausschnitt zu sehen ist
/// und wo der gelbe Rahmen sitzt. Reine Rechnung (getestet).
struct PhotoStage: Equatable {
    /// So weit liegt die Karte über dem unteren Rand des Fotos.
    static let overlap: CGFloat = 26
    /// Abstand des Rahmens zum Seitenrand und zur Karte.
    static let side: CGFloat = 12
    /// Kleiner wird der Rahmen nicht.
    private static let smallest: CGFloat = 44

    /// Größe, in der das ganze Foto gezeichnet wird, und seine Verschiebung.
    let size: CGSize
    let offset: CGPoint
    /// Hier darf der Rahmen liegen: unter der Uhr, über der Karte, mit Luft zu beiden Seiten.
    let window: CGRect
    /// Der gelbe Rahmen, rundum im Bild. `nil` = keine Zone gemeint.
    let mark: CGRect?

    /// - Parameters:
    ///   - frame: Fläche des Fotos samt dem Streifen hinter der Uhr und dem hinter der Karte.
    ///   - top: Höhe des Streifens hinter der Uhr.
    ///   - nearest: So weit darf vergrößert werden, damit das Foto scharf bleibt.
    init(photo: CGSize, zone: PhotoBox?, frame: CGSize, top: CGFloat, nearest: CGFloat) {
        let ratio: CGFloat = photo.width > 0 && photo.height > 0 ? photo.height / photo.width : 1
        let width: CGFloat = max(frame.width, 1), height: CGFloat = max(frame.height, 1)
        let upper: CGFloat = top + 8
        let lower: CGFloat = max(upper + Self.smallest, height - Self.overlap - Self.side)
        let open = CGRect(x: Self.side, y: upper, width: max(Self.smallest, width - 2 * Self.side), height: lower - upper)
        // Mindestens so groß, dass das Foto die Fläche füllt.
        let fill: CGFloat = max(1, height / (width * ratio))
        window = open

        guard let zone else {
            let drawn = CGSize(width: width * fill, height: width * fill * ratio)
            size = drawn
            offset = CGPoint(x: (width - drawn.width) / 2, y: (height - drawn.height) / 2)
            mark = nil
            return
        }
        // Eine kleine Zone kommt etwas näher, der Raum drumherum bleibt zu erkennen.
        let wide: CGFloat = max(0.01, CGFloat(zone.width)) * width / open.width
        let tall: CGFloat = max(0.01, CGFloat(zone.height)) * width * ratio / open.height
        let wanted: CGFloat = 0.5 / max(wide, tall)
        let scale: CGFloat = max(fill, min(wanted, nearest, 1.7 * fill))
        let drawn = CGSize(width: width * scale, height: width * scale * ratio)
        let middleX: CGFloat = CGFloat(zone.left + zone.width / 2) * drawn.width
        let middleY: CGFloat = CGFloat(zone.top + zone.height / 2) * drawn.height
        let x: CGFloat = min(0, max(width - drawn.width, open.midX - middleX))
        let wantedY: CGFloat = open.midY - middleY
        var y: CGFloat = min(0, max(height - drawn.height, wantedY))
        let zoneTall: CGFloat = CGFloat(zone.height) * drawn.height
        func seen(_ y: CGFloat) -> CGFloat {
            let from: CGFloat = y + CGFloat(zone.top) * drawn.height
            return min(from + zoneTall, open.maxY) - max(from, open.minY)
        }
        // Läge die Zone fast ganz hinter der Uhr oder der Karte, rückt das Foto so weit, dass sie frei steht.
        if seen(y) < 0.6 * min(zoneTall, open.height) {
            y = min(top, max(height - Self.overlap - drawn.height, wantedY))
        }
        size = drawn
        offset = CGPoint(x: x, y: y)
        let left: CGFloat = x + CGFloat(zone.left) * drawn.width
        let place = CGRect(x: left, y: y + CGFloat(zone.top) * drawn.height, width: CGFloat(zone.width) * drawn.width, height: zoneTall)
        mark = Self.inside(place, open)
    }

    /// Der sichtbare Teil der Zone, mindestens 44 mal 44 und ganz in `open`.
    private static func inside(_ place: CGRect, _ open: CGRect) -> CGRect {
        let across = span(place.minX, place.maxX, open.minX, open.maxX)
        let down = span(place.minY, place.maxY, open.minY, open.maxY)
        return CGRect(x: across.from, y: down.from, width: across.length, height: down.length)
    }

    private static func span(_ from: CGFloat, _ to: CGFloat, _ least: CGFloat, _ most: CGFloat) -> (from: CGFloat, length: CGFloat) {
        let start: CGFloat = min(max(from, least), most), end: CGFloat = max(min(to, most), least)
        let length: CGFloat = max(smallest, end - start)
        let middle: CGFloat = (start + end) / 2
        return (max(least, min(middle - length / 2, most - length)), length)
    }

    /// Das Schild sitzt außen an der Kante des Rahmens: darunter, sonst darüber. Füllt der Rahmen die Höhe, liegt es innen an der Unterkante.
    static func tag(_ size: CGSize, mark: CGRect, window: CGRect) -> CGRect {
        let lap: CGFloat = 2, inset: CGFloat = 10
        let isRight: Bool = mark.midX > window.midX
        let wanted: CGFloat = isRight ? mark.maxX - inset - size.width : mark.minX + inset
        let x: CGFloat = max(window.minX, min(wanted, window.maxX - size.width))
        let below: CGFloat = mark.maxY - lap, above: CGFloat = mark.minY + lap - size.height
        let y: CGFloat
        if below + size.height <= window.maxY + 6 {
            y = below
        } else if above >= window.minY - 6 {
            y = above
        } else {
            y = mark.maxY + lap - size.height
        }
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }

    /// Höher wird das Foto nicht: Ein Querformat zeigt sonst nur noch einen schmalen Streifen des Raums.
    static func tallest(photo: CGSize, zone: PhotoBox?, page: CGSize) -> CGFloat {
        guard photo.width > 0, photo.height > 0, page.width > 0 else { return page.height }
        let whole: CGFloat = page.width * photo.height / photo.width
        let share: CGFloat = CGFloat(min(1, max(0.05, zone?.width ?? 1)))
        return max(whole / share, page.height / 2)
    }
}

/// Foto oben, Karte darunter, zusammen mindestens so hoch wie die Seite: Die Karte bekommt, was ihr Text braucht, das Foto den Rest.
struct StageStack: Layout {
    /// Höhe der Seite.
    let page: CGFloat
    /// So weit liegt die Karte über dem Foto.
    var overlap: CGFloat = 0
    /// Höher wird das Foto nicht; was dann übrig ist, bekommt die Karte.
    var most: CGFloat = .infinity

    static func split(page: CGFloat, card: CGFloat, least: CGFloat, most: CGFloat, overlap: CGFloat) -> (stage: CGFloat, card: CGFloat) {
        let stage: CGFloat = max(least, min(most, page - card + overlap))
        return (stage, max(card, page - stage + overlap))
    }

    private func heights(_ subviews: Subviews, width: CGFloat) -> (stage: CGFloat, card: CGFloat) {
        guard subviews.count == 2 else { return (0, 0) }
        let least: CGFloat = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: 0)).height
        let card: CGFloat = subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        return Self.split(page: page, card: card, least: least, most: most, overlap: overlap)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        let parts = heights(subviews, width: width)
        return CGSize(width: width, height: parts.stage + parts.card - overlap)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let parts = heights(subviews, width: bounds.width)
        let corner = CGPoint(x: bounds.minX, y: bounds.minY)
        subviews[0].place(at: corner, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: parts.stage))
        subviews[1].place(at: CGPoint(x: corner.x, y: corner.y + parts.stage - overlap), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: parts.card))
    }
}

/// Seite mit randlosem Foto bis unter die Uhr und einer Karte mit runden oberen Ecken. Passt alles, rollt nichts.
struct PhotoCardPage<Photo: View, Card: View>: View {
    /// So viel vom Foto ist unter der Uhr mindestens zu sehen.
    let least: CGFloat
    /// Größte Höhe des Fotos auf einer Seite dieser Größe.
    let most: (CGSize) -> CGFloat
    /// Bekommt die Höhe des Streifens hinter der Uhr.
    @ViewBuilder let photo: (CGFloat) -> Photo
    @ViewBuilder let card: () -> Card

    var body: some View {
        GeometryReader { page in
            let top: CGFloat = page.safeAreaInsets.top
            let whole = CGSize(width: page.size.width, height: page.size.height + top)
            ScrollView {
                StageStack(page: whole.height, overlap: PhotoStage.overlap, most: most(whole)) {
                    photo(top)
                        .frame(maxWidth: .infinity, minHeight: top + least, maxHeight: .infinity)
                        .accessibilityElement(children: .contain)
                    sheet(top)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(.container, edges: .top)
        }
        .background(Style.page.ignoresSafeArea())
    }

    private func sheet(_ top: CGFloat) -> some View {
        let corners = UnevenRoundedRectangle(topLeadingRadius: PhotoStage.overlap, topTrailingRadius: PhotoStage.overlap, style: .continuous)
        return card()
            .padding(.horizontal, Style.gutter)
            .padding(.top, 22)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Style.page, in: corners)
            .overlay(alignment: .top) { ClockStrip(height: top) }
            .accessibilityElement(children: .contain)
            // VoiceOver liest zuerst, was zu tun ist.
            .accessibilitySortPriority(1)
    }
}

/// Rollt die Karte bis unter die Uhr, steht dort der Seitengrund: Kein Text läuft hinter der Uhrzeit durch.
private struct ClockStrip: View {
    let height: CGFloat

    var body: some View {
        let tall: CGFloat = height
        Rectangle().fill(Style.page)
            .frame(height: tall)
            .visualEffect { content, place in
                let y: CGFloat = place.frame(in: .global).minY
                let shown: CGFloat = min(1, max(0, (tall - y) / 24))
                return content.offset(y: -y).opacity(Double(shown))
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Der Raum in voller Farbe; die Zone, die dran ist, hat einen gelben Rahmen und daran ein gelbes Schild mit ihrem Namen.
struct RoomPhoto: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.displayScale) private var displayScale
    let image: UIImage
    /// Im Beispiel: das aufgeräumte Foto, davor nur die offenen Zonen wie vorher.
    var tidy: TidyPhoto?
    var marked: Zone?
    /// Höhe des Streifens hinter der Uhr.
    let top: CGFloat

    var body: some View {
        GeometryReader { geo in
            let nearest: CGFloat = FocusCrop.nearest(pixels: image.size.width * image.scale, width: geo.size.width, display: displayScale)
            let stage = PhotoStage(photo: image.size, zone: marked?.box, frame: geo.size, top: top, nearest: nearest)
            ZStack(alignment: .topLeading) {
                picture(stage)
                ClockShade(top: top)
                if let marked, let mark = stage.mark {
                    ZoneFrame(text: marked.name, mark: mark, window: stage.window)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .background(Style.page)
        // Das Foto ist größer als seine Fläche; tippen lässt sich nur, was zu sehen ist.
        .contentShape(Rectangle())
        .accessibilityHidden(true)
    }

    @ViewBuilder private func picture(_ stage: PhotoStage) -> some View {
        if let tidy {
            drawn(tidy.image, stage)
            Image(uiImage: image)
                .resizable()
                .frame(width: stage.size.width, height: stage.size.height)
                .mask { KeptMask(zones: tidy.open, size: stage.size) }
                .offset(x: stage.offset.x, y: stage.offset.y)
                .photoTone(scheme)
        } else {
            drawn(image, stage)
        }
    }

    private func drawn(_ photo: UIImage, _ stage: PhotoStage) -> some View {
        Image(uiImage: photo)
            .resizable()
            .frame(width: stage.size.width, height: stage.size.height)
            .offset(x: stage.offset.x, y: stage.offset.y)
            .photoTone(scheme)
    }
}

/// Weicher Verlauf hinter Uhr und Batterie: hell unter der dunklen Uhr, im Dunkeln dunkel unter der weißen.
private struct ClockShade: View {
    @Environment(\.colorScheme) private var scheme
    let top: CGFloat

    var body: some View {
        if top > 0 {
            let color: Color = scheme == .dark ? .black : .white
            let stops: [Gradient.Stop] = [
                Gradient.Stop(color: color.opacity(0.75), location: 0),
                Gradient.Stop(color: color.opacity(0.6), location: 0.5),
                Gradient.Stop(color: color.opacity(0), location: 1),
            ]
            LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
                .frame(height: top * 1.6)
                .allowsHitTesting(false)
        }
    }
}

/// Gelber Rahmen, rundum geschlossen, mit dem Schild direkt an seiner Kante. Ein feiner dunkler Saum hebt beide von hellen Fotos ab.
/// Es ist kein Knopf.
private struct ZoneFrame: View {
    let text: String
    let mark: CGRect
    let window: CGRect
    @ScaledMetric(relativeTo: .callout) private var unit: CGFloat = 16

    var body: some View {
        let size: CGFloat = min(unit, 21)
        let font: UIFont = .systemFont(ofSize: size, weight: .semibold)
        let words: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        let box = CGSize(width: min((words + 28).rounded(.up), window.width), height: (size + 17).rounded(.up))
        let tag: CGRect = PhotoStage.tag(box, mark: mark, window: window)
        let edge = Path(roundedRect: mark, cornerRadius: 14)
        let plate = Path(roundedRect: tag, cornerRadius: 12)
        let hem: Color = Style.onYellow.opacity(0.35)
        ZStack {
            edge.stroke(hem, lineWidth: 6)
            plate.stroke(hem, lineWidth: 2)
            edge.stroke(Style.yellow, lineWidth: 4)
            plate.fill(Style.yellow)
            Text(text).font(.system(size: size, weight: .semibold)).foregroundStyle(Style.onYellow)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 12)
                .frame(width: tag.width, height: tag.height)
                .position(x: tag.midX, y: tag.midY)
        }
        .allowsHitTesting(false)
    }
}

/// Runder Kamera-Knopf neben dem gelben Knopf, gleich hoch wie er.
struct CameraCircle: View {
    static let side: CGFloat = 58
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "camera")
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(Style.ink)
                .frame(width: Self.side, height: Self.side)
                .background(Style.soft, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("home.camera.new"))
    }
}

/// „Heute“ ohne offene Aufgabe in derselben Gestaltung: randloses Foto, Karte mit Überschrift, Satz und einem gelben Knopf.
struct TodayMoment<More: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    /// Schild im Foto: „Beispiel“ oder „Vorher“.
    var tag: String?
    /// Was VoiceOver zum Foto sagt. `nil` = nichts.
    var spoken: String?
    let title: String
    let text: String
    /// Kleiner darunter: was geschafft ist oder wie viele Fotos gratis sind.
    var note: String?
    let button: String
    let action: () -> Void
    /// Kamera-Knopf daneben, wenn der gelbe Knopf etwas anderes tut.
    var onScan: (() -> Void)?
    @ViewBuilder let more: () -> More

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        PhotoCardPage(least: isLarge ? TodayRoom.leastLarge : TodayRoom.least) { page in
            PhotoStage.tallest(photo: image.size, zone: nil, page: page)
        } photo: { top in
            picture(top)
        } card: {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: title, size: TodayRoom.titleSize(title), tallest: 44, isStrong: true)
                // In größter Schrift kommt der Knopf vor dem Satz, damit er im ersten Blick steht.
                if isLarge { buttons.padding(.top, 14) }
                words.padding(.top, 10)
                Spacer(minLength: 18)
                if !isLarge { buttons }
                more()
            }
        }
    }

    private func picture(_ top: CGFloat) -> some View {
        RoomPhoto(image: image, top: top)
            .overlay(alignment: .topLeading) {
                if let tag { PhotoTag(text: tag).padding(.leading, 12).padding(.top, top + 10).allowsHitTesting(false) }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken ?? "")
            .accessibilityHidden(spoken == nil)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(text).font(.body).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true)
            if let note { Text(note).font(.subheadline).foregroundStyle(Style.mute).fixedSize(horizontal: false, vertical: true) }
        }
    }

    private var buttons: some View {
        HStack(spacing: 10) {
            Button(action: action) { Text(button).frame(minHeight: CameraCircle.side) }.buttonStyle(.yellow)
            if let onScan { CameraCircle(action: onScan) }
        }
    }
}
