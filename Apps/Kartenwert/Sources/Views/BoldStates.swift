import SwiftUI
import PhotoCore

// Zwei besondere Zustände der neuen Gestaltung (`LookVariant.bold`): eine Karte ohne Marktpreis und eine Suche ohne eindeutigen Preis.

/// Große Eingabe auf einer Linie: ein Betrag oder die gedruckte Nummer. Antippen lässt sich die ganze Zeile.
struct BigEntry: View {
    let label: String
    @Binding var text: String
    /// Steht hinter der Eingabe, zum Beispiel „€“.
    var suffix: String?
    var size: CGFloat = 56
    var keyboard: UIKeyboardType = .default
    let focus: FocusState<Bool>.Binding

    var body: some View {
        let font = KWStyle.number(size)
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            // Unsichtbar gibt der Text dem Feld seine Breite. So steht das Zeichen dahinter direkt daneben.
            Text(verbatim: text.isEmpty ? "–" : text)
                .font(font)
                .lineLimit(1)
                .padding(.trailing, 4)
                .opacity(0)
                .accessibilityHidden(true)
                .overlay(alignment: .leading) { field.font(font) }
            if let suffix { Text(verbatim: suffix).font(font).fixedSize().accessibilityHidden(true) }
            Spacer(minLength: 0)
            Image(systemName: "pencil").font(.system(size: 18, weight: .medium)).foregroundStyle(KWStyle.mute)
                .accessibilityHidden(true)
        }
        .foregroundStyle(KWStyle.fg)
        .frame(minHeight: 44)
        .padding(.bottom, 4)
        .overlay(alignment: .bottom) { Rectangle().fill(KWStyle.fg).frame(height: 2).accessibilityHidden(true) }
        .contentShape(Rectangle())
        .onTapGesture { focus.wrappedValue = true }
    }

    private var field: some View {
        TextField(label, text: $text, prompt: Text(verbatim: "–").foregroundColor(KWStyle.mute))
            .keyboardType(keyboard)
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            .focused(focus)
            .toolbar {
                // Die Zifferntastatur hat keine Taste zum Schließen.
                ToolbarItemGroup(placement: .keyboard) {
                    if keyboard == .decimalPad, focus.wrappedValue {
                        Spacer()
                        Button(T("common.done")) { focus.wrappedValue = false }
                    }
                }
            }
    }
}

/// „1  Sieh nach, was andere bezahlt haben“ mit dem, was dazu gehört. Größte Schrift: die Ziffer über dem Satz.
struct PriceStep<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let number: Int
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 0))
        layout {
            Text(verbatim: "\(number)").font(KWStyle.number(24, relativeTo: .title2)).foregroundStyle(KWStyle.mute)
                .frame(minWidth: 30, alignment: .leading)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                content
            }
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Kleines iPhone: die Karte links, rechts daneben Name, Ausgabe und Zustand.
struct SideCard: View {
    let image: UIImage
    let analysis: CardAnalysis
    let width: CGFloat
    let angle: Double
    let showsFront: Bool
    let onPicture: () -> Void
    let onCondition: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            Button(action: onPicture) {
                Group {
                    if showsFront { CardFace(image: image, name: analysis.card.name, width: width) } else { CardBack(width: width) }
                }
                .shadow(color: KWStyle.shade.opacity(0.24), radius: 10, y: 8)
                .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 2) {
                Text(analysis.card.name).font(KWStyle.head(20, relativeTo: .title2)).accessibilityAddTraits(.isHeader)
                Text(analysis.card.parts.joined(separator: ", "))
                    .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                condition.padding(.top, 6)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(KWStyle.fg)
    }

    private var condition: some View {
        let line = T("result.conditionLine", analysis.condition.word)
        let origin = ConditionRow.origin(analysis.condition)
        let arrow = Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold)
        return Button(action: onCondition) {
            VStack(alignment: .leading, spacing: 0) {
                Text(line).font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                (Text(origin) + arrow).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(line + ", " + origin)
        .accessibilityHint(analysis.condition.hasScores ? T("cond.look") : T("fix.title"))
    }
}

/// Texte der Seite „Stimmt die Nummer?“ (getestet).
enum NumberCheck {
    /// Wurde nur mit dem Namen gesucht, gibt es noch keine Nummer, die stimmen könnte.
    static func titleKey(hadNumber: Bool) -> String { hadNumber ? "lookup.check.title" : "lookup.check.title.missing" }

    /// Bei Yu-Gi-Oh! steht der Kartencode unter dem Bild, nicht unten auf der Karte; auch das Beispiel passt dort nicht.
    static func isPrintedBelow(_ game: CardGame) -> Bool { game != .yugioh }
    static func bodyKey(_ game: CardGame) -> String { isPrintedBelow(game) ? "lookup.check.body.below" : "lookup.check.body" }

    /// „Deutsche Karte, ohne Glanz“. Nur was wirklich abgefragt wurde; bei Yu-Gi-Oh! fragt die App nach keinem von beiden.
    static func edition(_ game: CardGame, isGerman: Bool, isFoil: Bool) -> String? {
        guard game != .yugioh else { return nil }
        let gloss = T(isFoil ? "lookup.check.shiny" : "lookup.check.plain")
        if game == .pokemon, isGerman { return T("lookup.german") + ", " + gloss }
        return gloss.prefix(1).uppercased() + gloss.dropFirst()
    }
}

/// Neue Gestaltung: Die Suche fand keinen eindeutigen Preis. Meist liegt es an der Nummer; sie steht groß da und lässt sich gleich ändern.
struct NumberCheckPage: View {
    let facts: CardFacts
    let game: CardGame
    let isGerman: Bool
    let isFoil: Bool
    /// Wurde mit einer Nummer gesucht? Bleibt gleich, solange getippt wird.
    let hadNumber: Bool
    let isLoading: Bool
    let canSearch: Bool
    @Binding var number: String
    let focus: FocusState<Bool>.Binding
    let onSearch: () -> Void
    let onEdit: () -> Void

