import Foundation
import UIKit
import UniformTypeIdentifiers

// Paket WW-0071 (Einstell-Assistent Etappe 1b): je gewählter Börse eine Seite mit Kopier-Knöpfen in der Reihenfolge des
// Börsen-Formulars (`Boerse.fields`), Auswahlfelder in den Wörtern der Börse (`Boerse.words`). Ein Tipper kopiert und
// öffnet zugleich; danach steht das nächste Feld als großer Knopf bereit. Häkchen „eingestellt“ je Börse am Teil.
// Grundlage: docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md (Teil C.1, D.2) und
// docs/branche/zugang2/Wiederwert-gesamtvergleich.md (Abschnitt 4 Rang 1, Stufe 1.2, 7.1) auf cznay1.
//
// Ehrlichkeit: Wo `Boerse.words` für ein Feld leer ist (unbelegt), zeigt die Seite den eigenen Text von Wiederwert
// unverändert (`BoerseValueSource.appText`) und erfindet kein Börsen-Wort. Datenschutz: Nichts wird übertragen. Kopiert
// wird nur in die Zwischenablage dieses Geräts (`localOnly`, kein Handoff auf andere Geräte), mit Ablaufzeit
// (`BoerseClipboard.lifetime`). Kein Server, keine Anmeldung bei Börsen, keine Passwörter. Nur mit `NewSurface.isOn`.

/// Woher ein gezeigter Wert stammt.
enum BoerseValueSource: Equatable {
    /// Wort der Börse aus `Boerse.words`, belegt (nicht in `Boerse.unverified`): „genau dieses Wort antippen“.
    case boerseWord
    /// Wort der Börse, aber noch nicht belegt (`Boerse.unverified`: Zustands-, Versand- oder Preiswörter) oder ein
    /// Kategorie-Vorschlag (WW-0011, laut `PlatformCategory` nicht geprüft): „heißt voraussichtlich so, bitte vergleichen“.
    case boerseWordUnverified
    /// Eigener Text von Wiederwert. Für Auswahlfelder heißt das: Das Wort der Börse ist unbelegt (Boerse.swift leer).
    case appText
    /// WW-0116: Kategorie-Vorschlag der KI aus der Fassung je Börse, unbelegt: „Vorschlag der KI, bitte prüfen“.
    case aiSuggestion
}

/// Eine Zeile der Assistenten-Seite, in der Reihenfolge des Formulars der Börse.
struct BoerseStep: Equatable, Identifiable {
    let field: BoerseField
    /// Was gezeigt und (bei `copies`) kopiert wird.
    let value: String
    let source: BoerseValueSource
    /// `true`: Der Wert kommt per Knopf in die Zwischenablage (Textfelder). `false`: Bei der Börse dasselbe Wort antippen.
    let copies: Bool

    var id: String { field.rawValue }
}

/// Was die Seite über ein Teil wissen muss, ohne Oberfläche und ohne Speicher (damit ein Test es ohne Datenbank prüft).
struct BoerseItemFacts: Equatable {
    /// Titel des Inserats (Belegregel und Längengrenze wie bei der Übergabe).
    var title: String
    /// Inseratstext mit Zustand, Mängeln und (falls eingetragen) Maßen, wie bei der Übergabe.
    var description: String
    /// Zustandsstufe der App (`Condition.grade`) und ihr Text in Wiederwert.
    var conditionGrade: String
    var conditionText: String
    /// Kategoriepfad in den Wörtern der Börse (WW-0011, nur Kleinanzeigen und Vinted); `nil` = selbst wählen.
    var categoryPath: String?
    /// Nur belegte oder bestätigte Marke und Größe; leer = keine Zeile.
    var brand: String = ""
    var size: String = ""
    /// Selbst festgelegter Preis; `nil` = keiner (dann keine Zeile).
    var price: Double?
    var priceKind: PriceKind?
    /// Versand ja/nein aus der Einrichtung (WW-0070); `nil` = nicht beantwortet.
    var ships: Bool?
    /// Gewählte Paketgröße als Text von Wiederwert; `nil` = keine gewählt.
    var parcel: String?
    /// Postleitzahl aus der Einrichtung; leer = keine Zeile.
    var zip: String = ""
    /// WW-0116: `categoryPath` stammt aus dem Vorschlag der KI (kein eigener Pfad von Wiederwert für diese Börse).
    var categoryFromAI: Bool = false
}

