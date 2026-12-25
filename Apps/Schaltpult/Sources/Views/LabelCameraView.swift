import Accessibility
import PhotosUI
import PhotoCore
import SwiftUI

/// Maße der Kamera auf dem ganzen Bildschirm. Reine Rechnung, damit Tests jede Größe prüfen: Im Fernseher steht nie ein Wort,
/// nichts überlappt, jede Tippfläche hat mindestens 44 pt.
struct CameraLayout: Equatable {
    /// Der Fernseher als Rahmen, 16 : 10 wie ein übliches Typenschild mit etwas Luft; ohne seine Beinchen.
    let frame: CGRect
    /// Schließen, „Noch 3 gratis“, Blitz.
    let top: CGRect
    let sentence: CGRect
    /// „Schild nicht erreichbar?“
    let hint: CGRect
    let shutter: CGRect
    /// „Foto geht an … · Einzelheiten“
    let data: CGRect

    init(size: CGSize, safeTop: CGFloat, safeBottom: CGFloat, sentence high: CGFloat) {
        let low = size.height < 600, side: CGFloat = low ? 68 : 82, wide = size.width - 48
        top = CGRect(x: 14, y: safeTop + 4, width: size.width - 28, height: 44)
        data = CGRect(x: 24, y: size.height - max(safeBottom, 12) - 44, width: wide, height: 44)
        shutter = CGRect(x: (size.width - side) / 2, y: data.minY - (low ? 10 : 18) - side, width: side, height: side)
        // Satz, Rahmen und Knopf stehen als Gruppe mitten zwischen Kopf und Auslöser; wird es eng, gibt der Rahmen nach.
        let room = shutter.minY - 4 - top.maxY, above: CGFloat = low ? 14 : 20, below: CGFloat = low ? 6 : 10
        let height = min(min(wide, 420) / 1.6, (room - high - above - below - 44) / 1.1), width = height * 1.6
        let start = top.maxY + (room - high - above - 1.1 * height - below - 44) / 2
        sentence = CGRect(x: 24, y: start, width: wide, height: high)
        frame = CGRect(x: (size.width - width) / 2, y: sentence.maxY + above, width: width, height: height)
        hint = CGRect(x: 24, y: frame.maxY + 0.1 * height + below, width: wide, height: 44)
    }
}

/// Ein Bild aus der Mediathek, das vielleicht erst aus iCloud lädt. Was nach „Abbrechen“, nach dem Schließen oder nach einem neueren Bild
/// ankommt, wird verworfen: Es ersetzt nichts und kostet keine Prüfung.
@MainActor
@Observable
final class LabelPick {
    private(set) var isLoading = ShotArgs.has("loading")
    @ObservationIgnored private var work: Task<Void, Never>?

    /// `done(nil)`: Es ließ sich nicht laden.
    func load(_ fetch: @escaping () async -> Data?, done: @escaping (UIImage?) -> Void) {
        work?.cancel()
        isLoading = true
        work = Task {
            let data = await fetch()
            guard !Task.isCancelled else { return }
            isLoading = false
            done(data.flatMap { ImagePrep.downsampled(data: $0) })
        }
    }

    func cancel() {
        work?.cancel()
        work = nil
        isLoading = false
    }
}

/// Alles außer dem Bildschirm des Fernsehers.
private struct Outside: Shape {
    let hole: CGRect

    func path(in rect: CGRect) -> Path {
        var p = Path(rect)
        p.addPath(Path(roundedRect: hole, cornerRadius: hole.height * 0.19, style: .continuous))
        return p
    }
}

