import SwiftUI
import UIKit
import ObjectiveC

/// Weiße Uhr und Batterie, solange „Heute“ ein Foto bis unter die Statusleiste zeigt. SwiftUI kann die Farbe nur über eine sichtbare
/// Navigationsleiste ändern; „Heute“ hat keine. Darum antwortet der unterste View-Controller auf die Frage von iOS mit unserem Wunsch.
/// Was darüber liegt (Kamera, Bezahlseite), entscheidet weiter selbst. Klappt das einmal nicht, bleibt es bei der normalen Uhr.
@MainActor
enum ClockTone {
    /// Sichtbare Fotos, die eine weiße Uhr brauchen.
    private static var wishes = Set<UUID>()
    private static var prepared = Set<ObjectIdentifier>()

    static var isLight: Bool { !wishes.isEmpty }

    static func set(_ id: UUID, isLight: Bool) {
        // Fotos, die nie hinter der Uhr lagen, ändern nichts.
        guard isLight || wishes.contains(id) else { return }
        if isLight { wishes.insert(id) } else { wishes.remove(id) }
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for window in scene.windows {
                guard let root = window.rootViewController else { continue }
                prepare(root)
                root.setNeedsStatusBarAppearanceUpdate()
            }
        }
    }

    private static func isLight(for controller: UIViewController) -> Bool {
        isLight && controller.presentingViewController == nil
    }

    /// Ergänzt die Klasse des View-Controllers einmal um unsere Antwort; ohne Wunsch gilt weiter ihre eigene.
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
            let isOurs = MainActor.assumeIsolated { ClockTone.isLight(for: controller) }
            return isOurs ? .lightContent : oldStyle(controller, style)
        }
        let newChild: @convention(block) (UIViewController) -> UIViewController? = { controller in
            let isOurs = MainActor.assumeIsolated { ClockTone.isLight(for: controller) }
            return isOurs ? nil : oldChild(controller, child)
        }
        class_replaceMethod(type, style, imp_implementationWithBlock(newStyle), method_getTypeEncoding(styleMethod))
        class_replaceMethod(type, child, imp_implementationWithBlock(newChild), method_getTypeEncoding(childMethod))
    }
}

private struct LightClock: ViewModifier {
    let isOn: Bool
    @State private var id = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { ClockTone.set(id, isLight: isOn) }
            .onChange(of: isOn) { _, new in ClockTone.set(id, isLight: new) }
            .onDisappear { ClockTone.set(id, isLight: false) }
            // Beim Erscheinen kennt iOS den View-Controller manchmal noch nicht: kurz danach noch einmal.
            .task(id: isOn) {
                guard isOn else { return }
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { return }
                ClockTone.set(id, isLight: true)
            }
    }
}

extension View {
    /// Weiße Uhr, solange diese Ansicht zu sehen und `isOn` wahr ist.
    func lightClock(_ isOn: Bool) -> some View { modifier(LightClock(isOn: isOn)) }
}