extension Boerse {
    /// Die Börse setzt den Titel selbst aus dem Foto (Kleinanzeigen-KI, seit 11/2026 belegt: Gesamtvergleich 7.1 [K5]).
    /// Wiederwert kopiert dort nur die Beschreibung mit Zustand und Maßen (Teil C.1 Nr. 5).
    var setsTitleItself: Bool { id == .kleinanzeigen }

    /// Kennung für Merkzettel der Zwischenablage; bei Vinted, Kleinanzeigen und eBay gleich `Selling.clipboardOwner`.
    func clipboardOwner(itemID: UUID) -> String { itemID.uuidString + "|" + id.rawValue }
}

enum BoerseAssistant {
    /// Textfelder, die kopiert werden. Auswahlfelder (Kategorie, Zustand, Preisart, Versand, Paketgröße) tippt man bei der
    /// Börse an; dafür steht dort das Wort der Börse.
    static let copyFields: Set<BoerseField> = [.title, .description, .brand, .size, .price, .location]

    /// Wird dieses Feld bei dieser Börse kopiert? Alle Textfelder; nur den Titel nicht, wo die Börse ihn selbst setzt
    /// (Kleinanzeigen-KI). Preis und PLZ bleiben dort kopierbar (X-Prüfung PR 299).
    static func copies(_ field: BoerseField, on boerse: Boerse) -> Bool {
        copyFields.contains(field) && !(boerse.setsTitleItself && field == .title)
    }

    /// Quelle eines Börsen-Worts: belegt nur, wenn die Börse die Wortgruppe nicht in `unverified` führt.
    static func wordSource(_ fact: BoerseFact, on boerse: Boerse) -> BoerseValueSource {
        boerse.unverified.contains(fact) ? .boerseWordUnverified : .boerseWord
    }

