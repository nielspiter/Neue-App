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
    @Binding var userDescription: String
    /// Alle Fotos sind da (das erste ist das Hauptfoto).
    let onImages: ([UIImage]) -> Void
    let onClose: () -> Void

    @State private var shots: [UIImage] = []
    /// Entfernungs-Messung je Foto, gleiche Reihenfolge wie `shots` (`nil` = keine, z. B. Foto aus der Mediathek).
    @State private var depths: [DepthReading?] = []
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
        .foregroundStyle(.white)
        .statusBarHidden()
        .onAppear {
            camera.wantsFront = startsWithFrontCamera
            camera.wantsDepth = measuresDepth
            camera.start()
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
                    add(image)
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
            .position(x: proxy.size.width / 2, y: proxy.size.height * 0.44)
            }
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { overlayArea = $0 }
        .allowsHitTesting(false)
        .opacity(camera.status == .ready || (isShotPreview && theme.layout.captureFrame == .plate) ? 1 : 0)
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
                        finish(shots, depth: depths.first ?? nil)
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
                        if index == 0 { focusSquare = nil }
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
                finish(shots, depth: depths.first ?? nil)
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
        camera.capture { image, depth in
            withAnimation(.easeOut(duration: 0.08)) { flashScreen = true }
            withAnimation(.easeIn(duration: 0.25).delay(0.08)) { flashScreen = false }
            isCapturing = false
            if let image {
                add(image, depth: depth, focus: PlateFrame.square(overlay: overlayArea, screen: screenArea, photo: image.size))
            }
        }
    }

    private func add(_ image: UIImage, depth: DepthReading? = nil, focus: CGRect? = nil) {
        if shots.isEmpty { focusSquare = theme.layout.captureFrame == .plate ? focus : nil }
        var next = shots
        next.append(image)
        let measured = depths + [depth]
        depths = measured
        if next.count >= maxShots || (analyzesAfterFirstShot && !wantsMoreShots) {
            finish(next, depth: measured.first ?? nil)
        } else {
            withAnimation(.spring) { shots = next }
        }
    }

    /// Alle Fotos sind da: erst die Messung des Hauptfotos melden, dann die Fotos.
    private func finish(_ images: [UIImage], depth: DepthReading?) {
        onDepth(measuresDepth ? depth : nil)
        onFocusSquare(focusSquare)
        onImages(images)
    }
}

/// Kreis mit sechs Kerben für einen Teller von oben; außerhalb ist das Kamerabild abgedunkelt.
struct PlateFrame: View {
    /// Mitte des Kreises, Anteil der Höhe.
    nonisolated static let centerY: CGFloat = 0.425

    nonisolated static func side(in size: CGSize) -> CGFloat { max(min(size.width - 36, size.height * 0.46), 0) }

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
