import SwiftUI
import ImageIO
import PDFKit
import PhotoCore

/// Datei, die über das Teilen-Menü weitergegeben wird.
struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
}

/// PDF-Ansicht des Systems.
struct PDFPreview: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.backgroundColor = .secondarySystemBackground
        view.document = PDFDocument(url: url)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {}
}

/// Teilen-Menü des Systems. `onDone` nur, wenn wirklich geteilt oder gesichert wurde (nicht bei Abbruch).
struct ActivitySheet: UIViewControllerRepresentable {
    let items: [Any]
    var onDone: () -> Void = {}

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        controller.completionWithItemsHandler = { _, completed, _, _ in
            if completed { onDone() }
        }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

extension View {
    /// Formular bündig mit den übrigen Seiten: Text und Bilder beginnen am Seitenrand von 20, ohne Einzug der Gruppen.
    func flushForm() -> some View {
        contentMargins(.horizontal, 0, for: .scrollContent)
            .contentMargins(.top, 8, for: .scrollContent)
            .listSectionSpacing(.compact)
            .scrollContentBackground(.hidden)
            .background(Tone.page.ignoresSafeArea())
    }

    /// Zeile eines solchen Formulars.
    func formRow() -> some View {
        listRowBackground(Tone.page)
            .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
    }

    /// Zeile mit eigener Linie darüber, überall von Rand zu Rand des Textes. Das System zöge mal kurze, mal ganz breite Linien
    /// und zwischen zwei Gruppen gleich zwei. Zwei Punkte tiefer, damit eine runde Gruppenecke die Linie nicht anschneidet.
    func ruledRow() -> some View {
        listRowBackground(Tone.page.overlay(alignment: .top) { Rule().padding(.horizontal, PageGrid.side).padding(.top, 2) })
            .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
            .listRowSeparator(.hidden)
    }

    /// PDF erst ansehen, dann teilen: zeigt, was der Versicherer bekommt.
    func pdfPreview(_ file: Binding<SharedFile?>) -> some View {
        sheet(item: file) { shared in
            NavigationStack {
                PDFPreview(url: shared.url)
                    .ignoresSafeArea(edges: .bottom)
                    .navigationTitle(shared.url.deletingPathExtension().lastPathComponent)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(T("common.close")) { file.wrappedValue = nil }
                        }
                        ToolbarItem(placement: .primaryAction) {
                            ShareLink(item: shared.url) { Text(T("preview.share")) }
                        }
                    }
            }
        }
    }

    /// Öffnet das Teilen-Menü, sobald `file` gesetzt ist.
    func shareSheet(_ file: Binding<SharedFile?>, onDone: @escaping (URL) -> Void = { _ in }) -> some View {
        sheet(item: file) { shared in
            ActivitySheet(items: [shared.url], onDone: { onDone(shared.url) })
                .presentationDetents([.medium, .large])
        }
    }

    /// Seitengrund der App; hinter Uhr und Akku liegt eine ruhige Fläche, damit nichts durchläuft.
    func planPage() -> some View {
        background(Tone.page.ignoresSafeArea())
            .overlay(alignment: .top) { Color.clear.frame(height: 1).background(Tone.page, ignoresSafeAreaEdges: .top) }
    }

    /// Fester Bereich unten für den einen Hauptknopf der Seite. Bei sehr großer Schrift (`isShown: false`) steht der Knopf
    /// stattdessen in der Seite und rollt mit, sonst bliebe für den Inhalt kaum Platz.
    @ViewBuilder func bottomAction<Content: View>(isShown: Bool = true, line: Bool = false, @ViewBuilder _ content: () -> Content) -> some View {
        if isShown {
            let inner = content()
            safeAreaInset(edge: .bottom, spacing: 0) {
                inner
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                    .frame(maxWidth: .infinity)
                    .background(Tone.page)
                    .overlay(alignment: .top) { if line { Rule() } else { SoftEdge() } }
            }
        } else {
            self
        }
    }
}

