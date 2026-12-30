import SwiftUI

/// Ein optionales Zusatzfoto nach dem Hauptfoto (z. B. Etikett, Rückseite, zweite Seite).
public struct ExtraShot: Sendable {
    /// Überschrift im Kamerabild, z. B. "Jetzt das Etikett".
    public let title: String
    /// Kurzer Hinweis darunter, z. B. "Optional: hilft beim Erkennen von Marke und Größe".
    public let hint: String

    public init(title: String, hint: String) {
        self.title = title
        self.hint = hint
    }
}

/// Einstellungen für den Analyse-Ablauf einer App.
public struct ScanFlowConfig {
    public var title: String
    public var tips: [String]
    /// Texte, die während der Analyse nacheinander erscheinen ("Erkenne Zutaten …").
    public var analyzingSteps: [String]
    /// Platzhalter für ein optionales Beschreibungsfeld; `nil` = kein Feld.
    public var descriptionPrompt: String?
    /// Optionale Zusatzfotos (höchstens drei). Der Nutzer kann jederzeit vorher auswerten lassen.
    public var extraShots: [ExtraShot]
    /// Fotos vor dem Verschicken auf dem iPhone prüfen (zu dunkel, unscharf) und mit Tipp zurückgeben.
    /// Abschalten, wenn die Motive der App von Natur aus dunkel oder flächig sind.
    public var checksPhotoQuality: Bool
    /// Zusätzlicher Satz im Zustimmungs-Bildschirm, z. B. bei Körper- oder Gesundheitsfotos.
    public var consentNote: String?
    /// Mit der Frontkamera beginnen (Selfie-Apps wie Farbtyp, Haare, Lächeln). Wechseln kann der Nutzer immer.
    public var startsWithFrontCamera: Bool
    /// Dieser Ablauf ist immer frei (z. B. Kontrollfoto zu einem gespeicherten Befund): Er startet auch ohne Abo
    /// und nach verbrauchten Gratis-Auswertungen und zählt nie als Gratis-Auswertung.
    public var isFreeOfCharge: Bool
    /// Rezept im Vermittlungs-Dienst, falls die App mehrere Auswertungen hat (z. B. „Wert schätzen" und
    /// „Inserat schreiben"). `nil` = das Rezept mit der Kennung der App.
    public var recipeID: String?
    /// Fotos schärfer hochladen (2048 statt 1280 Pixel). Einschalten, wenn kleine Schrift gelesen werden muss
    /// (Briefe, Schularbeiten, Zutatenlisten, Etiketten).
    public var sendsFineDetail: Bool
    /// Frühere Fotos, die in der Kamera durchscheinend über dem Bild liegen (eines je Aufnahme), damit
    /// Vorher und Nachher aus derselben Position entstehen. Ein- und ausblendbar, bleibt auf dem Gerät.
    public var referenceImages: [UIImage]
    /// Gleich nach dem ersten Foto auswerten, ohne zweiten Fingertipp. Zusatzfotos (`extraShots`) bleiben
    /// freiwillig: Wer vor dem Auslösen „Weitere Fotos" antippt, nimmt sie wie gewohnt auf.
    public var autoAnalyzeAfterFirstShot: Bool
    /// Wasserwaage in der Kamera: eine Linie zeigt die Neigung des iPhones und wird grün, wenn es gerade ist
    /// (flach gehalten: ein Ring). Für Apps, die dasselbe Motiv in Abständen fotografieren. Braucht keine Erlaubnis.
    public var showsLevel: Bool
    /// Anderer Weg ohne Foto, als sichtbare Zeile unten auf dem Kamera-Bildschirm (z. B. „Anders eintragen") und als
    /// Taste, wenn die Kamera verweigert oder nicht vorhanden ist. Die App schließt den Ablauf im Rückruf selbst
    /// und öffnet ihr eigenes Blatt. `nil` = keine Zeile.
    public var alternateEntry: AlternateEntry?
    /// Weitere Wege ohne Foto als Reihe unter dem Auslöser, immer sichtbar im Aufnahme-Bild, solange noch kein Foto
    /// gemacht ist (z. B. Strichcode, Suchen, Gemerkte). Die App schließt den Ablauf im Rückruf selbst. Passt die Reihe
    /// nicht in eine Zeile (große Schrift), stehen die Knöpfe untereinander. Leer (Standard) = keine Reihe.
    /// Unabhängig von `alternateEntry`, das unverändert bleibt.
    public var alternateEntries: [AlternateEntry]
    /// Entfernung zum Motiv mitmessen (LiDAR hinten, TrueDepth vorn), z. B. für die Portionsgröße. Ohne Sensor, im
    /// Simulator und bei Fotos aus der Mediathek gibt es keine Messung. Die Messung bleibt auf dem iPhone.
    public var measuresDepth: Bool
    /// Macht aus der Messung des Hauptfotos Angaben für die Auswertung (z. B. `["scene_size_cm": "38 x 29"]`).
    /// Nur was hier zurückkommt, wird übertragen; die App nennt es in ihrem Datenblatt.
    public var depthContext: (DepthReading) -> [String: String]
    /// Schwärzen vor dem Senden: Nach der Aufnahme zeigt der Ablauf eine Vorschau, in der Namensfelder schon
    /// überdeckt sind und der Nutzer weitere Stellen schwärzen kann. Nur das geschwärzte Foto wird gesendet
    /// und an die Ergebnisansicht gegeben. `nil` = kein Schwärzen.
    public var redaction: RedactionConfig?
    /// Zusätzliche Angaben für die KI (z. B. Restkalorien des Tages).
    public var context: () -> [String: String]
    /// Eigene Ansicht für die Wartezeit, die zeigt, was die Auswertung schon fertig gemeldet hat (z. B. Titel, dann Text,
    /// dann Preis). Erscheint statt der Sätze aus `analyzingSteps`, sobald das erste Teil da ist; vorher und ohne Teile
    /// bleibt alles wie bisher. Übertragen wird dasselbe. `nil` (Standard) = kein Aufbau, Auswertung wie bisher am Stück.
    /// Die Teile kommen nur, wenn das Rezept im Vermittler eine Reihenfolge (`stream`) hat.
    public var analyzingContent: ((PartialAnalysis) -> AnyView)?
    /// Eigener Datenschutz-Satz der App an der Kamera (statt des allgemeinen Satzes des Kerns), z. B. genau nach dem
    /// Datenblatt der App. Steht dort, wo der Aufbau der App ihn vorsieht (`theme.layout.privacyLine`).
    /// `nil` (Standard) = allgemeiner Satz wie bisher.
    public var capturePrivacyLine: String?
    /// Wird aufgerufen, wenn die Foto-Prüfung auf dem iPhone die Seite „zu dunkel / unscharf“ zeigt (mit dem Grund).
    /// Die App kann so z. B. einen Entwurf behalten oder mitzählen. `nil` (Standard) = keine Meldung.
    public var onPhotoIssue: ((PhotoIssue) -> Void)?
    /// Eigene Seite der App für eine gescheiterte Auswertung oder ein abgelehntes Foto, in der Gestaltung der App. Sie bekommt Fotos,
    /// Grund und die Wege weiter; ansagen (VoiceOver) muss sie sich selbst. `nil` (Standard) = die Seiten des Kerns wie bisher.
    public var failurePage: ((ScanFailurePage) -> AnyView)?

