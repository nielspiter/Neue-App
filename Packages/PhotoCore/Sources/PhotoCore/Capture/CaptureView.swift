import PhotosUI
import SwiftUI

/// Kamera-Bildschirm mit Rahmen, wechselnden Tipps, Galerie und optionaler Beschreibung.
struct CaptureView: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @StateObject private var camera = CameraModel()

    let title: String
    let tips: [String]
    let descriptionPrompt: String?
    let freeScansLeft: Int?
    @Binding var userDescription: String
    let onImage: (UIImage) -> Void
    let onClose: () -> Void

    @State private var pickerItem: PhotosPickerItem?
    @State private var tipIndex = 0
    @State private var flashScreen = false
    @State private var isCapturing = false
    @FocusState private var descriptionFocused: Bool

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            cameraLayer
            frameOverlay
            VStack(spacing: 0) {
                topBar
                Spacer()
                bottomControls
            }
            if flashScreen {
                Color.white.ignoresSafeArea().transition(.opacity)
            }
        }
        .foregroundStyle(.white)
        .statusBarHidden()
        .onAppear { camera.start() }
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
                if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    onImage(image)
                }
                pickerItem = nil
            }
        }
    }

    @ViewBuilder
    private var cameraLayer: some View {
        switch camera.status {
        case .ready:
            CameraPreview(session: camera.session).ignoresSafeArea()
        case .denied:
            VStack(spacing: 14) {
                Image(systemName: "camera.fill").font(.system(size: 40))
                Text(L("capture.denied")).multilineTextAlignment(.center)
                Button(L("capture.openSettings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.secondary)
                .frame(maxWidth: 260)
            }
            .padding(32)
        case .unavailable:
            VStack(spacing: 12) {
                Image(systemName: "photo.on.rectangle").font(.system(size: 40))
                Text(L("capture.unavailable")).multilineTextAlignment(.center)
            }
            .padding(32)
        case .unknown:
            ProgressView().tint(.white)
        }
    }

    private var frameOverlay: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width - 64, proxy.size.height * 0.5)
            CornerFrame()
                .stroke(.white.opacity(0.9), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: side, height: side)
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
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                Spacer()
                circleButton(camera.flashOn ? "bolt.fill" : "bolt.slash.fill", label: L("capture.flash")) {
                    camera.flashOn.toggle()
                }
                .opacity(camera.status == .ready ? 1 : 0)
            }
            Text(title).font(theme.font(.headline, weight: .semibold))
            if !tips.isEmpty {
                Text(tips[tipIndex])
                    .font(theme.font(.subheadline))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: Capsule())
                    .id(tipIndex)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var bottomControls: some View {
        VStack(spacing: 18) {
            if let descriptionPrompt {
                TextField("", text: $userDescription, prompt: Text(descriptionPrompt).foregroundStyle(.white.opacity(0.6)))
                    .focused($descriptionFocused)
                    .submitLabel(.done)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.horizontal, 24)
            }
            HStack {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.title2)
                        .frame(width: 56, height: 56)
                        .background(.ultraThinMaterial, in: Circle())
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
                .opacity(camera.status == .ready ? 1 : 0.35)
                .accessibilityLabel(L("capture.shutter"))
                Spacer()
                Color.clear.frame(width: 56, height: 56)
            }
            .padding(.horizontal, 32)
        }
        .padding(.bottom, 24)
    }

    private func circleButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.bold))
                .frame(width: 42, height: 42)
                .background(.ultraThinMaterial, in: Circle())
        }
        .accessibilityLabel(label)
    }

    private func shoot() {
        descriptionFocused = false
        Haptics.tap()
        withAnimation(.spring(response: 0.2)) { isCapturing = true }
        camera.capture { image in
            withAnimation(.easeOut(duration: 0.08)) { flashScreen = true }
            withAnimation(.easeIn(duration: 0.25).delay(0.08)) { flashScreen = false }
            isCapturing = false
            if let image { onImage(image) }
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
