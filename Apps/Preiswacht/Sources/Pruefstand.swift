import SwiftUI
import UIKit
import PhotoCore

/// Welche Wachen gerade geprüft werden. Die Seiten zeigen solange „Wird geprüft …“.
@MainActor
@Observable
final class Laufend {
    static let shared = Laufend()
    private var zahl: [UUID: Int] = [:]

    func beginnt(_ ids: [UUID]) { for id in ids { zahl[id, default: 0] += 1 } }

    func endet(_ ids: [UUID]) {
        for id in ids {
            let rest = (zahl[id] ?? 1) - 1
            zahl[id] = rest > 0 ? rest : nil
        }
    }

    func laeuft(_ watches: [Watch]) -> Bool { !zahl.isEmpty && watches.contains { zahl[$0.uuid] != nil } }
}

/// Warum die App eine Wache nicht selbst prüft. Dann sieht der Nutzer selbst nach, und die Liste bietet den Ausweg an.
enum Stoerung: Equatable {
    case link, gesperrt, keinPreis, abPreis, ausfuehrung, waehrung

    var grund: String {
        switch self {
        case .link: return T("row.self")
        case .gesperrt: return T("row.blocked")
        case .keinPreis: return T("row.noPrice")
        case .abPreis: return T("row.from")
        case .ausfuehrung: return T("row.variants")
        case .waehrung: return T("row.currency")
        }
    }

    var tat: String {
        switch self {
        case .link: return T("add.pasteLink")
        case .ausfuehrung: return T("variant.choose")
        case .gesperrt, .keinPreis, .abPreis, .waehrung: return T("detail.manual")
        }
    }
}

/// Wann geprüft wird und wann zuletzt. Jeder Satz gilt wörtlich: ohne Plus nur beim Öffnen, mit Plus auch im Hintergrund, ohne Link nie.
struct Pruefstand: Equatable {
    let wann: String
    var zuletzt: String? = nil
    /// Rechts daneben „Plus ansehen“.
    var bietetPlus = false

    static let fehlschlaege: Set<String> = ["network", "blocked", "noPrice"]

    static func hatLink(_ watch: Watch) -> Bool { watch.url != nil }

    /// Ohne Netz ist keine Störung: Die App versucht es beim nächsten Öffnen von selbst wieder. Geht ein Shop, zählt die Wache als geprüft.
    static func stoerung(_ watch: Watch) -> Stoerung? {
        guard hatLink(watch) else { return .link }
        switch watch.befund {
        case "blocked": return .gesperrt
        case "noPrice": return .keinPreis
        case "from": return .abPreis
        case "variants": return .ausfuehrung
        // Lässt sich die Währung umstellen, fragt die Wache danach; das ist dann der Ausweg.
        case "currency": return watch.suggestedCurrency == nil ? .waehrung : nil
        default: return nil
        }
    }

    /// Nur diese Wachen heißen „bewacht“: Die App liest den Preis selbst und kann ihn mit dem Wunschpreis vergleichen.
    static func prueftSelbst(_ watch: Watch) -> Bool { stoerung(watch) == nil && watch.suggestedCurrency == nil }

    /// Alle Shops warten noch auf die Wahl der Ausführung: Bis dahin prüft die App keinen Preis und verspricht es auch nicht.
    static func wartetAufWahl(_ watches: [Watch]) -> Bool {
        let mitLink = watches.filter(hatLink)
        return !mitLink.isEmpty && mitLink.allSatisfy { stoerung($0) == .ausfuehrung }
    }

    /// Der Shop, bei dem als Nächstes die Ausführung zu wählen ist, solange die App deshalb nichts prüft.
    static func offeneWahl(_ watch: Watch) -> ShopLink? {
        stoerung(watch) == .ausfuehrung ? watch.links.first { watch.zustand($0) == "variants" } : nil
    }

    /// Wann zuletzt wirklich ein Preis von einer Shop-Seite gelesen wurde. Daten aus älteren Fassungen kennen nur `lastCheck`.
    static func gelesen(_ watch: Watch) -> Date? {
        if let zeit = watch.links.compactMap(\.readAt).max() { return zeit }
        let alt = watch.links.isEmpty ? hatLink(watch) : watch.links.contains { $0.price != nil }
        return alt && watch.befund.isEmpty ? watch.lastCheck : nil
    }

