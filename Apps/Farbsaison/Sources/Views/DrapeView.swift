import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Tücher“: das eigene Foto groß, darunter die Tuchfarbe als große Fläche direkt unter dem Kinn.
/// Farben wischen, eine festhalten und zwei nebeneinander vergleichen. Läuft ganz auf dem iPhone.
struct DrapeScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TypeReading.date, order: .reverse) private var readings: [TypeReading]
    let onScan: () -> Void
    let onTest: () -> Void
    @State private var saveFailed = false

    var body: some View {
        if let reading = readings.first {
            let kept = readings.lazy.compactMap(\.photo).first
            let selfie = SelfieMemory.shared.data
            DrapeView(type: reading.type, neighbour: ColorInsights.companion(readings)?.type, photoData: kept ?? selfie,
                      isUnsaved: kept == nil && selfie != nil, onTest: onTest) { image in
                if !DrapePhoto.store(image, readings: readings, context: context) { afterClosing { saveFailed = true } }
            }
            .saveFailedAlert($saveFailed)
        } else {
            StartScreen(title: T("drape.empty.title"), text: T("drape.empty.body"), onScan: onScan, onTest: onTest)
        }
    }
}

/// Das letzte Selfie, nur im Arbeitsspeicher: So liegen Tücher und Anprobe gleich unter dem eigenen Gesicht statt unter dem
/// Beispielbild. Gespeichert wird es dadurch nicht; mit dem Beenden der App ist es weg.
@MainActor
@Observable
final class SelfieMemory {
    static let shared = SelfieMemory()
    private(set) var data: Data?

    func remember(_ image: UIImage) {
        data = ImageTools.upright(image, maxSide: 1400).jpegData(compressionQuality: 0.85)
    }

    /// Nach „Das bin nicht ich“: wieder das Selfie davor.
    func restore(_ old: Data?) { data = old }

    func forget() { data = nil }
}

/// Genau ein Tücher-Foto wird behalten, verkleinert und neu gezeichnet (ohne Ort und Kameradaten).
@MainActor
enum DrapePhoto {
    /// `false`: Es ließ sich nicht sichern, das bisherige Foto ist noch da. `write` nur für Tests.
    static func store(_ image: UIImage?, readings: [TypeReading], context: ModelContext, write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        // Ein Foto aus der Cloud lädt manchmal lange: Was inzwischen gelöscht ist, darf nicht mehr beschrieben werden.
        let readings = readings.filter { !$0.isDeleted && $0.modelContext != nil }
        readings.forEach { $0.photo = nil }
        if let image {
            readings.first?.photo = ImageTools.upright(image, maxSide: 1400).jpegData(compressionQuality: 0.85)
        }
        guard context.keep(by: write) else { return false }
        // Ein neues Foto ersetzt das letzte Selfie, „löschen“ entfernt es mit.
        SelfieMemory.shared.forget()
        return true
    }
}

/// Ein Hinweis, der schon während des Schließens von Kamera oder Test aufgehen soll, ginge unter: kurz warten.
@MainActor
func afterClosing(_ action: @escaping @MainActor () -> Void) {
    Task { @MainActor in
        try? await Task.sleep(for: .milliseconds(700))
        action()
    }
}

