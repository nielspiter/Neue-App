import UIKit
import PhotoCore

/// Schnellaktionen beim langen Drücken aufs App-Symbol (Abgleich Nr. 185): „Mahlzeit fotografieren“,
/// „Anders eintragen“ (Blatt „Eintragen“ mit Suche, Strichcode, eigenen Zahlen) und „Gewicht eintragen“.
/// Sie werden zur Laufzeit gesetzt, damit Schutzfälle gelten; der Wunsch läuft über `ShortcutRouter` wie bei Siri.
@MainActor
enum QuickActions {
    enum Kind: String, CaseIterable {
        case scan = "com.nielspiter.gainplate.scan"
        case log = "com.nielspiter.gainplate.log"
        case weight = "com.nielspiter.gainplate.weight"

        var request: ShortcutRouter.Request {
            switch self {
            case .scan: return .scan
            case .log: return .quickAdd
            case .weight: return .weight
            }
        }
    }

    /// Welche Aktionen gezeigt werden. Bei Essstörung in der Vorgeschichte kein „Gewicht eintragen“ auf dem
    /// Home-Bildschirm (kein Anstoß zum Wiegen, wie beim Raster „Wiegen“); Wiegen in der App bleibt.
    nonisolated static func kinds(plan: GainPlan?) -> [Kind] {
        Protection.offersWeightQuickAction(plan: plan) ? [.scan, .log, .weight] : [.scan, .log]
    }

    static func install(plan: GainPlan?) {
        UIApplication.shared.shortcutItems = kinds(plan: plan).map { kind in
            switch kind {
            case .scan:
                return UIApplicationShortcutItem(type: kind.rawValue, localizedTitle: T("qa.scan"), localizedSubtitle: nil,
                                                 icon: UIApplicationShortcutIcon(systemImageName: "camera"), userInfo: nil)
            case .log:
                return UIApplicationShortcutItem(type: kind.rawValue, localizedTitle: T("qa.log"), localizedSubtitle: T("qa.log.sub"),
                                                 icon: UIApplicationShortcutIcon(systemImageName: "square.and.pencil"), userInfo: nil)
            case .weight:
                return UIApplicationShortcutItem(type: kind.rawValue, localizedTitle: T("qa.weight"), localizedSubtitle: nil,
                                                 icon: UIApplicationShortcutIcon(systemImageName: "scalemass"), userInfo: nil)
            }
        }
    }

    /// Aktion ausführen: nur den Wunsch merken; `RootView` öffnet das Passende.
    @discardableResult
    static func handle(_ item: UIApplicationShortcutItem) -> Bool {
        guard let kind = Kind(rawValue: item.type) else { return false }
        ShortcutRouter.shared.request = kind.request
        return true
    }
}

extension Protection {
    /// Schnellaktion „Gewicht eintragen“ auf dem App-Symbol. Bei Essstörung in der Vorgeschichte nicht.
    static func offersWeightQuickAction(plan: GainPlan?) -> Bool { !Protection(plan: plan).hasEDCaution }
}

/// Nimmt Schnellaktionen beim Kaltstart (über die Szene) und bei laufender App entgegen.
final class GainPlateAppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        if let item = options.shortcutItem {
            MainActor.assumeIsolated { _ = QuickActions.handle(item) }
        }
        let config = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        config.delegateClass = GainPlateSceneDelegate.self
        return config
    }
}

final class GainPlateSceneDelegate: NSObject, UIWindowSceneDelegate {
    func windowScene(_ windowScene: UIWindowScene, performActionFor shortcutItem: UIApplicationShortcutItem,
                     completionHandler: @escaping (Bool) -> Void) {
        let handled = MainActor.assumeIsolated { QuickActions.handle(shortcutItem) }
        completionHandler(handled)
    }
}