    public init(
        title: String,
        tips: [String],
        analyzingSteps: [String],
        descriptionPrompt: String? = nil,
        extraShots: [ExtraShot] = [],
        checksPhotoQuality: Bool = true,
        consentNote: String? = nil,
        startsWithFrontCamera: Bool = false,
        isFreeOfCharge: Bool = false,
        recipeID: String? = nil,
        sendsFineDetail: Bool = false,
        referenceImages: [UIImage] = [],
        autoAnalyzeAfterFirstShot: Bool = false,
        showsLevel: Bool = false,
        alternateEntry: AlternateEntry? = nil,
        alternateEntries: [AlternateEntry] = [],
        measuresDepth: Bool = false,
        depthContext: @escaping (DepthReading) -> [String: String] = { _ in [:] },
        redaction: RedactionConfig? = nil,
        context: @escaping () -> [String: String] = { [:] },
        analyzingContent: ((PartialAnalysis) -> AnyView)? = nil,
        capturePrivacyLine: String? = nil,
        onPhotoIssue: ((PhotoIssue) -> Void)? = nil,
        failurePage: ((ScanFailurePage) -> AnyView)? = nil
    ) {
        self.title = title
        self.tips = tips
        self.analyzingSteps = analyzingSteps
        self.descriptionPrompt = descriptionPrompt
        self.extraShots = Array(extraShots.prefix(3))
        self.checksPhotoQuality = checksPhotoQuality
        self.consentNote = consentNote
        self.startsWithFrontCamera = startsWithFrontCamera
        self.isFreeOfCharge = isFreeOfCharge
        self.recipeID = recipeID
        self.sendsFineDetail = sendsFineDetail
        self.referenceImages = Array(referenceImages.prefix(4))
        self.autoAnalyzeAfterFirstShot = autoAnalyzeAfterFirstShot
        self.showsLevel = showsLevel
        self.alternateEntry = alternateEntry
        self.alternateEntries = alternateEntries
        self.measuresDepth = measuresDepth
        self.depthContext = depthContext
        self.redaction = redaction
        self.context = context
        self.analyzingContent = analyzingContent
        self.capturePrivacyLine = capturePrivacyLine
        self.onPhotoIssue = onPhotoIssue
        self.failurePage = failurePage
    }
}

/// Was die Ergebnis-Ansicht einer App bekommt.
public struct ScanResult<Output> {
    /// Alle Fotos; das erste ist das Hauptfoto.
    public let images: [UIImage]
    public let output: Output
    /// `true`, wenn ein Beispiel-Ergebnis gezeigt wird (Auswertung noch nicht eingerichtet).
    public let isDemo: Bool
    /// Ablauf schließen.
    public let close: () -> Void
    /// Zurück zur Kamera für ein neues Foto.
    public let retake: () -> Void
    /// Ergänzungen und Korrekturen des Nutzers, die in diesem Ergebnis schon berücksichtigt sind.
    public let corrections: [String: String]
    /// So oft kann dieses Ergebnis noch neu ausgewertet werden.
    public let reanalysesLeft: Int
    /// Dieselben Fotos mit Ergänzungen des Nutzers neu auswerten (z. B. `["Marke": "Levi's"]`).
    /// Kostet keine weitere Gratis-Auswertung. Passendes Eingabe-Blatt: `CorrectionSheet`.
    public let reanalyze: ([String: String]) -> Void
    /// Die Rückfrage des Nutzers, die in diesem Ergebnis beantwortet ist (`nil` = keine gestellt).
    public let question: String?
    /// Eine Rückfrage zum Ergebnis stellen („Warum ist das falsch?", „Was heißt das für mich?").
    /// Dieselben Fotos werden mit der Frage neu ausgewertet; das Rezept liefert die Antwort in seinem
    /// Feld `answer`. Zählt wie `reanalyze` und kostet keine weitere Gratis-Auswertung.
    public let ask: (String) -> Void
    /// Kennung dieser Aufnahme. Dieselbe wie in `ScanFailure.captureID`, wenn dieselben Fotos vorher gescheitert
    /// sind und ein neuer Versuch nun geklappt hat: So kann die App einen behaltenen Entwurf durch das Ergebnis ersetzen.
    public let captureID: UUID
    /// Entfernungs-Messung des Hauptfotos, wenn `ScanFlowConfig.measuresDepth` an ist und das Gerät sie liefert.
    public let depth: DepthReading?
    /// Was der Nutzer in der Kamera dazugeschrieben hat, in voller Länge und so, wie es vom iPhone kommt (nicht vom
    /// KI-Dienst zurückgegeben, der kürzt); `nil` = nichts. Der Kern speichert und protokolliert den Text nicht.
    public internal(set) var userDescription: String? = nil
    /// Aufnahmezeit des Hauptfotos: bei einem Kamerafoto der Moment des Auslösens, bei einem Foto aus der Mediathek die
    /// Angabe im Foto. `nil` = das Foto nennt keine oder die App hat es selbst vorgegeben (`presetImages`).
    /// Bleibt auf dem iPhone; der Kern sendet sie nie an den KI-Dienst.
    public internal(set) var capturedAt: Date? = nil

