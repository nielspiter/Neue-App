import SwiftUI

// Bausteine für Vertrauen in das Ergebnis (Messlatte A7, A8, A11, A13, A14):
// Spanne statt Scheingenauigkeit, Sicherheitsstufe, Begründung, Quelle und Stand, nächster Schritt.
// Jeder Baustein hat mehrere Ausführungen (`style`); ohne Angabe richtet er sich nach dem Stil der App.

/// Wie sicher ist eine Aussage? Kommt meist von der KI ("high", "medium", "low").
public enum Confidence: String, Codable, CaseIterable, Sendable {
    case high, medium, low

    /// Liest auch andere Schreibweisen; Unbekanntes gilt als unsicher (nie mehr behaupten, als belegt ist).
    public init(_ raw: String?) {
        switch (raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "high", "hoch", "sicher", "certain", "sure": self = .high
        case "medium", "mittel", "moderate", "likely": self = .medium
        default: self = .low
        }
    }

    public init(from decoder: Decoder) throws {
        let raw = try? decoder.singleValueContainer().decode(String.self)
        self.init(raw)
    }

    public var title: String {
        switch self {
        case .high: return L("trust.confidence.high")
        case .medium: return L("trust.confidence.medium")
        case .low: return L("trust.confidence.low")
        }
    }

    /// Stufe als Zahl: 3 = recht sicher, 1 = unsicher.
    public var level: Int {
        switch self {
        case .high: return 3
        case .medium: return 2
        case .low: return 1
        }
    }

    public var systemImage: String {
        switch self {
        case .high: return "checkmark.seal.fill"
        case .medium: return "seal"
        case .low: return "questionmark.circle"
        }
    }

    public var tint: Color {
        switch self {
        case .high: return .green
        case .medium: return .orange
        case .low: return .secondary
        }
    }
}

/// Sicherheitsstufe einer Schätzung, optional mit Grund ("Etikett gut lesbar").
public struct ConfidenceBadge: View {
    public enum Style: Sendable {
        /// Farbige Pille mit Symbol.
        case pill
        /// Drei Punkte, gefüllt je nach Stufe.
        case dots
        /// Schmaler Balken in drei Abschnitten mit Text darunter.
        case meter
    }

    @Environment(\.theme) private var theme
    let confidence: Confidence
    let reason: String?
    let style: Style?

    public init(_ confidence: Confidence, reason: String? = nil, style: Style? = nil) {
        self.confidence = confidence
        self.reason = reason
        self.style = style
    }

    private var resolved: Style {
        if let style { return style }
        switch theme.surface {
        case .filled: return .pill
        case .outlined: return .dots
        case .elevated: return .meter
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            switch resolved {
            case .pill:
                InfoPill(confidence.title, systemImage: confidence.systemImage, tint: confidence.tint)
            case .dots:
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        ForEach(1...3, id: \.self) { step in
                            Circle()
                                .fill(step <= confidence.level ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.25)))
                                .frame(width: 9, height: 9)
                        }
                    }
                    Text(confidence.title).font(theme.font(.footnote, weight: .semibold))
                }
            case .meter:
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 4) {
                        ForEach(1...3, id: \.self) { step in
                            Capsule()
                                .fill(step <= confidence.level ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.2)))
                                .frame(height: 6)
                        }
                    }
                    .frame(maxWidth: 140)
                    Text(confidence.title).font(theme.font(.footnote, weight: .semibold))
                }
            }
            if let reason, !reason.isEmpty {
                Text(reason)
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([confidence.title, reason].compactMap { $0 }.joined(separator: ". "))
    }
}

/// Eine Schätzung als Spanne ("420–560 kcal", "18–30 €") statt als einzelne, scheingenaue Zahl.
public struct EstimateRange: View {
    public enum Style: Sendable {
        /// Große Spanne als Text, darunter die Beschriftung.
        case text
        /// Spanne als Text und Balken mit Markierung beim wahrscheinlichsten Wert.
        case bar
    }

    @Environment(\.theme) private var theme
    let low: Double
    let high: Double
    let typical: Double?
    let caption: String?
    let style: Style
    let format: (Double) -> String

