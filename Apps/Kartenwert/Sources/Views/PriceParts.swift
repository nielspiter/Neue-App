import SwiftUI
import SwiftData
import PhotoCore

/// Der Preis eines Stücks: erst, was die Zahl heißt (Marktpreis, der Zustand steckt nicht darin), dann groß die Zahl, daneben die Skala der
/// letzten 30 Tage. Darunter leise die Quelle mit Stand und als Knopf der Weg zu verkauften Karten. Die Quelle antippen erklärt,
/// wie der Preis entsteht, und führt zum Beleg. Ohne belegten Preis steht dort „Preis unbekannt“, nie eine geschätzte Zahl.
struct PriceBlock: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.kwOnColor) private var isOnColor
    let basis: Valuation.PriceBasis
    let currency: String
    var isLoading = false
    /// Die Karte hat sichtbare Spuren; dann nennt die Erklärung zum Preis das.
    var isWorn = false
    /// Satz statt eines Preises.
    var unknownText = T("price.unknown.detail")
    /// Schriftgröße des Betrags.
    var size: CGFloat = 84
    /// Verkaufte Karten zum Vergleichen; steht beim Marktpreis unter der Quelle.
    var soldURL: URL?
    /// Die Karte ist keine englische: Dann steht direkt an der Zahl, dass der Preis auch die Sprache nicht berücksichtigt.
    var isOtherLanguage = false
    /// Ohne Verbindung: gleich noch einmal fragen, der Weg steht direkt unter dem Grund.
    var onRetry: (() -> Void)?
    @State private var showsSource = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isLoading {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(T("live.loading")).font(KWStyle.body(17)).foregroundStyle(KWStyle.quiet(isOnColor))
                }
                .frame(minHeight: 64)
            } else if let unit = basis.unit {
                if case .market(_, let quote) = basis {
                    meaning
                    amount(unit, isTight: true)
                    // In sehr großer Schrift Abstand: Skala und Text kleben sonst aneinander.
                    source(quote).padding(.top, typeSize.isAccessibilitySize ? 12 : 0)
                    if let soldURL { SoldItemsLink(title: T("sold.cards"), url: soldURL, isPill: true).padding(.bottom, isOnColor ? 16 : 6) }
                } else {
                    amount(unit)
                    line(basis.stamp).padding(.top, 2)
                }
            } else {
                Text(T(basis == .open ? "price.open.title" : "price.unknown.title"))
                    .font(KWStyle.head(30))
                    .tracking(-0.6)
                    .padding(.bottom, 6)
                line(basis == .open ? T("price.open.detail") : unknownText, isQuiet: true)
                if let onRetry, basis != .open {
                    Button(coreText("common.retry"), action: onRetry).buttonStyle(.kwLink)
                }
            }
        }
        .foregroundStyle(KWStyle.fg)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(isPresented: $showsSource) {
            if case .market(_, let quote) = basis {
                PriceSourceSheet(quote: quote, note: Self.note(basis, isWorn: isWorn) ?? "")
                    .environment(\.kwOnColor, false)
                    // Die Seite dahinter ist auch im hellen Modus dunkel; das Blatt soll dann ganz dunkel sein, nicht halb.
                    .preferredColorScheme(isOnColor ? .dark : nil)
            }
        }
    }

    /// Leerraum über und unter den Ziffern, der zur Schrift gehört und bei der großen Zahl wie eine Lücke wirkt; er entfällt zum Teil.
    static func trim(_ size: CGFloat) -> (top: CGFloat, bottom: CGFloat) { (size * 0.08, size * 0.18) }

    /// Zahl und Skala nebeneinander; passt das nicht, steht die Skala darunter. `isTight`: Darüber steht, was die Zahl heißt, darunter die Quelle.
    @ViewBuilder
    private func amount(_ unit: Double, isTight: Bool = false) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let trim: (top: CGFloat, bottom: CGFloat) = isTight && !isLarge ? Self.trim(size) : (top: 0, bottom: 0)
        let number = BigNumber(text: PriceWords.short(basis, currency: currency), size: isLarge ? 56 : size)
        if case .market(_, let quote) = basis, let range = quote.range {
            let scale = PriceScale(value: unit, range: range, currency: currency)
            if isLarge {
                number
                scale.padding(.top, 6)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) {
                        number.fixedSize()
                        Spacer(minLength: 0)
                        scale.frame(width: 142)
                    }
                    .padding(.bottom, -trim.bottom)
                    VStack(alignment: .leading, spacing: 6) {
                        number
                        scale.frame(maxWidth: 260)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.top, -trim.top)
            }
        } else {
            number.padding(.top, -trim.top).padding(.bottom, -trim.bottom)
        }
    }

    static func meaningKey(isOtherLanguage: Bool) -> String {
        isOtherLanguage ? "price.market.short.language" : "price.market.short"
    }

    /// Woraus die Spanne besteht und dass die Quelle nicht nach Zustand trennt. Keine der drei Datenbanken nennt einen Zustand zu ihrem Preis.
    static func note(_ basis: Valuation.PriceBasis, isWorn: Bool) -> String? {
        guard case .market(_, let quote) = basis else { return nil }
        guard quote.range != nil else { return T(isWorn ? "live.caveat.condition" : "price.market.single") }
        let range = T("price.range.note") + " "
        return range + (isWorn ? T("live.caveat.condition") : T("price.market.single") + ". " + T("price.range.condition"))
    }

    private func line(_ text: String, isQuiet: Bool = false) -> some View {
        Text(text)
            .font(KWStyle.body(15, relativeTo: .subheadline, fitting: text))
            .foregroundStyle(isQuiet ? KWStyle.quiet(isOnColor) : KWStyle.fg)
    }

    /// Größe des Satzes am Preis: in sehr großer Schrift höchstens 26, damit er kleiner bleibt als der Kartenname.
    private static func meaningSize(isLarge: Bool) -> CGFloat {
        let size = KWStyle.scaled(15, .subheadline)
        return isLarge ? min(size, 26) : size
    }

    /// Was die Zahl heißt, direkt darüber.
    private var meaning: some View {
        Text(T(Self.meaningKey(isOtherLanguage: isOtherLanguage)))
            .font(.system(size: Self.meaningSize(isLarge: typeSize.isAccessibilitySize), weight: .semibold))
            .foregroundStyle(KWStyle.fg)
    }

    /// Quelle und Stand, leise und nie verkleinert; antippen erklärt den Preis.
    private func source(_ quote: LiveQuote) -> some View {
        let stamp = quote.stamp
        // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
        let arrow = Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold)
        return Button { showsSource = true } label: {
            (Text(stamp) + arrow)
                .font(KWStyle.body(13, relativeTo: .footnote, fitting: stamp, width: KWStyle.narrowest - 40))
                .foregroundStyle(KWStyle.quiet(isOnColor))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(stamp)
        .accessibilityHint(T("price.how"))
    }
}

