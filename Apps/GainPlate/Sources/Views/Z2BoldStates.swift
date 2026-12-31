import SwiftUI
import PhotoCore

/// Zwei schwache Zustände der neuen Gestaltung (`LookVariant.bold`, nur Testfassungen): das Foto auf „Heute“, das noch nicht
/// eingetragen ist, und der unbekannte Strichcode. Texte und Wege kommen aus `Z2ErrorStates` und `NewBarcodeLogic`.

// MARK: Foto noch nicht eingetragen

/// Was die Karte sagt und anbietet. Rein rechnend; `nil`, solange das Foto läuft oder fertig ist.
struct Z2PhotoNotice: Equatable {
    enum Step: Equatable { case retry, newPhoto, enterOtherWay }

    let titleKey: String
    let reason: String
    /// Zweiter Satz, nur wenn Wiederholen nichts bringt (Tagesgrenze, keine Auswertung hinterlegt).
    let detail: String?
    let symbol: String
    let primary: Step
    let secondary: Step?

    /// Wiederholen genügt: kurzer Hinweis, der Tagesstand bleibt im Blick.
    var isBrief: Bool { primary == .retry }

    static func make(card: PendingCard, error: AnalysisError?, canTakePhoto: Bool) -> Z2PhotoNotice? {
        switch card {
        case .running, .ready:
            return nil
        case .rejected(let tip):
            return Z2PhotoNotice(titleKey: card.titleKey, reason: tip, detail: nil, symbol: "questionmark",
                                 primary: canTakePhoto ? .newPhoto : .enterOtherWay,
                                 secondary: canTakePhoto ? .enterOtherWay : nil)
        case .failed:
            let kind: Z2ErrorKind = Z2ErrorStates.kind(for: error ?? .server(retryable: true))
            // Dieselbe Regel wie bisher: Wiederholen nur, wo es etwas bringt. Suche und von Hand liegen im selben Blatt.
            let canRetry: Bool = Z2ErrorStates.photoSteps(kind).contains(.retry)
            return Z2PhotoNotice(titleKey: "z2b.photo.title", reason: T(Z2ErrorStates.titleKey(kind)),
                                 detail: canRetry ? nil : T(Z2ErrorStates.bodyKey(kind)), symbol: Z2ErrorStates.symbol(kind),
                                 primary: canRetry ? .retry : .enterOtherWay, secondary: canRetry ? .enterOtherWay : nil)
        }
    }

    static func buttonKey(_ step: Step) -> String {
        switch step {
        case .retry: return Z2ErrorStates.buttonKey(.retry)
        case .newPhoto: return "z2b.photo.new"
        case .enterOtherWay: return Z2ErrorStates.buttonKey(.enterOtherWay)
        }
    }
}

/// Das Foto rund mit gestricheltem Rand (gestrichelt = zählt noch nicht), der Grund und ein klarer nächster Schritt.
struct Z2PhotoNoticeCard: View {
    let image: UIImage?
    let notice: Z2PhotoNotice
    let onStep: (Z2PhotoNotice.Step) -> Void
    let onRemove: () -> Void

    private var style: SurfaceStyle { SurfaceStyle.current }
    /// Kurzer Hinweis, wenn Wiederholen genügt: Blindvergleich 31.12., die große Karte verdrängte den Tagesstand (0:3).
    private var isBrief: Bool { notice.isBrief }
    private var photoSide: CGFloat { isBrief ? 56 : 92 }
    private var badgeSide: CGFloat { isBrief ? 24 : 34 }
    private var photoInset: CGFloat { isBrief ? style.spacing.s : style.spacing.m }

