import SwiftUI
import Vision
import PhotoCore

/// FM1: Wählt der Verkäufer eine andere Zustandsstufe, gilt die Schätzung noch für die alte. Die App rechnet dann nie selbst
/// eine neue Zahl aus: Sie sagt, für welche Stufe der Preis gilt, und bietet eine echte neue Auswertung an, wo der Kern sie kennt.
enum Revaluation {
    /// Stufe, für die die Schätzung gemacht wurde; `nil`, wenn sie zur gewählten Stufe passt oder es keine Schätzung gibt.
    static func pricedGrade(_ analysis: ResaleAnalysis) -> String? {
        guard !analysis.isOwnEntry, !analysis.price.isZero, let priced = analysis.pricedGrade,
              priced != analysis.condition.grade, !FactPick.gradeTitle(priced).isEmpty else { return nil }
        return priced
    }

    /// „Der Preis ist für „Sehr gut“ geschätzt, nicht für „Stark getragen“.“
    static func hint(_ analysis: ResaleAnalysis) -> String? {
        pricedGrade(analysis).map { T("revalue.hint", FactPick.gradeTitle($0), analysis.condition.title) }
    }

    /// Betrifft der Hinweis den gezeigten Preis? Ein selbst eingetippter Preis, einer wie beim letzten Verkauf und die bewusste
    /// Wahl „ohne Preis“ hängen nicht an der Schätzung.
    static func concerns(_ decision: PriceDecision?, preselected: Bool) -> Bool {
        guard let decision, !preselected else { return true }
        return decision.origin == .chosen || decision.origin == .orientation
    }

    /// Dasselbe für ein Teil im Stapel, solange es noch nicht online ist.
    static func concerns(_ item: ClosetItem, showPrice: Bool) -> Bool {
        guard item.stage < .listed else { return false }
        guard Selling.stackPrice(of: item) != nil else { return Video12Offer.suggestedPrice(of: item, showPrice: showPrice) != nil }
        return item.origin == .chosen || item.origin == .orientation
    }

    /// Neu auswerten geht nur während der Aufnahme (Kern) und nur, solange das Teil nicht bewusst abgelegt ist: Sonst läge es danach
    /// zweimal im Stapel.
    static func isOffered(canReanalyze: Bool, isSaved: Bool, autoSaved: Bool) -> Bool {
        canReanalyze && (!isSaved || autoSaved)
    }

    /// Was der Verkäufer selbst geändert hat, mit den Feldnamen des Korrektur-Blatts (Kern: `user_correction`).
    static func additions(size: String, grade: String?, original: String) -> [String: String] {
        var result: [String: String] = [:]
        let size = size.trimmingCharacters(in: .whitespacesAndNewlines)
        if !size.isEmpty { result[T("correct.size")] = size }
        if let grade, grade != original, !FactPick.gradeTitle(grade).isEmpty { result[T("correct.condition")] = FactPick.gradeTitle(grade) }
        return result
    }
}

/// Hinweis beim Preis; mit `onRevalue` steht darunter der Weg zu einer echten neuen Schätzung.
struct RevalueNote: View {
    let analysis: ResaleAnalysis
    var onRevalue: (() -> Void)? = nil

