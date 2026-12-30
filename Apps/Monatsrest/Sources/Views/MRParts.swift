import CoreText
import SwiftUI
import UIKit
import PhotoCore

// Bausteine aller Bildschirme: Kopf, Zeilen, Verweise, Knopf, große Zahl, Eingabefelder, Blätter.

// MARK: - Kopf

/// Der eine Seitentitel 28/34, ausgewogen umbrochen. Wächst mit der Schrift bis 38 und wird nur so klein,
/// dass das längste Wort in eine Zeile passt: „Kontoauszug“ bricht nie mitten im Wort.
struct MRTitle: View {
    let text: String
    /// Zeichen rechts daneben, die Platz brauchen.
    var icons = 0
    var color = MR.ink
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ text: String, icons: Int = 0, color: Color = MR.ink) {
        self.text = text
        self.icons = icons
        self.color = color
    }

    var body: some View {
        let m = MRType.title.metrics(typeSize)
        let side: CGFloat = typeSize.isAccessibilitySize ? 54 : 44
        let width = MRGrid.inner - (icons > 0 ? CGFloat(icons) * side - 11 : 0)
        let size = Self.size(text, wanted: m.size, width: width)
        let font = MRFace.regular.ui(size)
        let line = size * m.line / m.size
        let tight = MRBalance.lines(text, font: font, tracking: size * MRType.title.tracking, width: width)
        let wide = MRBalance.lines(text, font: font, tracking: size * MRType.title.tracking, space: size * MRType.wordSpace, width: width)
        // Die weiteren Wortabstände kosten nie eine Zeile mehr.
        let fits = wide.count == tight.count
        let lines = fits ? wide : tight
        VStack(alignment: .leading, spacing: line - font.lineHeight) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(MRType.title.spaced(line, size: size, wordSpace: fits ? MRType.wordSpace : 0)).font(MRFace.regular.font(size)).lineLimit(1).fixedSize()
            }
        }
        .padding(.vertical, (line - font.lineHeight) / 2)
        .foregroundStyle(color)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
        .accessibilityAddTraits(.isHeader)
    }

    /// Größte Schrift bis 38, bei der jedes Wort in `width` passt.
    static func size(_ text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        let size = min(wanted, 38)
        let font = MRFace.regular.ui(size)
        let widest = text.split(whereSeparator: \.isWhitespace)
            .map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        return widest > width ? (size * width / widest).rounded(.down) : size
    }
}

/// Zwei Seiten in einer: beide Titel nebeneinander, der gewählte in Tinte. Bei Platzmangel untereinander.
struct MRTwin: View {
    let first: String
    let second: String
    @Binding var onSecond: Bool

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 18) { pair }
            VStack(alignment: .leading, spacing: 0) { pair }
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }

    @ViewBuilder
    private var pair: some View {
        title(first, false)
        title(second, true)
    }

    private func title(_ text: String, _ value: Bool) -> some View {
        let active = onSecond == value
        return Button {
            if !active { Haptics.tick() }
            onSecond = value
        } label: {
            Text(text).mr(.title).foregroundStyle(active ? MR.ink : MR.mute).lineLimit(1).fixedSize().mrTap(5)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? [.isSelected] : [])
    }
}

/// Titelzeile: links der Titel, rechts Zeichen 24 mit Tippfläche 44; ihre rechte Spitze steht auf der Textkante.
struct MRHead<Title: View, Icons: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var title: Title
    @ViewBuilder var icons: Icons

    var body: some View {
        let large = typeSize.isAccessibilitySize
        HStack(alignment: .top, spacing: 0) {
            title
            Spacer(minLength: 0)
            HStack(spacing: 0) { icons }
                .frame(height: large ? 45 : 34)
                .padding(.trailing, large ? -17 : -15)
        }
    }
}

/// Zeichen in der Titelzeile.
struct MRHeadButton: View {
    let glyph: MRGlyph
    let label: String
    let id: String
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 54 : 44
        Button(action: action) {
            MRIcon(glyph: glyph, large: 34).foregroundStyle(MR.ink)
                .frame(width: side, height: side)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }
}

