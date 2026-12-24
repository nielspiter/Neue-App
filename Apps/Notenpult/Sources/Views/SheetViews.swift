import SwiftUI
import PhotosUI
import UIKit
import PhotoCore

/// Kurzname und Lage der Abschnitte auf dem Notenfoto.
enum SheetMarks {
    /// Ab dieser Schwierigkeit gilt ein Abschnitt als schwere Stelle.
    static let hardLevel = 4

    /// „1–8 · Thema“ oder „9–15“.
    static func tag(_ section: PieceSection) -> String {
        let bars = section.fromBar == section.toBar ? "\(section.fromBar)" : "\(section.fromBar)–\(section.toBar)"
        let name = section.label.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty || name == section.barsText ? bars : "\(bars) · \(name)"
    }

    /// Mindestens ein Abschnitt ist auf einem Foto verortet.
    static func canMark(_ sections: [PieceSection]) -> Bool { sections.contains { $0.area != nil } }
}

/// Eckige Klammer „[“.
struct BracketShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return p
    }
}

/// Notenbild in der Farbe der Seite. Ohne sichere Druckseite das Foto selbst, im dunklen Modus etwas gedämpft.
struct SheetImage: View {
    let picture: SheetPicture
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        if let page = picture.page {
            Image(uiImage: scheme == .dark ? page.dark : page.light).resizable()
        } else {
            Image(uiImage: picture.photo).resizable().colorMultiply(Color(white: scheme == .dark ? 0.85 : 1))
        }
    }
}

/// Beim Üben: der Ausschnitt mit genau den Takten, die dran sind, randlos über die Breite. Immer ganze Notensysteme: Ist der
/// Ausschnitt höher als erlaubt, wird er kleiner statt abgeschnitten.
struct SectionCrop: View {
    let picture: SheetPicture
    let label: String
    var limit: CGFloat = 220

    var body: some View {
        SheetImage(picture: picture)
            .aspectRatio(picture.size.width / max(picture.size.height, 1), contentMode: .fit)
            .frame(maxWidth: .infinity, maxHeight: limit)
            .contentShape(Rectangle())
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
    }

    /// Schneidet den Abschnitt aus dem (aufrecht gespeicherten) Foto, mit etwas Rand oben und unten.
    static func crop(_ image: UIImage, _ area: PhotoArea) -> UIImage? {
        guard let cg = image.cgImage else { return nil }
        let height = CGFloat(cg.height)
        let top = max(0, area.top - 0.006) * height
        let bottom = min(1, area.bottom + 0.006) * height
        guard bottom - top > 8 else { return nil }
        let rect = CGRect(x: 0, y: top, width: CGFloat(cg.width), height: bottom - top).integral
        return cg.cropping(to: rect).map { UIImage(cgImage: $0) }
    }
}