/// Kamera für das Typenschild: Der Zapuno-Fernseher ist der Rahmen, innen nur das Bild. Darüber ein Satz, darunter ein Knopf für den Fall,
/// dass niemand hinter den Fernseher kommt, unten der Datenhinweis. Beides öffnet ein Blatt in der Schriftgröße des iPhones.
struct LabelCameraView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var size
    @StateObject private var camera = LabelCamera()
    let onImage: (UIImage) -> Void
    let onClose: () -> Void

    enum Sheet: String, Identifiable {
        case far, data
        var id: String { rawValue }
    }
    @State private var sheet: Sheet? = ShotArgs.has("far") ? .far : (ShotArgs.has("sent") ? .data : nil)
    @State private var item: PhotosPickerItem?
    @State private var pick = LabelPick()
    /// Was gerade nicht ging: steht 4 s lang statt des Satzes da.
    @State private var trouble: String?
    @State private var clock: Task<Void, Never>?
    @State private var isBusy = false
    @State private var flashes = false

    /// Beispielfoto statt Kamerabild, nur für Bildschirmfotos.
    private var isShot: Bool { UserDefaults.standard.bool(forKey: "shotCameraPreview") }
    private var large: Bool { size.isAccessibilitySize }
    private var isOpen: Bool { camera.status == .ready || camera.status == .unknown }

    var body: some View {
        GeometryReader { geo in
            let inset = geo.safeAreaInsets
            let screen = CGSize(width: geo.size.width, height: geo.size.height + inset.top + inset.bottom)
            let words = Self.sentence(T("label.title"), in: screen.width - 48, large: large)
            let layout = CameraLayout(size: screen, safeTop: inset.top, safeBottom: inset.bottom, sentence: words.height)
            canvas(layout, words, screen)
                .frame(width: screen.width, height: screen.height)
                .offset(y: -inset.top)
        }
        .background(Color.black.ignoresSafeArea())
        .statusBarHidden()
        .onAppear { camera.start() }
        .onDisappear { camera.stop(); pick.cancel(); clock?.cancel() }
        .onChange(of: item) { _, new in if let new { load(new) } }
        .sheet(item: $sheet) { kind in
            SentencePage(title: T(kind == .far ? "cam.far" : "cam.sent.title"), text: Self.text(kind)) { sheet = nil }
        }
    }

    /// Der ganze Wortlaut hinter den beiden Knöpfen.
    static func text(_ kind: Sheet) -> String {
        kind == .far ? T("label.tip") + "\n\n" + T("cam.tilt") : T("label.privacy")
    }

    /// Der eine Satz über dem Rahmen: eine Zeile, wo sie passt; sonst zwei, an der ausgewogensten Lücke geteilt.
    static func sentence(_ text: String, in width: CGFloat, large: Bool) -> (lines: [String], size: CGFloat, height: CGFloat) {
        let base: CGFloat = large ? 28 : 20
        let one = Fit.size([text], in: width - 2, base, least: 0.1)
        if one >= base * 0.85 { return ([text], one, ceil(one * 1.3)) }
        let two = EchoText(text, size: 40).lines, points = Fit.size(two, in: width - 2, base, least: 0.5)
        return (two, points, ceil(points * 1.25 * CGFloat(two.count)))
    }

    private func canvas(_ l: CameraLayout, _ words: (lines: [String], size: CGFloat, height: CGFloat), _ screen: CGSize) -> some View {
        ZStack {
            picture(l, screen)
            if isOpen || isShot {
                Outside(hole: l.frame).fill(Palette.camera.opacity(0.6), style: FillStyle(eoFill: true)).allowsHitTesting(false)
                TVOutline().stroke(Color.white, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    .frame(width: l.frame.width, height: l.frame.height).position(x: l.frame.midX, y: l.frame.midY)
                    .allowsHitTesting(false).accessibilityHidden(true)
                sentence(l, words)
                loading(l)
            } else { closed(l) }
            head(l)
            foot(l)
            textKey(T("cam.sent", core.config.aiService.name), 15, .medium, underlined: false, in: l.data) { sheet = .data }.accessibilitySortPriority(4)
            if flashes { Color.white.allowsHitTesting(false) }
        }
        .accessibilityElement(children: .contain)
    }

    /// Solange ein Bild aus der Mediathek lädt: Ladezeichen im abgedunkelten Rahmen, und der Knopf darunter bricht ab.
    @ViewBuilder private func loading(_ l: CameraLayout) -> some View {
        if pick.isLoading {
            RoundedRectangle(cornerRadius: l.frame.height * 0.19, style: .continuous).fill(Palette.camera.opacity(0.85))
                .frame(width: l.frame.width, height: l.frame.height).position(x: l.frame.midX, y: l.frame.midY).allowsHitTesting(false)
            textKey(T("common.cancel"), 16, .semibold, underlined: true, in: l.hint) { pick.cancel() }.accessibilitySortPriority(5)
        } else {
            textKey(T("cam.far"), 16, .semibold, underlined: true, in: l.hint) { sheet = .far }.accessibilitySortPriority(5)
        }
        if pick.isLoading || (camera.status == .unknown && !isShot) {
            ProgressView().controlSize(.large).tint(.white).position(x: l.frame.midX, y: l.frame.midY).accessibilityHidden(true)
        }
    }

    /// Was nicht ging, steht 4 s lang an derselben Stelle und wächst dafür nach oben.
    private func sentence(_ l: CameraLayout, _ words: (lines: [String], size: CGFloat, height: CGFloat)) -> some View {
        let text = trouble ?? (pick.isLoading ? T("cam.loading") : words.lines.joined(separator: "\n"))
        let top = trouble != nil ? l.top.maxY : l.sentence.minY, high = l.sentence.maxY - top
        return Text(text).font(.system(size: trouble != nil ? 17 : words.size, weight: .semibold)).foregroundStyle(Color.white)
            .multilineTextAlignment(.center).minimumScaleFactor(0.7)
            .frame(width: l.sentence.width, height: high, alignment: .bottom)
            .position(x: l.sentence.midX, y: top + high / 2)
            .accessibilityAddTraits(.isHeader).accessibilitySortPriority(9)
    }

    /// Weißer Text als Taste auf der Abdunklung.
    private func textKey(_ word: String, _ points: CGFloat, _ weight: Font.Weight, underlined: Bool, in rect: CGRect, action: @escaping () -> Void) -> some View {
        let font = Fit.size([word], in: rect.width - 8, large ? points + 5 : points, least: 0.7)
        return Button(action: action) {
            Text(word).font(.system(size: font, weight: weight)).underline(underlined).lineLimit(1).foregroundStyle(Color.white)
                .frame(width: rect.width, height: rect.height).contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
        .position(x: rect.midX, y: rect.midY)
        .accessibilityShowsLargeContentViewer { Text(word) }
    }

    // MARK: Bild

    @ViewBuilder private func picture(_ l: CameraLayout, _ screen: CGSize) -> some View {
        if isShot { ShotLabel(frame: l.frame, screen: screen) } else if camera.status == .ready {
            LabelPreview(session: camera.session) { camera.focus(at: $0) }
                .gesture(MagnificationGesture().onChanged { camera.zoom($0, ended: false) }.onEnded { camera.zoom($0, ended: true) })
                .accessibilityHidden(true)
        }
    }

    /// Kamera verboten oder keine da: der Satz des Kerns und der Weg in die Einstellungen; die Mediathek bleibt unten links.
    private func closed(_ l: CameraLayout) -> some View {
        let denied = camera.status == .denied, high = l.shutter.minY - 12 - l.top.maxY
        return ScrollView {
            VStack(spacing: 24) {
                if pick.isLoading { ProgressView().controlSize(.large).tint(.white).accessibilityHidden(true) }
                Text(pick.isLoading ? T("cam.loading") : trouble ?? CoreText.current(denied ? "capture.denied" : "capture.unavailable")).font(StyleFont.text(17, .medium))
                    .foregroundStyle(Color.white).multilineTextAlignment(.center)
                if pick.isLoading {
                    Button { pick.cancel() } label: {
                        Text(T("common.cancel")).font(StyleFont.text(17, .semibold)).foregroundStyle(Color.white).frame(minWidth: 120, minHeight: 48).contentShape(Rectangle())
                    }
                    .buttonStyle(PressShrink())
                } else if denied { MainButton(title: CoreText.current("capture.openSettings"), action: openSettings) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24).padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: high)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: high)
        .position(x: l.top.midX, y: l.top.maxY + high / 2)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    // MARK: Tasten

    /// Wie viele Fotos noch gratis sind; nil: gekauft.
    private var freeLeft: Int? {
        let gate = core.gate
        guard !core.purchases.hasAccess, gate.freeScans > 0, gate.freeScansLeft > 0 || gate.paidScansLeft == 0 else { return nil }
        return gate.freeScansLeft
    }

    @ViewBuilder private func head(_ l: CameraLayout) -> some View {
        icon("xmark", T("plus.close"), action: onClose).position(x: l.top.minX + 22, y: l.top.midY).accessibilitySortPriority(10)
        if let freeLeft {
            Text(String(format: CoreText.current("capture.freeLeft"), freeLeft)).font(.system(size: large ? 20 : 15, weight: .medium))
                .foregroundStyle(Color.white).lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: l.top.width - 110).position(x: l.top.midX, y: l.top.midY).accessibilitySortPriority(8)
        }
        if isShot || (camera.status == .ready && camera.hasFlash) {
            icon(camera.flashOn ? "bolt.fill" : "bolt.slash", CoreText.current("capture.flash")) { camera.flashOn.toggle() }
                .accessibilityValue(T(camera.flashOn ? "a11y.on" : "a11y.off"))
                .position(x: l.top.maxX - 22, y: l.top.midY).accessibilitySortPriority(6)
        }
    }

    @ViewBuilder private func foot(_ l: CameraLayout) -> some View {
        let side = l.shutter.width, edge = l.data.minX + 28
        PhotosPicker(selection: $item, matching: .images) { face("photo.on.rectangle") }
            .buttonStyle(PressShrink())
            .accessibilityLabel(CoreText.current("capture.library"))
            .position(x: edge, y: l.shutter.midY).accessibilitySortPriority(3)
        Button(action: shoot) {
            ZStack {
                Circle().strokeBorder(Color.white, lineWidth: 5)
                Circle().fill(Color.white).padding(8).scaleEffect(isBusy ? 0.85 : 1)
            }
            .frame(width: side, height: side).contentShape(Circle())
        }
        .buttonStyle(PressShrink())
        .disabled(camera.status != .ready || isBusy || pick.isLoading)
        .opacity((camera.status == .ready || isShot) && !pick.isLoading ? 1 : 0.35)
        .accessibilityLabel(CoreText.current("capture.shutter"))
        .position(x: l.shutter.midX, y: l.shutter.midY).accessibilitySortPriority(7)
        if isShot || camera.status == .ready {
            icon("arrow.triangle.2.circlepath.camera", CoreText.current("capture.switch")) { camera.switchCamera() }
                .position(x: l.data.maxX - 28, y: l.shutter.midY).accessibilitySortPriority(2)
        }
    }

    private func face(_ symbol: String) -> some View {
        Image(systemName: symbol).font(.system(size: 21, weight: .medium)).foregroundStyle(Color.white)
            .frame(width: 56, height: 56).contentShape(Rectangle())
    }

    private func icon(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { face(symbol) }.buttonStyle(PressShrink()).accessibilityLabel(label)
    }

    // MARK: Foto

    private func shoot() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        withAnimation(.spring(response: 0.2)) { isBusy = true }
        camera.capture { image in
            isBusy = false
            guard let image else { say(T("cam.noPhoto")); return }
            withAnimation(.easeOut(duration: 0.08)) { flashes = true }
            withAnimation(.easeIn(duration: 0.25).delay(0.08)) { flashes = false }
            onImage(image)
        }
    }

    private func load(_ new: PhotosPickerItem) {
        trouble = nil
        if UIAccessibility.isVoiceOverRunning { AccessibilityNotification.Announcement(T("cam.loading")).post() }
        pick.load({ try? await new.loadTransferable(type: Data.self) }) { image in
            if let image { onImage(image) } else { say(CoreText.current("capture.loadFailed")) }
        }
        // Dasselbe Bild lässt sich danach noch einmal wählen.
        item = nil
    }

    private func say(_ text: String) {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        if UIAccessibility.isVoiceOverRunning { AccessibilityNotification.Announcement(text).post() }
        clock?.cancel()
        trouble = text
        clock = Task {
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled { trouble = nil }
        }
    }
}

/// Beispielfoto der Bildschirmfotos: das Schild so im Rahmen, wie es ein Mensch hält, dahinter die Rückwand.
private struct ShotLabel: View {
    let frame: CGRect
    let screen: CGSize

    var body: some View {
        // Im Foto (1480 × 1080) ist das Schild 1180 breit, seine Mitte liegt fast in der Mitte des Fotos.
        let width = max(frame.width * 1.13, screen.width), height = width * 1080 / 1480
        ZStack {
            Color(red: 0.08, green: 0.09, blue: 0.1)
            if let path = Bundle.main.path(forResource: "demo-photo", ofType: "jpg"), let image = UIImage(contentsOfFile: path) {
                Image(uiImage: image).resizable().frame(width: width, height: height)
                    .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.1), .init(color: .black, location: 0.9), .init(color: .clear, location: 1)],
                                         startPoint: .top, endPoint: .bottom))
                    .position(x: frame.midX, y: frame.midY + height * 0.01)
            }
        }
        .accessibilityHidden(true)
    }
}
