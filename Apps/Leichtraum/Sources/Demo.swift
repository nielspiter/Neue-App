import UIKit
import PhotoCore

/// Mitgelieferte Beispiele: selbst gerechnete Bilder (keine Kundenfotos) und die passenden Pläne in der Sprache der App.
enum Demo {
    enum Photo: String {
        case wardrobeBefore = "demo-scan"
        case wardrobeAfter = "demo-schrank-nachher"
        case deskBefore = "demo-tisch-vorher"
        case deskAfter = "demo-tisch-nachher"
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

    static func plan(_ name: String) -> DeclutterPlan? {
        json(name).flatMap { try? JSONDecoder().decode(DeclutterPlan.self, from: $0) }
    }
}
