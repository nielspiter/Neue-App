import Foundation
import PhotoCore

// GP-0345 (Bündel 4 „Erste fünf Minuten“, Papier teil2/erste-fuenf-minuten.md): reine Regeln für den Weg vom ersten
// Öffnen bis zur ersten Mahlzeit, ohne Ansicht, damit Tests sie prüfen. Der Kern bleibt unverändert; Altersgrenze,
// Essstörungs-Frage und Zustimmung zur KI-Auswertung bleiben genau so und an derselben Stelle.

/// K1: Nach dem Teststart (oder Kauf) schließt sich das Premium-Blatt selbst, zeigt vorher kurz eine ruhige Bestätigung
/// und öffnet danach die Kamera, wenn das Blatt für die Foto-Schätzung offen war und eine Schätzung starten darf.
enum Z2TrialStart {
    /// So lange steht die Bestätigung im Blatt, bevor es sich schließt (Sekunden). Schließen geht jederzeit von Hand.
    static let closeDelay: Double = 2.0

    static var closeDelayNanoseconds: UInt64 { UInt64((closeDelay * 1_000_000_000).rounded()) }

    /// Blatt schließen? Nur wenn Zugang da ist und gerade ein Premium-Blatt offen ist.
    static func closesSheet(hasAccess: Bool, open: PremiumFeature?) -> Bool { hasAccess && open != nil }

    /// Nach dem Schließen die Kamera öffnen? Nur nach dem Blatt der Foto-Schätzung und nur, wenn eine Schätzung jetzt
    /// starten darf (sonst bleibt alles wie bisher, z. B. bei erreichter Tagesgrenze).
    static func opensCamera(after feature: PremiumFeature?, start: EstimateStart) -> Bool {
        feature == .photoEstimate && start == .allowed
    }

    /// Ruhige Bestätigung ohne Druck und ohne Versprechen: im Test „Dein Test läuft“, sonst „Premium ist aktiv“.
    static func confirmation(inTrial: Bool) -> String {
        inTrial ? T("gp345.access.trial") : T("gp345.access.premium")
    }
}

/// K3: Das zweite Willkommen im Fragebogen (Beispiel-Foto und Datenschutz-Satz) entfällt in Stufe 2, weil „Willkommen“
/// (`S-START`) beides schon zeigt. Die Seite bleibt in der Liste (Kennung „welcome“), nur unsichtbar.
///
/// Sicherheit: Der Kern merkt sich die Seite als Zahl (`core.onboarding.index`). Wer den Fragebogen vor dem Update
/// begonnen hat, behielte sonst eine um eins verschobene Zahl und könnte die Geburtsjahr-Seite (Altersgrenze)
/// überspringen. Darum wird einmal festgehalten, ob die Seite ausgeblendet wird: nur wenn der Fragebogen noch bei der
/// ersten Seite steht. Bildschirmfotos mit `-shotQuestion` behalten das Willkommen, damit ihre Seitenzahlen stimmen.
enum Z2StartWelcome {
    static let decisionKey = "gp.start.secondWelcomeHidden"
    /// Ablage des Kerns: bei welcher Frage der Fragebogen steht (nur gelesen).
    static let coreIndexKey = "core.onboarding.index"
    static let shotQuestionKey = "shotQuestion"

    /// Reine Regel: in Stufe 2 ausblenden, wenn so entschieden oder (noch nicht entschieden) der Fragebogen am Anfang steht.
    static func hides(stage2: Bool, decided: Bool?, savedIndex: Int, screenshotQuestion: Int) -> Bool {
        guard stage2, screenshotQuestion == 0 else { return false }
        return decided ?? (savedIndex == 0)
    }

    /// Wird die Entscheidung jetzt gespeichert? Nur einmal, nur in Stufe 2 und nie bei Bildschirmfotos.
    static func storesDecision(stage2: Bool, decided: Bool?, screenshotQuestion: Int) -> Bool {
        stage2 && decided == nil && screenshotQuestion == 0
    }

    static func hidesNow(defaults: UserDefaults = .standard) -> Bool {
        let stage2: Bool = Z2StartExtras.isActive(defaults: defaults)
        let shot: Int = defaults.integer(forKey: shotQuestionKey)
        let decided: Bool? = defaults.object(forKey: decisionKey) as? Bool
        let hide: Bool = hides(stage2: stage2, decided: decided, savedIndex: defaults.integer(forKey: coreIndexKey),
                               screenshotQuestion: shot)
        if storesDecision(stage2: stage2, decided: decided, screenshotQuestion: shot) {
            defaults.set(hide, forKey: decisionKey)
        }
        return hide
    }

    /// Dieselbe Seite mit zusätzlicher Bedingung „nicht ausgeblendet“. Titel, Art und Fußzeile bleiben unverändert.
    static func page(_ base: OnboardingQuestion,
                     hidden: @escaping () -> Bool = { Z2StartWelcome.hidesNow() }) -> OnboardingQuestion {
        OnboardingQuestion(id: base.id, title: base.title, subtitle: base.subtitle, kind: base.kind,
                           isSkippable: base.isSkippable,
                           isVisible: { answers in base.isVisible(answers) && !hidden() })
    }
}

/// Erste gebuchte Mahlzeit: Beleg bleibt länger stehen, und ein neues Abzeichen erscheint erst, wenn die Vollbild-Seite
/// zu ist (sonst läuft seine Anzeigezeit unsichtbar darunter ab).
enum Z2FirstMeal {
    /// Mindestens drei Sekunden für den Beleg der ersten Mahlzeit.
    static let firstReceiptSeconds: Double = 4.0
    static let receiptSeconds: Double = 1.4
    static let celebrateSeconds: Double = 2.2

    static func closeDelay(firstMeal: Bool, celebrate: Bool) -> Double {
        if firstMeal { return max(firstReceiptSeconds, celebrate ? celebrateSeconds : receiptSeconds) }
        return celebrate ? celebrateSeconds : receiptSeconds
    }

    static func closeDelayNanoseconds(firstMeal: Bool, celebrate: Bool) -> UInt64 {
        UInt64((closeDelay(firstMeal: firstMeal, celebrate: celebrate) * 1_000_000_000).rounded())
    }

    /// Abzeichen zurückhalten, solange eine Vollbild-Seite (Kamera oder Ergebnis) offen ist.
    static func holdsBadge(coverOpen: Bool) -> Bool { coverOpen }
}

/// Karte „Neu: dein Sollbereich“ erklärt Bestandsnutzern die geänderte Regel. Wer seinen ersten Plan gerade erst bekommt,
/// kannte die alte Regel nie: Für ihn gilt die Karte als gesehen. Bestandsnutzer (Plan schon da) sehen sie weiter.
enum Z2StartDone {
    static func marksRangeIntroSeen(hadPlan: Bool) -> Bool { !hadPlan }

    static func applyRangeIntro(hadPlan: Bool, defaults: UserDefaults = .standard) {
        guard marksRangeIntroSeen(hadPlan: hadPlan) else { return }
        defaults.set(true, forKey: Z2RangeIntro.seenKey)
    }
}
