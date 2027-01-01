import SwiftUI
import UIKit
import PhotoCore

/// Die Fangkarte der neuen Gestaltung (`LookVariant.bold`): oben das Foto bis hinter die Uhr, direkt darunter der Balken mit dem Schonmaß der
/// Art, dann Länge, Frage nach der Art und die Regel. Foto und Balken bleiben stehen, die Worte rollen darunter.
/// Sind Maul und Schwanzende bekannt, hat der Balken den Maßstab des Fotos, und das Schonmaß läuft als Linie durch beide. Sonst steht er
/// abgesetzt mit eigenem Maßstab da.
struct BoldCatchPage<Words: View, More: View, Actions: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let ends: FishEnds?
    let info: LengthInfo
    let gauge: CatchGauge?
    /// Die Art, für die das Schonmaß gilt.
    let species: String
    /// Nur wenn nach der Tabelle alles geprüft ist, trägt der Balken Farbe. Vorher bleibt er grau und wirkt nicht wie eine Freigabe.
    let isSettled: Bool
    /// Das Maß gilt nur in bestimmten Gewässern: Der fehlende Teil warnt, er verbietet nicht.
    let isArea: Bool
    let onClose: () -> Void
    @ViewBuilder let words: Words
    /// Beginnt erst unter dem ersten Bild.
    @ViewBuilder let more: More
    @ViewBuilder let actions: Actions

    @State private var wordsHeight: CGFloat = 0
    @State private var barHeight: CGFloat = 0
    @State private var gaugeHeight: CGFloat = 0

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            page(top: geo.safeAreaInsets.top, size: geo.size)
        }
        .background(FangStyle.paper.ignoresSafeArea())
    }

    private func page(top: CGFloat, size: CGSize) -> some View {
        let whole: CGFloat = size.height + top
        let height: CGFloat = photoHeight(whole: whole)
        let frame: CGRect = photoFrame(width: size.width, height: height, top: top)
        let scale: GaugeScale? = photoScale(frame: frame, width: size.width)
        let room: CGFloat = max(whole - height - gaugeHeight - barHeight, 0)
        return VStack(spacing: 0) {
            photo(frame: frame, scale: scale, width: size.width, height: height, top: top)
            VStack(spacing: 0) {
                if let gauge {
                    GaugeView(gauge: gauge, species: species, photoScale: scale, width: size.width, isSettled: isSettled, isArea: isArea)
                }
            }
            .readsHeight($gaugeHeight)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    words
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 14)
                        .readsHeight($wordsHeight)
                        .frame(minHeight: large ? 0 : room, alignment: .top)
                    more
                    // Sehr große Schrift: Die Knöpfe rollen mit, sonst bliebe für die Worte kaum Platz.
                    if large { buttons.padding(.top, 8) }
                }
                .padding(.horizontal, FangStyle.gutter)
            }
            .scrollBounceBehavior(.basedOnSize)
            .overlay(alignment: .bottom) { fade }
            if !large { buttons.padding(.horizontal, FangStyle.gutter).readsHeight($barHeight) }
        }
    }

    private var buttons: some View {
        VStack(spacing: 0) { actions }.padding(.bottom, 4)
    }

    private var fade: some View {
        LinearGradient(colors: [FangStyle.paper.opacity(0), FangStyle.paper], startPoint: .top, endPoint: .bottom)
            .frame(height: 14)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: Foto

    /// Das Foto gibt so weit nach, dass die Worte ganz über den Knöpfen stehen. Darunter rollt die Seite.
    private func photoHeight(whole: CGFloat) -> CGFloat {
        let screen = FangScreen.bounds.size
        // Bei sehr großer Schrift brauchen die Worte den Platz.
        if large { return screen.height < 700 ? 140 : 200 }
        var usual: CGFloat = min(screen.height * 0.36, BoldPhotoMath.guessed)
        if let ends, let reach {
            usual = BoldPhotoMath.usual(image: image.size, ends: ends, reach: reach, screen: screen, isGuess: info.span != nil)
        }
        let fold: CGFloat = whole - gaugeHeight - barHeight
        return FangFold.photo(usual: usual, least: BoldPhotoMath.lowest(screen), below: wordsHeight, fold: fold)
    }

    /// Passen der Fisch und sein Schonmaß ins Foto? `nil` = Es zeigt nur den Fang und misst nichts.
    private var reach: BoldPhotoMath.Reach? {
        guard info.best != nil, let ends else { return nil }
        return BoldPhotoMath.shown(image: image.size, ends: ends, info: info, minSize: gauge?.least ?? 0, screen: FangScreen.bounds.size)
    }

    private func photoFrame(width: CGFloat, height: CGFloat, top: CGFloat) -> CGRect {
        let box = CGSize(width: width, height: height)
        guard let ends, let reach else { return PhotoFrame.rect(image: image.size, box: box, ends: self.ends) }
        return BoldPhotoMath.frame(image: image.size, ends: ends, reach: reach, box: box, top: top)
    }

    private func photoScale(frame: CGRect, width: CGFloat) -> GaugeScale? {
        guard let ends, reach != nil, let best = info.best, BoldPhotoMath.isLevel(image: image.size, ends: ends) else { return nil }
        return GaugeScale(ends: ends, frame: frame, length: best, width: width)
    }

    private func photo(frame: CGRect, scale: GaugeScale?, width: CGFloat, height: CGFloat, top: CGFloat) -> some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: max(height - top, 1))
            .background(alignment: .bottom) {
                MeasuredPhoto(image: image, height: height, frame: frame)
                    .frame(width: width)
                    .overlay(alignment: .top) {
                        // Grund für die Uhr: hell bei dunkler Schrift, nachts umgekehrt.
                        LinearGradient(colors: [FangStyle.paper.opacity(0.8), FangStyle.paper.opacity(0)], startPoint: .top, endPoint: .bottom)
                            .frame(height: top + 24)
                    }
                    .overlay(alignment: .topLeading) {
                        if let scale { lines(scale, width: width, height: height, top: top) }
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .overlay(alignment: .topTrailing) {
                FangCircleButton(symbol: "xmark", label: T("common.close"), action: onClose)
                    .padding(.trailing, 16)
                    .padding(.top, 4)
            }
    }

    /// Das Schonmaß im Foto, genau über seiner Stelle im Balken.
    private func lines(_ scale: GaugeScale, width: CGFloat, height: CGFloat, top: CGFloat) -> some View {
        let shown: [Double] = (gauge?.photoLines ?? []).filter { scale.shows($0) }
        let isOutside: Bool = gauge?.isOutside == true && !isArea
        return ZStack(alignment: .topLeading) {
            ForEach(shown, id: \.self) { cm in
                let x: CGFloat = scale.x(cm)
                // Unter dem Kreuz beginnt die Linie tiefer.
                let start: CGFloat = top + (x > width - 68 ? 56 : 30)
                Rectangle()
                    .fill(isOutside ? GaugeView.red : Color.white)
                    .frame(width: 2, height: max(height - start, 0))
                    .padding(.horizontal, 1)
                    .background(isOutside ? Color.white.opacity(0.7) : Color.black.opacity(0.35))
                    .offset(x: x - 2, y: start)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
    }
}

/// Der Balken: grau bis zum Schonmaß mit dem Namen der Art, dann was darüber liegt oder fehlt, schraffiert die Spanne der Schätzung.
struct GaugeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let gauge: CatchGauge
    let species: String
    /// Maßstab des Fotos darüber; `nil` = eigener Maßstab, dann steht der Balken abgesetzt unter dem Foto.
    let photoScale: GaugeScale?
    let width: CGFloat
    let isSettled: Bool
    let isArea: Bool

    /// Auf dem Foto immer das kräftige Rot, auch im Dunkelmodus.
    static let red = Color(red: 0.776, green: 0.157, blue: 0.157)
    private static let zone = FangStyle.dynamic(light: 0xDDE3E8, dark: 0x2A3138)
    private static let grey = FangStyle.dynamic(light: 0x56616D, dark: 0xA9B1BC)

    private var large: Bool { typeSize.isAccessibilitySize }
    /// Ab „sehr groß“ stehen die Worte in voller Größe unter dem Balken.
    private var canLabel: Bool { typeSize < .xxLarge }
    private var height: CGFloat {
        if large { return 16 }
        guard canLabel else { return 24 }
        return FangScreen.bounds.height < 700 ? 40 : 44
    }

    var body: some View {
        let isLoose: Bool = photoScale == nil
        let inner: CGFloat = isLoose ? width - FangStyle.gutter * 2 : width
        let scale: GaugeScale = photoScale ?? GaugeScale(reach: gauge.reach, width: inner)
        let plan = GaugePlan(gauge: gauge, scale: scale, title: gauge.title, size: gauge.sizeText(species: species), canLabel: canLabel)
        VStack(alignment: .leading, spacing: 8) {
            bar(plan, scale: scale, inner: inner)
                .clipShape(RoundedRectangle(cornerRadius: isLoose ? 10 : 0, style: .continuous))
                .padding(.horizontal, isLoose ? FangStyle.gutter : 0)
                .padding(.top, isLoose ? 14 : 0)
            captions(plan)
        }
        .frame(width: width, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private func bar(_ plan: GaugePlan, scale: GaugeScale, inner: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            FangStyle.shade
            if gauge.state == .none {
                Self.zone
                if let fit = plan.label { label(fit, gauge.title, gauge.sizeText(species: species), FangStyle.ink, width: inner) }
            }
            ForEach(Array(gauge.pieces.enumerated()), id: \.offset) { _, piece in
                let span = scale.span(piece)
                let wide: CGFloat = span.upperBound - span.lowerBound
                fill(piece.kind)
                    .frame(width: wide, height: height)
                    .overlay { text(piece.kind, plan, width: wide) }
                    .offset(x: span.lowerBound)
            }
            ForEach(gauge.ticks.filter { scale.shows($0) }, id: \.self) { cm in
                Rectangle().fill(FangStyle.ink).frame(width: 2, height: height).offset(x: scale.x(cm) - 1)
            }
        }
        .frame(width: inner, height: height, alignment: .topLeading)
    }

    @ViewBuilder private func fill(_ kind: CatchGauge.Kind) -> some View {
        switch kind {
        case .zone: Self.zone
        case .sure: sure
        case .missing: isArea ? FangStyle.warn : FangStyle.bad
        case .guess: GaugeStripes(color: guess, ground: Self.zone)
        }
    }

    private var sure: Color { isSettled ? FangStyle.chartreuse : Self.grey }

    private var guess: Color {
        if gauge.isUnclear { return FangStyle.warn }
        guard gauge.isOutside else { return sure }
        return isArea ? FangStyle.warn : FangStyle.bad
    }

    @ViewBuilder private func text(_ kind: CatchGauge.Kind, _ plan: GaugePlan, width: CGFloat) -> some View {
        switch kind {
        case .zone:
            if gauge.state != .none, let fit = plan.label {
                label(fit, gauge.title, gauge.sizeText(species: species), FangStyle.ink, width: width)
            }
        case .sure:
            if gauge.state == .within { gapLabel(plan) }
        case .missing:
            gapLabel(plan)
        case .guess:
            EmptyView()
        }
    }

    @ViewBuilder private func gapLabel(_ plan: GaugePlan) -> some View {
        if plan.gapFits, let words = gauge.gapText {
            Text(words)
                .font(.system(size: GaugePlan.size, weight: .semibold))
                .foregroundStyle(FangStyle.paper)
                .lineLimit(1)
                .fixedSize()
        }
    }

    private func label(_ fit: GaugePlan.Fit, _ title: String, _ size: String, _ tint: Color, width: CGFloat) -> some View {
        VStack(spacing: 0) {
            if fit == .oneLine {
                Text(title + " " + size).font(.system(size: GaugePlan.size, weight: .semibold))
            } else {
                Text(title).font(.system(size: GaugePlan.small, weight: .semibold))
                Text(size).font(.system(size: GaugePlan.small, weight: .semibold))
            }
        }
        .foregroundStyle(tint)
        .lineLimit(1)
        .frame(width: width, height: height)
    }

    /// Was nicht in den Balken passt, steht ungekürzt darunter.
    @ViewBuilder private func captions(_ plan: GaugePlan) -> some View {
        let whole: String? = plan.label == nil ? gauge.title + " " + gauge.sizeText(species: species) : nil
        let gap: String? = plan.gapFits ? nil : gauge.gapText
        if whole != nil || gap != nil {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    if let whole { caption(whole, FangStyle.ink).fixedSize() }
                    Spacer(minLength: 0)
                    if let gap { caption(gap, gapTint).fixedSize() }
                }
                VStack(alignment: .leading, spacing: 2) {
                    if let whole { caption(whole, FangStyle.ink) }
                    if let gap { caption(gap, gapTint) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, FangStyle.gutter)
        }
    }

    private func caption(_ text: String, _ tint: Color) -> some View {
        Text(text)
            .font(FangStyle.font(15, .semibold))
            .foregroundStyle(tint)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var gapTint: Color {
        if gauge.isUnclear { return FangStyle.warn }
        guard gauge.isOutside else { return FangStyle.ink }
        return isArea ? FangStyle.warn : FangStyle.bad
    }

    private var spoken: String {
        let parts: [String?] = [gauge.title + " " + gauge.sizeText(species: species), gauge.gapText]
        return parts.compactMap { $0 }.joined(separator: ", ")
    }
}

/// Schräge Streifen: Hier irgendwo endet der Fisch.
struct GaugeStripes: View {
    let color: Color
    let ground: Color

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(ground))
            let lean: CGFloat = size.height * 0.46
            var x: CGFloat = -lean
            var path = Path()
            while x < size.width + lean {
                path.move(to: CGPoint(x: x, y: size.height))
                path.addLine(to: CGPoint(x: x + lean, y: 0))
                x += 7
            }
            context.stroke(path, with: .color(color), lineWidth: 3)
        }
        .clipped()
    }
}

