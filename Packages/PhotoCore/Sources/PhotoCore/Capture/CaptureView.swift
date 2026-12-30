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
    var onDepth: (DepthReading?) -> Void = { _ in }
    /// Ausschnitt um den Kreis im Hauptfoto (nur Rahmen `.plate`, nur Fotos aus der Kamera).
    var onFocusSquare: (CGRect?) -> Void = { _ in }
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
    /// Fläche des Kamerabilds und des Rahmens auf dem Bildschirm, für den Ausschnitt um den Kreis.
    @State private var screenArea = CGRect.zero
    @State private var overlayArea = CGRect.zero
    @State private var focusSquare: CGRect?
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

    var body: some View {
        ZStack {
            Color.black
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { screenArea = $0 }
                .ignoresSafeArea()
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
        if isShotPreview, theme.layout.captureFrame == .plate {
            // Das Beispielfoto liegt mit seiner Mitte genau im Kreis.
            GeometryReader { proxy in
                Image(uiImage: QA.shotPhoto ?? ImagePrep.placeholder(color: .darkGray))
                    .resizable()
                    .scaledToFit()
                    .frame(width: proxy.size.width)
                    .position(x: proxy.size.width / 2, y: proxy.size.height * PlateFrame.centerY)
            }
            // Derselbe freie Bereich wie beim Rahmen.
            .padding(.top, topInset)
            .padding(.bottom, bottomInset)
            .accessibilityHidden(true)
        } else if isShotPreview {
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
            if style == .plate {
                PlateFrame()
                    .frame(width: PlateFrame.side(in: proxy.size), height: PlateFrame.side(in: proxy.size))
                    .position(x: proxy.size.width / 2, y: proxy.size.height * PlateFrame.centerY)
            } else {
                Group {
                    switch style {
                    case .corners, .portrait:
                        CornerFrame()
                            .stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    case .rounded:
                        RoundedRectangle(cornerRadius: 36, style: .continuous)
                            .strokeBorder(.white.opacity(0.85), style: StrokeStyle(lineWidth: 3, dash: [14, 10]))
                    case .plate, .none:
                        EmptyView()
                    }
                }
                .frame(width: frameWidth, height: height)
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { overlayArea = $0 }
        .allowsHitTesting(false)
        .opacity(camera.status == .ready || (isShotPreview && theme.layout.captureFrame == .plate) ? 1 : 0)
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

    /// Schon aufgenommene Fotos, antippen entfernt eines wieder.
    private var shotStrip: some View {
        HStack(spacing: 10) {
            ForEach(Array(shots.enumerated()), id: \.offset) { index, image in
                Button {
                    Haptics.tick()
                    withAnimation(.spring) {
                        _ = shots.remove(at: index)
                        if depths.indices.contains(index) { depths.remove(at: index) }
                        if index == 0 { focusSquare = nil }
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
            if let image {
                add(image, depth: depth, date: date, focus: PlateFrame.square(overlay: overlayArea, screen: screenArea, photo: image.size))
            }
        }
    }

    private func add(_ image: UIImage, depth: DepthReading? = nil, date: Date?, focus: CGRect? = nil) {
        if shots.isEmpty { focusSquare = theme.layout.captureFrame == .plate ? focus : nil }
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
        onFocusSquare(focusSquare)
        onCapturedAt(date)
        onImages(images)
    }
}

/// Kreis mit sechs Kerben für einen Teller von oben; außerhalb ist das Kamerabild abgedunkelt.
struct PlateFrame: View {
    /// Mitte des Kreises, Anteil der Höhe des freien Bereichs zwischen den Flächen der Kamera.
    nonisolated static let centerY: CGFloat = 0.5

    /// Seite des Kreises im freien Bereich; die Ränder halten ihn von den Flächen darüber und darunter fern.
    nonisolated static func side(in size: CGSize) -> CGFloat { max(min(size.width - 36, size.height - 24), 0) }

    /// Quadrat um den Kreis im Foto (Anteile 0 bis 1). Das Kamerabild füllt den Bildschirm, überstehende Ränder sind unsichtbar.
    nonisolated static func square(overlay: CGRect, screen: CGRect, photo: CGSize) -> CGRect? {
        guard photo.width > 0, photo.height > 0, screen.width > 0, screen.height > 0 else { return nil }
        let side = Self.side(in: overlay.size)
        guard side > 0 else { return nil }
        let scale = max(screen.width / photo.width, screen.height / photo.height)
        let shown = CGSize(width: photo.width * scale, height: photo.height * scale)
        let x = overlay.midX - side / 2 - (screen.midX - shown.width / 2)
        let y = overlay.minY + overlay.height * centerY - side / 2 - (screen.midY - shown.height / 2)
        let square = CGRect(x: x / shown.width, y: y / shown.height, width: side / shown.width, height: side / shown.height)
            .intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        return square.isNull || square.isEmpty ? nil : square
    }

    var body: some View {
        ZStack {
            Outside().fill(.black.opacity(0.45), style: FillStyle(eoFill: true))
            Circle().stroke(.white, lineWidth: 3)
            Notches().stroke(.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
        }
        .accessibilityHidden(true)
    }

    private struct Outside: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.addRect(rect.insetBy(dx: -2000, dy: -2000))
            path.addEllipse(in: rect)
            return path
        }
    }

    private struct Notches: Shape {
        func path(in rect: CGRect) -> Path {
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(rect.width, rect.height) / 2
            var path = Path()
            for step in 0..<6 {
                let angle = (CGFloat(step) + 0.5) * .pi / 3
                let direction = CGPoint(x: sin(angle), y: -cos(angle))
                path.move(to: CGPoint(x: center.x + direction.x * radius, y: center.y + direction.y * radius))
                path.addLine(to: CGPoint(x: center.x + direction.x * (radius - 18), y: center.y + direction.y * (radius - 18)))
            }
            return path
        }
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
