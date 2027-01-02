import SwiftUI
import PhotoCore

// Neue Gestaltung des Foto-Ergebnisses (`LookVariant.bold`): Das Foto führt randlos bis unter die Uhr,
// darüber schiebt sich eine weiße Fläche mit dem Urteil.

/// Maße des Kopfes.
enum PlateSize {
    /// Sichtbare Höhe ohne Uhr und Home-Balken; darunter liegen iPhone SE und mini.
    static func isSmall(_ height: CGFloat) -> Bool { height > 0 && height < 740 }

    /// So weit überlappt die weiße Fläche mit ihren runden Ecken das Foto.
    static let overlap: CGFloat = 28

    /// Sichtbare Höhe des Fotos, gerechnet von der Oberkante der Seite (`page` mit Statusleiste) bis zur weißen Fläche. Wie hoch es wirklich
    /// wird, entscheidet der Text darunter (`PhotoBlocks`). Ohne Bedenken darf es so hoch sein, dass ein Teller ganz zu sehen ist;
    /// sonst bleibt mehr Platz für Grund und Zutaten.
    static func photo(page: CGFloat, width: CGFloat, clock: CGFloat, isCalm: Bool) -> ClosedRange<CGFloat> {
        // Ohne Aussparung beginnt das Foto erst unter der Statusleiste.
        let start: CGFloat = clock < 30 ? clock : 0
        // Statusleiste, Tasten, Schild.
        let smallest: CGFloat = max(clock + 130, page * 0.26)
        let whole: CGFloat = start + width * 1.06 - overlap
        let largest: CGFloat = isCalm ? whole : min(whole, page * 0.42)
        return smallest...max(smallest, largest)
    }

    static func plate(_ height: CGFloat) -> CGFloat {
        guard height > 0 else { return 160 }
        if isSmall(height) { return height < 660 ? 112 : 128 }
        let grown: CGFloat = 168 + (height - 810) * 0.4
        return min(180, max(148, grown))
    }

    /// Weißer Rand um das Foto.
    static let ring: CGFloat = 5
    /// Abstand zwischen Bild und Text.
    static let gap: CGFloat = 14

    /// iPhones ohne Aussparung haben eine niedrige Statusleiste: Dort bleibt darunter Luft, sonst klebt der Kopf an der Uhr.
    static func air(_ safeTop: CGFloat) -> CGFloat { safeTop > 0 && safeTop < 30 ? 10 : 0 }
}

/// Liegt die Uhr auf einem hellen oder einem dunklen Stück Foto? Gemessen wird nur, was links und rechts wirklich unter Uhr und Akku liegt.
enum PhotoTop {
    /// Dunkle Schrift hat selbst auf der dunkelsten Stelle noch 5:1. Sonst helle Uhr auf dunklem Verlauf.
    static func isBright(_ levels: [CGFloat]) -> Bool { (levels.min() ?? 0) >= 0.2 }

    /// Wo das ganze Bild liegt, wenn es den Rahmen mittig füllt.
    static func placed(_ image: CGSize, in frame: CGSize) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let scale: CGFloat = max(frame.width / image.width, frame.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        return CGRect(x: (frame.width - size.width) / 2, y: (frame.height - size.height) / 2, width: size.width, height: size.height)
    }

    static func patches(width: CGFloat, clock: CGFloat) -> [CGRect] {
        let y: CGFloat = clock * 0.35
        let height: CGFloat = clock * 0.6
        return [CGRect(x: width * 0.08, y: y, width: width * 0.24, height: height),
                CGRect(x: width * 0.68, y: y, width: width * 0.26, height: height)]
    }

    static func isBright(_ photo: UIImage, frame: CGSize, clock: CGFloat) -> Bool {
        guard frame.width > 0, frame.height > 0, clock > 0 else { return true }
        let place: CGRect = placed(photo.size, in: frame)
        let found: [CGFloat] = patches(width: frame.width, clock: clock).flatMap { levels(photo, at: place, in: $0) }
        return isBright(found)
    }

    /// Leuchtdichte (0 bis 1) in einem groben Raster über dieser Fläche.
    private static func levels(_ photo: UIImage, at place: CGRect, in patch: CGRect) -> [CGFloat] {
        let columns = 12
        let rows = 4
        var pixels = [UInt8](repeating: 0, count: columns * rows * 4)
        let isDrawn: Bool = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: columns, height: rows, bitsPerComponent: 8, bytesPerRow: columns * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .high
            context.translateBy(x: 0, y: CGFloat(rows))
            context.scaleBy(x: CGFloat(columns) / patch.width, y: -CGFloat(rows) / patch.height)
            context.translateBy(x: -patch.minX, y: -patch.minY)
            UIGraphicsPushContext(context)
            photo.draw(in: place)
            UIGraphicsPopContext()
            return true
        }
        guard isDrawn else { return [] }
        return stride(from: 0, to: pixels.count, by: 4).map { index -> CGFloat in
            let red: CGFloat = linear(pixels[index])
            let green: CGFloat = linear(pixels[index + 1])
            let blue: CGFloat = linear(pixels[index + 2])
            return 0.2126 * red + 0.7152 * green + 0.0722 * blue
        }
    }

    private static func linear(_ value: UInt8) -> CGFloat {
        let share: CGFloat = CGFloat(value) / 255
        return share <= 0.04045 ? share / 12.92 : pow((share + 0.055) / 1.055, 2.4)
    }
}

