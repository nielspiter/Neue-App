import CoreGraphics
import Foundation

/// Neue Gestaltung der Angebote (`LookVariant.bold`): alle Angebote nach dem, was als Nächstes dran ist, in einem Durchgang gerechnet.
/// Oben steht ein Auftrag mit seinem Betrag: der größte zugesagte, noch nicht berechnete; ist nichts zugesagt, das Angebot, das zuerst
/// abläuft. In den Überschriften der Gruppen darunter steht die Summe ihrer Zeilen (`GroupSum`).
struct OfferBoard: Equatable, Sendable {
    /// Ein zugesagtes Angebot, zu dem die (Schluss-)Rechnung noch nicht gesendet ist.
    struct Job: Equatable, Identifiable, Sendable {
        let offer: BillingDocument
        let line: JobTimeline
        /// Es gibt Abschläge, auch noch nicht gesendete.
        let hasPartials: Bool
        /// Mindestens ein Abschlag ist gesendet: Zu berechnen ist nur noch der Rest.
        let isPartlyBilled: Bool
        /// Die Rechnung ist angefangen, aber nicht gesendet.
        let hasDraft: Bool

        /// Genau der Betrag, den die (Schluss-)Rechnung ausweist, die der Knopf öffnet.
        let cents: Int
        /// Eingegangenes Geld, das diese Rechnung nicht abzieht: auf einer stornierten Rechnung oder einem nicht gesendeten Abschlag.
        let apartCents: Int

        var id: UUID { offer.id }
        /// Gesendete, nicht stornierte Abschläge.
        var billedCents: Int { line.billedCents }
        /// Zahlungen auf gültige Abschläge und auf den Rechnungsentwurf.
        var paidCents: Int { line.paidCents - apartCents }

        init(offer: BillingDocument, invoices: [BillingDocument], today: Date) {
            let valid = invoices.filter { $0.cancelledByNumber == nil }
            let partials = valid.filter { $0.kind == .partialInvoice }
            let sent = partials.filter(\.countsAsDeduction)
            let final = valid.first { $0.kind != .partialInvoice }
            self.offer = offer
            line = JobTimeline.build(offer: offer, invoices: invoices, today: today)
            hasPartials = !partials.isEmpty
            isPartlyBilled = !sent.isEmpty
            hasDraft = final != nil
            cents = Self.invoiceCents(offer: offer, sentPartials: sent, existing: final)
            apartCents = invoices.filter { $0.cancelledByNumber != nil || ($0.kind == .partialInvoice && !$0.countsAsDeduction) }
                .reduce(0) { $0 + $1.paidCents }
        }

        /// Derselbe Weg wie `BillingStore.convertToInvoice`: die vorhandene Rechnung, sonst eine aus dem Angebot abzüglich der Abschläge.
        private static func invoiceCents(offer: BillingDocument, sentPartials: [BillingDocument], existing: BillingDocument?) -> Int {
            if let existing { return existing.totals.dueCents }
            var invoice = Conversion.invoice(from: offer, number: "", date: offer.issueDate, paymentDays: 0)
            invoice.deduct(sentPartials)
            return invoice.totals.dueCents
        }
    }

    /// Was groß oben steht, mit dem einen Hauptknopf der Seite.
    enum Lead: Equatable, Sendable {
        case bill(Job)
        case answer(BillingDocument)
        case none
    }

    private(set) var accepted: [Job] = []
    /// Was zuerst abläuft (oder schon abgelaufen ist), steht vorn.
    private(set) var waiting: [BillingDocument] = []
    private(set) var drafts: [BillingDocument] = []
    private(set) var done: [BillingDocument] = []

    init(documents: [BillingDocument], today: Date) {
        let invoices = Dictionary(grouping: documents.filter { $0.kind.isInvoice && $0.convertedFrom != nil }) { $0.convertedFrom }
        let offers = documents.filter { $0.kind == .offer }.sorted { ($0.issueDate, $0.number) > ($1.issueDate, $1.number) }
        for offer in offers {
            let own = invoices[offer.id] ?? []
            let final = own.first { $0.cancelledByNumber == nil && $0.kind != .partialInvoice }
            switch OfferListView.group(status: DocumentStatus.of(offer, today: today), isBilled: final?.sentAt != nil) {
            case .waiting: waiting.append(offer)
            case .drafts: drafts.append(offer)
            case .done: done.append(offer)
            case .accepted:
                accepted.append(Job(offer: offer, invoices: own, today: today))
            }
        }
        // Der größte offene Betrag zuerst, bei gleichem der ältere Auftrag.
        accepted.sort { ($0.cents, $1.offer.issueDate) > ($1.cents, $0.offer.issueDate) }
        waiting.sort { ($0.dueDate ?? .distantFuture, $0.number) < ($1.dueDate ?? .distantFuture, $1.number) }
    }

    /// Die Summe in der Überschrift einer Gruppe: immer genau die Zeilen darunter.
    struct GroupSum: Equatable, Sendable {
        let cents: Int
        /// Ein Auftrag derselben Gruppe steht schon groß oben und ist hier nicht dabei.
        let isRest: Bool
    }

    /// Erst ab zwei Zeilen: Bei einer steht der Betrag schon daneben.
    private static func sum(_ rows: [Int], isRest: Bool) -> GroupSum? {
        guard rows.count > 1 else { return nil }
        return GroupSum(cents: rows.reduce(0, +), isRest: isRest)
    }

