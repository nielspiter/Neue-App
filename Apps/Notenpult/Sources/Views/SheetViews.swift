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

/// Notenfoto in voller Breite; am linken Rand je Abschnitt eine Klammer mit den Takten.
struct SheetPhoto: View {
    let image: UIImage
    let pageIndex: Int
    let sections: [PieceSection]
    var selected: UUID?

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
            .overlay(alignment: .topLeading) {
                GeometryReader { geo in
                    ForEach(sections) { section in
                        if let area = section.area, area.pageIndex == pageIndex { bracket(section, area, geo.size) }
                    }
                }
            }
    }

    private func bracket(_ section: PieceSection, _ area: PhotoArea, _ size: CGSize) -> some View {
        let color = selected == nil || selected == section.id ? (section.difficulty >= SheetMarks.hardLevel ? NoteInk.blue : NoteInk.dark) : NoteInk.soft
        let height = max(14, (area.bottom - area.top) * size.height - 8)
        let line = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
        return ZStack(alignment: .topLeading) {
            // Heller Rand, damit die Klammer auch auf dunklem Tisch neben dem Blatt zu sehen ist.
            BracketShape().stroke(Color.white, style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round)).frame(width: 9)
            BracketShape().stroke(color, style: line).frame(width: 9)
            Text(SheetMarks.tag(section))
                .font(.custom(NotenpultStyle.face(.medium), fixedSize: 12))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 7).padding(.vertical, 3)
                .background(color, in: Capsule())
                .fixedSize()
                .offset(x: 0, y: -24)
        }
        .frame(width: 140, height: height, alignment: .topLeading)
        .offset(x: 7, y: area.top * size.height + 4)
        .accessibilityElement()
        .accessibilityLabel(section.title)
    }

    /// Auf dem Foto liegt immer helles Papier: feste Farben, auch im dunklen Modus.
    private enum NoteInk {
        static let dark = Color(red: 0x1F / 255, green: 0x2A / 255, blue: 0x3A / 255)
        static let blue = Color(red: 0x25 / 255, green: 0x63 / 255, blue: 0xEB / 255)
        static let soft = Color(red: 0x8A / 255, green: 0x94 / 255, blue: 0xA3 / 255)
    }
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

/// Beim Üben: der Ausschnitt mit genau den Takten, die dran sind.
struct SectionCrop: View {
    let image: UIImage
    let label: String
    var height: CGFloat = 124

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .top) { Image(uiImage: image).resizable().scaledToFill() }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Stil.hairline, lineWidth: 1))
            .contentShape(Rectangle())
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
    }

    /// Schneidet den Abschnitt aus dem (aufrecht gespeicherten) Foto, mit etwas Rand oben und unten.
    static func crop(_ image: UIImage, _ area: PhotoArea) -> UIImage? {
        guard let cg = image.cgImage else { return nil }
        let height = CGFloat(cg.height)
        let top = max(0, area.top - 0.015) * height
        let bottom = min(1, area.bottom + 0.015) * height
        guard bottom - top > 8 else { return nil }
        let rect = CGRect(x: 0, y: top, width: CGFloat(cg.width), height: bottom - top).integral
        return cg.cropping(to: rect).map { UIImage(cgImage: $0) }
    }
}

/// Das ganze Notenblatt: vergrößern, blättern, Fotos hinzufügen und die Takte des Abschnitts darauf verschieben.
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

    private var piece: Piece? { store.piece(pieceID) }

    var body: some View {
        VStack(spacing: 0) {
            SheetHead(action: placing ? T("common.save") : nil, onClose: { if placing { placing = false } else { dismiss() } }) {
                if let sectionID { store.setArea(area, pieceID: pieceID, sectionID: sectionID) }
                placing = false
            }
            if images.isEmpty {
                empty
            } else {
                TabView(selection: $page) {
                    ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                        pageView(image, index).tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: images.count > 1 && !placing ? .always : .never))
                bottom
            }
        }
        .pultBackground()
        .onAppear(perform: load)
        .onChange(of: picks) { _, items in Task { await add(items) } }
    }

    @ViewBuilder
    private func pageView(_ image: UIImage, _ index: Int) -> some View {
        if placing {
            ScrollView { AreaPicker(image: image, area: Binding(get: { area ?? PhotoArea(pageIndex: index, top: 0.1, bottom: 0.3) }, set: { area = $0 })).padding(12) }
                .onAppear { if area?.pageIndex != index { area = PhotoArea(pageIndex: index, top: 0.1, bottom: 0.3) } }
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
                if let section = piece?.section(sectionID) {
                    Button {
                        area = section.area?.pageIndex == page ? section.area : PhotoArea(pageIndex: page, top: 0.1, bottom: 0.3)
                        placing = true
                    } label: { Text(T("sheet.place", section.barsText)) }
                        .buttonStyle(.pultSecondary)
                }
                if images.count < 4 { picker(T("sheet.add")).buttonStyle(.pultLink) }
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
            picker(T("sheet.add")).buttonStyle(.pult).padding(.top, 12)
            Spacer()
        }
        .pultMargins()
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Fotoauswahl des iPhones: Die App sieht nur, was gewählt wird, und fragt darum nicht nach der ganzen Mediathek.
    private func picker(_ title: String) -> some View {
        PhotosPicker(selection: $picks, maxSelectionCount: max(1, 4 - images.count), matching: .images) { Text(title) }
    }

    private func load() {
        guard let piece else { return }
        images = (0..<(piece.photoFiles?.count ?? 0)).compactMap { store.photo(of: piece, page: $0) }
        page = min(piece.section(sectionID)?.area?.pageIndex ?? 0, max(0, images.count - 1))
        if UserDefaults.standard.bool(forKey: "shotPlace") {
            area = piece.section(sectionID)?.area
            placing = true
        }
    }

    private func add(_ items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        var loaded: [UIImage] = []
        for item in items {
            if let raw = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: raw) { loaded.append(image) }
        }
        store.addPages(loaded, to: pieceID)
        picks = []
        load()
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
