import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Reiter „Tücher“: das eigene Foto groß, darunter die Tuchfarbe als große Fläche direkt unter dem Kinn.
/// Farben wischen, eine festhalten und zwei nebeneinander vergleichen. Läuft ganz auf dem iPhone.
struct DrapeScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    let onScan: () -> Void

    var body: some View {
        if let reading = readings.first {
            DrapeView(type: reading.type, neighbour: neighbour(of: reading.type), photoData: readings.lazy.compactMap(\.photo).first) { image in
                store(image)
            }
        } else {
            StartScreen(title: T("drape.empty.title"), text: T("drape.empty.body"), onScan: onScan)
        }
    }

    private func neighbour(of type: SeasonType) -> SeasonType? {
        let other = ColorInsights.latestAnalysis(readings)?.runnerUpType
        return other == type ? nil : other
    }

    /// Genau ein Foto wird behalten, verkleinert und neu gezeichnet (ohne Ort und Kameradaten).
    private func store(_ image: UIImage?) {
        readings.forEach { $0.photo = nil }
        if let image {
            readings.first?.photo = ImageTools.upright(image, maxSide: 1400).jpegData(compressionQuality: 0.85)
        }
        try? context.save()
    }
}

/// Seite ohne Farbtyp: Fächer, ein Satz, ein Knopf.
struct StartScreen: View {
    let title: String
    let text: String
    let onScan: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ColorFan(colors: SeasonType.overview).frame(maxWidth: 460).frame(maxWidth: .infinity).padding(.top, 24)
                Text(title).heroText(34).padding(.top, 16)
                Text(text).bodyText(Ink.quiet)
                Button(T("welcome.start"), action: onScan).buttonStyle(InkButtonStyle()).padding(.top, 8)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, Ink.gap)
        }
        .inkGround()
    }
}

struct DrapeView: View {
    enum Choice: String, Identifiable {
        case own, neighbour, avoid
        var id: String { rawValue }
    }

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    let type: SeasonType
    let neighbour: SeasonType?
    let photoData: Data?
    let onPhoto: (UIImage?) -> Void

    @State private var choice: Choice = .own
    @State private var selected: NamedColor?
    /// Festgehaltene Farbe für den Vergleich (linke Hälfte des Tuchs).
    @State private var pinned: NamedColor?
    @State private var photo: UIImage?
    @State private var face: FaceSpot?
    @State private var searched = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var showPicker = false
    @State private var showCamera = false