    public var image: UIImage { images[0] }
    public var canReanalyze: Bool { reanalysesLeft > 0 }
    /// Nur für Bildschirmfotos (`-shotCorrect YES`): Die Ergebnis-Ansicht der App öffnet gleich ihr Korrektur-Blatt
    /// (das, das `reanalyze` aufruft). Ohne das Startargument immer `false`.
    public var opensCorrectionForShot: Bool { UserDefaults.standard.bool(forKey: "shotCorrect") && reanalysesLeft > 0 }
}

/// Anderer Weg ohne Foto auf dem Kamera-Bildschirm, z. B. „Anders eintragen".
public struct AlternateEntry {
    public let title: String
    /// SF-Symbol vor dem Titel (nur in der Reihe `alternateEntries`); `nil` = nur Text.
    public let systemImage: String?
    public let action: () -> Void

    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = nil
        self.action = action
    }

    public init(title: String, systemImage: String?, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }
}

/// Eine Auswertung ist gescheitert oder das Foto wurde abgelehnt. Die App bekommt die Fotos und den Grund,
/// damit nichts verloren geht (Rettungsweg): Entwurf mit Foto behalten, später noch einmal versuchen oder
/// von Hand abschließen. Ein gescheiterter Versuch verbraucht keine Gratis-Auswertung.
public struct ScanFailure {
    public enum Reason: Equatable {
        /// Technisch gescheitert: kein Netz, Zeitüberschreitung, Dienst pausiert, Antwort unlesbar …
        case analysis(AnalysisError)
        /// Ausgewertet, aber unbrauchbar (falsches Motiv, nichts erkannt), siehe `rejection` der App.
        case rejected(ScanRejection)
    }

    /// Kennung der Aufnahme. Bleibt bei „Noch einmal versuchen" gleich, ein neues Foto bekommt eine neue.
    /// Damit erkennt die App Wiederholungen und legt keinen doppelten Entwurf an.
    public let captureID: UUID
    /// Die Fotos so, wie sie zur Auswertung gegangen wären (nach dem Schwärzen); das erste ist das Hauptfoto.
    public let images: [UIImage]
    public let reason: Reason
    /// Was der Nutzer in der Kamera dazugeschrieben hat (leer, wenn nichts).
    public let userDescription: String

    public var image: UIImage { images[0] }
    /// `true`, wenn ein neuer Versuch mit denselben Fotos sinnvoll ist (z. B. kein Netz), `false` bei abgelehntem Foto.
    public var canRetrySamePhotos: Bool {
        if case .analysis(let error) = reason { return error != .notConfigured }
        return false
    }
}

/// Was eine eigene Fehlerseite der App (`ScanFlowConfig.failurePage`) zeigen und anbieten kann.
public struct ScanFailurePage {
    public let failure: ScanFailure
    /// Dieselben Fotos noch einmal auswerten; `nil`, wenn das nichts bringt (abgelehntes Foto, Dienst nicht eingerichtet).
    public let retry: (() -> Void)?
    /// Zurück zur Kamera.
    public let retake: () -> Void
    /// Ablauf schließen.
    public let close: () -> Void

    public init(failure: ScanFailure, retry: @escaping () -> Void, retake: @escaping () -> Void, close: @escaping () -> Void) {
        self.failure = failure
        self.retry = failure.canRetrySamePhotos ? retry : nil
        self.retake = retake
        self.close = close
    }
}

/// Zusätzlicher Ausweg auf dem Fehler-Bildschirm, z. B. „Von Hand abschließen". Die App bekommt die Fotos
/// und schließt den Ablauf danach selbst (ihr `onClose` wird nicht automatisch aufgerufen).
public struct ScanFallback {
    public let title: String
    public let action: (ScanFailure) -> Void

    public init(title: String, action: @escaping (ScanFailure) -> Void) {
        self.title = title
        self.action = action
    }
}

/// Die App sagt damit: Mit diesem Foto lässt sich nichts Sinnvolles anfangen (falsches Motiv, nichts erkannt).
/// Der Kern zeigt dann den Tipp und bietet ein neues Foto an, statt ein geratenes Ergebnis zu zeigen.
public struct ScanRejection: Equatable, Sendable {
    /// Überschrift; `nil` = "Dieses Foto passt nicht".
    public let title: String?
    /// Konkreter Tipp für das nächste Foto.
    public let tip: String

    public init(title: String? = nil, tip: String) {
        self.title = title
        self.tip = tip
    }
}

/// Fügt Ergänzungen des Nutzers zu einem Satz für die KI zusammen (Schlüssel `user_correction` im Proxy).
enum Corrections {
    static let contextKey = "user_correction"

    static func text(_ corrections: [String: String]) -> String? {
        let parts = corrections.keys.sorted().compactMap { key -> String? in
            let value = (corrections[key] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !value.isEmpty else { return nil }
            return key.isEmpty ? value : "\(key): \(value)"
        }
        guard !parts.isEmpty else { return nil }
        return String(parts.joined(separator: "; ").prefix(280))
    }
}

/// Kompletter Ablauf: Zugang prüfen → Foto(s) → Entdecken-Moment → Ergebnis der App.
public struct ScanFlowView<Output: Decodable, ResultContent: View>: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    let config: ScanFlowConfig
    let presetImages: [UIImage]
    let countsAsScan: (Output) -> Bool
    let countsWithNote: ((Output, String?) -> Bool)?
    let rejection: (Output) -> ScanRejection?
    let onFailure: ((ScanFailure) -> Void)?
    let fallback: ScanFallback?
    let handOff: ((PendingScan<Output>) -> Void)?
    let onClose: () -> Void
    let result: (ScanResult<Output>) -> ResultContent

