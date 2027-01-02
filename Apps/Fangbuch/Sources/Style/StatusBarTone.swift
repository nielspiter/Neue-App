import SwiftUI
import UIKit
import ObjectiveC

/// Uhr und Symbole oben passend zum Foto (hell oder dunkel), solange es bis an den oberen Rand reicht. SwiftUI kann das nur über eine sichtbare Navigationsleiste;
/// hier gibt es keine. Darum antwortet der oberste View-Controller auf die Frage von iOS nach der Uhrfarbe mit unserem Stand.
/// Klappt das einmal nicht, bleibt es bei der normalen Uhr, mehr passiert nicht.
@MainActor
enum StatusBarTone {
    /// `eigen` = wie iOS sie sonst zeigt, je nach Hell oder Dunkel.
    enum Ton: Sendable { case eigen, hell, dunkel }

    /// Wünsche der sichtbaren Seiten; der jüngste gilt.
    private static var wuensche: [(id: UUID, ton: Ton)] = []
    private static var vorbereitet = Set<ObjectIdentifier>()

    static var ton: Ton { wuensche.last?.ton ?? .eigen }

    static func setze(_ id: UUID, _ ton: Ton) {
        if let i = wuensche.firstIndex(where: { $0.id == id }) { wuensche[i].ton = ton } else { wuensche.append((id: id, ton: ton)) }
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
            switch MainActor.assumeIsolated({ StatusBarTone.ton }) {
            case .hell: return .lightContent
            case .dunkel: return .darkContent
            case .eigen: return alterStil(c, stil)
            }
        }
        let neuesKind: @convention(block) (UIViewController) -> UIViewController? = { c in
            let ton = MainActor.assumeIsolated { StatusBarTone.ton }
            return ton == .eigen ? altesKind(c, kind) : nil
        }
        class_replaceMethod(klasse, stil, imp_implementationWithBlock(neuerStil), method_getTypeEncoding(m1))
        class_replaceMethod(klasse, kind, imp_implementationWithBlock(neuesKind), method_getTypeEncoding(m2))
    }
}

private struct StatusBarToneModifier: ViewModifier {
    let ton: StatusBarTone.Ton
    @State private var id = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { StatusBarTone.setze(id, ton) }
            .onChange(of: ton) { _, neu in StatusBarTone.setze(id, neu) }
            .onDisappear { StatusBarTone.entferne(id) }
            // Ein gerade erst geöffnetes Vollbild kennt iOS beim Erscheinen noch nicht: kurz danach noch einmal.
            // Mit `id`, sonst setzt die alte Aufgabe die Farbe von vorher wieder ein, wenn das Foto erst jetzt da ist.
            .task(id: ton) {
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { return }
                StatusBarTone.setze(id, ton)
            }
    }
}

extension View {
    /// Farbe der Uhr, wenn dahinter ein Foto liegt.
    func statusBarTone(_ ton: StatusBarTone.Ton) -> some View { modifier(StatusBarToneModifier(ton: ton)) }
}