/// Das ganze Notenblatt: vergrößern, blättern, Seiten hinzufügen, umsortieren, entfernen und die Takte des Abschnitts darauf verschieben.
struct SheetViewer: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let pieceID: UUID
    let sectionID: UUID?
    @State private var page = 0
    @State private var picks: [PhotosPickerItem] = []
    @State private var area: PhotoArea?
    @State private var placing = false
    @State private var images: [UIImage] = []
    @State private var confirmRemove = false
    /// Das Foto, wie es aufgenommen wurde, statt des gerade gerichteten Blatts.
    @State private var showsOriginal = false
    @State private var isAdding = false

    private var piece: Piece? { store.piece(pieceID) }
    private var original: UIImage? { piece.flatMap { store.original(of: $0, page: page) } }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: headAction, onClose: { if placing { placing = false } else { dismiss() } }) {
                guard placing else {
                    showsOriginal.toggle()
                    return
                }
                if let sectionID { store.setArea(area.map { whole($0) }, pieceID: pieceID, sectionID: sectionID) }
                placing = false
            }
            if images.isEmpty {
                empty
            } else {
                TabView(selection: $page) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        // Nach dem Umsortieren muss das Bild neu aufgebaut werden, nicht nur seine Stelle.
                        pageView(image, index).id(ObjectIdentifier(image)).tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                bottom
            }
        }
        .pultBackground()
        .onAppear(perform: load)
        .onChange(of: page) { _, _ in showsOriginal = false }
        .onChange(of: picks) { _, items in Task { await add(items) } }
        .confirmationDialog(T("sheet.page.remove.title"), isPresented: $confirmRemove, titleVisibility: .visible) {
            Button(T("sheet.page.remove"), role: .destructive) {
                store.removePage(page, of: pieceID)
                load(keeping: max(0, page - 1))
            }
        } message: {
            Text(T("sheet.page.remove.message"))
        }
    }

    /// Beim Markieren „Sichern“, sonst der Weg zum Original, falls das Blatt gerichtet und zugeschnitten wurde.
    private var headAction: String? {
        if placing { return T("common.save") }
        guard !images.isEmpty, piece.map({ store.hasOriginal(of: $0, page: page) }) == true else { return nil }
        return T(showsOriginal ? "sheet.original.hide" : "sheet.original.show")
    }

    /// Von Hand gezogene Kanten rücken in den nächsten weißen Zwischenraum.
    private func whole(_ area: PhotoArea) -> PhotoArea {
        guard images.indices.contains(area.pageIndex), let ink = SheetInk(images[area.pageIndex]) else { return area }
        return ink.whole(area)
    }

    /// Seite mit der daneben tauschen und bei ihr bleiben.
    private func move(_ step: Int) {
        let other = page + step
        guard images.indices.contains(other) else { return }
        store.swapPages(page, other, of: pieceID)
        load(keeping: other)
        Haptics.tick()
    }

    private var order: some View {
        HStack(spacing: 12) {
            RoundButton(symbol: "arrow.left", label: T("sheet.page.earlier")) { move(-1) }.disabled(page == 0).opacity(page == 0 ? 0.35 : 1)
            Text(T("sheet.page.number", page + 1, images.count)).font(Stil.text(.subheadline)).monospacedDigit().foregroundStyle(Stil.muted)
                .fixedSize()
            RoundButton(symbol: "arrow.right", label: T("sheet.page.later")) { move(1) }
                .disabled(page + 1 >= images.count).opacity(page + 1 >= images.count ? 0.35 : 1)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder
    private func pageView(_ image: UIImage, _ index: Int) -> some View {
        if placing {
            ScrollView { AreaPicker(image: image, area: Binding(get: { area ?? PhotoArea(pageIndex: index, top: 0.1, bottom: 0.3) }, set: { area = $0 })).padding(12) }
                .onAppear { if area?.pageIndex != index { area = PhotoArea(pageIndex: index, top: 0.1, bottom: 0.3) } }
        } else if showsOriginal, index == page, let original {
            ZoomImage(image: original).id("original")
        } else {
            ZoomImage(image: image)
        }
    }

    private var bottom: some View {
        VStack(spacing: 4) {
            if placing {
                Text(T("sheet.place.hint")).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                if images.count > 1 { order.padding(.bottom, 6) }
                if let section = piece?.section(sectionID) {
                    Button {
                        area = section.area?.pageIndex == page ? section.area : PhotoArea(pageIndex: page, top: 0.1, bottom: 0.3)
                        showsOriginal = false
                        placing = true
                    } label: { Text(T("sheet.place", section.barsText)) }
                        .buttonStyle(.pultSecondary)
                }
                ChipFlow(spacing: 28) {
                    if images.count < PieceStore.maximumPages {
                        picker(T("sheet.add")).buttonStyle(.pultLink).disabled(isAdding).overlay { if isAdding { ProgressView() } }
                    }
                    Button(T("sheet.page.remove")) { confirmRemove = true }.buttonStyle(PultLinkStyle(color: Stil.muted))
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .pultMargins()
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 12) {
            Spacer()
            PultTitle(T("sheet.empty.title"))
            Text(T("sheet.empty.text")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
            picker(T("sheet.add")).buttonStyle(.pult).disabled(isAdding).overlay { if isAdding { ProgressView() } }.padding(.top, 12)
            Spacer()
        }
        .pultMargins()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Fotoauswahl des iPhones: Die App sieht nur, was gewählt wird, und fragt darum nicht nach der ganzen Mediathek.
    private func picker(_ title: String) -> some View {
        PhotosPicker(selection: $picks, maxSelectionCount: max(1, PieceStore.maximumPages - images.count), matching: .images) { Text(title) }
    }

    private func load() { load(keeping: nil) }

    private func load(keeping wanted: Int?) {
        guard let piece else { return }
        showsOriginal = false
        images = (0..<(piece.photoFiles?.count ?? 0)).compactMap { store.photo(of: piece, page: $0) }
        page = min(wanted ?? piece.section(sectionID)?.area?.pageIndex ?? 0, max(0, images.count - 1))
        if UserDefaults.standard.bool(forKey: "shotPlace") {
            area = piece.section(sectionID)?.area
            placing = true
        }
    }

    private func add(_ items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        isAdding = true
        defer { isAdding = false }
        var loaded: [UIImage] = []
        for item in items {
            if let raw = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: raw) { loaded.append(image) }
        }
        // Gerade richten und verkleinern dauert bei großen Fotos: nicht auf dem Weg der Anzeige.
        let photos = loaded
        let ready = await Task.detached(priority: .userInitiated) { photos.map { PreparedPage.straightened($0) } }.value
        store.addPages(ready, to: pieceID)
        picks = []
        load(keeping: images.count)
    }
}

/// Zwei Griffe, oben und unten, um die Takte eines Abschnitts auf dem Foto einzufassen.
struct AreaPicker: View {
    let image: UIImage
    @Binding var area: PhotoArea
    @State private var startTop: Double?
    @State private var startBottom: Double?
    /// Auf dem hellen Blatt immer das helle Blau, auch im dunklen Modus.
    private static let tone = Color(red: 0x25 / 255, green: 0x63 / 255, blue: 0xEB / 255)

    var body: some View {
        Image(uiImage: image).resizable().scaledToFit()
            .overlay {
                GeometryReader { geo in
                    let top = area.top * geo.size.height
                    let bottom = area.bottom * geo.size.height
                    ZStack(alignment: .topLeading) {
                        Rectangle().fill(Color.black.opacity(0.35)).frame(height: max(0, top))
                        Rectangle().fill(Color.black.opacity(0.35)).frame(height: max(0, geo.size.height - bottom)).offset(y: bottom)
                        handle(T("sheet.place.top"), y: top, width: geo.size.width) { move in
                            let start = startTop ?? area.top
                            startTop = start
                            area = area.moved(top: start + move / geo.size.height)
                        } end: { startTop = nil } step: { area = area.moved(top: area.top + $0) }
                        handle(T("sheet.place.bottom"), y: bottom, width: geo.size.width) { move in
                            let start = startBottom ?? area.bottom
                            startBottom = start
                            area = area.moved(bottom: start + move / geo.size.height)
                        } end: { startBottom = nil } step: { area = area.moved(bottom: area.bottom + $0) }
                    }
                }
            }
    }

    private func handle(_ label: String, y: CGFloat, width: CGFloat, drag: @escaping (CGFloat) -> Void, end: @escaping () -> Void,
                        step: @escaping (Double) -> Void) -> some View {
        ZStack {
            Rectangle().fill(Self.tone).frame(height: 2.5)
            Capsule().fill(Self.tone).frame(width: 54, height: 26)
                .overlay(Image(systemName: "chevron.up.chevron.down").font(.system(size: 12, weight: .bold)).foregroundStyle(Color.white))
        }
        .frame(width: width, height: 44)
        .contentShape(Rectangle())
        .position(x: width / 2, y: y)
        .highPriorityGesture(DragGesture(minimumDistance: 1).onChanged { drag($0.translation.height) }.onEnded { _ in end() })
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: step(-0.02)
            case .decrement: step(0.02)
            @unknown default: break
            }
        }
    }
}

extension PhotoArea {
    /// Neue Kante, immer auf dem Foto und mindestens 4 % hoch.
    func moved(top: Double? = nil, bottom: Double? = nil) -> PhotoArea {
        var out = self
        if let top { out.top = min(max(0, top), out.bottom - 0.04) }
        if let bottom { out.bottom = max(min(1, bottom), out.top + 0.04) }
        return out
    }
}

/// Foto zum Vergrößern mit zwei Fingern oder Doppeltipp.
struct ZoomImage: UIViewRepresentable {
    let image: UIImage

    func makeUIView(context: Context) -> ZoomScrollView { ZoomScrollView(image: image) }
    func updateUIView(_ view: ZoomScrollView, context: Context) {}
}

final class ZoomScrollView: UIScrollView, UIScrollViewDelegate {
    private let picture: UIImageView

    init(image: UIImage) {
        picture = UIImageView(image: image)
        super.init(frame: .zero)
        delegate = self
        maximumZoomScale = 5
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
        backgroundColor = .clear
        picture.contentMode = .scaleAspectFit
        picture.isAccessibilityElement = true
        picture.accessibilityLabel = T("a11y.photo")
        addSubview(picture)
        let double = UITapGestureRecognizer(target: self, action: #selector(toggleZoom))
        double.numberOfTapsRequired = 2
        addGestureRecognizer(double)
    }

    required init?(coder: NSCoder) { return nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        if zoomScale == 1 { picture.frame = bounds }
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { picture }

    @objc private func toggleZoom() { setZoomScale(zoomScale > 1 ? 1 : 2.5, animated: !UIAccessibility.isReduceMotionEnabled) }
}
