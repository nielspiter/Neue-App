import SwiftUI
import PhotoCore

/// Geprüftes Inserat: Angaben bestätigen, Plattform wählen (die zuletzt genutzte ist vorausgewählt),
/// Titel und Text je Plattform. Zustand liegt beim Aufrufer, damit ein einziger Knopf „Stimmt, übergeben“ reicht.
struct ListingCheckCard: View {
    @Environment(\.theme) private var theme
    let analysis: ResaleAnalysis
    /// Preis im Inserat, oder `nil`, wenn die Preis-Schätzung ausgeschaltet ist.
    let price: Double?
    /// Ohne eigenen Preis: Hinweis, dass „Dir bleiben“ nach dem Festlegen erscheint.
    var priceHint: Bool = false
    let canCorrect: Bool
    @Binding var confirmed: Set<String>
    @Binding var platform: ListingPlatform
    /// Eigene Änderungen am Entwurf, Schlüssel "<plattform>.title" / "<plattform>.text".
    @Binding var edits: [String: String]
    let onChange: () -> Void
    /// Fehlende Angabe („Größe fehlt“) als Zeile in dieser Karte; Tippen öffnet das Ergänzen.
    var missingTitle: String? = nil
    /// Preis kommt aus der groben Orientierung und ist noch nicht bestätigt (Nr. 37): sichtbar markieren, Bestätigen anbieten.
    var priceIsOrientation: Bool = false
    var onConfirmPrice: (() -> Void)? = nil
    /// Paketgröße und „Versand inklusive“ des Teils; `nil` = kein Versand-Abschnitt.
    var shipping: Binding<ShippingSelection>? = nil
    /// Vorschlag für die Paketgröße aus der Art des Teils.
    var parcelSuggestion: ParcelSize = .unset
    /// Wird beim Kopieren aufgerufen (Teil ablegen, Zeitpunkt merken).
    let onCopied: () -> Void

    @State private var copied: String?
    @State private var editing: String?

    private var facts: [CheckedFact] { Selling.factsToConfirm(analysis) }
    private var selection: ShippingSelection { shipping?.wrappedValue ?? ShippingSelection() }
    private var allConfirmed: Bool { Selling.requiredFacts(analysis).allSatisfy { confirmed.contains($0.id) } }

