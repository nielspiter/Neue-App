import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung des Ergebnisses (`LookVariant.bold`): je auffälliger Zutat ihre Zeile, vergrößert aus dem eigenen Foto und angestrichen,
// darunter der Grund. Ist die Stelle im Foto nicht sicher, steht dieselbe Zeile gesetzt da, mit demselben Leuchtstift.

/// Texte der neuen Seite. Reine Rechenlogik, getestet.
enum BoldWording {
    /// „3 Zutaten fraglich“; ohne einzelne Zutat (nur die Mischung passt nicht, Tabelle abgelaufen) bleibt das bisherige Wort.
    static func headline(_ results: [IngredientResult], reading: LabelReading, status: CheckStatus) -> String {
        let causes = ResultWording.causeItems(results)
        switch status {
        case .fits: return status.headline
        case .incomplete:
            if reading.readable == .full { return T("result.gap.title") }
            return reading.joined == true ? T("result.joined.title") : T("result.missing.title")
        case .unclear, .conflicts:
            let count: Int = causes.filter { $0.cause.verdict == status.tone }.count
            return count == 0 ? status.headline : T("bold.count.\(status.key).\(plural(count, language: AppLanguageChoice.current))", count)
        }
    }

    /// Polnisch zählt 2 bis 4 anders als 5; alle anderen Sprachen kennen nur eins und mehrere.
    static func plural(_ count: Int, language: String) -> String {
        if count == 1 { return "one" }
        let isFew: Bool = (2...4).contains(count % 10) && !(12...14).contains(count % 100)
        return language == "pl" && isFew ? "few" : "many"
    }

    /// „Tierart fehlt“. Sagt die Überschrift nicht schon, ob die Zutat fraglich ist oder nicht passt, steht das davor.
    static func title(_ item: IngredientResult, namesVerdict: Bool, namesDiets: Bool) -> String {
        var text: String = ResultWording.brief(item)
        if namesVerdict { text = T("mark.pair", item.worst.word, text) }
        if namesDiets { text += " · " + ResultWording.dietNames(item) }
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    static func namesVerdict(_ results: [IngredientResult], status: CheckStatus) -> Bool {
        status == .incomplete || Set(results.map(\.worst).filter { $0 != .fits }).count > 1
    }

    /// Der Grund. Für die häufigsten Zutaten kurz, aber nur, wenn genau der Satz der Tabelle gilt; sonst immer ungekürzt.
    static func why(_ item: IngredientResult, diets: [Diet]) -> String {
        guard let reason = IngredientDetail.reasons(item, diets: diets).first?.text else { return "" }
        guard let entry = item.entry, reason == entry.why else { return reason }
        switch entry.id {
        case "e441": return T("bold.why.gelatine")
        case "e120": return T("bold.why.carmine")
        case _ where entry.whyDe == fatWhy: return T("bold.why.fat")
        default: return reason
        }
    }

    /// Der Grund in einer Zeile unter dem Foto.
    struct Reason: Equatable {
        /// Mit allem: „Tierart fehlt. Meist Schwein oder Rind, seltener Fisch.“
        let full: String
        /// Das Entscheidende, wenn nicht alles in eine Zeile passt.
        let short: String
    }

    static func reason(_ item: IngredientResult, diets: [Diet], namesVerdict: Bool, namesDiets: Bool) -> Reason {
        let title: String = Self.title(item, namesVerdict: namesVerdict, namesDiets: namesDiets)
        let why: String = Self.why(item, diets: diets)
        guard !why.isEmpty else { return Reason(full: title, short: title) }
        // Woher es meist kommt, sagt mehr als „Herkunft fehlt“. Steht die Stufe oder das Profil dabei, bleibt es bei der Kurzform.
        let origins: [String] = [T("bold.why.gelatine"), T("bold.why.fat")]
        let isOrigin: Bool = item.knownOrigins.isEmpty && !item.disputed && !namesVerdict && !namesDiets && origins.contains(why)
        return Reason(full: title + ". " + why, short: isOrigin ? why : title)
    }

    /// „Ganzer Text (12 Zutaten)“
    static func fullText(_ count: Int) -> String {
        T("result.fulltext.\(plural(count, language: AppLanguageChoice.current))", count)
    }

    /// Alle Zusatzstoffe aus Fettsäuren tragen in der Tabelle denselben Satz.
    private static let fatWhy: String = Lexicon.shared.entries.first { $0.id == "e471" }?.whyDe ?? ""

    /// „Aroma: strittig, bei dir nicht fraglich“; `nil`, wenn es nichts Strittiges ohne Folge gibt.
    static func hint(_ results: [IngredientResult]) -> String? {
        let hints = Rules.hints(results)
        guard !hints.isEmpty else { return nil }
        return T("mark.pair", ResultWording.names(hints), T("mark.disputed") + ", " + T("brief.hint"))
    }

    /// Die Zutat im Strich, ohne Komma oder Punkt dahinter. Das graue Feld entfällt, denn der Grund steht direkt darunter.
    static func words(_ item: IngredientResult) -> [MarkedWord] {
        MarkedWord.split([item], closing: "").map { word in
            var word = word
            word.tail += word.after
            word.after = ""
            word.field = nil
            return word
        }
    }

    /// Was jetzt zu tun ist: bei einer einzelnen fraglichen Zutat ein Satz zum Hauptknopf. Schon gefragt oder nichts zu fragen: keiner.
    static func advice(status: CheckStatus, causes: Int, canAsk: Bool, isWaiting: Bool) -> String? {
        status == .unclear && causes == 1 && canAsk && !isWaiting ? T("bold.advice") : nil
    }
}

/// Die Überschrift im Strich, möglichst in einer Zeile.
struct BoldHeadline: View {
    let text: String
    let verdict: Verdict
    var isTight = false