    /// - Parameters:
    ///   - typical: wahrscheinlichster Wert; wird im Balken markiert.
    ///   - caption: Beschriftung, z. B. "Kalorien (geschätzt)".
    ///   - format: macht aus dem oberen Wert den Text mit Einheit, z. B. `{ "\(Int($0)) kcal" }`.
    public init(
        low: Double, high: Double, typical: Double? = nil, caption: String? = nil, style: Style = .bar,
        format: @escaping (Double) -> String
    ) {
        let ordered = [low, high].map { $0.isFinite ? $0 : 0 }.sorted()
        self.low = ordered[0]
        self.high = ordered[1]
        self.typical = typical.map { min(max($0, ordered[0]), ordered[1]) }
        self.caption = caption
        self.style = style
        self.format = format
    }

    /// "420–560 kcal": unterer Wert ohne Einheit, oberer mit.
    public static func text(low: Double, high: Double, format: (Double) -> String) -> String {
        let upper = format(high)
        guard low < high else { return upper }
        let lower = format(low)
        // Gemeinsame Einheit am Ende nur einmal zeigen.
        let unit = upper.drop { $0.isNumber || $0 == "." || $0 == "," || $0 == "-" }
        if !unit.isEmpty, lower.hasSuffix(unit) {
            return lower.dropLast(unit.count).trimmingCharacters(in: .whitespaces) + "–" + upper
        }
        return lower + "–" + upper
    }

    private var rangeText: String { Self.text(low: low, high: high, format: format) }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let caption {
                Text(caption)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            Text(rangeText)
                .font(theme.heading(.title))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if style == .bar, high > low {
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(theme.accent.opacity(0.18)).frame(height: 8)
                        if let typical {
                            Circle()
                                .fill(theme.accent)
                                .frame(width: 16, height: 16)
                                .offset(x: (proxy.size.width - 16) * CGFloat((typical - low) / (high - low)))
                        }
                    }
                    .frame(height: 16)
                }
                .frame(height: 16)
                .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Eine Aussage mit kurzer Begründung ("Zustand gut, weil keine Flecken sichtbar sind").
public struct ReasonRow: View {
    @Environment(\.theme) private var theme
    let statement: String
    let because: String
    let systemImage: String?
    let confidence: Confidence?

