import UIKit
import UniformTypeIdentifiers

/// Teilen-Menü: nimmt einen Link oder Text entgegen, legt ihn in die App-Gruppe und schließt sich.
/// Hier wird nichts geladen und nichts übertragen; das Rezept liest CookTab beim nächsten Öffnen.
final class ShareViewController: UIViewController {
    private let titleLabel = UILabel()
    private let textLabel = UILabel()
    private let closeButton = UIButton(configuration: .filled())
    private var started = false
    private var closed = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.accessibilityTraits = .header
        textLabel.font = .preferredFont(forTextStyle: .body)
        textLabel.textColor = .secondaryLabel
        for label in [titleLabel, textLabel] {
            label.numberOfLines = 0
            label.textAlignment = .center
            label.adjustsFontForContentSizeCategory = true
        }

        var look = UIButton.Configuration.filled()
        look.title = text("share.close")
        look.cornerStyle = .capsule
        look.baseBackgroundColor = .label
        look.baseForegroundColor = .systemBackground
        look.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 28, bottom: 14, trailing: 28)
        closeButton.configuration = look
        closeButton.addAction(UIAction { [weak self] _ in self?.close() }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [titleLabel, textLabel, closeButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 10
        stack.setCustomSpacing(24, after: textLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.isHidden = true
        stack.tag = Self.stackTag

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 48),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24),
            stack.centerXAnchor.constraint(equalTo: scroll.frameLayoutGuide.centerXAnchor),
            stack.widthAnchor.constraint(lessThanOrEqualTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])
    }

    private static let stackTag = 1

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !started else { return }
        started = true
        Task { @MainActor in
            let found = await collect()
            let saved = SharedInbox.isAvailable && SharedInbox().add(link: found.link, text: found.text)
            let empty = found.link == nil && found.text == nil
            await show(saved: saved, empty: empty)
        }
    }

    /// Erster Web-Link und erster Text aus dem, was die andere App übergibt.
    private func collect() async -> (link: String?, text: String?) {
        var link: String?
        var words: String?
        let inputs = (extensionContext?.inputItems ?? []).compactMap { $0 as? NSExtensionItem }
        for provider in inputs.flatMap({ $0.attachments ?? [] }) {
            if link == nil, provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                link = await Self.webLink(provider)
            }
            if words == nil, provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                words = await Self.plainText(provider)
            }
        }
        if link == nil, words == nil {
            words = inputs.compactMap { $0.attributedContentText?.string }.first { !$0.isEmpty }
        }
        return (link, words)
    }

    private static func webLink(_ provider: NSItemProvider) async -> String? {
        guard let item = try? await provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) else { return nil }
        let url = (item as? NSURL)?.absoluteURL ?? (item as? NSData).flatMap { URL(dataRepresentation: $0 as Data, relativeTo: nil) }
        guard let url, ["http", "https"].contains(url.scheme?.lowercased() ?? "") else { return nil }
        return url.absoluteString
    }

    private static func plainText(_ provider: NSItemProvider) async -> String? {
        guard let item = try? await provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) else { return nil }
        if let words = item as? NSString { return words as String }
        return (item as? NSData).flatMap { String(data: $0 as Data, encoding: .utf8) }
    }

    @MainActor
    private func show(saved: Bool, empty: Bool) async {
        titleLabel.text = text(saved ? "share.saved.title" : empty ? "share.empty.title" : "share.failed.title")
        textLabel.text = text(saved ? "share.saved.text" : empty ? "share.empty.text" : "share.failed.text")
        view.viewWithTag(Self.stackTag)?.isHidden = false
        UIAccessibility.post(notification: .screenChanged, argument: titleLabel)
        // Gelungen: von selbst schließen, außer jemand lässt sich vorlesen. Fehler bleiben stehen.
        guard saved, !UIAccessibility.isVoiceOverRunning else { return }
        try? await Task.sleep(nanoseconds: 2_500_000_000)
        close()
    }

    private func close() {
        guard !closed else { return }
        closed = true
        extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
    }

    /// Text in der Sprache der App, sonst in der des iPhones.
    private func text(_ key: String) -> String {
        let own = SharedInbox().language
            .flatMap { Bundle.main.path(forResource: $0, ofType: "lproj") }
            .flatMap { Bundle(path: $0) }
        return (own ?? Bundle.main).localizedString(forKey: key, value: nil, table: nil)
    }
}