    var body: some View {
        VStack(alignment: .leading, spacing: isBrief ? style.spacing.xs : style.spacing.m) {
            Z2XxlStack(alignment: .center, spacing: style.spacing.m) {
                photo
                words
            }
            .padding(.trailing, style.spacing.l)
            actions
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .overlay(alignment: .topTrailing) { removeButton }
    }

    private var photo: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: photoSide - photoInset, height: photoSide - photoInset)
                    .clipShape(Circle())
            }
            Circle()
                .strokeBorder(style.secondaryText.color, style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
        }
        .frame(width: photoSide, height: photoSide)
        .overlay(alignment: .bottomTrailing) {
            Circle()
                .fill(style.primaryText.color)
                .overlay { Circle().strokeBorder(style.card.color, lineWidth: isBrief ? 2 : 3) }
                .overlay {
                    Image(systemName: notice.symbol)
                        .resizable()
                        .scaledToFit()
                        .fontWeight(.semibold)
                        .foregroundColor(style.card.color)
                        .padding(badgeSide * 0.24)
                }
                .frame(width: badgeSide, height: badgeSide)
        }
        .accessibilityHidden(true)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T(notice.titleKey))
                .font(isBrief ? .headline : .title3.weight(.bold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(notice.reason)
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var actions: some View {
        if isBrief, let secondary = notice.secondary {
            // Nebeneinander, wo beide Wörter ganz hinpassen, sonst untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: style.spacing.l) {
                    briefButton(notice.primary, isMain: true)
                    briefButton(secondary, isMain: false)
                }
                VStack(alignment: .leading, spacing: 0) {
                    briefButton(notice.primary, isMain: true)
                    briefButton(secondary, isMain: false)
                }
            }
        } else {
            fullActions
        }
    }

    private func briefButton(_ step: Z2PhotoNotice.Step, isMain: Bool) -> some View {
        Button { onStep(step) } label: {
            Text(T(Z2PhotoNotice.buttonKey(step)))
                .font(.subheadline.weight(isMain ? .bold : .regular))
                .foregroundColor(style.accentTint.color)
                .multilineTextAlignment(.leading)
                .frame(minHeight: Z2TodayRobust.minTap)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var fullActions: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            if let detail = notice.detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T(Z2PhotoNotice.buttonKey(notice.primary))) { onStep(notice.primary) }
                .buttonStyle(SurfacePrimaryButtonStyle())
            if let secondary = notice.secondary {
                Z2BoldLink(title: T(Z2PhotoNotice.buttonKey(secondary))) { onStep(secondary) }
            }
        }
    }

    private var removeButton: some View {
        Button(action: onRemove) {
            Image(systemName: "xmark")
                .font(.footnote.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
                .frame(minWidth: Z2TodayRobust.minTap, minHeight: Z2TodayRobust.minTap)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("ns.pending.remove"))
    }
}

/// Zweiter Weg als Textlink, volle Breite antippbar.
struct Z2BoldLink: View {
    let title: String
    let action: () -> Void
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(style.accentTint.color)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: Z2TodayRobust.minTap)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: Unbekannter Strichcode

/// Striche eines Strichcodes aus seinen Ziffern (EAN-13, UPC mit führender 0, EAN-8). Andere Längen: nur die Ziffern.
enum Z2BarcodeBars {
    private static let left: [String] = ["0001101", "0011001", "0010011", "0111101", "0100011",
                                         "0110001", "0101111", "0111011", "0110111", "0001011"]
    /// Welche der sechs linken Ziffern gespiegelt geschrieben werden; das steht für die erste Ziffer.
    private static let parity: [String] = ["LLLLLL", "LLGLGG", "LLGGLG", "LLGGGL", "LGLLGG",
                                           "LGGLLG", "LGGGLL", "LGLGLG", "LGLGGL", "LGGLGL"]

    /// „1“ = Strich, „0“ = Lücke.
    static func modules(_ code: String) -> String? {
        var digits: [Int] = code.compactMap { $0.wholeNumberValue }
        guard digits.count == code.count, digits.allSatisfy({ (0...9).contains($0) }) else { return nil }
        if digits.count == 12 { digits.insert(0, at: 0) }
        switch digits.count {
        case 13:
            let pattern: [Character] = Array(parity[digits[0]])
            let first: String = zip(digits[1...6], pattern).map { $1 == "L" ? left[$0] : mirrored($0) }.joined()
            let second: String = digits[7...12].map { right($0) }.joined()
            return "101" + first + "01010" + second + "101"
        case 8:
            let first: String = digits[0...3].map { left[$0] }.joined()
            let second: String = digits[4...7].map { right($0) }.joined()
            return "101" + first + "01010" + second + "101"
        default:
            return nil
        }
    }