    /// Alle Zeilen der Seite in der Reihenfolge des Formulars der Börse. Felder ohne Wert entfallen (nichts wird geraten):
    /// Fotos (eigener Schritt, WW-0072), Farbe (wird nicht geprüft), fehlende Marke, Größe, Kategorie, Preis, PLZ.
    static func steps(for boerse: Boerse, facts: BoerseItemFacts) -> [BoerseStep] {
        boerse.fields.compactMap { field in
            guard let shown = shownValue(of: field, boerse: boerse, facts: facts) else { return nil }
            let trimmed = shown.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return nil }
            return BoerseStep(field: field, value: trimmed, source: shown.source, copies: copies(field, on: boerse))
        }
    }

    private static func shownValue(of field: BoerseField, boerse: Boerse,
                                   facts: BoerseItemFacts) -> (text: String, source: BoerseValueSource)? {
        let words = boerse.words
        switch field {
        case .photos, .color:
            return nil
        case .title:
            if boerse.setsTitleItself { return nil }
            return (text: facts.title, source: .appText)
        case .description:
            return (text: facts.description, source: .appText)
        case .category:
            // Kategoriepfade sind laut `PlatformCategory` (Prüfung WW-0016) noch nicht gegen die Börsen geprüft.
            return facts.categoryPath.map { (text: $0, source: facts.categoryFromAI ? .aiSuggestion : BoerseValueSource.boerseWordUnverified) }
        case .brand:
            return (text: facts.brand, source: .appText)
        case .size:
            return (text: facts.size, source: .appText)
        case .condition:
            if let word = words.conditionWord(grade: facts.conditionGrade) {
                return (text: word, source: wordSource(.conditionWords, on: boerse))
            }
            return (text: facts.conditionText, source: .appText)
        case .price:
            guard let price = facts.price, price > 0 else { return nil }
            return (text: priceCopyText(price), source: .appText)
        case .priceKind:
            guard let kind = facts.priceKind else { return nil }
            if let word = words.priceWord(kind) { return (text: word, source: wordSource(.priceWords, on: boerse)) }
            return (text: kind.label, source: .appText)
        case .shipping:
            guard let ships = facts.ships else { return nil }
            if let word = words.shippingWord(ships: ships) { return (text: word, source: wordSource(.shippingWords, on: boerse)) }
            return (text: ships ? T("boerse.setup.ship.yes") : T("boerse.setup.ship.no"), source: .appText)
        case .parcelSize:
            return facts.parcel.map { (text: $0, source: BoerseValueSource.appText) }
        case .location:
            return (text: facts.zip, source: .appText)
        }
    }

    /// Preis fürs Preisfeld der Börse: nur die Zahl, ohne Währung, mit Komma („30“, „12,50“).
    static func priceCopyText(_ price: Double) -> String {
        let cents = Int((price * 100).rounded())
        return cents % 100 == 0 ? "\(cents / 100)" : String(format: "%d,%02d", cents / 100, cents % 100)
    }

    // MARK: Der große Knopf

    /// Was der große Knopf gerade tut.
    enum MainAction: Equatable {
        /// Erstes Feld kopieren und die Börse öffnen.
        case copyAndOpen(BoerseStep)
        /// Weiteres Feld nur kopieren. Die Börse wird nicht erneut über den Einstell-Link geöffnet (sonst droht ein neues,
        /// leeres Formular; vor Start im Gerätetest W-12 prüfen); der Verkäufer wechselt selbst zurück.
        case copyOnly(BoerseStep)
        /// Alle Felder kopiert: „Bei <Börse> eingestellt“ abhaken.
        case markListed
        /// Schon als eingestellt abgehakt.
        case done
    }

    static func copySteps(_ steps: [BoerseStep]) -> [BoerseStep] { steps.filter(\.copies) }

    /// `next`: Stelle des nächsten Kopier-Felds (`BoerseProgress.nextIndex`). `listed`: Häkchen „eingestellt“.
    static func mainAction(steps: [BoerseStep], next: Int, listed: Bool) -> MainAction {
        if listed { return .done }
        let copy = copySteps(steps)
        guard next >= 0, next < copy.count else { return .markListed }
        return next == 0 ? .copyAndOpen(copy[next]) : .copyOnly(copy[next])
    }

    /// Beschriftung des großen Knopfs, z. B. „Titel kopieren und Vinted öffnen“.
    static func mainTitle(_ action: MainAction, boerse: Boerse) -> String {
        switch action {
        case .copyAndOpen(let step):
            return T("boerse.assist.copyOpen", copyName(step.field), boerse.name)
        case .copyOnly(let step):
            return T("boerse.assist.copyOnly", copyName(step.field))
        case .markListed:
            return T("boerse.assist.markListed", boerse.name)
        case .done:
            return T("boerse.assist.listed", boerse.name)
        }
    }

    /// Name eines Felds als Zeilenüberschrift.
    static func fieldName(_ field: BoerseField) -> String {
        switch field {
        case .photos: return T("boerse.field.photos")
        case .title: return T("boerse.field.title")
        case .category: return T("boerse.field.category")
        case .description: return T("boerse.field.description")
        case .brand: return T("boerse.field.brand")
        case .size: return T("boerse.field.size")
        case .condition: return T("boerse.field.condition")
        case .color: return T("boerse.field.color")
        case .price: return T("boerse.field.price")
        case .priceKind: return T("boerse.field.priceKind")
        case .shipping: return T("boerse.field.shipping")
        case .parcelSize: return T("boerse.field.parcelSize")
        case .location: return T("boerse.field.location")
        }
    }

    /// Name eines kopierbaren Felds mitten im Satz („Titel kopieren …“, „Copy title …“).
    static func copyName(_ field: BoerseField) -> String {
        switch field {
        case .title: return T("boerse.copyName.title")
        case .description: return T("boerse.copyName.description")
        case .brand: return T("boerse.copyName.brand")
        case .size: return T("boerse.copyName.size")
        case .price: return T("boerse.copyName.price")
        case .location: return T("boerse.copyName.location")
        default: return fieldName(field)
        }
    }

    // MARK: Aus dem Teil

    /// Angaben eines Teils für eine Börse. Vinted, Kleinanzeigen und eBay bekommen genau den Übergabetext
    /// (`Selling.handoverPayload`, mit eigenen Änderungen an diesem Teil). Für Flinkanzeigen, willhaben, Ricardo und tutti gibt es keine
    /// `ListingPlatform`: Dann der neutrale Wiederwert-Text ohne börsenspezifische Zeilen (keine Kategorie, kein Porto
    /// einer deutschen Tabelle, keine Preisart im Text, keine Suchwörter), Titel kurz gehalten (60 Zeichen).
    static func facts(for item: ClosetItem, boerse: Boerse, setup: BoerseSetup, showPrice: Bool, confirmed: Set<String>,
                      edits: [String: String] = [:], editsOwner: UUID? = nil, shipping: ShippingChoice = Selling.shipping,
                      newSurface: Bool = NewSurface.isOn, carrier: String = "", signature: String? = nil,
                      newFlow: Bool = NewFlow.isOn) -> BoerseItemFacts? {
        guard let analysis = item.analysis else { return nil }
        // WW-0255: Im neuen Ablauf geht der eigene (eingegebene oder bestätigte) Preis immer mit; der Schalter
        // „Preisorientierung“ steuert nur die Orientierung der App. Ab Werk unverändert.
        // Prüfung M: Text und Preisart nach derselben Regel, sonst fehlte die Preiszeile bzw. stand „VB“ statt „Festpreis“.
        let priceOn = showPrice || newFlow
        let price = Selling.inseratPrice(of: item, showPrice: priceOn)
        let title: String
        let text: String
        if let platform = boerse.platform {
            guard let payload = Selling.handoverPayload(for: item, platform: platform, showPrice: priceOn, confirmed: confirmed,
                                                        edits: edits, editsOwner: editsOwner, shipping: shipping,
                                                        newSurface: newSurface, carrier: carrier, signature: signature) else { return nil }
            title = payload.title
            text = payload.text
        } else {
            // Neutrale Grundlage: der Text, den Wiederwert für Kleinanzeigen schreibt, ohne deren eigene Zeilen.
            let draft = Selling.listing(analysis, for: .kleinanzeigen, price: price, shipping: shipping, confirmed: confirmed,
                                        parcelLine: nil, priceKind: nil, categoryLine: nil,
                                        titleOverride: newSurface ? StackItemEdit.customTitle(of: item) : nil,
                                        dimensionsLine: newSurface ? ItemDimensions.listingLine(of: item, facts: confirmed) : nil,
                                        signature: signature ?? (newSurface ? ListingSignature.current() : ""),
                                        carrier: newSurface ? carrier : "")
            title = draft.title
            text = Selling.ensuringFlaws(in: draft.text, analysis: analysis, confirmed: confirmed, newSurface: newSurface)
        }
        // Preisart: die am Teil gewählte; sonst die Antwort aus der Einrichtung (VB ja/nein), aber nur mit eigenem Preis.
        var kind = Selling.inseratPriceKind(of: item, showPrice: priceOn, newSurface: newSurface)
        if kind == nil, price != nil, let negotiable = setup.negotiable { kind = negotiable ? .negotiable : .fixed }
        let parcel = item.shippingSelection.size
        let backing = Selling.backing(analysis, confirmed: confirmed)
        // Kennt die App für diese Börse keinen Pfad, steht dort in Worten, was über das Teil schon bekannt ist: Gefülltes fehlt nirgends.
        let category = BoerseCategory.path(analysis, confirmed: confirmed, platform: boerse.platform, surfaceOn: newSurface)
            ?? (newSurface ? BoerseCategory.words(analysis, confirmed: confirmed, platform: boerse.platform).map { (path: $0, fromAI: false) } : nil)
        return BoerseItemFacts(
            title: title,
            description: text,
            conditionGrade: analysis.condition.grade,
            conditionText: analysis.condition.title,
            categoryPath: category?.path,
            brand: Selling.safeBrand(analysis, confirmed: confirmed),
            size: backing.size ? analysis.item.size : "",
            price: price,
            priceKind: kind,
            ships: parcel == .pickup ? false : setup.ships,
            parcel: parcel == .unset || parcel == .pickup ? nil : parcel.title,
            zip: setup.zip,
            categoryFromAI: category?.fromAI ?? false)
    }
}

