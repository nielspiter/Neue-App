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
    /// Kurzfassung für die Kamera; der volle Satz steht dann hinter „Mehr“.
    var privacyShort: String?
    /// Eigene Einzelheiten der App für das Blatt hinter „Mehr“.
    var guide: ConsentGuide?
    /// Aufbau des Bildschirms.
    var style: CaptureStyle = .fullScreen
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
    @State private var showsPrivacy = false
    @State private var showsDescription = false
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

    var body: some View {
        Group {
            if case .framed(let circle) = style {
                framedScreen(circle: circle)
            } else {
                fullScreen
            }
        }
        .foregroundStyle(.white)
        .statusBarHidden()
        .onAppear {
            camera.wantsFront = startsWithFrontCamera
            camera.wantsDepth = measuresDepth
            camera.start()
        }
        .onDisappear { camera.stop() }
        .sheet(isPresented: $showsPrivacy) { privacySheet }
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

    private var fullScreen: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            cameraLayer(edges: .all)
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
            if showsLevel { LevelGuide() }
            VStack(spacing: 0) {
                topBar
                if currentReference != nil {
                    HStack {
                        Spacer()
                        Button {
                            Haptics.tick()
                            withAnimation(.easeInOut(duration: 0.2)) { showsReference.toggle() }
                        } label: {
                            Label(L(showsReference ? "capture.reference.hide" : "capture.reference.show"),
                                  systemImage: "square.on.square.dashed")
                                .font(.footnote.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Self.scrim, in: Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                Spacer()
                bottomControls
            }
            if flashScreen {
                Color.white.ignoresSafeArea().transition(.opacity)
            }
        }
    }

    /// Nur für Bildschirmfotos im Simulator (`-shotCameraPreview YES`): Beispielfoto statt Kamerabild, ohne Kamera-Abfrage.
    /// Auch mit `-qaShutter YES` (nur Debug) steht das Beispielfoto statt eines leeren Kamerabilds da.
    private var isShotPreview: Bool { UserDefaults.standard.bool(forKey: "shotCameraPreview") || QA.simulatedShutter }

    /// `edges`: Seiten, an denen das Kamerabild bis unter Uhrzeit und Bildschirmrand reicht (im Sucher keine).
    @ViewBuilder
    private func cameraLayer(edges: Edge.Set) -> some View {
        if isShotPreview {
            Color.black
                .overlay {
                    Image(uiImage: QA.shotPhoto ?? ImagePrep.placeholder(color: .darkGray))
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
                .ignoresSafeArea(edges: edges)
                .accessibilityHidden(true)
        } else {
            liveCameraLayer(edges: edges)
        }
    }

    @ViewBuilder
    private func liveCameraLayer(edges: Edge.Set) -> some View {
        switch camera.status {
        case .ready:
            CameraPreview(session: camera.session, onLayer: { camera.attach(previewLayer: $0) }, onFocus: { camera.focus(at: $0) })
                .ignoresSafeArea(edges: edges)
                .gesture(
                    MagnificationGesture()
                        .onChanged { camera.zoom(scale: $0, ended: false) }
                        .onEnded { camera.zoom(scale: $0, ended: true) }
                )
        case .denied:
            VStack(spacing: 14) {
                Image(systemName: "camera.fill").font(.system(size: 40))
                Text(L("capture.denied")).multilineTextAlignment(.center)
                Button(L("capture.openSettings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.secondary)
                .frame(maxWidth: 260)
                // Ohne Kamera bleibt ein anderer Weg erreichbar (Leitfaden A6).
                if let alternateEntry {
                    Button(alternateEntry.title) { alternateEntry.action() }
                        .buttonStyle(.primary)
                        .frame(maxWidth: 260)
                }
            }
            .padding(32)
        case .unavailable:
            VStack(spacing: 12) {
                Image(systemName: "photo.on.rectangle").font(.system(size: 40))
                Text(L("capture.unavailable")).multilineTextAlignment(.center)
                if let alternateEntry {
                    Button(alternateEntry.title) { alternateEntry.action() }
                        .buttonStyle(.primary)
                        .frame(maxWidth: 260)
                }
            }
            .padding(32)
        case .unknown:
            // Mit Wasserwaage sitzt der Lade-Kreisel tiefer, damit er die Linie in der Bildmitte nicht überdeckt.
            ProgressView().tint(.white).offset(y: showsLevel ? 110 : 0)
        }
    }

    private var frameOverlay: some View {
        GeometryReader { proxy in
            let style = theme.layout.captureFrame
            let width = min(proxy.size.width - 64, proxy.size.height * 0.5)
            let height = style == .portrait ? min(width * 4 / 3, proxy.size.height * 0.52) : width
            let frameWidth = style == .portrait ? height * 3 / 4 : width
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
            .position(x: proxy.size.width / 2, y: proxy.size.height * 0.44)
        }
        .allowsHitTesting(false)
        .opacity(camera.status == .ready ? 1 : 0)
    }

    private var topBar: some View {
        VStack(spacing: 12) {
            HStack {
                circleButton("xmark", label: L("common.close"), action: onClose)
                Spacer()
                if let freeScansLeft {
                    Text(L("capture.freeLeft", freeScansLeft))
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Self.scrim, in: Capsule())
                }
                Spacer()
                circleButton(camera.flashOn ? "bolt.fill" : "bolt.slash.fill", label: L("capture.flash")) {
                    camera.flashOn.toggle()
                }
                .opacity(camera.status == .ready && !camera.isFront ? 1 : 0)
            }
            Text(currentExtra?.title ?? title)
                .font(theme.font(.headline, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Self.scrim, in: Capsule())
            if loadFailed {
                hint(L("capture.loadFailed"))
            } else if let extra = currentExtra {
                hint(extra.hint)
            } else if !tips.isEmpty {
                hint(tips[tipIndex])
                    .id(tipIndex)
                    .transition(.opacity)
            }
            if theme.layout.privacyLine == .belowTitle, shots.isEmpty { privacyLine }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    /// Dunkle, undurchsichtige Fläche hinter weißer Schrift und Knöpfen auf dem Kamerabild. Undurchsichtig, damit der
    /// Kontrast nicht vom Foto dahinter abhängt: Weiß darauf etwa 18:1 (rechnerisch: `ReadabilityTests`). Die halb
    /// durchsichtige Fassung (60 % Schwarz) meldete der Bedienhilfen-Audit von Wiederwert weiter als zu schwach.
    /// Schrift auf dieser Fläche setzt ihre weiße Farbe jeweils selbst (`.foregroundStyle(.white)` am Text), nicht nur
    /// geerbt von außen: Der Bedienhilfen-Audit wertete nur den Text mit eigener Farbe als ausreichend (Wiederwert-Lauf
    /// 48258616740).
    static let scrim = Color(red: 0.08, green: 0.08, blue: 0.09)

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
            .font(theme.font(.caption2, weight: .medium))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Self.scrim, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 18)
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
            } else if analyzesAfterFirstShot, !extraShots.isEmpty {
                moreShotsChip
            }
            if shots.isEmpty, let descriptionPrompt {
                // Bricht um statt den Hinweis abzuschneiden (bis drei Zeilen); Zeilenschalter beendet die Eingabe wie bisher.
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
            HStack {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.title2)
                        .frame(width: 56, height: 56)
                        .background(Self.scrim, in: Circle())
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
                            .background(Self.scrim, in: Circle())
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
            if shots.isEmpty, let alternateEntry {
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
            if shots.isEmpty, !alternateEntries.isEmpty { alternateRow }
            // Datenschutz-Satz direkt an der Kamera (Messlatte A17); Platz je nach Aufbau der App.
            if theme.layout.privacyLine == .belowShutter { privacyLine }
        }
        .padding(.bottom, 14)
    }

    // MARK: Sucher im Fotoformat (`CaptureStyle.framed`)

    /// Ruhiger dunkler Grund unter dem Sucher; Weiß darauf etwa 19:1.
    static let ground = Color(red: 0.043, green: 0.059, blue: 0.098)
    /// Halb durchsichtige Fläche unter Zeichen und Hinweis im Sucher. Auch über einem weißen Foto bleibt weiße Schrift
    /// darauf gut lesbar (über 7:1, `CaptureFramedTests`).
    static let glass = Color(red: 0.067, green: 0.086, blue: 0.141).opacity(0.72)
    /// Durchmesser des Kreises im Verhältnis zur Breite des Suchers.
    static let circleShare: CGFloat = 0.906

    private func framedScreen(circle: Bool) -> some View {
        ZStack {
            Self.ground.ignoresSafeArea()
            VStack(spacing: 0) {
                finder(circle: circle)
                    // Bei großer Schrift gibt der Sucher nach, nie die Bedienung darunter.
                    .layoutPriority(-1)
                Spacer(minLength: 0).layoutPriority(-2)
                framedControls
                Spacer(minLength: 0).layoutPriority(-2)
            }
            if flashScreen {
                Color.white.ignoresSafeArea().transition(.opacity)
            }
        }
    }

    private func finder(circle: Bool) -> some View {
        ZStack {
            Color.black
            cameraLayer(edges: [])
            if showsReference, let reference = currentReference {
                Color.clear
                    .overlay { Image(uiImage: reference).resizable().scaledToFill() }
                    .clipped()
                    .opacity(0.35)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            if circle, showsCameraTools {
                CircleGuide(share: Self.circleShare)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            if showsLevel { LevelGuide() }
        }
        .overlay(alignment: .top) { framedTopBar }
        .overlay(alignment: .bottom) { finderNote.padding(12) }
        .aspectRatio(3 / 4, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .frame(maxWidth: .infinity)
    }

    /// Blitz, Kreis und Kamerawechsel nur, wenn es ein Kamerabild gibt (Bildschirmfotos: Beispielfoto).
    private var showsCameraTools: Bool { camera.status == .ready || isShotPreview }

    private var framedTopBar: some View {
        HStack(spacing: 10) {
            glassButton("xmark", label: L("common.close"), action: onClose)
            Spacer(minLength: 0)
            if let freeScansLeft {
                Text(L("capture.freeLeft", freeScansLeft))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Self.glass, in: Capsule())
                Spacer(minLength: 0)
            }
            if showsCameraTools, !camera.isFront {
                glassButton(camera.flashOn ? "bolt.fill" : "bolt.slash.fill", label: L("capture.flash")) {
                    camera.flashOn.toggle()
                }
            }
            if shots.isEmpty, hasMore { moreMenu }
        }
        .padding(14)
    }

    private func glassButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { glassSymbol(symbol) }
            .accessibilityLabel(label)
    }

    private func glassSymbol(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .background(Self.glass, in: Circle())
            .contentShape(Circle())
    }

    /// Gibt es hinter „Mehr“ etwas auszuwählen?
    private var hasMore: Bool {
        alternateEntries.count > 1 || descriptionPrompt != nil || showsCameraTools || currentReference != nil
            || (analyzesAfterFirstShot && !extraShots.isEmpty)
    }

    /// Alles, was seltener gebraucht wird: weitere Wege ohne Foto, Beschreibung, mehr Fotos, Kamera wechseln, Vorlage.
    private var moreMenu: some View {
        Menu {
            ForEach(Array(alternateEntries.enumerated().dropFirst()), id: \.offset) { _, entry in
                Button {
                    Haptics.tap()
                    entry.action()
                } label: {
                    if let symbol = entry.systemImage {
                        Label(entry.title, systemImage: symbol)
                    } else {
                        Text(entry.title)
                    }
                }
            }
            if descriptionPrompt != nil {
                Button {
                    showsDescription = true
                    descriptionFocused = true
                } label: {
                    Label(L("capture.describe"), systemImage: "text.bubble")
                }
            }
            if analyzesAfterFirstShot, !extraShots.isEmpty {
                Button {
                    wantsMoreShots.toggle()
                } label: {
                    Label(L("capture.moreShots"), systemImage: wantsMoreShots ? "checkmark" : "plus")
                }
            }
            if showsCameraTools {
                Button {
                    camera.switchCamera()
                } label: {
                    Label(L("capture.switch"), systemImage: "arrow.triangle.2.circlepath.camera")
                }
            }
            if currentReference != nil {
                Button {
                    showsReference.toggle()
                } label: {
                    Label(L(showsReference ? "capture.reference.hide" : "capture.reference.show"),
                          systemImage: "square.on.square.dashed")
                }
            }
        } label: {
            glassSymbol("ellipsis")
        }
        .accessibilityLabel(L("capture.more"))
    }

    /// Unten im Sucher: ein Hinweis, das Beschreibungsfeld oder die schon gemachten Fotos.
    @ViewBuilder
    private var finderNote: some View {
        if !shots.isEmpty {
            VStack(spacing: 10) {
                if let extra = currentExtra {
                    glassNote(extra.title + "\n" + extra.hint)
                }
                shotStrip
            }
        } else if loadFailed {
            glassNote(L("capture.loadFailed"))
        } else if let descriptionPrompt, showsDescription || !userDescription.isEmpty {
            descriptionField(descriptionPrompt)
        } else if showsCameraTools, !tips.isEmpty {
            glassNote(tips[tipIndex])
                .id(tipIndex)
                .transition(.opacity)
        }
    }

    private func glassNote(_ text: String) -> some View {
        Text(text)
            .font(theme.font(.subheadline, weight: .semibold))
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .background(Self.glass, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func descriptionField(_ prompt: String) -> some View {
        TextField("", text: $userDescription, prompt: Text(prompt).foregroundStyle(.white.opacity(0.75)), axis: .vertical)
            .lineLimit(1...3)
            .focused($descriptionFocused)
            .submitLabel(.done)
            .onChange(of: userDescription) { _, text in
                guard text.contains("\n") else { return }
                userDescription = text.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespaces)
                descriptionFocused = false
            }
            .accessibilityLabel(prompt)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Self.scrim, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var framedControls: some View {
        VStack(spacing: 14) {
            HStack(alignment: .center, spacing: 8) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    controlLabel("photo.on.rectangle", title: L("capture.photos"))
                }
                .accessibilityLabel(L("capture.library"))
                .frame(maxWidth: .infinity)
                Button(action: shoot) {
                    ZStack {
                        Circle().stroke(.white, lineWidth: 4).frame(width: 88, height: 88)
                        Circle().fill(.white).frame(width: 72, height: 72)
                            .scaleEffect(isCapturing ? 0.85 : 1)
                    }
                    .frame(width: 92, height: 92)
                    .contentShape(Circle())
                }
                .buttonStyle(.plain)
                // Im Beispielbild (nur Fotolauf) läuft keine Kamera; der Knopf steht dort weiß wie im Gebrauch.
                .disabled((camera.status != .ready && !isShotPreview) || isCapturing)
                .opacity(showsCameraTools ? 1 : 0.35)
                .accessibilityLabel(L("capture.shutter"))
                framedRightControl
                    .frame(maxWidth: .infinity)
            }
            // Anderer Weg ohne Foto (`alternateEntry`), als Zeile wie im bisherigen Aufbau.
            if shots.isEmpty, let alternateEntry {
                Button(alternateEntry.title) { alternateEntry.action() }
                    .font(theme.font(.body, weight: .semibold))
                    .frame(minHeight: 44)
            }
            framedPrivacy
        }
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 10)
        .readableWidth()
    }

    @ViewBuilder
    private var framedRightControl: some View {
        if !shots.isEmpty {
            Button {
                Haptics.tap()
                finish(shots, depth: depths.first ?? nil, date: dates.first ?? nil)
            } label: {
                controlLabel("arrow.right.circle.fill", title: L("capture.analyzeNow"))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L("capture.analyze"))
        } else if let first = alternateEntries.first {
            Button {
                Haptics.tap()
                first.action()
            } label: {
                controlLabel(first.systemImage ?? "square.and.pencil", title: first.title)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(first.title)
        } else {
            Button {
                Haptics.tick()
                camera.switchCamera()
            } label: {
                controlLabel("arrow.triangle.2.circlepath.camera", title: L("capture.turn"))
            }
            .buttonStyle(.plain)
            .opacity(showsCameraTools ? 1 : 0)
            .accessibilityLabel(L("capture.switch"))
        }
    }

    /// Zeichen mit Wort, neben dem Auslöser.
    private func controlLabel(_ symbol: String, title: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 26, weight: .regular))
                .frame(height: 32)
            Text(title)
                .font(theme.font(.subheadline))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                // Neben dem Auslöser ist die Breite fest: Das Wort wächst nur, solange es ganz bleibt.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .foregroundStyle(.white)
        .frame(minWidth: 64, minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityShowsLargeContentViewer { Label(title, systemImage: symbol) }
    }

    /// Kurzer Datenschutz-Satz; antippen öffnet den vollen Text. Ohne Kurzfassung steht der volle Satz da.
    @ViewBuilder
    private var framedPrivacy: some View {
        if let privacyShort {
            Button {
                Haptics.tick()
                showsPrivacy = true
            } label: {
                (Text(privacyShort + " ") + Text(L("capture.privacy.more")).fontWeight(.semibold).underline())
                    .font(theme.font(.footnote))
                    .foregroundStyle(Color(red: 0.79, green: 0.82, blue: 0.88))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // Größer schöbe der Satz den Sucher aus dem Bild. „Mehr“ öffnet denselben Inhalt in voller Größe.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        } else {
            privacyLine
        }
    }

    /// Blatt hinter „Mehr“: der volle Satz und die Einzelheiten der App.
    private var privacySheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(privacyLineText)
                        .font(theme.font(.body))
                        .foregroundStyle(Color.primary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let guide { ConsentDetails(sections: guide.sections) }
                }
                .padding(22)
                .readableWidth()
            }
            .screenBackground()
            .navigationTitle(L("paywall.privacy"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("common.close")) { showsPrivacy = false }
                }
            }
        }
        .foregroundStyle(Color.primary)
        .presentationDragIndicator(.visible)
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
        Button {
            Haptics.tick()
            withAnimation(.spring(response: 0.3)) { wantsMoreShots.toggle() }
        } label: {
            Label(L("capture.moreShots"), systemImage: wantsMoreShots ? "checkmark" : "plus")
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(wantsMoreShots ? theme.onAccent : .white)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background {
                    if wantsMoreShots {
                        Capsule().fill(theme.actionFill)
                    } else {
                        Capsule().fill(Self.scrim)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(wantsMoreShots ? .isSelected : [])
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
                    .foregroundStyle(theme.onAccent)
                    .padding(.horizontal, 16)
                    .frame(height: 44)
                    .background(theme.actionFill, in: Capsule())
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

/// Heller Kreis für ein rundes Motiv; außerhalb ist das Bild leicht abgedunkelt. Mitte etwas über der Bildmitte, damit
/// unten Platz für den Hinweis bleibt.
struct CircleGuide: View {
    let share: CGFloat

    static func rect(in size: CGSize, share: CGFloat) -> CGRect {
        let side: CGFloat = min(size.width, size.height) * share
        return CGRect(x: (size.width - side) / 2, y: size.height * 0.466 - side / 2, width: side, height: side)
    }

    var body: some View {
        Canvas { context, size in
            let circle = Path(ellipseIn: Self.rect(in: size, share: share))
            var outside = Path(CGRect(origin: .zero, size: size))
            outside.addPath(circle)
            context.fill(outside, with: .color(CaptureView.ground.opacity(0.34)), style: FillStyle(eoFill: true))
            context.stroke(circle, with: .color(.white), lineWidth: 3)
        }
    }
}
