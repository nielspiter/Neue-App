import PhotosUI
import SwiftUI
import PhotoCore

/// Ein Fotoplatz: was hinein soll und der Satz dazu im Sucher.
struct PhotoSlot: Equatable {
    /// Kurz unter dem Sucher („Blüte“).
    let name: String
    /// Groß im Sucher („Blüte, wenn vorhanden“).
    let title: String
    let hint: String
}

/// Die nächste freie Aufnahme und die Regeln dazu, ohne Oberfläche (getestet).
enum PhotoSlots {
    /// Welcher Platz ist als Nächstes dran? `nil` = alle voll.
    static func next(shots: Int, slots: Int) -> Int? { shots < slots ? shots : nil }
}

/// Aufnahme-Seite: Sucher randlos, darunter vier Fotofelder. Nach dem ersten Foto lässt sich sofort bestimmen.
struct PlantCapturePage: View {
    let slots: [PhotoSlot]
    /// Beschriftung des Knopfs, der die Auswertung startet.
    let actionTitle: String
    let onImages: ([UIImage]) -> Void
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @StateObject private var camera = PlantCamera()
    /// `-shotCameraPreview YES` zeigt den Stand nach dem ersten Foto.
    @State private var shots: [UIImage] = UserDefaults.standard.bool(forKey: "shotCameraPreview") ? [PhotoCache.demo(PlantCamera.firstShotName)].compactMap { $0 } : []
    @State private var pickerItem: PhotosPickerItem?
    @State private var isCapturing = false
    /// Warum das letzte Foto fehlt; steht anstelle des Hinweises, bis eines da ist.
    @State private var problem: String?
    @State private var asksDiscard = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var current: PhotoSlot { slots[min(PhotoSlots.next(shots: shots.count, slots: slots.count) ?? slots.count - 1, slots.count - 1)] }

    var body: some View {
        VStack(spacing: 0) {
            finder
            strip
            controls
            privacy.padding(.horizontal, isLarge ? 20 : 40).padding(.top, 12)
        }
        .padding(.bottom, 12)
        .herbSheet()
        .statusBarHidden()
        .confirmationDialog(T("discard.photos"), isPresented: $asksDiscard, titleVisibility: .visible) {
            Button(T("discard.confirm"), role: .destructive, action: onClose)
        }
        .onAppear { camera.start() }
        .onDisappear { camera.stop() }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
    }

    // MARK: Sucher

