import SwiftUI
import SwiftData
import PhotoCore

/// Kleidung prüfen: Foto machen oder wählen, das iPhone misst die Farbe in der Bildmitte (oder wo man hintippt) und
/// rechnet den Abstand zur eigenen Palette. Ohne Netz, ohne KI, das Foto verlässt das Gerät nicht.
struct ColorCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CheckedItem.date, order: .reverse) private var items: [CheckedItem]
    let type: SeasonType

    @State private var showPicker = false
    @State private var showCamera = false
    @State private var image: UIImage?
    /// Gemessene Stelle als Anteil des Bildes (0 bis 1).
    @State private var spot = CGPoint(x: 0.5, y: 0.5)
    @State private var sample: ColorMath.Sample?
    /// Farbe einer weißen Stelle, mit der das Licht ausgeglichen wird.
    @State private var white: UInt32?
    @State private var picksWhite = false
    @State private var whiteFailed = false
    @State private var saved = false
    /// Das Merken ließ sich nicht sichern.
    @State private var saveFailed = false
    @State private var shown: NamedColor?

    private var color: UInt32? {
        guard let sample else { return nil }
        return white.map { ColorMath.balanced(sample.color, white: $0) } ?? sample.color
    }

    var body: some View {
        VStack(spacing: 0) {
            bar
            if let image, let color {
                GeometryReader { proxy in checked(image, color: color, size: proxy.size) }
            } else {
                start
            }
        }
        .inkGround()
        .photoSource(picker: $showPicker, camera: $showCamera) { show($0) }
        .fullScreenCover(item: $shown) { ColorShowView(colors: type.railOrder, start: $0) }
        .alert(T("save.failed.title"), isPresented: $saveFailed) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("save.failed.text"))
        }
        .onAppear {
            if image == nil, let demo = ScreenshotSupport.checkPhoto { show(demo, at: ScreenshotSupport.checkSpot) }
        }
    }

    /// Schließen links, neues Foto rechts.
    private var bar: some View {
        HStack {
            CloseButton(disc: Ink.second) { dismiss() }
            Spacer(minLength: 12)
            if image != nil { Button(T("check.other")) { restart() }.linkText() }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, Ink.margin)
        .padding(.bottom, 12)
    }

    // MARK: Ohne Foto

    private var start: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                StripRail(colors: type.railOrder, height: 190, rolls: true) { shown = $0 }.edgeToEdge()
                Text(T("check.empty.title")).heroText().padding(.top, 12)
                Text(T("check.sub")).bodyText(Ink.quiet)
                if LocalCamera.isAvailable {
                    Button(T("check.camera")) { showCamera = true }.buttonStyle(InkButtonStyle()).padding(.top, 8)
                    Button(T("check.pick")) { showPicker = true }.buttonStyle(QuietButtonStyle())
                } else {
                    Button(T("check.pick")) { showPicker = true }.buttonStyle(InkButtonStyle()).padding(.top, 8)
                }
                Text(T("check.light")).quietText(13)
                Text(T("check.local")).quietText(13)
                if !items.isEmpty {
                    Text(T("items.title")).sectionText().padding(.top, 24)
                    ForEach(items.prefix(6)) { CheckedRow(item: $0, type: type) }
                }
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, Ink.gap)
        }
    }

    // MARK: Mit Foto

    private func checked(_ image: UIImage, color: UInt32, size: CGSize) -> some View {
        let verdict = ColorVerdict(color, for: type)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                stage(image, verdict: verdict, size: CGSize(width: size.width, height: min(425, max(260, size.height - 322))))
                VStack(alignment: .leading, spacing: 8) {
                    if picksWhite {
                        Text(whiteFailed ? T("check.white.failed") : T("check.white.tap")).bodyText(weight: .medium)
                        Text(T("check.light")).quietText(13)
                    } else {
                        Text(verdict.stage.title).heroText(34)
                        findings(verdict)
                        Text(T("check.spot")).bodyText(Ink.quiet)
                    }
                    Button(white == nil ? T("check.white") : T("check.white.off")) { toggleWhite() }.linkText()
                }
                .padding(.horizontal, Ink.margin)
                .padding(.top, 20)
            }
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(showsLine: false) {
                Button(saved ? T("check.saved") : T("check.save")) { save(image, color: color) }
                    .buttonStyle(InkButtonStyle())
                    .disabled(saved)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    /// Worin sich die Farbe unterscheidet und was das heißt.
    @ViewBuilder
    private func findings(_ verdict: ColorVerdict) -> some View {
        if verdict.stage == .near {
            Text(verdict.closeText).bodyText()
        } else {
            Text(verdict.differenceText ?? T("check.yours", verdict.nearest.name)).bodyText()
        }
        if let avoid = verdict.avoid { Text(T("check.avoid", avoid.name)).bodyText() }
        if verdict.stage != .near { Text(T("check.away")).bodyText(Ink.quiet) }
        if sample?.isMixed == true { Text(T("check.pattern")).bodyText() }
    }

    /// Das Foto unter der eigenen Leiste. Die nächste eigene Farbe hängt herab, direkt an ihr die gemessene: Stoff an Stoff sieht man,
    /// wie nah sie sich sind. Passt die Farbe, liegen beide neben dem Messkreis auf dem Stoff.
    private func stage(_ image: UIImage, verdict: ColorVerdict, size: CGSize) -> some View {
        let colors = type.railOrder
        let index = colors.firstIndex(of: verdict.nearest)
        let frames = RailLayout(count: colors.count, width: size.width, wide: index, wideWidth: Self.stripWidth).frames
        let strip = index.flatMap { frames.indices.contains($0) ? frames[$0] : nil }
        let area = CGSize(width: size.width, height: size.height - Self.photoTop)
        let layout = CheckLayout(image: image.size, view: area, spot: spot, strip: strip)
        let whole = length(verdict, layout: layout, height: size.height)
        let tail: CGFloat = whole >= 220 ? 88 : 58
        return ZStack(alignment: .topLeading) {
            photo(image, layout: layout, area: area, color: verdict.color).offset(y: Self.photoTop)
            if let strip {
                MeasuredStrip(color: verdict.color, width: strip.upperBound - strip.lowerBound, start: Self.railHeight, length: whole)
                    .offset(x: strip.lowerBound)
            }
            StripRail(colors: colors, height: Self.railHeight, drops: index.map { [$0: whole - tail] } ?? [:],
                      wide: index, wideWidth: Self.stripWidth) { shown = $0 }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.8), value: spot)
        .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.8), value: verdict.nearest)
    }

    private static let stripWidth: CGFloat = 96
    private static let railHeight: CGFloat = 40
    /// Das Foto beginnt knapp unter der Oberkante der Leiste, damit unter den Zacken keine Lücke bleibt.
    private static let photoTop: CGFloat = 30

    /// Länge beider Streifen zusammen. Passt: bis über die Mitte des Fotos. Sonst enden sie über dem Kreis und erreichen die Stelle nicht.
    private func length(_ verdict: ColorVerdict, layout: CheckLayout, height: CGFloat) -> CGFloat {
        if verdict.stage == .near { return min(300, height * 0.7) }
        return min(300, max(120, layout.spot.y + Self.photoTop - 39))
    }

    private func photo(_ image: UIImage, layout: CheckLayout, area: CGSize, color: UInt32) -> some View {
        ZStack(alignment: .topLeading) {
            Image(uiImage: image)
                .resizable()
                .frame(width: layout.imageFrame.width, height: layout.imageFrame.height)
                .offset(x: layout.imageFrame.minX, y: layout.imageFrame.minY)
            Circle()
                .stroke(.white, lineWidth: 3)
                .frame(width: 30, height: 30)
                .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                .offset(x: layout.spot.x - 15, y: layout.spot.y - 15)
        }
        .frame(width: area.width, height: area.height, alignment: .topLeading)
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture { location in tapped(layout.place(at: location)) }
        .accessibilityElement()
        .accessibilityLabel(T("check.a11y"))
        .accessibilityValue(T("check.measured", ColorMath.word(color)))
    }

    // MARK: Messen

    private func show(_ loaded: UIImage, at place: CGPoint = CGPoint(x: 0.5, y: 0.5)) {
        image = ImageTools.upright(loaded, maxSide: 1400)
        spot = place
        white = nil
        picksWhite = false
        whiteFailed = false
        measure()
    }

    private func restart() {
        image = nil
        sample = nil
        white = nil
        picksWhite = false
        saved = false
    }

    private func read(_ place: CGPoint) -> ColorMath.Sample? {
        guard let cgImage = image?.cgImage else { return nil }
        let x = min(max(place.x, 0), 0.999) * CGFloat(cgImage.width)
        let y = min(max(place.y, 0), 0.999) * CGFloat(cgImage.height)
        return ColorMath.sample(cgImage, at: CGPoint(x: x, y: y))
    }

    private func measure() {
        sample = read(spot)
        saved = false
    }

    private func tapped(_ place: CGPoint) {
        Haptics.tick()
        if picksWhite {
            guard let found = read(place), ColorMath.isUsableWhite(found.color) else {
                whiteFailed = true
                return
            }
            white = found.color
            picksWhite = false
            saved = false
        } else {
            spot = place
            measure()
        }
    }

    private func toggleWhite() {
        whiteFailed = false
        if white != nil {
            white = nil
            saved = false
        } else {
            picksWhite.toggle()
        }
    }

    private func save(_ image: UIImage, color: UInt32) {
        guard let cgImage = image.cgImage else { return }
        let point = CGPoint(x: spot.x * CGFloat(cgImage.width), y: spot.y * CGFloat(cgImage.height))
        let isNew = LookVariant.shown(UserDefaults.standard.string(forKey: LookVariant.storageKey) ?? "") == .bold
        let small = isNew ? ImageTools.thumbnail(cgImage, around: point, share: ImageTools.wideShare) : ImageTools.thumbnail(cgImage, around: point)
        context.insert(CheckedItem(color: color, thumbnail: small))
        guard context.keep() else {
            saveFailed = true
            return
        }
        saved = true
        Haptics.success()
    }
}