/// Welche Worte in den Balken passen, mit 6 % Luft gemessen. Was nicht passt, steht darunter. Getestet.
struct GaugePlan: Equatable {
    enum Fit: Equatable { case oneLine, twoLines }

    static let size: CGFloat = 15
    static let small: CGFloat = 13
    /// Abstand der Worte zum Rand ihres Stücks, beide Seiten zusammen.
    static let air: CGFloat = 16

    let label: Fit?
    let gapFits: Bool

    /// `canLabel` = `false` bei sehr großer Schrift: Dann steht alles in voller Größe unter dem Balken.
    init(gauge: CatchGauge, scale: GaugeScale, title: String, size text: String, canLabel: Bool) {
        func room(_ kind: CatchGauge.Kind) -> CGFloat {
            guard let piece = gauge.pieces.first(where: { $0.kind == kind }) else { return 0 }
            let span = scale.span(piece)
            return span.upperBound - span.lowerBound - Self.air
        }
        let zone: CGFloat = gauge.state == .none ? scale.width - Self.air : room(.zone)
        if !canLabel {
            label = nil
        } else if Self.width(title + " " + text, Self.size) <= zone {
            label = .oneLine
        } else if max(Self.width(title, Self.small), Self.width(text, Self.small)) <= zone {
            label = .twoLines
        } else {
            label = nil
        }
        let kind: CatchGauge.Kind = gauge.state == .within ? .sure : .missing
        let hasPlace: Bool = canLabel && !gauge.isUnclear
        gapFits = hasPlace && Self.width(gauge.gapText ?? "", Self.size) <= room(kind)
    }