/// WW-0116 (Soll Fassung 3: „Jede Börse bekommt ihre passende Fassung (… Kategorie)“): Kategorie je Börse. Zuerst der
/// eigene Pfad von Wiederwert (`PlatformCategory`, Kleinanzeigen und Vinted); für andere Börsen (heute eBay) der Vorschlag
/// der KI aus der Fassung für diese Börse (`ListingVariant.category`), nur mit neuer Oberfläche und immer als „Vorschlag der KI, bitte
/// prüfen“ gekennzeichnet. Nie still übernommen: Die Kategorie wählt der Verkäufer bei der Börse selbst.
enum BoerseCategory {
    /// „Damen, Jeans“ für Börsen ohne eigenen Pfad, sobald Art und Bereich bekannt sind.
    static func words(_ analysis: ResaleAnalysis, confirmed: Set<String>, platform: ListingPlatform?) -> String? {
        if let platform, PlatformCategory.supports(platform) { return nil }
        guard let kind = PlatformCategory.kind(analysis, confirmed: confirmed),
              let audience = PlatformCategory.audience(analysis, confirmed: confirmed) else { return nil }
        return MissingFlow.categoryText(kind, audience)
    }

    static func path(_ analysis: ResaleAnalysis, confirmed: Set<String>, platform: ListingPlatform?,
                     surfaceOn: Bool) -> (path: String, fromAI: Bool)? {
        guard let platform else { return nil }
        if let own = PlatformCategory.path(analysis, confirmed: confirmed, platform: platform) { return (own, false) }
        // Wo Wiederwert einen eigenen Pfad kennt (Kleinanzeigen, Vinted), heißt „kein Pfad“ bewusst „bitte wählen“ (WW-0011).
        guard surfaceOn, !PlatformCategory.supports(platform), let suggestion = ListingVariants.variant(of: analysis, for: platform)?.category?
            .trimmingCharacters(in: .whitespacesAndNewlines), !suggestion.isEmpty else { return nil }
        return (suggestion, true)
    }
}

