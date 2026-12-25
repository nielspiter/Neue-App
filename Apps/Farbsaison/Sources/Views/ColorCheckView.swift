import SwiftUI
import PhotosUI
import PhotoCore

/// Farbe eines Teils prüfen: Foto aus der Mediathek oder Kamera-App, auf die Stelle tippen, und das iPhone rechnet,
/// wie nah die Farbe an der eigenen Palette liegt. Ohne Netz, ohne KI, das Foto bleibt auf dem Gerät.
struct ColorCheckView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let type: SeasonType

    @State private var pickerItem: PhotosPickerItem?
    @State private var image: UIImage?
    @State private var tapPoint: CGPoint?
    @State private var picked: UInt32?
    @State private var shown: ShownColor?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("check.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    if let image {
                        photo(image)
                        if let picked { result(picked) } else {
                            Label(T("check.tap"), systemImage: "hand.tap").font(theme.font(.subheadline, weight: .semibold))
                        }
                        PhotosPicker(selection: $pickerItem, matching: .images) {
                            Label(T("check.other"), systemImage: "photo.on.rectangle")
                        }
                        .buttonStyle(.secondary)
                    } else {
                        Card(padding: 20) {
                            VStack(alignment: .leading, spacing: 12) {
                                Image(systemName: "eyedropper.halffull").font(.largeTitle).foregroundStyle(theme.accent)
                                Text(T("check.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                PhotosPicker(selection: $pickerItem, matching: .images) {
                                    Label(T("check.pick"), systemImage: "photo.on.rectangle")
                                }
                                .buttonStyle(.primary)
                            }
                        }
                    }
                    Label(T("check.light"), systemImage: "sun.max").font(theme.font(.footnote)).foregroundStyle(.secondary)
                    Label(T("drape.local"), systemImage: "lock.fill").font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("check.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self), let loaded = UIImage(data: data) {
                        image = ImagePrep.resized(loaded, maxSide: 1200)
                        picked = nil
                        tapPoint = nil
                    }
                    pickerItem = nil
                }
            }
            .fullScreenCover(item: $shown) { color in
                ColorShowView(color: color.value) { shown = nil }
            }
        }
    }

    private func photo(_ image: UIImage) -> some View {
        let ratio = image.size.width / max(image.size.height, 1)
        return GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                Image(uiImage: image).resizable().scaledToFit()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                if let tapPoint {
                    Circle()
                        .strokeBorder(Color.white, lineWidth: 3)
                        .background(Circle().fill(picked.map { Color(hex: $0) } ?? .clear))
                        .frame(width: 34, height: 34)
                        .shadow(radius: 3)
                        .position(tapPoint)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { location in
                tapPoint = location
                guard let cg = image.cgImage, proxy.size.width > 0, proxy.size.height > 0 else { return }
                let point = CGPoint(x: location.x / proxy.size.width * CGFloat(cg.width),
                                    y: location.y / proxy.size.height * CGFloat(cg.height))
                picked = ColorMath.averageColor(of: cg, around: point)
                Haptics.tick()
            }
        }
        .aspectRatio(ratio, contentMode: .fit)
        .frame(maxHeight: 420)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityLabel(T("check.a11y"))
    }

    private func result(_ color: UInt32) -> some View {
        let evaluation = DistanceStage.evaluate(color, against: type)
        let avoid = DistanceStage.closerToAvoid(color, type: type)
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    SwatchView(color: color, size: 44) { shown = ShownColor(value: color) }
                    Image(systemName: "arrow.right").foregroundStyle(.secondary)
                    SwatchView(color: evaluation.nearest, size: 44) { shown = ShownColor(value: evaluation.nearest) }
                    Spacer(minLength: 0)
                }
                Text(T("check.result", ColorMath.word(color), evaluation.stage.title))
                    .font(theme.font(.headline, weight: .semibold))
                Text(T("check.nearest", ColorMath.word(evaluation.nearest))).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if avoid {
                    Label(T("check.avoid"), systemImage: "exclamationmark.circle").font(theme.font(.subheadline))
                }
                Label(T("label.measured"), systemImage: "ruler").font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