/// Senkrechte Seite, deren erstes Bild mit einem ganzen Teil endet: Was die Unterkante (`fold`) anschneiden würde, beginnt erst
/// darunter. Dabei entsteht nie mehr Luft als `maxGap`; sonst läuft der Inhalt einfach weiter.
struct FoldStack: Layout {
    /// Höhe des ersten Bildes ab der Oberkante dieser Seite; `nil` = einfach untereinander.
    var fold: CGFloat?
    var maxGap: CGFloat = 96
    /// Höhe des weichen Rands über einem festen Knopf: Auch was dort hineinliefe, beginnt erst unter `fold`.
    var edge: CGFloat = 0

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for subview in subviews {
            let height = subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
            if let fold, height > 0, y < fold, y + height > fold - edge, fold - y <= maxGap { y = fold }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: arrange(subviews, width: width).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = arrange(subviews, width: bounds.width).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Über einem festen Knopf läuft der Inhalt weich aus, statt mitten in einer Zeile zu enden.
struct SoftEdge: View {
    var body: some View {
        LinearGradient(colors: [Tone.page.opacity(0), Tone.page], startPoint: .top, endPoint: .bottom)
            .frame(height: 24)
            .offset(y: -24)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Feine Linie zwischen Zeilen.
struct Rule: View {
    var body: some View { Rectangle().fill(Tone.rule).frame(height: 1).accessibilityHidden(true) }
}

/// Beschriftung eines Hauptknopfs mit Zeichen davor.
struct ActionLabel: View {
    let text: String
    let symbol: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).fontWeight(.medium).accessibilityHidden(true)
            Text(text)
        }
    }
}

/// Gemeinsames Raster aller Seiten: ein Seitenrand, ein Abstand über dem Titel. Zeilen trennt überall `Rule`.
enum PageGrid {
    static let side: CGFloat = 20
    static let top: CGFloat = 12
}

/// Titel einer Seite: überall gleich groß, dunkelblau und am Seitenrand statt in der Kopfzeile des Systems.
struct PageTitle: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font((typeSize.isAccessibilitySize ? Font.title : .largeTitle).weight(.semibold))
            .foregroundStyle(Tone.ink)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Die eine große Zahl einer Seite: Zeile darüber, Betrag, Zeile darunter. Bei sehr großer Schrift darf der Betrag umbrechen.
struct HeadNumber: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let above: String
    let number: String
    var below: String?
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 41

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(above).font(.subheadline).foregroundStyle(Tone.mute)
            Text(number)
                .font(.system(size: min(size, 54)))
                .kerning(-1)
                .foregroundStyle(Tone.ink)
                .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(0.5)
                .accessibilityAddTraits(.isHeader)
            if let below { Text(below).font(.subheadline).foregroundStyle(Tone.mute) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Eine Zeile, die irgendwohin führt. Bei großer Schrift steht der Wert unter dem Text.
struct LineRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var detail: String?
    var value: String?
    var tint: Color = Tone.ink
    var symbol = "chevron.right"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.body).foregroundStyle(tint)
                    if let detail { Text(detail).font(.subheadline).foregroundStyle(Tone.mute) }
                    if typeSize.isAccessibilitySize, let value { Text(value).font(.body).foregroundStyle(Tone.mute) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if !typeSize.isAccessibilitySize, let value {
                    Text(value).font(.body).foregroundStyle(Tone.mute).multilineTextAlignment(.trailing)
                }
                Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Tone.mute).accessibilityHidden(true)
            }
            .padding(.vertical, 12)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .overlay(alignment: .top) { Rule() }
    }
}

