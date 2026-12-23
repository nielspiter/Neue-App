import SwiftUI
import UIKit

/// Paket DA-Z2-0013: einfache Zuschnitt-Ansicht (Rahmen ziehen oder festes Format). Nur mit `NewSurface.isOn` erreichbar.
/// Gibt nur das zugeschnittene Bild zurück; das Original bleibt beim Aufrufer unangetastet (W-A9).
struct PhotoCropView: View {
    @Environment(\.dismiss) private var dismiss
    let image: UIImage
    let onDone: (UIImage) -> Void

    @State private var rect = PhotoCrop.full
    @State private var format = PhotoCrop.Format.free
    @State private var moveStart: CGRect?

    private let handle: CGFloat = 44

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                GeometryReader { geo in
                    let frame = fitted(in: geo.size)
                    ZStack(alignment: .topLeading) {
                        Image(uiImage: image)
                            .resizable()
                            .frame(width: frame.width, height: frame.height)
                            .accessibilityHidden(true)
                        dimming(in: frame)
                        cropBox(in: frame)
                        ForEach(PhotoCrop.Corner.allCases, id: \.self) { corner in
                            cornerHandle(corner, in: frame)
                                // WW-0155: nur zum Ziehen; VoiceOver bedient die Zuschnittfläche mit ihren Aktionen.
                                .accessibilityHidden(true)
                        }
                    }
                    .frame(width: frame.width, height: frame.height)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
                Picker(T("crop.format"), selection: $format) {
                    ForEach(PhotoCrop.Format.allCases, id: \.self) { Text(T($0.titleKey)).tag($0) }
                }
                .adaptiveSegments()
                .onChange(of: format) { _, new in
                    rect = PhotoCrop.fitted(rect, to: new, imageSize: image.size)
                }
                Text(T("crop.hint"))
                    .font(.footnote)
                    // WW-0105: Zweittext mit mindestens 4,5:1 (System-Grau hell nur etwa 3,4:1).
                    .foregroundStyle(NewSurface.isOn ? AnyShapeStyle(Color.quietText) : AnyShapeStyle(.secondary))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .navigationTitle(T("crop.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Group {
                        Button(T("crop.cancel")) { dismiss() }
                    }
                    .barInk()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Group {
                        Button(T("crop.done")) { finish() }
                    }
                    .barInk()
                }
            }
        }
    }

    private func finish() {
        if PhotoCrop.isFull(rect) { dismiss(); return }
        if let result = PhotoCrop.cropped(image, to: rect) { onDone(result) }
        dismiss()
    }

    /// Größe des Bildes, so groß wie möglich in den freien Platz eingepasst.
    private func fitted(in available: CGSize) -> CGSize {
        guard image.size.width > 0, image.size.height > 0, available.width > 0, available.height > 0 else { return .zero }
        let scale = min(available.width / image.size.width, available.height / image.size.height)
        return CGSize(width: image.size.width * scale, height: image.size.height * scale)
    }

    private func box(in size: CGSize) -> CGRect {
        CGRect(x: rect.minX * size.width, y: rect.minY * size.height, width: rect.width * size.width, height: rect.height * size.height)
    }

    private func dimming(in size: CGSize) -> some View {
        Path { path in
            path.addRect(CGRect(origin: .zero, size: size))
            path.addRect(box(in: size))
        }
        .fill(Color.black.opacity(0.5), style: FillStyle(eoFill: true))
        .frame(width: size.width, height: size.height)
        .allowsHitTesting(false)
    }

    private func cropBox(in size: CGSize) -> some View {
        let b = box(in: size)
        return Rectangle()
            .strokeBorder(Color.white, lineWidth: 2)
            .background(Color.clear)
            .contentShape(Rectangle())
            .frame(width: b.width, height: b.height)
            .offset(x: b.minX, y: b.minY)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let start = moveStart ?? rect
                        moveStart = start
                        rect = PhotoCrop.moved(start, by: CGSize(width: value.translation.width / max(size.width, 1),
                                                                 height: value.translation.height / max(size.height, 1)))
                    }
                    .onEnded { _ in moveStart = nil }
            )
            .accessibilityElement()
            .accessibilityLabel(T("crop.area.a11y"))
            // WW-0109: ohne Ziehen bedienbar. Wischen hoch/runter: größer/kleiner; Aktionen: verschieben.
            .accessibilityValue(PhotoCrop.percentText(rect))
            .accessibilityHint(T("crop.area.hint"))
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: rect = PhotoCrop.scaled(rect, grow: true)
                case .decrement: rect = PhotoCrop.scaled(rect, grow: false)
                @unknown default: break
                }
            }
            .accessibilityActions {
                ForEach(PhotoCrop.Direction.allCases, id: \.self) { direction in
                    Button(T(direction.titleKey)) { rect = PhotoCrop.nudged(rect, direction) }
                }
                Button(T("crop.reset.area")) { rect = PhotoCrop.full }
            }
    }

    private func cornerHandle(_ corner: PhotoCrop.Corner, in size: CGSize) -> some View {
        let b = box(in: size)
        let center: CGPoint
        switch corner {
        case .topLeft: center = CGPoint(x: b.minX, y: b.minY)
        case .topRight: center = CGPoint(x: b.maxX, y: b.minY)
        case .bottomLeft: center = CGPoint(x: b.minX, y: b.maxY)
        case .bottomRight: center = CGPoint(x: b.maxX, y: b.maxY)
        }
        return Circle()
            .fill(Color.white)
            .frame(width: 18, height: 18)
            .shadow(radius: 2)
            .frame(width: handle, height: handle)
            .contentShape(Rectangle())
            .position(center)
            .highPriorityGesture(
                DragGesture(minimumDistance: 1)
                    .onChanged { value in
                        let start = moveStart ?? rect
                        moveStart = start
                        let startPoint = cornerPoint(corner, of: start)
                        let target = CGPoint(x: startPoint.x + value.translation.width / max(size.width, 1),
                                             y: startPoint.y + value.translation.height / max(size.height, 1))
                        rect = PhotoCrop.resized(start, corner: corner, to: target, format: format, imageSize: image.size)
                    }
                    .onEnded { _ in moveStart = nil }
            )
            // WW-0109: jede Ecke mit eigenem Namen.
            .accessibilityLabel(T(PhotoCrop.cornerKey(corner)))
            .accessibilityHint(T("crop.handle.a11y"))
    }

    private func cornerPoint(_ corner: PhotoCrop.Corner, of r: CGRect) -> CGPoint {
        switch corner {
        case .topLeft: return CGPoint(x: r.minX, y: r.minY)
        case .topRight: return CGPoint(x: r.maxX, y: r.minY)
        case .bottomLeft: return CGPoint(x: r.minX, y: r.maxY)
        case .bottomRight: return CGPoint(x: r.maxX, y: r.maxY)
        }
    }
}
