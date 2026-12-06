import Foundation
import UIKit
import PhotoCore

/// GP-0056 (D226): Fehlerzustände der Stufe 2 (kein Netz, Foto-Auswertung fehlgeschlagen, Strichcode unbekannt).
/// Reine Zuordnung Fehler → Text und nächster Schritt, ohne SwiftUI, damit Tests sie festhalten. Gilt nur, wenn die neue
/// Oberfläche UND Stufe 2 an sind (`isOn`); Stufe 1 und die alte Oberfläche behalten ihre Texte.
enum Z2ErrorKind: String, CaseIterable, Equatable {
    /// Keine Verbindung (Foto-Auswertung oder Strichcode-Suche).
    case offline
    /// Die Foto-Auswertung ist gescheitert (Dienst, Zeitüberschreitung, unlesbar, pausiert …), aber das Netz ist da.
    case photoFailed
    /// Die Datenbank kennt den Strichcode nicht.
    case barcodeUnknown
}

/// Nächster Schritt als Taste. Der erste der Liste ist der betonte.
enum Z2ErrorStep: Equatable {
    /// Dieselbe Sache noch einmal versuchen.
    case retry
    /// Blatt „Eintragen“ öffnen (von Hand, Suche, Strichcode: braucht keine KI).
    case enterOtherWay
    /// Werte vom Etikett lesen (braucht die Kamera).
    case readLabel
    /// Lebensmittel selbst anlegen.
    case createFood
    /// Einen anderen Code scannen.
    case scanAgain
}

enum Z2ErrorStates {
    /// Test-Startargument (`-shotErrorState offline|photo|barcode|barcodeOffline`), nur mit `-shotStage` und ab Werk
    /// wirkungslos: löst einen Fehlerzustand für Bildschirmfotos aus, ohne etwas zu verschicken oder zu speichern.
    static let shotKey = "shotErrorState"

    enum Shot: String, Equatable {
        case offline, photo, barcode, barcodeOffline
    }

    static func shot(defaults: UserDefaults = .standard) -> Shot? {
        guard defaults.string(forKey: "shotStage") != nil,
              let raw = defaults.string(forKey: shotKey) else { return nil }
        return Shot(rawValue: raw)
    }

    /// Fehler der Foto-Auswertung, den die Heute-Karte für das Bildschirmfoto zeigt (`nil` = kein Fehler).
    static func shotPhotoError(defaults: UserDefaults = .standard) -> AnalysisError? {
        switch shot(defaults: defaults) {
        case .offline: return .offline
        case .photo: return .server(retryable: true)
        default: return nil
        }
    }

    /// Fehler des Strichcode-Ablaufs für das Bildschirmfoto (`nil` = normaler Start mit Kamera).
    static func shotBarcodeFailure(defaults: UserDefaults = .standard) -> NewBarcodeLogic.Failure? {
        switch shot(defaults: defaults) {
        case .barcode: return .unknown
        case .barcodeOffline: return .offline
        default: return nil
        }
    }

    /// Beispielfoto für die Fehlerkarte im Bildschirmfoto (liegt schon im App-Paket für `-shotPending`).
    static func sampleImage() -> UIImage? {
        Bundle.main.url(forResource: "demo-scan", withExtension: "jpg")
            .flatMap { try? Data(contentsOf: $0) }
            .flatMap { UIImage(data: $0) }
    }

    /// Neue Oberfläche und Stufe 2: nur dann gelten die Texte unten.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = NewSurface.testDefault) -> Bool {
        NewSurface.isOn(defaults: defaults, fallback: fallback)
            && SurfaceStyle.current(defaults: defaults, fallback: fallback) == SurfaceStyle.stage2
    }

    // MARK: Zuordnung Fehler → Art

    static func kind(for error: AnalysisError) -> Z2ErrorKind {
        error == .offline ? .offline : .photoFailed
    }

    static func kind(for failure: NewBarcodeLogic.Failure) -> Z2ErrorKind {
        switch failure {
        case .offline: return .offline
        case .unknown: return .barcodeUnknown
        }
    }

    // MARK: Texte

    static func titleKey(_ kind: Z2ErrorKind) -> String { "s2.err.\(kind.rawValue).title" }

    /// Beim fehlenden Netz hängt der Text davon ab, was gerade gesucht wurde (Foto oder Strichcode).
    static func bodyKey(_ kind: Z2ErrorKind, barcode: Bool = false) -> String {
        if kind == .offline && barcode { return "s2.err.offline.barcode.body" }
        return "s2.err.\(kind.rawValue).body"
    }

    static func symbol(_ kind: Z2ErrorKind) -> String {
        switch kind {
        case .offline: return "wifi.slash"
        case .photoFailed: return "exclamationmark.circle"
        case .barcodeUnknown: return "barcode.viewfinder"
        }
    }

    static func buttonKey(_ step: Z2ErrorStep) -> String {
        switch step {
        case .retry: return "s2.err.retry"
        case .enterOtherWay: return "s2.err.other"
        case .readLabel: return "s2.err.readLabel"
        case .createFood: return "s2.err.createFood"
        case .scanAgain: return "s2.err.scanAgain"
        }
    }

    // MARK: Nächster Schritt

    /// Foto-Karte auf „Heute“: erst noch einmal versuchen, sonst anders eintragen (geht ohne KI und ohne Netz).
    static func photoSteps(_ kind: Z2ErrorKind) -> [Z2ErrorStep] { [.retry, .enterOtherWay] }

    /// Strichcode-Karte: dieselbe Reihenfolge wie `NewBarcodeLogic.options`, nur mit Stufe-2-Beschriftung.
    static func step(for option: NewBarcodeLogic.Option) -> Z2ErrorStep {
        switch option {
        case .readLabel: return .readLabel
        case .enterByHand: return .createFood
        case .retry: return .retry
        case .scanAgain: return .scanAgain
        }
    }

    /// Alle Schlüssel dieser Zustände (für Tests auf DE und EN).
    static var allKeys: [String] {
        var keys: [String] = Z2ErrorKind.allCases.map { titleKey($0) } + Z2ErrorKind.allCases.map { bodyKey($0) }
        keys.append(bodyKey(.offline, barcode: true))
        keys += [Z2ErrorStep.retry, .enterOtherWay, .readLabel, .createFood, .scanAgain].map { buttonKey($0) }
        return keys
    }
}
