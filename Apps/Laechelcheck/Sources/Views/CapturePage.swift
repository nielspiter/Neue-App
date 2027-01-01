import PhotosUI
import SwiftUI
import PhotoCore

/// Lage der Schablone im Kamerabild. Das Blatt liegt links, der Mund rechts daneben, ohne sich zu berühren.
struct MouthTemplate: Equatable {
    let paper: CGRect
    let mouth: CGRect

    init(_ size: CGSize) {
        let mouthWidth = size.width * 0.4
        let mouthHeight = min(mouthWidth * 0.45, size.height * 0.4)
        mouth = CGRect(x: size.width * 0.46, y: (size.height - mouthHeight) / 2, width: mouthWidth, height: mouthHeight)
        let paperHeight = min(size.width * 0.34, size.height * 0.7)
        paper = CGRect(x: size.width * 0.1, y: (size.height - paperHeight) / 2, width: size.width * 0.24, height: paperHeight)
    }
}

/// Kamera wie beim letzten Mal: oben das letzte gute Foto, darunter das laufende Bild, beide gleich groß. Eine feine
/// Mundkontur zeigt im laufenden Bild, wo der Mund im letzten Foto lag.
/// Kamera, Auslöser und Prüfung kommen vom Kern (`CapturePageContext`).
struct CapturePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let context: CapturePageContext
    /// Letztes vergleichbares Foto; `nil` beim ersten Mal.
    let last: SmileCheck?
    /// Merkt sich den Aufnahmetag eines Fotos aus der Mediathek.
    let photoDay: PhotoDay
    @State private var lastPicture: SmilePicture?

    /// Der Streifen oben zeigt den Mund herangeholt. Damit er im laufenden Bild bei normalem Armabstand ähnlich groß ist, wird
    /// auch dieses vergrößert gezeigt; aufgenommen wird das ganze Bild. Das Beispielfoto der Bildschirmfotos ist schon nah.
    private static var previewZoom: CGFloat { isShot ? 1 : 2 }
    private static var isShot: Bool { UserDefaults.standard.bool(forKey: "shotCameraPreview") }

    var body: some View {
        VStack(spacing: 0) {
            topBar.layoutPriority(typeSize.isAccessibilitySize ? 2 : 0)
            if let last {
                if typeSize.isAccessibilitySize { largeLive(last).layoutPriority(1) } else { matching(last) }
            } else {
                camera.layoutPriority(typeSize.isAccessibilitySize ? 1 : 0)
            }
            if typeSize.isAccessibilitySize { largeControls } else { controls }
        }
        .foregroundStyle(Smile.ink)
        .background(Smile.page.ignoresSafeArea())
        // Neue Aufnahme, auch nach „Neues Foto“: Der Tag des vorigen Fotos gilt nicht mehr.
        .onAppear { photoDay.reset() }
        .onChange(of: context.libraryItem.wrappedValue) { _, item in
            if let item { photoDay.read(item) }
        }
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            RoundButton(symbol: "xmark", label: T("common.close"), isBar: true, action: context.close)
            Text(context.title).font(.body.weight(.semibold)).multilineTextAlignment(.center)
                .lineLimit(2).minimumScaleFactor(0.6).frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            RoundButton(symbol: "arrow.triangle.2.circlepath", label: T("capture.switch"), isBar: true) {
                Haptics.tick()
                context.switchCamera()
            }
        }
        .padding(.horizontal, Smile.margin)
        .padding(.vertical, 8)
    }

    /// Vorbild und laufendes Bild teilen sich den Platz genau zur Hälfte.
    private func matching(_ last: SmileCheck) -> some View {
        GeometryReader { geo in
            let gap: CGFloat = 4
            let size = CGSize(width: geo.size.width, height: max((geo.size.height - gap) / 2, 1))
            VStack(spacing: gap) {
                CheckStrip(check: last, height: size.height, hasTag: true)
                live(size)
            }
        }
        .frame(minHeight: 240, maxHeight: .infinity)
        .task(id: last.id) { await loadLast(last) }
    }

    /// Größte Schrift: Für zwei Bilder fehlt der Platz. Das laufende Bild trägt „Jetzt“ und die Mundkontur vom letzten Foto.
    /// Nicht höher als ein Streifen der Breite, damit die Kontur zum Ausschnitt passt.
    private func largeLive(_ last: SmileCheck) -> some View {
        GeometryReader { geo in live(geo.size) }
            .frame(minHeight: 160, maxHeight: 230)
            .task(id: last.id) { await loadLast(last) }
    }

    private func loadLast(_ last: SmileCheck) async {
        guard !last.isGone else { return }
        lastPicture = await SmileAlbum.picture(last.id.uuidString, data: last.photo)
    }

    /// Lippenrand des letzten Fotos an derselben Stelle wie im Streifen darüber. In den Bildschirmfotos liegt der Mund des
    /// Beispielbilds schon genau richtig: Dort ist es dessen eigener Rand.
    private func lips(_ size: CGSize) -> LipLine? {
        if Self.isShot, let sample = Sample.today.picture {
            let frame = StripCrop.frame(image: sample.image.size, mouth: nil, strip: size)
            return Sample.today.lips?.placed(in: frame)
        }
        guard let picture = lastPicture, let lips = picture.look.lips else { return nil }
        let frame = StripCrop.frame(image: picture.image.size, mouth: picture.look.mouth, strip: size)
        return lips.placed(in: frame)
    }

    /// Kein Lippenrand gefunden: allgemeine Mundform mit etwas Luft.
    private func outline(_ size: CGSize) -> CGRect {
        let look = lastPicture?.look
        let mouth = StripCrop.mouthFrame(image: lastPicture?.image.size ?? .zero, mouth: look?.mouth, strip: size)
        guard look?.mouth != nil else { return mouth }
        return mouth.insetBy(dx: -mouth.width * 0.03, dy: -mouth.height * 0.08)
    }

    @ViewBuilder
    private func contour(_ size: CGSize) -> some View {
        if let lips = lips(size) {
            line(LipOutline(lips: lips))
        } else {
            let mouth = outline(size)
            line(MouthOutline())
                .frame(width: mouth.width, height: mouth.height)
                .position(x: mouth.midX, y: mouth.midY)
        }
    }

    /// Weiß mit dunklem Saum, damit die Linie auch auf heller Haut zu sehen ist.
    private func line<Outline: Shape>(_ shape: Outline) -> some View {
        ZStack {
            shape.stroke(Color.black.opacity(0.35), lineWidth: 3.5)
            shape.stroke(Color.white, lineWidth: 1.5)
        }
    }

    private func live(_ size: CGSize) -> some View {
        Color.black
            .overlay {
                context.preview.frame(width: size.width * Self.previewZoom, height: size.height * Self.previewZoom)
            }
            .frame(width: size.width, height: size.height)
            .clipped()
            .contentShape(Rectangle())
            .overlay {
                contour(size)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .overlay(alignment: .leading) {
                // Das laufende Bild hat noch kein sicheres Blatt: Das Wort bekommt immer einen weißen Grund.
                Text(T("capture.now")).font(.title3.weight(.semibold)).foregroundStyle(Smile.paperInk)
                    .padding(8).background(.white, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .padding(.leading, 12)
                    .accessibilityHidden(true)
            }
            .accessibilityElement(children: .contain)
    }

    /// Erstes Foto oder größte Schrift: nur das laufende Bild.
    private var camera: some View {
        Color.black
            .overlay { if typeSize.isAccessibilitySize { largePreview } else { context.preview } }
            .clipped()
            .overlay {
                if !Self.isShot { template }
            }
            // Größte Schrift: nicht höher, sonst ist das Bild so schmal beschnitten, dass der Mund nicht ganz hineinpasst.
            .frame(minHeight: 160, maxHeight: typeSize.isAccessibilitySize ? 300 : .infinity)
            .accessibilityElement(children: .contain)
    }

    /// Schablone beim ersten Foto (noch kein Vorbild): Feld fürs weiße Blatt links, Mundumriss rechts daneben.
    private var template: some View {
        GeometryReader { geo in
            let layout = MouthTemplate(geo.size)
            ZStack {
                line(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .frame(width: layout.paper.width, height: layout.paper.height)
                    .position(x: layout.paper.midX, y: layout.paper.midY)
                Text(T("capture.paper")).font(.footnote.weight(.semibold)).foregroundStyle(Smile.paperInk)
                    .padding(.horizontal, 6).padding(.vertical, 3)
                    .background(.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .position(x: layout.paper.midX, y: layout.paper.midY)
                line(MouthOutline())
                    .frame(width: layout.mouth.width, height: layout.mouth.height)
                    .position(x: layout.mouth.midX, y: layout.mouth.midY)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Im Beispielfoto der Bildschirmfotos liegt der Mund rechts neben dem Blatt (Mitte bei 0,61 der Breite, Format 1400 × 820):
    /// Es rückt nach links, bis der Mund mittig steht. Das echte Kamerabild bleibt unverändert.
    private var largePreview: some View {
        GeometryReader { geo in
            let shift = UserDefaults.standard.bool(forKey: "shotCameraPreview") ? geo.size.height * 1400 / 820 * 0.11 : 0
            context.preview
                .frame(width: geo.size.width + 2 * shift, height: geo.size.height)
                .offset(x: -2 * shift)
        }
    }

    private var controls: some View {
        VStack(spacing: 0) {
            VStack(spacing: 2) { task }
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
            shutterRow.padding(.top, 14)
            if let more = context.wantsMoreShots { closeUp(more).padding(.top, 2) }
            // Kleingedrucktes steht für sich: feine Linie, linksbündig, volle Länge.
            Rule().padding(.top, 6)
            privacy.padding(.top, 10)
        }
        .padding(.horizontal, Smile.margin)
        .padding(.top, 14)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(Smile.page)
        // Die Anleitung bleibt vollständig; Platz gibt das Kamerabild ab.
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Größte Schrift: Kamerabild und Auslöser stehen fest, alle Texte rollen vollständig in einer Fläche darunter.
    private var largeControls: some View {
        VStack(spacing: 0) {
            shutterRow.padding(.horizontal, Smile.margin).padding(.vertical, 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    task
                    privacy.dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    if let more = context.wantsMoreShots { closeUp(more) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Smile.margin)
                .padding(.bottom, 32)
            }
            .frame(minHeight: 236, maxHeight: .infinity)
            // Rollt weich aus, statt mitten in der Zeile abzubrechen.
            .mask { LinearGradient(stops: [.init(color: .black, location: 0.86), .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom) }
        }
        .background(Smile.page)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    @ViewBuilder
    private var task: some View {
        Text(T("capture.task")).font(.title3.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
        Text(context.loadFailed ? T("capture.loadFailed") : T("capture.light"))
            .font(.body).foregroundStyle(context.loadFailed ? Smile.lamp : Smile.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Neben dem Auslöser ist Platz: Bei großer Schrift wächst „3 gratis“ mit.
    private var sideWidth: CGFloat { typeSize.isAccessibilitySize ? 104 : 44 }

    private var shutterRow: some View {
        HStack {
            PhotosPicker(selection: context.libraryItem, matching: .images) {
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Smile.ink)
                    .frame(width: 44, height: 44)
                    .background(Smile.soft, in: Circle())
            }
            .frame(width: sideWidth, alignment: .leading)
            .accessibilityLabel(T("capture.library"))
            Spacer()
            Button {
                photoDay.shoot()
                context.shoot()
            } label: {
                Image(systemName: "camera")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(Smile.onAccent)
                    .frame(width: 64, height: 64)
                    .background(Smile.accent, in: Circle())
                    .padding(5)
                    .overlay { Circle().strokeBorder(Smile.accent, lineWidth: 4) }
                    .padding(4)
            }
            .buttonStyle(.plain)
            .disabled(!context.isReady)
            .opacity(context.isReady ? 1 : 0.4)
            .accessibilityLabel(T("capture.shoot"))
            Spacer()
            // Gleicht die Mediathek links aus; zeigt, wie viele Auswertungen noch frei sind.
            VStack(spacing: 0) {
                if let left = context.freeScansLeft {
                    Text("\(left)").font(.body.weight(.semibold)).monospacedDigit()
                    Text(T("capture.free")).font(.caption).foregroundStyle(Smile.mute)
                }
            }
            .frame(width: sideWidth)
            .dynamicTypeSize(...(typeSize.isAccessibilitySize ? DynamicTypeSize.accessibility2 : .xLarge))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(context.freeScansLeft.map { T("capture.free.a11y", $0) } ?? "")
            .accessibilityHidden(context.freeScansLeft == nil)
        }
    }

    private func closeUp(_ isOn: Binding<Bool>) -> some View {
        Button {
            Haptics.tick()
            isOn.wrappedValue.toggle()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: isOn.wrappedValue ? "checkmark" : "plus").accessibilityHidden(true)
                Text(T("capture.closeUp"))
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Smile.accent)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }

    /// Der ganze Satz, nie gekürzt.
    private var privacy: some View {
        Text(context.privacyText).font(.footnote).foregroundStyle(Smile.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