/// Titelzeile eines Vollbilds oder Blatts: Titel und Schließen-Kreuz.
struct MRCloseHead: View {
    let title: String
    var label = T("common.close")
    var id = "close"
    let onClose: () -> Void

    var body: some View {
        MRHead { MRTitle(title, icons: 1) } icons: { MRHeadButton(glyph: .close, label: label, id: id, action: onClose) }
    }
}

/// Abschnittskopf 18/24, daneben optional ein Zusatz in klein und rechts ein Verweis; bei großer Schrift darunter.
struct MRSectionHead<Trailing: View>: View {
    let title: String
    var note: String?
    @ViewBuilder var trailing: Trailing
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let note, typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                head(nil)
                small(note).mrWrap()
            }
        } else {
            head(note)
        }
    }

    private func head(_ note: String?) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                name.lineLimit(1)
                if let note { small(note).lineLimit(1).fixedSize() }
                Spacer(minLength: 8)
                trailing
            }
            VStack(alignment: .leading, spacing: 0) {
                name
                if let note { small(note).mrWrap() }
                trailing
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func small(_ text: String) -> some View { Text(text).mr(.note).foregroundStyle(MR.sub) }

    private var name: some View {
        Text(MRType.section.spaced(title, size: MRType.section.metrics(typeSize).size)).mr(.section).foregroundStyle(MR.ink).mrWrap()
            .accessibilityAddTraits(.isHeader)
    }
}

extension MRSectionHead where Trailing == EmptyView {
    init(title: String) {
        self.title = title
        trailing = EmptyView()
    }
}

// MARK: - Zeilen

/// Trennlinie 1 pt.
struct MRRule: View {
    var color = MR.hair

    var body: some View {
        color.frame(height: 1).accessibilityHidden(true)
    }
}

/// Name links, Wert rechts, senkrecht mittig; bei sehr großer Schrift untereinander.
struct MRRow<Leading: View, Value: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Innenabstand oben und unten.
    var padding: CGFloat = 10
    /// Innenabstand bei sehr großer Schrift.
    var largePadding: CGFloat = 16
    /// Abstand zwischen beiden, nebeneinander und untereinander.
    var gap: CGFloat = 12
    var largeGap: CGFloat = 4
    @ViewBuilder var leading: Leading
    @ViewBuilder var value: Value

    var body: some View {
        let large = typeSize.isAccessibilitySize
        Group {
            if large {
                VStack(alignment: .leading, spacing: largeGap) {
                    leading
                    value
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(alignment: .center, spacing: 0) {
                    leading
                    Spacer(minLength: gap)
                    value.layoutPriority(1)
                }
            }
        }
        .padding(.vertical, large ? largePadding : padding)
        .contentShape(Rectangle())
    }
}

/// Zeile eines Formulars: Haarlinie oben (außer in der ersten), 53 hoch, mit Nebenzeile 65.
struct MRFormRow<Note: View, Value: View>: View {
    let title: String
    var color = MR.ink
    var first = false
    var hasNote = true
    @ViewBuilder var note: Note
    @ViewBuilder var value: Value

    var body: some View {
        VStack(spacing: 0) {
            if !first { MRRule() }
            MRRow(padding: hasNote ? 12 : 15) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).mr(.text).foregroundStyle(color).mrWrap()
                    note
                }
            } value: { value }
        }
    }
}

extension MRFormRow where Note == EmptyView {
    init(_ title: String, color: Color = MR.ink, first: Bool = false, @ViewBuilder value: () -> Value) {
        self.title = title
        self.color = color
        self.first = first
        hasNote = false
        note = EmptyView()
        self.value = value()
    }
}

/// Wert zum Wählen, violett mit Pfeil; die Spitze des Pfeils steht auf der Textkante.
struct MRValue: View {
    let text: String
    var glyph = MRGlyph.chevronDown
    var type = MRType.text
    var turned = false

