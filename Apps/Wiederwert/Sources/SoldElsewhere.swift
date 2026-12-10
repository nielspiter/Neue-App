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
    /// WW-0256: Kommt die Vorbelegung nicht aus einer früheren Angabe des Nutzers, ist sie nur ein Vorschlag.
    static func isSuggestion(_ item: ClosetItem) -> Bool { ListingPlatform(rawValue: item.soldPlatformRaw) == nil }

    static func soldPlatform(_ item: ClosetItem) -> ListingPlatform {
        ListingPlatform(rawValue: item.soldPlatformRaw) ?? ListingPlatform(rawValue: item.marketplace) ?? .vinted
    }

    /// Nur die anderen Plattformen: nie die, auf der verkauft wurde.
    static func others(online: [ListingPlatform], soldOn: ListingPlatform) -> [ListingPlatform] {
        ListingPlatform.allCases.filter { online.contains($0) && $0 != soldOn }
    }

    /// WW-0258 (N-2, `openSale` = Vorschau „Nach dem Übergeben“): Verkauft mit „Andere Börse / nicht angeben“ (leere
    /// `soldPlatformRaw`): alle als „noch online“ gewählten Börsen, ohne den Marktplatz des Teils stillschweigend abzuziehen.
    static func others(of item: ClosetItem, openSale: Bool = PreviewFlag.after.isOn) -> [ListingPlatform] {
        if openSale, item.stage.isSold, item.soldPlatformRaw.isEmpty { return platforms(item.onlinePlatformsRaw) }
        return others(online: platforms(item.onlinePlatformsRaw), soldOn: soldPlatform(item))
    }

    /// WW-0075: Plattformen, bei denen das Teil im Einstell-Assistenten als „eingestellt“ abgehakt ist. Nur Börsen mit
    /// eigener Verkaufs-Plattform (Vinted, Kleinanzeigen, eBay; gleiche Kennung laut `Boerse.ID`); willhaben, ricardo
    /// und tutti haben hier keine Zeile und fallen weg.
    static func listedPlatforms(of item: ClosetItem) -> [ListingPlatform] {
        let listed = Set(item.listedBoersen.map(\.rawValue))
        return ListingPlatform.allCases.filter { listed.contains($0.rawValue) }
    }

    /// WW-0075: Vorauswahl „noch online bei …“ im Verkaufs-Blatt: schon gespeicherte Plattformen plus die Häkchen
    /// „eingestellt“, nie die Plattform, auf der verkauft wird. Nichts wird gespeichert, bis der Verkauf bestätigt ist.
    /// WW-0228: dieselbe Schaltung wie die Löschbitte in „Nach dem Übergeben“.
    static var includesHandedOver: Bool { NewFlow.isOn || PreviewFlag.after.isOn }

    static func prefill(of item: ClosetItem, soldOn: ListingPlatform,
                        includeHandedOver: Bool = SoldElsewhere.includesHandedOver) -> [ListingPlatform] {
        others(online: platforms(item.onlinePlatformsRaw) + listedPlatforms(of: item)
               + (includeHandedOver ? handedOverPlatforms(of: item) : []), soldOn: soldOn)
    }

    /// WW-0228: Börsen, an die übergeben (oder dort eingestellt) wurde. Auch sie zum Löschen vorschlagen: Ob die Anzeige
    /// dort steht, weiß die App nicht, und ein vergessenes Inserat führt zum Doppelverkauf.
    static func handedOverPlatforms(of item: ClosetItem) -> [ListingPlatform] {
        let ids = Set(item.listings.filter { $0.status == .handedOver || $0.status == .listed }.map(\.boerse.rawValue))
        return ListingPlatform.allCases.filter { ids.contains($0.rawValue) }
    }

    /// WW-0075: Verkaufs-Plattform umgestellt: die neue fällt aus „noch online“ heraus; die alte kommt wieder hinein,
    /// wenn sie als „eingestellt“ abgehakt ist (sonst ginge das Häkchen beim Umschalten verloren).
    static func switched(online: [ListingPlatform], from old: ListingPlatform, to new: ListingPlatform,
                         listed: [ListingPlatform]) -> [ListingPlatform] {
        var list = online.filter { $0 != new }
        if old != new, listed.contains(old), !list.contains(old) { list.append(old) }
        return others(online: list, soldOn: new)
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