/// Überschrift eines Abschnitts.
struct PartTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.title3.weight(.semibold)).foregroundStyle(Tone.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleine Fassungen der Fotos für Listen: einmal verkleinert statt bei jedem Zeichnen das ganze Foto entpackt.
enum Thumbs {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 300
        return cache
    }()

    /// Längste Seite in Bildpunkten; reicht für 96 Punkte Höhe auch bei quer geschnittenen Bildern.
    static let maxPixel = 480

    static func image(_ data: Data, maxPixel: Int = Thumbs.maxPixel) -> UIImage? {
        // Länge und Prüfsumme des Endes unterscheiden Fotos sicher genug; die ganze Datei zu lesen, kostete bei jeder Zeile Zeit.
        let key = "\(data.count)-\(ZipArchive.crc32(Data(data.suffix(2_048))))-\(maxPixel)" as NSString
        if let known = cache.object(forKey: key) { return known }
        let options = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true,
                       kCGImageSourceThumbnailMaxPixelSize: maxPixel] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let small = CGImageSourceCreateThumbnailAtIndex(source, 0, options) else { return UIImage(data: data) }
        let image = UIImage(cgImage: small)
        cache.setObject(image, forKey: key)
        return image
    }
}

/// Foto eines Stücks; ohne Foto sein Bild aus dem Modell der Wohnung.
struct ItemThumb: View {
    let data: Data?
    let piece: Furniture
    var color: PieceColor = .neutral
    var size: CGFloat = 64

    var body: some View {
        Group {
            if let data, let image = Thumbs.image(data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Tone.soft.overlay {
                    Image("\(piece.asset())-frei").resizable().interpolation(.high).scaledToFit()
                        .overlay { if piece.takesColor { ColorLayer(asset: piece.asset(), color: color) } }
                        .padding(size * 0.1)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Der Prüfstatus, überall gleich: die offene Frage („Anzahl stimmt?“), halbfett und dunkel.
enum CheckTag {
    static func text(_ question: String) -> Text {
        Text(question).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.ink)
    }

    /// Wert, dahinter bei Bedarf die Frage. Passt sie nicht mehr in die Zeile, steht sie ganz darunter statt umbrochen.
    @ViewBuilder static func line(_ value: String, _ question: String?) -> some View {
        let price = Text(value).font(.subheadline).foregroundStyle(Tone.mute)
        if let question {
            let dot = Text(verbatim: " · ").font(.subheadline).foregroundStyle(Tone.mute)
            ViewThatFits(in: .horizontal) {
                (price + dot + text(question)).lineLimit(1)
                VStack(alignment: .leading, spacing: 1) {
                    price
                    text(question)
                }
            }
        } else {
            price
        }
    }
}

/// Zeile eines Eintrags: Foto, Name, darunter der Wert und die offene Frage, rechts „Beleg da“.
struct ItemRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let item: Item

    var body: some View {
        let big = typeSize.isAccessibilitySize
        HStack(alignment: .center, spacing: 12) {
            if !big {
                let piece = Furniture.of(item)
                ItemThumb(data: item.photo, piece: piece, color: PieceColor.of(item.name, kind: piece))
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(item.titleWithCount(item.displayName)).font(.body).foregroundStyle(Tone.ink)
                CheckTag.line(item.valueLine, big ? nil : item.checkQuestion)
                if big { state }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if !big { state.fixedSize() }
        }
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, minHeight: 78, alignment: .leading)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var state: some View {
        if let question = item.checkQuestion {
            // Neben Name und Wert steht sie schon in der Zeile darüber.
            if typeSize.isAccessibilitySize { CheckTag.text(question) }
        } else if item.hasReceipt {
            Text(T("item.receipt")).font(.subheadline).foregroundStyle(Tone.mute)
        }
    }
}

extension Item {
    /// Kurzer Name für enge Stellen: „Sofa, 2-Sitzer, Stoff grau“ wird „Sofa“.
    var shortName: String {
        let head = displayName.split(separator: ",").first.map(String.init) ?? displayName
        return head.trimmingCharacters(in: .whitespaces)
    }
}

/// Balken für den Anteil an der Versicherungssumme: dunkel bis zur unteren, blass bis zur oberen Schätzung.
struct ShareBar: View {
    /// Farbe bis zur oberen Schätzung, auch in der Erklärung darunter.
    static let upper = Tone.line.opacity(0.45)
    let low: Double
    let high: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Rectangle().fill(Tone.wall)
                Rectangle().fill(Self.upper).frame(width: length(high, proxy.size.width))
                Rectangle().fill(Tone.line).frame(width: length(low, proxy.size.width))
            }
        }
        .frame(height: 12)
        .clipShape(Capsule())
        .accessibilityHidden(true)
    }

    private func length(_ share: Double, _ width: CGFloat) -> CGFloat {
        share > 0 ? max(width * CGFloat(min(share, 1)), 6) : 0
    }
}

/// Fotos klein speichern und zuschneiden: reicht für Liste und PDF und spart Platz.
enum Photo {
    static func small(_ image: UIImage, maxSide: CGFloat = 900) -> Data? {
        let longest = max(image.size.width, image.size.height)
        guard longest > 0 else { return nil }
        let scale = longest > maxSide ? maxSide / longest : 1
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        return draw(size: size) { image.draw(in: CGRect(origin: .zero, size: size)) }.jpegData(compressionQuality: 0.75)
    }

