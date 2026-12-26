import UIKit
import PhotoCore

/// Mitgelieferte Beispiele: mit KI erzeugte Beispielbilder (keine Kundenfotos) und die passenden Pläne in der Sprache der App.
enum Demo {
    enum Photo: String {
        case cornerBefore = "demo-scan"
        case cornerAfter = "demo-ecke-nachher"
        case drawerBefore = "demo-schublade-vorher"
        case drawerAfter = "demo-schublade-nachher"
    }

    static func data(_ photo: Photo) -> Data? {
        Bundle.main.url(forResource: photo.rawValue, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    static func image(_ photo: Photo) -> UIImage? { PhotoStore.image(data(photo)) }

    /// „DemoPlan“ gibt es deutsch, „DemoPlan-en“ englisch.
    static func json(_ name: String) -> Data? {
        let language = Bundle.main.preferredLocalizations.first ?? "de"
        let url = Bundle.main.url(forResource: "\(name)-\(language)", withExtension: "json")
            ?? Bundle.main.url(forResource: name, withExtension: "json")
        return url.flatMap { try? Data(contentsOf: $0) }
    }

    /// Der Boden der Zimmerecke: Er verblasst auf der ersten Seite.
    static let floor: Zone? = plan("DemoPlan")?.zones.first

    static func plan(_ name: String) -> DeclutterPlan? {
        json(name).flatMap { try? JSONDecoder().decode(DeclutterPlan.self, from: $0) }
    }
}