    static func width(_ text: String, _ size: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        return (text as NSString).size(withAttributes: [.font: font]).width * 1.06
    }
}

/// Große Länge, darunter woher sie kommt und der Weg zum Nachmessen. Auf dem kleinsten iPhone steht beides rechts neben der Zahl.
struct BoldLength: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let info: LengthInfo
    /// „Nachmessen“; `nil` = der volle Knopf unten führt schon hin.
    let onMeasure: (() -> Void)?

    private var isSmall: Bool { FangScreen.bounds.height < 700 && !typeSize.isAccessibilitySize }

    var body: some View {
        if info.best == nil {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("length.none") + ". " + T("length.noReference"))
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                link
            }
        } else if isSmall {
            HStack(alignment: .center, spacing: 12) {
                number(46)
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 0) {
                    origin(short).multilineTextAlignment(.trailing)
                    link
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                number(60)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .center, spacing: 12) {
                        origin(LengthLabel(info).word).fixedSize()
                        Spacer(minLength: 0)
                        link.fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        origin(LengthLabel(info).word)
                        link
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: 30)
            }
        }
    }

    private func number(_ size: CGFloat) -> some View {
        BigNumber(number: Self.words(info), unit: T("table.cm"), size: size)
    }

    /// „49 bis 55“, gemessen „52“, geschätzt ohne Spanne „≈ 52“.
    static func words(_ info: LengthInfo) -> String {
        guard let span = info.span else { return LengthLabel(info).number }
        let ends = CatchTable.spanText(span)
        return T("measure.span", ends.low, ends.high)
    }

    /// „Geschätzt“ oder „Selbst gemessen“.
    private var short: String {
        guard LengthLabel(info).origin == .estimated else { return LengthLabel(info).word }
        let word = T("length.estimated.word")
        return word.prefix(1).localizedUppercase + word.dropFirst()
    }

    private func origin(_ text: String) -> some View {
        Text(text)
            .font(BoldCatchStyle.side(15))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var link: some View {
        if let onMeasure {
            Button(action: onMeasure) {
                Text(T("result.measure.action"))
                    .font(BoldCatchStyle.side(15, .semibold))
                    .foregroundStyle(FangStyle.chartreuse)
                    .lineLimit(1)
                    .frame(minWidth: 44, minHeight: 44, alignment: isSmall ? .topTrailing : .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // Die Tippfläche ist höher als das Wort, der leere Teil zählt nicht als Abstand.
            .padding(.vertical, typeSize.isAccessibilitySize ? 0 : (isSmall ? 0 : -8))
            .padding(.bottom, isSmall ? -12 : 0)
        }
    }
}

enum BoldCatchStyle {
    /// Nebentexte wachsen bis zur zweiten Stufe der Bedienungshilfen, Schutzhinweise nehmen die volle Größe (`FangStyle.font`).
    static func side(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        let scaled: CGFloat = FangStyle.bounded(size, UIFontMetrics(forTextStyle: .body).scaledValue(for: size))
        return .system(size: min(scaled, size * 1.95), weight: weight)
    }
}

/// Zeile mit Haarlinie darüber: links die Angabe, rechts der Wert; passt beides nicht nebeneinander, steht der Wert darunter.
struct BoldFactRow: View {
    let title: String
    let value: String
    var valueTint: Color = FangStyle.sub
    /// Eine laufende Schonzeit steht halbfett da und wächst ohne Grenze mit.
    var isStrong = false
    var hasChevron = false

    private var font: Font { isStrong ? FangStyle.font(17, .semibold) : BoldCatchStyle.side(17) }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                Text(title).foregroundStyle(FangStyle.ink).fixedSize()
                Spacer(minLength: 0)
                HStack(spacing: 8) {
                    Text(value).foregroundStyle(valueTint).fixedSize()
                    if hasChevron { FangChevron() }
                }
            }
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).foregroundStyle(FangStyle.ink)
                    Text(value).foregroundStyle(valueTint)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if hasChevron { FangChevron() }
            }
        }
        .font(font)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
        .contentShape(Rectangle())
    }
}

/// Schutzhinweis mit Warnzeichen: Verwechslungsart, Gewässer.
struct BoldNotice: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            if !typeSize.isAccessibilitySize {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(FangStyle.warn)
                    .accessibilityHidden(true)
            }
            Text(text)
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
