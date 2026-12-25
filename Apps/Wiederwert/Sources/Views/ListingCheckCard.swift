import SwiftUI
import PhotoCore

/// Geprüftes Inserat in einer Karte (Stapel): zuerst der Entwurf je Plattform, dann die Angaben, dann Preis und Versand.
/// Zustand liegt beim Aufrufer, damit ein einziger Knopf darunter alles Sichere bestätigt und übergibt.
struct ListingCheckCard: View {
    @Environment(\.theme) private var theme
    let analysis: ResaleAnalysis
    /// Preis im Inserat, oder `nil`, wenn kein Preis feststeht oder die Preis-Orientierung ausgeschaltet ist.
    let price: Double?
    /// Ohne eigenen Preis: Hinweis, dass „Dir bleiben“ nach dem Festlegen erscheint.
    var priceHint: Bool = false
    let canCorrect: Bool
    @Binding var confirmed: Set<String>
    @Binding var platform: ListingPlatform
    /// Eigene Änderungen am Entwurf, Schlüssel "<plattform>.title" / "<plattform>.text".
    @Binding var edits: [String: String]
    let onChange: () -> Void
    /// Fehlende Angabe („Marke fehlt“) als Zeile in dieser Karte; Tippen öffnet das Ergänzen.
    var missingTitle: String? = nil
    /// Preis kommt aus der groben Orientierung und ist noch nicht bestätigt (Nr. 37): sichtbar markieren, Bestätigen anbieten.
    var priceIsOrientation: Bool = false
    var onConfirmPrice: (() -> Void)? = nil
    /// Paketgröße und „Versand inklusive“ des Teils; `nil` = kein Versand-Abschnitt.
    var shipping: Binding<ShippingSelection>? = nil
    /// Vorschlag für die Paketgröße aus der Art des Teils.
    var parcelSuggestion: ParcelSize = .unset
    /// WW-0005: Preisart im Entwurf, dieselbe wie in der Übergabe (`Selling.inseratPriceKind`); `nil` = Text wie bisher.
    var priceKind: PriceKind? = nil
    /// WW-0041: vom Verkäufer geänderter Titel des Teils (`StackItemEdit.customTitle`); `nil` = Vorschlag der App.
    var titleOverride: String? = nil
    /// DA-Z2-0012: Maße-Zeile des Teils (`ItemDimensions.line`), nur mit neuer Oberfläche; `nil` = keine Maße angegeben.
    var dimensionsLine: String? = nil
    /// Wird beim Kopieren aufgerufen (Teil ablegen, Zeitpunkt merken).
    let onCopied: () -> Void

    private var selection: ShippingSelection { shipping?.wrappedValue ?? ShippingSelection() }

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                // Astra 4, E4: zuerst der Text, den man einstellt; die Prüfung der Angaben folgt darunter.
                ListingDraftSection(
                    analysis: analysis,
                    // Nr. 38: Ein unbestätigter Orientierungspreis steht nicht als Einzelpreis im Entwurf.
                    price: priceIsOrientation ? nil : price,
                    confirmed: confirmed,
                    platform: $platform,
                    edits: $edits,
                    selection: selection,
                    priceKind: priceKind,
                    // WW-0011: wie die Übergabe aus dem Stapel (`Selling.handoverPayload`), nur mit neuer Oberfläche.
                    showsCategory: NewSurface.isOn,
                    titleOverride: NewSurface.isOn ? titleOverride : nil,
                    dimensionsLine: NewSurface.isOn ? dimensionsLine : nil,
                    onCopied: onCopied
                )
                Divider()
                FactsCheckSection(analysis: analysis, canCorrect: canCorrect, confirmed: $confirmed, onChange: onChange, missingTitle: missingTitle)
                Divider()
                if let price, price > 0 {
                    if priceIsOrientation {
                        // Offen bleibt offen (Nr. 37): nur die Spanne, die Zahl steht allein auf dem Knopf, der sie bestätigt.
                        VStack(alignment: .leading, spacing: 8) {
                            Label(T("check.price.orientation", Selling.orientationRangeText(analysis) ?? ""), systemImage: "exclamationmark.circle")
                                .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                                .fixedSize(horizontal: false, vertical: true)
                            if let onConfirmPrice {
                                Button(action: onConfirmPrice) {
                                    Text(T("price.step.useMid", Money.format(price, currency: analysis.price.normalized.currency)))
                                        .font(theme.font(.body, weight: .semibold))
                                        .largeTypeLineLimit(2).multilineTextAlignment(.center)  // WW-0154
                                        .frame(maxWidth: .infinity, minHeight: 32)
                                }
                                .buttonStyle(.bordered)
                                .tint(theme.accent)
                            }
                        }
                    } else {
                        KeepLinesView(
                            decision: PriceDecision(askingPrice: price, origin: .own),
                            platform: platform,
                            selection: selection,
                            currency: analysis.price.normalized.currency
                        )
                    }
                } else if priceHint {
                    Label(T("check.priceHint"), systemImage: "eurosign.circle")
                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let shipping {
                    ShippingSection(selection: shipping, suggestion: parcelSuggestion, platform: platform)
                }
            }
        }
    }
}

