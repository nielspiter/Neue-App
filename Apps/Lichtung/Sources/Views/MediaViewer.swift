import AVKit
import Photos
import PhotoCore
import SwiftUI
import UIKit

/// Bild bildschirmfüllend mit Zoom, Video zum Abspielen: vor dem Löschen genau ansehen (Lichtung-P5).
/// Liegt das Original nur in iCloud, lädt iOS es dafür auf dieses iPhone.
struct MediaViewer: View {
    let item: LibItem
    /// Vorgemerktes Bild: von hier aus doch behalten.
    var onKeep: ((LibItem) -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var image: UIImage?
    @State private var player: AVPlayer?
    @State private var failed = false
    @State private var isPlaying = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
                .shotReady(.viewer)
            if let player {
                VideoPlayer(player: player)
                    .ignoresSafeArea(edges: .bottom)
            } else if let image {
                ZoomableImage(image: image).ignoresSafeArea()
                    .accessibilityLabel(caption)
            } else if let demo = item.demo {
                demoContent(demo)
            } else if failed {
                Text(T("viewer.failed")).lFont(.body).foregroundStyle(.white).multilineTextAlignment(.center).padding(32)
            } else {
                VStack(spacing: 12) {
                    ProgressView().tint(.white)
                    Text(T("viewer.loading")).lFont(.small).foregroundStyle(.white.opacity(0.8))
                }
            }
        }
        .overlay(alignment: .top) {
            HStack {
                Text(caption).lFont(.small).foregroundStyle(.white)
                    .accessibilityIdentifier(isPlaying ? "viewer.playing" : "viewer.caption")
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                        .frame(width: 44, height: 44).background(Circle().fill(Color.white.opacity(0.18)))
                }
                .accessibilityLabel(T("action.close"))
                .accessibilityIdentifier("viewer.close")
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.top, 8)
        }
        .overlay(alignment: .bottom) {
            if let onKeep {
                Button {
                    dismiss()
                    onKeep(item)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark").accessibilityHidden(true)
                        Text(T("marked.keep"))
                    }
                    .lFont(.strong).foregroundStyle(Color.black)
                    .padding(.horizontal, 24).frame(minHeight: 54)
                    .background(Capsule().fill(Color.white))
                }
                .buttonStyle(.plain)
                .padding(.bottom, 24)
                .accessibilityIdentifier("marked.keep")
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .task { await load() }
        .onDisappear { player?.pause() }
    }

    private var caption: String {
        [item.date.map(Fmt.dayMonthShort), item.isVideo ? ByteFormat.duration(item.duration) : nil, Fmt.size(item)]
            .compactMap { $0 }.joined(separator: ", ")
    }

    @ViewBuilder private func demoContent(_ demo: DemoLook) -> some View {
        let variant = DemoThumb.variant(item.id)
        if demo.head.isEmpty, let photo = DemoThumb.photo(demo.palette, variant: variant, flaw: demo.flaw, clearly: true) {
            ZoomableImage(image: photo).ignoresSafeArea()
        } else if demo.head.isEmpty {
            DemoThumb(look: demo, variant: DemoThumb.variant(item.id)).aspectRatio(1, contentMode: .fit)
        } else {
            DemoThumb(look: demo).aspectRatio(1179 / 2556, contentMode: .fit).padding(.top, 64)
        }
    }

    private func load() async {
        guard item.demo == nil else { return }
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [item.id], options: nil).firstObject else { failed = true; return }
        if item.isVideo {
            guard let playable = await Self.playerItem(asset) else { failed = true; return }
            let p = AVPlayer(playerItem: playable)
            player = p
            p.play()
            // Läuft es wirklich? Erst wenn die Zeit fortschreitet.
            for _ in 0..<100 where !Task.isCancelled {
                if p.currentTime().seconds > 0.1 { isPlaying = true; return }
                try? await Task.sleep(nanoseconds: 200_000_000)
            }
        } else {
            let result = await SystemPhotoSource.load(asset, side: 3000, timeout: 60, network: true)
            if let cg = result.image { image = UIImage(cgImage: cg) } else { failed = true }
        }
    }

    private static func playerItem(_ asset: PHAsset) async -> AVPlayerItem? {
        await withCheckedContinuation { continuation in
            let options = PHVideoRequestOptions()
            options.isNetworkAccessAllowed = true
            options.deliveryMode = .automatic
            PHImageManager.default().requestPlayerItem(forVideo: asset, options: options) { item, _ in
                continuation.resume(returning: item)
            }
        }
    }
}

/// Zwei Bilder einer Serie groß zusammen: oben das bleibende, unten eines der anderen, beide mit Zwei-Finger-Zoom und dem Grund.
/// Hier wird nur angesehen; gewählt und gelöscht wird auf der Serienseite.
struct SeriesCompareView: View {
    let series: PhotoSeries
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0

    /// Alle Plätze außer dem bleibenden Bild.
    static func others(of series: PhotoSeries) -> [Int] { series.members.indices.filter { $0 != series.keepIndex } }

