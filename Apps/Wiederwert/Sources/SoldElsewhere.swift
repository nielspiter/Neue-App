import Foundation
import SwiftUI

/// DA-Z2-0014 (Lücke L9): Beim Eintragen des Verkaufs die ANDEREN Plattformen nennen, auf denen das Teil noch online ist,
/// und je Plattform „dort gelöscht“ abhaken. Die App löscht nichts selbst und meldet sich nirgends an: „dort löschen“
/// öffnet nur die feste Seite der Plattform (`ListingPlatform.sellURL`), ohne Daten in der Adresse. Alles nur lokal.
enum SoldElsewhere {
    /// Kennungen aus dem gespeicherten Text, in fester Reihenfolge (`ListingPlatform.allCases`), ohne Doppelte und Unbekanntes.
    static func platforms(_ raw: String) -> [ListingPlatform] {
        let ids = Set(raw.split(separator: ",").map(String.init))
        return ListingPlatform.allCases.filter { ids.contains($0.rawValue) }
    }

    static func raw(_ platforms: [ListingPlatform]) -> String {
        ListingPlatform.allCases.filter { platforms.contains($0) }.map(\.rawValue).joined(separator: ",")
    }

    /// Plattform, auf der verkauft wurde: die gewählte, sonst der Marktplatz des Teils.
    static func soldPlatform(_ item: ClosetItem) -> ListingPlatform {
        ListingPlatform(rawValue: item.soldPlatformRaw) ?? ListingPlatform(rawValue: item.marketplace) ?? .vinted
    }

    /// Nur die anderen Plattformen: nie die, auf der verkauft wurde.
    static func others(online: [ListingPlatform], soldOn: ListingPlatform) -> [ListingPlatform] {
        ListingPlatform.allCases.filter { online.contains($0) && $0 != soldOn }
    }

    static func others(of item: ClosetItem) -> [ListingPlatform] {
        others(online: platforms(item.onlinePlatformsRaw), soldOn: soldPlatform(item))
    }

    /// Schaltet eine Plattform in der Liste ein oder aus.
    static func toggled(_ raw: String, _ platform: ListingPlatform) -> String {
        var list = platforms(raw)
        if let index = list.firstIndex(of: platform) { list.remove(at: index) } else { list.append(platform) }
        return Self.raw(list)
    }

    static func isRemoved(_ platform: ListingPlatform, of item: ClosetItem) -> Bool {
        platforms(item.removedPlatformsRaw).contains(platform)
    }

    /// WW-0063: Bei Schriftgrößen der Bedienungshilfen stehen Namen und Knöpfe untereinander, Segmente werden zum Menü.
    /// Nur in der neuen Oberfläche (`on`); sonst nie.
    static func stacks(on: Bool, size: DynamicTypeSize) -> Bool { on && size.isAccessibilitySize }

    /// Wie viele der anderen Plattformen noch nicht abgehakt sind.
    static func openCount(of item: ClosetItem) -> Int {
        others(of: item).filter { !isRemoved($0, of: item) }.count
    }
}