/// Kopf des Ergebnisses: das Foto randlos bis unter die Uhr, unten links ein weißes Schild mit dem Namen des Gerichts.
/// Die Höhe gibt `PhotoBlocks` vor; die letzten `PlateSize.overlap` Punkte liegen unter der weißen Fläche.
struct PhotoHeader: View {
    let photo: UIImage
    /// Höhe der Statusleiste; 0 auf Seiten mit eigener Titelleiste.
    let clock: CGFloat
    let name: String
    /// „Beispiel“.
    var note: String = ""
    /// `nil`, solange nicht gemessen ist.
    @State private var isBright: Bool?
    /// Beim Rollen schiebt sich die Seite unter die Uhr: Dann gilt wieder ihre gewöhnliche Farbe.
    @State private var isUnderClock = true

    /// iPhones ohne Aussparung haben eine deckende Statusleiste: Dort beginnt das Foto darunter.
    private var start: CGFloat { clock < 30 ? clock : 0 }

    private var tone: ClockTone.Tone {
        guard start < clock, isUnderClock, let isBright else { return .system }
        return isBright ? .dark : .light
    }

    var body: some View {
        let limit: CGFloat = PlateSize.overlap + clock * 0.7
        picture
            .padding(.top, start)
            .onGeometryChange(for: Bool.self) { $0.frame(in: .global).maxY > limit } action: { isUnderClock = $0 }
            .clockTone(tone)
    }