    var body: some View {
        HStack(spacing: 4) {
            Text(text).mr(type).multilineTextAlignment(.trailing)
            MRIcon(glyph: glyph, size: 16, large: 24, lineWidth: 1.9)
                .rotationEffect(.degrees(turned ? 180 : 0))
                .padding(.trailing, -4)
        }
        .foregroundStyle(MR.ac)
    }
}

/// Formularzeile, deren Wert ein Menü oder eine Seite öffnet.
struct MRChoiceRow: View {
    let title: String
    let value: String
    var glyph = MRGlyph.chevronDown
    var first = false

    var body: some View {
        MRFormRow(title, first: first) { MRValue(text: value, glyph: glyph) }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
    }
}

/// Vorschlag zum Hinzufügen: Name und Plus.
struct MRPlusRow: View {
    let title: String
    var first = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                if !first { MRRule() }
                HStack(spacing: 12) {
                    Text(title).mr(.text).foregroundStyle(MR.ink).mrWrap()
                    Spacer(minLength: 0)
                    MRIcon(glyph: .plus, size: 22, lineWidth: 1.8).foregroundStyle(MR.ac).padding(.trailing, -5)
                }
                .padding(.vertical, 15)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Buchungszeile: Name, darunter Tag oder Kategorie; Betrag rechts (bei großer Schrift darunter).
struct BookingRow: View {
    let title: String
    let detail: String
    let amount: String
    /// Erledigt: ruhige Schriftfarbe.
    var quiet = false
    var income = false
    /// Mit dem gefüllten Punkt der Restlinie vor der Nebenzeile.
    var marked = false

    var body: some View {
        MRRow {
            RowTexts(title: title, detail: detail, quiet: quiet, marked: marked)
        } value: {
            Text(amount).mr(.amount).foregroundStyle(income ? MR.ok : quiet ? MR.sub : MR.ink).lineLimit(1).fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Name (höchstens drei Zeilen, bei größter Schrift fünf) und Nebenzeile.
struct RowTexts: View {
    let title: String
    let detail: String
    var quiet = false
    var marked = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).mr(.text).foregroundStyle(quiet ? MR.sub : MR.ink).lineLimit(typeSize.isAccessibilitySize ? 5 : 3)
            HStack(spacing: 6) {
                if marked { RampRing(isFilled: true).padding(0.75).accessibilityHidden(true) }
                Text(detail).mr(.note).foregroundStyle(MR.sub).lineLimit(typeSize.isAccessibilitySize ? 4 : 2)
            }
        }
        .mrWrap()
    }
}

/// Verweis: violetter Text, Tippfläche 44 hoch.
struct MRLink: View {
    let title: String
    var type = MRType.text
    var color = MR.ac
    var glyph: MRGlyph?
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ title: String, type: MRType = .text, color: Color = MR.ac, glyph: MRGlyph? = nil) {
        self.title = title
        self.type = type
        self.color = color
        self.glyph = glyph
    }

    var body: some View {
        HStack(spacing: 8) {
            if let glyph { MRIcon(glyph: glyph, size: glyph == .plus ? 22 : 20, lineWidth: glyph == .plus ? 1.8 : 1.65).padding(.leading, -5).padding(.trailing, glyph == .doc ? -3 : 0) }
            Text(title).mr(type).mrWrap()
        }
        .foregroundStyle(color)
        .frame(minHeight: typeSize.isAccessibilitySize ? 60 : 44)
        .contentShape(Rectangle())
    }
}

/// Kurzer Verweis in einer Zeile („Alle“, „So gerechnet“, „Notiz“): nur der Text zählt für den Abstand, die Tippfläche ist größer.
struct MRInlineLink: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title).mr(.link).foregroundStyle(MR.ac).lineLimit(1).fixedSize().mrTap(12, 8)
    }
}