    private static func right(_ digit: Int) -> String { String(left[digit].map { $0 == "1" ? Character("0") : Character("1") }) }
    private static func mirrored(_ digit: Int) -> String { String(right(digit).reversed()) }
}

/// Die Striche; Rand- und Mittelstriche reichen wie auf der Packung etwas tiefer.
struct Z2BarcodeShape: Shape {
    let modules: String

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let bars: [Character] = Array(modules)
        guard !bars.isEmpty else { return path }
        let width: CGFloat = rect.width / CGFloat(bars.count)
        let middle: Int = bars.count / 2
        for (index, bar) in bars.enumerated() where bar == "1" {
            let isGuard: Bool = index < 3 || index >= bars.count - 3 || abs(index - middle) <= 2
            let height: CGFloat = isGuard ? rect.height : rect.height * 0.9
            path.addRect(CGRect(x: rect.minX + CGFloat(index) * width, y: rect.minY, width: width, height: height))
        }
        return path
    }
}

/// Drei Schritte bis zum Eintrag, passend zum angebotenen Hauptweg. Ohne Netz gibt es keine: Da hilft zuerst Wiederholen.
enum Z2BarcodeSteps {
    static func keys(for main: NewBarcodeLogic.Option?) -> [String] {
        switch main {
        case .readLabel: return ["z2b.code.step.camera", "z2b.code.step.name", "z2b.code.step.amount"]
        case .enterByHand: return ["z2b.code.step.write", "z2b.code.step.name", "z2b.code.step.amount"]
        default: return []
        }
    }
}

/// Ganze Seite: der gelesene Code zum Vergleichen mit der Packung, was jetzt kommt, ein Hauptknopf unten.
struct Z2BarcodeUnknownPage: View {
    let code: String
    let kind: Z2ErrorKind
    let options: [NewBarcodeLogic.Option]
    let onOption: (NewBarcodeLogic.Option) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var steps: [String] { Z2BarcodeSteps.keys(for: options.first) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.l) {
                codeCard
                words
                if !steps.isEmpty { stepList }
                // Sehr große Schrift: Die Knöpfe laufen mit, sonst bliebe für den Text kaum Platz.
                if typeSize.isAccessibilitySize { actions }
            }
            .padding(.horizontal, style.pageMargin)
            .padding(.vertical, style.spacing.s)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize {
                actions
                    .padding(.horizontal, style.pageMargin)
                    .padding(.vertical, style.spacing.s)
                    .background(style.background.color)
            }
        }
    }

    private var codeCard: some View {
        VStack(spacing: style.spacing.xs) {
            if let modules = Z2BarcodeBars.modules(code) {
                Z2BarcodeShape(modules: modules)
                    .fill(style.primaryText.color)
                    .frame(maxWidth: 285)
                    .frame(height: 80)
            }
            Text(verbatim: code)
                .font(.headline.monospacedDigit())
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("z2b.code.check"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .surfaceCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("np11.unknown.code", code) + ". " + T("z2b.code.check"))
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(T(kind == .barcodeUnknown ? "np11.unknown.title" : Z2ErrorStates.titleKey(kind)))
                .font(.title2.weight(.bold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T(kind == .barcodeUnknown ? "z2b.code.body" : Z2ErrorStates.bodyKey(kind, barcode: true)))
                .font(.body)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var stepList: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            ForEach(Array(steps.enumerated()), id: \.element) { index, key in
                HStack(alignment: .firstTextBaseline, spacing: style.spacing.m) {
                    Text(verbatim: "\(index + 1)")
                        .font(.headline.monospacedDigit())
                        .foregroundColor(style.accentTint.color)
                    Text(T(key))
                        .font(.body)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: style.spacing.xs) {
            if let main = options.first {
                Button(title(main)) { onOption(main) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
            }
            // Nebeneinander, wenn beide in eine Zeile passen, sonst untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: style.spacing.m) { links }
                VStack(spacing: 0) { links }
            }
        }
    }

    private var links: some View {
        ForEach(Array(options.dropFirst()), id: \.self) { option in
            Z2BoldLink(title: title(option)) { onOption(option) }
        }
    }

    private func title(_ option: NewBarcodeLogic.Option) -> String {
        T(Z2ErrorStates.buttonKey(Z2ErrorStates.step(for: option)))
    }
}
