import SwiftUI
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

    /// Fester Bereich unten für den einen Hauptknopf der Seite.
    func bottomAction<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let inner = content()
        return safeAreaInset(edge: .bottom, spacing: 0) {
            inner
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 12)
                .frame(maxWidth: .infinity)
                .background(Tone.page)
        }
    }
}

/// Feine Linie zwischen Zeilen.
struct Rule: View {
    var body: some View { Rectangle().fill(Tone.rule).frame(height: 1).accessibilityHidden(true) }
}

/// Die eine große Zahl einer Seite: Zeile darüber, Betrag, Zeile darunter.
struct HeadNumber: View {
    let above: String
    let number: String
    let below: String
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 40

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(above).font(.callout).foregroundStyle(Tone.mute)
            Text(number)
                .font(.system(size: min(size, 60), weight: .light))
                .kerning(-0.8)
                .foregroundStyle(Tone.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.45)
                .accessibilityAddTraits(.isHeader)
            Text(below).font(.callout).foregroundStyle(Tone.mute)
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

/// Foto eines Stücks; ohne Foto seine Zeichnung aus dem Grundriss.
struct ItemThumb: View {
    let data: Data?
    let piece: Furniture
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Tone.room.overlay {
                    FurnitureShape(kind: piece)
                        .stroke(Tone.furniture, style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round))
                        .padding(size * 0.2)
                }
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Tone.rule, lineWidth: 1))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Zeile eines Eintrags: Foto, Name, darunter der Wert. „Bitte prüfen“ nur, wenn wirklich etwas offen ist.
struct ItemRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let item: Item
    /// Raum dazuschreiben (in Suchergebnissen).
    var showsRoom = false

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            if !typeSize.isAccessibilitySize {
                ItemThumb(data: item.photo, piece: Furniture.of(item.category, in: item.room?.kind ?? .other))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(item.titleWithCount(item.displayName)).font(.body).foregroundStyle(Tone.ink)
                Text(item.valueLine).font(.subheadline).foregroundStyle(Tone.mute)
                if let note { Text(note).font(.subheadline).foregroundStyle(item.needsCheck ? Tone.warn : Tone.mute) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var note: String? {
        var parts: [String] = []
        if showsRoom, let room = item.room { parts.append(room.name) }
        if item.needsCheck {
            parts.append(T("item.check"))
        } else if item.hasReceipt {
            parts.append(T("item.hasreceipt"))
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

/// Balken für den Anteil an der Versicherungssumme.
struct ShareBar: View {
    let value: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3).fill(Tone.rule)
                RoundedRectangle(cornerRadius: 3).fill(Tone.line)
                    .frame(width: max(proxy.size.width * min(max(value, 0), 1), value > 0 ? 4 : 0))
            }
        }
        .frame(height: 12)
        .accessibilityHidden(true)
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
    static func cropRect(size: CGSize, spotX: Int, spotY: Int) -> CGRect {
        let side = min(size.width, size.height) * 0.46
        let x = CGFloat(spotX) / 1000 * size.width - side / 2
        let y = CGFloat(spotY) / 1000 * size.height - side / 2
        return CGRect(x: min(max(x, 0), size.width - side), y: min(max(y, 0), size.height - side), width: side, height: side)
    }

    static func crop(_ image: UIImage, spotX: Int, spotY: Int, side: CGFloat = 640) -> Data? {
        guard image.size.width > 0, image.size.height > 0 else { return nil }
        let rect = cropRect(size: image.size, spotX: spotX, spotY: spotY)
        let scale = side / rect.width
        let drawn = CGRect(x: -rect.minX * scale, y: -rect.minY * scale, width: image.size.width * scale, height: image.size.height * scale)
        return draw(size: CGSize(width: side, height: side)) { image.draw(in: drawn) }.jpegData(compressionQuality: 0.75)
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