/// Offener Kreis zum Antippen (violett), gewählt gefüllt mit Haken.
struct MRCircle: View {
    let isOn: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 38 : 26
        ZStack {
            if isOn {
                Circle().fill(MR.btn)
                MRIcon(glyph: .check, size: 18, lineWidth: 2.2).foregroundStyle(MR.onBtn)
            } else {
                Circle().strokeBorder(MR.ac, lineWidth: 1.5)
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

/// Erledigt: nur der Haken, so breit wie der Kreis.
struct MRTick: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 38 : 26
        MRIcon(glyph: .check, size: 18, lineWidth: 2.2).foregroundStyle(MR.ac)
            .frame(width: side, height: side)
    }
}

/// „bitte prüfen“ unter dem Feldnamen: offene Stelle, kein Fehler.
struct MRCheckNote: View {
    let text: String

    var body: some View { Text(text).mr(.noteStrong).foregroundStyle(MR.warn) }
}

/// Schalter in iOS-Form (44 × 26).
struct MRToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
            Haptics.tick()
        } label: {
            MRRow(padding: 0, largePadding: 0) { configuration.label } value: { MRSwitch(isOn: configuration.isOn) }
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

private struct MRSwitch: View {
    let isOn: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let scale: CGFloat = typeSize.isAccessibilitySize ? 1.25 : 1
        ZStack(alignment: isOn ? .trailing : .leading) {
            Capsule(style: .continuous).fill(isOn ? MR.ac : MR.bar)
            Circle().fill(Color.white).frame(width: 22 * scale, height: 22 * scale).padding(2 * scale)
        }
        .frame(width: 44 * scale, height: 26 * scale)
        .padding(.vertical, -2)
        .animation(.easeOut(duration: 0.15), value: isOn)
    }
}

/// Schalterzeile im Formular.
struct MRToggleRow: View {
    let title: String
    var note: String?
    var first = false
    @Binding var isOn: Bool

    var body: some View {
        VStack(spacing: 0) {
            if !first { MRRule() }
            Toggle(isOn: $isOn) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).mr(.text).foregroundStyle(MR.ink)
                    if let note { Text(note).mr(.note).foregroundStyle(MR.sub) }
                }
                .mrWrap()
            }
            .toggleStyle(MRToggleStyle())
            .padding(.vertical, note == nil ? 15 : 12)
        }
    }
}

// MARK: - Knopf und Fuß

/// Der eine volle Knopf einer Seite: 56 hoch, Kapsel. Gesperrt: Fläche Schiene, Schrift Nebentext.
struct MRButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { MRButtonBody(configuration: configuration) }
}

private struct MRButtonBody: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let height: CGFloat = typeSize.isAccessibilitySize ? 84 : 56
        let shape = RoundedRectangle(cornerRadius: height / 2, style: .circular)
        configuration.label
            .mr(.button)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(isEnabled ? MR.onBtn : MR.sub)
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(isEnabled ? MR.btn : MR.track, in: shape)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(shape)
    }
}

/// Fuß: Haarlinie, 12, Inhalt, Rand unten. Über der Tastatur 16 Abstand und ohne Linie.
struct MRFoot<Content: View>: View {
    var line = true
    @ViewBuilder var content: Content
    @State private var typing = false

    var body: some View {
        VStack(spacing: 0) { content }
            .padding(.horizontal, MRGrid.margin)
            .padding(.top, line ? 13 : 12)
            .padding(.bottom, typing ? 16 : MRGrid.bottom)
            .frame(maxWidth: .infinity)
            .background(MR.bg)
            .overlay(alignment: .top) { if line && !typing { MRRule() } }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in typing = true }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in typing = false }
    }
}

/// Kleiner Text, mittig und ausgewogen umbrochen (Bedingungen, „Noch offen: 2 …“).
struct MRCenteredNote: View {
    let text: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let font = MRFace.text.ui(MRType.note.metrics(typeSize).size)
        let lines = MRBalance.lines(text, font: font, width: MRGrid.inner)
        VStack(spacing: 0) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in Text(verbatim: line).mr(.note).fixedSize() }
        }
        .foregroundStyle(MR.sub)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}

