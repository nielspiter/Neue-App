import PhotosUI
import SwiftUI

/// Kamera-Bildschirm mit Hilfsrahmen, wechselnden Tipps, Mediathek, optionaler Beschreibung
/// und optionalen Zusatzfotos (z. B. Etikett, Rückseite).
struct CaptureView: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @StateObject private var camera = CameraModel()

    let title: String
    let tips: [String]
    let descriptionPrompt: String?
    let extraShots: [ExtraShot]
    let freeScansLeft: Int?
    /// Mit der Frontkamera beginnen (Selfie-Apps). Wechseln kann der Nutzer immer.
    var startsWithFrontCamera = false
    /// Frühere Fotos als durchscheinende Vorlage, eines je Aufnahme (Hauptfoto, dann Zusatzfotos).
    /// Hilft, wieder aus derselben Position zu fotografieren. Bleibt auf dem Gerät.
    var referenceImages: [UIImage] = []
    /// Nach dem ersten Foto sofort auswerten, außer der Nutzer hat vorher „Weitere Fotos" gewählt.
    var analyzesAfterFirstShot = false
    /// Wasserwaage über dem Kamerabild (Lagesensor), für Fotos aus immer gleichem Winkel.
    var showsLevel = false
    /// Sichtbarer anderer Weg ohne Kamera (z. B. „Anders eintragen"). `nil` = keine Zeile.
    var alternateEntry: AlternateEntry?
    /// Weitere Wege ohne Foto als Reihe unter dem Auslöser (leer = keine Reihe).
    var alternateEntries: [AlternateEntry] = []
    /// Entfernung zum Motiv mitmessen (nur Geräte mit Sensor). Die Messung des Hauptfotos geht an `onDepth`.
    var measuresDepth = false
    /// Eigener Datenschutz-Satz der App; `nil` = allgemeiner Satz des Kerns.
    var privacyText: String?
    /// Ruhiger Aufbau mit Umriss und Umschalter; `nil` = bisheriger Aufbau.
    var face: CaptureFace?
    var onDepth: (DepthReading?) -> Void = { _ in }
    /// Aufnahmezeit des Hauptfotos (`nil` = keine Angabe im Foto).
    var onCapturedAt: (Date?) -> Void = { _ in }
    @Binding var userDescription: String
    /// Alle Fotos sind da (das erste ist das Hauptfoto).
    let onImages: ([UIImage]) -> Void
    let onClose: () -> Void

    @State private var shots: [UIImage] = []
    /// Entfernungs-Messung je Foto, gleiche Reihenfolge wie `shots` (`nil` = keine, z. B. Foto aus der Mediathek).
    @State private var depths: [DepthReading?] = []
    /// Aufnahmezeit je Foto, gleiche Reihenfolge wie `shots` (`nil` = keine Angabe).
    @State private var dates: [Date?] = []
    @State private var pickerItem: PhotosPickerItem?
    @State private var tipIndex = 0
    @State private var flashScreen = false
    @State private var isCapturing = false
    @State private var loadFailed = false
    @State private var showsReference = true
    @State private var wantsMoreShots = false
    /// Zusatzoptionen (Textzusatz, Blitz, Vorlage, weitere Fotos) sind aufgeklappt.
    @State private var showsOptions = false
    /// Höhe der Flächen über und unter dem Sucher. Rahmen, Wasserwaage und Hinweise stehen in dem freien Bereich dazwischen.
    @State private var topInset: CGFloat = 0
    @State private var bottomInset: CGFloat = 0
    @FocusState private var descriptionFocused: Bool

    private var maxShots: Int { 1 + extraShots.count }
    /// Das nächste Zusatzfoto, wenn das Hauptfoto schon da ist.
    private var currentExtra: ExtraShot? {
        guard !shots.isEmpty, shots.count - 1 < extraShots.count else { return nil }
        return extraShots[shots.count - 1]
    }

    /// Vorlage für die Aufnahme, die als Nächstes dran ist.
    private var currentReference: UIImage? {
        shots.count < referenceImages.count ? referenceImages[shots.count] : nil
    }

    @ViewBuilder
    private var stage: some View {
        if let face {
            if face.outline == .shelf { shelfStage(face) } else { faceStage(face) }
        } else {
            classicStage
        }
    }

    private var classicStage: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            cameraLayer
            if showsReference, let reference = currentReference {
                Color.clear
                    .overlay {
                        Image(uiImage: reference)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipped()
                    .ignoresSafeArea()
                    .opacity(0.35)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            frameOverlay
                .padding(.top, topInset)
                .padding(.bottom, bottomInset)
            if showsLevel {
                LevelGuide()
                    .padding(.top, topInset)
                    .padding(.bottom, bottomInset)
            }
            VStack(spacing: 0) {
                topBar
                    .padding(.bottom, 8)
                    .frame(maxWidth: .infinity)
                    .background { Self.scrim.ignoresSafeArea(edges: .top) }
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { topInset = $0 }
                Spacer(minLength: 0)
                bottomControls
                    .padding(.top, 14)
                    .frame(maxWidth: .infinity)
                    .background { Self.scrim.ignoresSafeArea(edges: .bottom) }
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { bottomInset = $0 }
            }
            if flashScreen {
                Color.white.ignoresSafeArea().transition(.opacity)
            }
        }
    }

    var body: some View {
        stage
        .foregroundStyle(.white)
        .statusBarHidden()
        .onAppear {
            camera.wantsFront = startsWithFrontCamera
            camera.wantsDepth = measuresDepth
            camera.start()
            // Ein schon geschriebener Zusatz (z. B. nach „Neues Foto") bleibt sichtbar, statt unbemerkt mitzugehen.
            if !userDescription.isEmpty { showsOptions = true }
            // Nur für Bildschirmfotos: `-shotCameraOptions YES` zeigt die Kamera mit offenen Optionen.
            if UserDefaults.standard.bool(forKey: "shotCameraOptions") { showsOptions = true }
        }
        .onDisappear { camera.stop() }
        .task {
            guard tips.count > 1 else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_200_000_000)
                withAnimation(.easeInOut) { tipIndex = (tipIndex + 1) % tips.count }
            }
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = ImagePrep.downsampled(data: data) {
                    add(image, date: ImagePrep.captureDate(data: data))
                } else {
                    Haptics.warning()
                    withAnimation { loadFailed = true }
                    try? await Task.sleep(nanoseconds: 2_500_000_000)
                    withAnimation { loadFailed = false }
                }
                pickerItem = nil
            }
        }
    }

    /// Nur für Bildschirmfotos im Simulator (`-shotCameraPreview YES`): Beispielfoto statt Kamerabild, ohne Kamera-Abfrage.
    /// Auch mit `-qaShutter YES` (nur Debug) steht das Beispielfoto statt eines leeren Kamerabilds da.
    private var isShotPreview: Bool { UserDefaults.standard.bool(forKey: "shotCameraPreview") || QA.simulatedShutter }

    @ViewBuilder
    private var cameraLayer: some View {
        if isShotPreview {
            Color.black
                .overlay {
                    Image(uiImage: QA.shotPhoto ?? ImagePrep.placeholder(color: .darkGray))
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        } else {
            liveCameraLayer
        }
    }

    @ViewBuilder
    private var liveCameraLayer: some View {
        switch camera.status {
        case .ready:
            CameraPreview(session: camera.session, onLayer: { camera.attach(previewLayer: $0) }, onFocus: { camera.focus(at: $0) })
                .ignoresSafeArea()
                .gesture(
                    MagnificationGesture()
                        .onChanged { camera.zoom(scale: $0, ended: false) }
                        .onEnded { camera.zoom(scale: $0, ended: true) }
                )
        case .denied:
            cameraMessage {
                Image(systemName: "camera.fill").font(.system(size: 40))
                Text(L("capture.denied")).multilineTextAlignment(.center)
                // Weiß auf dunkel: Der Knopf der App nimmt deren Farbe, und eine schwarze wäre hier unsichtbar.
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Text(L("capture.openSettings"))
                        .font(theme.font(.headline, weight: .semibold))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .frame(maxWidth: 260, minHeight: 50)
                        .background(Self.control, in: RoundedRectangle(cornerRadius: 25, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // Ohne Kamera bleibt ein anderer Weg erreichbar (Leitfaden A6).
                if let alternateEntry {
                    Button(alternateEntry.title) { alternateEntry.action() }
                        .buttonStyle(.primary)
                        .frame(maxWidth: 260)
                }
            }
        case .unavailable:
            cameraMessage {
                Image(systemName: "photo.on.rectangle").font(.system(size: 40))
                Text(L("capture.unavailable")).multilineTextAlignment(.center)
                if let alternateEntry {
                    Button(alternateEntry.title) { alternateEntry.action() }
                        .buttonStyle(.primary)
                        .frame(maxWidth: 260)
                }
            }
        case .unknown:
            // Mit Wasserwaage sitzt der Lade-Kreisel tiefer, damit er die Linie in der Bildmitte nicht überdeckt.
            ProgressView().tint(.white).offset(y: showsLevel ? 110 : 0)
                .padding(.top, topInset)
                .padding(.bottom, bottomInset)
        }
    }

    /// Hinweis ohne Kamerabild (keine Erlaubnis, keine Kamera) im freien Bereich; bei großer Schrift scrollbar.
    private func cameraMessage<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let message = VStack(spacing: 14) { content() }.padding(.horizontal, 32).padding(.vertical, 16)
        return ViewThatFits(in: .vertical) {
            message
            ScrollView(.vertical) { message }
        }
        .padding(.top, topInset)
        .padding(.bottom, bottomInset)
    }

    private var frameOverlay: some View {
        GeometryReader { proxy in
            let style = theme.layout.captureFrame
            // Der Bereich reicht genau von der oberen bis zur unteren Fläche: Nichts liegt über dem Rahmen.
            let space = max(proxy.size.height - 32, 0)
            let width = max(min(proxy.size.width - 64, 560), 0)
            let height = min(style == .portrait ? width * 4 / 3 : width, space)
            let frameWidth = style == .portrait ? height * 3 / 4 : height
            Group {
                switch style {
                case .corners, .portrait:
                    CornerFrame()
                        .stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                case .rounded:
                    RoundedRectangle(cornerRadius: 36, style: .continuous)
                        .strokeBorder(.white.opacity(0.85), style: StrokeStyle(lineWidth: 3, dash: [14, 10]))
                case .none:
                    EmptyView()
                }
            }
            .frame(width: frameWidth, height: height)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .allowsHitTesting(false)
        .opacity(camera.status == .ready ? 1 : 0)
    }

    // MARK: Ruhiger Aufbau

    private func faceStage(_ face: CaptureFace) -> some View {
        VStack(spacing: 0) {
            faceTopBar
            ZStack {
                cameraLayer
                faceOutline(face)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .overlay(alignment: .bottom) { faceHint.padding(.horizontal, 16).padding(.bottom, 10) }
            .overlay { if flashScreen { Color.white.transition(.opacity) } }
            faceControls(face)
        }
        .background(Color.black.ignoresSafeArea())
    }

    private var faceTopBar: some View {
        HStack {
            faceIcon("xmark", label: L("common.close"), action: onClose)
            Text(currentExtra?.title ?? title)
                .font(theme.font(.headline, weight: .semibold))
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            faceIcon(camera.flashOn ? "bolt.fill" : "bolt.slash", label: L("capture.flash")) { camera.flashOn.toggle() }
                .opacity(camera.status == .ready || isShotPreview ? 1 : 0)
                .accessibilityHidden(camera.status != .ready)
        }
        .foregroundStyle(.white)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 16)
        .frame(minHeight: 44)
        .padding(.bottom, 4)
    }

    private func faceIcon(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .medium))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }

    private func faceOutline(_ face: CaptureFace) -> some View {
        GeometryReader { proxy in
            let size = face.outlineSize(in: proxy.size)
            let middle = CGPoint(x: proxy.size.width / 2, y: (proxy.size.height - 34) / 2)
            if face.dimsOutside {
                FaceDim(size: size, middle: middle, isRound: face.outline == .circle)
                    .fill(Color.black.opacity(0.4), style: FillStyle(eoFill: true))
            }
            ZStack {
                if face.outline == .card {
                    RoundedRectangle(cornerRadius: size.width * 0.068, style: .continuous).strokeBorder(.white, lineWidth: face.dimsOutside ? 2.5 : 2)
                } else {
                    Circle().strokeBorder(.white, lineWidth: face.dimsOutside ? 2.5 : 2)
                }
                if !face.dimsOutside {
                    Capsule().frame(width: 2, height: 11).offset(y: -(size.height / 2 + 9.5))
                    Capsule().frame(width: 2, height: 11).offset(y: size.height / 2 + 9.5)
                    Capsule().frame(width: 11, height: 2).offset(x: -(size.width / 2 + 9.5))
                    Capsule().frame(width: 11, height: 2).offset(x: size.width / 2 + 9.5)
                }
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.35), radius: 3)
            .frame(width: size.width, height: size.height)
            .position(middle)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .opacity(shots.isEmpty && (camera.status == .ready || isShotPreview) ? 1 : 0)
    }

    @ViewBuilder
    private var faceHint: some View {
        if let text = loadFailed ? L("capture.loadFailed") : currentExtra?.hint ?? tips.first,
           camera.status == .ready || isShotPreview || loadFailed {
            Text(text)
                .font(theme.font(.subheadline))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                // Fester dunkler Grund: Auf hellem Tisch wäre weiße Schrift sonst nicht zu lesen.
                .background(Self.scrim.opacity(0.72), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
    }

    private func faceControls(_ face: CaptureFace) -> some View {
        VStack(spacing: 14) {
            if !shots.isEmpty {
                shotStrip
                if let descriptionPrompt { descriptionField(descriptionPrompt) }
            }
            HStack(spacing: 0) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "photo")
                        .font(.system(size: 19))
                        .frame(width: 44, height: 44)
                        .background(Self.faceSurface, in: Circle())
                }
                .accessibilityLabel(L("capture.library"))
                .frame(maxWidth: .infinity, alignment: .trailing)
                shutter.padding(.horizontal, 48)
                Group {
                    if let freeScansLeft {
                        VStack(spacing: 0) {
                            Text(verbatim: face.freeCount?(freeScansLeft) ?? "\(freeScansLeft)").font(.system(size: 22, weight: .semibold)).monospacedDigit()
                                .lineLimit(1).minimumScaleFactor(0.6)
                            Text(face.freeWord).font(.system(size: 13)).lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .frame(minWidth: 44)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(L("capture.freeLeft", freeScansLeft))
                    } else {
                        Color.clear.frame(width: 44, height: 44)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if face.modes.count > 1, shots.isEmpty { modeSwitch(face.modes) }
            if shots.isEmpty { facePrivacy }
        }
        .foregroundStyle(.white)
        .padding(.top, 16)
        .padding(.bottom, 8)
        .animation(.easeInOut(duration: 0.2), value: shots.count)
    }

    private static let faceSurface = Color(red: 0.141, green: 0.149, blue: 0.169)

    private var shutter: some View {
        Button(action: shoot) {
            ZStack {
                Circle().strokeBorder(.white, lineWidth: 3).frame(width: 74, height: 74)
                Circle().fill(.white).frame(width: 60, height: 60).scaleEffect(isCapturing ? 0.85 : 1)
            }
        }
        .disabled(camera.status != .ready || isCapturing)
        .opacity(camera.status == .ready || isShotPreview ? 1 : 0.35)
        .accessibilityLabel(L("capture.shutter"))
    }

    private func modeSwitch(_ modes: [CaptureFace.Mode]) -> some View {
        HStack(spacing: 0) {
            ForEach(modes.indices, id: \.self) { index in
                let mode = modes[index]
                Button {
                    guard !mode.isOn else { return }
                    Haptics.tick()
                    mode.action()
                } label: {
                    Text(mode.title)
                        .font(.system(size: 15, weight: .medium))
                        .lineLimit(1)
                        .padding(.horizontal, 22)
                        .frame(minWidth: 76)
                        .frame(height: 36)
                        .foregroundStyle(mode.isOn ? Color.black : Color.white)
                        .background { if mode.isOn { Capsule().fill(.white) } }
                        .frame(height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(mode.isOn ? .isSelected : [])
                .accessibilityShowsLargeContentViewer { Text(mode.title) }
            }
        }
        .padding(.horizontal, 4)
        .background(Self.faceSurface, in: Capsule())
    }

    private var facePrivacy: some View {
        Text(privacyLineText)
            .font(theme.font(.caption2))
            .foregroundStyle(.white.opacity(0.78))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 24)
    }

    // MARK: Aufbau „Brett“

    private func shelfStage(_ face: CaptureFace) -> some View {
        VStack(spacing: 0) {
            ZStack {
                cameraLayer
                if face.showsOutline { shelfOutline(face) }
                if flashScreen { Color.white.transition(.opacity) }
            }
            .frame(maxWidth: .infinity, minHeight: 160, maxHeight: .infinity)
            .clipped()
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .top) { shelfTopBar }
            shelfControls(face)
        }
        .background(Color.black.ignoresSafeArea())
    }

    private var shelfTopBar: some View {
        HStack {
            shelfIcon("xmark", label: L("common.close"), action: onClose)
            Spacer()
            shelfIcon(camera.flashOn ? "bolt.fill" : "bolt", label: L("capture.flash")) { camera.flashOn.toggle() }
                .accessibilityAddTraits(camera.flashOn ? .isSelected : [])
                .opacity(camera.status == .ready || isShotPreview ? 1 : 0)
                .accessibilityHidden(camera.status != .ready)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private func shelfIcon(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(.black.opacity(0.55), in: Circle())
                .contentShape(Circle())
        }
        .accessibilityLabel(label)
    }

    private func shelfOutline(_ face: CaptureFace) -> some View {
        GeometryReader { proxy in
            let size = face.outlineSize(in: proxy.size)
            ZStack(alignment: .bottom) {
                ShelfTop().stroke(.white.opacity(0.75), lineWidth: 1.5)
                    .padding(.bottom, 13)
                RoundedRectangle(cornerRadius: 1.5).fill(.white.opacity(0.34))
                    .overlay(RoundedRectangle(cornerRadius: 1.5).strokeBorder(.white, lineWidth: 1.5))
                    .frame(height: 11)
            }
            .frame(width: size.width, height: size.height)
            // Auf hellem Grund bliebe eine weiße Linie sonst unsichtbar.
            .shadow(color: .black.opacity(0.45), radius: 3)
            .position(x: proxy.size.width / 2, y: proxy.size.height - 34 - size.height / 2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .opacity(shots.isEmpty && (camera.status == .ready || isShotPreview) ? 1 : 0)
    }

    private func shelfControls(_ face: CaptureFace) -> some View {
        VStack(spacing: 10) {
            VStack(spacing: 2) {
                Text(currentExtra?.title ?? title)
                    .font(theme.font(.headline, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                if let hint = loadFailed ? L("capture.loadFailed") : currentExtra?.hint {
                    Text(hint).font(theme.font(.subheadline)).foregroundStyle(.white.opacity(0.78))
                }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 20)
            if face.modes.count > 1, shots.isEmpty { modeWords(face.modes) }
            if !shots.isEmpty {
                shotStrip
                if let descriptionPrompt { descriptionField(descriptionPrompt) }
            }
            HStack(spacing: 0) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "photo")
                        .font(.system(size: 19))
                        .frame(width: 44, height: 44)
                        .background(Self.faceSurface, in: Circle())
                }
                .accessibilityLabel(L("capture.library"))
                .frame(maxWidth: .infinity)
                shutter
                Group {
                    if let freeScansLeft {
                        VStack(spacing: 0) {
                            Text(verbatim: face.freeCount?(freeScansLeft) ?? "\(freeScansLeft)")
                            Text(face.freeWord)
                        }
                        .font(theme.font(.subheadline))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(L("capture.freeLeft", freeScansLeft))
                    } else {
                        Color.clear.frame(width: 44, height: 44)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 12)
            if shots.isEmpty { facePrivacy }
        }
        .foregroundStyle(.white)
        .padding(.top, 18)
        .padding(.bottom, 8)
        .animation(.easeInOut(duration: 0.2), value: shots.count)
    }

    /// Umschalter als Wörter nebeneinander, das gewählte weiß und halbfett.
    private func modeWords(_ modes: [CaptureFace.Mode]) -> some View {
        HStack(spacing: 0) {
            ForEach(modes.indices, id: \.self) { index in
                let mode = modes[index]
                Button {
                    guard !mode.isOn else { return }
                    Haptics.tick()
                    mode.action()
                } label: {
                    Text(mode.title)
                        .font(theme.font(.subheadline, weight: mode.isOn ? .semibold : .regular))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(.white.opacity(mode.isOn ? 1 : 0.7))
                        .padding(.horizontal, 15)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(mode.isOn ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 8)
    }

    /// Obere Fläche: Schließen, Titel, ein Knopf für Zusatzoptionen, darunter ein kurzer Hinweis.
    private var topBar: some View {
        VStack(spacing: 4) {
            HStack(spacing: 8) {
                circleButton("xmark", label: L("common.close"), action: onClose)
                if dynamicTypeSize.isAccessibilitySize {
                    Spacer()
                } else {
                    heading.frame(maxWidth: .infinity)
                }
                optionsButton
            }
            if dynamicTypeSize.isAccessibilitySize {
                // Sehr große Schrift: Titel und Hinweis in voller Breite, notfalls scrollbar, damit der Sucher frei bleibt.
                ViewThatFits(in: .vertical) {
                    headingAndTip
                    ScrollView(.vertical) { headingAndTip }
                }
                .frame(maxHeight: 140)
            } else {
                tipLine
            }
            if theme.layout.privacyLine == .belowTitle, shots.isEmpty { privacyLine }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var headingAndTip: some View {
        VStack(spacing: 4) {
            heading
            tipLine
        }
        .frame(maxWidth: .infinity)
    }

    private var heading: some View {
        VStack(spacing: 2) {
            Text(currentExtra?.title ?? title)
                .font(theme.font(.headline, weight: .semibold))
                .foregroundStyle(.white)
            if let freeScansLeft {
                Text(L("capture.freeLeft", freeScansLeft))
                    .font(theme.font(.footnote))
                    .foregroundStyle(Self.quietText)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var tipLine: some View {
        if loadFailed {
            hint(L("capture.loadFailed"))
        } else if let extra = currentExtra {
            hint(extra.hint)
        } else if !tips.isEmpty {
            // Platz für den längsten Tipp freihalten: Der Sucher springt nicht, wenn der Tipp wechselt.
            ZStack {
                ForEach(tips.indices, id: \.self) { index in
                    hint(tips[index]).hidden()
                }
                hint(tips[tipIndex])
                    .id(tipIndex)
                    // Erst geht der alte Tipp, dann kommt der neue: Nie stehen zwei Sätze übereinander.
                    .transition(.asymmetric(insertion: .opacity.animation(.easeIn(duration: 0.25).delay(0.25)),
                                            removal: .opacity.animation(.easeOut(duration: 0.2))))
            }
        }
    }

    // MARK: Zusatzoptionen

    private var canFlash: Bool { camera.status == .ready && !camera.isFront }
    private var canAddDescription: Bool { shots.isEmpty && descriptionPrompt != nil }
    private var canChooseMoreShots: Bool { shots.isEmpty && analyzesAfterFirstShot && !extraShots.isEmpty }
    /// Mehr als nur der Blitz: Dann stehen alle Optionen hinter einem Knopf.
    private var hasOptions: Bool { canAddDescription || canChooseMoreShots || currentReference != nil }
    /// Eine Option ist eingeschaltet oder ausgefüllt; der Knopf zeigt das auch zugeklappt mit einem Punkt.
    private var hasActiveOption: Bool {
        (canFlash && camera.flashOn) || (canChooseMoreShots && wantsMoreShots) || (canAddDescription && !userDescription.isEmpty)
    }

    @ViewBuilder
    private var optionsButton: some View {
        if hasOptions {
            circleButton("slider.horizontal.3", label: L("capture.options")) {
                Haptics.tick()
                descriptionFocused = false
                withAnimation(.easeInOut(duration: 0.2)) { showsOptions.toggle() }
            }
            .overlay(alignment: .topTrailing) {
                if hasActiveOption {
                    Circle().fill(.white).frame(width: 8, height: 8).padding(4).allowsHitTesting(false)
                }
            }
            .accessibilityAddTraits(showsOptions ? .isSelected : [])
        } else if canFlash {
            circleButton(camera.flashOn ? "bolt.fill" : "bolt.slash.fill", label: L("capture.flash")) {
                camera.flashOn.toggle()
            }
            .accessibilityAddTraits(camera.flashOn ? .isSelected : [])
        } else {
            // Platzhalter, damit der Titel in der Mitte bleibt.
            Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
        }
    }

    /// Aufgeklappte Optionen über dem Auslöser: Textzusatz, darunter Blitz, Vorlage und weitere Fotos.
    private var optionsPanel: some View {
        VStack(spacing: 10) {
            if shots.isEmpty, let descriptionPrompt { descriptionInput(descriptionPrompt) }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { optionChips }
                VStack(spacing: 8) { optionChips }
            }
        }
        .padding(.horizontal, 24)
        .transition(.opacity)
    }

    @ViewBuilder
    private var optionChips: some View {
        if canFlash {
            optionChip(L("capture.flash"), symbol: camera.flashOn ? "bolt.fill" : "bolt.slash.fill", isOn: camera.flashOn) {
                camera.flashOn.toggle()
            }
        }
        if currentReference != nil {
            optionChip(L(showsReference ? "capture.reference.hide" : "capture.reference.show"),
                       symbol: "square.on.square.dashed", isOn: false) {
                withAnimation(.easeInOut(duration: 0.2)) { showsReference.toggle() }
            }
        }
        if canChooseMoreShots { moreShotsChip }
    }

    private func optionChip(_ title: String, symbol: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            Label(title, systemImage: symbol)
                .font(theme.font(.subheadline, weight: .medium))
                .foregroundStyle(isOn ? theme.onAccent : .white)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background {
                    if isOn {
                        Capsule().fill(theme.actionFill)
                    } else {
                        Capsule().fill(Self.control)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func descriptionInput(_ prompt: String) -> some View {
        // Bricht um statt den Hinweis abzuschneiden (bis drei Zeilen); Zeilenschalter beendet die Eingabe wie bisher.
        TextField("", text: $userDescription, prompt: Text(prompt).foregroundStyle(Self.quietText), axis: .vertical)
            .lineLimit(1...3)
            .focused($descriptionFocused)
            .submitLabel(.done)
            .onChange(of: userDescription) { _, text in
                guard text.contains("\n") else { return }
                userDescription = text.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespaces)
                descriptionFocused = false
            }
            .accessibilityLabel(prompt)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Self.control, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    /// Dunkle, undurchsichtige Fläche hinter weißer Schrift und Knöpfen auf dem Kamerabild. Undurchsichtig, damit der
    /// Kontrast nicht vom Foto dahinter abhängt: Weiß darauf etwa 18:1 (rechnerisch: `ReadabilityTests`). Die halb
    /// durchsichtige Fassung (60 % Schwarz) meldete der Bedienhilfen-Audit von Wiederwert weiter als zu schwach.
    /// Schrift auf dieser Fläche setzt ihre weiße Farbe jeweils selbst (`.foregroundStyle(.white)` am Text), nicht nur
    /// geerbt von außen: Der Bedienhilfen-Audit wertete nur den Text mit eigener Farbe als ausreichend (Wiederwert-Lauf
    /// 48258616740).
    static let scrim = Color(red: 0.08, green: 0.08, blue: 0.09)
    /// Etwas hellere Fläche für Knöpfe und Textfeld auf `scrim`.
    static let control = Color(red: 0.18, green: 0.18, blue: 0.20)
    /// Ruhiger Nebentext auf `scrim` und `control` (deckend, auf beiden über 7:1).
    static let quietText = Color(red: 0.80, green: 0.80, blue: 0.82)

    /// Wie viel Höhe der Datenschutz-Satz bekommt. Normale Schrift: so viel er braucht (wie bisher). Ab den
    /// Bedienungshilfe-Größen höchstens `maxHeight`; passt der Satz nicht hinein, wird er in dieser Fläche gescrollt.
    /// So bleibt der ganze Satz erhalten (nichts gekürzt, VoiceOver liest ihn vollständig) und der Auslöser sichtbar.
    enum PrivacyLineLayout: Equatable {
        case natural
        case bounded(maxHeight: CGFloat)
    }

    static func privacyLineLayout(for size: DynamicTypeSize) -> PrivacyLineLayout {
        size.isAccessibilitySize ? .bounded(maxHeight: 96) : .natural
    }

    /// Der Text des Satzes: eigener Satz der App oder der allgemeine des Kerns, unverändert.
    var privacyLineText: String { privacyText ?? L("capture.private") }

    @ViewBuilder
    private var privacyLine: some View {
        switch Self.privacyLineLayout(for: dynamicTypeSize) {
        case .natural:
            privacyLabel
        case .bounded(let maxHeight):
            // Erst ohne Scrollen versuchen; nur wenn der Satz höher als die Fläche ist, scrollbar.
            ViewThatFits(in: .vertical) {
                privacyLabel
                ScrollView(.vertical) {
                    privacyLabel.padding(.vertical, 4)
                }
                .scrollIndicators(.visible)
                .accessibilityElement(children: .combine)
            }
            .frame(maxHeight: maxHeight)
        }
    }

    private var privacyLabel: some View {
        Label(privacyLineText, systemImage: "lock.fill")
            .font(theme.font(.caption2))
            .foregroundStyle(Self.quietText)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Self.scrim, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 18)
            // Ganz im Bild statt mitten in der letzten Zeile abgeschnitten.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func hint(_ text: String) -> some View {
        Text(text)
            .font(theme.font(.subheadline))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Self.scrim, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var bottomControls: some View {
        VStack(spacing: 16) {
            if !shots.isEmpty {
                shotStrip
            }
            if showsOptions, hasOptions { optionsPanel }
            HStack {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.title2)
                        .frame(width: 56, height: 56)
                        .background(Self.control, in: Circle())
                }
                .accessibilityLabel(L("capture.library"))
                Spacer()
                Button(action: shoot) {
                    ZStack {
                        Circle().stroke(.white, lineWidth: 5).frame(width: 82, height: 82)
                        Circle().fill(.white).frame(width: 66, height: 66)
                            .scaleEffect(isCapturing ? 0.85 : 1)
                    }
                }
                .disabled(camera.status != .ready || isCapturing)
                .opacity(camera.status == .ready || isShotPreview ? 1 : 0.35)
                .accessibilityLabel(L("capture.shutter"))
                Spacer()
                if shots.isEmpty {
                    Button {
                        Haptics.tick()
                        camera.switchCamera()
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath.camera")
                            .font(.title2)
                            .frame(width: 56, height: 56)
                            .background(Self.control, in: Circle())
                    }
                    .opacity(camera.status == .ready ? 1 : 0)
                    .accessibilityLabel(L("capture.switch"))
                } else {
                    Button {
                        Haptics.tap()
                        finish(shots, depth: depths.first ?? nil, date: dates.first ?? nil)
                    } label: {
                        Image(systemName: "arrow.right")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(theme.onAccent)
                            .frame(width: 56, height: 56)
                            .background(theme.actionFill, in: Circle())
                    }
                    .accessibilityLabel(L("capture.analyze"))
                }
            }
            .padding(.horizontal, 32)
            // Anderer Weg ohne Foto, als gut sichtbare Zeile unter dem Auslöser.
            if shots.isEmpty, !descriptionFocused, let alternateEntry {
                Button {
                    alternateEntry.action()
                } label: {
                    Text(alternateEntry.title)
                        .font(.body.weight(.semibold))
                        .padding(.horizontal, 18)
                        .frame(minHeight: 44)
                        .background(Self.scrim, in: Capsule())
                }
            }
            // Weitere Wege ohne Foto als Reihe (z. B. Strichcode, Suchen, Gemerkte), ein Tipp bis zum Ziel.
            if shots.isEmpty, !descriptionFocused, !alternateEntries.isEmpty { alternateRow }
            // Datenschutz-Satz direkt an der Kamera (Messlatte A17); Platz je nach Aufbau der App.
            if theme.layout.privacyLine == .belowShutter { privacyLine }
        }
        .padding(.bottom, 14)
    }

    /// Reihe der Ausweich-Wege: nebeneinander, wenn alle in eine Zeile passen, sonst untereinander in voller Breite
    /// (große Schrift). Jeder Knopf mindestens 44 Punkt hoch; VoiceOver liest den Titel.
    private var alternateRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                ForEach(alternateEntries.indices, id: \.self) { index in
                    alternateButton(alternateEntries[index], inLine: true)
                }
            }
            VStack(spacing: 8) {
                ForEach(alternateEntries.indices, id: \.self) { index in
                    alternateButton(alternateEntries[index], inLine: false)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func alternateButton(_ entry: AlternateEntry, inLine: Bool) -> some View {
        Button {
            Haptics.tap()
            entry.action()
        } label: {
            Group {
                if let symbol = entry.systemImage {
                    Label(entry.title, systemImage: symbol)
                } else {
                    Text(entry.title)
                }
            }
            .font(theme.font(.subheadline, weight: .semibold))
            .lineLimit(inLine ? 1 : nil)
            .fixedSize(horizontal: inLine, vertical: !inLine)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, inLine ? 0 : 8)
            .frame(maxWidth: inLine ? nil : .infinity, minHeight: 44)
            .foregroundStyle(.white)
            .background(Self.scrim, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(entry.title)
    }

    /// Freiwillig mehr Fotos, wenn sonst gleich nach dem ersten ausgewertet wird.
    private var moreShotsChip: some View {
        optionChip(L("capture.moreShots"), symbol: wantsMoreShots ? "checkmark" : "plus", isOn: wantsMoreShots) {
            withAnimation(.spring(response: 0.3)) { wantsMoreShots.toggle() }
        }
    }

    /// Bricht um statt den Hinweis abzuschneiden (bis drei Zeilen); Zeilenschalter beendet die Eingabe.
    private func descriptionField(_ descriptionPrompt: String) -> some View {
        TextField("", text: $userDescription, prompt: Text(descriptionPrompt).foregroundStyle(.white.opacity(0.6)), axis: .vertical)
            .lineLimit(1...3)
            .focused($descriptionFocused)
            .submitLabel(.done)
            .onChange(of: userDescription) { _, text in
                guard text.contains("\n") else { return }
                userDescription = text.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespaces)
                descriptionFocused = false
            }
            .accessibilityLabel(descriptionPrompt)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Self.scrim, in: Capsule())
            .padding(.horizontal, 24)
    }

    /// Schon aufgenommene Fotos, antippen entfernt eines wieder.
    private var shotStrip: some View {
        HStack(spacing: 10) {
            ForEach(Array(shots.enumerated()), id: \.offset) { index, image in
                Button {
                    Haptics.tick()
                    withAnimation(.spring) {
                        _ = shots.remove(at: index)
                        if depths.indices.contains(index) { depths.remove(at: index) }
                        if dates.indices.contains(index) { dates.remove(at: index) }
                    }
                } label: {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 52, height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(alignment: .topTrailing) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.footnote)
                                .foregroundStyle(.white, .black.opacity(0.6))
                                .offset(x: 5, y: -5)
                        }
                }
                .accessibilityLabel(L("capture.removeShot", index + 1))
            }
            Button {
                Haptics.tap()
                finish(shots, depth: depths.first ?? nil, date: dates.first ?? nil)
            } label: {
                Text(L("capture.analyzeNow"))
                    .font(theme.font(.subheadline, weight: .semibold))
                    // Im ruhigen Aufbau Weiß auf Schwarz: Der Akzent mancher Apps ist selbst fast schwarz.
                    .foregroundStyle(face == nil ? theme.onAccent : .black)
                    .padding(.horizontal, 16)
                    .frame(height: 44)
                    .background(face == nil ? theme.actionFill : AnyShapeStyle(Color.white), in: Capsule())
            }
            .padding(.leading, 4)
        }
        .padding(8)
        .background(Self.scrim, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func circleButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.bold))
                .frame(width: 44, height: 44)
                .background(Self.scrim, in: Circle())
        }
        .accessibilityLabel(label)
    }

    private func shoot() {
        descriptionFocused = false
        Haptics.tap()
        withAnimation(.spring(response: 0.2)) { isCapturing = true }
        let date = CoreClock.now
        camera.capture { image, depth in
            withAnimation(.easeOut(duration: 0.08)) { flashScreen = true }
            withAnimation(.easeIn(duration: 0.25).delay(0.08)) { flashScreen = false }
            isCapturing = false
            if let image { add(image, depth: depth, date: date) }
        }
    }

    private func add(_ image: UIImage, depth: DepthReading? = nil, date: Date?) {
        var next = shots
        next.append(image)
        let measured = depths + [depth]
        depths = measured
        let taken = dates + [date]
        dates = taken
        if next.count >= maxShots || (analyzesAfterFirstShot && !wantsMoreShots) {
            finish(next, depth: measured.first ?? nil, date: taken.first ?? nil)
        } else {
            withAnimation(.spring) { shots = next }
        }
    }

    /// Alle Fotos sind da: erst Messung und Aufnahmezeit des Hauptfotos melden, dann die Fotos.
    private func finish(_ images: [UIImage], depth: DepthReading?, date: Date?) {
        onDepth(measuresDepth ? depth : nil)
        onCapturedAt(date)
        onImages(images)
    }
}

/// Vier Ecken als Ziel-Rahmen.
struct CornerFrame: Shape {
    func path(in rect: CGRect) -> Path {
        let length = min(rect.width, rect.height) * 0.16
        var path = Path()
        let corners: [(CGPoint, CGFloat, CGFloat)] = [
            (CGPoint(x: rect.minX, y: rect.minY), 1, 1),
            (CGPoint(x: rect.maxX, y: rect.minY), -1, 1),
            (CGPoint(x: rect.minX, y: rect.maxY), 1, -1),
            (CGPoint(x: rect.maxX, y: rect.maxY), -1, -1)
        ]
        for (point, dx, dy) in corners {
            path.move(to: CGPoint(x: point.x, y: point.y + dy * length))
            path.addLine(to: point)
            path.addLine(to: CGPoint(x: point.x + dx * length, y: point.y))
        }
        return path
    }
}

/// Die Bildfläche ohne den Umriss (gerade/ungerade gefüllt), zum Abdunkeln der Umgebung.
private struct FaceDim: Shape {
    let size: CGSize
    let middle: CGPoint
    let isRound: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        let hole = CGRect(x: middle.x - size.width / 2, y: middle.y - size.height / 2, width: size.width, height: size.height)
        if isRound {
            path.addEllipse(in: hole)
        } else {
            let radius = size.width * 0.068
            path.addRoundedRect(in: hole, cornerSize: CGSize(width: radius, height: radius), style: .continuous)
        }
        return path
    }
}

/// Obere Fläche des Bretts als Linie; die hintere Kante ist in der Mitte offen, dort steht das Stück.
private struct ShelfTop: Shape {
    func path(in rect: CGRect) -> Path {
        let inset = rect.height * 0.7, side = (rect.width - 2 * inset) * 0.23
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + inset + side, y: rect.minY))
        path.move(to: CGPoint(x: rect.maxX - inset - side, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}