/// Wie der Preis entsteht: woraus die Spanne besteht, was nicht eingerechnet ist, die Quelle und der Weg zum Beleg.
struct PriceSourceSheet: View {
    @Environment(\.dismiss) private var dismiss
    let quote: LiveQuote
    let note: String

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(note).font(KWStyle.body(17))
                    KWHairline()
                    Text(quote.stamp).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    if let link = quote.link {
                        Link(destination: link) {
                            (Text(T("live.proof", quote.source)) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "arrow.up.right")).fontWeight(.bold))
                                .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                                .multilineTextAlignment(.leading)
                                .foregroundStyle(KWStyle.fg)
                                .frame(minHeight: 44, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel(T("live.proof", quote.source))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(KWStyle.fg)
                .padding(KWStyle.side)
            }
            .kwScreen()
            .navigationTitle(T("price.how"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Spanne der letzten 30 Tage: die Linie mit dem Marktpreis als blauem Strich, darunter der niedrigste und der höchste Betrag.
struct PriceScale: View {
    @Environment(\.kwOnColor) private var isOnColor
    let value: Double
    let range: ClosedRange<Double>
    let currency: String

    var body: some View {
        let ends = rangeEnds(range, currency: currency)
        VStack(alignment: .leading, spacing: 1) {
            Text(T("price.range.title")).foregroundStyle(KWStyle.quiet(isOnColor)).minimumScaleFactor(0.7)
            scale
            HStack(spacing: 6) {
                Text(ends.low)
                Spacer(minLength: 0)
                Text(ends.high)
            }
            .foregroundStyle(KWStyle.fg)
            .monospacedDigit()
            .minimumScaleFactor(0.6)
        }
        .lineLimit(1)
        .font(KWStyle.body(13, relativeTo: .footnote, fitting: T("price.range.title")))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("price.range.title") + ", " + rangeText(range, currency: currency))
    }

    /// Lage des Marktpreises auf der Linie, 0 bis 1.
    static func share(_ value: Double, in range: ClosedRange<Double>) -> Double {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0.5 }
        return min(max((value - range.lowerBound) / span, 0), 1)
    }

    private var scale: some View {
        GeometryReader { proxy in
            let width = proxy.size.width, middle = proxy.size.height / 2
            let line = isOnColor ? Color.white.opacity(0.45) : KWStyle.scale
            Capsule().fill(line).frame(width: width, height: 2).position(x: width / 2, y: middle)
            // Endstriche: Hier hört die Spanne auf.
            Capsule().fill(line).frame(width: 2, height: 10).position(x: 1, y: middle)
            Capsule().fill(line).frame(width: 2, height: 10).position(x: width - 1, y: middle)
            Capsule().fill(isOnColor ? Color.white : KWStyle.ac).frame(width: 3, height: 20)
                .position(x: 1.5 + (width - 3) * CGFloat(Self.share(value, in: range)), y: middle)
        }
        .frame(height: 20)
    }
}

/// Zustand als Einschätzung: links der Weg zur Nahansicht, rechts „Ändern“.
struct ConditionRow: View {
    @Environment(\.kwOnColor) private var isOnColor
    @Environment(\.dynamicTypeSize) private var typeSize
    let condition: CardCondition
    /// Die vier Noten folgen: normal als eigene Zeile darunter (`InspectionScores`), in großer Schrift hier als Satz.
    var showsScores = false
    let onInspect: () -> Void
    let onEdit: () -> Void

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            Button(action: onInspect) { texts.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityHint(condition.hasScores ? T("cond.look") : T("fix.title"))
            Button(T("fix.short"), action: onEdit)
                .buttonStyle(.kwPill)
                .fixedSize()
                .accessibilityLabel(T("fix.title"))
        }
        .foregroundStyle(KWStyle.fg)
    }

    private var texts: some View {
        let line = T("result.conditionLine", condition.word), room = KWStyle.narrowest - 30
        let detail = Self.detail(condition, showsScores: showsScores, isLarge: typeSize.isAccessibilitySize)
        // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
        let arrow = Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold)
        return VStack(alignment: .leading, spacing: 0) {
            Text(line)
                .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: line, width: room))
            (Text(detail) + arrow)
                .font(KWStyle.body(15, relativeTo: .subheadline, fitting: detail, width: room)).foregroundStyle(KWStyle.quiet(isOnColor))
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(line + ", " + detail)
    }

    /// Die leise Zeile unter dem Zustand: „Vom Foto geschätzt“. Hat ihn der Nutzer eingestellt und folgen Noten vom Foto, steht die schwächste dabei.
    static func detail(_ condition: CardCondition, showsScores: Bool, isLarge: Bool) -> String {
        guard showsScores, condition.hasScores else { return origin(condition) }
        let isOwn = condition.isOwn == true
        if !isLarge {
            guard isOwn else { return origin(condition) }
            let part = InspectionPart.weakest(condition)
            // Nur im Deutschen bleibt der Name mitten im Satz groß.
            let name = AppLang.current() == "de" ? part.title : part.title.lowercased()
            return T("cond.byYou.scores", name, part.score(condition))
        }
        // Hat der Nutzer den Zustand selbst eingestellt, gehören die Noten vom Foto nicht darunter.
        return isOwn ? origin(condition) : origin(condition) + ". " + InspectionPart.sentence(condition)
    }

    /// Wer den Zustand bestimmt hat.
    static func origin(_ condition: CardCondition) -> String {
        if condition.isUnknown { return T("cond.noPhoto") }
        return T(condition.isOwn == true ? "cond.byYou" : "cond.byPhoto")
    }
}