// MARK: - Große Zahl

/// Maße der großen Zahl: schrumpft einzeilig auf die Breite; die sichtbare Tinte beginnt bei 26 wie der Titel.
struct BigNumber {
    let size: CGFloat
    let unit: CGFloat
    /// Leerraum links vom ersten Zeichen, der über den Rand hinausrückt.
    let shift: CGFloat
    var line: CGFloat { (size * 1.12).rounded() }

    init(_ text: String, type: MRType, symbol: String, cursor: Bool = false, typeSize: DynamicTypeSize, width: CGFloat) {
        let wanted = type.metrics(typeSize).size
        unit = (wanted * (wanted >= 66 ? 0.44 : 0.55)).rounded()
        let sign = (symbol as NSString).size(withAttributes: [.font: MRFace.regular.ui(unit)]).width
        let free = width - sign - 10 - (cursor ? 8 : 0)
        let full = (text as NSString).size(withAttributes: [.font: MRFace.light.ui(wanted), .kern: wanted * MRType.big.tracking]).width
        size = full > free ? max(wanted * 0.4, wanted * free / full) : wanted
        shift = Self.leadingSpace(text, MRFace.light.ui(size)) - 2
    }

    static func leadingSpace(_ text: String, _ font: UIFont) -> CGFloat {
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: String(text.prefix(1)), attributes: [.font: font]))
        let box = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        return box.isNull || box.isInfinite ? 0 : box.minX
    }
}

/// Große Zahl mit Währung daneben, beim Tippen mit Schreibmarke. Im Sichtschutz stehen drei Punkte auf der Mitte der Ziffern; die Zeile
/// bleibt genau so hoch, darunter springt nichts.
struct BigAmount: View {
    let text: String
    let currency: String
    var type = MRType.big
    var color = MR.ink
    var cursor = false
    private var isMasked = false
    @Environment(\.dynamicTypeSize) private var typeSize

    init(text: String, currency: String, type: MRType = .big, cursor: Bool = false) {
        self.text = text
        self.currency = currency
        self.type = type
        self.cursor = cursor
    }

    /// Stand mit Minus und in Rot, im Sichtschutz verborgen.
    init(_ value: Decimal, currency: String, type: MRType = .big) {
        text = (value < 0 ? "−" : "") + abs(value).plain
        isMasked = MRPrivacy.hidden
        self.currency = currency
        self.type = type
        color = value < 0 ? MR.over : MR.ink
    }