    /// Ausschnitt um einen Gegenstand (Mitte in 0 bis 1000), quadratisch, ganz im Bild.
    static func cropRect(size: CGSize, spotX: Int, spotY: Int, share: CGFloat = 0.46) -> CGRect {
        let side = min(size.width, size.height) * share
        let x = CGFloat(spotX) / 1000 * size.width - side / 2
        let y = CGFloat(spotY) / 1000 * size.height - side / 2
        return CGRect(x: min(max(x, 0), size.width - side), y: min(max(y, 0), size.height - side), width: side, height: side)
    }

    /// Derselbe Ausschnitt quer, für das große Bild der Sache. Er wächst links und rechts gleich weit, damit die Sache in der Mitte
    /// bleibt: In der Liste zeigt das Quadrat in der Mitte genau dasselbe wie vorher.
    static func wideRect(size: CGSize, spotX: Int, spotY: Int, share: CGFloat = 0.46) -> CGRect {
        let square = cropRect(size: size, spotX: spotX, spotY: spotY, share: share)
        let room = min(square.minX, size.width - square.maxX)
        let extra = min(max(room, 0), square.width * 0.55)
        return square.insetBy(dx: -extra, dy: 0)
    }

    static func crop(_ image: UIImage, spotX: Int, spotY: Int, share: CGFloat = 0.46, maxSide: CGFloat = 640, wide: Bool = false) -> Data? {
        guard image.size.width > 0, image.size.height > 0 else { return nil }
        let rect = wide ? wideRect(size: image.size, spotX: spotX, spotY: spotY, share: share)
            : cropRect(size: image.size, spotX: spotX, spotY: spotY, share: share)
        // Nie größer als im Foto: Hochrechnen macht nur unscharf.
        let side = min(maxSide, rect.height.rounded(.down))
        guard side >= 1 else { return nil }
        let scale = side / rect.height
        let target = CGSize(width: (rect.width * scale).rounded(.down), height: side)
        let drawn = CGRect(x: -rect.minX * scale, y: -rect.minY * scale, width: image.size.width * scale, height: image.size.height * scale)
        return draw(size: target) { image.draw(in: drawn) }.jpegData(compressionQuality: 0.75)
    }

    /// Ausschnitt im Verhältnis 4 zu 3 für das kleine Bild in der Liste nach dem Foto, ganz im Bild.
    static func rowRect(size: CGSize, spotX: Int, spotY: Int, share: CGFloat) -> CGRect {
        let height: CGFloat = min(size.width, size.height) * min(share, 0.75)
        let width: CGFloat = height * 4 / 3
        let x: CGFloat = CGFloat(spotX) / 1000 * size.width - width / 2
        let y: CGFloat = CGFloat(spotY) / 1000 * size.height - height / 2
        return CGRect(x: min(max(x, 0), size.width - width), y: min(max(y, 0), size.height - height), width: width, height: height)
    }

    /// Dieser Ausschnitt in dreifacher Größe der Zeile.
    static func rowPicture(_ image: UIImage, spotX: Int, spotY: Int, share: CGFloat) -> UIImage? {
        guard image.size.width > 0, image.size.height > 0 else { return nil }
        let rect: CGRect = rowRect(size: image.size, spotX: spotX, spotY: spotY, share: share)
        let target = CGSize(width: 224, height: 168)
        let scale: CGFloat = target.height / rect.height
        let drawn = CGRect(x: -rect.minX * scale, y: -rect.minY * scale, width: image.size.width * scale, height: image.size.height * scale)
        return draw(size: target) { image.draw(in: drawn) }
    }

