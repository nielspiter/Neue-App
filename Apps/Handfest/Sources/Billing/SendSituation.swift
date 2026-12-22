import Foundation

/// Was die Seite „Senden“ für ein Dokument zeigt und wohin ihr Hauptknopf führt. Ohne Oberfläche, damit jeder Weg
/// getestet werden kann.
struct SendSituation: Equatable {
    /// Wohin der Hauptknopf führt.
    enum Step: Equatable { case fix(ChecklistItem.Key), remind, send }

    var isInvoice: Bool
    var checks: [ChecklistItem]
    /// Die XRechnung ist gewählt.
    var withXML: Bool
    /// Die XML-Datei geht nur mit, wenn wirklich alles da ist (oder genau diese Datei schon verschickt wurde).
    var shareXML: Bool
    /// Das PDF allein darf raus: Es fehlt höchstens etwas, das nur die E-Rechnung braucht.
    var allowsPDFOnly: Bool
    var step: Step

    /// Die gewählte Ausgabe ist unvollständig; der Hauptknopf führt zur ersten Lücke.
    var isBlocked: Bool { if case .fix = step { true } else { false } }

    init(doc: BillingDocument, checks all: [ChecklistItem], hasSentXML: Bool = false, today: Date = .now) {
        isInvoice = doc.kind.isInvoice
        // XRechnung je Rechnung statt eines Schalters für alle: ohne eigene Wahl an, wenn der Kunde eine Firma oder
        // Behörde ist (USt-IdNr. oder Käuferreferenz), sonst aus. Privatkunden brauchen nur das PDF.
        let withXML = isInvoice && (doc.wantsEInvoice ?? EInvoiceDefault.suggested(for: doc))
        self.withXML = withXML
        checks = isInvoice ? all.filter { withXML || !$0.eInvoiceOnly } : []
        let missing = checks.filter { !$0.ok }
        shareXML = withXML && (missing.isEmpty || hasSentXML)
        allowsPDFOnly = doc.isIssued || missing.allSatisfy(\.eInvoiceOnly)
        // Eine ausgestellte Rechnung ist gesperrt: Ihr PDF geht immer noch einmal raus. Nachtragen lässt sich dort nur
        // die E-Mail des Kunden, die allein der XML fehlt.
        let blocks = doc.isIssued ? !hasSentXML && missing.map(\.key) == [.buyerEmail] : !missing.isEmpty
        if blocks, let first = missing.first {
            step = .fix(first.key)
        } else {
            step = isInvoice && DocumentStatus.of(doc, today: today) == .overdue ? .remind : .send
        }
    }
}