    var body: some View {
        if let hint = Revaluation.hint(analysis) {
            VStack(alignment: .leading, spacing: 0) {
                Text(hint + (onRevalue == nil ? " " + T("revalue.own") : ""))
                    .font(.subheadline).foregroundStyle(Color.openText)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if let onRevalue {
                    TextButton(T("revalue.button", analysis.condition.title), systemImage: "arrow.clockwise", action: onRevalue)
                        .accessibilityIdentifier("revalue")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// FM2: Marke unsicher oder nicht erkannt. Das Etikett wird fotografiert und auf dem iPhone gelesen; nur der Text, den der
/// Verkäufer danach sieht und bestätigt, geht als seine Ergänzung in die neue Auswertung derselben Fotos (kein weiteres Gratis-Teil).
/// Das Foto vom Etikett wird weder gesendet noch gespeichert.
enum LabelText {
    /// Der Kern kürzt alle Ergänzungen zusammen auf 280 Zeichen; so bleibt Platz für Größe und Zustand.
    static let limit = 160

    static func isAsked(_ analysis: ResaleAnalysis, confirmed: Set<String>) -> Bool {
        guard analysis.isUsable, !analysis.isOwnEntry, ItemShape.of(analysis) == .wearable,
              !confirmed.contains(FactPick.Field.brand.rawValue), !confirmed.contains(FactPick.noneID(.brand)) else { return false }
        return isMissing(analysis) || analysis.brandConfidence == "low"
    }

    static func isMissing(_ analysis: ResaleAnalysis) -> Bool {
        analysis.item.brand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Gelesene Zeilen in einer: ohne leere und doppelte, höchstens `limit` Zeichen, nie mitten in einer Zeile gekürzt.
    static func joined(_ lines: [String]) -> String {
        var seen = Set<String>()
        var result = ""
        for line in lines.map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) }) where !line.isEmpty {
            guard seen.insert(line.lowercased()).inserted else { continue }
            let next = result.isEmpty ? line : result + ", " + line
            guard next.count <= limit else { break }
            result = next
        }
        return result
    }

    static func additions(_ text: String) -> [String: String] {
        let value = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
        return value.isEmpty ? [:] : [T("label.field"): value]
    }

    /// Läuft nur auf dem iPhone (Vision). Leer, wenn nichts zu lesen ist.
    static func read(_ jpeg: Data) -> String {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        // Markennamen sind keine Wörter aus dem Wörterbuch.
        request.usesLanguageCorrection = false
        request.automaticallyDetectsLanguage = true
        try? VNImageRequestHandler(data: jpeg, options: [:]).perform([request])
        return joined((request.results ?? []).compactMap { $0.topCandidates(1).first?.string })
    }
}

/// Zeile „Marke nicht sicher erkannt – Etikett fotografieren“ mit Kamera und Bestätigung des gelesenen Textes.
struct LabelScanRow: View {
    let isMissing: Bool
    let onText: (String) -> Void
    @State private var showsCamera = false
    @State private var photo: UIImage?
    @State private var text = ""
    @State private var confirms = false
    @State private var unreadable = false
    @State private var reading = false

    var body: some View {
        Button { showsCamera = true } label: {
            ShowcaseRow(title: T(isMissing ? "result.labelHint.brand" : "result.brandUnsure"), value: T(reading ? "label.reading" : "label.scan"), open: true)
        }
        .buttonStyle(.plain)
        .disabled(reading)
        .accessibilityIdentifier("labelScan")
        // Erst nach dem Schließen der Kamera lesen: Sonst käme die Rückfrage, während die Kamera noch davor liegt.
        .fullScreenCover(isPresented: $showsCamera, onDismiss: { read() }) {
            RetakeCamera { image in photo = image }.ignoresSafeArea()
        }
        .alert(T("label.confirm.title"), isPresented: $confirms) {
            TextField(T("label.field"), text: $text)
            Button(T("label.confirm.send")) { if !LabelText.additions(text).isEmpty { onText(text) } }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("label.confirm.body"))
        }
        .alert(T("label.unreadable.title"), isPresented: $unreadable) {
            Button(T("label.again")) { showsCamera = true }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("label.unreadable.body"))
        }
    }

    private func read() {
        guard let image = photo else { return }
        photo = nil
        reading = true
        Task { @MainActor in
            let found = await Task.detached(priority: .userInitiated) { () -> String in
                image.jpegData(compressionQuality: 0.9).map { LabelText.read($0) } ?? ""
            }.value
            reading = false
            text = found
            if found.isEmpty { unreadable = true } else { confirms = true }
        }
    }
}
