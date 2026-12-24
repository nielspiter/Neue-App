import SwiftUI
import UIKit

/// Querformat gibt es nur, solange Noten offen sind (Üben, Notenblatt); alles andere bleibt hochkant. Die Info.plist nennt darum nur
/// Hochformat, und diese Stelle erlaubt mehr.
final class PultDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        Drehung.rule.mask
    }
}

/// Welche Lagen gerade gelten. Reine Rechnung, damit sie prüfbar ist.
struct TurnRule: Equatable {
    private enum Wish: Equatable {
        /// Die Seite folgt dem iPhone.
        case none
        /// Angetippt: Es bleibt quer, auch mit Ausrichtungssperre. `seen`: Das iPhone lag seither wirklich quer.
        case landscape(seen: Bool)
        case portrait
    }

    private(set) var isOpen = false
    private var wish = Wish.none

    var mask: UIInterfaceOrientationMask {
        guard isOpen else { return .portrait }
        switch wish {
        case .none: return [.portrait, .landscape]
        case .landscape: return .landscape
        case .portrait: return .portrait
        }
    }

    mutating func open(_ on: Bool) {
        guard on != isOpen else { return }
        isOpen = on
        wish = .none
    }

    mutating func tapped(landscape: Bool) {
        guard isOpen else { return }
        wish = landscape ? .landscape(seen: false) : .portrait
    }

    /// Wer das iPhone danach selbst dreht, bekommt wieder die Lage des iPhones. Flach auf dem Tisch zählt nicht.
    mutating func device(_ orientation: UIDeviceOrientation) {
        switch (wish, orientation) {
        case (.landscape, .landscapeLeft), (.landscape, .landscapeRight): wish = .landscape(seen: true)
        case (.landscape(seen: true), .portrait), (.portrait, .portrait): wish = .none
        default: break
        }
    }
}

@MainActor
enum Drehung {
    private(set) static var rule = TurnRule()
    private static var observer: NSObjectProtocol?

    /// Seite mit Noten offen (`true`) oder zu, auch solange ein Blatt darüberliegt.
    static func open(_ on: Bool) {
        guard on != rule.isOpen else { return }
        rule.open(on)
        if on, observer == nil {
            UIDevice.current.beginGeneratingDeviceOrientationNotifications()
            observer = NotificationCenter.default.addObserver(forName: UIDevice.orientationDidChangeNotification, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated {
                    rule.device(UIDevice.current.orientation)
                    refresh()
                }
            }
        } else if !on, let old = observer {
            NotificationCenter.default.removeObserver(old)
            observer = nil
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
        }
        refresh()
        if !on { request(.portrait) }
    }

    /// Per Tippen, auch bei eingeschalteter Ausrichtungssperre.
    static func turn(landscape: Bool) {
        rule.tapped(landscape: landscape)
        refresh()
        request(landscape ? .landscapeRight : .portrait)
    }

    private static var scene: UIWindowScene? {
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first { $0.activationState != .background }
    }

    private static func refresh() {
        var top = scene?.keyWindow?.rootViewController
        while let next = top?.presentedViewController { top = next }
        top?.setNeedsUpdateOfSupportedInterfaceOrientations()
    }

    private static func request(_ mask: UIInterfaceOrientationMask) {
        scene?.requestGeometryUpdate(.iOS(interfaceOrientations: mask)) { _ in }
    }
}
