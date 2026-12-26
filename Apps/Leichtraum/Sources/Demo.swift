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

    /// Die Zimmerecke mit geschafftem Boden, für die erste Seite und den Ablauf: überall das aufgeräumte Foto, nur Regal und Stuhl sind noch voll.
    static let floorDone: TidyPhoto? = {
        guard let zones = plan("DemoPlan")?.zones, zones.count > 1, let image = Demo.image(.cornerAfter) else { return nil }
        return TidyPhoto(image: image, open: zones.dropFirst().map(\.kept))
    }()

    static func plan(_ name: String) -> DeclutterPlan? {
        json(name).flatMap { try? JSONDecoder().decode(DeclutterPlan.self, from: $0) }
    }
}