    var body: some View {
        let others = Self.others(of: series)
        let at = min(step, max(0, others.count - 1))
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                Text(T("compare.zoom")).lFont(.small).foregroundStyle(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                circle("xmark", T("action.close")) { dismiss() }
                    .accessibilityIdentifier("compare.close")
            }
            pane(series.keepIndex, caption: keptCaption)
            if others.indices.contains(at) {
                pane(others[at], caption: otherCaption(others[at]))
            }
            if others.count > 1 {
                HStack(spacing: 16) {
                    circle("chevron.left", T("compare.prev")) { step = (at + others.count - 1) % others.count }
                    Text(T("count.of", at + 1, others.count)).lFont(.small).foregroundStyle(.white)
                    circle("chevron.right", T("compare.next")) { step = (at + 1) % others.count }
                        .accessibilityIdentifier("compare.next")
                }
            }
        }
        .padding(.horizontal, LStyle.gutter)
        .padding(.vertical, 8)
        .background(Color.black.ignoresSafeArea())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var keptCaption: String {
        let why = series.keepReasons.first.map { $0.keeps.hasPrefix(",") ? $0.keeps : " " + $0.keeps } ?? ""
        return T("series.keepBadge") + why
    }

    private func otherCaption(_ index: Int) -> String {
        let state = series.members[index].item.isProtected ? T("series.keepBadge") : T("pass.away")
        return state + ", " + series.rejectReason(index).label
    }

    private func pane(_ index: Int, caption: String) -> some View {
        let item = series.members[index].item
        return VStack(spacing: 4) {
            ComparePhoto(item: item, caption: caption)
                .id(item.id)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
            Text(caption).lFont(.small).foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func circle(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                .frame(width: 44, height: 44).background(Circle().fill(Color.white.opacity(0.18)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

private struct ComparePhoto: View {
    let item: LibItem
    let caption: String
    @State private var image: UIImage?
    @State private var failed = false

    var body: some View {
        ZStack {
            if let image {
                ZoomableImage(image: image).accessibilityLabel(caption)
            } else if let demo = item.demo {
                if demo.head.isEmpty, let photo = DemoThumb.photo(demo.palette, variant: DemoThumb.variant(item.id), flaw: demo.flaw, clearly: true) {
                    ZoomableImage(image: photo).accessibilityLabel(caption)
                } else {
                    DemoThumb(look: demo, variant: DemoThumb.variant(item.id), whole: true)
                }
            } else if failed {
                Text(T("viewer.failed")).lFont(.small).foregroundStyle(.white).multilineTextAlignment(.center).padding(16)
            } else {
                ProgressView().tint(.white)
            }
        }
        .task { await load() }
    }

    private func load() async {
        guard item.demo == nil, image == nil else { return }
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [item.id], options: nil).firstObject else { failed = true; return }
        let result = await SystemPhotoSource.load(asset, side: 2000, timeout: 60, network: true)
        if let cg = result.image { image = UIImage(cgImage: cg) } else { failed = true }
    }
}

/// Bild mit Zwei-Finger-Zoom und Doppeltipp.
private struct ZoomableImage: UIViewRepresentable {
    let image: UIImage

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIScrollView {
        let scroll = UIScrollView()
        scroll.delegate = context.coordinator
        scroll.maximumZoomScale = 6
        scroll.showsVerticalScrollIndicator = false
        scroll.showsHorizontalScrollIndicator = false
        scroll.contentInsetAdjustmentBehavior = .never
        let view = context.coordinator.imageView
        view.contentMode = .scaleAspectFit
        view.frame = scroll.bounds
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.isUserInteractionEnabled = true
        scroll.addSubview(view)
        let twice = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.toggleZoom(_:)))
        twice.numberOfTapsRequired = 2
        scroll.addGestureRecognizer(twice)
        return scroll
    }

    func updateUIView(_ scroll: UIScrollView, context: Context) {
        context.coordinator.imageView.image = image
    }

    final class Coordinator: NSObject, UIScrollViewDelegate {
        let imageView = UIImageView()
        func viewForZooming(in scrollView: UIScrollView) -> UIView? { imageView }

        @objc func toggleZoom(_ tap: UITapGestureRecognizer) {
            guard let scroll = tap.view as? UIScrollView else { return }
            if scroll.zoomScale > 1 { scroll.setZoomScale(1, animated: true); return }
            let point = tap.location(in: imageView)
            let size = CGSize(width: scroll.bounds.width / 3, height: scroll.bounds.height / 3)
            scroll.zoom(to: CGRect(x: point.x - size.width / 2, y: point.y - size.height / 2, width: size.width, height: size.height), animated: true)
        }
    }
}

extension View {
    /// Öffnet das Bild oder Video bildschirmfüllend, sobald `item` gesetzt ist.
    func mediaViewer(_ item: Binding<LibItem?>, onKeep: ((LibItem) -> Void)? = nil) -> some View {
        fullScreenCover(item: item) { MediaViewer(item: $0, onKeep: onKeep) }
    }
}