    /// „Abrechnen“, ohne den Auftrag, der oben groß steht.
    var billSum: GroupSum? {
        var isRest = false
        if case .bill = lead { isRest = true }
        return Self.sum(otherToBill.map(\.cents), isRest: isRest)
    }

    /// „Wartet auf Antwort“, ohne das Angebot, das oben groß steht.
    var waitingSum: GroupSum? {
        var isRest = false
        if case .answer = lead { isRest = true }
        return Self.sum(otherWaiting.map(\.totals.grossCents), isRest: isRest)
    }

    /// Alles, was zugesagt und noch nicht berechnet ist, samt dem Auftrag oben.
    var toBillCents: Int { accepted.reduce(0) { $0 + max(0, $1.cents) } }
    var waitingCents: Int { waiting.reduce(0) { $0 + $1.totals.grossCents } }
    var count: Int { accepted.count + waiting.count + drafts.count + done.count }

    var lead: Lead {
        if let first = accepted.first, first.cents > 0 { return .bill(first) }
        if let first = waiting.first { return .answer(first) }
        return .none
    }

    /// Zugesagte unter dem großen; ohne großen Auftrag alle (dann ist dort nichts mehr zu berechnen).
    var otherAccepted: [Job] {
        if case .bill = lead { return Array(accepted.dropFirst()) }
        return accepted
    }

    /// Davon die mit einem Rest: die Gruppe „Abrechnen“.
    var otherToBill: [Job] { otherAccepted.filter { $0.cents > 0 } }
    /// Zugesagt, aber es bleibt nichts zu berechnen (der Rechnungsentwurf ist schon bezahlt).
    var settled: [Job] { otherAccepted.filter { $0.cents <= 0 } }

    var otherWaiting: [BillingDocument] {
        if case .answer = lead { return Array(waiting.dropFirst()) }
        return waiting
    }

    /// Alle Angebote, die gerade eine Zeile haben; das große oben hat keine.
    var rowIDs: Set<UUID> {
        Set(otherAccepted.map(\.id)).union((otherWaiting + drafts + done).map(\.id))
    }

    /// Untere Kanten nur der Zeilen, die es gerade gibt: Eine alte Messung des Auftrags, der jetzt oben steht, zählt nicht.
    func rowEnds(_ measured: [UUID: CGFloat]) -> [CGFloat] {
        let shown = rowIDs
        return measured.filter { shown.contains($0.key) }.map(\.value)
    }
}

extension BillingStore {
    var offerBoard: OfferBoard { OfferBoard(documents: documents, today: today) }
}

/// Höhe des Bildes oben auf „Angebote“: Es nimmt sich so viel Platz, dass der erste Blick unter einer ganzen Zeile endet.
enum OfferFit {
    /// Kleines iPhone (Seitenhöhe 667).
    static func isShort(_ screen: CGFloat) -> Bool { screen > 0 && screen < 720 }

    /// `visible`: vom oberen Bildschirmrand bis zur Menüleiste. `text`: alles zwischen Bild und Liste samt Hauptknopf. `rowEnds`: untere
    /// Kanten der Zeilen, gemessen ab dem Anfang der Liste. `isQuiet`: nur ein Zeichen, kein Foto und keine Wand. `isAlone`: nichts darunter.
    /// `sketch`: zwischen diesen Höhen sieht eine gemessene Wand gut aus (`WallSketch.heights`), darüber bliebe leerer Raum.
    static func height(screen: CGFloat, visible: CGFloat, text: CGFloat, rowEnds: [CGFloat], isQuiet: Bool = false, isAlone: Bool = false,
                       sketch: ClosedRange<CGFloat>? = nil) -> CGFloat {
        let page: CGFloat = screen > 0 ? screen : 812
        let isShort = Self.isShort(screen)
        let share: CGFloat = isQuiet ? 0.28 : (isShort ? 0.33 : 0.357)
        let tallest: CGFloat = sketch?.upperBound ?? .infinity
        let ideal: CGFloat = min(page * share, tallest)
        guard visible > 0, text > 0 else { return ideal.rounded(.up) }
        let usualMost: CGFloat = isShort ? 0.42 : (isQuiet ? 0.34 : 0.38)
        let aloneMost: CGFloat = isQuiet ? 0.42 : 0.56
        // Etwas Luft über der Wand ist besser als eine angeschnittene Zeile.
        let most: CGFloat = min(page * (isAlone ? aloneMost : usualMost), tallest + 24)
        let usualLeast: CGFloat = isQuiet || isShort ? 160 : 216
        let least: CGFloat = min(max(usualLeast, sketch?.lowerBound ?? 0), most)
        let room: CGFloat = visible - text
        if isAlone { return min(most, max(least, room)).rounded(.up) }
        let fitting: [CGFloat] = rowEnds.map { room - $0 }.filter { $0 >= least && $0 <= most }
        if let best = fitting.min(by: { abs($0 - ideal) < abs($1 - ideal) }) { return best.rounded(.up) }
        // Alle Zeilen passen auch unter das höchste Bild.
        if let last = rowEnds.max(), room - last > most { return most.rounded(.up) }
        // Kein Platz für eine ganze Zeile: Bild wie gedacht, aber der Hauptknopf bleibt über der Menüleiste.
        return max(least, min(ideal, room)).rounded(.up)
    }
}