/// Große, sehr leichte Zahl: Summe oder Preis.
struct BigNumber: View {
    let text: String
    var size: CGFloat = 52

    var body: some View {
        Text(text)
            .font(KWStyle.number(size))
            .tracking(size * -0.03)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

/// Was man zum Preis noch wissen sollte: was nicht genau passt, die Summe mehrerer Stücke.
struct PriceNotes: View {
    @Environment(\.kwOnColor) private var isOnColor
    let basis: Valuation.PriceBasis
    let currency: String
    var quantity = 1
    /// Die Datenbank trennt nicht nach Sprache, die Karte ist aber keine englische.
    var languageCaveat: String?
    /// Marktpreis neben einem eigenen Preis.
    var alsoMarket: LiveQuote?
    var tip: String?

    var body: some View {
        let lines = Self.lines(basis: basis, currency: currency, quantity: quantity, languageCaveat: languageCaveat, alsoMarket: alsoMarket, tip: tip)
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(lines, id: \.self) { Text($0) }
                // Auch der Marktpreis neben dem eigenen Preis hat seinen Beleg.
                if let quote = alsoMarket, let link = Self.proofLink(basis: basis, alsoMarket: alsoMarket) {
                    Link(destination: link) {
                        (Text(T("live.proof", quote.source)) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "arrow.up.right")).fontWeight(.bold))
                            .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(KWStyle.fg)
                            .frame(minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(T("live.proof", quote.source))
                }
            }
            .font(KWStyle.body(15, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.quiet(isOnColor))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Beleg zum zusätzlich genannten Marktpreis; nur wenn er auch als Zeile dasteht.
    static func proofLink(basis: Valuation.PriceBasis, alsoMarket: LiveQuote?) -> URL? {
        guard case .own = basis else { return nil }
        return alsoMarket?.link
    }

    static func lines(basis: Valuation.PriceBasis, currency: String, quantity: Int, languageCaveat: String?, alsoMarket: LiveQuote?, tip: String?) -> [String] {
        guard let unit = basis.unit else { return [] }
        var lines: [String] = []
        if quantity > 1 { lines.append(TN("detail.total", quantity, quantity, valueText(unit * Double(quantity), currency: currency))) }
        if case .market = basis {
            if let languageCaveat { lines.append(languageCaveat) }
        } else if let alsoMarket {
            lines.append(T("price.alsoMarket", valueText(alsoMarket.trend, currency: alsoMarket.currency), alsoMarket.stamp))
        }
        if let tip { lines.append(tip) }
        return lines
    }
}

/// Textlink mit Pfeil: öffnet die Suche nach verkauften Stücken bei eBay im Browser.
struct SoldItemsLink: View {
    @Environment(\.kwOnColor) private var isOnColor
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let url: URL
    /// Als ruhige Fläche wie „Ändern“, wenn darüber nur Text steht; in sehr großer Schrift nur auf farbigem Grund, sonst als Textlink.
    var isPill = false

    var body: some View {
        let hasShape = isPill && (isOnColor || !typeSize.isAccessibilitySize)
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        Link(destination: url) {
            // Der Pfeil gehört zum letzten Wort und bricht mit ihm um.
            (Text(title) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "arrow.up.right")).fontWeight(.bold))
            .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
            .multilineTextAlignment(.leading)
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, hasShape ? 18 : 0)
            .padding(.vertical, hasShape && isOnColor ? 6 : 0)
            .frame(minHeight: 44, alignment: .leading)
            .background {
                if hasShape, isOnColor {
                    // Mit heller Kante, damit die Taste auf dem dunklen Grund klar begrenzt ist.
                    shape.fill(Color.white.opacity(0.16)).overlay { shape.strokeBorder(Color.white.opacity(0.6), lineWidth: 1.5) }
                } else if hasShape {
                    Capsule().fill(KWStyle.soft)
                }
            }
            .contentShape(Rectangle())
        }
        .accessibilityLabel(title)
        .accessibilityHint(T("sold.footnote"))
    }
}

/// Hinweis, wenn etwas an der Echtheit auffällt: schwarz umrandet, damit er vor allem anderen auffällt.
/// Bestätigt nichts und schließt nichts aus, sondern sagt, wer es prüfen kann.
struct AuthenticityNote: View {
    let authenticity: Authenticity
    /// Gesetzt bei Münzen; ihr Nennwert ist kein Preis.
    var coin: CoinFacts?
    /// „Ich habe sie prüfen lassen“; nur bei Stücken der Sammlung.
    var onChecked: (() -> Void)?
    /// Die Seite führt mit einem Knopf zu `DoubtSheet`; wer prüfen kann, steht dann dort, hier nur, dass ein Foto nichts klärt.
    var isShort = false

    /// Was auffiel (ohne Beträge) und wer das Stück prüfen kann.
    static func lines(_ authenticity: Authenticity, isCoin: Bool, coin: CoinFacts? = nil) -> [String] {
        let note = Valuation.remark(authenticity.note, of: coin)
        return [note.isEmpty ? T(isCoin ? "coin.authenticity.body" : "result.authenticity.body") : note,
                T(isCoin ? "coin.authenticity.who" : "result.authenticity.who")]
    }

