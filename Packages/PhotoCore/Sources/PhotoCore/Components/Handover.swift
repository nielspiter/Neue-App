import Photos
import SwiftUI
import UIKit

/// Übergabe an die nächste App (Kleinanzeigen, Vinted, Mail, Nachrichten): Fotos und Text gehen über das
/// Teilen-Menü des iPhones, der Text liegt zusätzlich in der Zwischenablage, die Fotos auf Wunsch in der Mediathek.
/// Alles bleibt auf dem Gerät; der Kern verschickt hier nichts.
public enum Handover {
    /// Text in die Zwischenablage legen.
    public static func copy(_ text: String) {
        UIPasteboard.general.string = text
        Haptics.success()
    }

    /// `true`, wenn die App den Zugriff „Fotos hinzufügen" beantragt hat (`NSPhotoLibraryAddUsageDescription`
    /// in der `project.yml`). Ohne den Eintrag würde das iPhone die App beenden; der Kern bietet das Sichern dann nicht an.
    public static var canSaveToPhotos: Bool {
        Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription") != nil
    }

    /// Fotos in der Mediathek sichern. Fragt nur nach „Fotos hinzufügen", nie nach Lesezugriff.
    /// - Returns: `true`, wenn alle Fotos gesichert sind.
    @discardableResult
    public static func saveToPhotos(_ images: [UIImage]) async -> Bool {
        guard canSaveToPhotos, !images.isEmpty else { return false }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return false }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                for image in images {
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                }
            }
            return true
        } catch {
            return false
        }
    }
}

/// Das Teilen-Menü des iPhones als Blatt. `items`: Text (`String`), Fotos (`UIImage`), Adressen (`URL`).
public struct ShareSheet: UIViewControllerRepresentable {
    private let items: [Any]
    private let onDone: (Bool) -> Void

    public init(items: [Any], onDone: @escaping (Bool) -> Void = { _ in }) {
        self.items = items
        self.onDone = onDone
    }

    public func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        controller.completionWithItemsHandler = { _, completed, _, _ in onDone(completed) }
        return controller
    }

    public func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Drei Knöpfe für die Übergabe: Teilen (Fotos und Text), Text kopieren, Fotos sichern.
/// Vor dem Teilen wird der Text kopiert, weil viele Verkaufs-Apps nur die Fotos annehmen und der Text
/// dann mit einem Fingertipp eingefügt werden kann.
public struct HandoverBar: View {
    @Environment(\.theme) private var theme
    private let text: String
    private let images: [UIImage]
    private let shareTitle: String?
    private let onShared: () -> Void

    @State private var showsShare = false
    @State private var copied = false
    @State private var saved: Bool?
    @State private var isSaving = false

    /// - Parameters:
    ///   - shareTitle: Aufschrift des Hauptknopfs, z. B. „Bei Vinted einstellen". `nil` = „Teilen".
    ///   - onShared: Wird gerufen, wenn der Nutzer im Teilen-Menü wirklich etwas gewählt hat.
    public init(text: String, images: [UIImage] = [], shareTitle: String? = nil, onShared: @escaping () -> Void = {}) {
        self.text = text
        self.images = images
        self.shareTitle = shareTitle
        self.onShared = onShared
    }

    public var body: some View {
        VStack(spacing: 10) {
            Button {
                if !text.isEmpty { UIPasteboard.general.string = text }
                Haptics.tap()
                showsShare = true
            } label: {
                Label(shareTitle ?? L("handover.share"), systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.primary)

            HStack(spacing: 10) {
                if !text.isEmpty {
                    Button {
                        Handover.copy(text)
                        withAnimation { copied = true }
                    } label: {
                        Label(copied ? L("handover.copied") : L("handover.copy"), systemImage: copied ? "checkmark" : "doc.on.doc")
                    }
                    .buttonStyle(.secondary)
                }
                if !images.isEmpty, Handover.canSaveToPhotos {
                    Button {
                        isSaving = true
                        Task {
                            let ok = await Handover.saveToPhotos(images)
                            isSaving = false
                            if ok { Haptics.success() } else { Haptics.warning() }
                            withAnimation { saved = ok }
                        }
                    } label: {
                        Label(saveTitle, systemImage: saved == true ? "checkmark" : "square.and.arrow.down")
                    }
                    .buttonStyle(.secondary)
                    .disabled(isSaving)
                }
            }
            if !text.isEmpty {
                Text(L("handover.hint"))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .sheet(isPresented: $showsShare) {
            ShareSheet(items: shareItems) { completed in
                if completed { onShared() }
            }
            .presentationDetents([.medium, .large])
            .ignoresSafeArea()
        }
    }

    private var shareItems: [Any] {
        var items: [Any] = images
        if !text.isEmpty { items.append(text) }
        return items
    }

    private var saveTitle: String {
        switch saved {
        case .some(true): return L("handover.saved")
        case .some(false): return L("handover.saveFailed")
        case .none: return L("handover.savePhotos")
        }
    }
}
