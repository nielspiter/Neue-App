import PhotosUI
import SwiftUI
import PhotoCore

/// Frage nach der Kleidung gleich nach der Aufnahme: Stoff macht den Körper breiter, verglichen wird nur Gleiches.
struct ClothesQuestion {
    /// Leer = keine Frage (erstes Foto oder keine Linie).
    let options: [OutfitOption]
    let answer: String?
    /// `nil` = andere Kleidung.
    let onAnswer: (OutfitOption?) -> Void

    var isOpen: Bool { !options.isEmpty && answer == nil }
}

/// Aufnahme eines Check-ins: die letzte Körperlinie hell im Kamerabild, Selbstauslöser, vorn, Seite, Rücken.
/// Danach entscheidet der Nutzer: auswerten lassen oder ohne KI speichern.
struct CheckInCamera: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(CoreServices.self) private var core

    @Binding var images: [UIImage]
    @Binding var shot: FrontShot
    /// Körperlinie des Startbilds, als Schablone über dem Kamerabild. Nur für das Foto von vorn.
    let startOutline: BodyOutline?
    /// Prüfung des ersten Fotos; `nil`, solange sie läuft.
    let check: ShotCheck?
    let clothes: ClothesQuestion
    /// Das Aufnahmedatum liegt vor dem 18. Geburtstag: Dieses Foto nimmt die App nicht an.
    let isMinorPhoto: Bool
    /// Schwangerschaft, nach der Geburt, niedriges Gewicht: Foto speichern ja, Auswertung nein.
    let careText: String?
    let isSaving: Bool
    let onAnalyze: () -> Void
    let onSaveOnly: () -> Void
    let onClose: () -> Void

    @StateObject private var camera = CameraController()
    @StateObject private var tilt = TiltMeter()
    @AppStorage(SelfTimer.key) private var timerSeconds = SelfTimer.long.rawValue
    @AppStorage("formwerk.ghost") private var showsGhost = true
    @State private var isShooting = false
    @State private var countdown: Int?
    @State private var countdownTask: Task<Void, Never>?
    @State private var picked: PhotosPickerItem?
    @State private var loadFailed = false

    private var timer: SelfTimer { SelfTimer(rawValue: timerSeconds) ?? .long }
    /// Nach dem ersten Foto steht die Übersicht; „Seite“ und „Rücken“ öffnen die Kamera noch einmal.
    private var showsReview: Bool { !images.isEmpty && !isShooting }
    private var template: BodyOutline? {
        guard images.isEmpty else { return nil }
        return ScreenshotSupport.showsCamera ? ScreenshotSupport.livePhotoLine?.onPhoto : startOutline
    }
    /// Nur beim Foto von vorn: Daran wird gemessen.
    private var guide: TiltGuide? {
        guard images.isEmpty, isLive else { return nil }
        if ScreenshotSupport.showsCamera { return .good }
        return tilt.reading.map { TiltGuide.make(pitch: $0.pitch(isFront: camera.isFront), roll: $0.roll, target: startOutline?.capture?.pitch) }
    }
    private var canSave: Bool { !isSaving && shot.taken != nil && !isMinorPhoto }
    private var isLive: Bool { camera.status == .ready || ScreenshotSupport.showsCamera }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if showsReview {
                review
            } else {
                capture
            }
        }
        .background(Ink.ground.ignoresSafeArea())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            if images.isEmpty { startCamera() }
        }
        .onDisappear {
            countdownTask?.cancel()
            camera.stop()
            tilt.stop()
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onChange(of: picked) { _, item in
            guard let item else { return }
            picked = nil
            Task { await load(item) }
        }
        // Anruf, App-Wechsel, Sperre: kein Foto auslösen, wenn niemand mehr davorsteht.
        .onChange(of: scenePhase) { _, phase in
            guard phase != .active, countdown != nil else { return }
            countdownTask?.cancel()
            countdown = nil
        }
        .alert(T("import.failed"), isPresented: $loadFailed) { Button(T("common.ok")) {} }
    }

    private func startCamera() {
        guard !ScreenshotSupport.showsCamera else { return }
        camera.start()
        tilt.start()
    }

    private var topBar: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(headline)
                .font(.title.weight(.semibold))
                .tracking(-0.4)
                .foregroundStyle(Ink.text)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Spacer(minLength: 0)
            CloseButton(action: close)
        }
        .padding(.horizontal, FormLayout.margin)
        .padding(.top, 9)
        .padding(.bottom, 16)
    }

    private var headline: String {
        if showsReview { return T("camera.review") }
        switch images.count {
        case 0: return template != nil && showsGhost ? T("camera.title.line") : T("camera.title.first")
        case 1: return T("camera.title.side")
        default: return T("camera.title.back")
        }
    }

    private func close() {
        if isShooting, !images.isEmpty {
            countdownTask?.cancel()
            countdown = nil
            isShooting = false
        } else {
            onClose()
        }
    }

    private func title(_ index: Int) -> String {
        switch index {
        case 0: return T("photo.front")
        case 1: return T("photo.side")
        default: return T("photo.back")
        }
    }

    private func hint(_ index: Int) -> String {
        switch index {
        case 0: return T("camera.hint.front") + " " + T("camera.hint.clothes")
        case 1: return T("camera.hint.side")
        default: return T("camera.hint.back")
        }
    }

    // MARK: Aufnahme

    private var capture: some View {
        VStack(spacing: 12) {
            finder
            Text(hint(images.count))
                .font(.subheadline)
                .foregroundStyle(Ink.sub)
                .multilineTextAlignment(.center)
                .lineLimit(5)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, FormLayout.margin)
            if ScreenshotSupport.showsCamera { ExampleNote(hasNumbers: false).padding(.horizontal, FormLayout.margin) }
            Picker(T("camera.timer"), selection: $timerSeconds) {
                ForEach(SelfTimer.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 48)
            .disabled(countdown != nil)
            controls
        }
        .padding(.bottom, 8)
    }

    /// Bildausschnitt genau im Format des Fotos (3:4), damit die letzte Linie passend darüber liegt.
    private var finder: some View {
        Color.black
            .aspectRatio(3 / 4, contentMode: .fit)
            .overlay { live }
            .overlay {
                if showsGhost, let template, isLive {
                    ZStack {
                        // Außen abgedunkelt: Man sieht aus drei Metern, wo man stehen soll.
                        PhotoLine(outline: template, aspect: CGFloat(template.aspect), isOutside: true)
                            .fill(.black.opacity(countdown == nil ? 0.52 : 0.2), style: FillStyle(eoFill: true))
                        PhotoLine(outline: template, aspect: CGFloat(template.aspect))
                            .stroke(.white, style: StrokeStyle(lineWidth: 3, lineJoin: .round))
                    }
                    .scaleEffect(x: camera.isFront ? -1 : 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
            }
            .overlay {
                if let countdown {
                    Text("\(countdown)")
                        .font(.system(size: 150, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 12)
                        .contentTransition(.numericText())
                }
            }
            .overlay(alignment: .bottom) {
                if let guide {
                    HStack(spacing: 6) {
                        Image(systemName: symbol(guide)).accessibilityHidden(true)
                        Text(guide.text).lineLimit(2).multilineTextAlignment(.leading)
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .padding(8)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .accessibilityElement(children: .combine)
                }
            }
            .overlay(alignment: .topTrailing) {
                if template != nil, isLive, countdown == nil {
                    Button { showsGhost.toggle() } label: {
                        Text(showsGhost ? T("camera.ghost.hide") : T("camera.ghost.show"))
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 36)
                            .background(.black.opacity(0.6), in: Capsule())
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(8)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(.horizontal, 16)
    }

    private func symbol(_ guide: TiltGuide) -> String {
        switch guide {
        case .up: return "arrow.up"
        case .down: return "arrow.down"
        case .level: return "rotate.right"
        case .good: return "checkmark"
        }
    }

    @ViewBuilder
    private var live: some View {
        if ScreenshotSupport.showsCamera {
            Image(uiImage: ScreenshotSupport.livePicture).resizable().scaledToFill()
        } else {
            switch camera.status {
            case .ready:
                LivePreview(session: camera.session)
            case .starting:
                ProgressView().tint(.white)
            case .denied:
                notice(T("camera.denied"), action: T("camera.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            case .unavailable:
                notice(T("camera.unavailable"), action: nil) {}
            }
        }
    }

    private func notice(_ text: String, action: String?, perform: @escaping () -> Void) -> some View {
        VStack(spacing: 16) {
            Text(text).font(.body).foregroundStyle(.white).multilineTextAlignment(.center)
            if let action {
                Button(action, action: perform).font(.body.weight(.semibold)).foregroundStyle(.white).underline().frame(minHeight: 44)
            }
        }
        .padding(24)
    }

    private var controls: some View {
        HStack(spacing: 0) {
            PhotosPicker(selection: $picked, matching: .images) { control("rectangle.stack", T("camera.library.short")) }
                .accessibilityLabel(T("camera.library"))
            Spacer(minLength: 8)
            shutter
            Spacer(minLength: 8)
            Button { camera.switchCamera() } label: { control("camera.rotate", T("camera.switch.short")) }
                .disabled(!isLive || countdown != nil)
                .accessibilityLabel(T("camera.switch"))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
    }

    private func control(_ symbol: String, _ title: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: symbol).font(.system(size: 21, weight: .regular)).frame(height: 26)
            Text(title).font(.footnote).lineLimit(1).minimumScaleFactor(0.7).dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .foregroundStyle(Ink.text)
        .frame(width: 92)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    private var shutter: some View {
        Button(action: pressShutter) {
            ZStack {
                Circle().strokeBorder(Ink.text, lineWidth: 4)
                if countdown == nil {
                    Circle().fill(Ink.text).padding(9)
                } else {
                    RoundedRectangle(cornerRadius: 6).fill(Ink.text).frame(width: 28, height: 28)
                }
            }
            .frame(width: 76, height: 76)
        }
        .disabled(!isLive)
        .opacity(isLive ? 1 : 0.35)
        .accessibilityLabel(countdown == nil ? T("camera.shutter") : T("common.cancel"))
    }

    private func pressShutter() {
        if countdown != nil {
            countdownTask?.cancel()
            countdown = nil
            return
        }
        countdownTask = Task { @MainActor in
            for tick in timer.ticks {
                withAnimation(.snappy) { countdown = tick }
                Haptics.tick()
                if SelfTimer.blinks(at: tick) { camera.blink() }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
            }
            countdown = nil
            let isFirst = images.isEmpty
            let front = FrontShot(pitch: tilt.reading?.pitch(isFront: camera.isFront), fieldOfView: camera.fieldOfView, taken: .now)
            camera.capture { image in
                guard let image else {
                    loadFailed = true
                    return
                }
                if isFirst { shot = front }
                add(image)
            }
        }
    }

    private func add(_ image: UIImage) {
        images.append(image)
        isShooting = false
        camera.stop()
        tilt.stop()
        Haptics.success()
    }

    private func load(_ item: PhotosPickerItem) async {
        guard let data = try? await item.loadTransferable(type: Data.self), let image = ImagePrep.downsampled(data: data) else {
            loadFailed = true
            return
        }
        // Das Datum steht im Foto oder der Nutzer nennt es; „heute“ nimmt die App nie von selbst an.
        if images.isEmpty { shot = FrontShot(taken: PhotoDate.taken(data)) }
        add(image)
    }

    // MARK: Übersicht

    private var review: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(images.indices, id: \.self) { index in
                        picture(index)
                    }
                    if images.count < 3 { addShot }
                }
                if ScreenshotSupport.showsReview { ExampleNote(hasNumbers: false) }
                dateQuestion
                clothesQuestion
                checkResult
                if let careText {
                    CareNote(text: careText)
                    Button(T("camera.saveOnly"), action: onSaveOnly).buttonStyle(.formMain).disabled(!canSave)
                } else {
                    Text(T("camera.private")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                    Button(T("camera.analyze"), action: onAnalyze)
                        .buttonStyle(.formMain)
                        .disabled(!canSave)
                    if !core.purchases.hasAccess {
                        Text(core.gate.canScan ? T("camera.free", core.gate.freeScansLeft) : T("camera.free.none"))
                            .font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                    }
                    Hairline()
                    VStack(alignment: .leading, spacing: 4) {
                        Button(T("camera.saveOnly"), action: onSaveOnly)
                            .buttonStyle(.formText)
                            .disabled(!canSave)
                        Text(T("camera.saveOnly.d"))
                            .font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                    }
                }
                if check?.isGood != false {
                    Button(T("camera.again"), action: startOver).buttonStyle(.formQuiet)
                }
            }
            .padding(.horizontal, FormLayout.margin)
            .padding(.bottom, 24)
        }
    }

    private func startOver() {
        images = []
        shot = FrontShot()
        startCamera()
    }

    /// Foto aus der Mediathek ohne Aufnahmedatum: Ohne Tag lässt es sich nicht einordnen.
    @ViewBuilder
    private var dateQuestion: some View {
        if isMinorPhoto {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("import.minor")).font(.subheadline).foregroundStyle(Ink.text)
                Button(T("camera.again"), action: startOver).buttonStyle(.formText)
            }
            .fixedSize(horizontal: false, vertical: true)
        } else if shot.taken == nil {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("import.date.ask")).font(.headline).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
                DateChoice(date: $shot.taken)
            }
        }
    }

    /// Kurze Frage mit höchstens vier Antworten; die gewählte ist gefüllt.
    @ViewBuilder
    private var clothesQuestion: some View {
        if !clothes.options.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("clothes.title")).font(.headline).foregroundStyle(Ink.text)
                Text(T("clothes.d")).font(.subheadline).foregroundStyle(Ink.sub)
                ForEach(clothes.options) { option in
                    choice(T("clothes.same", option.date.dayWithYearIfOld()), isOn: clothes.answer != nil && clothes.answer == option.outfit) {
                        clothes.onAnswer(option)
                    }
                }
                choice(T("clothes.other"), isOn: clothes.answer != nil && !clothes.options.contains { $0.outfit == clothes.answer }) {
                    clothes.onAnswer(nil)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func choice(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(title).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if isOn { Image(systemName: "checkmark").accessibilityHidden(true) }
            }
            .font(.body.weight(isOn ? .semibold : .regular))
            .foregroundStyle(isOn ? Ink.onText : Ink.text)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .background(isOn ? Ink.text : Ink.soft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Gleich sagen, ob sich das Foto vergleichen lässt: Jetzt steht das iPhone noch.
    @ViewBuilder
    private var checkResult: some View {
        // Solange die Frage nach der Kleidung offen ist, wäre „passt“ zu früh.
        if let check = check.map({ clothes.isOpen ? $0.withoutClothes : $0 }), !clothes.isOpen || !check.isGood {
            VStack(alignment: .leading, spacing: 4) {
                if check.isGood {
                    Text(verdict(check)).font(.subheadline).foregroundStyle(Ink.text)
                    if check.heightShift != 0 {
                        Text(check.heightShift > 0 ? T("check.higher") : T("check.lower")).font(.subheadline).foregroundStyle(Ink.sub)
                    }
                } else if check.issues == [.clothes] {
                    // Kein Fehler beim Fotografieren: Ein neues Foto ändert daran nichts.
                    Text(T("align.clothes")).font(.subheadline).foregroundStyle(Ink.text)
                } else {
                    Text(T("check.bad")).font(.headline).foregroundStyle(Ink.text)
                    ForEach(check.hints, id: \.self) { Text($0).font(.subheadline).foregroundStyle(Ink.sub) }
                    Button(T("camera.again"), action: startOver).buttonStyle(.formText)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func verdict(_ check: ShotCheck) -> String {
        if let day = check.reference { return T("check.match", day.dayWithYearIfOld()) }
        return check.becomesStart ? T("check.newStart") : T("check.good")
    }

    private func picture(_ index: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Color.clear
                .aspectRatio(3 / 4, contentMode: .fit)
                .overlay { Image(uiImage: images[index]).resizable().scaledToFill() }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityHidden(true)
            Text(title(index)).font(.footnote).foregroundStyle(Ink.sub).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: 150)
    }

    /// Nächste Ansicht dazunehmen: ein leerer Rahmen neben den Fotos.
    private var addShot: some View {
        Button {
            isShooting = true
            startCamera()
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Ink.lineOld, style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                    .aspectRatio(3 / 4, contentMode: .fit)
                    .overlay { Image(systemName: "plus").font(.title2).foregroundStyle(Ink.text) }
                Text(title(images.count)).font(.footnote).foregroundStyle(Ink.text).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: 150)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("camera.add", title(images.count)))
    }
}