    var body: some View {
        let symbol = MRCurrency.symbol(currency)
        let leads = MRCurrency.leads(currency)
        let n = BigNumber(text, type: type, symbol: symbol, cursor: cursor, typeSize: typeSize, width: MRGrid.inner)
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            if leads { unit(symbol, n).padding(.trailing, 6) }
            Text(verbatim: text).font(MRFace.light.font(n.size)).tracking(n.size * MRType.big.tracking)
                .lineLimit(1).fixedSize()
                .padding(.vertical, (n.line - MRFace.light.ui(n.size).lineHeight) / 2)
                .padding(.leading, leads ? 0 : -n.shift)
            if cursor {
                Color.clear.frame(width: 2, height: 1).padding(.leading, 5)
            }
            if !leads { unit(symbol, n).padding(.leading, 7) }
        }
        .foregroundStyle(color)
        .overlay(alignment: .leading) {
            if cursor { mark(n, leads: leads, symbol: symbol) }
        }
        .opacity(isMasked ? 0 : 1)
        .accessibilityHidden(isMasked)
        .overlay(alignment: .topLeading) { if isMasked { dots(n) } }
        // Die Summe 44/49 steht einen Punkt enger am Text darunter, wie im Entwurf.
        .padding(.bottom, type == .figure ? -1 : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Drei Punkte ab derselben Kante wie die Ziffern (26), auf der Mitte ihrer Höhe.
    private func dots(_ n: BigNumber) -> some View {
        let side = MRMask.side(type, typeSize)
        let font = MRFace.light.ui(n.size)
        let baseline = (n.line - font.lineHeight) / 2 + font.ascender
        return HStack(spacing: side) {
            ForEach(0..<3, id: \.self) { _ in Circle().fill(color).frame(width: side, height: side) }
        }
        .padding(.leading, MRMask.lead)
        .padding(.top, baseline - font.capHeight / 2 - side / 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(MRPrivacy.mask)
    }

    private func unit(_ symbol: String, _ n: BigNumber) -> some View {
        Text(verbatim: symbol).font(MRFace.regular.font(n.unit)).tracking(n.unit * -0.02)
            .foregroundStyle(cursor ? MR.sub : color)
            .lineLimit(1).fixedSize()
            .padding(.vertical, (n.line - MRFace.regular.ui(n.unit).lineHeight) / 2)
    }

    /// Schreibmarke hinter der Zahl, senkrecht in der Mitte der Zeile.
    private func mark(_ n: BigNumber, leads: Bool, symbol: String) -> some View {
        let digits = (text as NSString).size(withAttributes: [.font: MRFace.light.ui(n.size), .kern: n.size * MRType.big.tracking]).width
        let sign = (symbol as NSString).size(withAttributes: [.font: MRFace.regular.ui(n.unit), .kern: n.unit * -0.02]).width
        return RoundedRectangle(cornerRadius: 1).fill(MR.ac).frame(width: 2, height: (n.size * 0.86).rounded())
            .padding(.leading, digits + 5 + (leads ? sign + 6 : -n.shift))
            .accessibilityHidden(true)
    }
}

/// Maße der drei Punkte, die im Sichtschutz für einen großen Betrag stehen.
enum MRMask {
    /// Wie die Tinte der großen Zahl: 26 vom Bildrand.
    static let lead: CGFloat = 2

    /// Durchmesser und Abstand: 12 bei der großen Zahl, 8 bei der Summe.
    static func side(_ type: MRType, _ typeSize: DynamicTypeSize) -> CGFloat { (type.metrics(typeSize).size * 0.18).rounded() }
}

/// Was ein Betrag bewirkt: links in Worten, um wie viel sich jeder Tag ändert, rechts der neue Tagesbetrag.
/// Dieselbe Reihe beim Tippen und unter dem Bon.
struct AfterLine: View {
    let now: MonthSummary
    let then: MonthSummary
    /// Noch kein Betrag: nur der heutige Tagesbetrag.
    let isEmpty: Bool
    let currency: String
    /// Bei großer Schrift nur Name und Betrag, wenn es passt in einer Zeile: Beim Tippen zählt jede Zeile.
    var isShort = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isOver: Bool { then.rest < 0 }
    private var title: String { T(Self.titleKey(then, isEmpty: isEmpty)) }

    /// Am letzten Tag gibt es kein „pro Tag“ mehr, nur noch, was übrig ist.
    static func titleKey(_ then: MonthSummary, isEmpty: Bool) -> String {
        if then.rest < 0 { return "pad.afterMinus" }
        if then.daysLeft == 1 { return isEmpty ? "pad.nowLast" : "pad.afterLast" }
        return isEmpty ? "pad.now" : "pad.after"
    }

    /// „8 Tage je 2,93 € weniger“: genau der Unterschied der beiden angezeigten Tagesbeträge. `nil`, wenn sich kein Cent ändert
    /// oder der Monat vorher oder nachher im Minus ist. Am letzten Tag steht da nur, dass es der letzte ist.
    static func change(_ now: MonthSummary, _ then: MonthSummary, _ currency: String) -> String? {
        if then.daysLeft == 1 { return then.rest < 0 ? nil : T("pad.lastDay") }
        let difference = then.perDay.asShown - now.perDay.asShown
        guard now.rest > 0, then.rest >= 0, difference != 0 else { return nil }
        let amount = abs(difference).money(currency)
        return T(difference < 0 ? "pad.daysLess" : "pad.daysMore", then.daysLeft, amount)
    }

    var body: some View {
        Group { if isShort && typeSize.isAccessibilitySize { short } else { full } }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
    }

    private var short: some View {
        ViewThatFits(in: .horizontal) {
            line(.link)
            line(.note)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).mr(.text).foregroundStyle(MR.ink).mrWrap()
                value
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func line(_ type: MRType) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(title).mr(type).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
            Spacer(minLength: 8)
            value
        }
    }

    private var value: some View {
        Text(isOver ? then.rest.balancePlain(currency) : then.perDay.money(currency)).mr(.amountLarge)
            .foregroundStyle(isOver ? MR.over : MR.ac)
            .lineLimit(1)
            .fixedSize()
    }

    private var full: some View {
        MRRow(padding: 0, largePadding: 0, gap: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).mr(.text).foregroundStyle(MR.ink)
                if let change = Self.change(now, then, currency) { Text(change).mr(.note).foregroundStyle(MR.sub) }
            }
            .mrWrap()
        } value: { value }
        // Platz für zwei Zeilen: Bei der ersten Ziffer rückt darunter nichts.
        .frame(minHeight: 40)
    }

    /// „Danach pro Tag 106,36 €, 8 Tage je 2,93 € weniger“
    private var spoken: String {
        let value = isOver ? then.rest.balancePlain(currency) : then.perDay.money(currency)
        return title + " " + value + (Self.change(now, then, currency).map { ", " + $0 } ?? "")
    }
}