    private var shown: [String] {
        let all = Self.lines(authenticity, isCoin: coin != nil, coin: coin)
        return isShort ? Array(all.prefix(1)) + [T("doubt.photo")] : all
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(T("result.authenticity"), systemImage: "exclamationmark.circle.fill")
                .font(KWStyle.body(20, weight: .semibold, relativeTo: .title3))
                .accessibilityAddTraits(.isHeader)
            ForEach(shown, id: \.self) { Text($0).font(KWStyle.body(15, relativeTo: .subheadline)) }
            if let onChecked { Button(T("checked.button"), action: onChecked).buttonStyle(.kwLink) }
        }
        .foregroundStyle(KWStyle.fg)
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(KWStyle.fg, lineWidth: 1.5).allowsHitTesting(false)
        }
    }
}

/// So lässt man eine auffällige Karte prüfen: vergleichen, Fachmann fragen, Ergebnis eintragen. Die App selbst prüft nichts.
struct DoubtSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onChecked: (Date) -> Void
    @State private var showsDate = false
    @State private var date: Date?

    private static let steps = ["doubt.step.compare", "result.authenticity.who", "doubt.step.enter"]

    var body: some View {
        NavigationStack {
            KWPage(top: 4) {
                ForEach(Self.steps.indices, id: \.self) { index in
                    if index > 0 { KWHairline() }
                    HStack(alignment: .firstTextBaseline, spacing: 14) {
                        Text(index + 1, format: .number).font(KWStyle.figure(22, relativeTo: .title2)).foregroundStyle(KWStyle.mute)
                        Text(T(Self.steps[index])).font(KWStyle.body(17))
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 14)
                    .accessibilityElement(children: .combine)
                }
            } dock: {
                Button(T("checked.button")) { showsDate = true }.buttonStyle(.kwFilled)
            }
            .navigationTitle(T("result.authenticity"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
        .tint(KWStyle.fg)
        .sheet(isPresented: $showsDate, onDismiss: finish) { CheckedSheet(date: nil) { date = $0 } }
        .presentationDetents([.medium, .large])
    }

    /// Erst wenn das Datum gesichert ist, schließt sich auch dieses Blatt.
    private func finish() {
        guard let date else { return }
        onChecked(date)
        dismiss()
    }
}

/// Auffälliges Stück der Sammlung: erst der Hinweis, nach der Angabe des Besitzers „Laut Besitzer geprüft am …“. Die App sagt nie „echt“.
struct AuthenticityState: View {
    let authenticity: Authenticity
    var coin: CoinFacts?
    let checkedAt: Date?
    /// `nil` = noch nicht in der Sammlung, dann nur der Hinweis.
    var onChange: ((Date?) -> Void)?
    @State private var showsDate = false

    var body: some View {
        Group {
            if let checkedAt {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(T("checked.line", dateText(checkedAt))).font(KWStyle.body(15, relativeTo: .subheadline))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button(T("fix.short")) { showsDate = true }.buttonStyle(.kwLink)
                }
                .foregroundStyle(KWStyle.fg)
            } else {
                AuthenticityNote(authenticity: authenticity, coin: coin, onChecked: onChange == nil ? nil : { showsDate = true })
            }
        }
        .sheet(isPresented: $showsDate) { CheckedSheet(date: checkedAt) { onChange?($0) } }
    }
}

/// Wann der Besitzer das Stück hat prüfen lassen.
struct CheckedSheet: View {
    @Environment(\.dismiss) private var dismiss
    let isNew: Bool
    let onSave: (Date?) -> Void
    @State private var date: Date

    init(date: Date?, onSave: @escaping (Date?) -> Void) {
        isNew = date == nil
        self.onSave = onSave
        _date = State(initialValue: date ?? .now)
    }

    var body: some View {
        NavigationStack {
            KWPage(top: 12) {
                VStack(alignment: .leading, spacing: 12) {
                    DatePicker(T("checked.date"), selection: $date, in: ...Date.now, displayedComponents: .date)
                        .environment(\.locale, AppLang.locale)
                        .font(KWStyle.body(17))
                    Text(T("checked.hint")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    if !isNew { Button(T("checked.remove")) { finish(nil) }.buttonStyle(.kwLink) }
                }
            } dock: {
                Button(T("common.save")) { finish(date) }.buttonStyle(.kwFilled)
            }
            .navigationTitle(T("checked.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }

    private func finish(_ value: Date?) {
        onSave(value)
        dismiss()
    }
}

/// „Gilt dein Preis von 110 € noch?“ Der eine Hauptknopf behält ihn, der leise darunter entfernt ihn. Nichts verschwindet vor der Antwort.
struct PriceQuestion: View {
    let text: String
    /// Der fragliche Betrag; er steht auf dem Hauptknopf.
    let amount: String
    /// `true` = behalten.
    let onAnswer: (Bool) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(text)
                .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: text))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 12)
            Button(T("keep.yes", amount)) { onAnswer(true) }.buttonStyle(.kwFilled)
            Button(T("keep.no")) { onAnswer(false) }.buttonStyle(.kwCenteredLink)
        }
        .foregroundStyle(KWStyle.fg)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }
}

/// Lohnt sich Grading? Gerechnet wird nur mit dem Preis der Karte und dem Preis, den der Nutzer selbst bei verkauften
/// Karten mit Note gefunden hat.
struct GradingSection: View {
    @Bindable var card: CollectedCard
    let analysis: CardAnalysis
    let onChange: () -> Void
    @AppStorage("kartenwert.gradingCost") private var gradingCost: Double = Valuation.gradingCost

    var body: some View {
        let raw = card.priceBasis.unit
        VStack(alignment: .leading, spacing: 12) {
            if raw == nil {
                text(T("grading.needsPrice"))
            } else {
                text(T("grading.how"))
                if !Valuation.remark(analysis.grading.expectedGrade).isEmpty {
                    text(T("grading.expected", Valuation.remark(analysis.grading.expectedGrade)))
                }
                if let url = Valuation.gradedItemsURL(analysis) { SoldItemsLink(title: T("grading.sold"), url: url) }
                AmountField(label: T("grading.price"), currency: card.currencyCode, value: card.gradedPrice) { value in
                    card.setGradedPrice(value)
                    onChange()
                }
                if card.hasDoubt {
                    // Kein Urteil, solange die Echtheit offen ist.
                    text(T("result.authenticity.who"))
                } else if let raw, let advice = Valuation.gradingAdvice(raw: raw, graded: card.gradedPrice, cost: gradingCost) {
                    KWHairline()
                    Text(title(advice.verdict))
                        .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                        .foregroundStyle(advice.verdict == .worthIt ? KWStyle.gain : KWStyle.fg)
                    let sum = T("grading.sum", money(card.gradedPrice, currency: card.currencyCode), valueText(raw, currency: card.currencyCode),
                                money(gradingCost, currency: card.currencyCode), signedMoney(advice.netGain, currency: card.currencyCode))
                    text(sum)
                    text(T("grading.limits"))
                    if let date = card.gradedPriceAt { text(T("price.own.detail", dateText(date))) }
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(KWStyle.fg)
    }

    private func text(_ value: String) -> some View {
        Text(value).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
    }

    private func title(_ verdict: Valuation.GradingVerdict) -> String {
        switch verdict {
        case .worthIt: return T("grading.worth")
        case .maybe: return T("grading.maybe")
        case .notWorth: return T("grading.not")
        }
    }
}

/// „+45 €“ oder „−12 €“.
func signedMoney(_ value: Double, currency: String) -> String {
    (value < 0 ? "−" : "+") + valueText(abs(value), currency: currency)
}

/// Kopf der Wertseite: was die Sammlung wert ist, wie viel davon seit dem Anfang der Linie dazukam, gleich darunter die Linie, woraus sich
/// die Summe zusammensetzt (Linie heute und Stücke ohne Verlauf) und groß die Karten, deren Preis sich bewegt hat, jede mit ihrem Zuwachs.
struct ValueHistoryChart: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let summary: Valuation.Summary
    /// Karten der Linie und ihre Monatswerte (mindestens zwei).
    let steady: [CollectedCard]
    let points: [Valuation.MonthValue]
    /// So breit darf die wertvollste Karte höchstens werden.
    var cardWidth: CGFloat = 140

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            // Neue Gestaltung: „für 6 von 8 Stück“ entfällt, was fehlt, steht in einer Zeile unter der Linie.
            ValueHeadline(summary: summary, rise: rise, scope: isBold && rest != nil ? "" : scope)
            HistoryLine(points: points, isLarge: isLarge, isStrong: isBold)
                .padding(.top, isBold ? 12 : 4)
                .accessibilityHint(Self.names(steady))
            parts
            ValueMovers(steady: steady, cardWidth: cardWidth)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, isLarge ? 32 : 26)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Neue Gestaltung: Die Linie führt, die Karten darunter sind kleiner.
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// „+17 € seit Juli“
    private var rise: String {
        let change = shownAmount(points.last?.value ?? 0) - shownAmount(points.first?.value ?? 0)
        return T("history.since", signedMoney(change, currency: "EUR"), Self.monthLabel(points.first?.date ?? .now))
    }

    /// Stücke, aus denen die Linie besteht.
    private var included: Int { steady.reduce(0) { $0 + $1.pieces } }

    /// Für wie viele Stücke der Zuwachs gilt; leer, wenn alle in der Linie stecken.
    private var scope: String {
        included < summary.pieceCount ? T("history.pieces", included, summary.pieceCount) : ""
    }

    /// Was in der Summe steht, aber nicht in der Linie. Gerechnet aus den gezeigten Beträgen: Linie und Rest ergeben die Summe.
    static func rest(summary: Valuation.Summary, included: Int, last: Double) -> (count: Int, value: Double)? {
        let count = summary.pricedCount - included, value = shownAmount(summary.value) - shownAmount(last)
        return count > 0 && value > 0 ? (count, value) : nil
    }

    /// `nil`: Alles steckt in der Linie, oder die Summe steht in einer anderen Währung.
    private var rest: (count: Int, value: Double)? {
        summary.currency == "EUR" ? Self.rest(summary: summary, included: included, last: points.last?.value ?? 0) : nil
    }

    /// Woraus die Summe besteht, unter der Linie: „● 6 Stück mit Verlauf“ (der Betrag steht schon am Ende der Linie) und „○ 2 Stück ohne Verlauf  64 €“. Der blaue Punkt ist
    /// derselbe wie am Ende der Linie. Steckt alles in der Linie, steht hier nichts.
    @ViewBuilder
    private var parts: some View {
        if let rest, isBold {
            part(TN("history.outside", rest.count), rest.value, isLine: false)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        } else if let rest {
            VStack(spacing: 4) {
                part(TN("history.with", included), nil, isLine: true)
                part(TN("history.without", rest.count), rest.value, isLine: false)
            }
            .fixedSize(horizontal: false, vertical: true)
            // Klar getrennt von den Monatsnamen darüber.
            .padding(.top, 20)
        }
    }

    private func part(_ title: String, _ value: Double?, isLine: Bool) -> some View {
        // In sehr großer Schrift höchstens 26, damit beides nebeneinander passt.
        let size = min(KWStyle.scaled(15, .subheadline), 26)
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().strokeBorder(isLine ? KWStyle.ac : KWStyle.scale, lineWidth: isLine ? 5 : 2)
                .frame(width: 10, height: 10)
                .accessibilityHidden(true)
            Text(title).font(.system(size: size)).foregroundStyle(KWStyle.mute)
            Spacer(minLength: 4)
            if let value {
                Text(valueText(value)).font(.system(size: size, weight: .semibold)).monospacedDigit().fixedSize()
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Karten, die sich bewegt haben

    static func moversTitle(_ changes: [Double]) -> String {
        if changes.allSatisfy({ $0 > 0 }) { return "history.up" }
        return changes.allSatisfy { $0 < 0 } ? "history.down" : "history.moved"
    }

    /// Breite der wertvollsten Karte, bei der alle nebeneinander passen. Gerechnet wie auf dem Start.
    static func largest(_ values: [Double], available: CGFloat, wanted: CGFloat = 150) -> CGFloat {
        ValueSize.largest(rows: [values.map { (value: $0, isCoin: false) }], available: available, wanted: wanted)
    }

    /// Lücke zwischen den Karten: Drei reichen bis zum rechten Rand, eine oder zwei beginnen links.
    static func gap(_ values: [Double], largest: CGFloat, available: CGFloat) -> CGFloat {
        guard values.count > 2, let highest = values.max() else { return ValueSize.topGap }
        let widths = values.map { max(ValueSize.width($0, isCoin: false, highest: highest, largest: largest), ValueSize.column) }
        return ValueSize.spread(widths, available: available)
    }

    /// Dieselben Karten zum Vorlesen, die ersten vier mit Namen: „Mons Albus, 4 × Vulcanus, +3“.
    static func names(_ cards: [CollectedCard]) -> String {
        let shown = cards.prefix(4).map { $0.pieces > 1 ? "\($0.pieces)\u{00A0}×\u{00A0}\($0.name)" : $0.name }
        return (shown + (cards.count > 4 ? ["+\(cards.count - 4)"] : [])).joined(separator: ", ")
    }

    /// Bis sechs Monate einzeln beschriftet; bei mehr oder in großer Schrift nur Anfang und Ende, damit nichts zusammenstößt.
    static func axisDates(_ dates: [Date], isLarge: Bool = false) -> [Date] {
        guard dates.count > 6 || isLarge, let first = dates.first, let last = dates.last, first != last else { return dates }
        return [first, last]
    }

    static func monthShort(_ date: Date, device: Calendar = .current) -> String {
        date.text(Date.FormatStyle().month(.abbreviated), device: device).replacingOccurrences(of: ".", with: "")
    }

    /// Kleine Schwankungen sollen nicht groß aussehen: Die Achse umfasst mindestens ein Fünftel des höchsten Werts.
    static func yDomain(_ values: [Double]) -> ClosedRange<Double> {
        let high = values.max() ?? 0, low = values.min() ?? 0
        let span = max(high - low, high * 0.2, 1)
        let middle = (high + low) / 2
        return max(middle - span * 0.62, 0)...(max(middle - span * 0.62, 0) + span * 1.3)
    }

    /// „Juli“; liegt der Anfang in einem anderen Jahr, mit Jahreszahl.
    static func monthLabel(_ date: Date, now: Date = .now, device: Calendar = .current) -> String {
        let calendar = AppLang.calendar(device: device)
        let isThisYear = calendar.component(.year, from: date) == calendar.component(.year, from: now)
        let format = Date.FormatStyle().month(.wide)
        return date.text(isThisYear ? format : format.year(), device: device)
    }
}

/// Die Karten hinter der Linie: deren Preis sich bewegt hat, jede mit ihrem Zuwachs.
struct ValueMovers: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Karten der Linie.
    let steady: [CollectedCard]
    /// So breit darf die wertvollste Karte höchstens werden.
    let cardWidth: CGFloat
    /// Breite der Seite ohne Ränder.
    @State private var width: CGFloat = 353

    /// Größtes Bild in sehr großer Schrift; der Name steht daneben.
    private static let largeWidth: CGFloat = 122

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                GeometryReader { proxy in
                    Color.clear.onChange(of: proxy.size.width, initial: true) { _, new in width = new }
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        let moves = Valuation.moves(steady)
        if !moves.isEmpty {
            let isLarge = typeSize.isAccessibilitySize
            let title = T(ValueHistoryChart.moversTitle(moves.map(\.change)))
            let shown = Array(moves.prefix(3))
            let highest = shown.map(\.now).max() ?? 0
            let largest = isLarge ? Self.largeWidth : ValueHistoryChart.largest(shown.map(\.now), available: width, wanted: cardWidth)
            let gap = ValueHistoryChart.gap(shown.map(\.now), largest: largest, available: width)
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .bottom, spacing: gap))
            VStack(alignment: .leading, spacing: 12) {
                Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                layout {
                    ForEach(shown) { move in
                        NavigationLink(value: CardStep.card(move.card)) { mover(move, highest: highest, largest: largest) }
                            .buttonStyle(.plain)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(ValueHistoryChart.names([move.card]) + ", " + signedMoney(move.change, currency: "EUR"))
                            .accessibilityAddTraits(.isButton)
                    }
                }
                if moves.count > shown.count {
                    let more = TN("start.more", moves.count - shown.count)
                    Text(more).font(KWStyle.body(15, relativeTo: .subheadline, fitting: more)).foregroundStyle(KWStyle.mute)
                }
            }
        }
    }

    /// Die Bildfläche entspricht wie auf dem Start dem Betrag; Mehrfache liegen als Stapel. Darunter Name und Veränderung.
    private func mover(_ move: Valuation.Move, highest: Double, largest: CGFloat) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let size = ValueSize.width(move.now, isCoin: false, highest: highest, largest: largest)
        let layout = isLarge ? AnyLayout(HStackLayout(alignment: .center, spacing: 18)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 9))
        // Die Anzahl steht immer vor dem Namen, bei jeder Bildgröße gleich.
        let name = ValueHistoryChart.names([move.card]), room = KWStyle.narrowest - Self.largeWidth - 18
        return layout {
            CardStack(photo: move.card.photo, name: move.card.name, count: move.card.pieces, width: size)
                .padding(.top, ValueSize.step * CGFloat(ValueSize.behind(move.card.pieces, isCoin: false, width: size)))
                .frame(width: isLarge ? Self.largeWidth : nil, alignment: .leading)
            VStack(alignment: .leading, spacing: 0) {
                Text(name)
                    .font(isLarge ? KWStyle.body(15, relativeTo: .subheadline, fitting: name, width: room) : KWStyle.body(13, relativeTo: .footnote))
                    .foregroundStyle(KWStyle.mute)
                    .lineLimit(isLarge ? nil : 1)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.leading)
                Text(signedMoney(move.change, currency: "EUR"))
                    .font(KWStyle.price(17, relativeTo: .headline))
                    .foregroundStyle(KWStyle.fg)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(width: isLarge ? nil : max(size, ValueSize.column), alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Die Verlaufslinie über die volle Breite: jeder Monat steht mittig unter seinem Punkt, die gepunktete Linie hält die Höhe des
/// Anfangs. Über dem Anfang und dem Ende steht der Betrag. Sie füllt die Höhe, die auf der Seite übrig ist, aber nie viel mehr als nötig.
struct HistoryLine: View {
    let points: [Valuation.MonthValue]
    let isLarge: Bool
    /// Neue Gestaltung: höher und kräftiger, das stärkste Bild der Seite.
    var isStrong = false

    /// Platz links und rechts, damit auch der erste und letzte Monatsname mittig unter seinem Punkt passt.
    static let inset: CGFloat = 16
    /// Über dem höchsten Punkt ist Platz für seinen Betrag.
    private static let plotTop: CGFloat = 26
    /// Unter der Linie ist Platz für den Monat.
    private var foot: CGFloat { isLarge ? 40 : 30 }
    private var least: CGFloat { isLarge ? 188 : (isStrong ? 172 : 138) }
    private var most: CGFloat { isLarge ? least : least + (isStrong ? 90 : 30) }

    var body: some View {
        GeometryReader { proxy in
            let plot = max(proxy.size.height - Self.plotTop - foot, 1)
            let spots = Self.spots(points, width: proxy.size.width, height: plot)
            ZStack(alignment: .topLeading) {
                if let first = spots.first, let last = spots.last, spots.count > 1 {
                    area(spots, from: first, to: last, floor: Self.plotTop + plot)
                    Path { path in
                        path.move(to: first)
                        path.addLine(to: CGPoint(x: last.x, y: first.y))
                    }
                    .stroke(KWStyle.scale, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.5, 5]))
                    Path { path in path.addLines(spots) }
                        .stroke(KWStyle.ac, style: StrokeStyle(lineWidth: isStrong ? 5 : 3, lineCap: .round, lineJoin: .round))
                    Circle().fill(KWStyle.bg).overlay { Circle().strokeBorder(KWStyle.ac, lineWidth: 2.5) }
                        .frame(width: 13, height: 13).position(first)
                    Circle().fill(KWStyle.ac).frame(width: isStrong ? 18 : 13, height: isStrong ? 18 : 13).position(last)
                    ends(spots, width: proxy.size.width)
                }
                months(spots, y: proxy.size.height - 11)
            }
        }
        .frame(minHeight: least, idealHeight: least, maxHeight: most)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TN("history.a11y", points.count))
        .accessibilityValue(amount(points.first) + " → " + amount(points.last))
    }

    /// Betrag über dem Anfang (leise, linksbündig) und über dem Ende (kräftig, rechtsbündig). Er liegt über allem, was die Linie
    /// in seiner Breite tut, darum läuft weder sie noch der Rand ihrer Fläche durch die Zahl.
    @ViewBuilder
    private func ends(_ spots: [CGPoint], width: CGFloat) -> some View {
        let size: CGFloat = isLarge ? 20 : 17
        if let first = spots.first, let last = spots.last {
            let firstText = amount(points.first), lastText = amount(points.last)
            let firstWidth = Self.labelWidth(firstText, size: size), lastWidth = Self.labelWidth(lastText, size: size)
            let firstTop = min(Self.highest(spots, from: 0, to: firstWidth), first.y)
            let lineTop = min(Self.highest(spots, from: width - lastWidth, to: width), last.y)
            // Die gepunktete Höhe des Anfangs läuft bis unter den rechten Betrag.
            let lastTop = first.y < lineTop && first.y > lineTop - size * 1.3 - 8 ? first.y : lineTop
            let lift = (isStrong ? 12 : 9) + size * 0.62
            Text(firstText)
                .font(.system(size: size)).monospacedDigit().foregroundStyle(KWStyle.mute)
                .frame(width: width, alignment: .leading)
                .position(x: width / 2, y: firstTop - lift)
            Text(lastText)
                .font(.system(size: size, weight: .semibold)).monospacedDigit().foregroundStyle(KWStyle.fg)
                .frame(width: width, alignment: .trailing)
                .position(x: width / 2, y: lastTop - lift)
        }
    }

    /// Reichlich geschätzte Breite eines Betrags.
    private static func labelWidth(_ text: String, size: CGFloat) -> CGFloat { CGFloat(text.count) * size * 0.62 + 4 }

    /// Höchste Stelle der Linie (kleinstes y) zwischen `from` und `to`.
    static func highest(_ spots: [CGPoint], from: CGFloat, to: CGFloat) -> CGFloat {
        var found: [CGFloat] = spots.filter { $0.x >= from && $0.x <= to }.map(\.y)
        for (start, end) in zip(spots, spots.dropFirst()) where end.x > start.x {
            for x in [from, to] where x > start.x && x < end.x {
                let share: CGFloat = (x - start.x) / (end.x - start.x)
                found.append(start.y + (end.y - start.y) * share)
            }
        }
        return found.min() ?? spots.first?.y ?? 0
    }

    private func amount(_ point: Valuation.MonthValue?) -> String { valueText(shownAmount(point?.value ?? 0)) }

    private func area(_ spots: [CGPoint], from first: CGPoint, to last: CGPoint, floor: CGFloat) -> some View {
        Path { path in
            path.addLines(spots)
            path.addLine(to: CGPoint(x: last.x, y: floor))
            path.addLine(to: CGPoint(x: first.x, y: floor))
            path.closeSubpath()
        }
        .fill(LinearGradient(colors: [KWStyle.ac.opacity(isStrong ? 0.4 : 0.26), KWStyle.ac.opacity(0.04)], startPoint: .top, endPoint: .bottom))
    }

    private func months(_ spots: [CGPoint], y: CGFloat) -> some View {
        let named = Set(ValueHistoryChart.axisDates(points.map(\.date), isLarge: isLarge))
        return ForEach(Array(points.enumerated()), id: \.element.id) { index, point in
            if named.contains(point.date), spots.indices.contains(index) {
                let isLast = index == points.count - 1
                Text(ValueHistoryChart.monthShort(point.date))
                    .font(.system(size: isLarge ? 17 : 13, weight: isLast ? .semibold : .regular))
                    .foregroundStyle(isLast ? KWStyle.fg : KWStyle.mute)
                    .fixedSize()
                    .position(x: spots[index].x, y: y)
            }
        }
    }

    /// Lage der Punkte: nach Datum verteilt, vom linken bis zum rechten Rand.
    static func spots(_ points: [Valuation.MonthValue], width: CGFloat, height: CGFloat = 80) -> [CGPoint] {
        guard let first = points.first?.date, let last = points.last?.date else { return [] }
        let domain = ValueHistoryChart.yDomain(points.map(\.value))
        let span = max(domain.upperBound - domain.lowerBound, 0.01), time = max(last.timeIntervalSince(first), 1)
        let room = max(width - 2 * inset, 1)
        return points.map { point in
            CGPoint(x: inset + room * CGFloat(point.date.timeIntervalSince(first) / time),
                    y: plotTop + height * CGFloat(1 - (point.value - domain.lowerBound) / span))
        }
    }
}