    enum Phase {
        case capture
        case quality([UIImage], PhotoIssue)
        case redact([UIImage])
        case analyzing([UIImage])
        case result([UIImage], Output)
        case rejected([UIImage], ScanRejection)
        case failed([UIImage], AnalysisError)
    }

    @State private var phase: Phase = .capture
    @State private var userDescription = ""
    @State private var task: Task<Void, Never>?
    @State private var corrections: [String: String] = [:]
    @State private var reanalysesLeft = ScanLimits.reanalyses
    @State private var isReanalysis = false
    @State private var countedScan = false
    @State private var presetUsed = false
    @State private var question: String?
    @State private var captureID = UUID()
    /// Entfernungs-Messung des Hauptfotos (`nil` = keine).
    @State private var depth: DepthReading?
    /// Aufnahmezeit des Hauptfotos (`nil` = unbekannt). Nur für die App, nie Teil der Anfrage.
    @State private var capturedAt: Date?
    /// Die App lag während der laufenden Auswertung im Hintergrund.
    @State private var leftWhileAnalyzing = false
    /// Diese Auswertung wurde nach einem Abbruch im Hintergrund schon einmal still wiederholt.
    @State private var autoRetried = false
    /// Fotos, deren Auswertung bei der Rückkehr in die App fortgesetzt wird.
    @State private var resumeImages: [UIImage]?
    /// Was die laufende Auswertung schon fertig gemeldet hat (nur mit `config.analyzingContent`).
    @State private var partial: PartialAnalysis?
    /// Ergebnis vor einer Neuauswertung oder Rückfrage, falls der Nutzer sie abbricht.
    @State private var kept: Kept?

    /// Alles, was eine Neuauswertung ändert.
    struct Kept {
        let images: [UIImage]
        let output: Output
        let corrections: [String: String]
        let question: String?
        let reanalysesLeft: Int
    }

    /// - Parameters:
    ///   - presetImages: schon vorhandene Fotos (z. B. Standbild aus einem Video, altes Foto aus dem Verlauf).
    ///     Dann wird die Kamera übersprungen und sofort ausgewertet; Zustimmung und Foto-Prüfung gelten trotzdem.
    ///     „Neues Foto" im Ergebnis öffnet die Kamera.
    ///   - countsAsScan: `false` zurückgeben, wenn das Ergebnis unbrauchbar ist (z. B. "kein Essen erkannt").
    ///     Dann wird keine Gratis-Analyse verbraucht.
    ///   - countsWithNote: wie `countsAsScan`, bekommt dazu die Notiz aus der Kamera (wie `ScanResult.userDescription`). Ist sie
    ///     angegeben, gilt sie statt `countsAsScan`; für Apps, deren Ergebnis von der Notiz abhängt.
    ///   - rejection: einen Tipp zurückgeben, wenn das Foto nicht zum Zweck der App passt oder nichts erkannt wurde.
    ///     Dann zeigt der Kern den Tipp und bietet ein neues Foto an; das Ergebnis der App erscheint nicht.
    ///   - onFailure: wird bei jedem gescheiterten Versuch und bei jedem abgelehnten Foto aufgerufen, mit den Fotos
    ///     und dem Grund. Die App kann damit einen Entwurf behalten. Wiederholungen derselben Aufnahme haben dieselbe
    ///     `captureID`; klappt ein neuer Versuch, trägt das Ergebnis (`ScanResult.captureID`) dieselbe Kennung.
    ///   - fallback: zusätzlicher Knopf auf dem Fehler-Bildschirm (z. B. „Von Hand abschließen").
    ///   - handOff: wenn angegeben, wartet der Ablauf nicht auf das Ergebnis: Nach dem Foto (und Prüfung/Schwärzen)
    ///     schließt er sich, die Auswertung läuft als `PendingScan` weiter, und die App zeigt sie z. B. auf „Heute".
    ///     Neu auswerten und Rückfragen laufen weiter im normalen Ablauf (mit `presetImages`).
    ///   - resuming: eine fertige Hintergrund-Auswertung (`PendingScan` mit `.done`): Der Ablauf beginnt direkt mit
    ///     der Ergebnis-Seite der App, ohne neue Auswertung. Neu auswerten, Rückfrage und neues Foto funktionieren wie sonst.
    ///   - result: Ergebnis-Ansicht der App.
    public init(
        config: ScanFlowConfig,
        presetImages: [UIImage] = [],
        countsAsScan: @escaping (Output) -> Bool = { _ in true },
        countsWithNote: ((Output, String?) -> Bool)? = nil,
        rejection: @escaping (Output) -> ScanRejection? = { _ in nil },
        onFailure: ((ScanFailure) -> Void)? = nil,
        fallback: ScanFallback? = nil,
        handOff: ((PendingScan<Output>) -> Void)? = nil,
        resuming: PendingScan<Output>? = nil,
        onClose: @escaping () -> Void,
        @ViewBuilder result: @escaping (ScanResult<Output>) -> ResultContent
    ) {
        self.config = config
        // Tests im Simulator (`-qaPhoto <Name>`, nur Debug): mitgeliefertes Foto statt Kamera.
        self.presetImages = Array((presetImages.isEmpty ? QA.photos : presetImages).prefix(4))
        self.countsAsScan = countsAsScan
        self.countsWithNote = countsWithNote
        self.rejection = rejection
        self.onFailure = onFailure
        self.fallback = fallback
        self.handOff = handOff
        self.onClose = onClose
        if let resuming, case .done(let output) = resuming.state {
            _phase = State(initialValue: .result(resuming.images, output))
            _captureID = State(initialValue: resuming.id)
            _depth = State(initialValue: resuming.depth)
            _userDescription = State(initialValue: resuming.userDescription ?? "")
            _capturedAt = State(initialValue: resuming.capturedAt)
            _presetUsed = State(initialValue: true)
        }
        self.result = result
    }