    private var picture: some View {
        Color.clear
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                if start < clock { isBright = PhotoTop.isBright(photo, frame: size, clock: clock) }
            }
            .overlay {
                Image(uiImage: photo).resizable().interpolation(.high).scaledToFill().accessibilityHidden(true)
            }
            .overlay(alignment: .top) { if isBright == false { veil } }
            .clipped()
            .overlay(alignment: .bottomLeading) { label }
            // Das gefüllte Bild ragt unsichtbar über seinen Rahmen und finge sonst Tipps daneben ab.
            .allowsHitTesting(false)
    }

    /// Nur auf dunklen oder unruhigen Fotos: Darauf steht die Uhr weiß.
    private var veil: some View {
        LinearGradient(stops: [.init(color: Color.black.opacity(0.58), location: 0), .init(color: Color.black.opacity(0.48), location: 0.5),
                               .init(color: Color.black.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
            .frame(height: clock + 56)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var label: some View {
        if !name.isEmpty || !note.isEmpty {
            ViewThatFits(in: .horizontal) {
                // Ohne feste Breite brach auch „Sorvana, Beispiel“ um, obwohl Platz war.
                Text([name, note].filter { !$0.isEmpty }.joined(separator: ", ")).lineLimit(1).fixedSize()
                // Lange Namen enden mit „…“, „Beispiel“ bleibt immer stehen; jede Zutat steht unten einzeln.
                VStack(alignment: .leading, spacing: 1) {
                    if !name.isEmpty { Text(name).lineLimit(2) }
                    if !note.isEmpty { Text(note).lineLimit(1) }
                }
            }
            .font(Pass.body(15, bold: true))
            .foregroundStyle(Pass.onWhite)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityElement(children: .combine)
            .padding(.horizontal, Pass.side)
            .padding(.bottom, PlateSize.overlap + 12)
        }
    }
}

/// Kopf der Hilfe zu einem Foto ohne Urteil: das Foto klein als Teller, denn hier führen die Schritte zum nächsten.
struct PlateHeader: View {
    let photo: UIImage?
    /// Oberkante des Bildes.
    let top: CGFloat
    let plate: CGFloat

    var body: some View {
        PlatePhoto(image: photo, size: plate, ring: PlateSize.ring)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, Pass.side + PlateSize.ring)
            .padding(.trailing, Pass.side)
            .padding(.top, top)
            .padding(.bottom, PlateSize.gap)
    }
}

/// Ohne Foto: Name des Gerichts über dem Urteil, so groß, dass kein Wort mitten im Wort umbricht. Lange Namen enden mit „…“, jede Zutat steht unten einzeln.
struct DishName: View {
    let name: String
    let note: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            // Kurze Namen so groß wie die Frage darunter: Sie stehen als eigene Überschrift da.
            if name.count <= 24 {
                lines(22).frame(minWidth: widest(22), idealWidth: widest(22), maxWidth: .infinity, alignment: .leading)
            }
            lines(17).frame(minWidth: widest(17), idealWidth: widest(17), maxWidth: .infinity, alignment: .leading)
            lines(15).frame(minWidth: widest(15), idealWidth: widest(15), maxWidth: .infinity, alignment: .leading)
            lines(12).frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func lines(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if !name.isEmpty {
                Text(name).font(Pass.body(size, bold: true)).foregroundStyle(Pass.ink).lineLimit(3)
            }
            if !note.isEmpty {
                Text(note).font(Pass.body(Self.noteSize(size))).foregroundStyle(Pass.mute)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private static func noteSize(_ size: CGFloat) -> CGFloat { size > 17 ? 17 : size }

    /// Das längste Wort mit etwas Luft; nach einem Bindestrich darf die Zeile enden.
    private func widest(_ size: CGFloat) -> CGFloat {
        let bold: CGFloat = Self.longest(name, TextMass.scaled(size), .semibold)
        let plain: CGFloat = Self.longest(note, TextMass.scaled(Self.noteSize(size)), .regular)
        return ceil(max(bold, plain) * 1.06)
    }

    private static func longest(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        let words: [String] = text.replacingOccurrences(of: "-", with: "- ").split(separator: " ").map(String.init)
        return words.map { TextMass.width($0, size, weight) }.max() ?? 0
    }
}

/// Das Urteil so groß, wie es in eine Zeile passt; sonst in der kleinsten Größe über mehrere Zeilen.
struct BigVerdict: View {
    let text: String
    /// Von groß nach klein.
    let sizes: [CGFloat]
    /// Farbe des Urteils; Zeichen und Worte darunter sagen dasselbe.
    var color: Color = Pass.ink

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(sizes, id: \.self) { size in
                Text(text).font(Pass.head(size, relativeTo: .largeTitle)).lineLimit(1)
            }
            Text(text).font(Pass.head(sizes.last ?? 36, relativeTo: .largeTitle)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(color)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Der Hinweis zu jedem Ergebnis: kurz und immer zu sehen, der volle Wortlaut einen Tipp entfernt.
struct EstimateNotice: View {
    let analysis: FoodCheckAnalysis
    let verdict: Verdict
    @State private var showsAll = false

    /// Der volle Wortlaut mit allen Grenzen, der Erkennung und den ganzen Quellen.
    static func full(_ analysis: FoodCheckAnalysis, verdict: Verdict) -> String {
        let limit: String = verdict == .ok ? T("result.note.limit") + " " : ""
        let confidence: String = T("confidence.\(analysis.shownConfidence)")
        let sources: [String] = FittingCondition.sources(analysis).map { T("result.from.table", $0) + "." }
        return (["\(limit)\(T("result.note.all")) \(confidence)."] + sources).joined(separator: "\n\n")
    }

    var body: some View {
        let more: Text = Text(verbatim: T("common.more")).fontWeight(.semibold).underline().foregroundColor(Pass.ink)
        let words: Text = Text(verbatim: T("result.note.short") + " ") + more
        Button { showsAll = true } label: {
            words.font(Pass.body(13, relativeTo: .footnote)).foregroundStyle(Pass.mute)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("result.notice")
        .sheet(isPresented: $showsAll) { EstimateSheet(text: Self.full(analysis, verdict: verdict)) }
    }
}

/// „Zutaten und Quellen“: die ganze Liste einen Tipp entfernt. Nur, wenn nichts zu bedenken ist (`ResultCalm`).
struct IngredientsSheet<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    @ViewBuilder var content: Content

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Pass.side)
            }
            .passBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
        .tint(Pass.ink)
        .presentationDetents([.medium, .large])
    }
}

private struct EstimateSheet: View {
    @Environment(\.dismiss) private var dismiss
    let text: String

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(text).font(Pass.body(17)).foregroundStyle(Pass.ink).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Pass.side)
            }
            .passBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
        .tint(Pass.ink)
        .presentationDetents([.medium, .large])
    }
}

/// Kein Urteil möglich: erst die sichere Antwort, dann drei Schritte zum besseren Foto.
struct UnreadableHelp: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: UIImage?
    /// Was der Dienst zum Foto sagt; oft leer.
    let note: String
    let isFood: Bool
    let topInset: CGFloat
    let plate: CGFloat
    let isSmall: Bool

    static let steps = ["scan.tip.1", "scan.tip.2", "scan.tip.3"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                Color.clear.frame(height: topInset + 8)
            } else {
                PlateHeader(photo: photo, top: topInset, plate: plate)
            }
            VStack(alignment: .leading, spacing: isSmall ? 10 : 14) {
                Text(T("result.unusable.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                    .accessibilityAddTraits(.isHeader)
                if isFood { Text(T("todo.ask")).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink) }
                if !note.isEmpty { Text(note).font(Pass.body(16)).foregroundStyle(Pass.ink) }
                Text(T("result.unusable.steps")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                ForEach(Array(Self.steps.enumerated()), id: \.offset) { index, key in
                    step(index + 1, T(key))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Pass.side)
            .padding(.top, isSmall ? 4 : 10)
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(Pass.capped(15, bold: true, upTo: .accessibilityMedium)).foregroundStyle(Pass.onButton)
                .padding(5)
                .frame(minWidth: 28, minHeight: 28)
                .background(Pass.button, in: Circle())
            Text(text).font(Pass.body(17)).foregroundStyle(Pass.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