    public init(_ statement: String, because: String, systemImage: String? = nil, confidence: Confidence? = nil) {
        self.statement = statement
        self.because = because
        self.systemImage = systemImage
        self.confidence = confidence
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .frame(width: 24)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(statement)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                if !because.isEmpty {
                    Text(L("trust.because", because))
                        .font(theme.font(.footnote))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
            if let confidence {
                Image(systemName: confidence.systemImage)
                    .foregroundStyle(confidence.tint)
                    .accessibilityLabel(confidence.title)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Woher stammt ein Wert, und von wann? Trennt sichtbar "geschätzt" von "belegt" und "berechnet".
public struct SourceNote: View {
    public enum Kind: Sendable {
        /// Schätzung der KI aus dem Foto.
        case estimated
        /// Belegter Wert aus einer genannten Quelle (Datenbank, Tabelle, Beleg des Nutzers).
        case verified
        /// Auf dem iPhone nach festen Regeln berechnet.
        case calculated

        var title: String {
            switch self {
            case .estimated: return L("trust.kind.estimated")
            case .verified: return L("trust.kind.verified")
            case .calculated: return L("trust.kind.calculated")
            }
        }

        var systemImage: String {
            switch self {
            case .estimated: return "sparkles"
            case .verified: return "checkmark.seal"
            case .calculated: return "function"
            }
        }
    }

    @Environment(\.theme) private var theme
    let kind: Kind
    let source: String?
    let asOf: String?

    /// - Parameters:
    ///   - source: Name der Quelle, z. B. "Cardmarket" oder "Notenschlüssel Bayern"; bei `.estimated` meist `nil`.
    ///   - asOf: Stand der Daten als Text, z. B. "11/2026".
    public init(_ kind: Kind, source: String? = nil, asOf: String? = nil) {
        self.kind = kind
        self.source = source
        self.asOf = asOf
    }

    /// Stand aus einem Datum, in der Sprache des Nutzers ("28.11.2026").
    public init(_ kind: Kind, source: String? = nil, asOf date: Date) {
        self.init(kind, source: source, asOf: date.formatted(date: .numeric, time: .omitted))
    }

    /// Fertiger Text, z. B. "KI-Schätzung aus dem Foto · Quelle: Cardmarket · Stand: 11/2026".
    public var text: String {
        var parts = [kind.title]
        if let source, !source.isEmpty { parts.append(L("trust.source", source)) }
        if let asOf, !asOf.isEmpty { parts.append(L("trust.asOf", asOf)) }
        return parts.joined(separator: " · ")
    }

    public var body: some View {
        Label(text, systemImage: kind.systemImage)
            .font(theme.font(.caption))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Der eine klare nächste Schritt nach einem Ergebnis, mit Knopf.
public struct NextStepCard: View {
    @Environment(\.theme) private var theme
    let title: String
    let detail: String?
    let systemImage: String
    let actionTitle: String?
    let action: (() -> Void)?

    public init(title: String, detail: String? = nil, systemImage: String = "arrow.forward.circle.fill",
                actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.detail = detail
        self.systemImage = systemImage
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(L("trust.nextStep"))
                    .font(theme.font(.caption, weight: .semibold))
                    .foregroundStyle(theme.accent)
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: systemImage)
                        .font(.title2)
                        .foregroundStyle(theme.accent)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .font(theme.font(.headline, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        if let detail {
                            Text(detail)
                                .font(theme.font(.subheadline))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 0)
                }
                if let actionTitle, let action {
                    Button(actionTitle, action: action).buttonStyle(.secondary)
                }
            }
        }
    }
}

/// Ein Feld im Blatt "Ergänzen und neu auswerten".
public struct CorrectionField: Identifiable, Sendable {
    public var id: String { label }
    /// Beschriftung, z. B. "Marke". Wird der KI mitgeschickt.
    public let label: String
    public let placeholder: String
    /// Bisheriger Wert (von der KI erkannt), den der Nutzer ändern kann.
    public let value: String

    public init(label: String, placeholder: String = "", value: String = "") {
        self.label = label
        self.placeholder = placeholder
        self.value = value
    }
}

/// Blatt, in dem der Nutzer das Ergebnis ergänzt oder korrigiert (Marke, Material, Menge ...).
/// Einbinden mit `.sheet`; `onSubmit` an `ScanResult.reanalyze` weitergeben.
public struct CorrectionSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss

    let title: String?
    let fields: [CorrectionField]
    let allowsFreeText: Bool
    let onSubmit: ([String: String]) -> Void

    @State private var values: [String: String]
    @State private var freeText = ""

    /// - Parameters:
    ///   - title: Überschrift; `nil` = "Ergänzen oder korrigieren".
    ///   - allowsFreeText: zusätzliches freies Feld "Sonst noch etwas?".
    ///   - onSubmit: bekommt nur die geänderten Angaben.
    public init(title: String? = nil, fields: [CorrectionField], allowsFreeText: Bool = true,
                onSubmit: @escaping ([String: String]) -> Void) {
        self.title = title
        self.fields = fields
        self.allowsFreeText = allowsFreeText
        self.onSubmit = onSubmit
        var initial: [String: String] = [:]
        for field in fields { initial[field.label] = field.value }
        _values = State(initialValue: initial)
    }

    /// Nur was der Nutzer wirklich geändert oder neu eingetragen hat.
    static func changes(fields: [CorrectionField], values: [String: String], freeText: String) -> [String: String] {
        var result: [String: String] = [:]
        for field in fields {
            let value = (values[field.label] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if !value.isEmpty, value != field.value.trimmingCharacters(in: .whitespacesAndNewlines) {
                result[field.label] = value
            }
        }
        let note = freeText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !note.isEmpty { result[""] = note }
        return result
    }

    private var changes: [String: String] {
        Self.changes(fields: fields, values: values, freeText: freeText)
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(fields) { field in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(field.label)
                                .font(theme.font(.caption, weight: .semibold), premium: .note)
                                .foregroundStyle(.secondary)
                            TextField(field.placeholder, text: Binding(
                                get: { values[field.label] ?? "" },
                                set: { values[field.label] = $0 }
                            ))
                            .font(theme.font(.body), premium: .body)
                        }
                    }
                    if allowsFreeText {
                        TextField(L("correction.free"), text: $freeText, axis: .vertical)
                            .lineLimit(2...4)
                            .font(theme.font(.body), premium: .body)
                    }
                } footer: {
                    Text(L("correction.footer"))
                }
            }
            .navigationTitle(title ?? L("correction.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("discovery.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("correction.submit")) {
                        let result = changes
                        dismiss()
                        onSubmit(result)
                    }
                    .fontWeight(.semibold)
                    .disabled(changes.isEmpty)
                }
            }
        }
        .tint(theme.accent)
        .presentationDetents([.medium, .large])
    }
}