/// „Dir bleiben“ für alle Plattformen mit demselben eigenen Preis (Astra 4, E8). Ohne gewählte Paketgröße steht
/// „vor Versandkosten“ statt einer scheinbar fertigen Summe; die Rechnung erscheint erst, wenn das Porto feststeht.
struct KeepLinesView: View {
    @Environment(\.theme) private var theme
    let decision: PriceDecision?
    let platform: ListingPlatform
    let selection: ShippingSelection
    var currency: String = "EUR"

    var body: some View {
        let lines = PriceStep.keepLines(decision, selection: selection, currency: currency)
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(lines) { line in
                    Text(line.platform.name + ": " + line.text)
                        .font(theme.font(.footnote))
                        .foregroundStyle(line.platform == platform ? Color.primary : Color.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let calculation = PriceStep.calculation(decision, platform: platform, selection: selection, currency: currency) {
                    Text(calculation)
                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Der Entwurf, wie er eingestellt wird: Plattformreiter, Titel und die ersten Zeilen der Beschreibung, jeweils mit „Ändern“.
struct ListingDraftSection: View {
    @Environment(\.theme) private var theme
    let analysis: ResaleAnalysis
    /// Einzelpreis im Entwurf; `nil` = kein Preis im Text.
    let price: Double?
    let confirmed: Set<String>
    @Binding var platform: ListingPlatform
    /// Eigene Änderungen am Entwurf, Schlüssel "<plattform>.title" / "<plattform>.text".
    @Binding var edits: [String: String]
    var selection: ShippingSelection = ShippingSelection()
    /// WW-0005: Preisart im Entwurf; `nil` = Text wie bisher.
    var priceKind: PriceKind? = nil
    /// WW-0011: Kategorie der Plattform im Entwurf (nur mit `NewSurface.isOn`); `false` = Text wie bisher.
    var showsCategory: Bool = false
    /// WW-0041: geänderter Titel des Teils (nur mit neuer Oberfläche); `nil` = Vorschlag der App.
    var titleOverride: String? = nil
    var dimensionsLine: String? = nil
    /// Wird beim Kopieren aufgerufen (Teil ablegen, Zeitpunkt merken).
    let onCopied: () -> Void

    @State private var copied: String?
    @State private var editing: String?
    @State private var showAll = false

    private var allConfirmed: Bool { Selling.requiredFacts(analysis).allSatisfy { confirmed.contains($0.id) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(T("plan.listing"), systemImage: "doc.text")
                .font(theme.font(.body, weight: .semibold))
            Picker(T("check.platform"), selection: $platform) {
                ForEach(ListingPlatform.allCases) { Text($0.name).tag($0) }
            }
            .adaptiveSegments()
            let draft = Selling.listing(analysis, for: platform, price: price, shipping: Selling.shipping, confirmed: confirmed,
                                        parcelLine: Selling.parcelListingLine(Selling.shippingPlan(selection, platform: platform), choice: Selling.shipping),
                                        priceKind: priceKind,
                                        categoryLine: showsCategory ? PlatformCategory.listingLine(analysis, confirmed: confirmed, platform: platform) : nil,
                                        titleOverride: titleOverride, dimensionsLine: dimensionsLine)
            copyBlock(label: T("plan.listing.title"), key: platform.rawValue + ".title", draft: draft.title, isTitle: true)
            copyBlock(label: T("plan.listing.text"), key: platform.rawValue + ".text", draft: draft.text, isTitle: false)
            if let copied {
                Text(copied).font(theme.font(.footnote)).foregroundStyle(theme.accent)
            }
        }
    }

    private func copyBlock(label: String, key: String, draft: String, isTitle: Bool) -> some View {
        let isEditing = editing == key
        let raw = edits[key] ?? draft
        // WW-0014: Mängel bleiben im kopierten Text, auch nach eigenen Änderungen (nur mit neuer Oberfläche).
        let text = isTitle || isEditing ? raw : Selling.ensuringFlaws(in: raw, analysis: analysis, confirmed: confirmed)
        return VStack(alignment: .leading, spacing: 8) {
            LargeTypeRow(spacing: 12) {  // WW-0154
                Text(label).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                Spacer(minLength: 0)
                Button {
                    Haptics.tick()
                    if isEditing { editing = nil } else { editing = key; if edits[key] == nil { edits[key] = draft } }
                } label: {
                    Label(isEditing ? T("check.done") : T("check.edit"), systemImage: isEditing ? "checkmark" : "pencil")
                        .font(theme.font(.footnote))
                        .tapTarget()
                }
                .tint(theme.accent)
                // VoiceOver: „Titel: Ändern“ statt zweimal nur „Ändern“.
                .accessibilityLabel(label + ": " + (isEditing ? T("check.done") : T("check.edit")))
                Button {
                    // WW-0076: nur dieses Gerät, mit Ablauf; den Besitzer (Teil und Plattform) merkt `onCopied`.
                    BoerseClipboard.write(text)
                    Haptics.tick()
                    onCopied()
                    copied = T("plan.copied", label)
                    // WW-0153 (A19): auch VoiceOver hört, dass kopiert ist.
                    Announce.say(Announce.copiedText(field: label))
                    Task {
                        try? await Task.sleep(nanoseconds: 1_800_000_000)
                        copied = nil
                    }
                } label: {
                    Label(T("plan.copy"), systemImage: "doc.on.doc")
                        .font(theme.font(.footnote))
                        // WW-0185 (Bedienhilfen-Prüfung): gesperrt nicht das blasse System-Grau, sondern lesbares Zweitgrau.
                        .foregroundStyle(allConfirmed ? theme.accent : Color.quietText)
                        .tapTarget()
                }
                .tint(theme.accent)
                .disabled(!allConfirmed)
                .accessibilityLabel(T("plan.copy.a11y", label))
            }
            if isEditing {
                TextEditor(text: Binding(get: { edits[key] ?? draft }, set: { edits[key] = $0 }))
                    .font(theme.font(.body))
                    .accessibilityLabel(label)
                    .frame(minHeight: isTitle ? 60 : 160)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else if isTitle {
                Text(text)
                    .font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                // Die ersten drei Zeilen reichen als Blick aufs Inserat; der ganze Text auf Wunsch.
                Text(text)
                    .font(theme.font(.body))
                    .lineLimit(showAll ? nil : 3)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    showAll.toggle()
                } label: {
                    Text(T(showAll ? "draft.less" : "draft.more"))
                        .font(theme.font(.footnote))
                        .tapTarget(alignment: .leading)
                }
                .tint(theme.accent)
            }
        }
    }
}

/// Angaben prüfen: Zustand mit Mängeln und unsichere Angaben stehen immer da, sichere Einzelbelege sind aufklappbar.
struct FactsCheckSection: View {
    @Environment(\.theme) private var theme
    let analysis: ResaleAnalysis
    let canCorrect: Bool
    @Binding var confirmed: Set<String>
    let onChange: () -> Void
    /// Fehlende Angabe („Marke fehlt“) als Zeile; Tippen öffnet das Ergänzen.
    var missingTitle: String? = nil
    /// WW-0004, nur mit `NewSurface.isOn`: gesetzt = Marke, Größe und Zustand als Auswahlzeilen (`FactPickRows`);
    /// bekommt die gewählte Zustandsstufe. `nil` = bisherige Abhak-Liste unverändert.
    var pickCondition: ((String) -> Void)? = nil
    /// WW-0011, nur zusammen mit `pickCondition` (also nur mit `NewSurface.isOn`): gewählte Plattform; bei Kleinanzeigen
    /// und Vinted steht darunter die Kategorie als Auswahlzeile (`PlatformCategoryRow`). `nil` = keine Zeile.
    var platform: ListingPlatform? = nil

    /// Belege aufgeklappt; für Belegbilder mit `-shotFactsOpen YES` von Anfang an.
    @State private var proofsOpen = UserDefaults.standard.bool(forKey: "shotFactsOpen")

    private var facts: [CheckedFact] {
        // Mit Auswahlzeilen stehen Marke, Größe und Zustand dort, nicht noch einmal als Abhak-Zeile.
        Selling.factsToConfirm(analysis).filter { pickCondition == nil || !FactPick.fieldIDs.contains($0.id) }
    }
    /// Immer sichtbar: Zustand mit Mängeln und alles Unsichere.
    private var visible: [CheckedFact] { facts.filter { !$0.isInfo && ($0.id == "condition" || $0.isUnsure) } }
    /// Aufklappbar: sichere Angaben mit Fundstelle im Foto.
    private var proofs: [CheckedFact] { facts.filter { !$0.isInfo && !$0.isUnsure && $0.id != "condition" } }
    private var infos: [CheckedFact] { facts.filter(\.isInfo) }

    var body: some View {
        if NewSurface.isOn { showcase } else { oldList }
    }

    /// „Schaufenster“: je Angabe eine Zeile mit Haarlinie; Belegtes mit der Pille „Bestätigen“. Die Seite heißt schon „Angaben“.
    private var showcase: some View {
        let rows = visible + proofs
        return VStack(alignment: .leading, spacing: 0) {
            if let pickCondition {
                FactPickRows(analysis: analysis, canCorrect: canCorrect, confirmed: $confirmed, onChange: onChange, onGrade: pickCondition)
                if let platform, PlatformCategory.supports(platform) {
                    RowLine()
                    PlatformCategoryRow(analysis: analysis, platform: platform, confirmed: $confirmed)
                }
            }
            ForEach(rows) { fact in
                if pickCondition != nil || fact.id != rows.first?.id { RowLine() }
                FactConfirmRow(fact: fact, isOn: confirmed.contains(fact.id)) {
                    if confirmed.contains(fact.id) { confirmed.remove(fact.id) } else { confirmed.insert(fact.id) }
                }
            }
            if !infos.isEmpty {
                Text(infos.map(\.value).joined(separator: ", "))
                    .font(.footnote).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            if let missingTitle, pickCondition == nil {
                RowLine()
                Button(action: onChange) { ShowcaseRow(title: missingTitle, value: T("ads.fill"), open: true) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("result.labelHint.body"))
            }
            if canCorrect {
                QuietPill(label: T("check.change"), action: onChange).padding(.top, 14)
            }
        }
    }

    private var oldList: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !NewSurface.isOn {
                Label(T("check.title.short"), systemImage: "checklist")
                    .font(theme.font(.body, weight: .semibold))
            }
            if let pickCondition {
                FactPickRows(analysis: analysis, canCorrect: canCorrect, confirmed: $confirmed, onChange: onChange, onGrade: pickCondition)
                if let platform, PlatformCategory.supports(platform) {
                    Divider()
                    PlatformCategoryRow(analysis: analysis, platform: platform, confirmed: $confirmed)
                }
            }
            ForEach(visible) { fact in
                toggleRow(fact)
            }
            if !proofs.isEmpty {
                DisclosureGroup(isExpanded: $proofsOpen) {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(proofs) { fact in
                            toggleRow(fact)
                        }
                    }
                    .padding(.top, 8)
                } label: {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: proofs.allSatisfy { confirmed.contains($0.id) } ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(proofs.allSatisfy { confirmed.contains($0.id) } ? Color.doneMark : Color.secondary)
                            .accessibilityHidden(true)  // WW-0155: Stand als Wert statt Symbolname
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("check.proofs")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            Text(proofs.map(\.value).joined(separator: " · "))
                                .font(theme.font(.body)).foregroundStyle(Color.primary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    // WW-0159: Stand der Belege, nicht „Antippen“ (der Tipp klappt nur auf).
                    .accessibilityValue(proofs.allSatisfy { confirmed.contains($0.id) } ? T("check.proofs.done") : T("check.proofs.open"))
                }
                .tint(theme.link)
                .quietDisclosure()
            }
            if !infos.isEmpty {
                // Fehlendes (z. B. Material) als kurze Nebenzeile: nichts zu bestätigen, kommt nicht ins Inserat.
                Text(infos.map(\.value).joined(separator: " · "))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Mit Auswahlzeilen bietet die Zeile „Marke“ das Ergänzen selbst an.
            if let missingTitle, pickCondition == nil {
                Button(action: onChange) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "plus.circle").font(.title3).foregroundStyle(theme.accent).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(missingTitle).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            Text(T("check.missing.tap")).font(theme.font(.body)).foregroundStyle(theme.accent)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: PremiumMetrics.tapTarget)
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
                        .font(theme.font(.body, weight: .semibold))
                        .tapTarget(alignment: .leading)
                }
                .tint(theme.link)
            }
            // Den Knopf, von dem der Satz spricht, gibt es nur in der bisherigen Oberfläche.
            if !NewSurface.isOn {
                Text(T("check.body.short")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func toggleRow(_ fact: CheckedFact) -> some View {
        let isOn = confirmed.contains(fact.id)
        return Button {
            Haptics.tick()
            if isOn { confirmed.remove(fact.id) } else { confirmed.insert(fact.id) }
        } label: {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? Color.doneMark : Color.secondary)
                VStack(alignment: .leading, spacing: 4) {
                    Text(fact.label).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    Text(fact.value).font(theme.font(.body)).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if let hint = fact.hint {
                        Text(hint).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if fact.isUnsure && !isOn {
                        Text(T("check.unsure")).font(theme.font(.footnote)).foregroundStyle(Color.openText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(minHeight: PremiumMetrics.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(fact.label + ": " + fact.value)
        .accessibilityValue(isOn ? T("check.ok") : T("check.tap"))
    }
}

/// Eine Tatsache vom Foto: links was es ist und woher Etikami es hat, rechts „Bestätigen“, danach Haken und „bestätigt“ (ein Tipp nimmt
/// es zurück).
struct FactConfirmRow: View {
    let fact: CheckedFact
    let isOn: Bool
    let onToggle: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        let unsure = fact.isUnsure && !isOn
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(fact.value).font(.body).foregroundStyle(style.primaryText.color)
                Text(unsure ? T("check.unsure") : fact.hint ?? T("check.proofs")).font(.subheadline)
                    .foregroundStyle(unsure ? style.accentText.color : style.secondaryText.color)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(fact.label + ": " + fact.value)
            .accessibilityValue(isOn ? T("check.ok") : T("check.tap"))
            if !large { Spacer(minLength: 0) }
            if isOn {
                Button { Haptics.tick(); onToggle() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(style.accentText.color)
                        Text(T("facts.confirmed")).font(.subheadline).foregroundStyle(style.secondaryText.color)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(fact.value + ", " + T("facts.confirmed"))
            } else {
                QuietPill(label: T("facts.confirm"), spoken: T("facts.confirm") + ": " + fact.value, action: onToggle)
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
    }
}

/// Übergabe an die Plattform: Text in die Zwischenablage (manche Apps übernehmen nur das Foto) und Teilen-Menü.
@MainActor
enum ListingHandover {
    /// `owner`: Teil und Plattform, zu denen der Text gehört (`Selling.clipboardOwner`), damit er beim nächsten Teil
    /// nicht in einem fremden Entwurf landet (W-12).
    static func items(title: String, text: String, photo: UIImage?, owner: String) -> [Any] {
        items(title: title, text: text, photos: photo.map { [$0] } ?? [], owner: owner)
    }

    /// WW-0076: Der Text, der in der Zwischenablage liegt (und beim Öffnen der Plattform neu kopiert wird).
    static func clipboardText(title: String, text: String) -> String { title + "\n\n" + text }

    /// WW-0040: mehrere Fotos, in dieser Reihenfolge vor dem Text. Mit einem Foto genau wie bisher.
    static func items(title: String, text: String, photos: [UIImage], owner: String) -> [Any] {
        HandoverClipboard.copy(clipboardText(title: title, text: text), owner: owner)
        let items: [Any] = photos + [clipboardText(title: title, text: text)]
        return items
    }
}
