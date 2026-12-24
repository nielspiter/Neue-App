import SwiftUI
import PhotoCore

/// Ziel in einem Navigationsstapel: ein Dokument öffnen.
struct DocRoute: Hashable {
    let id: UUID
}

/// Wer gerade welchen Bereich zeigt (Menü und geöffnete Dokumente), damit z. B. „In Rechnung umwandeln“
/// direkt die neue Rechnung im Bereich Rechnungen öffnet.
@MainActor
@Observable
final class Navigator {
    var tab = "invoices"
    var invoicePath: [DocRoute] = []
    var offerPath: [DocRoute] = []
    var customerPath: [UUID] = []
    /// Nur für Bildschirmfotos: Auftrag, dessen Verlauf gleich offen sein soll.
    var shotJob: UUID?

    /// Auf Unterseiten (Schreiben, Senden, Kunde) gibt es keine Menüleiste und kein Plus (Prüfbericht D1).
    var hidesBar: Bool {
        switch tab {
        case "invoices": !invoicePath.isEmpty
        case "offers": !offerPath.isEmpty
        case "customers": !customerPath.isEmpty
        default: false
        }
    }

    func closeAll() {
        invoicePath = []
        offerPath = []
        customerPath = []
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

extension Int {
    /// Betrag in Cent als Euro-Text der Gerätesprache, z. B. „1.234,50 €“.
    var euro: String { (Decimal(self) / 100).formatted(.currency(code: "EUR").locale(LanguageSettings.shared.locale)) }

    /// Runder Betrag ohne Nachkommastellen, z. B. „500 €“.
    var wholeEuro: String {
        (Decimal(self) / 100).formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(LanguageSettings.shared.locale))
    }
}

extension DocumentStatus {
    var title: String { T("status.\(rawValue)") }

    var tint: Color {
        switch self {
        case .draft, .declined, .cancelled: Palette.muted
        case .sent, .partlyPaid: Palette.ink
        case .overdue: Palette.alert
        case .paid, .accepted: Palette.limeInk
        }
    }
}

extension DocumentKind {
    var title: String { T("kind.\(rawValue)") }
}

/// Kleines farbiges Schild mit dem Zustand (offen, überfällig, bezahlt …).
struct StatusBadge: View {
    let status: DocumentStatus

    var body: some View {
        Text(status.title)
            .font(.app(.caption, .semibold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(status.tint.opacity(0.10), in: Capsule())
            .accessibilityLabel(T("status.a11y", status.title))
    }
}

/// Eine Zeile in den Listen: Kunde, Nummer und Zusatz links, Betrag und Zustand rechts.
struct DocumentRow: View {
    let doc: BillingDocument
    var today: Date = .now
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let status = DocumentStatus.of(doc, today: today)
        SideBySide(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text(doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name)
                    .font(.app(.body, .semibold))
                    .lineLimit(2)
                HStack(spacing: 6) {
                    Text(subtitle(status))
                        .font(.app(.footnote))
                        .foregroundStyle(Palette.muted)
                        .lineLimit(3)
                    if doc.kind != .invoice, doc.kind != .offer {
                        Text(doc.kind.title)
                            .font(.app(.caption2, .semibold))
                            .foregroundStyle(Palette.muted)
                    }
                }
            }
        } trailing: {
            VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 4) {
                Text(doc.totals.grossCents.euro)
                    .font(.app(.body, .bold))
                    .monospacedDigit()
                StatusBadge(status: status)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private func subtitle(_ status: DocumentStatus) -> String {
        let number = doc.number
        switch status {
        case .draft: return number + " · " + T("row.draft")
        case .paid:
            if let last = doc.payments.map(\.date).max() {
                return number + " · " + T("row.paidOn", last.formatted(.dateTime.day().month().locale(LanguageSettings.shared.locale)))
            }
            return number
        case .overdue:
            if let due = doc.dueDate {
                let cal = Calendar.current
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
                return number + " · " + T("row.validUntil", due.formatted(.dateTime.day().month().locale(LanguageSettings.shared.locale)))
            }
            if let due = doc.dueDate { return number + " · " + T("row.dueOn", due.formatted(.dateTime.day().month().locale(LanguageSettings.shared.locale))) }
            return number
        }
    }
}

/// Form-Zeile mit Beschriftung links und Wert rechts, die Summen in Formularen zeigt.
struct SumRow: View {
    let title: String
    let cents: Int
    var bold = false
    var negative = false

    var body: some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title)
        } trailing: {
            Text((negative ? -cents : cents).euro)
                .monospacedDigit()
        }
        .font(.app(.body, bold ? .bold : .regular))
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
