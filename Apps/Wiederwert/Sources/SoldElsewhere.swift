import Foundation
import SwiftUI

/// DA-Z2-0014 (Lücke L9): Beim Eintragen des Verkaufs die ANDEREN Plattformen nennen, auf denen das Teil noch online ist,
/// und je Plattform „dort gelöscht“ abhaken. Die App löscht nichts selbst und meldet sich nirgends an: „dort löschen“
/// öffnet nur die feste Seite der Plattform (`Boerse.ID.sellURL`), ohne Daten in der Adresse. Alles nur lokal.
///
/// N6 (Nachprüfung 22.12.2026): für ALLE Börsen der App (`Boerse.ID`), nicht nur Vinted, Kleinanzeigen und eBay. Sonst zählte ein
/// Verkauf bei willhaben als Vinted, und die vergessene Anzeige dort führte zum Doppelverkauf.
enum SoldElsewhere {
    /// Feste Reihenfolge: zuerst die drei mit eigener Verkaufs-Plattform (wie bisher), dann die übrigen.
    static let all: [Boerse.ID] = {
        let first = ListingPlatform.allCases.compactMap { Boerse.ID(rawValue: $0.rawValue) }
        return first + Boerse.ID.allCases.filter { !first.contains($0) }
    }()

    /// Kennungen aus dem gespeicherten Text, in fester Reihenfolge (`all`), ohne Doppelte und Unbekanntes.
    static func platforms(_ raw: String) -> [Boerse.ID] {
        let ids = Set(raw.split(separator: ",").map(String.init))
        return all.filter { ids.contains($0.rawValue) }
    }

    static func raw(_ platforms: [Boerse.ID]) -> String {
        all.filter { platforms.contains($0) }.map(\.rawValue).joined(separator: ",")
    }

    /// Plattform, auf der verkauft wurde: die gewählte, sonst der Marktplatz des Teils.
    /// WW-0256: Kommt die Vorbelegung nicht aus einer früheren Angabe des Nutzers, ist sie nur ein Vorschlag.
    static func isSuggestion(_ item: ClosetItem) -> Bool { Boerse.ID(rawValue: item.soldPlatformRaw) == nil }

    static func soldPlatform(_ item: ClosetItem) -> Boerse.ID {
        Boerse.ID(rawValue: item.soldPlatformRaw) ?? Boerse.ID(rawValue: item.marketplace) ?? .vinted
    }

    /// Nur die anderen Plattformen: nie die, auf der verkauft wurde.
    static func others(online: [Boerse.ID], soldOn: Boerse.ID) -> [Boerse.ID] {
        all.filter { online.contains($0) && $0 != soldOn }
    }

    /// WW-0258 (N-2, `openSale` = Vorschau „Nach dem Übergeben“): Verkauft mit „Andere Börse / nicht angeben“ (leere
    /// `soldPlatformRaw`): alle als „noch online“ gewählten Börsen, ohne den Marktplatz des Teils stillschweigend abzuziehen.
    static func others(of item: ClosetItem, openSale: Bool = PreviewFlag.after.isOn) -> [Boerse.ID] {
        if openSale, item.stage.isSold, item.soldPlatformRaw.isEmpty { return platforms(item.onlinePlatformsRaw) }
        return others(online: platforms(item.onlinePlatformsRaw), soldOn: soldPlatform(item))
    }

    /// Vorschlag „Verkauft auf“: die Angabe des Nutzers; sonst die Börse, bei der das Teil online ist, sonst die, an die es
    /// übergeben wurde (bei mehreren der Marktplatz des Teils, wenn er dabei ist); erst danach der Marktplatz des Teils.
    static func suggested(for item: ClosetItem) -> Boerse.ID {
        if let known = Boerse.ID(rawValue: item.soldPlatformRaw) { return known }
        let market = Boerse.ID(rawValue: item.marketplace)
        for candidates in [listedPlatforms(of: item), handedOverPlatforms(of: item)] {
            if let market, candidates.contains(market) { return market }
            if let first = candidates.first { return first }
        }
        return soldPlatform(item)
    }

