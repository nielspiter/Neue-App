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
    /// Der Entwurf trägt ein altes Datum: vor dem Senden fragen, ob es auf heute soll.
    var isOld: Bool
    /// Skonto steht nur frei in der Notiz: vor dem Senden auf das Feld hinweisen.
    var skontoOnlyInNote: Bool

    /// Die gewählte Ausgabe ist unvollständig; der Hauptknopf führt zur ersten Lücke.
    var isBlocked: Bool { if case .fix = step { true } else { false } }

    init(doc: BillingDocument, checks all: [ChecklistItem], hasSentXML: Bool = false, today: Date = .now) {
        let isInvoice = doc.kind.isInvoice
        self.isInvoice = isInvoice
        // XRechnung je Rechnung statt eines Schalters für alle: ohne eigene Wahl an, wenn der Kunde eine Firma oder
        // Behörde ist (USt-IdNr. oder Käuferreferenz), sonst aus. Privatkunden brauchen nur das PDF.
        let withXML = isInvoice && (doc.wantsEInvoice ?? EInvoiceDefault.suggested(for: doc))
        self.withXML = withXML
        // Ein Angebot braucht nur Absender und Position (`Checklist.offerChecks`), eine Rechnung alles nach § 14 UStG.
        checks = all.filter { isInvoice ? withXML || !$0.eInvoiceOnly : [.sellerName, .items].contains($0.key) }
        isOld = doc.hasOldDate(today: today)
        skontoOnlyInNote = !doc.isLocked && doc.hasSkontoOnlyInNote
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
