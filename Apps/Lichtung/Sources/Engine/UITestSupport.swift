#if DEBUG
import AVFoundation
import Photos
import SwiftUI
import UIKit

/// Nur für die Prüf-Läufe im Simulator (`-uiTestSeed YES`), nicht in der App aus dem Store: legt echte Bilder in der
/// Fotos-Mediathek des Simulators an, damit Durchsicht, Schutz des letzten Bildes und Löschen wirklich ausgeführt werden.
@MainActor
enum UITestSupport {
    /// Wie oft die iOS-Abfrage angestoßen und beantwortet wurde.
    static var asked = 0
    static var answered = 0

    static var isOn: Bool { UserDefaults.standard.bool(forKey: "uiTestSeed") }

    /// `-shotBottom YES`: Bildschirmfoto vom Ende einer langen Seite („Ich“ ganz unten).
    static func scrollDownIfAsked() async {
        guard UserDefaults.standard.bool(forKey: "shotBottom") else { return }
        func scrolls(_ view: UIView) -> [UIScrollView] { ((view as? UIScrollView).map { [$0] } ?? []) + view.subviews.flatMap(scrolls) }
        // Lange Seiten wachsen beim Rollen. Fertig ist es, wenn das Ende zweimal hintereinander an derselben Stelle liegt.
        defer { ShotCurtain.shared.arrived(.bottom) }
        var last: CGFloat?
        for _ in 0..<20 {
            try? await Task.sleep(nanoseconds: 500_000_000)
            let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
            // Liegt etwas darüber (Bezahlseite, Durchgang), ist nur das gemeint.
            var top = windows.first(where: \.isKeyWindow)?.rootViewController
            while let next = top?.presentedViewController { top = next }
            let longest = (top.map { scrolls($0.view) } ?? windows.flatMap(scrolls)).filter { $0.window != nil && $0.contentSize.height > $0.bounds.height }
                .max { $0.contentSize.height < $1.contentSize.height }
            guard let longest else { continue }
            let end = longest.contentSize.height - longest.bounds.height + longest.adjustedContentInset.bottom
            longest.setContentOffset(CGPoint(x: 0, y: end), animated: false)
            if let last, abs(last - end) < 1 { return }
            last = end
        }
    }

    /// Je Prüf-Lauf (`-uiTestSeedRun`) einmal. Ohne Angabe nur, wenn noch nie angelegt wurde.
    static var isSeeded: Bool {
        guard let seeded = UserDefaults.standard.string(forKey: "uiTestSeeded") else { return false }
        guard let run = UserDefaults.standard.string(forKey: "uiTestSeedRun") else { return true }
        return run == seeded
    }

