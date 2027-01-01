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

/// Lage eines Notenbilds: Die Notenlinien reichen von Rand zu Rand, Taktzahlen und Akkoladen dürfen links darüber hinausragen. Ist das
/// Bild dann höher als erlaubt, wird es kleiner statt abgeschnitten und steht mittig. Ohne Ansicht, damit es prüfbar ist.
struct StripLayout: Equatable {
    /// Größe des ganzen Bildes.
    let image: CGSize
    /// Linke obere Ecke des Bildes, gemessen im sichtbaren Streifen.
    let origin: CGPoint
    /// Höhe des sichtbaren Streifens.
    let height: CGFloat

    init(image size: CGSize, staves: SheetStaves, range: ClosedRange<Double>, width: CGFloat, margin: CGFloat, lead: CGFloat? = nil, limit: CGFloat = .infinity) {
        // `lead`: linker Rand, wenn er breiter ist als der rechte.
        let from: CGFloat = lead ?? margin
        let span = CGFloat(max(0.1, staves.right - staves.left)), room = max(1, width - from - margin)
        let part = CGFloat(range.upperBound - range.lowerBound)
        var w = room / span
        var h = w * size.height / max(size.width, 1)
        let scale = h * part > limit ? limit / (h * part) : 1
        w *= scale
        h *= scale
        image = CGSize(width: w, height: h)
        origin = CGPoint(x: from + (room - w * span) / 2 - CGFloat(staves.left) * w, y: -CGFloat(range.lowerBound) * h)
        height = h * part
    }
}

/// Schneidet nur oben und unten ab; seitlich darf eine Taktzahl hinausragen.
private struct OpenSides: Shape {
    func path(in rect: CGRect) -> Path { Path(rect.insetBy(dx: -60, dy: 0)) }
}

/// Ein waagerechter Streifen des Notenblatts, immer ganze Notenzeilen.
struct SheetStrip: View {
    let picture: SheetPicture
    let range: ClosedRange<Double>
    let width: CGFloat
    var margin: CGFloat = Stil.margin
    var lead: CGFloat?
    var limit: CGFloat = .infinity

    var body: some View {
        let layout = StripLayout(image: picture.size, staves: picture.staves, range: range, width: width, margin: margin, lead: lead, limit: limit)
        Color.clear
            .frame(width: width, height: layout.height)
            .overlay(alignment: .topLeading) {
                SheetImage(picture: picture)
                    .frame(width: layout.image.width, height: layout.image.height)
                    .offset(x: layout.origin.x, y: layout.origin.y)
            }
            .clipShape(OpenSides())
            .contentShape(Rectangle())
    }
}