// MARK: Häkchen „eingestellt“ je Börse (am Teil gespeichert, bleibt nach Neustart)

enum BoerseListed {
    /// Kennungen aus dem gespeicherten Text, in fester Reihenfolge (`Boerse.ID.allCases`), ohne Doppelte und Unbekanntes.
    static func ids(_ raw: String) -> [Boerse.ID] {
        let set = Set(raw.split(separator: ",").map(String.init))
        return Boerse.ID.allCases.filter { set.contains($0.rawValue) }
    }

    static func raw(_ ids: [Boerse.ID]) -> String {
        Boerse.ID.allCases.filter { ids.contains($0) }.map(\.rawValue).joined(separator: ",")
    }

    /// Setzt oder entfernt das Häkchen einer Börse.
    static func setting(_ raw: String, _ id: Boerse.ID, listed: Bool) -> String {
        var list = ids(raw).filter { $0 != id }
        if listed { list.append(id) }
        return Self.raw(list)
    }
}

extension ClosetItem {
    /// WW-0071: Börsen, bei denen das Teil als „eingestellt“ abgehakt ist.
    var listedBoersen: [Boerse.ID] {
        get { BoerseListed.ids(listedBoersenRaw) }
        set { listedBoersenRaw = BoerseListed.raw(newValue) }
    }

    func isListed(on id: Boerse.ID) -> Bool { listedBoersen.contains(id) }
}

// MARK: Zwischenablage nur auf diesem Gerät, mit Ablauf

enum BoerseClipboard {
    /// So lange bleibt ein kopiertes Feld in der Zwischenablage; danach entfernt iOS es von selbst.
    /// 10 Minuten reichen für ein Formular; jeder neue Tipper beginnt die Frist neu.
    static let lifetime: TimeInterval = 10 * 60

    /// Nur dieses Gerät (`localOnly`: keine Übergabe an Mac oder iPad über die „Universelle Zwischenablage“), mit Ablauf.
    static func options(now: Date) -> [UIPasteboard.OptionsKey: Any] {
        [.localOnly: true, .expirationDate: now.addingTimeInterval(lifetime)]
    }