    /// Einmal verkleinert, bevor viele kleine Ausschnitte daraus werden.
    static func reduced(_ image: UIImage, maxSide: CGFloat = 1_600) -> UIImage {
        let longest: CGFloat = max(image.size.width, image.size.height)
        guard longest > maxSide else { return image }
        let scale: CGFloat = maxSide / longest
        let size = CGSize(width: (image.size.width * scale).rounded(.down), height: (image.size.height * scale).rounded(.down))
        return draw(size: size) { image.draw(in: CGRect(origin: .zero, size: size)) }
    }

    /// Lage eines Punkts, wenn das Foto die Fläche ganz füllt und übersteht; nil, wenn der Punkt abgeschnitten ist.
    static func place(spotX: Int, spotY: Int, image: CGSize, in area: CGSize) -> CGPoint? {
        guard (0...1000).contains(spotX), (0...1000).contains(spotY), image.width > 0, image.height > 0 else { return nil }
        let scale = max(area.width / image.width, area.height / image.height)
        let x = CGFloat(spotX) / 1000 * image.width * scale - (image.width * scale - area.width) / 2
        let y = CGFloat(spotY) / 1000 * image.height * scale - (image.height * scale - area.height) / 2
        guard x >= 0, y >= 0, x <= area.width, y <= area.height else { return nil }
        return CGPoint(x: x, y: y)
    }

    private static func draw(size: CGSize, _ body: () -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in body() }
    }
}

/// Text, der auch in sehr großer Schrift nur zwischen Wörtern umbricht: Das System trennt sonst mitten im Wort („lau-fen“).
/// Passt ein einzelnes Wort nicht in die Zeile, wird die Schrift kleiner.
struct WholeWordText: View {
    let text: String
    var style: UIFont.TextStyle = .body
    /// Seitenrand links und rechts.
    let margin: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            let width = UIScreen.main.bounds.width - 2 * margin
            let size = WholeWords.size(text, wanted: WholeWords.points(style, typeSize), width: width)
            Text(WholeWords.lines(text, size: size, width: width))
                .font(.system(size: size))
                .accessibilityLabel(text)
        } else {
            Text(text).font(Font(UIFont.preferredFont(forTextStyle: style, compatibleWith: WholeWords.traits(typeSize))))
        }
    }
}

enum WholeWords {
    static func traits(_ typeSize: DynamicTypeSize) -> UITraitCollection {
        UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
    }

    /// Punktgröße eines Textstils bei der eingestellten Schriftgröße.
    static func points(_ style: UIFont.TextStyle, _ typeSize: DynamicTypeSize) -> CGFloat {
        UIFont.preferredFont(forTextStyle: style, compatibleWith: traits(typeSize)).pointSize
    }

    /// Größte Schrift bis `wanted`, bei der das längste Wort in die Zeile passt.
    static func size(_ text: String, wanted: CGFloat, width: CGFloat, weight: UIFont.Weight = .regular) -> CGFloat {
        let longest = words(text).map { measure($0, wanted, weight) }.max() ?? 0
        let room = width * 0.96
        guard longest > room, longest > 0, room > 0 else { return wanted }
        return (wanted * room / longest).rounded(.down)
    }

    /// Setzt die Zeilenumbrüche selbst, immer an einem Leerzeichen.
    static func lines(_ text: String, size: CGFloat, width: CGFloat) -> String {
        var lines: [String] = []
        for word in words(text) {
            if let last = lines.last, measure(last + " " + word, size, .regular) <= width * 0.97 {
                lines[lines.count - 1] = last + " " + word
            } else {
                lines.append(word)
            }
        }
        return lines.joined(separator: "\n")
    }

    private static func words(_ text: String) -> [String] {
        text.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)
    }

    private static func measure(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]).width
    }
}
