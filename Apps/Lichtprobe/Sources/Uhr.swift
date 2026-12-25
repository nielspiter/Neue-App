import SwiftUI
import UIKit
import ObjectiveC

/// Uhr und Symbole oben hell, solange ein Foto bis an den oberen Rand reicht. SwiftUI kann das nur über eine sichtbare Navigationsleiste;
/// hier gibt es keine. Darum antwortet der oberste View-Controller auf die Frage von iOS nach der Uhrfarbe mit unserem Stand.
/// Klappt das einmal nicht, bleibt es bei der normalen Uhr, mehr passiert nicht.
@MainActor
enum Uhr {
    /// Wünsche der sichtbaren Seiten; der jüngste gilt.
    private static var wuensche: [(id: UUID, hell: Bool)] = []
    private static var vorbereitet = Set<ObjectIdentifier>()

    static var hell: Bool { wuensche.last?.hell ?? false }

    static func setze(_ id: UUID, _ hell: Bool) {
        if let i = wuensche.firstIndex(where: { $0.id == id }) { wuensche[i].hell = hell } else { wuensche.append((id: id, hell: hell)) }
        anwenden()
    }

    static func entferne(_ id: UUID) {
        wuensche.removeAll { $0.id == id }
        anwenden()
    }

    private static func anwenden() {
        for szene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for fenster in szene.windows {
                var c = fenster.rootViewController
                while let aktuell = c {
                    vorbereiten(aktuell)
                    aktuell.setNeedsStatusBarAppearanceUpdate()
                    c = aktuell.presentedViewController
                }
            }
        }
    }

    /// Ergänzt die Klasse des View-Controllers einmal um unsere Antwort; ohne Wunsch gilt weiter ihre eigene.
    private static func vorbereiten(_ c: UIViewController) {
        guard let klasse = object_getClass(c), vorbereitet.insert(ObjectIdentifier(klasse)).inserted else { return }
        let stil = #selector(getter: UIViewController.preferredStatusBarStyle)
        let kind = #selector(getter: UIViewController.childForStatusBarStyle)
        guard let m1 = class_getInstanceMethod(klasse, stil), let m2 = class_getInstanceMethod(klasse, kind) else { return }
        typealias Stil = @convention(c) (UIViewController, Selector) -> UIStatusBarStyle
        typealias Kind = @convention(c) (UIViewController, Selector) -> UIViewController?
        let alterStil = unsafeBitCast(method_getImplementation(m1), to: Stil.self)
        let altesKind = unsafeBitCast(method_getImplementation(m2), to: Kind.self)
        let neuerStil: @convention(block) (UIViewController) -> UIStatusBarStyle = { c in
            let hell = MainActor.assumeIsolated { Uhr.hell }
            return hell ? .lightContent : alterStil(c, stil)
        }
        let neuesKind: @convention(block) (UIViewController) -> UIViewController? = { c in
            let hell = MainActor.assumeIsolated { Uhr.hell }
            return hell ? nil : altesKind(c, kind)
        }
        class_replaceMethod(klasse, stil, imp_implementationWithBlock(neuerStil), method_getTypeEncoding(m1))
        class_replaceMethod(klasse, kind, imp_implementationWithBlock(neuesKind), method_getTypeEncoding(m2))
    }
}

private struct UhrFarbe: ViewModifier {
    let hell: Bool
    @State private var id = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { Uhr.setze(id, hell) }
            .onChange(of: hell) { _, neu in Uhr.setze(id, neu) }
            .onDisappear { Uhr.entferne(id) }
            // Ein gerade erst geöffnetes Vollbild kennt iOS beim Erscheinen noch nicht: kurz danach noch einmal.
            .task {
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { return }
                Uhr.setze(id, hell)
            }
    }
}

extension View {
    /// Helle Uhr, weil dahinter ein Foto liegt.
    func uhr(hell: Bool) -> some View { modifier(UhrFarbe(hell: hell)) }
}