    /// „Noch online auf“ zur Wahl: Börsen mit Anzeige dieses Teils und die aus dem Profil.
    static func offered(for item: ClosetItem, chosen: [Boerse.ID]) -> [Boerse.ID] {
        let used = Set(platforms(item.onlinePlatformsRaw) + listedPlatforms(of: item) + handedOverPlatforms(of: item) + chosen)
        return all.filter { used.contains($0) }
    }

    /// „Verkauft auf“ zur Wahl: erst die Börsen dieses Teils und des Profils und die gewählte, mit „Andere“ alle.
    static func near(_ offered: [Boerse.ID], soldOn: Boerse.ID, all showsAll: Bool) -> [Boerse.ID] {
        all.filter { showsAll || $0 == soldOn || offered.contains($0) }
    }

    /// WW-0075: Börsen, bei denen das Teil im Einstell-Assistenten als „eingestellt“ abgehakt ist.
    static func listedPlatforms(of item: ClosetItem) -> [Boerse.ID] {
        let listed = Set(item.listedBoersen.map(\.rawValue))
        return all.filter { listed.contains($0.rawValue) }
    }

    /// WW-0075: Vorauswahl „noch online bei …“ im Verkaufs-Blatt: schon gespeicherte Plattformen plus die Häkchen
    /// „eingestellt“, nie die Plattform, auf der verkauft wird. Nichts wird gespeichert, bis der Verkauf bestätigt ist.
    /// WW-0228: dieselbe Schaltung wie die Löschbitte in „Nach dem Übergeben“.
    static var includesHandedOver: Bool { NewFlow.isOn || PreviewFlag.after.isOn }

    static func prefill(of item: ClosetItem, soldOn: Boerse.ID,
                        includeHandedOver: Bool = SoldElsewhere.includesHandedOver) -> [Boerse.ID] {
        others(online: platforms(item.onlinePlatformsRaw) + listedPlatforms(of: item)
               + (includeHandedOver ? handedOverPlatforms(of: item) : []), soldOn: soldOn)
    }

    /// WW-0228: Börsen, an die übergeben (oder dort eingestellt) wurde. Auch sie zum Löschen vorschlagen: Ob die Anzeige
    /// dort steht, weiß die App nicht, und ein vergessenes Inserat führt zum Doppelverkauf.
    static func handedOverPlatforms(of item: ClosetItem) -> [Boerse.ID] {
        let ids = Set(item.listings.filter { $0.status == .handedOver || $0.status == .listed }.map(\.boerse.rawValue))
        return all.filter { ids.contains($0.rawValue) }
    }

    /// WW-0075: Verkaufs-Plattform umgestellt: die neue fällt aus „noch online“ heraus; die alte kommt wieder hinein,
    /// wenn sie als „eingestellt“ abgehakt ist (sonst ginge das Häkchen beim Umschalten verloren).
    static func switched(online: [Boerse.ID], from old: Boerse.ID, to new: Boerse.ID,
                         listed: [Boerse.ID]) -> [Boerse.ID] {
        var list = online.filter { $0 != new }
        if old != new, listed.contains(old), !list.contains(old) { list.append(old) }
        return others(online: list, soldOn: new)
    }

    /// Schaltet eine Plattform in der Liste ein oder aus.
    static func toggled(_ raw: String, _ platform: Boerse.ID) -> String {
        var list = platforms(raw)
        if let index = list.firstIndex(of: platform) { list.remove(at: index) } else { list.append(platform) }
        return Self.raw(list)
    }

    static func isRemoved(_ platform: Boerse.ID, of item: ClosetItem) -> Bool {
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

extension Boerse.ID: Identifiable {
    var id: String { rawValue }
    var name: String { Boerse.find(self).name }

    /// Feste Seite der Börse, ohne Daten in der Adresse.
    var sellURL: URL { ListingPlatform(rawValue: rawValue)?.sellURL ?? Boerse.find(self).appLink }
}
