import Foundation

/// Der Kern liefert seine Texte (Bezahlseite, Fragebogen, Gratis-Test) nur auf Deutsch und Englisch. Lapio gibt sie
/// über `AppConfig(texts:)` in allen 8 eigenen Sprachen vor (Schlüssel `core.<kernschlüssel>` in Localizable.strings);
/// dabei heißt das Abo wie überall in Lapio „Plus“. `HausrundeApp` setzt sie bei jedem Sprachwechsel neu.
enum CoreTexts {
    static let keys = [
        "common.back",
        "common.close",
        "common.continue",
        "common.ok",
        "common.retry",
        "period.year",
        "period.month",
        "onboarding.counter",
        "onboarding.skip",
        "onboarding.multiple",
        "onboarding.progress",
        "onboarding.price.nofree",
        "onboarding.price.nofree.trial",
        "paywall.cta.trial",
        "paywall.cta.start",
        "paywall.cta.then",
        "paywall.cta.price",
        "paywall.restore",
        "paywall.terms",
        "paywall.privacy",
        "paywall.unavailable",
        "paywall.error.title",
        "paywall.col.free",
        "paywall.col.premium",
        "paywall.trialNote",
        "paywall.trialNote.ask",
        "paywall.pending.title",
        "paywall.pending.message",
        "paywall.restore.none.title",
        "paywall.restore.none.message",
        "paywall.fine.plain",
        "paywall.fine.trialDate",
        "paywall.fine.sample",
        "paywall.calm.charge",
        "paywall.calm.cancel",
        "trial.today.title",
        "trial.today.detail",
        "trial.reminder.title",
        "trial.reminder.detail",
        "trial.reminder.detail.ask",
        "trial.start.title",
        "trial.start.detail",
        "trial.notification",
    ]

    static var all: [String: String] {
        Dictionary(uniqueKeysWithValues: keys.map { ($0, T("core.\($0)")) })
    }
}
