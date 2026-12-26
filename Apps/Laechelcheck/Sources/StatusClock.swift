import SwiftUI
import UIKit
import ObjectiveC

/// Helle Uhr und helle Symbole, solange oben ein dunkles Foto liegt. SwiftUI kann das nur über eine sichtbare Navigationsleiste;
/// hier gibt es keine. Darum antwortet der unterste View-Controller des Fensters auf die Frage von iOS nach der Uhrfarbe mit
/// unserem Stand. Ohne Wunsch gilt seine eigene Antwort. Vollbilder darüber (Kamera, Bezahlseite) entscheiden weiter selbst.
@MainActor
enum StatusClock {
    /// Sichtbare Seiten, die eine helle Uhr brauchen.
    private static var wishes = Set<UUID>()
    private static var prepared = Set<ObjectIdentifier>()

    static func set(_ id: UUID, isLight: Bool) {
        if isLight { wishes.insert(id) } else { wishes.remove(id) }
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for window in scene.windows where window.windowLevel == .normal {
                guard let root = window.rootViewController else { continue }
                prepare(root)
                root.setNeedsStatusBarAppearanceUpdate()
            }
        }
    }

    /// Ergänzt die Klasse des View-Controllers einmal um unsere Antwort.
    private static func prepare(_ controller: UIViewController) {
        guard let type = object_getClass(controller), prepared.insert(ObjectIdentifier(type)).inserted else { return }
        let style = #selector(getter: UIViewController.preferredStatusBarStyle)
        let child = #selector(getter: UIViewController.childForStatusBarStyle)
        guard let styleMethod = class_getInstanceMethod(type, style), let childMethod = class_getInstanceMethod(type, child) else { return }
        typealias Style = @convention(c) (UIViewController, Selector) -> UIStatusBarStyle
        typealias Child = @convention(c) (UIViewController, Selector) -> UIViewController?
        let oldStyle = unsafeBitCast(method_getImplementation(styleMethod), to: Style.self)
        let oldChild = unsafeBitCast(method_getImplementation(childMethod), to: Child.self)
        let newStyle: @convention(block) (UIViewController) -> UIStatusBarStyle = { controller in
            let isLight = MainActor.assumeIsolated { !StatusClock.wishes.isEmpty }
            return isLight ? .lightContent : oldStyle(controller, style)
        }
        let newChild: @convention(block) (UIViewController) -> UIViewController? = { controller in
            let isLight = MainActor.assumeIsolated { !StatusClock.wishes.isEmpty }
            return isLight ? nil : oldChild(controller, child)
        }
        class_replaceMethod(type, style, imp_implementationWithBlock(newStyle), method_getTypeEncoding(styleMethod))
        class_replaceMethod(type, child, imp_implementationWithBlock(newChild), method_getTypeEncoding(childMethod))
    }
}

private struct LightStatusClock: ViewModifier {
    let isLight: Bool
    @State private var id = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { StatusClock.set(id, isLight: isLight) }
            .onChange(of: isLight) { _, new in StatusClock.set(id, isLight: new) }
            .onDisappear { StatusClock.set(id, isLight: false) }
            // Beim Start steht das Fenster beim Erscheinen noch nicht fest: kurz danach noch einmal.
            .task(id: isLight) {
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { return }
                StatusClock.set(id, isLight: isLight)
            }
    }
}

extension View {
    func lightStatusClock(_ isLight: Bool) -> some View { modifier(LightStatusClock(isLight: isLight)) }
}

/// Dunkelt das Foto hinter der hellen Uhr ab: Die Uhr steht links auf dem weißen Blatt, die Symbole rechts auf der Haut.
struct StatusShade: View {
    var body: some View {
        GeometryReader { geo in
            let top = geo.safeAreaInsets.top
            // Läuft lang und weich aus: Auf dem weißen Blatt sähe eine kurze Kante wie ein grauer Balken aus.
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.52), location: 0), .init(color: .black.opacity(0.5), location: 0.3),
                    .init(color: .black.opacity(0.3), location: 0.52), .init(color: .black.opacity(0.1), location: 0.76),
                    .init(color: .clear, location: 1)
                ],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: top + 64)
            .offset(y: -top)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