    /// Nur reiner Text, nichts sonst (kein Foto, keine Adresse).
    static func items(_ text: String) -> [[String: Any]] {
        [[UTType.utf8PlainText.identifier: text]]
    }

    /// „Alle Daten löschen“: Liegt in der Zwischenablage noch, was Wiederwert zuletzt selbst kopiert hat (Zählerstand
    /// unverändert), wird sie geleert. Was der Verkäufer inzwischen anderswo kopiert hat, bleibt.
    static func stillOwn(note: ClipboardNote?, changeCount: Int) -> Bool {
        guard let note else { return false }
        return note.changeCount == changeCount
    }

    /// Kopiert ein Feld und merkt sich (nur im Arbeitsspeicher), wem es gehört: So greift die W-12-Regel
    /// (`HandoverClipboard.enter`) auch für Felder aus dem Assistenten.
    @MainActor
    static func copy(_ text: String, owner: String, now: Date = .now) {
        write(text, now: now)
        HandoverClipboard.noteCopied(owner: owner)
    }

    /// WW-0076: Der EINE Weg, Text in die Zwischenablage zu legen (nur dieses Gerät, mit Ablauf, nur reiner Text).
    /// Außerhalb dieser Datei greift kein Code auf `UIPasteboard` zu (Test `WW0076ClipboardSourceTests`).
    /// Wer den Besitzer selbst merkt (`HandoverClipboard.noteCopied`), nimmt diese Funktion; sonst `copy`.
    @MainActor
    static func write(_ text: String, now: Date = .now) {
        UIPasteboard.general.setItems(items(text), options: options(now: now))
    }

    /// Leert die Zwischenablage (W-12 und „Alle Daten löschen“).
    @MainActor
    static func clear() {
        UIPasteboard.general.items = []
    }

    /// Zählerstand der Zwischenablage: ändert sich bei jedem Kopieren; der Inhalt wird dabei nie gelesen.
    @MainActor
    static var changeCount: Int { UIPasteboard.general.changeCount }
}

// MARK: Fortschritt (dauerhaft, mit Ablauf)

/// Wie weit der Verkäufer bei einer Börse ist: das zuletzt mit dem großen Knopf kopierte Feld (als Name, nicht als
/// Position, damit eine geänderte Feldliste nichts verschiebt), je Teil und Börse. Lokal in UserDefaults, verfällt nach
/// 24 Stunden; „Alle Daten löschen“ entfernt alles.
enum BoerseProgress {
    static let key = "wiederwert.boerse.progress"
    static let lifetime: TimeInterval = 24 * 60 * 60

    /// Zuletzt kopiertes Feld, falls jünger als `lifetime`; sonst `nil` (von vorn).
    static func lastCopied(owner: String, now: Date, defaults: UserDefaults = .standard) -> BoerseField? {
        guard let entry = stored(defaults)[owner] else { return nil }
        let parts = entry.split(separator: "|", maxSplits: 1).map(String.init)
        guard parts.count == 2, let time = Double(parts[1]),
              now.timeIntervalSince1970 - time < lifetime, now.timeIntervalSince1970 >= time else { return nil }
        return BoerseField(rawValue: parts[0])
    }

    /// Merkt das zuletzt kopierte Feld (`nil` = von vorn). Abgelaufene Einträge anderer Teile fallen dabei weg.
    static func save(_ field: BoerseField?, owner: String, now: Date, defaults: UserDefaults = .standard) {
        var all = stored(defaults).filter { _, entry in
            guard let time = entry.split(separator: "|").last.flatMap({ Double($0) }) else { return false }
            return now.timeIntervalSince1970 - time < lifetime
        }
        all[owner] = field.map { "\($0.rawValue)|\(now.timeIntervalSince1970)" }
        defaults.set(all, forKey: key)
    }

    static func reset(defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }

    /// Stelle des nächsten Kopier-Felds: das erste nach `lastCopied` in der Formular-Reihenfolge `order`.
    static func nextIndex(copySteps: [BoerseStep], lastCopied: BoerseField?, order: [BoerseField]) -> Int {
        guard let lastCopied, let position = order.firstIndex(of: lastCopied) else { return 0 }
        return copySteps.firstIndex { (order.firstIndex(of: $0.field) ?? -1) > position } ?? copySteps.count
    }

