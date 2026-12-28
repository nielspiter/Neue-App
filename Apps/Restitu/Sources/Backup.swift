import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Eine Akte als Datei-Eintrag. Neue Felder immer optional ergänzen, damit ältere Sicherungen lesbar bleiben.
struct CaseRecord: Codable, Equatable {
    var uuid: UUID
    var createdAt: Date
    var kind: String
    var stage: String
    var counterparty: String
    var reference: String
    var origin: String?
    var destination: String?
    var via: String?
    var travelDate: Date?
    var travelDay: String?
    var passengerName: String?
    var bookingCode: String?
    var amountLow: Double?
    var amountHigh: Double?
    var reasonKeys: String?
    var sourceKey: String?
    var sentAt: Date?
    var remindedAt: Date?
    var conciliationAt: Date?
    var paidAt: Date?
    var paidAmount: Double?
    var rejectedAt: Date?
    var proceedingID: String?
    var address: String?
    var customerNumber: String?
    var registeredAt: Date?
    var notes: String?
    var disruption: String?
    var delayMinutes: Int?
    var ticketPrice: Double?
    var ticketKind: String?
    var persons: Int?
    var coTravellers: String?
    var iban: String?
    var letterText: String?
    var reminderText: String?
    var input: String?
    var changedAt: Date?
    var companyAddress: String?
    var letterLang: String?
    var letterStamp: String?
    var reminderStamp: String?
    var letterDay: Date?
    var reminderDay: Date?
    var shared: String?
    var oldLetters: String?
    var letterWasShared: Bool?
    var reminderWasShared: Bool?
    /// Angehängte Fotos und PDF, erst seit dem 28.12.2026.
    var receipts: [ReceiptRecord]?

    init(_ c: CaseFile) {
        uuid = c.uuid; createdAt = c.createdAt; kind = c.kindRaw; stage = c.stageRaw
        counterparty = c.counterparty; reference = c.reference; origin = c.origin; destination = c.destination; via = c.via
        travelDate = c.travelDate; travelDay = c.travelDay; passengerName = c.passengerName; bookingCode = c.bookingCode
        amountLow = c.amountLow; amountHigh = c.amountHigh; reasonKeys = c.reasonKeysRaw; sourceKey = c.sourceKey
        sentAt = c.sentAt; remindedAt = c.remindedAt; conciliationAt = c.conciliationAt; paidAt = c.paidAt; paidAmount = c.paidAmount
        rejectedAt = c.rejectedAt; proceedingID = c.proceedingID; address = c.address; customerNumber = c.customerNumber
        registeredAt = c.registeredAt; notes = c.notes; disruption = c.disruptionRaw; delayMinutes = c.delayMinutes
        ticketPrice = c.ticketPrice; ticketKind = c.ticketKindRaw; persons = c.persons; coTravellers = c.coTravellers; iban = c.iban
        letterText = c.letterText; reminderText = c.reminderText
        input = c.inputRaw; changedAt = c.changedAt; companyAddress = c.companyAddress; letterLang = c.letterLang
        letterStamp = c.letterStamp; reminderStamp = c.reminderStamp; letterDay = c.letterDay; reminderDay = c.reminderDay
        shared = c.sharedRaw; oldLetters = c.oldLettersRaw
        letterWasShared = c.letterWasShared; reminderWasShared = c.reminderWasShared
    }

    func makeCase() -> CaseFile {
        let c = CaseFile(kind: CaseKind(rawValue: kind) ?? .flight, counterparty: counterparty, reference: reference, createdAt: createdAt)
        c.uuid = uuid
        c.stageRaw = (Deadlines.Stage(rawValue: stage) ?? .draft).rawValue
        c.origin = origin ?? ""; c.destination = destination ?? ""; c.via = via ?? ""
        c.travelDate = travelDate; c.travelDay = travelDay ?? ""
        c.passengerName = passengerName ?? ""; c.bookingCode = bookingCode ?? ""
        c.amountLow = amountLow ?? 0; c.amountHigh = amountHigh ?? 0
        c.reasonKeysRaw = reasonKeys ?? ""; c.sourceKey = sourceKey ?? ""
        c.sentAt = sentAt; c.remindedAt = remindedAt; c.conciliationAt = conciliationAt
        c.paidAt = paidAt; c.paidAmount = paidAmount ?? 0; c.rejectedAt = rejectedAt
        c.proceedingID = proceedingID ?? ""; c.address = address ?? ""; c.customerNumber = customerNumber ?? ""
        c.registeredAt = registeredAt; c.notes = notes ?? ""
        c.disruptionRaw = disruption ?? ""; c.delayMinutes = delayMinutes
        c.ticketPrice = ticketPrice ?? 0; c.ticketKindRaw = ticketKind ?? ""
        c.persons = min(max(persons ?? 1, 1), 9); c.coTravellers = coTravellers ?? ""; c.iban = iban ?? ""
        c.letterText = letterText ?? ""; c.reminderText = reminderText ?? ""
        c.inputRaw = input ?? ""; c.changedAt = changedAt; c.companyAddress = companyAddress ?? ""; c.letterLang = letterLang ?? ""
        c.letterStamp = letterStamp ?? ""; c.reminderStamp = reminderStamp ?? ""; c.letterDay = letterDay; c.reminderDay = reminderDay
        c.sharedRaw = shared ?? ""; c.oldLettersRaw = oldLetters ?? ""
        c.letterWasShared = letterWasShared ?? false; c.reminderWasShared = reminderWasShared ?? false
        return c
    }
}

/// Sicherung aller Akten als Datei. Der Nutzer wählt den Ort selbst; die App schickt nichts weg.
struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    private struct Form: Codable {
        var app = "Restitu"
        var version = 1
        var cases: [CaseRecord]
    }

    let data: Data

    /// `receipts`: Belege je Akte (`ReceiptStore.records`).
    init(cases: [CaseFile], receipts: [UUID: [ReceiptRecord]] = [:]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let records = cases.map { file -> CaseRecord in
            var record = CaseRecord(file)
            record.receipts = receipts[file.uuid].flatMap { $0.isEmpty ? nil : $0 }
            return record
        }
        data = (try? encoder.encode(Form(cases: records))) ?? Data()
    }

    init(configuration: ReadConfiguration) throws {
        guard let contents = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        data = contents
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: data) }

    /// Akten aus einer Sicherung; nil, wenn es keine Restitu-Sicherung ist.
    static func read(_ data: Data) -> [CaseRecord]? {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let form = try? decoder.decode(Form.self, from: data), form.app == "Restitu" else { return nil }
        return form.cases
    }
}