// MARK: - Eingabe

/// Hinweis in einem leeren Feld.
func MRPrompt(_ text: String, color: Color = MR.mute) -> Text { Text(verbatim: text).foregroundStyle(color) }

/// Betrag zum Tippen. Beim Tippen steht genau das Getippte da, sonst der Betrag in der Schreibweise der App.
struct MRAmountField: View {
    let label: String
    @Binding var text: String
    let currency: String
    var type = MRType.amountLarge
    /// Statt einer leeren Zahl, violett („eintragen“).
    var prompt: String?
    /// Tastatur gleich öffnen.
    var opensKeyboard = false
    @FocusState private var focused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let value = Decimal.parse(text)
        let shows = !focused && value != nil
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            TextField(label, text: $text, prompt: MRPrompt(focused ? "" : prompt ?? "0", color: prompt == nil ? MR.mute : MR.ac))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(large ? .leading : .trailing)
                .font(prompt != nil && text.isEmpty ? MRType.text.font(typeSize) : type.font(typeSize))
                .foregroundStyle(shows ? Color.clear : MR.ink)
                .focused($focused)
                .overlay(alignment: large ? .leading : .trailing) {
                    if shows, let value {
                        Text(value.money(currency)).font(type.font(typeSize)).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
                            .allowsHitTesting(false).accessibilityHidden(true)
                    }
                }
                .accessibilityLabel(label)
            if focused { Text(MRCurrency.symbol(currency)).font(MRType.text.font(typeSize)).foregroundStyle(MR.sub).accessibilityHidden(true) }
        }
        .frame(minWidth: 90, maxWidth: large ? CGFloat.infinity : prompt == nil ? 190 : 130)
        .frame(height: type.metrics(typeSize).line)
        .mrTap(15)
        .onTapGesture { focused = true }
        .task {
            guard opensKeyboard else { return }
            await MRKeyboard.settle()
            focused = true
        }
    }
}

/// Textfeld im Formular: Name links, Eingabe rechtsbündig.
struct MRTextRow: View {
    let title: String
    let prompt: String
    @Binding var text: String
    var first = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        MRFormRow(title, first: first) {
            TextField(title, text: $text, prompt: MRPrompt(prompt, color: MR.ac))
                .font(MRType.text.font(typeSize))
                .foregroundStyle(MR.ink)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                .submitLabel(.done)
                .frame(maxWidth: typeSize.isAccessibilitySize ? CGFloat.infinity : MRGrid.inner * 0.66)
                .frame(height: MRType.text.metrics(typeSize).line)
                .mrTap(15)
        }
    }
}