    private static func stored(_ defaults: UserDefaults) -> [String: String] {
        defaults.dictionary(forKey: key) as? [String: String] ?? [:]
    }
}

// MARK: Fotos vor dem Öffnen der Börse vorbereiten (WW-0073, verdrahtet mit WW-0072)

/// Wird aufgerufen, bevor der Assistent die Börse zum ersten Mal öffnet (erster großer Knopf), damit die Fotos des Teils
/// schon als neueste Bilder in der Mediathek liegen (ganz oben in der Bildauswahl der Börsen-App). Ablauf und Regeln
/// (nur „hinzufügen“, nichts doppelt innerhalb von 10 Minuten) stehen in `PhotoPrep`. Die Börse öffnet in jedem Fall weiter;
/// bei `.noAccess` und `.failed` zeigt die Seite einen ruhigen Hinweis. Nur mit `NewSurface.isOn` (sonst `.skipped`).
@MainActor
enum BoersePhotoHook {
    /// Legt das Übergabefoto des Teils zuerst, danach die weiteren Aufnahme-Fotos (`more`, falls vorhanden) ab.
    static func prepare(item: ClosetItem, more: [Data] = [], now: Date = Date(), library: PhotoLibrary = PhotosLibrary(),
                        defaults: UserDefaults = .standard, surfaceOn: Bool = NewSurface.isOn) async -> PhotoPrep.Outcome {
        await PhotoPrep.preparePhotos(for: item, more: more, now: now, library: library, defaults: defaults, surfaceOn: surfaceOn)
    }

    /// Weitere Fotos einer Aufnahme (`ScanResult.images`, das erste ist das Hauptfoto) als Daten. Das Hauptfoto kommt nicht
    /// noch einmal dazu: Es steht schon als Übergabefoto des Teils vorn (`ClosetItem.handoverPhoto`).
    static func moreData(from images: [UIImage]) -> [Data] {
        images.dropFirst().compactMap { $0.jpegData(compressionQuality: 0.9) }
    }
}

// MARK: Karte auf der Ergebnisseite (WW-0074)

/// Wann die Karte „Bei den Börsen einstellen“ auf der Ergebnisseite direkt nach dem Foto steht: nur mit der neuen Oberfläche,
/// bei einer verwertbaren Auswertung, sobald das Teil gespeichert ist und solange es nicht verkauft ist.
enum BoerseResultCard {
    static func shows(surfaceOn: Bool, usable: Bool, saved: Bool, stage: SaleStage?) -> Bool {
        guard surfaceOn, usable, saved, let stage else { return false }
        return stage < .sold
    }

    /// Weitere Fotos der Aufnahme für die Mediathek (ohne das Hauptfoto, das als Übergabefoto des Teils vorn liegt).
    @MainActor
    static func extraPhotos(from images: [UIImage], surfaceOn: Bool) -> [Data] {
        surfaceOn ? BoersePhotoHook.moreData(from: images) : []
    }
}

// MARK: Börse öffnen (App, sonst Safari)

extension PlatformOpening {
    /// Zuerst nur die App der Börse (universeller Link `appLink`), sonst dieselbe Adresse in Safari, zuletzt die Startseite.
    /// Nur feste Adressen aus `Boerse`, nie Daten des Verkäufers. `opener(url, nurApp)`.
    static func open(boerse: Boerse, opener: (URL, Bool) async -> Bool) async -> PlatformOpening {
        if await opener(boerse.appLink, true) { return .app }
        if await opener(boerse.appLink, false) { return .web }
        if boerse.webLink != boerse.appLink, await opener(boerse.webLink, false) { return .web }
        return .failed
    }

    @MainActor
    static func openOnDevice(boerse: Boerse) async -> PlatformOpening {
        await open(boerse: boerse) { url, appOnly in
            // Nur feste Adressen aus `Boerse.appLink` und `Boerse.webLink`, nie Daten des Verkäufers.
            await UIApplication.shared.open(url, options: appOnly ? [.universalLinksOnly: true] : [:])
        }
    }
}
