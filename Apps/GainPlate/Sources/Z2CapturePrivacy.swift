import Foundation
import PhotoCore

/// GP-0201 (MESSLATTE „Belegfotos“ Nr. 2): GainPlates eigener Datenschutz-Satz auf dem Kamera-Bildschirm, statt des
/// allgemeinen Kern-Satzes („… von uns nicht gespeichert“). GainPlate legt das Foto einer Mahlzeit im Tagebuch auf dem
/// iPhone ab; der Satz nennt deshalb nur, was das Datenblatt in `APP.md` sagt: neu gerechnet mit höchstens 1280 Pixeln
/// (Teller) bzw. 2048 Pixeln (Speisekarte, Packungen, Rezept, eigenes Lebensmittel; `sendsFineDetail`), ohne Ort und Kameradaten, über den
/// Vermittler, der nichts speichert, an den KI-Dienst.
enum Z2CapturePrivacy {
    static let plateKey = "gp201.capture.privacy"
    static let fineKey = "gp201.capture.privacy.fine"
    static let keys = [plateKey, fineKey]

    /// Pixelgrenzen laut Datenblatt (`ImagePrep.swift` im Kern: normal 1280, mit `sendsFineDetail` 2048).
    static let platePixels = 1280
    static let finePixels = 2048

    /// GP-0205 (MESSLATTE A17 „überall gleich“, nie „nicht gespeichert“ ohne Zusatz): Der Satz beginnt mit dem
    /// einheitlichen Datenweg-Satz (`GainPrivacy.sentence`), nennt dann die Fakten aus dem Datenblatt und endet wortgleich
    /// mit dem Zusatz der Zustimmung (`kern.consent.who.detail`: wir und der Vermittler speichern nichts, kein Training,
    /// der Dienst kann Anfragen kurz vorhalten).
    static let consentDetailKey = "kern.consent.who.detail"

    /// GP-0375: Kurzfassung unter dem Auslöser. Sie nennt, was hinausgeht (beim Teller auch die Tageswerte), den Vermittler und den
    /// Dienst; der volle Satz (`line`) und alle Einzelheiten (`Z2ConsentGuide`) stehen hinter „Mehr“ und vor der ersten
    /// Zustimmung. Speisekarte, Packungen, Rezept und eigenes Lebensmittel senden keine Tageswerte.
    static let shortPlateKey = "gp375.camera.short"
    static let shortFineKey = "gp375.camera.short.fine"

    static func short(fineDetail: Bool, service: String = AIService.fromInfoPlist().name) -> String {
        T(fineDetail ? shortFineKey : shortPlateKey, service)
    }

    static func line(fineDetail: Bool, service: String = AIService.fromInfoPlist().name) -> String {
        [GainPrivacy.sentence, T(fineDetail ? fineKey : plateKey, service), T(consentDetailKey, service)]
            .joined(separator: " ")
    }
}
