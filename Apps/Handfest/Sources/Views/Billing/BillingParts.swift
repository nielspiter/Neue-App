import SwiftUI
import PhotoCore

/// Ziel in einem Navigationsstapel: ein Dokument öffnen, oder bei einem Angebot den ganzen Auftrag im Verlauf.
struct DocRoute: Hashable {
    let id: UUID
    var isJob = false
    /// „Senden“ zum Dokument. Ein eigener Schritt im Pfad: Als `navigationDestination(isPresented:)` auf der Seite des Dokuments
    /// erzeugte SwiftUI die Seite unter Last endlos neu, sie blieb weiß.
    var sends = false
}

/// Ziel im Bereich „Kunden“.
enum CustomerRoute: Hashable {
    case customer(UUID)
    case job(UUID)
}

/// Öffnet, was hinter einem Eintrag steckt.
struct DocDestination: View {
    let route: DocRoute

    var body: some View {
        if route.sends {
            SendView(documentID: route.id)
        } else if route.isJob {
            JobTimelineView(offerID: route.id)
        } else {
            DocumentEditorView(documentID: route.id)
        }
    }
}

/// Wer gerade welchen Bereich zeigt (Menü und geöffnete Dokumente), damit z. B. „In Rechnung umwandeln“
/// direkt die neue Rechnung im Bereich Rechnungen öffnet.
@MainActor
@Observable
final class Navigator {
    var tab = "invoices"
    var invoicePath: [DocRoute] = []
    var offerPath: [DocRoute] = []
    var customerPath: [CustomerRoute] = []
    /// Gerade bezahlte Rechnung: Die Seite „… hat bezahlt.“ liegt über allem.
    var paid: PaidMoment?
    /// Eben gelöschter Kunde; das Verzeichnis bietet einige Sekunden „Rückgängig“ an.
    var removedCustomer: Customer?
    /// Neues Dokument, das gleich mit dem Aufmaß beginnen soll.
    var measureFor: UUID?
    /// Neues Dokument, das gleich mit einer eigenen Position beginnen soll.
    var writeItemFor: UUID?
    /// Bei „26/26“ lässt sich nicht erkennen, welche Zahl das Jahr ist: einmal fragen, bevor die nächste Nummer entsteht.
    var numberQuestion: BillingStore.NumberQuestion?

    func askNumberIfNeeded(_ store: BillingStore) {
        if numberQuestion == nil { numberQuestion = store.numberQuestion() }
    }

    /// Auf Unterseiten (Schreiben, Senden, Kunde) gibt es keine Menüleiste und kein Plus (Prüfbericht D1).
    var hidesBar: Bool {
        switch tab {
        case "invoices": !invoicePath.isEmpty
        case "offers": !offerPath.isEmpty
        case "customers": !customerPath.isEmpty
        default: false
        }
    }

    func removeCustomer(_ customer: Customer, from store: BillingStore) {
        store.deleteCustomer(customer.id)
        removedCustomer = customer
    }

    func restoreCustomer(in store: BillingStore) {
        if let customer = removedCustomer { store.restoreCustomer(customer) }
        removedCustomer = nil
    }

    func closeAll() {
        removedCustomer = nil
        invoicePath = []
        offerPath = []
        customerPath = []
        paid = nil
    }

    /// Nach „Als bezahlt markieren“: zeigt die Seite dazu, sobald wirklich nichts mehr offen ist.
    func celebrate(_ id: UUID, in store: BillingStore) {
        guard let doc = store.document(id), store.status(of: doc) == .paid, let last = doc.payments.last else { return }
        paid = PaidMoment(id: id, paymentID: last.id, cents: last.amountCents, date: last.date)
    }

    /// „Rückgängig“ auf der Seite „… hat bezahlt.“: Die Zahlung ist wieder weg, die Seite davor steht wie vorher da.
    func undoPaid(in store: BillingStore) {
        guard let moment = paid else { return }
        store.removePayment(moment.paymentID, from: moment.id)
        paid = nil
    }

    /// Legt „Senden“ über das geöffnete Dokument, in dem Bereich, in dem es offen ist. Zweimal getippt bleibt es bei einer Seite.
    func send(_ id: UUID) {
        let step = DocRoute(id: id, sends: true)
        if offerPath.last?.id == id {
            if offerPath.last != step { offerPath.append(step) }
        } else if invoicePath.last != step {
            invoicePath.append(step)
        }
    }

    func open(_ doc: BillingDocument) {
        if doc.kind == .offer {
            tab = "offers"
            offerPath = [DocRoute(id: doc.id)]
        } else {
            tab = "invoices"
            invoicePath = [DocRoute(id: doc.id)]
        }
    }
}

/// Eine Rechnung ist eben bezahlt worden.
struct PaidMoment: Identifiable, Hashable {
    let id: UUID
    /// Die Zahlung, mit der sie ganz bezahlt war; „Rückgängig“ nimmt genau sie zurück.
    let paymentID: UUID
    let cents: Int
    let date: Date
}

extension Int {
    /// Betrag in Cent wie auf dem Blatt, z. B. „1.234,50 €“, bricht vor dem € nicht um. Es zählt nur die Sprache der App: Mit dem Land des
    /// iPhones (deutsche App, Region USA) schriebe iOS „1,234.50 €“, die Rechnung daneben aber „1.234,50 €“.
    var euro: String { DocumentPDF.money(self) + "\u{00A0}€" }