/// Die gemessene Farbe als Stoff: Sie hängt hinter dem eigenen Streifen und schaut unten hervor, ohne Fuge und ohne Schatten dazwischen.
private struct MeasuredStrip: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let color: UInt32
    let width: CGFloat
    /// Länge vor dem Fallen: hinter der Leiste.
    let start: CGFloat
    let length: CGFloat
    @State private var isDown = false

    var body: some View {
        SwatchFace(color: color)
            .clothShadow(lies: true)
            .overlay(alignment: .bottomLeading) {
                StripName(text: T("check.tag"), size: 15, color: color, width: width, lines: 1)
            }
            .frame(width: width, height: isDown || reduceMotion ? length : start)
            // Fällt zusammen mit dem eigenen Streifen (`StripRail`).
            .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.8).delay(0.25), value: isDown)
            .onAppear { isDown = true }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Gemerktes Teil: Bild, Farbe und wie nah sie an der jetzigen Palette liegt (immer frisch gerechnet).
struct CheckedRow: View {
    let item: CheckedItem
    let type: SeasonType

    var body: some View {
        let verdict = ColorVerdict(item.color, for: type)
        HStack(spacing: 14) {
            ItemPhoto(item: item).frame(width: 74, height: 56)
            VStack(alignment: .leading, spacing: 2) {
                // Passt das Teil, heißt es wie der Streifen, an dem es in der Palette hängt.
                Text(verdict.stage == .near ? verdict.nearest.name : ColorMath.word(item.color)).bodyText(weight: .medium)
                Text(verdict.stage.title).quietText(14)
            }
            Spacer(minLength: 8)
            Text(item.date.dayMonth).quietText(13)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Alle gemerkten Teile; wischen löscht.
struct CheckedItemsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckedItem.date, order: .reverse) private var items: [CheckedItem]
    let type: SeasonType
    /// Gelöschte Teile, das letzte zuerst zurück. Die Leiste läuft nicht von selbst ab.
    @State private var removed: [CheckedItemBackup] = []
    @State private var saveFailed = false

    var body: some View {
        List {
            if items.isEmpty {
                Text(T("items.empty")).bodyText(Ink.quiet).listRowSeparator(.hidden)
            }
            ForEach(items) { CheckedRow(item: $0, type: type) }
                .onDelete { offsets in
                    let gone = offsets.map { items[$0] }
                    let backups = gone.map { CheckedItemBackup($0) }
                    gone.forEach { context.delete($0) }
                    guard context.keep() else {
                        saveFailed = true
                        return
                    }
                    removed.append(contentsOf: backups)
                    AccessibilityNotification.Announcement(T("items.deleted")).post()
                }
        }
        .listStyle(.plain)
        .navigationTitle(T("items.title"))
        .saveFailedAlert($saveFailed)
        .toolbar { if !items.isEmpty { EditButton() } }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !removed.isEmpty { undoBar }
        }
    }

    private var undoBar: some View {
        BottomBar {
            Text(T("items.deleted")).bodyText().frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 16) {
                Button(T("undo.action"), action: undo).linkText()
                Spacer(minLength: 0)
                CloseButton { removed = [] }
            }
        }
    }

    private func undo() {
        guard let last = removed.last else { return }
        context.insert(last.item())
        guard context.keep() else {
            saveFailed = true
            return
        }
        removed.removeLast()
        Haptics.tick()
    }
}
