import SwiftUI
import UIKit
import ObjectiveC

/// Farbe von Uhr und Batterie. SwiftUI kann sie nur über eine sichtbare Navigationsleiste ändern; das Ergebnis hat keine. Darum antwortet der
/// oberste View-Controller auf die Frage von iOS mit unserem Wunsch. Klappt das einmal nicht, bleibt es bei der normalen Uhr.
@MainActor
enum ClockTone {
    /// `system` = wie iOS sie sonst zeigt, je nach Hell oder Dunkel; `light` = weiß auf einem dunklen Foto, `dark` = schwarz auf einem hellen.
    enum Tone: Sendable { case system, light, dark }

    /// Wünsche der sichtbaren Seiten; der jüngste gilt.
    private static var wishes: [(id: UUID, tone: Tone)] = []
    private static var prepared = Set<ObjectIdentifier>()

    static var current: Tone { wishes.last?.tone ?? .system }

    static func set(_ id: UUID, _ tone: Tone) {
        if let index = wishes.firstIndex(where: { $0.id == id }) { wishes[index].tone = tone } else { wishes.append((id: id, tone: tone)) }
        apply()
    }

    static func remove(_ id: UUID) {
        wishes.removeAll { $0.id == id }
        apply()
    }

    private static func apply() {
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for window in scene.windows {
                var next = window.rootViewController
                while let controller = next {
                    prepare(controller)
                    controller.setNeedsStatusBarAppearanceUpdate()
                    next = controller.presentedViewController
                }
            }
        }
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
            let tone = MainActor.assumeIsolated { ClockTone.current }
            switch tone {
            case .system: return oldStyle(controller, style)
            case .light: return .lightContent
            case .dark: return .darkContent
            }
        }
        let newChild: @convention(block) (UIViewController) -> UIViewController? = { controller in
            let tone = MainActor.assumeIsolated { ClockTone.current }
            return tone == .system ? oldChild(controller, child) : nil
        }
        class_replaceMethod(type, style, imp_implementationWithBlock(newStyle), method_getTypeEncoding(styleMethod))
        class_replaceMethod(type, child, imp_implementationWithBlock(newChild), method_getTypeEncoding(childMethod))
    }
}

private struct ClockToneModifier: ViewModifier {
    let tone: ClockTone.Tone
    @State private var id = UUID()

    func body(content: Content) -> some View {
        content
            .onAppear { ClockTone.set(id, tone) }
            .onChange(of: tone) { _, new in ClockTone.set(id, new) }
            .onDisappear { ClockTone.remove(id) }
            // Beim Erscheinen kennt iOS den View-Controller manchmal noch nicht: kurz danach noch einmal.
            .task(id: tone) {
                try? await Task.sleep(for: .milliseconds(50))
                guard !Task.isCancelled else { return }
                ClockTone.set(id, tone)
            }
    }
}

extension View {
    /// Farbe der Uhr, solange diese Seite zu sehen ist.
    func clockTone(_ tone: ClockTone.Tone) -> some View { modifier(ClockToneModifier(tone: tone)) }
}