enum MRKeyboard {
    /// Erst wenn die Seite steht: Eine Tastatur mitten im Aufbau ruckelt oder bleibt ganz aus.
    static func settle() async { try? await Task.sleep(nanoseconds: 350_000_000) }

    @MainActor
    static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Blätter

private struct MRHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value += nextValue() }
}

private extension View {
    func mrMeasured() -> some View {
        background(GeometryReader { Color.clear.preference(key: MRHeightKey.self, value: $0.size.height) })
    }
}

/// Blatt: Inhalt ab 20 unter der Kante, optional ein fester Fuß. Kurze Blätter sind so hoch wie ihr Inhalt, sonst ganz offen.
struct MRSheetPage<Content: View, Foot: View>: View {
    var fits = false
    /// Luft unter dem Inhalt.
    var bottom: CGFloat = 16
    /// Öffnet sich mit Tastatur: Sie verdeckt den Platz des Home-Strichs, das Blatt braucht ihn nicht dazu.
    var opensKeyboard = false
    @ViewBuilder var content: Content
    @ViewBuilder var foot: Foot
    @State private var height: CGFloat = 420

    /// Ganz offen bleibt ein Hauch unter der vollen Höhe: So rückt iOS die Seite dahinter nicht als Karte nach hinten.
    private var detent: PresentationDetent {
        guard fits else { return .fraction(0.999) }
        let home: CGFloat = opensKeyboard && !MRGrid.isSmall ? 34 : 0
        return .height(min(height, MRGrid.screen.height - 90) - home)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) { content }
                    .padding(.horizontal, MRGrid.margin)
                    .padding(.top, 20)
                    .padding(.bottom, bottom)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { MRKeyboard.dismiss() }
                    .mrMeasured()
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            foot.mrMeasured()
        }
        .onPreferenceChange(MRHeightKey.self) { new in
            Task { @MainActor in if new > 0 { height = new } }
        }
        .background(MR.bg.ignoresSafeArea())
        .presentationDetents([detent])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(MRGrid.isSmall ? 14 : 28)
    }
}

extension View {
    /// Begonnene Eingaben gehen nie still verloren: Das Kreuz fragt einmal nach.
    func mrAsksDiscard(_ asking: Binding<Bool>, discard: @escaping () -> Void) -> some View {
        confirmationDialog(T("draft.title"), isPresented: asking, titleVisibility: .visible) {
            Button(T("draft.discard"), role: .destructive, action: discard)
            Button(T("draft.keep"), role: .cancel) {}
        }
    }
}

/// Blatt zum Eingeben: Titel mit Kreuz, Zeilen, unten fest „Sichern“. Ist etwas geändert, schließt Wischen es nicht, und das Kreuz fragt.
struct MRForm<Title: View, Content: View>: View {
    var fits = false
    var opensKeyboard = false
    var hasChanges = false
    let canSave: Bool
    let onCancel: () -> Void
    let onSave: () -> Void
    @ViewBuilder var title: Title
    @ViewBuilder var content: Content
    @State private var asksDiscard = false

    var body: some View {
        MRSheetPage(fits: fits, opensKeyboard: opensKeyboard) {
            MRHead { title } icons: { MRHeadButton(glyph: .close, label: T("common.cancel"), id: "cancel", action: cancel) }
            VStack(alignment: .leading, spacing: 0) { content }.padding(.top, 12)
        } foot: {
            MRFoot {
                Button(action: onSave) { Text(T("common.save")) }
                    .buttonStyle(MRButtonStyle())
                    .disabled(!canSave)
                    .accessibilityIdentifier("save")
            }
        }
        .interactiveDismissDisabled(hasChanges)
        .mrAsksDiscard($asksDiscard, discard: onCancel)
    }

    private func cancel() {
        guard hasChanges else { return onCancel() }
        MRKeyboard.dismiss()
        asksDiscard = true
    }
}