    var body: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Label(T("check.title"), systemImage: "checklist")
                    .font(theme.heading(.headline))
                Text(T("check.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(facts) { fact in
                    factRow(fact)
                }
                if let missingTitle {
                    // Gleiches Raster wie die Angaben darüber (Design-Prüfung Punkt 16): Kreis, Beschriftung, Wert.
                    Button(action: onChange) {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "plus.circle").font(.title3).foregroundStyle(theme.accent)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(missingTitle).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                                Text(T("check.missing.tap")).font(theme.font(.body)).foregroundStyle(theme.accent)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(T("check.missing.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("result.labelHint.body"))
                }
                if canCorrect {
                    Button {
                        onChange()
                    } label: {
                        Label(T("check.change"), systemImage: "pencil")
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                    .tint(theme.accent)
                }
                Divider()
                Picker(T("check.platform"), selection: $platform) {
                    ForEach(ListingPlatform.allCases) { Text($0.name).tag($0) }
                }
                .pickerStyle(.segmented)
                if let price, price > 0 {
                    // Gebühren und Porto je Plattform aus dem Kern (Stand Marketplaces.feesAsOf).
                    let proceeds = Selling.proceeds(price: price, platform: platform, selection: selection)
                    if priceIsOrientation {
                        // Design-Prüfung Punkt 1: eine kurze Aussage, der Knopf in eigener Zeile darunter. So bricht nichts um.
                        VStack(alignment: .leading, spacing: 8) {
                            Label(T("check.price.orientation", Selling.orientationRangeText(analysis) ?? ""), systemImage: "exclamationmark.circle")
                                .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(Color.openText)
                                .fixedSize(horizontal: false, vertical: true)
                            if let onConfirmPrice {
                                Button(action: onConfirmPrice) {
                                    Text(T("check.price.confirmAmount", Money.format(price)))
                                        .font(theme.font(.subheadline, weight: .semibold))
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.bordered)
                                .tint(theme.accent)
                            }
                        }
                    }
                    if priceIsOrientation {
                        // Nr. 38: aus unbestätigter Orientierung keine einzelne Zahl für „Dir bleiben“.
                        Label(T("check.proceeds.afterConfirm"), systemImage: "eurosign.circle")
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        VStack(alignment: .leading, spacing: 2) {
                            Label(Selling.proceedsText(proceeds), systemImage: "eurosign.circle")
                                .font(theme.font(.footnote, weight: .semibold))
                            Text(Selling.proceedsCalculation(proceeds, platform: platform.name))
                                .font(theme.font(.caption)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                } else if priceHint {
                    Label(T("check.priceHint"), systemImage: "eurosign.circle")
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let shipping {
                    ShippingSection(selection: shipping, suggestion: parcelSuggestion, platform: platform)
                }
                let draft = Selling.listing(analysis, for: platform, price: price, shipping: Selling.shipping, confirmed: confirmed,
                                            parcelLine: Selling.parcelListingLine(Selling.shippingPlan(selection, platform: platform), choice: Selling.shipping))
                copyBlock(label: T("plan.listing.title"), key: "\(platform.rawValue).title", draft: draft.title)
                copyBlock(label: T("plan.listing.text"), key: "\(platform.rawValue).text", draft: draft.text)
                if let copied {
                    Text(copied).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(theme.accent)
                }
            }
        }
    }

    @ViewBuilder
    private func factRow(_ fact: CheckedFact) -> some View {
        if fact.isInfo {
            // Nur Hinweis (z. B. „Material wird nicht genannt“): kein Kreis, nichts zu bestätigen.
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "minus.circle").font(.title3).foregroundStyle(.tertiary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(fact.label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Text(fact.value).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
        } else {
            toggleRow(fact)
        }
    }

    private func toggleRow(_ fact: CheckedFact) -> some View {
        let isOn = confirmed.contains(fact.id)
        return Button {
            Haptics.tick()
            if isOn { confirmed.remove(fact.id) } else { confirmed.insert(fact.id) }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? Color.green : Color.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(fact.label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Text(fact.value).font(theme.font(.body)).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if let hint = fact.hint {
                        Text(hint).font(theme.font(.caption)).foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if fact.isUnsure && !isOn {
                        Text(T("check.unsure")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(Color.openText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(fact.label): \(fact.value)")
        .accessibilityValue(isOn ? T("check.ok") : T("check.tap"))
    }

    private func copyBlock(label: String, key: String, draft: String) -> some View {
        let text = edits[key] ?? draft
        let isEditing = editing == key
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 14) {
                Text(label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                Spacer()
                Button {
                    Haptics.tick()
                    if isEditing { editing = nil } else { editing = key; if edits[key] == nil { edits[key] = draft } }
                } label: {
                    Label(isEditing ? T("check.done") : T("check.edit"), systemImage: isEditing ? "checkmark" : "pencil")
                        .font(theme.font(.caption, weight: .semibold))
                }
                .tint(theme.accent)
                Button {
                    UIPasteboard.general.string = text
                    Haptics.tick()
                    onCopied()
                    copied = T("plan.copied", label)
                    Task {
                        try? await Task.sleep(nanoseconds: 1_800_000_000)
                        copied = nil
                    }
                } label: {
                    Label(T("plan.copy"), systemImage: "doc.on.doc")
                        .font(theme.font(.caption, weight: .semibold))
                }
                .tint(theme.accent)
                .disabled(!allConfirmed)
                .accessibilityLabel(T("plan.copy.a11y", label))
            }
            if isEditing {
                TextEditor(text: Binding(get: { edits[key] ?? draft }, set: { edits[key] = $0 }))
                    .font(theme.font(.subheadline))
                    .frame(minHeight: key.hasSuffix(".title") ? 60 : 160)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            } else {
                Text(text)
                    .font(theme.font(.subheadline))
                    .foregroundStyle(allConfirmed ? .primary : .secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Übergabe an die Plattform: Text in die Zwischenablage (manche Apps übernehmen nur das Foto) und Teilen-Menü.
enum ListingHandover {
    static func items(title: String, text: String, photo: UIImage?) -> [Any] {
        UIPasteboard.general.string = title + "\n\n" + text
        var items: [Any] = [title + "\n\n" + text]
        if let photo { items.insert(photo, at: 0) }
        return items
    }
}