    var body: some View {
        VerdictHeadline(verdict: verdict, text: text, showsSymbol: false,
                        pointSize: Self.size(text, wanted: isTight ? 32 : 38, width: ZKStyle.contentWidth))
    }

    /// Unter 28 Punkt wirkt es nicht mehr wie eine Überschrift: Dann lieber zwei Zeilen in voller Größe.
    static func size(_ text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        let full: CGFloat = ZKStyle.fitting(text, size: wanted, largest: 58, width: width * 0.92)
        let font = UIFont.systemFont(ofSize: full, weight: .semibold)
        let long: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width * 1.03
        guard long > width * 0.92 else { return full }
        let single: CGFloat = full * width * 0.92 / long
        return single >= 28 ? single : full
    }
}

/// Produkt und Profil in einer Zeile: Wird es eng, entfällt zuerst die Marke, dann wird die Schrift kleiner; erst zuletzt bricht
/// die Zeile um.
struct ProductLine: View {
    let check: Check
    let profile: DietProfile
    /// Unter dem Foto steht die Zeile ruhig und kleiner.
    var isQuiet = false

    var body: some View {
        let size: CGFloat = isQuiet ? 15 : 17
        ViewThatFits(in: .horizontal) {
            line(check.displayName, size: size).lineLimit(1).fixedSize()
            line(check.shortName, size: size).lineLimit(1).fixedSize()
            line(check.shortName, size: 15).lineLimit(1).fixedSize()
            line(check.shortName, size: size)
        }
        .foregroundStyle(isQuiet ? ZKStyle.mute : ZKStyle.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(check.displayName + ", " + checkedFor)
    }

    private var checkedFor: String { T("result.for", profile.diets.map(\.title).joined(separator: ", ")) }

    private func line(_ name: String, size: CGFloat) -> Text {
        let title = Text(name).font(ZKStyle.text(size, weight: isQuiet ? .regular : .semibold))
        let rest = Text(", " + checkedFor).font(ZKStyle.text(size))
        return title + rest
    }
}

/// Eine auffällige Zutat: ihre Zeile von der Packung oder ihr Name im Strich, darunter Grund und Pfeil. Die Erklärung klappt als eigener Block darunter auf.
struct CauseStrip: View {
    let image: UIImage?
    /// `nil` = die Stelle im Foto ist nicht sicher: gesetzter Text.
    let strip: LabelStrip?
    let words: [MarkedWord]
    let item: IngredientResult
    let title: String
    let why: String
    let isOpen: Bool
    var isTight = false
    /// Der einzige Fund: größer gesetzt.
    var isLead = false
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: isTight ? 5 : 9) {
                line.accessibilityHidden(true)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(ZKStyle.text(isTight ? 18 : 19, weight: .semibold))
                        if !why.isEmpty { Text(why).font(ZKStyle.sideText(isLead ? 17 : 15)) }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.system(size: 14, weight: .semibold))
                }
                .padding(.horizontal, 2)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityHint(T("result.tap.hint"))
        .accessibilityAddTraits(isOpen ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { action() }
    }

    private var setSize: CGFloat {
        if typeSize.isAccessibilitySize { return 20 }
        return isLead ? 28 : 24
    }

    private var spoken: String {
        let parts: [String] = [item.displayName, item.worst.word, title, why]
        return parts.filter { !$0.isEmpty }.joined(separator: ", ")
    }