    /// Betrag in einem Satz der App: genau wie auf dem Blatt, vor dem € ein gewöhnliches Leerzeichen.
    var euroInText: String { DocumentPDF.euro(self) }

    /// Runder Betrag ohne Nachkommastellen, z. B. „500 €“.
    var wholeEuro: String {
        (Decimal(self) / 100).formatted(.number.precision(.fractionLength(0)).locale(DocumentPDF.numberLocale)).plainSpaces + "\u{00A0}€"
    }
}

extension DocumentStatus {
    var title: String { T("status.\(rawValue)") }

    var tint: Color {
        switch self {
        case .draft, .declined, .cancelled: Palette.muted
        case .sent, .partlyPaid, .paid, .accepted: Palette.ink
        case .overdue: Palette.alert
        }
    }
}

extension DocumentKind {
    var title: String { T("kind.\(rawValue)") }
}

/// Der Zustand als farbiges Wort (offen, überfällig, bezahlt …).
struct StatusBadge: View {
    let status: DocumentStatus

    var body: some View {
        Text(status.title)
            .font(.app(.subheadline))
            .foregroundStyle(status.tint)
            .accessibilityLabel(T("status.a11y", status.title))
    }
}

/// Eine Zeile bei einem Kunden: Art und Nummer mit Zusatz links, Betrag und Zustand rechts. Der Name steht schon oben.
struct DocumentRow: View {
    let doc: BillingDocument
    var today: Date = .now
    var isLast = false

    var body: some View {
        let status = DocumentStatus.of(doc, today: today)
        LedgerRow(title: doc.kind.title, subtitle: subtitle(status), subtitleColor: status == .overdue ? Palette.alert : Palette.muted,
                  amount: doc.totals.grossCents.euro, showsDivider: !isLast) {
            StatusBadge(status: status)
        }
        .accessibilityElement(children: .combine)
    }

    private func subtitle(_ status: DocumentStatus) -> String {
        let number = doc.number
        switch status {
        case .draft: return number + " · " + T("row.draft")
        case .paid:
            if let last = doc.payments.map(\.date).max() {
                let day = ScalePen.shortDate(last)
                return number + " · " + (doc.isPaidWithSkonto ? T("row.paidSkonto", day) : T("row.paidOn", day))
            }
            return number
        case .overdue:
            if let due = doc.dueDate {
                let cal = Calendar.inApp
                let days = max(1, cal.dateComponents([.day], from: cal.startOfDay(for: due), to: cal.startOfDay(for: today)).day ?? 1)
                return number + " · " + (days == 1 ? T("start.overdueOne") : T("start.overdueDays", days))
            }
            return number
        case .partlyPaid:
            return number + " · " + T("row.partlyPaid", doc.paidCents.euro)
        case .accepted, .declined:
            return number
        case .cancelled:
            if let original = doc.cancelsNumber { return number + " · " + T("row.cancels", original) }
            return number + " · " + T("status.cancelled")
        case .sent:
            if doc.kind == .offer, let due = doc.dueDate {
                return number + " · " + T("row.validUntil", ScalePen.shortDate(due))
            }
            if let due = doc.dueDate { return number + " · " + T("row.dueOn", ScalePen.shortDate(due)) }
            return number
        }
    }
}

/// Felder einer Anschrift (Kunde oder eigene Firma).
struct PartyFields: View {
    @Binding var party: Party
    var showsTax = false

    /// Deutschland zuerst, dann die Nachbarn und die übrige EU nach Namen; ein Land aus den Kontakten bleibt wählbar.
    static func countries(with current: String) -> [String] {
        let europe = ["AT", "BE", "BG", "CH", "CY", "CZ", "DK", "EE", "ES", "FI", "FR", "GB", "GR", "HR", "HU", "IE", "IT", "LI", "LT",
                      "LU", "LV", "MT", "NL", "NO", "PL", "PT", "RO", "SE", "SI", "SK"]
        let others = Set(europe + [current]).subtracting(["DE"])
        return ["DE"] + others.sorted { DocumentPDF.countryName($0).localizedCaseInsensitiveCompare(DocumentPDF.countryName($1)) == .orderedAscending }
    }

    var body: some View {
        TextField(T("party.name"), text: $party.name)
            .textContentType(.organizationName)
        TextField(T("party.contact"), text: $party.contactPerson)
            .textContentType(.name)
        TextField(T("party.street"), text: $party.street)
            .textContentType(.fullStreetAddress)
        HStack {
            TextField(T("party.postcode"), text: $party.postcode)
                .textContentType(.postalCode)
                .keyboardType(.numbersAndPunctuation)
                .frame(maxWidth: 90)
            TextField(T("party.city"), text: $party.city)
                .textContentType(.addressCity)
        }
        if showsTax {
            Picker(T("party.country"), selection: $party.countryCode) {
                ForEach(PartyFields.countries(with: party.countryCode), id: \.self) { Text(DocumentPDF.countryName($0)).tag($0) }
            }
        }
        TextField(T("party.email"), text: $party.email)
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
        TextField(T("party.phone"), text: $party.phone)
            .textContentType(.telephoneNumber)
            .keyboardType(.phonePad)
        if showsTax {
            TextField(T("party.vatID"), text: $party.vatID)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
        }
    }
}