/// Einzel-Inserat: Text aus bestätigten Angaben, Preis nur vom Nutzer oder aus einem belegten Preis, dann übergeben.
struct SingleListingSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let card: CollectedCard
    @State private var price: Double

    init(card: CollectedCard) {
        self.card = card
        _price = State(initialValue: Valuation.suggestedAskingPrice(card) ?? 0)
    }

    var body: some View {
        let listing = Valuation.singleListing(card, askingPrice: price > 0 ? price : nil)
        let doubt = card.hasDoubt ? card.analysis?.authenticity : nil
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top, spacing: 16) {
                        CardThumb(data: card.photo, name: card.name, width: 84)
                        Text(listing.title)
                            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let doubt { AuthenticityNote(authenticity: doubt) }
                    VStack(alignment: .leading, spacing: 6) {
                        AmountField(label: T(card.quantity > 1 ? "listing.price.label.each" : "listing.price.label"), currency: card.currencyCode, value: price) { price = $0 }
                        Text(Valuation.askingPriceNote(card)).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        if card.priceBasis.unit == nil, let analysis = card.analysis, let url = Valuation.soldItemsURL(analysis) {
                            SoldItemsLink(title: T("sold.cards"), url: url)
                        }
                    }
                    Text(listing.text)
                        .font(KWStyle.body(15, relativeTo: .subheadline))
                        .textSelection(.enabled)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .kwSurface()
                    HandoverBar(text: listing.text, images: images, shareTitle: T("listing.share"))
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Shops.forCards()) { market in
                            if let url = market.sellURL ?? market.searchURL(for: card.analysis?.bestSearchQuery ?? card.name) {
                                Button {
                                    Handover.copy(listing.text)
                                    openURL(url)
                                } label: {
                                    HStack {
                                        Text(T("listing.open", market.name)).multilineTextAlignment(.leading)
                                        Spacer(minLength: 8)
                                        Image(systemName: "arrow.up.right").accessibilityHidden(true)
                                    }
                                    .font(KWStyle.body(16, relativeTo: .body))
                                    .frame(minHeight: 48)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                KWHairline()
                            }
                        }
                    }
                }
                .foregroundStyle(KWStyle.fg)
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .kwScreen()
            .navigationTitle(T("listing.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
    }

    private var images: [UIImage] { card.photo.flatMap { UIImage(data: $0) }.map { [$0] } ?? [] }
}