    @ViewBuilder private var line: some View {
        let shape = RoundedRectangle(cornerRadius: ZKStyle.smallCorner, style: .continuous)
        if let image, let strip {
            LabelStripView(image: image, strip: strip, verdict: item.worst)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ZKStyle.soft)
                .clipShape(shape)
        } else {
            // Ohne Foto kein Feld dahinter: Ein leerer grauer Kasten sähe aus wie ein Eingabefeld.
            MarkedText(words: words, size: setSize, line: setSize * 1.5)
                .padding(.horizontal, 2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Der Ausschnitt aus dem eigenen Foto, gerade gedreht, die Zutat angestrichen.
struct LabelStripView: View {
    let image: UIImage
    let strip: LabelStrip
    let verdict: Verdict

    /// Auf dunkler oder kräftig farbiger Packung sieht man den Strich allein nicht: Dann hat er eine Kante.
    @State private var needsEdge = false

    var body: some View {
        let wide: CGFloat = image.size.width * strip.scale
        let high: CGFloat = image.size.height * strip.scale
        Color.clear
            .frame(width: strip.size.width, height: strip.size.height)
            .overlay(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    Image(uiImage: image).resizable()
                        .frame(width: wide, height: high)
                        .rotationEffect(.radians(-strip.angle), anchor: .topLeading)
                        .offset(x: -strip.origin.x * strip.scale, y: -strip.origin.y * strip.scale)
                    ForEach(Array(strip.marks.enumerated()), id: \.offset) { _, rect in mark(rect) }
                }
                .compositingGroup()
            }
            .clipped()
            .allowsHitTesting(false)
            .onAppear { needsEdge = LabelTone.needsEdge(image, area: strip.area) }
    }

    private func mark(_ rect: CGRect) -> some View {
        ZStack {
            MarkerBand(verdict: verdict).blendMode(.multiply)
            if needsEdge {
                MarkerStroke(progress: 1).stroke(ZKStyle.onMark.opacity(0.6), lineWidth: 3)
                MarkerStroke(progress: 1).stroke(verdict.stroke, lineWidth: 1.8)
            }
        }
        .frame(width: rect.width, height: rect.height)
        .offset(x: rect.minX, y: rect.minY)
    }
}

/// Wie hell ist die Packung an dieser Stelle?
enum LabelTone {
    static func needsEdge(_ image: UIImage, area: CGRect) -> Bool {
        let place = CGRect(x: area.minX * image.scale, y: area.minY * image.scale, width: area.width * image.scale, height: area.height * image.scale)
        guard let part = image.cgImage?.cropping(to: place.integral), let mean = average(part) else { return true }
        return needsEdge(mean)
    }

    /// Rot, Grün, Blau von 0 bis 1. Helles Papier ist in allen drei hell; Gelb ist es im Blau nicht.
    static func needsEdge(_ mean: [Double]) -> Bool { (mean.min() ?? 0) < 0.6 }

    private static func average(_ image: CGImage) -> [Double]? {
        let side = 8
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let isDrawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .high
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard isDrawn else { return nil }
        return (0..<3).map { channel in
            var sum = 0
            for pixel in 0..<(side * side) { sum += Int(pixels[pixel * 4 + channel]) }
            return Double(sum) / Double(side * side * 255)
        }
    }
}

/// Zeile, die die ganze Zutatenliste als Text auf- und zuklappt.
struct TextListRow: View {
    let count: Int
    /// Strittiges ohne Folge für das Urteil.
    let hint: String?
    let isOpen: Bool
    /// Unter dem Foto heißt die Liste wie der Knopf, der sie öffnet.
    var title: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title ?? T("result.astext", count)).font(ZKStyle.text(17, weight: .semibold))
                    if let hint { Text(hint).font(ZKStyle.sideText(15)).foregroundStyle(ZKStyle.mute) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: isOpen ? "chevron.up" : "chevron.down").font(.system(size: 14, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Art des Produkts als eine Zeile mit Menü, mit dem Zweck darunter. Die bisherige Reihe zum Wischen endete hart am Rand.
struct KindMenuRow: View {
    @Bindable var check: Check
    /// Passt das Produkt nicht, sucht die App mit der Art Ersatz; sonst sortiert sie damit das Regal.
    let findsSwap: Bool
    let onChange: () -> Void

    static func purpose(kind: ProductKind?, findsSwap: Bool) -> String? {
        guard kind == nil else { return nil }
        return findsSwap ? T("kind.choose.swap") : T("kind.choose.shelf")
    }

    var body: some View {
        Menu {
            ForEach(ProductKind.allCases) { option in
                Button(option.title) { choose(option) }
            }
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(check.kind.map { T("kind.now", $0.title) } ?? T("kind.choose")).font(ZKStyle.text(17, weight: .semibold))
                    if let purpose = Self.purpose(kind: check.kind, findsSwap: findsSwap) {
                        Text(purpose).font(ZKStyle.sideText(15)).foregroundStyle(ZKStyle.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 14, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
    }

    private func choose(_ option: ProductKind) {
        Haptics.tick()
        check.kind = option
        onChange()
    }
}

/// Schutzhinweis mit Warnzeichen, ohne Feld: Die grauen Felder gehören den Zeilen von der Packung, der Befund führt.
struct NoticeBox<Content: View>: View {
    var isTight = false
    /// `false`: gehört zum Hinweis direkt darüber, der das Zeichen schon trägt.
    var showsSymbol = true
    @ViewBuilder let content: Content

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 9) {
            Image(systemName: "exclamationmark.triangle").font(ZKStyle.text(15)).opacity(showsSymbol ? 1 : 0).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) { content }
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(ZKStyle.ink)
        .padding(.horizontal, 2)
        .padding(.vertical, isTight ? 2 : 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Der eine Schutzhinweis, immer ganz und in voller Tinte, aber kleiner als der Befund: „Nicht für Allergien“, die Spuren und
/// „kein religiöses Urteil“.
struct AllergyBox: View {
    let reading: LabelReading
    var isTight = false
    /// Unter dem Foto: nur die Spuren selbst; der Satz dazu steht weiter unten.
    var isShort = false
    /// Mit „kein religiöses Urteil“ in demselben Hinweis.
    var hasVerdictNote = false

    var body: some View {
        let size: CGFloat = hasVerdictNote && !isTight ? 16 : 15
        NoticeBox(isTight: isTight) {
            Text(T("result.allergy")).font(ZKStyle.text(size, weight: .medium))
            if let traces { Text(traces).font(ZKStyle.text(size)) }
            if hasVerdictNote { Text(T("bold.noverdict")).font(ZKStyle.text(size)) }
        }
    }

    private var traces: String? {
        isShort ? TraceLine.short(reading).map { $0 + "." } : TraceLine.full(reading)
    }
}

/// Stapelt die Blöcke der Seite. Der Allergie-Hinweis steht unter den Zutaten, solange er dort ganz ins erste Bild passt; sonst (viele
/// Zutaten, kleines iPhone, größte Schrift) gleich nach dem Kopf. Aufgeklapptes zählt nicht mit, der Hinweis springt also nie.
struct ResultStack: Layout {
    enum Role: Equatable { case block, box, detail, free }

    struct Slot: LayoutValueKey {
        static let defaultValue = Role.block
    }

    let viewport: CGFloat
    /// Immer gleich nach dem Kopf (größte Schrift).
    var isBoxFirst = false

    /// So hoch blendet die Seite über den festen Knöpfen aus.
    static let fade: CGFloat = 14

    /// Reihenfolge der Blöcke. Der erste ist immer der Kopf.
    static func order(_ heights: [CGFloat], roles: [Role], viewport: CGFloat, isBoxFirst: Bool) -> [Int] {
        let usual = Array(heights.indices)
        guard let box = roles.firstIndex(of: .box), box > 1 else { return usual }
        var need: CGFloat = 0
        for index in 0...box where roles[index] != .detail { need += heights[index] }
        if !isBoxFirst, need <= viewport - fade { return usual }
        return [0, box] + usual.filter { $0 != 0 && $0 != box }
    }

    /// Obere Kante je Block in der Reihenfolge der Ansicht, und die ganze Höhe.
    static func place(_ heights: [CGFloat], roles: [Role], viewport: CGFloat, isBoxFirst: Bool) -> (tops: [CGFloat], total: CGFloat) {
        let order = Self.order(heights, roles: roles, viewport: viewport, isBoxFirst: isBoxFirst)
        var free = Set<Int>()
        for (position, index) in order.enumerated() where roles[index] == .free || roles[index] == .detail { free.insert(position) }
        let stacked = WholeBlocks.tops(order.map { heights[$0] }, viewport: viewport, free: free, fade: Self.fade)
        var tops = [CGFloat](repeating: 0, count: heights.count)
        for (position, index) in order.enumerated() { tops[index] = stacked.tops[position] }
        return (tops, stacked.total)
    }

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        let heights: [CGFloat] = subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        let roles: [Role] = subviews.map { $0[Slot.self] }
        return Self.place(heights, roles: roles, viewport: viewport, isBoxFirst: isBoxFirst)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 350, height: 0)).width
        return CGSize(width: width, height: arrange(subviews, width: width).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops: [CGFloat] = arrange(subviews, width: bounds.width).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

extension View {
    /// Rolle dieses Blocks in `ResultStack`.
    func resultRole(_ role: ResultStack.Role) -> some View { layoutValue(key: ResultStack.Slot.self, value: role) }
}