    /// Bei allen Seiten ging der letzte Versuch schief: wann das war.
    static func gescheitert(_ watches: [Watch]) -> Date? {
        let links = watches.flatMap(\.links)
        guard !links.isEmpty, links.allSatisfy({ fehlschlaege.contains($0.error) }) else { return nil }
        return links.compactMap(\.checkedAt).max()
    }

    static func zeile(_ watches: [Watch], plus: Bool, hintergrund: Bool, laeuft: Bool, now: Date) -> Pruefstand {
        let mitLink = watches.filter(hatLink)
        guard !mitLink.isEmpty else { return Pruefstand(wann: T("check.noLink")) }
        if laeuft { return Pruefstand(wann: T("detail.checking"), bietetPlus: !plus) }
        if wartetAufWahl(watches) { return Pruefstand(wann: T("check.noVariant")) }
        var zuletzt: String?
        if let um = gescheitert(mitLink) {
            zuletzt = T("check.failed", um.stempel(now))
        } else if let um = mitLink.compactMap(gelesen).max() {
            zuletzt = T("check.last", um.stempel(now))
        }
        return Pruefstand(wann: T(plus && hintergrund ? "check.background" : "check.open"), zuletzt: zuletzt, bietetPlus: !plus)
    }

    /// Wurden alle Shops einer Wache zusammen geprüft (höchstens zwei Minuten auseinander), genügt eine Zeit oben.
    /// Shops mit Fehler oder Hinweis sagen das selbst und zählen hier nicht.
    static func gemeinsam(_ watch: Watch) -> Bool {
        let zeiten = watch.links.filter { istGlatt($0, in: watch) }.compactMap(\.checkedAt)
        guard let erste = zeiten.min(), let letzte = zeiten.max() else { return true }
        return letzte.timeIntervalSince(erste) < 120
    }

    /// Der Shop ist einfach nur geprüft, ohne Fehler oder Hinweis.
    static func istGlatt(_ link: ShopLink, in watch: Watch) -> Bool {
        watch.zustand(link).isEmpty && link.inStock != false && link.checkedAt != nil
    }

    /// Darf iOS diese App im Hintergrund prüfen lassen?
    @MainActor static var hintergrundErlaubt: Bool { ShotDemo.isShot || UIApplication.shared.backgroundRefreshStatus == .available }
}

/// Eine je Seite: „Prüft beim Öffnen · zuletzt 9:41“, ohne Plus rechts „Plus ansehen“.
/// Passt es nicht, rückt erst „Plus ansehen“ in eine eigene Zeile, dann „zuletzt …“.
struct Pruefzeile: View {
    let watches: [Watch]
    var stil: Stil = .neben
    var mitPlus = true
    /// Nur wann geprüft wird; die Zeit steht dann je Shop.
    var ohneZeit = false
    @Environment(CoreServices.self) private var core
    @Environment(\.jetzt) private var now
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var hintergrund = Pruefstand.hintergrundErlaubt

    var body: some View {
        var stand = Pruefstand.zeile(watches, plus: core.purchases.hasAccess, hintergrund: hintergrund, laeuft: Laufend.shared.laeuft(watches), now: now)
        if ohneZeit { stand.zuletzt = nil }
        if !mitPlus { stand.bietetPlus = false }
        return anordnung(stand)
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.backgroundRefreshStatusDidChangeNotification)) { _ in
                hintergrund = Pruefstand.hintergrundErlaubt
            }
    }

    @ViewBuilder private func anordnung(_ s: Pruefstand) -> some View {
        if typeSize.isAccessibilitySize {
            einzeln(s, spacing: 0)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    ganz(s)
                    if s.bietetPlus {
                        Spacer(minLength: 0)
                        plus
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    ganz(s)
                    if s.bietetPlus { plus }
                }
                einzeln(s, spacing: 2)
            }
        }
    }

    private func ganz(_ s: Pruefstand) -> some View {
        Text([s.wann, s.zuletzt].compactMap { $0 }.joined(separator: " · ")).schrift(stil).lineLimit(1)
    }

    private func einzeln(_ s: Pruefstand, spacing: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: spacing) {
            Text(s.wann).schrift(stil).fixedSize(horizontal: false, vertical: true)
            if let zuletzt = s.zuletzt { Text(zuletzt).schrift(stil).fixedSize(horizontal: false, vertical: true) }
            if s.bietetPlus { plus }
        }
    }

    private var plus: some View {
        Handlung(title: T("ich.plus"), stil: stil) { Kasse.shared.offen = true }.accessibilityIdentifier("seePlus")
    }
}