    private var finder: some View {
        // Der Sucher nimmt, was die Bedienung darunter übrig lässt, und reicht bis unter die Uhr.
        Herb.shade
            .overlay { picture }
            .clipped()
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [Herb.shade.opacity(0), Herb.shade.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 220)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .top) {
                LinearGradient(colors: [Herb.shade.opacity(0.7), Herb.shade.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 130)
                    .allowsHitTesting(false)
            }
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .bottomLeading) { if camera.status == .ready || camera.status == .unknown { words } }
            .overlay(alignment: .top) { bar }
            .frame(maxHeight: .infinity)
    }

    @ViewBuilder private var picture: some View {
        switch camera.status {
        case .ready where PlantCamera.isPreview:
            if let photo = PhotoCache.demo("kamera-0") { Image(uiImage: photo).resizable().scaledToFill().accessibilityHidden(true) }
        case .ready:
            PlantPreview(camera: camera)
                .gesture(MagnificationGesture()
                    .onChanged { camera.zoom($0, ended: false) }
                    .onEnded { camera.zoom($0, ended: true) })
        case .unknown:
            ProgressView().tint(.white)
        case .denied:
            notice(coreText("capture.denied"), showsSettings: true)
        case .unavailable:
            notice(coreText("capture.unavailable"), showsSettings: false)
        }
    }

    private func notice(_ text: String, showsSettings: Bool) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(text)
                    .font(HerbFont.scaled(20, weight: .semibold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                if showsSettings {
                    Button(T("notif.denied.open")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .buttonStyle(BlockButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 130)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var bar: some View {
        HStack {
            CloseCircle(onPhoto: true) { if shots.isEmpty { onClose() } else { asksDiscard = true } }
            Spacer(minLength: 8)
            if let left = freeLeft {
                Text(coreText("capture.freeLeft", left))
                    .font(HerbFont.scaled(15, weight: .semibold))
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 36)
                    .background(Capsule().fill(Herb.shade.opacity(0.62)))
            }
            Spacer(minLength: 8)
            Button { camera.flashOn.toggle() } label: {
                Image(systemName: camera.flashOn ? "bolt.fill" : "bolt.slash")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Herb.shade.opacity(0.62)))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .opacity(camera.status == .ready ? 1 : 0)
            .disabled(camera.status != .ready)
            .accessibilityLabel(coreText("capture.flash"))
            .accessibilityAddTraits(camera.flashOn ? .isSelected : [])
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    /// Wie viele Auswertungen noch gratis sind; mit Abo oder gekauften Auswertungen steht nichts da.
    private var freeLeft: Int? {
        guard !core.purchases.hasAccess, core.gate.freeScansLeft > 0 else { return nil }
        return core.gate.freeScansLeft
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(current.title)
                .herbFont(32, cap: 42)
                .tracking(-0.7)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            Text(problem ?? current.hint)
                .font(HerbFont.scaled(17))
                .lineLimit(isLarge ? 4 : 3)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
        .allowsHitTesting(false)
    }

    // MARK: Fotofelder

    private var strip: some View {
        // Zwischen allen vier Feldern dieselbe Fuge, sonst lesen sich zwei Namen als ein Feld.
        HStack(spacing: 2) {
            ForEach(slots.indices, id: \.self) { index in
                if index < shots.count { taken(index) } else { free(index) }
            }
        }
        .frame(height: 92)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Schon aufgenommen: Antippen entfernt das Foto wieder.
    private func taken(_ index: Int) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.easeInOut(duration: 0.2)) { _ = shots.remove(at: index) }
        } label: {
            WaterPhoto(image: shots[index], level: nil, shade: 0.7)
                .overlay(alignment: .bottomLeading) {
                    Text(slots[index].name).font(HerbFont.scaled(13, weight: .semibold)).foregroundStyle(.white)
                        .multilineTextAlignment(.leading).minimumScaleFactor(0.8).padding(8)
                }
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "xmark.circle.fill").font(.system(size: 17))
                        .foregroundStyle(.white, Herb.shade.opacity(0.7)).padding(6)
                }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(coreText("capture.removeShot", index + 1) + ", " + slots[index].name)
        .accessibilityAddTraits(.isButton)
    }

    private func free(_ index: Int) -> some View {
        let isNext = index == shots.count
        return Text(slots[index].name)
            .font(HerbFont.scaled(13, weight: isNext ? .semibold : .medium))
            .foregroundStyle(isNext ? Herb.ink : Herb.mute)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.leading)
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .background(Herb.card)
            .overlay(alignment: .top) { if isNext { Rectangle().fill(Herb.jade).frame(height: 4) } }
            .accessibilityHidden(true)
    }

    // MARK: Bedienung

    private var controls: some View {
        ZStack {
            HStack(spacing: 0) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Text(T("capture.library"))
                        .font(HerbFont.scaled(17, weight: .semibold))
                        .foregroundStyle(Herb.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(coreText("capture.library"))
                Color.clear.frame(width: 96, height: 1)
                Group {
                    if shots.isEmpty {
                        Color.clear.frame(height: 48)
                    } else {
                        Button { Haptics.tap(); onImages(shots) } label: {
                            Text(actionTitle)
                                .font(HerbFont.scaled(17, weight: .semibold))
                                .foregroundStyle(Herb.onJade)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .padding(.horizontal, 14)
                                .frame(minHeight: 48)
                                .background(Capsule().fill(Herb.jade))
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("capture.analyze")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            Button(action: shoot) {
                Circle().fill(Herb.jade).padding(9)
                    .overlay(Circle().strokeBorder(Herb.jade, lineWidth: 4))
                    .frame(width: 76, height: 76)
                    .scaleEffect(isCapturing ? 0.92 : 1)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .disabled(camera.status != .ready || isCapturing)
            .opacity(camera.status == .ready ? 1 : 0.35)
            .accessibilityLabel(coreText("capture.shutter") + ", " + current.name)
            .accessibilityIdentifier("capture.shutter")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    private var privacy: some View {
        Text(T("core.capture.private"))
            .font(HerbFont.scaled(13))
            .foregroundStyle(Herb.mute)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func shoot() {
        Haptics.tap()
        withAnimation(.easeOut(duration: 0.12)) { isCapturing = true }
        camera.capture { image in
            withAnimation(.easeOut(duration: 0.12)) { isCapturing = false }
            if let image {
                problem = nil
                add(image)
            } else {
                Haptics.warning()
                problem = T("photo.failed")
            }
        }
    }

    /// Sind alle Plätze voll, geht es ohne weiteren Fingertipp los.
    private func add(_ image: UIImage) {
        guard shots.count < slots.count else { return }
        withAnimation(.easeInOut(duration: 0.2)) { shots.append(image) }
        if shots.count == slots.count { onImages(shots) }
    }

    @MainActor private func load(_ item: PhotosPickerItem) async {
        defer { pickerItem = nil }
        if let data = try? await item.loadTransferable(type: Data.self), let image = PhotoCache.image(data, maxPixels: 2048) {
            problem = nil
            add(image)
        } else {
            Haptics.warning()
            problem = coreText("capture.loadFailed")
        }
    }
}