    /// Solange ein Ergebnis offen ist, bleibt es sichtbar, auch wenn damit die letzte Gratis-Analyse verbraucht wurde.
    /// Die Bezahlseite erscheint nur vor einem neuen Foto, nie mitten in einer Auswertung.
    private var needsPaywall: Bool {
        switch phase {
        case .capture, .quality, .redact: return !config.isFreeOfCharge && !core.gate.canScan
        case .analyzing, .result, .rejected, .failed: return false
        }
    }

    /// Automatische Bildschirmfotos (`-shotScan YES`) überspringen Zustimmung und Foto-Prüfung,
    /// außer der Zustimmungs-Bildschirm selbst soll fotografiert werden (`-shotConsent YES`).
    private var isShotScan: Bool {
        UserDefaults.standard.bool(forKey: "shotScan") && !UserDefaults.standard.bool(forKey: "shotConsent")
    }

    private var needsConsent: Bool {
        guard case .capture = phase else { return false }
        return !core.hasAIConsent && !isShotScan && UserDefaults.standard.string(forKey: "shotCamera") != "denied"
            && !UserDefaults.standard.bool(forKey: "shotCameraPreview")
    }

    public var body: some View {
        Group {
            if needsPaywall {
                PaywallView(content: core.paywall, onClose: {
                    if !core.gate.canScan { close() }
                })
            } else if needsConsent {
                AIConsentView(
                    appName: core.config.displayName,
                    service: core.config.aiService,
                    privacy: core.config.legal.privacy,
                    note: config.consentNote,
                    onAgree: { withAnimation { core.giveAIConsent() } },
                    onDecline: close
                )
                .transition(.opacity)
            } else {
                switch phase {
                case .capture where !presetImages.isEmpty && !presetUsed:
                    // Vorgegebene Bilder: Die Kamera wird gar nicht erst geöffnet.
                    ScreenBackdrop().ignoresSafeArea()
                case .capture:
                    CaptureView(
                        title: config.title,
                        tips: config.tips,
                        descriptionPrompt: config.descriptionPrompt,
                        extraShots: config.extraShots,
                        freeScansLeft: core.purchases.hasAccess || config.isFreeOfCharge || core.gate.freeScans == 0 || (core.gate.freeScansLeft == 0 && core.gate.paidScansLeft > 0) ? nil : core.gate.freeScansLeft,
                        startsWithFrontCamera: config.startsWithFrontCamera,
                        referenceImages: config.referenceImages,
                        analyzesAfterFirstShot: config.autoAnalyzeAfterFirstShot,
                        showsLevel: config.showsLevel,
                        alternateEntry: config.alternateEntry,
                        alternateEntries: config.alternateEntries,
                        measuresDepth: config.measuresDepth,
                        privacyText: config.capturePrivacyLine,
                        onDepth: { depth = $0 },
                        onCapturedAt: { capturedAt = $0 },
                        userDescription: $userDescription,
                        onImages: { images in begin(images) },
                        onClose: close
                    )
                    .transition(.opacity)
                case .analyzing(let images):
                    DiscoveryView(image: images[0], steps: config.analyzingSteps, partial: partial, partialContent: config.analyzingContent, onCancel: {
                        cancelAnalysis()
                    })
                    .transition(.opacity)
                case .quality(let images, let issue):
                    PhotoProblemView(
                        image: images[0], title: issue.title, message: issue.tip,
                        primaryTitle: L("failure.retake"), primary: { withAnimation { phase = .capture } },
                        secondaryTitle: L("quality.anyway"), secondary: { proceed(images) },
                        close: close
                    )
                    .transition(.opacity)
                case .redact(let images):
                    RedactionView(
                        images: images, config: config.redaction ?? RedactionConfig(),
                        sendsFineDetail: config.sendsFineDetail,
                        onDone: { redacted in start(redacted, reanalysis: false) },
                        onRetake: { withAnimation { phase = .capture } },
                        onClose: close
                    )
                    .transition(.opacity)
                case .result(let images, let output):
                    result(ScanResult(
                        images: images, output: output, isDemo: core.analysis.isDemo,
                        close: close,
                        retake: { withAnimation { phase = .capture } },
                        corrections: corrections,
                        reanalysesLeft: reanalysesLeft,
                        reanalyze: { additions in reanalyze(images, additions: additions) },
                        question: question,
                        ask: { text in ask(images, question: text) },
                        captureID: captureID,
                        depth: depth,
                        userDescription: Self.note(userDescription),
                        capturedAt: capturedAt
                    ))
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                case .rejected(let images, let rejection) where config.failurePage != nil:
                    appFailurePage(images, .rejected(rejection))
                case .failed(let images, let error) where config.failurePage != nil:
                    appFailurePage(images, .analysis(error))
                case .rejected(let images, let rejection):
                    PhotoProblemView(
                        image: images[0], title: rejection.title ?? L("rejection.title"), message: rejection.tip,
                        primaryTitle: L("failure.retake"), primary: { withAnimation { phase = .capture } },
                        secondaryTitle: fallback?.title,
                        secondary: fallbackAction(images, .rejected(rejection)),
                        close: close
                    )
                    .transition(.opacity)
                case .failed(let images, let error):
                    FailureView(image: images[0], error: error, retry: { start(images, reanalysis: isReanalysis) }, retake: {
                        withAnimation { phase = .capture }
                    }, fallbackTitle: fallback?.title, fallback: {
                        fallback?.action(failure(images, .analysis(error)))
                    }, close: close)
                }
            }
        }
        .animation(reduceMotion ? Motion.selectAnimation : .spring(response: 0.5, dampingFraction: 0.85), value: phaseKey)
        .environment(\.theme, core.config.theme)
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotScan YES`): direkt ein Beispiel auswerten.
            if isShotScan, case .capture = phase, let error = QA.shotFailure {
                // `-shotError YES` / `-shotOffline YES`: die Fehlerseite fotografieren, ohne etwas zu verschicken.
                phase = .failed([QA.shotPhoto ?? ImagePrep.placeholder(color: UIColor(core.config.theme.accent))], error)
                ShotMarker.resultReady()
            } else if isShotScan, case .capture = phase {
                start([QA.shotPhoto ?? ImagePrep.placeholder(color: UIColor(core.config.theme.accent))], reanalysis: false)
            } else {
                startPresetIfReady()
            }
        }
        .onChange(of: core.hasAIConsent) { _, _ in startPresetIfReady() }
        .onChange(of: core.gate.canScan) { _, _ in startPresetIfReady() }
        .onChange(of: scenePhase) { _, new in
            if new == .active {
                // Zurück in der App: eine im Hintergrund abgebrochene Auswertung mit denselben Fotos fortsetzen.
                if let images = resumeImages {
                    resumeImages = nil
                    start(images, reanalysis: isReanalysis, resumed: true)
                }
            } else if case .analyzing = phase {
                leftWhileAnalyzing = true
            }
        }
        .onDisappear { task?.cancel() }
    }

    private var phaseKey: Int {
        switch phase {
        case .capture: return 0
        case .analyzing: return 1
        case .result: return 2
        case .failed: return 3
        case .quality: return 4
        case .rejected: return 5
        case .redact: return 6
        }
    }

    private func close() {
        task?.cancel()
        // Erst nach dem ersten echten Ergebnis kommt (einmal) die Bezahlseite, nie davor.
        let offer = countedScan && core.config.theme.layout.entry == .planThenPaywall
        onClose()
        if offer { core.offerPaywallAfterFirstResult() }
    }

    /// Vorgegebene Fotos auswerten, sobald Zustimmung und Zugang da sind (nur einmal).
    private func startPresetIfReady() {
        guard !presetImages.isEmpty, !presetUsed, case .capture = phase, !needsPaywall, !needsConsent else { return }
        presetUsed = true
        begin(presetImages)
    }

    private func failure(_ images: [UIImage], _ reason: ScanFailure.Reason) -> ScanFailure {
        ScanFailure(captureID: captureID, images: images, reason: reason,
                    userDescription: userDescription.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// Seite der App statt der des Kerns (`config.failurePage`).
    private func appFailurePage(_ images: [UIImage], _ reason: ScanFailure.Reason) -> some View {
        let page = ScanFailurePage(failure: failure(images, reason), retry: { start(images, reanalysis: isReanalysis) },
                                   retake: { withAnimation { phase = .capture } }, close: close)
        return config.failurePage?(page).transition(.opacity)
    }

    private func fallbackAction(_ images: [UIImage], _ reason: ScanFailure.Reason) -> (() -> Void)? {
        guard let fallback else { return nil }
        let info = failure(images, reason)
        return { fallback.action(info) }
    }

    /// Scheitern anzeigen und der App melden (Rettungsweg).
    private func fail(_ images: [UIImage], _ error: AnalysisError) {
        phase = .failed(images, error)
        onFailure?(failure(images, .analysis(error)))
    }

    /// Neue Fotos aus der Kamera: erst auf dem iPhone prüfen, dann auswerten.
    private func begin(_ images: [UIImage]) {
        guard !images.isEmpty else { return }
        captureID = UUID()
        if config.checksPhotoQuality, !isShotScan, let issue = images.lazy.compactMap({ PhotoQuality.issue(in: $0) }).first {
            Haptics.warning()
            withAnimation { phase = .quality(images, issue) }
            config.onPhotoIssue?(issue)
        } else {
            proceed(images)
        }
    }

    /// Nach der Foto-Prüfung: erst schwärzen (falls die App das verlangt), dann auswerten.
    private func proceed(_ images: [UIImage]) {
        if config.redaction != nil, !isShotScan {
            withAnimation { phase = .redact(images) }
        } else {
            start(images, reanalysis: false)
        }
    }

    /// Dieselben Fotos mit Ergänzungen des Nutzers noch einmal auswerten.
    private func ask(_ images: [UIImage], question text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard reanalysesLeft > 0, !trimmed.isEmpty else { return }
        keepResult()
        reanalysesLeft -= 1
        question = String(trimmed.prefix(280))
        start(images, reanalysis: true)
    }

    private func reanalyze(_ images: [UIImage], additions: [String: String]) {
        guard reanalysesLeft > 0 else { return }
        keepResult()
        reanalysesLeft -= 1
        corrections.merge(additions) { _, new in new }
        start(images, reanalysis: true)
    }

    private func keepResult() {
        guard case .result(let images, let output) = phase else { return }
        kept = Kept(images: images, output: output, corrections: corrections, question: question, reanalysesLeft: reanalysesLeft)
    }

    /// Eine abgebrochene Neuauswertung führt zurück zum alten Ergebnis, sonst geht es zur Kamera.
    private func cancelAnalysis() {
        task?.cancel()
        resumeImages = nil
        if isReanalysis, let kept {
            corrections = kept.corrections
            question = kept.question
            reanalysesLeft = kept.reanalysesLeft
        }
        withAnimation { phase = Self.phaseAfterCancel(isReanalysis: isReanalysis, kept: kept) }
    }

    static func phaseAfterCancel(isReanalysis: Bool, kept: Kept?) -> Phase {
        guard isReanalysis, let kept else { return .capture }
        return .result(kept.images, kept.output)
    }

    /// Scheitern während der Auswertung. Lag die App dabei im Hintergrund, wird einmal still wiederholt
    /// (sofort oder bei der Rückkehr); die Fotos bleiben erhalten. Sonst erscheint die Fehlerseite mit „Noch einmal".
    private func analysisFailed(_ images: [UIImage], _ error: AnalysisError, reanalysis: Bool) {
        if BackgroundResume.retries(error, wasInBackground: leftWhileAnalyzing, alreadyRetried: autoRetried) {
            autoRetried = true
            if scenePhase == .active {
                start(images, reanalysis: reanalysis, resumed: true)
            } else {
                resumeImages = images
            }
            return
        }
        Haptics.warning()
        fail(images, error)
    }

    private func start(_ images: [UIImage], reanalysis: Bool, resumed: Bool = false) {
        guard !images.isEmpty else { return }
        task?.cancel()
        isReanalysis = reanalysis
        if !resumed { autoRetried = false }
        leftWhileAnalyzing = scenePhase != .active
        resumeImages = nil
        if !reanalysis {
            kept = nil
            corrections = [:]
            question = nil
            reanalysesLeft = ScanLimits.reanalyses
        }
        let context = analysisContext()
        // Auswertung im Hintergrund: Ablauf schließen, die App zeigt den Fortschritt selbst.
        if let handOff, !reanalysis, !isShotScan {
            handOff(pending(images, context: context))
            onClose()
            return
        }
        partial = nil
        phase = .analyzing(images)
        task = Task { @MainActor in
            // Wechselt der Nutzer kurz die App, darf die Auswertung noch zu Ende laufen.
            let grace = BackgroundGrace(name: "analysis")
            defer { grace.end() }
            do {
                switch try await analyze(images, context: context, reanalysis: reanalysis, minimumDuration: 0.4, onPartial: partialHandler()) {
                case .rejected(let rejected):
                    Haptics.warning()
                    phase = .rejected(images, rejected)
                    onFailure?(failure(images, .rejected(rejected)))
                case .output(let output, let counted):
                    if counted { countedScan = true }
                    Haptics.success()
                    phase = .result(images, output)
                    ShotMarker.resultReady()
                }
            } catch is CancellationError {
                return
            } catch let error as AnalysisError {
                guard !Task.isCancelled else { return }
                analysisFailed(images, error, reanalysis: reanalysis)
            } catch {
                guard !Task.isCancelled else { return }
                analysisFailed(images, .server(retryable: true), reanalysis: reanalysis)
            }
        }
    }

    /// Rückruf für Teil-Ergebnisse (nur mit `config.analyzingContent`). Teile nur während der laufenden Auswertung;
    /// eine abgebrochene schreibt nichts mehr hinein.
    private func partialHandler() -> (@MainActor (PartialAnalysis) -> Void)? {
        guard config.analyzingContent != nil else { return nil }
        let setPartial = $partial
        let currentPhase = $phase
        return { next in
            guard !Task.isCancelled else { return }
            guard case .analyzing = currentPhase.wrappedValue else { return }
            setPartial.wrappedValue = next
        }
    }

    private enum Outcome {
        case output(Output, counted: Bool)
        case rejected(ScanRejection)
    }

    /// Notiz für das Ergebnis: ohne Leerraum am Rand, `nil` statt leer. Alle Wege zum Ergebnis laufen hier durch.
    static func note(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// Kontext für die Auswertung, beim Start festgehalten (die Auswertung kann die Ansicht überdauern).
    /// Die Aufnahmezeit gehört nicht hinein: Sie bleibt auf dem iPhone.
    func analysisContext() -> [String: String] {
        var context = config.context()
        if let depth { context.merge(config.depthContext(depth)) { current, _ in current } }
        let trimmed = userDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { context["description"] = trimmed }
        if let correction = Corrections.text(corrections) { context[Corrections.contextKey] = correction }
        if let question { context["user_question"] = question }
        return context
    }

    /// Fotos auswerten und (nur bei echten neuen Ergebnissen) die Gratis-Auswertung zählen.
    /// Liest keinen Zustand der Ansicht, damit sie auch nach dem Schließen weiterlaufen kann.
    private func analyze(
        _ images: [UIImage], context: [String: String], reanalysis: Bool, minimumDuration: Double,
        onPartial: (@MainActor (PartialAnalysis) -> Void)? = nil
    ) async throws -> Outcome {
        let started = Date()
        let jpegs = images.compactMap { ImagePrep.uploadJPEG($0, fine: config.sendsFineDetail) }
        guard jpegs.count == images.count else { throw AnalysisError.unreadable }
        let analysis: (output: Output, fromCache: Bool)
        if let onPartial {
            // Gleiche Anfrage, nur mit Teil-Ergebnissen während des Wartens (Rückfall auf die Auswertung am Stück).
            analysis = try await core.analysis.analyzeStreaming(
                Output.self, imagesJPEG: jpegs, context: context, recipeID: config.recipeID, onPartial: onPartial
            )
        } else {
            analysis = try await core.analysis.analyzeDetailed(Output.self, imagesJPEG: jpegs, context: context, recipeID: config.recipeID)
        }
        let (output, fromCache) = analysis
        // Kein künstliches Warten: nur so lange, dass der Übergang nicht flackert.
        let elapsed = Date().timeIntervalSince(started)
        if elapsed < minimumDuration { try await Task.sleep(nanoseconds: UInt64((minimumDuration - elapsed) * 1_000_000_000)) }
        try Task.checkCancellation()
        if let rejected = rejection(output) { return .rejected(rejected) }
        // Neu auswerten und schon gespeicherte Ergebnisse kosten keine Gratis-Auswertung.
        let counts = countsWithNote?(output, Self.note(context["description"] ?? "")) ?? countsAsScan(output)
        guard counts, !reanalysis else { return .output(output, counted: false) }
        if !fromCache, !config.isFreeOfCharge { core.gate.recordSuccessfulScan() }
        core.noteSuccessfulScan()
        return .output(output, counted: true)
    }

    /// Auswertung, die nach dem Schließen des Ablaufs weiterläuft (`handOff`).
    private func pending(_ images: [UIImage], context: [String: String]) -> PendingScan<Output> {
        let id = captureID
        let description = userDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        let report = onFailure
        let offersPaywall = core.config.theme.layout.entry == .planThenPaywall
        let core = core
        let flow = self
        let scan = PendingScan<Output>(id: id, images: images, depth: depth, userDescription: Self.note(description), capturedAt: capturedAt) {
            func failure(_ reason: ScanFailure.Reason) -> ScanFailure {
                ScanFailure(captureID: id, images: images, reason: reason, userDescription: description)
            }
            do {
                switch try await flow.analyze(images, context: context, reanalysis: false, minimumDuration: 0) {
                case .rejected(let rejected):
                    Haptics.warning()
                    report?(failure(.rejected(rejected)))
                    return .rejected(rejected)
                case .output(let output, let counted):
                    Haptics.success()
                    if counted, offersPaywall { core.offerPaywallAfterFirstResult() }
                    return .done(output)
                }
            } catch {
                let reason = (error as? AnalysisError) ?? .server(retryable: true)
                if !(error is CancellationError) {
                    Haptics.warning()
                    report?(failure(.analysis(reason)))
                }
                return .failed(reason)
            }
        }
        scan.start()
        return scan
    }
}

/// Fehler verständlich erklären und den nächsten Schritt anbieten.
struct FailureView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let error: AnalysisError
    let retry: () -> Void
    let retake: () -> Void
    var fallbackTitle: String?
    var fallback: () -> Void = {}
    let close: () -> Void

    var body: some View {
        // Passt alles auf den Bildschirm, sieht die Seite aus wie bisher; sonst (z. B. größte Schrift) scrollt sie.
        FitsOrScrolls {
            content
        }
        .screenBackground()
    }

    private var content: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: error == .offline ? "wifi.exclamationmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(.white, .orange)
                        .offset(x: 10, y: 10)
                }
            Text(L("failure.title")).font(theme.heading(.title2))
            Text(error.errorDescription ?? "")
                .font(theme.font(.body))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text(L("failure.notCounted"))
                .font(theme.font(.footnote))
                .foregroundStyle(.secondary)
            Spacer()
            if error != .notConfigured {
                Button(L("common.retry"), action: retry).buttonStyle(.primary)
            }
            Button(L("failure.retake"), action: retake).buttonStyle(.secondary)
            if let fallbackTitle {
                Button(fallbackTitle, action: fallback).buttonStyle(.secondary)
            }
            Button(L("common.close"), action: close).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(28)
    }
}

/// Zeigt den Inhalt wie bisher, solange er in die Höhe passt. Passt er nicht (größte Schrift, kleines iPhone), steht
/// derselbe Inhalt in einer Scroll-Fläche: Die Abstandhalter schrumpfen dann auf ihr Mindestmaß, nichts wird
/// abgeschnitten, alle Knöpfe bleiben erreichbar.
struct FitsOrScrolls<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ViewThatFits(in: .vertical) {
            content
            ScrollView(.vertical) {
                content
            }
        }
    }
}

enum ScanLimits {
    /// So oft kann ein Ergebnis mit Ergänzungen neu ausgewertet werden.
    static let reanalyses = 3
}

/// Das Foto taugt nicht für eine Auswertung: Grund nennen, Tipp geben, neues Foto anbieten.
struct PhotoProblemView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let title: String
    let message: String
    let primaryTitle: String
    let primary: () -> Void
    let secondaryTitle: String?
    let secondary: (() -> Void)?
    let close: () -> Void

    var body: some View {
        // Wie die Fehlerseite: unverändert, solange alles passt, sonst scrollbar.
        FitsOrScrolls {
            content
        }
        .screenBackground()
        .onAppear {
            // VoiceOver sagt beim Erscheinen den sichtbaren Hinweis an (Überschrift und Tipp, dieselben Texte).
            guard UIAccessibility.isVoiceOverRunning else { return }
            let text = Self.announcement(title: title, message: message)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                UIAccessibility.post(notification: .screenChanged, argument: text)
            }
        }
    }

    private var content: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 160, height: theme.layout.resolvedConsent == .cards ? 200 : 160)
                .clipShape(RoundedRectangle(cornerRadius: theme.layout.resolvedConsent == .rows ? 80 : theme.cornerRadius, style: .continuous))
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "lightbulb.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(.white, theme.accent)
                        .offset(x: 10, y: 10)
                }
            Text(title)
                .font(theme.heading(.title2))
                .multilineTextAlignment(.center)
            Text(message)
                .font(theme.font(.body))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(L("failure.notCounted"))
                .font(theme.font(.footnote))
                .foregroundStyle(.secondary)
            Spacer()
            Button(primaryTitle, action: primary).buttonStyle(.primary)
            if let secondaryTitle, let secondary {
                Button(secondaryTitle, action: secondary).buttonStyle(.secondary)
            }
            Button(L("common.close"), action: close).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(28)
    }

    /// Was VoiceOver beim Erscheinen ansagt: die sichtbare Überschrift und der sichtbare Hinweis, sonst nichts.
    static func announcement(title: String, message: String) -> String {
        [title, message]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { text in text.last.map { ".!?…".contains($0) } == true ? text : text + "." }
            .joined(separator: " ")
    }
}

/// Entscheidet, ob eine gescheiterte Auswertung still wiederholt wird, weil die App dabei im Hintergrund lag.
enum BackgroundResume {
    /// Nur Abbrüche der Verbindung, nur einmal je Auswertung. Alles andere zeigt die Fehlerseite.
    static func retries(_ error: AnalysisError, wasInBackground: Bool, alreadyRetried: Bool) -> Bool {
        guard wasInBackground, !alreadyRetried else { return false }
        switch error {
        case .offline, .server(retryable: true): return true
        default: return false
        }
    }
}

/// Bittet iOS um etwas Zeit im Hintergrund, damit eine laufende Auswertung beim kurzen App-Wechsel nicht abbricht.
@MainActor
final class BackgroundGrace {
    private var id = UIBackgroundTaskIdentifier.invalid

    init(name: String) {
        id = UIApplication.shared.beginBackgroundTask(withName: name) { [weak self] in
            MainActor.assumeIsolated { self?.end() }
        }
    }

    func end() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}