/// Schneidet den Abschnitt aus dem (aufrecht gespeicherten) Foto, mit etwas Rand oben und unten.
enum SectionCrop {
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

/// Das ganze Notenblatt: vergrößern, das eigene Foto daneben ansehen, blättern, Seiten hinzufügen, umsortieren, entfernen und die Takte
/// des Abschnitts darauf einfassen. Quer füllt das Blatt die Breite.
struct SheetViewer: View {
    @Environment(PieceStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    let pieceID: UUID
    let sectionID: UUID?
    /// Kommt von „Takte markieren“: gleich mit den Griffen, und danach zurück zum Üben.
    var marksAtOnce = false
    @State private var page = 0
    @State private var picks: [PhotosPickerItem] = []
    @State private var area: PhotoArea?
    @State private var placing = false
    @State private var pictures: [SheetPicture] = []
    /// Zu jedem Bild die Nummer seiner Seite im Stück; sie weicht ab, wenn eine Datei fehlt.
    @State private var numbers: [Int] = []
    @State private var isLoading = true
    @State private var confirmRemove = false
    /// Das Foto, wie es aufgenommen wurde, statt der Druckseite.
    @State private var showsPhoto = false
    @State private var isAdding = false
    /// Ein Foto ließ sich nicht laden oder nicht sichern und fehlt: der Satz dazu.
    @State private var photoProblem: String?

    private var piece: Piece? { store.piece(pieceID) }
    private var section: PieceSection? { piece?.section(sectionID) }
    /// Nummer der gezeigten Seite im Stück.
    private var number: Int { numbers.indices.contains(page) ? numbers[page] : page }

    var body: some View {
        GeometryReader { geo in
            let wide = geo.size.width > geo.size.height
            VStack(alignment: .leading, spacing: 0) {
                SheetHead(action: headAction, onClose: close, onAction: headTapped)
                if isLoading {
                    ProgressView().tint(Stil.accent).frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if pictures.isEmpty {
                    empty
                } else if placing {
                    placePage(geo.size.width)
                } else {
                    if !wide { PultTitle(T(isPhoto ? "sheet.photo.title" : "sheet.title")).pultMargins().padding(.top, Stil.underHead) }
                    pages.padding(.top, wide ? 0 : 16)
                    if !wide { bottom }
                }
            }
        }
        .pultBackground()
        .task { await load(keeping: nil) }
        .onAppear { Drehung.open(true) }
        .onChange(of: placing) { _, now in Drehung.open(!now) }
        .onChange(of: page) { _, _ in showsPhoto = false }
        .onChange(of: picks) { _, items in Task { await add(items) } }
        .confirmationDialog(T("sheet.page.remove.title"), isPresented: $confirmRemove, titleVisibility: .visible) {
            Button(T("sheet.page.remove"), role: .destructive) {
                store.removePage(number, of: pieceID)
                // Bis die übrigen Seiten da sind, steht die entfernte nicht mehr da: Ein zweites „Entfernen“ träfe sonst die nächste.
                isLoading = true
                Task { await load(keeping: max(0, page - 1)) }
            }
        } message: {
            Text(T("sheet.page.remove.message"))
        }
        .alert(photoProblem ?? "", isPresented: Binding(get: { photoProblem != nil }, set: { if !$0 { photoProblem = nil } })) {
            Button(T("common.done"), role: .cancel) {}
        }
    }

    private func close() {
        if placing, !marksAtOnce {
            placing = false
        } else {
            Drehung.open(false)
            dismiss()
        }
    }

    // MARK: Druckseite oder Foto

    private var hasOriginal: Bool { piece.map { store.hasOriginal(of: $0, page: number) } ?? false }
    /// Ohne sichere Druckseite ist gleich das Foto zu sehen.
    private var isPhoto: Bool { showsPhoto || (pictures.indices.contains(page) && pictures[page].page == nil) }

    /// Beim Markieren „Sichern“, sonst der Wechsel zwischen Druckseite und Foto. Ist beides dasselbe Bild, entfällt der Knopf.
    private var headAction: String? {
        if placing { return T("common.save") }
        guard pictures.indices.contains(page), pictures[page].page != nil || hasOriginal else { return nil }
        return T(showsPhoto ? "sheet.photo.hide" : "sheet.photo.show")
    }

    private func headTapped() {
        guard placing else {
            showsPhoto.toggle()
            return
        }
        if let sectionID { store.setArea(area.map { whole($0) }, pieceID: pieceID, sectionID: sectionID) }
        if marksAtOnce { close() } else { placing = false }
    }

    /// Von Hand gezogene Kanten rücken in den nächsten weißen Zwischenraum.
    private func whole(_ area: PhotoArea) -> PhotoArea {
        guard let place = numbers.firstIndex(of: area.pageIndex), pictures.indices.contains(place), let ink = SheetInk(pictures[place].photo) else { return area }
        return ink.whole(area)
    }

    private var pages: some View {
        TabView(selection: $page) {
            ForEach(Array(pictures.enumerated()), id: \.offset) { index, picture in
                // Nach dem Umsortieren muss das Bild neu aufgebaut werden, nicht nur seine Stelle.
                pageView(picture, index).id(ObjectIdentifier(picture.photo)).tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    @ViewBuilder
    private func pageView(_ picture: SheetPicture, _ index: Int) -> some View {
        if showsPhoto, index == page {
            let original = piece.flatMap { store.original(of: $0, page: number) }
            ZoomImage(image: original ?? picture.photo, staves: nil).id("photo")
        } else if let printed = picture.page {
            ZoomImage(image: scheme == .dark ? printed.dark : printed.light, staves: picture.staves).id(scheme == .dark ? "dark" : "light")
        } else {
            ZoomImage(image: picture.photo, staves: nil)
        }
    }

    // MARK: Darunter

    /// Seite mit der daneben tauschen und bei ihr bleiben.
    private func move(_ step: Int) {
        let other = page + step
        guard pictures.indices.contains(other), numbers.indices.contains(other) else { return }
        store.swapPages(number, numbers[other], of: pieceID)
        pictures.swapAt(page, other)
        page = other
        Haptics.tick()
    }

    private var order: some View {
        HStack(spacing: 12) {
            RoundButton(symbol: "arrow.left", label: T("sheet.page.earlier")) { move(-1) }.disabled(page == 0).opacity(page == 0 ? 0.35 : 1)
            Text(T("sheet.page.number", page + 1, pictures.count)).stil(.subheadline, .regular, Stil.muted).lineLimit(1)
            RoundButton(symbol: "arrow.right", label: T("sheet.page.later")) { move(1) }
                .disabled(page + 1 >= pictures.count).opacity(page + 1 >= pictures.count ? 0.35 : 1)
        }
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var bottom: some View {
        VStack(spacing: 4) {
            if pictures.count > 1 { order }
            let row = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
            row {
                if pictures.count < PieceStore.maximumPages {
                    picker(T("sheet.add")).buttonStyle(.pultLink).disabled(isAdding).overlay { if isAdding { ProgressView() } }
                }
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                Button(T("sheet.page.remove")) { confirmRemove = true }.buttonStyle(PultLinkStyle(color: Stil.muted)).disabled(isAdding)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let section {
                Button {
                    area = section.area?.pageIndex == number ? section.area : PhotoArea(pageIndex: number, top: 0.1, bottom: 0.3)
                    placing = true
                } label: { Text(T("sheet.place", section.barsText)).lineLimit(1) }
                    .buttonStyle(.pultSecondary)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .pultMargins()
        .padding(.top, 12)
        .padding(.bottom, Stil.isSmall ? 12 : 4)
    }

    // MARK: Takte markieren

    private func placePage(_ width: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                TitleBlock(title: T("sheet.place", section?.barsText ?? ""), sub: T("sheet.place.hint"), subStyle: .body).pultMargins()
                if pictures.indices.contains(page) {
                    AreaPicker(picture: pictures[page], width: width,
                               area: Binding(get: { area ?? PhotoArea(pageIndex: number, top: 0.1, bottom: 0.3) }, set: { area = $0 }))
                }
            }
            .padding(.top, Stil.underHead)
            .padding(.bottom, 40)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            TitleBlock(title: T("sheet.empty.title"), sub: T("sheet.empty.text"), subStyle: .body).padding(.top, Stil.underHead)
            Spacer(minLength: 24)
            picker(T("sheet.add")).buttonStyle(.pult).disabled(isAdding).overlay { if isAdding { ProgressView() } }
                .padding(.bottom, Stil.isSmall ? 12 : 4)
        }
        .pultMargins()
    }

    /// Fotoauswahl des iPhones: Die App sieht nur, was gewählt wird, und fragt darum nicht nach der ganzen Mediathek.
    private func picker(_ title: String) -> some View {
        PhotosPicker(selection: $picks, maxSelectionCount: max(1, PieceStore.maximumPages - pictures.count), matching: .images) { Text(title) }
    }

    private func load(keeping wanted: Int?) async {
        guard let piece else { return }
        let stored = store.storedPages(of: piece), photos = stored.map(\.photo)
        // Bildschirmfotos (Startargument der CI): gleich fertig, damit kein Foto dazwischenkommt.
        let isShot = UserDefaults.standard.object(forKey: "shotStage") != nil
        let ready = isShot ? photos.map { SheetPicture($0) } : await SheetPicture.all(photos)
        showsPhoto = isShot && UserDefaults.standard.bool(forKey: "shotPhoto")
        pictures = ready
        numbers = stored.map(\.number)
        let marked = section?.area.flatMap { area in stored.firstIndex { $0.number == area.pageIndex } }
        page = min(wanted ?? marked ?? 0, max(0, ready.count - 1))
        if marksAtOnce, section != nil, !ready.isEmpty {
            area = marked == nil ? PhotoArea(pageIndex: number, top: 0.1, bottom: 0.3) : section?.area
            placing = true
        }
        isLoading = false
        if isShot, UserDefaults.standard.bool(forKey: "shotPlace") {
            area = section?.area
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
        let missing = items.count - loaded.count
        guard !loaded.isEmpty else {
            picks = []
            photoProblem = Self.problem(missing: missing, isSaved: true)
            return
        }
        // Gerade richten und verkleinern dauert bei großen Fotos: nicht auf dem Weg der Anzeige.
        let photos = loaded
        let ready = await Task.detached(priority: .userInitiated) { photos.map { PreparedPage.straightened($0) } }.value
        let first = pictures.count
        let isSaved = store.addPages(ready, to: pieceID)
        picks = []
        await load(keeping: first)
        photoProblem = Self.problem(missing: missing, isSaved: isSaved)
    }

    /// Was beim Hinzufügen schiefging; `nil` = alles da. `missing`: Fotos, die nicht zu laden waren, meist aus iCloud ohne Netz.
    nonisolated static func problem(missing: Int, isSaved: Bool) -> String? {
        var parts: [String] = []
        if missing > 0 { parts.append(T(missing == 1 ? "sheet.add.failed" : "sheet.add.failed.many")) }
        if !isSaved { parts.append(T("save.failed")) }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
}

/// Zwei Griffe, oben und unten, um die Takte eines Abschnitts einzufassen. Das Übrige des Blatts verblasst.
struct AreaPicker: View {
    let picture: SheetPicture
    let width: CGFloat
    @Binding var area: PhotoArea
    @State private var startTop: Double?
    @State private var startBottom: Double?

    var body: some View {
        let layout = StripLayout(image: picture.size, staves: picture.staves, range: 0...1, width: width, margin: Stil.margin)
        let height = layout.height, top = area.top * height, bottom = area.bottom * height
        SheetStrip(picture: picture, range: 0...1, width: width)
            .accessibilityHidden(true)
            .overlay(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    Rectangle().fill(Stil.paper.opacity(0.7)).frame(height: max(0, top))
                    Rectangle().fill(Stil.paper.opacity(0.7)).frame(height: max(0, height - bottom)).offset(y: bottom)
                    edge(top)
                    edge(bottom)
                    handle(T("sheet.place.top"), isTop: true, y: top) { move in
                        let start = startTop ?? area.top
                        startTop = start
                        area = area.moved(top: start + move / height)
                    } end: { startTop = nil } step: { area = area.moved(top: area.top + $0) }
                    handle(T("sheet.place.bottom"), isTop: false, y: bottom) { move in
                        let start = startBottom ?? area.bottom
                        startBottom = start
                        area = area.moved(bottom: start + move / height)
                    } end: { startBottom = nil } step: { area = area.moved(bottom: area.bottom + $0) }
                }
                .frame(width: width, height: height, alignment: .topLeading)
            }
    }

    private func edge(_ y: CGFloat) -> some View { Rectangle().fill(Stil.accentFill).frame(width: width, height: 3).offset(y: y - 1.5) }

    /// Der Griff sitzt außen an der Kante, damit er keine Note verdeckt.
    private func handle(_ label: String, isTop: Bool, y: CGFloat, drag: @escaping (CGFloat) -> Void, end: @escaping () -> Void,
                        step: @escaping (Double) -> Void) -> some View {
        let round: CGFloat = 14
        let shape = UnevenRoundedRectangle(topLeadingRadius: isTop ? round : 0, bottomLeadingRadius: isTop ? 0 : round,
                                           bottomTrailingRadius: isTop ? 0 : round, topTrailingRadius: isTop ? round : 0, style: .continuous)
        return shape.fill(Stil.accentFill)
            .frame(width: 60, height: 28)
            .overlay(Image(systemName: "chevron.up.chevron.down").font(.system(size: 14, weight: .semibold)).foregroundStyle(Stil.onAccent))
            .frame(width: 60, height: 60)
            .contentShape(Rectangle())
            .position(x: width / 2, y: isTop ? y - 14 : y + 14)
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

/// Welcher Ausschnitt eines rollenden Blatts zu sehen ist, als Anteil seiner Größe. Bleibt beim Start, beim Stopp und beim Drehen derselbe.
@Observable
final class RollPlace {
    /// Unten geht es noch weiter; nur das beobachtet eine Ansicht.
    fileprivate(set) var hasMore = false
    /// Der Spieler hat selbst gerollt oder vergrößert.
    @ObservationIgnored var isMoved = false
    /// `nil` = noch nicht gezeigt: Es beginnt beim Abschnitt.
    @ObservationIgnored var top: CGFloat?
    @ObservationIgnored var left: CGFloat = 0
    @ObservationIgnored var zoom: CGFloat = 1
    /// Die Fläche, die gerade zu sehen ist.
    @ObservationIgnored fileprivate(set) weak var view: PhotoRollView?
}

/// „Mehr Zeilen“ unter den ganzen Blättern: rollt ein Stück weiter. Am Ende ist der Knopf weg, sein Platz bleibt.
struct MoreLines: View {
    let place: RollPlace

    var body: some View {
        Button { place.view?.page() } label: {
            HStack(spacing: 4) {
                Text(T("sheet.more")).font(Stil.text(.subheadline)).lineLimit(1).minimumScaleFactor(0.7)
                Pfeil(art: .menu, color: Stil.accent)
            }
            .foregroundStyle(Stil.accent)
            .frame(minHeight: 36)
            .contentShape(Rectangle().inset(by: -4))
        }
        .buttonStyle(.plain)
        .opacity(place.hasMore ? 1 : 0)
        .disabled(!place.hasMore)
        .accessibilityHidden(!place.hasMore)
        .accessibilityIdentifier("moreLines")
    }
}

/// Die Blätter eines Stücks, dessen Zeilen nicht sicher erkannt sind: untereinander, rollend, ohne Rahmen. Eine Druckseite hält den Rand
/// der Noten, ein Foto geht bis an die Bildkanten.
struct SheetRoll: View {
    let sheets: [PlainSheet]
    /// Wo im ersten Blatt der Abschnitt beginnt (Anteil der Höhe).
    let start: Double
    let place: RollPlace
    /// Höhe der Fläche vor dem Spielen: Danach richtet sich, wo es beginnt, auch wenn gleich die höhere Fläche beim Spielen kommt.
    var resting: CGFloat?
    /// Die Fläche endet in einer weißen Lücke (`end`): Solange nicht gerollt wird, muss unten nichts ausblenden.
    var endsInGap = false
    @Environment(\.colorScheme) private var scheme

    private var margin: CGFloat { sheets.allSatisfy(\.isPrint) ? NoteRows.margin : 0 }

    /// Höhe aller Blätter zusammen bei dieser Bildbreite.
    func height(_ width: CGFloat) -> CGFloat { frames(width).last?.maxY ?? 0 }

    private func frames(_ width: CGFloat) -> [CGRect] { PhotoRollView.frames(sheets.map(\.light.size), width: width - 2 * margin) }

    /// Höhe, bei der am Anfang nur ganze Notenzeilen zu sehen sind, höchstens `height`; `nil` = keine Lücke zu finden.
    func end(_ width: CGFloat, height: CGFloat) -> CGFloat? {
        let frames = self.frames(width), total = frames.last?.maxY ?? 0
        var gaps: [ClosedRange<CGFloat>] = []
        for (sheet, frame) in zip(sheets, frames) {
            for gap in sheet.gaps {
                let from: CGFloat = frame.minY + CGFloat(gap.lowerBound) * frame.height, to: CGFloat = frame.minY + CGFloat(gap.upperBound) * frame.height
                gaps.append(from...max(from, to))
            }
        }
        return Self.end(gaps, top: PhotoRollView.top(start, first: frames.first?.height ?? 0, total: total, resting: resting ?? height), height: height, total: total)
    }

    static func end(_ gaps: [ClosedRange<CGFloat>], top: CGFloat, height: CGFloat, total: CGFloat) -> CGFloat? {
        let bottom = top + height
        guard bottom < total - 1 else { return height }
        guard let gap = gaps.last(where: { $0.lowerBound + 2 <= bottom }) else { return nil }
        let end = min(bottom, gap.lowerBound + min(12, (gap.upperBound - gap.lowerBound) / 2)) - top
        return end >= height / 2 ? end : nil
    }

    var body: some View {
        PhotoRoll(photos: sheets.map { scheme == .dark ? $0.dark : $0.light }, start: start, place: place, resting: resting, endsInGap: endsInGap).padding(.horizontal, margin)
    }
}

/// Bilder in voller Breite untereinander, rollend, mit zwei Fingern oder Doppeltipp zu vergrößern.
private struct PhotoRoll: UIViewRepresentable {
    let photos: [UIImage]
    let start: Double
    let place: RollPlace
    let resting: CGFloat?
    let endsInGap: Bool

    func makeUIView(context: Context) -> PhotoRollView { PhotoRollView(zoom: 5) }

    func updateUIView(_ view: PhotoRollView, context: Context) {
        view.accessibilityIdentifier = "photoRoll"
        view.endsInGap = endsInGap
        view.show(photos, start: start, place: place, resting: resting)
    }
}

final class PhotoRollView: UIScrollView, UIScrollViewDelegate {
    private let sheet = UIView()
    private var pictures: [UIImageView] = []
    private var start = 0.0
    private var place = RollPlace()
    private var resting: CGFloat?
    private var laidOut = CGSize.zero
    private var isPlacing = false
    /// Blendet unten weich aus, was noch weitergeht: So steht nie eine hart durchgeschnittene Notenzeile da.
    private let veil = CAGradientLayer()
    static let fade: CGFloat = 32
    var endsInGap = false {
        didSet { if endsInGap != oldValue { setNeedsLayout() } }
    }

    init(zoom: CGFloat) {
        super.init(frame: .zero)
        delegate = self
        maximumZoomScale = zoom
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        backgroundColor = .clear
        addSubview(sheet)
        let double = UITapGestureRecognizer(target: self, action: #selector(toggleZoom))
        double.numberOfTapsRequired = 2
        addGestureRecognizer(double)
    }

    required init?(coder: NSCoder) { return nil }

    /// Dieselbe Stelle `place` noch einmal: Es bleibt, wohin der Spieler gerollt und wie weit er vergrößert hat.
    func show(_ photos: [UIImage], start: Double, place: RollPlace, resting: CGFloat? = nil) {
        place.view = self
        let isSame = photos.count == pictures.count && zip(photos, pictures).allSatisfy { $0 === $1.image }
        guard !isSame || place !== self.place else { return }
        self.start = start
        self.place = place
        self.resting = resting
        pictures.forEach { $0.removeFromSuperview() }
        pictures = photos.map { photo in
            let view = UIImageView(image: photo)
            view.isAccessibilityElement = true
            view.accessibilityLabel = T("a11y.photo")
            sheet.addSubview(view)
            return view
        }
        laidOut = .zero
        setNeedsLayout()
    }

    /// Höhe jedes Fotos in voller Breite, und wo es anfängt.
    static func frames(_ sizes: [CGSize], width: CGFloat) -> [CGRect] {
        var y: CGFloat = 0
        return sizes.map { size -> CGRect in
            let height: CGFloat = width * size.height / max(size.width, 1)
            defer { y += height + 12 }
            return CGRect(x: 0, y: y, width: width, height: height)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        defer { drawVeil() }
        guard !pictures.isEmpty, bounds.width > 0, bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        isPlacing = true
        defer { isPlacing = false }
        setZoomScale(1, animated: false)
        let frames = Self.frames(pictures.map { $0.image?.size ?? .zero }, width: bounds.width)
        for (view, frame) in zip(pictures, frames) { view.frame = frame }
        sheet.frame = CGRect(x: 0, y: 0, width: bounds.width, height: frames.last?.maxY ?? 0)
        contentSize = sheet.frame.size
        if place.top == nil {
            place.top = Self.top(start, first: frames.first?.height ?? 0, total: contentSize.height, resting: resting ?? bounds.height) / max(contentSize.height, 1)
        }
        if place.zoom > 1 { setZoomScale(place.zoom, animated: false) }
        let top: CGFloat = (place.top ?? 0) * contentSize.height
        // Wird die Fläche höher, etwa beim Start, bleibt oben derselbe Takt stehen; notfalls ist unten etwas frei.
        contentInset.bottom = max(0, top + bounds.height - contentSize.height)
        contentOffset = CGPoint(x: place.left * contentSize.width, y: top)
        tellMore(top)
    }

    /// Unten fehlt mehr als nur weißer Rand.
    static func hasMore(_ top: CGFloat, height: CGFloat, total: CGFloat) -> Bool { top + height < total - 24 }

    private func tellMore(_ top: CGFloat) {
        let more = Self.hasMore(top, height: bounds.height, total: contentSize.height), place = self.place
        guard more != place.hasMore else { return }
        // Nicht mitten im Aufbau der Seite.
        DispatchQueue.main.async { place.hasMore = more }
    }

    /// Eine Fläche weiter, höchstens bis zum Ende. Endet sie nicht in einer Lücke, bleibt die angeschnittene Zeile noch einmal zu sehen.
    func page() {
        guard contentSize.height > 0, contentSize.width > 0 else { return }
        let step: CGFloat = max(44, bounds.height - (endsInGap && !place.isMoved ? 8 : 64))
        // Wer schnell zweimal tippt, kommt zwei Flächen weiter: Es zählt, wohin schon gerollt wird.
        let now: CGFloat = place.top.map { $0 * contentSize.height } ?? contentOffset.y
        let top: CGFloat = min(now + step, max(0, contentSize.height - bounds.height))
        place.isMoved = true
        place.zoom = zoomScale
        place.top = top / contentSize.height
        place.left = max(0, contentOffset.x) / contentSize.width
        contentInset.bottom = 0
        setContentOffset(CGPoint(x: contentOffset.x, y: top), animated: !UIAccessibility.isReduceMotionEnabled)
        tellMore(top)
    }

    /// Wo es beginnt: etwas Luft über dem Abschnitt, und nie so tief, dass unten Platz leer bliebe.
    static func top(_ start: Double, first: CGFloat, total: CGFloat, resting: CGFloat) -> CGFloat {
        min(max(0, CGFloat(start) * first - 12), max(0, total - resting))
    }

    /// Geht es unten weiter? Nicht, wenn die Fläche von selbst in einer weißen Lücke endet.
    var isFading: Bool { contentOffset.y + bounds.height < contentSize.height - 1 && (!endsInGap || place.isMoved) }

    private func drawVeil() {
        guard isFading, bounds.height > 0 else {
            layer.mask = nil
            return
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        veil.colors = [UIColor.black.cgColor, UIColor.black.cgColor, UIColor.clear.cgColor]
        veil.locations = [0, NSNumber(value: Double(1 - min(0.5, Self.fade / bounds.height))), 1]
        veil.frame = bounds
        layer.mask = veil
        CATransaction.commit()
    }

    /// Nur was der Spieler selbst bewegt, wird gemerkt.
    private func keep() {
        guard !isPlacing, contentSize.width > 0, contentSize.height > 0 else { return }
        place.isMoved = true
        place.zoom = zoomScale
        place.top = max(0, contentOffset.y) / contentSize.height
        place.left = max(0, contentOffset.x) / contentSize.width
        tellMore(contentOffset.y)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) { if isDragging || isDecelerating || isZooming { keep() } }
    func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) { keep() }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { sheet }

    @objc private func toggleZoom() { setZoomScale(zoomScale > 1 ? 1 : 2.5, animated: !UIAccessibility.isReduceMotionEnabled) }
}

/// Notenbild zum Vergrößern mit zwei Fingern oder Doppeltipp. Mit `staves` liegen die Notenlinien wie beim Üben von Rand zu Rand,
/// sonst füllt das Foto die Breite.
struct ZoomImage: UIViewRepresentable {
    let image: UIImage
    let staves: SheetStaves?

    func makeUIView(context: Context) -> ZoomScrollView { ZoomScrollView(image: image, staves: staves) }
    func updateUIView(_ view: ZoomScrollView, context: Context) {}
}

final class ZoomScrollView: UIScrollView, UIScrollViewDelegate {
    private let staves: SheetStaves?
    private let picture: UIImageView
    /// Trägt das Bild; sie wird vergrößert, damit auch der leere Rand mitwächst.
    private let sheet = UIView()
    private var laidOut = CGSize.zero

    init(image: UIImage, staves: SheetStaves?) {
        self.staves = staves
        picture = UIImageView(image: image)
        super.init(frame: .zero)
        delegate = self
        maximumZoomScale = 5
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never
        backgroundColor = .clear
        picture.isAccessibilityElement = true
        picture.accessibilityLabel = T("a11y.photo")
        sheet.clipsToBounds = true
        sheet.addSubview(picture)
        addSubview(sheet)
        let double = UITapGestureRecognizer(target: self, action: #selector(toggleZoom))
        double.numberOfTapsRequired = 2
        addGestureRecognizer(double)
    }

    required init?(coder: NSCoder) { return nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, bounds.height > 0, bounds.size != laidOut else { return }
        laidOut = bounds.size
        setZoomScale(1, animated: false)
        // Hochkant ist das Blatt immer ganz zu sehen; quer füllt es die Breite und rollt.
        let limit = bounds.width > bounds.height ? CGFloat.infinity : bounds.height
        let layout = StripLayout(image: picture.image?.size ?? bounds.size, staves: staves ?? SheetStaves(systems: [], left: 0, right: 1), range: 0...1,
                                 width: bounds.width, margin: staves == nil ? 0 : Stil.margin, limit: limit)
        picture.frame = CGRect(origin: layout.origin, size: layout.image)
        sheet.frame = CGRect(x: 0, y: 0, width: bounds.width, height: layout.height)
        contentSize = sheet.frame.size
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? { sheet }

    @objc private func toggleZoom() { setZoomScale(zoomScale > 1 ? 1 : 2.5, animated: !UIAccessibility.isReduceMotionEnabled) }
}