/// Paket-Inserat: Text und die Fotos der Karten (höchstens zehn), zum Teilen oder Kopieren.
struct BundleListingSheet: View {
    @Environment(\.dismiss) private var dismiss
    let cards: [CollectedCard]

    var body: some View {
        let chosen = Valuation.bundleCards(cards)
        let text = Valuation.bundleListing(chosen)
        let photos = Array(chosen.compactMap(\.photo).prefix(10))
        let unknown = chosen.filter { !$0.priceBasis.isProven }.count
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if chosen.isEmpty {
                        Text(T("bundle.empty"))
                            .font(KWStyle.body(16, relativeTo: .body))
                            .foregroundStyle(KWStyle.mute)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(chosen.prefix(10)) { CardThumb(data: $0.photo, name: $0.name, width: 84) }
                            }
                        }
                        if unknown > 0 {
                            Text(TN("bundle.unknown", unknown))
                                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.fg)
                        }
                        if chosen.contains(where: \.hasDoubt) {
                            Text(T("bundle.doubt", chosen.filter(\.hasDoubt).map(\.name).joined(separator: ", ")) + " " + T("result.authenticity.who"))
                                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.fg)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(text)
                            .font(KWStyle.body(15, relativeTo: .subheadline))
                            .textSelection(.enabled)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .kwSurface()
                        HandoverBar(text: text, images: photos.compactMap { UIImage(data: $0) }, shareTitle: T("listing.share"))
                    }
                }
                .foregroundStyle(KWStyle.fg)
                .padding(20)
            }
            .kwScreen()
            .navigationTitle(T("bundle.share"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
    }
}
