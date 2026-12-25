import Foundation

/// Eigene Wortlaute für Texte des gemeinsamen Kerns. Die App siezt, der Kern duzt: Im Deutschen werden darum alle
/// Kern-Texte ersetzt, die in dieser App vorkommen. Auf der Bezahlseite steht in jeder Sprache alles genau einmal.
enum CoreWording {
    static func texts(for language: String) -> [String: String] {
        // Erster Abbuchungstag und Verlängerung stehen am Kaufknopf, die Kündigung in der Zeile darüber.
        var texts = [
            "paywall.calm.charge": T("core.trial.open"),
            "paywall.fine.plain": T("core.fine.plain"),
            "paywall.fine.trialDate": T("core.fine.trial")
        ]
        if language == "de" { texts.merge(formal) { _, own in own } }
        return texts
    }

    static let formal: [String: String] = [
        "capture.denied": "Für Fotos braucht die App Zugriff auf die Kamera. Sie können ihn in den Einstellungen erlauben oder ein Bild aus Ihrer Mediathek wählen.",
        "capture.unavailable": "Keine Kamera verfügbar. Wählen Sie unten links ein Foto aus Ihrer Mediathek.",
        "error.server": "Der Dienst ist gerade gestört. Das liegt nicht an Ihnen, bitte versuchen Sie es gleich noch einmal.",
        "error.consentMissing": "Ohne Ihre Zustimmung wird kein Foto verschickt. Stimmen Sie der Auswertung zu, dann geht es weiter.",
        "error.offline": "Keine Internetverbindung. Bitte prüfen Sie WLAN oder mobile Daten und versuchen Sie es erneut.",
        "error.unreadable": "Das Ergebnis war nicht lesbar. Bitte versuchen Sie es erneut oder machen Sie ein neues Foto.",
        "error.paused": "Die Auswertung macht gerade eine kurze Pause, weil wir etwas verbessern. Bitte versuchen Sie es später noch einmal. Dieser Versuch zählt nicht.",
        "capture.loadFailed": "Dieses Foto konnte nicht geladen werden. Bitte wählen Sie ein anderes.",
        "quality.dark.tip": "Gehen Sie näher ans Fenster oder schalten Sie oben rechts den Blitz ein. Dann erkennt die Auswertung deutlich mehr.",
        "quality.blurry.tip": "Halten Sie das iPhone ruhig, tippen Sie zum Scharfstellen auf das Motiv und gehen Sie etwas näher heran.",
        "paywall.unavailable": "Die Abos konnten gerade nicht geladen werden. Bitte prüfen Sie Ihre Internetverbindung.",
        "paywall.trialNote": "Wir erinnern Sie an Tag %d per Mitteilung, bevor der Gratis-Test endet.",
        "paywall.trialNote.ask": "Wenn Sie Mitteilungen erlauben, erinnern wir Sie an Tag %d, bevor der Gratis-Test endet.",
        "trial.notification": "Ihr Gratis-Test endet bald. Wenn Sie nicht weitermachen möchten, kündigen Sie spätestens 24 Stunden vor dem Ende: iPhone-Einstellungen, Ihr Name, Abonnements.",
        "settings.delete.message": "Räume, Fortschritt und Einstellungen werden von diesem iPhone gelöscht. Ihr Abo bleibt bestehen.",
        "settings.cancel.help": "Kündigen geht jederzeit direkt bei Apple. Der Knopf öffnet die richtige Seite. Anderer Weg: iPhone-Einstellungen, Ihr Name, Abonnements. Nach dem Kündigen bleibt Premium bis zum Ende des bezahlten Zeitraums.",
        "settings.cancel.helpFree": "Sie haben gerade kein Abo, es wird nichts abgebucht. Abos schließen und kündigen Sie immer direkt bei Apple: iPhone-Einstellungen, Ihr Name, Abonnements.",
        "settings.consent.none": "Keine Zustimmung zur Auswertung durch %@. Vor dem nächsten Foto werden Sie gefragt.",
        "onboarding.price.free": "Gratis-Vorschläge zum Start: %d. Den Preis für Premium sehen Sie, bevor irgendetwas abgebucht wird.",
        "correction.footer": "Tragen Sie ein, was Sie besser wissen. Danach wird dasselbe Foto mit Ihren Angaben neu ausgewertet. Das kostet keine weitere Auswertung.",
        "consent.title": "Kurz vorab: So wird Ihr Foto ausgewertet",
        "consent.send.title": "Ihr Foto geht an den KI-Dienst %@",
        "consent.local.title": "Ergebnisse bleiben auf Ihrem iPhone",
        "consent.control.title": "Sie entscheiden",
        "consent.control.detail": "Sie können Ihre Zustimmung jederzeit im Profil zurücknehmen.",
        "consent.fine": "Ohne Ihre Zustimmung wird kein Foto übertragen.",
        "consent.keep.detail": "Wir speichern Ihr Foto nicht. Der KI-Dienst nutzt Anfragen nach seinen Bedingungen nicht zum Training und kann sie kurz vorhalten, um Missbrauch zu erkennen.",
        "consent.what.title": "Gesendet wird Ihr Foto",
        "consent.who.lead": "Wir speichern Ihr Foto nicht. %@ kann Anfragen kurz vorhalten, um Missbrauch zu erkennen.",
        "consent.stays.title": "Auf Ihrem iPhone bleiben Ergebnisse und Verlauf",
        "consent.stays.lead": "Ohne Konto. Ihre Zustimmung nehmen Sie jederzeit im Profil zurück.",
        "consent.details.text": "Mitgeschickt wird nur, was die Auswertung braucht, zum Beispiel Ihre Angaben zum Foto. Die Übertragung dient allein der Auswertung; nach den Bedingungen des Dienstes werden Anfragen nicht zum Training der KI genutzt. Wie lange der Dienst Anfragen vorhält, steht in seinem Datenschutz."
    ]
}
