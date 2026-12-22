import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Kleidung prüfen: Foto machen oder wählen, das iPhone misst die Farbe in der Bildmitte (oder wo man hintippt) und
/// rechnet den Abstand zur eigenen Palette. Ohne Netz, ohne KI, das Foto verlässt das Gerät nicht.
struct ColorCheckView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Query(sort: \CheckedItem.date, order: .reverse) private var items: [CheckedItem]
    let type: SeasonType

    @State private var pickerItem: PhotosPickerItem?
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
    @State private var shown: NamedColor?

    private var color: UInt32? {
        guard let sample else { return nil }
        return white.map { ColorMath.balanced(sample.color, white: $0) } ?? sample.color
    }

    var body: some View {
        NavigationStack {
            Group {
                if let image, let color {
                    checked(image, color: color)
                } else {
                    start
                }
            }
            .inkGround()
            .navigationTitle(T("check.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
        .tint(Ink.text)
        .photosPicker(isPresented: $showPicker, selection: $pickerItem, matching: .images)
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                defer { pickerItem = nil }
                guard let data = try? await item.loadTransferable(type: Data.self),
                      let loaded = ImagePrep.downsampled(data: data, maxSide: 1400) else { return }
                show(loaded)
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            LocalCamera { show($0) }.ignoresSafeArea()
        }
        .fullScreenCover(item: $shown) { ColorShowView(colors: type.palette, start: $0) }
        .onAppear {
            if image == nil, let demo = ScreenshotSupport.checkPhoto { show(demo) }
        }
    }

    // MARK: Ohne Foto

    private var start: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("check.empty.title")).heroText(34).padding(.top, 24)
                Text(T("check.sub")).bodyText(Ink.quiet)
                if LocalCamera.isAvailable {
                    Button(T("check.camera")) { showCamera = true }.buttonStyle(InkButtonStyle()).padding(.top, 8)
                    Button(T("check.pick")) { showPicker = true }.buttonStyle(QuietButtonStyle())
                } else {
                    Button(T("check.pick")) { showPicker = true }.buttonStyle(InkButtonStyle()).padding(.top, 8)
                }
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

    private func checked(_ image: UIImage, color: UInt32) -> some View {
        let verdict = ColorVerdict(color, for: type)
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                photo(image, color: color)
                VStack(alignment: .leading, spacing: 20) {
                    if picksWhite {
                        Text(whiteFailed ? T("check.white.failed") : T("check.white.tap")).bodyText(weight: .medium)
                    }
                    comparison(verdict)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(verdict.stage.title).heroText(28)
                        if let text = verdict.differenceText { Text(text).bodyText() }
                        if let avoid = verdict.avoid { Text(T("check.avoid", avoid.name)).bodyText() }
                        if verdict.stage != .near { Text(T("check.away")).bodyText(Ink.quiet) }
                        if sample?.isMixed == true { Text(T("check.pattern")).bodyText(Ink.quiet) }
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Button(white == nil ? T("check.white") : T("check.white.off")) { toggleWhite() }.linkText()
                        Button(T("check.other")) { restart() }.linkText()
                    }
                    Text(T("check.light")).quietText(13)
                }
                .padding(.horizontal, Ink.margin)
            }
            .padding(.bottom, Ink.gap)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar {
                Button(saved ? T("check.saved") : T("check.save")) { save(image, color: color) }
                    .buttonStyle(InkButtonStyle())
                    .disabled(saved)
            }
        }
    }

    private func photo(_ image: UIImage, color: UInt32) -> some View {
        let ratio = image.size.width / max(image.size.height, 1)
        return GeometryReader { proxy in
            Image(uiImage: image)
                .resizable()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .overlay {
                    Circle()
                        .fill(Color(hex: color))
                        .frame(width: 40, height: 40)
                        .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
                        .shadow(color: .black.opacity(0.45), radius: 3)
                        .position(x: spot.x * proxy.size.width, y: spot.y * proxy.size.height)
                }
                .contentShape(Rectangle())
                .onTapGesture { location in
                    tapped(CGPoint(x: location.x / max(proxy.size.width, 1), y: location.y / max(proxy.size.height, 1)))
                }
        }
        .aspectRatio(ratio, contentMode: .fit)
        .frame(maxHeight: 380)
        .frame(maxWidth: .infinity)
        .background(Ink.second)
        .accessibilityElement()
        .accessibilityLabel(T("check.a11y"))
    }

    /// Gemessene und nächste eigene Farbe stoßen aneinander: So sieht man den Unterschied sofort.
    private func comparison(_ verdict: ColorVerdict) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 0) {
                Color(hex: verdict.color)
                Color(hex: verdict.nearest.hex).onTapGesture { shown = verdict.nearest }
            }
            .frame(height: 84)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Ink.line, lineWidth: 0.75) }
            HStack(alignment: .top) {
                Text(T("check.measured", ColorMath.word(verdict.color))).quietText(14)
                Spacer(minLength: 12)
                Text(T("check.yours", verdict.nearest.name)).quietText(14).multilineTextAlignment(.trailing)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Messen

    private func show(_ loaded: UIImage) {
        image = ImageTools.upright(loaded, maxSide: 1400)
        spot = CGPoint(x: 0.5, y: 0.5)
        white = nil
        picksWhite = false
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
        context.insert(CheckedItem(color: color, thumbnail: ImageTools.thumbnail(cgImage, around: point)))
        try? context.save()
        saved = true
        Haptics.success()
    }
}

/// Gemerktes Teil: Bild, Farbe und wie nah sie an der jetzigen Palette liegt (immer frisch gerechnet).
struct CheckedRow: View {
    let item: CheckedItem
    let type: SeasonType

    var body: some View {
        let verdict = ColorVerdict(item.color, for: type)
        HStack(spacing: 14) {
            HStack(spacing: 0) {
                if let data = item.thumbnail, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill().frame(width: 56, height: 56).clipped()
                }
                Color(hex: item.color).frame(width: 18, height: 56)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(ColorMath.word(item.color)).bodyText(weight: .medium)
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

    var body: some View {
        List {
            if items.isEmpty {
                Text(T("items.empty")).bodyText(Ink.quiet).listRowSeparator(.hidden)
            }
            ForEach(items) { CheckedRow(item: $0, type: type) }
                .onDelete { offsets in
                    offsets.map { items[$0] }.forEach { context.delete($0) }
                    try? context.save()
                }
        }
        .listStyle(.plain)
        .navigationTitle(T("items.title"))
        .toolbar { if !items.isEmpty { EditButton() } }
    }
}