    static func seedIfAsked() async {
        guard isOn, !isSeeded else { return }
        let day: TimeInterval = 86_400
        let base = Date.now.addingTimeInterval(-40 * day)
        // Jeder Lauf malt eigene Motive: Reste eines abgebrochenen Laufs wären sonst exakte Kopien und fielen aus der neuen Serie.
        let run = Int(Date.now.timeIntervalSince1970) * 10
        // Zwei Serien zu je drei Bildern (das mittlere ist das schärfste), eine exakte Kopie, ein Video.
        for (n, start) in [base, base.addingTimeInterval(-5 * day)].enumerated() {
            for i in 0..<3 {
                await add(picture(seed: run + n + 1, shift: CGFloat(i) * 4, blurred: i != 1), at: start.addingTimeInterval(Double(i)))
            }
        }
        let copy = picture(seed: run + 9, shift: 0, blurred: false)
        await add(copy, at: base.addingTimeInterval(-10 * day))
        await add(copy, at: base.addingTimeInterval(-9 * day))
        if let movie = await video() {
            try? await PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.creationRequestForAssetFromVideo(atFileURL: movie)?.creationDate = base
            }
        }
        UserDefaults.standard.set(UserDefaults.standard.string(forKey: "uiTestSeedRun") ?? "ohne", forKey: "uiTestSeeded")
    }

    private static func add(_ data: Data, at date: Date) async {
        try? await PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .photo, data: data, options: nil)
            request.creationDate = date
        }
    }

    /// Buntes Muster; gleiche Zahl = gleiches Motiv.
    private static func picture(seed: Int, shift: CGFloat, blurred: Bool) -> Data {
        let size = CGSize(width: 1200, height: 900)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        var state = UInt64(seed) &* 7_919
        func next(_ max: CGFloat) -> CGFloat {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return CGFloat((state >> 33) % 10_000) / 10_000 * max
        }
        let sharp = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(hue: (CGFloat(seed % 100) * 0.23).truncatingRemainder(dividingBy: 1), saturation: 0.35, brightness: 0.9, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            for _ in 0..<60 {
                UIColor(hue: next(1), saturation: 0.7, brightness: 0.3 + next(0.6), alpha: 1).setFill()
                let r = 20 + next(120)
                context.cgContext.fillEllipse(in: CGRect(x: next(1200) + shift, y: next(900), width: r, height: r))
            }
        }
        guard blurred else { return sharp.jpegData(compressionQuality: 0.9) ?? Data() }
        let small = CGSize(width: 150, height: 112)
        let tiny = UIGraphicsImageRenderer(size: small, format: format).image { _ in sharp.draw(in: CGRect(origin: .zero, size: small)) }
        let soft = UIGraphicsImageRenderer(size: size, format: format).image { _ in tiny.draw(in: CGRect(origin: .zero, size: size)) }
        return soft.jpegData(compressionQuality: 0.9) ?? Data()
    }

    /// Drei Sekunden Farbwechsel als H.264.
    private static func video() async -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test.mov")
        try? FileManager.default.removeItem(at: url)
        guard let writer = try? AVAssetWriter(outputURL: url, fileType: .mov) else { return nil }
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 640, AVVideoHeightKey: 480,
        ])
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: 640, kCVPixelBufferHeightKey as String: 480,
        ])
        writer.add(input)
        guard writer.startWriting() else { return nil }
        writer.startSession(atSourceTime: .zero)
        for frame in 0..<90 {
            while !input.isReadyForMoreMediaData { try? await Task.sleep(nanoseconds: 5_000_000) }
            var buffer: CVPixelBuffer?
            CVPixelBufferCreate(nil, 640, 480, kCVPixelFormatType_32BGRA, nil, &buffer)
            guard let buffer else { continue }
            CVPixelBufferLockBaseAddress(buffer, [])
            if let base = CVPixelBufferGetBaseAddress(buffer) {
                memset(base, Int32(frame * 2), CVPixelBufferGetBytesPerRow(buffer) * 480)
            }
            CVPixelBufferUnlockBaseAddress(buffer, [])
            adaptor.append(buffer, withPresentationTime: CMTime(value: CMTimeValue(frame), timescale: 30))
        }
        input.markAsFinished()
        await writer.finishWriting()
        return writer.status == .completed ? url : nil
    }

    /// Löscht das bleibende Bild der ersten Serie an der App vorbei, so wie es die Fotos-App täte.
    static func deleteKeeperOutside(_ store: LibraryStore) async {
        guard let first = store.report?.series.first else { return }
        let id = first.members[first.keepIndex].id
        try? await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets(PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil))
        }
    }
}

/// Schmale Prüfleiste oben: Zahlen aus der echten Mediathek und das Löschen „von außen“.
struct UITestPanel: View {
    @Environment(LibraryStore.self) private var store
    @State private var count = 0
    @State private var tick = 0

    var body: some View {
        HStack(spacing: 8) {
            Text("\(count)").accessibilityIdentifier("ui.count")
            Text("\(store.report?.series.count ?? -1)").accessibilityIdentifier("ui.series")
            Text("\(store.report?.duplicates.count ?? -1)").accessibilityIdentifier("ui.duplicates")
            // Die gespeicherte Durchsicht vom letzten Mal steht schon da, bevor die neuen Bilder angelegt sind: Das ist noch nicht „fertig“.
            Text(store.isScanning || !UITestSupport.isSeeded ? "liest" : (store.report == nil ? "leer" : "fertig")).accessibilityIdentifier("ui.state")
            Text("F\(UITestSupport.asked)/\(UITestSupport.answered)/\(PHPhotoLibrary.authorizationStatus(for: .readWrite).rawValue)/\(tick)")
        }
        .font(.system(size: 9))
        // `-uiTestDeleteKeeper YES`: gleich nach der Durchsicht das bleibende Bild der ersten Serie außerhalb löschen.
        .task(id: store.report == nil) {
            guard UserDefaults.standard.bool(forKey: "uiTestDeleteKeeper"), store.report != nil else { return }
            await UITestSupport.deleteKeeperOutside(store)
        }
        .task {
            while !Task.isCancelled {
                tick += 1
                if store.hasAccess { count = PHAsset.fetchAssets(with: nil).count }
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
        }
    }
}
#endif
