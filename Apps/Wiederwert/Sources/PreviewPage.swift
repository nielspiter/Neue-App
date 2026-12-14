import Foundation
import SwiftUI

/// WW-0211 (Wiederwert-Strang 10.12.; Lehre 9.12. in docs/LEHREN.md auf cznay1): Seite „Vorschau“ im Profil, auf der der
/// Inhaber in einer Test-Fassung neue, noch ausgeschaltete Teile selbst einschalten kann. Zwei Sperren, weil der Belegname
/// allein nicht sicher vor Apples Prüfern schützt:
/// 1. `allowedInSource` – Konstante im Quelltext. **Vor jeder Einreichung auf `false`** (Zeile in `STORE.md`,
///    „Vor dem Einfügen prüfen“; Test `WW0211PreviewPageTests` erinnert daran).
/// 2. Nur in Test-Fassungen: TestFlight-Beleg `sandboxReceipt` (bzw. Debug-Bau).
/// Jeder Punkt ist ab Werk aus; die Seite schaltet nur gespeicherte Werte (z. B. `NewFlow.defaultsKey`).
enum PreviewPage {
    static let allowedInSource = true

    struct Item: Identifiable, Equatable {
        let id: String
        /// Gespeicherter Schalter (UserDefaults).
        let defaultsKey: String
        let titleKey: String
        let noteKey: String
    }

    /// Punkte der Vorschau; weitere kommen dazu, sobald ihre Ansichten stehen.
    static let items: [Item] = [
        Item(id: "newFlow", defaultsKey: NewFlow.defaultsKey, titleKey: "labs.newFlow", noteKey: "labs.newFlow.note"),
        Item(id: "ads", defaultsKey: PreviewFlag.ads.rawValue, titleKey: "labs.ads", noteKey: "labs.ads.note"),
        Item(id: "after", defaultsKey: PreviewFlag.after.rawValue, titleKey: "labs.after", noteKey: "labs.after.note"),
        Item(id: "earnings", defaultsKey: PreviewFlag.earnings.rawValue, titleKey: "labs.earnings", noteKey: "labs.earnings.note"),
    ]

    static var isAvailable: Bool { isAvailable(receipt: Bundle.main.appStoreReceiptURL) }

    static func isAvailable(receipt: URL?, allowed: Bool = PreviewPage.allowedInSource) -> Bool {
        guard allowed else { return false }
        #if DEBUG
        return true
        #else
        return receipt?.lastPathComponent == "sandboxReceipt"
        #endif
    }
}

/// WW-0212: weitere Vorschau-Punkte (ab Werk aus, nur mit der neuen Oberfläche). Eingeschaltet über die Seite „Vorschau“
/// oder Startargument `-<Schlüssel> YES`.
enum PreviewFlag: String, CaseIterable {
    /// „Anzeige je Börse prüfen und ändern“.
    case ads = "newAds"
    /// „Nach dem Übergeben“ (Liste je Börse an der Sache).
    case after = "newAfter"
    /// „Einnahmen neu“ (Rechnung ohne Sparziel; der Ring bleibt).
    case earnings = "newEarnings"

    /// WW-0249 (A8): „Neuer Ablauf“ schaltet „Anzeige je Börse“ mit ein; sonst führten „Anzeigen prüfen“ und „Übergeben“
    /// in die alte Häkchen-Tafel, die kein Prüfen je Börse kennt.
    var isOn: Bool { enabled(defaults: .standard, surfaceOn: NewSurface.isOn) || (self == .ads && NewFlow.isOn) }

    /// Mit „Neuer Ablauf“ gekoppelt (Schalter in der Vorschau an und gesperrt).
    static func adsCoupled(defaults: UserDefaults = .standard, surfaceOn: Bool = NewSurface.isOn) -> Bool {
        NewFlow.enabled(defaults: defaults, surfaceOn: surfaceOn)
    }

    func enabled(defaults: UserDefaults, surfaceOn: Bool) -> Bool { surfaceOn && defaults.bool(forKey: rawValue) }
}

/// WW-0245: Die Vorschau-Schalter wirken sofort. Die Reiter bleiben beim Wechsel bestehen und lesen die Schalter nur beim
/// Neuzeichnen; dieses Merkmal hängt eine Ansicht an die gespeicherten Schalter, sodass jedes Umschalten sie neu zeichnet.
/// Gebrauch: `private let previewWatch = PreviewWatch()` und im `body` zuerst `let _ = previewWatch.signature`.

struct PreviewWatch: DynamicProperty {
    @AppStorage(NewFlow.defaultsKey) private var newFlow = false
    @AppStorage(PreviewFlag.ads.rawValue) private var ads = false
    @AppStorage(PreviewFlag.after.rawValue) private var after = false
    @AppStorage(PreviewFlag.earnings.rawValue) private var earnings = false
    @AppStorage(ProfileOrder.defaultsKey) private var profileOrder = ""  // WW-0248
    @AppStorage(EarningsRing.defaultsKey) private var earningsRing = ""  // WW-0268
    @AppStorage(PhotoChangeReanalyze.defaultsKey) private var photoChange = ""  // WW-0269
    @AppStorage(PriceRecommendation.defaultsKey) private var recommendation = ""  // WW-0270
    // WW-0277: Schalter der Seite „Archiv“ (Video 10.12.).
    @AppStorage(Video12Archive.Item.signatureCard.key) private var archiveSignature = false
    @AppStorage(Video12Archive.Item.checkSections.key) private var archiveSections = false
    @AppStorage(Video12Archive.Item.earningsTab.key) private var archiveEarnings = false
    @AppStorage(Video12Archive.Item.setupOnce.key) private var archiveSetupOnce = false
    @AppStorage(Video12Archive.Item.profileShipping.key) private var archiveShipping = false
    // WW-0277 C12: weitere Schalter der Seite „Archiv“ (Teil-Blatt).
    @AppStorage(Video12Archive.Item.replies.key) private var archiveReplies = false
    @AppStorage(Video12Archive.Item.measures.key) private var archiveMeasures = false
    @AppStorage(Video12Archive.Item.singleSteps.key) private var archiveSingleSteps = false
    @AppStorage(Video12Archive.Item.nextUp.key) private var archiveNextUp = false
    @AppStorage(Video12Archive.Item.boerseChoiceEnd.key) private var archiveChoiceEnd = false
    @AppStorage(Video12Archive.Item.resultHandover.key) private var archiveResultHandover = false
    @AppStorage(Video12Archive.Item.bargainTab.key) private var archiveBargain = false

    var signature: String {
        let flags: [Bool] = [newFlow, ads, after, earnings]
        let archive: [Bool] = [archiveSignature, archiveSections, archiveEarnings, archiveSetupOnce, archiveShipping,
                               archiveReplies, archiveMeasures, archiveSingleSteps, archiveNextUp, archiveChoiceEnd,
                               archiveResultHandover, archiveBargain]
        let choices: [String] = [profileOrder, earningsRing, photoChange, recommendation]
        let bits: (Bool) -> String = { $0 ? "1" : "0" }
        return flags.map(bits).joined() + "|" + choices.joined(separator: "|") + "|" + archive.map(bits).joined()
    }
}