    private var sets: [Choice] { neighbour == nil ? [.own, .avoid] : [.own, .neighbour, .avoid] }
    private var colors: [NamedColor] {
        switch choice {
        case .own: return type.palette
        case .neighbour: return neighbour?.palette ?? type.palette
        case .avoid: return type.avoid
        }
    }
    private var current: NamedColor { selected ?? defaultColor }
    /// Zuerst eine kräftige Farbe der Palette, damit das Tuch als Tuch erkennbar ist.
    private var defaultColor: NamedColor {
        choice == .avoid ? colors[0] : colors.max { ColorMath.lab($0.hex).chroma < ColorMath.lab($1.hex).chroma } ?? colors[0]
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    stage(size: CGSize(width: proxy.size.width, height: max(320, (proxy.size.height + proxy.safeAreaInsets.top) * 0.62)))
                    controls.padding(.top, 14)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
        }
        .inkGround()
        .task(id: photoData) { await load() }
        .photosPicker(isPresented: $showPicker, selection: $pickerItem, matching: .images)
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                defer { pickerItem = nil }
                guard let data = try? await item.loadTransferable(type: Data.self),
                      let image = ImagePrep.downsampled(data: data, maxSide: 1400) else { return }
                onPhoto(image)
            }
        }
        .fullScreenCover(isPresented: $showCamera) {
            LocalCamera(front: true) { onPhoto($0) }.ignoresSafeArea()
        }
    }

    private func load() async {
        guard let photoData, let image = UIImage(data: photoData) else {
            photo = nil
            face = nil
            searched = false
            return
        }
        photo = image
        let found = await FaceFinder.find(in: image)
        guard !Task.isCancelled else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            face = found
            searched = true
        }
    }

    // MARK: Foto und Tuch

    private func stage(size: CGSize) -> some View {
        let layout = DrapeLayout(image: photo?.size ?? .zero, view: size, face: face)
        let clothTop = photo == nil ? size.height * 0.62 : layout.clothTop
        return ZStack(alignment: .topLeading) {
            if let photo {
                Color(hex: current.hex)
                Image(uiImage: photo)
                    .resizable()
                    .frame(width: layout.imageFrame.width, height: layout.imageFrame.height)
                    .offset(x: layout.imageFrame.minX, y: layout.imageFrame.minY)
            } else {
                Ink.second
                placeholder(clothTop: clothTop, width: size.width)
            }
            cloth(size: CGSize(width: size.width, height: size.height - clothTop), center: layout.clothCenter)
                .offset(y: clothTop)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(photo == nil ? T("drape.none") : T("drape.a11y", current.name))
        .overlay(alignment: .topTrailing) {
            if photo != nil { photoMenu.padding(.top, 56) }
        }
        .overlay(alignment: .bottom) {
            if photo != nil, searched, face == nil {
                Text(T("drape.noface"))
                    .font(.footnote)
                    .foregroundStyle(ColorMath.luminance(current.hex) > 0.6 ? Color.black : Color.white)
                    .multilineTextAlignment(.center)
                    .padding(16)
            }
        }
    }

    /// Ohne Foto: ein gestricheltes Oval zeigt, wo das eigene Gesicht hinkommt. Kein gezeichnetes Gesicht.
    private func placeholder(clothTop: CGFloat, width: CGFloat) -> some View {
        let height = clothTop * 0.68
        return Ellipse()
            .strokeBorder(Ink.quiet, style: StrokeStyle(lineWidth: 1.5, dash: [7, 6]))
            .frame(width: height * 0.76, height: height)
            .overlay {
                Text(T("drape.yourface")).quietText(15).multilineTextAlignment(.center).padding(24)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .position(x: width / 2, y: clothTop - height / 2 + 8)
            .frame(width: width, height: clothTop + 40)
    }

    /// Das Tuch; mit festgehaltener Farbe links die eine, rechts die andere.
    private func cloth(size: CGSize, center: CGFloat) -> some View {
        // Der Ausschnitt ragt oben über die Fläche hinaus, deshalb malt die Füllung etwas höher als das Tuch.
        ZStack(alignment: .bottom) {
            DrapeShape(center: center).fill(Color(hex: current.hex))
            if let pinned {
                DrapeShape(center: center).fill(Color(hex: pinned.hex))
                    .mask(alignment: .leading) {
                        Rectangle().frame(width: size.width / 2, height: size.height * 2)
                    }
            }
        }
        .frame(width: size.width, height: size.height)
        .compositingGroup()
        .shadow(color: .black.opacity(0.22), radius: 7, y: -1)
        .animation(.easeInOut(duration: 0.2), value: current)
    }

    private var photoMenu: some View {
        Menu {
            if LocalCamera.isAvailable { Button(T("drape.camera")) { showCamera = true } }
            Button(T("drape.change")) { showPicker = true }
            Button(T("drape.delete"), role: .destructive) { onPhoto(nil) }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.6), radius: 3)
                .frame(width: 48, height: 48)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(T("drape.menu"))
        .padding(.trailing, 8)
    }

    // MARK: Farben

    private var controls: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(pinned.map { "\($0.name) | \(current.name)" } ?? current.name)
                    .bodyText(weight: .semibold)
                    .lineLimit(2)
                Spacer(minLength: 0)
                Button(pinned == nil ? T("drape.pin") : T("drape.unpin")) {
                    Haptics.tick()
                    withAnimation(.easeInOut(duration: 0.2)) { pinned = pinned == nil ? current : nil }
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Ink.text)
                .frame(minHeight: 44)
            }
            .padding(.horizontal, Ink.margin)
            strips
            Picker(T("tab.drape"), selection: $choice) {
                ForEach(sets) { Text(title($0)).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, Ink.margin)
            .onChange(of: choice) { _, new in
                selected = nil
                if new == .neighbour { Achievements.mark(Achievements.neighbourKey, context: context, badges: badges) }
            }
            if photo == nil { choosePhoto }
        }
        .padding(.bottom, 20)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var strips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(colors) { color in
                    StripFace(color: color)
                        .frame(width: 52, height: color == current ? 84 : 66)
                        .frame(height: 84, alignment: .bottom)
                        .contentShape(Rectangle())
                        .onTapGesture { choose(color) }
                        .accessibilityElement()
                        .accessibilityLabel(color.name)
                        .accessibilityAddTraits(color == current ? [.isButton, .isSelected] : .isButton)
                        .accessibilityAction { choose(color) }
                }
            }
            .padding(.horizontal, Ink.margin)
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: current)
    }

    private var choosePhoto: some View {
        VStack(spacing: 10) {
            Button(LocalCamera.isAvailable ? T("drape.camera") : T("drape.pick")) {
                if LocalCamera.isAvailable { showCamera = true } else { showPicker = true }
            }
            .buttonStyle(InkButtonStyle())
            if LocalCamera.isAvailable {
                Button(T("drape.pick")) { showPicker = true }.linkText()
            }
            Text(T("drape.local")).quietText(13).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Ink.margin)
    }

    private func choose(_ color: NamedColor) {
        Haptics.tick()
        selected = color
        if photo != nil { Achievements.mark(Achievements.drapeKey, context: context, badges: badges) }
    }

    private func title(_ value: Choice) -> String {
        switch value {
        case .own: return T("drape.own")
        case .neighbour: return neighbour?.title ?? T("drape.own")
        case .avoid: return T("drape.avoid")
        }
    }
}
