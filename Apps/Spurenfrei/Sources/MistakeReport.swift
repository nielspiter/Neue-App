import Foundation

/// "Fehler melden": ein vorbereiteter Text mit Produkt, Urteil und gelesenem Text, ohne Foto und ohne Allergenprofil
/// (nur die Treffer des Urteils stehen darin, weil der Nutzer sie selbst sieht und mitschickt).
/// Ist eine Support-Adresse hinterlegt, öffnet der Knopf eine Mail an sie. Solange keine Adresse eingetragen ist
/// (`address == nil`, die Adresse trägt der Inhaber ein), teilt der Knopf denselben Text über das Teilen-Menü,
/// z. B. an den Hersteller oder die Allergie-Praxis. Nie ein Weg ins Leere.
enum MistakeReport {
    /// Support-Adresse der App. Noch nicht festgelegt: nicht raten, nicht erfinden.
    static let address: String? = nil

    /// Eine brauchbare Adresse: nicht leer, mit "@".
    static func isValid(_ address: String?) -> Bool {
        guard let trimmed = address?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
        return !trimmed.isEmpty && trimmed.contains("@") && !trimmed.contains(" ")
    }

    static func subject(productName: String) -> String {
        productName.isEmpty ? T("mistake.subject.unnamed") : T("mistake.subject", productName)
    }

    /// Der Text der Meldung: Produkt, Urteil mit Treffern, gelesene Zutaten, Spuren-Satz, Stand der Liste.
    static func body(analysis: AllergenAnalysis, verdict: Verdict, verdictTitle: String, productName: String, brand: String,
                     date: Date = .now) -> String {
        var lines: [String] = [T("mistake.intro"), ""]
        let product = [brand, productName].filter { !$0.isEmpty }.joined(separator: " · ")
        lines.append(T("mistake.product", product.isEmpty ? T("check.unnamed.label") : product))
        lines.append(T("mistake.date", date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened).inAppCalendar)))
        let hits = verdict.hits.map { "\($0.title) (\($0.status.title))" }.joined(separator: ", ")
        lines.append(T("mistake.verdict", hits.isEmpty ? verdictTitle : verdictTitle + ": " + hits))
        if !analysis.ingredients.isEmpty {
            lines.append("")
            lines.append(T("report.ingredients") + ":")
            for ingredient in analysis.ingredients {
                if let translation = ingredient.shownTranslation {
                    lines.append("- \(ingredient.text) (\(translation))")
                } else {
                    lines.append("- \(ingredient.text)")
                }
            }
        }
        let traces = analysis.tracesOriginal.isEmpty ? analysis.tracesStatement : analysis.tracesOriginal
        if !traces.isEmpty {
            lines.append("")
            lines.append(traces)
        }
        lines.append("")
        lines.append(T("mistake.stand", AllergenTable.stand))
        lines.append(T("mistake.what"))
        return lines.joined(separator: "\n")
    }

    /// mailto-Link mit Betreff und Text, oder `nil` ohne gültige Adresse.
    static func mailURL(address: String? = MistakeReport.address, subject: String, body: String) -> URL? {
        guard isValid(address), let address else { return nil }
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = address.trimmingCharacters(in: .whitespacesAndNewlines)
        parts.queryItems = [URLQueryItem(name: "subject", value: subject), URLQueryItem(name: "body", value: body)]
        return parts.url
    }
}