    var body: some View {
        KWPage(top: 8) {
            // Ohne Beispielbild gibt es nichts zu verkleinern.
            KWFirstScreen(sizes: NumberCheck.isPrintedBelow(game) ? [134, 118, 104, 92, 78] : [0], end: 8) { height in
                content(height)
            }
        } dock: {
            VStack(spacing: 0) {
                Button(action: onSearch) {
                    HStack(spacing: 10) {
                        Text(T("lookup.check.again"))
                        if isLoading { ProgressView() }
                    }
                }
                .buttonStyle(.kwFilled)
                .disabled(!canSearch || isLoading)
                if let url = Valuation.soldItemsURL(.manual(facts: facts)) {
                    SoldItemsLink(title: T("sold.cards"), url: url).frame(maxWidth: .infinity)
                }
            }
        }
    }

    @ViewBuilder
    private func content(_ height: CGFloat) -> some View {
        Text(T(NumberCheck.titleKey(hadNumber: hadNumber))).font(KWStyle.head(30)).tracking(-0.6)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
        paragraph(T(NumberCheck.bodyKey(game)), size: 17, color: KWStyle.fg).padding(.top, 4)
        if height > 0 {
            NumberExample(height: height).padding(.top, 14)
            paragraph(T("lookup.check.example"), size: 13, color: KWStyle.mute).padding(.top, 6)
        }
        paragraph(T("lookup.check.number"), size: 15, color: KWStyle.mute).padding(.top, 14).accessibilityHidden(true)
        BigEntry(label: T("lookup.check.number"), text: $number, focus: focus)
            .submitLabel(.search)
            .onSubmit { if canSearch, !isLoading { onSearch() } }
        ForEach(rows, id: \.title) { row in
            CheckRow(title: row.title, value: row.value)
            KWHairline()
        }
        Button(T("fix.title"), action: onEdit).buttonStyle(.kwLink)
        paragraph(note, size: 15, color: KWStyle.mute)
    }

    private var rows: [(title: String, value: String)] {
        var all: [(title: String, value: String)] = []
        if !facts.name.isEmpty { all.append((T("fix.name"), facts.name)) }
        all.append((T("lookup.game"), game.title))
        if !facts.setCode.isEmpty { all.append((T("fix.set"), facts.setCode)) }
        if let edition = NumberCheck.edition(game, isGerman: isGerman, isFoil: isFoil) { all.append((T("lookup.check.edition"), edition)) }
        return all
    }

    private var note: String {
        let several = T("lookup.check.note")
        return facts.name.isEmpty ? several : T("lookup.check.spelling") + " " + several
    }

    private func paragraph(_ text: String, size: CGFloat, color: Color) -> some View {
        Text(text).font(KWStyle.body(size, relativeTo: size < 15 ? .footnote : .body, fitting: text)).foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Links leise der Name, daneben auf einer Kante der Wert; in großer Schrift untereinander.
private struct CheckRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let value: String

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        layout {
            Text(title).foregroundStyle(KWStyle.mute).frame(width: isLarge ? nil : 106, alignment: .leading)
            Text(value).fontWeight(.medium).foregroundStyle(KWStyle.fg)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(KWStyle.body(17))
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Wo die Nummer steht: der untere Rand einer erfundenen Karte (sample-7), die Nummer umrahmt.
@MainActor
struct NumberExample: View {
    let height: CGFloat

    private static let picture: UIImage? = ScreenshotSupport.photo("sample-7").flatMap { UIImage(data: $0) }
    /// Maße in Bildpunkten der Vorlage: ganzes Bild, linker Rand des Ausschnitts und die Nummer mit etwas Luft.
    private static let full = CGSize(width: 945, height: 1_320)
    private static let left: CGFloat = 445
    private static let spot = CGRect(x: 688, y: 1_180, width: 188, height: 74)

    var body: some View {
        if let picture = Self.picture {
            GeometryReader { proxy in
                let scale = proxy.size.width / (Self.full.width - Self.left)
                let top = min(Self.spot.midY * scale - height / 2, Self.full.height * scale - height)
                Image(uiImage: picture).resizable().interpolation(.high)
                    .frame(width: Self.full.width * scale, height: Self.full.height * scale)
                    .overlay(alignment: .topLeading) { mark(scale) }
                    .offset(x: -Self.left * scale, y: -top)
            }
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("lookup.check.example") + ", 110/180")
            .accessibilityAddTraits(.isImage)
        }
    }

    private func mark(_ scale: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        return shape.strokeBorder(Color.white, lineWidth: 5)
            .overlay { shape.inset(by: 1.5).strokeBorder(Color(uiColor: KWStyle.uiColor(0x4F5BFF)), lineWidth: 3) }
            .frame(width: Self.spot.width * scale, height: Self.spot.height * scale)
            .offset(x: Self.spot.minX * scale, y: Self.spot.minY * scale)
    }
}
