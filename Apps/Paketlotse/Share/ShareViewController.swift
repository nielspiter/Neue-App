import UIKit
import SwiftUI
import UniformTypeIdentifiers

/// „Teilen“ aus Mail, Shop oder Safari: sucht die Sendungsnummer im Text oder Link, ganz auf dem iPhone, und legt sie für Pakuno bereit.
final class ShareViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let items = (extensionContext?.inputItems as? [NSExtensionItem]) ?? []
        let seite = ShareView(lade: { await SharedText.read(items) }, zu: { [weak self] in
            self?.extensionContext?.completeRequest(returningItems: nil)
        })
        let host = UIHostingController(rootView: seite)
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor), host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor), host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        host.didMove(toParent: self)
    }
}

/// Alles Geteilte als Text: markierte Zeilen und die Adresse eines Links. Wird nur gelesen, nie gespeichert.
@MainActor
enum SharedText {
    static func read(_ items: [NSExtensionItem]) async -> String {
        var teile: [String] = []
        for item in items {
            if let text = item.attributedContentText?.string { teile.append(text) }
            for anhang in item.attachments ?? [] {
                if anhang.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                    if let adresse = await link(anhang) { teile.append(adresse) }
                } else if anhang.canLoadObject(ofClass: NSString.self), let zeilen = await text(anhang) {
                    teile.append(zeilen)
                }
            }
        }
        // So viel Text hat keine Versandmail; mehr zu durchsuchen kostet nur Zeit.
        return String(teile.joined(separator: "\n").prefix(100_000))
    }

    private static func text(_ anhang: NSItemProvider) async -> String? {
        await withCheckedContinuation { weiter in
            _ = anhang.loadObject(ofClass: NSString.self) { wert, _ in weiter.resume(returning: wert as? String) }
        }
    }

    private static func link(_ anhang: NSItemProvider) async -> String? {
        await withCheckedContinuation { weiter in
            _ = anhang.loadObject(ofClass: NSURL.self) { wert, _ in
                guard let url = wert as? NSURL, !url.isFileURL, let adresse = url.absoluteString else { return weiter.resume(returning: nil) }
                weiter.resume(returning: adresse.removingPercentEncoding ?? adresse)
            }
        }
    }
}