/// Seite ohne Farbtyp: alle zwölf Typen als Streifen, ein Satz, ein Knopf.
struct StartScreen: View {
    let title: String
    let text: String
    let onScan: () -> Void
    let onTest: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SeasonRails(height: 240).edgeToEdge().padding(.bottom, 8)
                Text(title).heroText()
                Text(text).bodyText(Ink.quiet)
                Button(T("welcome.start"), action: onScan).buttonStyle(InkButtonStyle()).padding(.top, 8)
                Button(T("test.entry.new"), action: onTest).linkText().frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Ink.margin)
            .padding(.bottom, Ink.gap)
        }
        .clockGuard()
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
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Gemerkte Farben stehen bei der Anprobe vorn.
    @AppStorage(FavoriteColors.key) private var favorites = ""
    let type: SeasonType
    let neighbour: SeasonType?
    let photoData: Data?
    /// Das letzte Selfie liegt nur im Arbeitsspeicher.
    var isUnsaved = false
    let onTest: () -> Void
    let onPhoto: (UIImage?) -> Void

    @State private var choice: Choice = .own
    @State private var selected: NamedColor?
    /// Festgehaltene Farbe für den Vergleich (linke Hälfte des Tuchs).
    @State private var pinned: NamedColor?
    /// Naht im Vergleich, Anteil der Breite; `nil` = zwei Hälften ohne Naht (nur Bildschirmfotos).
    @State private var split: CGFloat?
    /// Naht beim Beginn des Wischens; `nil` = es wird nicht gezogen.
    @State private var dragStart: CGFloat?
    /// Der Finger wischt senkrecht: Dieser Zug gehört der Seite.
    @State private var isScrolling = false
    @State private var isSliding = false
    /// Fällt auch dann zurück, wenn das Rollen den Zug abbricht.
    @GestureState private var isTouched = false
    @State private var photo: UIImage?
    @State private var face: FaceSpot?
    @State private var searched = false
    @State private var showPicker = false
    @State private var showCamera = false

    private var sets: [Choice] { neighbour == nil ? [.own, .avoid] : [.own, .neighbour, .avoid] }
    private var colors: [NamedColor] {
        switch choice {
        case .own: return FavoriteColors.sorted(type.railOrder, stored: favorites)
        case .neighbour: return neighbour?.railOrder ?? type.railOrder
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
                    stage(size: CGSize(width: proxy.size.width, height: stageHeight(proxy)), top: photo == nil ? 0 : proxy.safeAreaInsets.top)
                    controls.padding(.top, 10)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDisabled(isSliding)
            // Das eigene Foto reicht bis unter die Uhr. Das Beispielbild ist kürzer und beginnt darunter, sonst läge die Stirn hinter der Uhr.
            .ignoresSafeArea(edges: photo == nil ? [] : .top)
        }
        .inkGround()
        .task(id: photoData) { await load() }
        .photoSource(picker: $showPicker, camera: $showCamera, front: true) { onPhoto($0) }
    }

    /// Ohne Foto ist das Beispielbild kürzer, damit Satz und Knopf im ersten Bild stehen.
    private func stageHeight(_ proxy: GeometryProxy) -> CGFloat {
        let whole = proxy.size.height + proxy.safeAreaInsets.top
        if photo == nil, typeSize.isAccessibilitySize { return 340 }
        return photo == nil ? max(340, min(460, whole - 364) - proxy.safeAreaInsets.top) : max(320, whole * 0.62)
    }

    private func load() async {
        guard let photoData, let image = UIImage(data: photoData) else {
            photo = nil
            face = nil
            searched = false
            // Vergleichen und andere Farbreihen gibt es nur am eigenen Foto.
            pinned = nil
            split = nil
            choice = .own
            selected = nil
            return
        }
        photo = image
        let found = await FaceFinder.find(in: image)
        guard !Task.isCancelled else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            face = found
            searched = true
        }
        if ScreenshotSupport.comparesCloths { showForScreenshot() }
    }

    /// Nur für Bildschirmfotos: eigenes Foto, links eine dunkle, rechts eine kräftige Farbe.
    private func showForScreenshot() {
        pinned = type.palette.min { ColorMath.luminance($0.hex) < ColorMath.luminance($1.hex) }
        selected = defaultColor
    }

    // MARK: Foto und Tuch

    private func stage(size: CGSize, top: CGFloat) -> some View {
        DrapeStage(photo: photo, face: face, size: size, color: current.hex, other: pinned?.hex,
                   tagTop: top + 8,
                   split: pinned == nil ? nil : split,
                   label: photo == nil ? "\(T("common.example")). \(T("drape.none", current.name))" : T("drape.a11y", spokenColors))
            .overlay(alignment: .top) {
                // Schleier unter Uhr und Akku: Auf dunklem Haar wären sie sonst kaum zu lesen.
                LinearGradient(stops: [.init(color: Ink.ground.opacity(0.85), location: 0), .init(color: Ink.ground.opacity(0.7), location: 0.6),
                                       .init(color: Ink.ground.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                    .frame(height: top + 14)
                    .opacity(photo == nil ? 0 : 1)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .topTrailing) {
                if photo != nil { photoMenu.padding(.top, 56) }
            }
            .overlay(alignment: .bottom) { names(width: size.width) }
            .overlay(alignment: .bottom) {
                if photo != nil { swipeArea(size: size) }
            }
    }

    private var spokenColors: String {
        guard let pinned else { return current.name }
        return "\(pinned.name), \(current.name)"
    }

    // MARK: Wischen

    /// Nur der Stoff reagiert: Ein Wisch nach links oder rechts legt zwei Farben nebeneinander und verschiebt die Naht.
    private func swipeArea(size: CGSize) -> some View {
        let clothTop = DrapeLayout(image: photo?.size ?? .zero, view: size, face: face).clothTop
        return Color.clear
            .frame(height: max(0, size.height - clothTop))
            .contentShape(Rectangle())
            .simultaneousGesture(
                DragGesture(minimumDistance: 10, coordinateSpace: .local)
                    .updating($isTouched) { _, touched, _ in touched = true }
                    .onChanged { drag($0, width: size.width) }
            )
            .onChange(of: isTouched) { _, touched in
                guard !touched else { return }
                dragStart = nil
                isScrolling = false
                isSliding = false
            }
            .accessibilityHidden(true)
    }

    private func drag(_ value: DragGesture.Value, width: CGFloat) {
        if dragStart == nil, !isScrolling {
            guard ClothSplit.isAcross(value.translation) else {
                isScrolling = true
                return
            }
            if pinned == nil {
                // Die Naht beginnt unter dem Finger.
                startComparing()
                dragStart = value.startLocation.x / max(width, 1)
                Achievements.mark(Achievements.drapeKey, context: context, badges: badges)
            } else {
                dragStart = (split ?? ClothSplit.middle) - value.translation.width / max(width, 1)
            }
            isSliding = true
        }
        guard let start = dragStart else { return }
        split = ClothSplit.dragged(from: start, by: value.translation.width, width: width)
    }

    /// Hält die Farbe links fest und legt rechts die nächste daneben.
    private func startComparing() {
        Haptics.tick()
        let left = current
        pinned = left
        selected = ClothSplit.partner(of: left, in: colors)
        split = ClothSplit.middle
    }

    /// Farbname groß auf dem Tuch; im Vergleich steht jeder Name auf seiner Hälfte.
    private func names(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if photo != nil, searched, face == nil {
                Text(T("drape.noface"))
                    .font(Face.font(14, relativeTo: .footnote))
                    .foregroundStyle(Ink.on(current.hex))
            }
            if let pinned, let split {
                seamNames(left: pinned, split: split, width: width)
            } else {
                HStack(alignment: .lastTextBaseline, spacing: 0) {
                    if let pinned { name(pinned).frame(maxWidth: .infinity, alignment: .leading) }
                    name(current).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        // Der Pullover im Beispielbild reicht nicht bis zum Rand: Der Name steht weiter innen auf dem Stoff.
        .padding(.leading, photo == nil ? 46 : Ink.margin)
        .padding(.trailing, photo == nil ? 38 : 12)
        .padding(.bottom, 14)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Jeder Name liegt fest auf seiner Seite; die Naht deckt ihn zu, wenn seine Farbe nicht mehr zu sehen ist.
    private func seamNames(left: NamedColor, split: CGFloat, width: CGFloat) -> some View {
        // So breit wie die Fläche ohne die Ränder der Namenszeile.
        let inner = max(0, width - Ink.margin - 12)
        let seam = min(max(width * split - Ink.margin, 0), inner)
        return ZStack(alignment: .bottom) {
            name(left)
                .frame(width: inner / 2, alignment: .leading)
                .frame(width: inner, alignment: .leading)
                .mask(alignment: .leading) { Rectangle().frame(width: seam) }
            name(current)
                .frame(width: inner / 2, alignment: .trailing)
                .frame(width: inner, alignment: .trailing)
                .mask(alignment: .trailing) { Rectangle().frame(width: inner - seam) }
        }
    }

    private func name(_ color: NamedColor) -> some View {
        Text(color.name)
            .font(Face.font(pinned == nil ? 30 : 20, .semibold, relativeTo: .title))
            .tracking(-0.4)
            .lineLimit(photo == nil ? 1 : 2)
            .minimumScaleFactor(0.5)
            .foregroundStyle(Ink.on(color.hex))
            .padding(.trailing, 8)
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
        VStack(alignment: .leading, spacing: 8) {
            strips
            if photo == nil {
                choosePhoto.padding(.top, 6)
            } else {
                choices
                VStack(alignment: .leading, spacing: 0) {
                    Button(pinned == nil ? T("drape.pin") : T("drape.unpin"), action: togglePin).linkText()
                    Text(T("drape.swipe")).quietText(13).padding(.bottom, 4)
                    Button(T("test.entry"), action: onTest).linkText()
                    if isUnsaved { Text(T("drape.session")).quietText(13).padding(.top, 4) }
                }
                .padding(.horizontal, Ink.margin)
            }
        }
        .padding(.bottom, 20)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Welche Farben: nur Wörter, das gewählte ist unterstrichen. Passt es nicht in die Breite, wird gewischt.
    private var choices: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                ForEach(sets) { value in
                    let isOn = value == choice
                    Button {
                        Haptics.tick()
                        select(value)
                    } label: {
                        Text(title(value))
                            .bodyText(isOn ? Ink.text : Ink.quiet, weight: isOn ? .semibold : .regular)
                            .padding(.vertical, 8)
                            .overlay(alignment: .bottom) {
                                if isOn { Rectangle().fill(Ink.text).frame(height: 2) }
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? [.isSelected] : [])
                }
            }
            .padding(.horizontal, Ink.margin)
        }
    }

    private func select(_ value: Choice) {
        guard value != choice else { return }
        choice = value
        selected = nil
        if value == .neighbour { Achievements.mark(Achievements.neighbourKey, context: context, badges: badges) }
    }

    /// Hält die Farbe links fest und legt rechts gleich eine andere daneben, damit man den Unterschied sieht.
    private func togglePin() {
        withAnimation(.easeInOut(duration: 0.2)) {
            if pinned != nil {
                Haptics.tick()
                pinned = nil
                split = nil
            } else {
                startComparing()
            }
        }
    }

    private var strips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(colors) { color in
                    SwatchFace(color: color.hex)
                        .clothShadow()
                        .frame(width: 50, height: color == current ? 100 : 76)
                        .frame(height: 104, alignment: .top)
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
            // Bei sehr großer Schrift zuerst die Knöpfe, damit keiner an der Menüleiste klebt.
            if !typeSize.isAccessibilitySize { purpose.padding(.bottom, 6) }
            Button(LocalCamera.isAvailable ? T("drape.camera") : T("drape.pick")) {
                if LocalCamera.isAvailable { showCamera = true } else { showPicker = true }
            }
            .buttonStyle(InkButtonStyle())
            if LocalCamera.isAvailable {
                Button(T("drape.pick")) { showPicker = true }.linkText()
            }
            if typeSize.isAccessibilitySize { purpose }
            Text(T("drape.local")).quietText(13).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Ink.margin)
    }

    private var purpose: some View {
        Text(T("next.drape.d")).bodyText().fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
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
