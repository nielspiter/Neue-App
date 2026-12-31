import SwiftUI
import PhotoCore

// Design „Schaufenster“, Startseite: Summe groß, vier Zahlen als schiebbare Zeile, ein Teil mit offenem Schritt groß, die
// übrigen halb so breit; ab 12 Teilen Zeilen. Suche und Kamera unten. Die Daten liefert `StackView`.

/// Aufbau der Liste (reine Regel, testbar).
enum StartLayout {
    enum Style: Equatable { case tiles, rows }
    static let rowsFrom = 12
    static let tileHeight: CGFloat = 158

    /// Fast quadratisch: Schuhe und Taschen liegen meist quer und wären in hohen Kacheln angeschnitten.
    static func soldHeight(_ size: CGSize) -> CGFloat { size.height < 700 ? 160 : 176 }

    /// Höhe des großen Fotos nach der Größe des iPhones: Bis zu drei Teile stehen ganz über der Suche, ein einziges füllt die Seite.
    static func heroHeight(count: Int, size: CGSize) -> CGFloat {
        let narrow = size.width < 360, short = size.height < 700
        if count == 1 { return min(420, max(narrow ? 150 : 190, size.height - (short ? 359 : 432))) }
        if narrow { return 120 }
        if short { return 200 }
        return 256
    }

    /// Beispielfoto des leeren Starts: so hoch, dass Titel, Satz und Knopf darunter ohne Rollen zu sehen sind.
    static func exampleHeight(_ size: CGSize) -> CGFloat {
        min(470, max(150, size.height - (size.width < 360 ? 350 : size.height < 700 ? 318 : 382)))
    }

    /// Zwei Spalten bis 11 Teile, ab 12 und auf niedrigen iPhones Zeilen; bei der Suche immer Zeilen, bei „Verkauft“ immer zwei Spalten.
    static func style(count: Int, searching: Bool, sold: Bool, height: CGFloat) -> Style {
        if searching { return .rows }
        return sold || (count < rowsFrom && height >= 700) ? .tiles : .rows
    }

    /// Groß erscheint nur ein Teil, das etwas braucht (oder das einzige Teil), und nur in der Gesamtansicht.
    static func hero<Item>(_ items: [Item], showsAll: Bool, needs: (Item) -> Bool) -> Int? {
        guard showsAll else { return nil }
        if let index = items.firstIndex(where: needs) { return index }
        return items.count == 1 ? 0 : nil
    }
}

/// Text unter einem Teil auf der Startseite.
struct WareLine: Equatable {
    let text: String
    let open: Bool

    /// `begun`: Die Zeile steht in der Gruppe „Begonnen“; dort genügt die Börse.
    @MainActor
    static func make(_ content: StackRowContent, item: ClosetItem, begun: Bool = false) -> WareLine {
        if item.stage.isSold { return WareLine(text: soldText(item), open: false) }
        // Dieselbe Zahl wie am Teil, in den Inseraten und beim Ergänzen.
        if content.isOpen {
            let left = MissingCount.of(item)
            if left > 0 { return WareLine(text: MissingNamesLine.count(left), open: true) }
        }
        if content.isOpen, let analysis = item.analysis,
           case .size? = MissingField.of(analysis, facts: item.confirmedFacts, dimensions: nil) {
            return WareLine(text: T("show.line.size"), open: true)
        }
        if content.isOpen { return WareLine(text: content.nextTask ?? content.status, open: true) }
        let markets = Self.markets(of: item)
        let state = T(item.stage >= .listed ? "stack.filter.online" : "show.state.started")
        if markets.isEmpty { return WareLine(text: state, open: false) }
        let words: [String] = begun ? markets : [state] + markets
        return WareLine(text: words.joined(separator: ", "), open: false)
    }

    /// Börsen zum Wort davor: bei „Online“ nur, wo es online ist, sonst, wo es begonnen ist.
    static func markets(of item: ClosetItem) -> [String] {
        let wanted: BoerseListing.Status = item.stage >= .listed ? .listed : .handedOver
        return Boerse.ID.allCases.filter { item.listing(on: $0)?.status == wanted }.map { Boerse.find($0).name }
    }

    /// „Vinted, 12. Dezember“ (Seite des Teils, VoiceOver).
    static func soldText(_ item: ClosetItem) -> String { soldParts(item, month: .wide).joined(separator: ", ") }

    /// „Vinted, 24. Dez.“ (Zeilen, Seite des Verkaufs).
    static func soldShort(_ item: ClosetItem) -> String { soldParts(item, month: .abbreviated).joined(separator: ", ") }

    /// „Vinted, 20.12.“ unter einer Kachel.
    static func soldTiny(_ item: ClosetItem) -> String { soldParts(item, month: .twoDigits).joined(separator: ", ") }

    private static func soldParts(_ item: ClosetItem, month: Date.FormatStyle.Symbol.Month) -> [String] {
        let place = Boerse.ID(rawValue: item.soldPlatformRaw).map { Boerse.find($0).name }
        let day = item.soldAt?.local(.dateTime.day().month(month))
        return [place, day].compactMap { $0 }
    }

    /// Bei sehr großer Schrift Börse und Tag untereinander, ohne Punkt am Zeilenende.
    static func soldLines(_ item: ClosetItem) -> String { soldParts(item, month: .abbreviated).joined(separator: "\n") }

    /// Was zu sehen ist; VoiceOver sagt immer `text`.
    func shown(_ item: ClosetItem, large: Bool) -> String {
        guard item.stage.isSold else { return text }
        return large ? Self.soldLines(item) : Self.soldShort(item)
    }
}

/// Die vier Zahlen als Textzeile: kurze Wörter über die ganze Breite, Tippfläche 44 pt. Der volle Wortlaut des Inhabers steht als
/// Überschrift der gewählten Gruppe und in der Bedienungshilfe. Sehr große Schrift: eine einzige Menüzeile („Alle 5“), damit die
/// Teile ohne Scrollen zu sehen sind; das Menü zeigt den vollen Wortlaut.
struct StatusFilterRow: View {
    let counts: [StackFilter: Int]
    let selection: StackFilter
    let onSelect: (StackFilter) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    static func short(_ filter: StackFilter) -> String {
        filter == .toCheck ? T("show.filter.check") : filter.label
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                menuRow.padding(.horizontal, 20)
            } else {
                // Auf die Breite verteilt. Schmales iPhone: kleinere Schrift, alle vier ganz zu sehen; passt eine Sprache trotzdem nicht,
                // die Auswahlzeile wie bei sehr großer Schrift. Sonst seitlich schiebbar bis zum gewählten Eintrag.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 0) { spread }.padding(.horizontal, 20)
                    if PhoneSize.isNarrow { menuRow.padding(.horizontal, 20) } else { sliding }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("stack.filter.title"))
    }

    /// Sehr große Schrift: alle Stände in einem Menü, die Zeile nennt den gewählten.
    private var menuRow: some View {
        let style = SurfaceStyle.current
        let count = counts[selection] ?? 0
        return Menu {
            Picker(T("stack.filter.title"), selection: Binding(get: { selection }, set: { new in WWMotion.change { onSelect(new) } })) {
                ForEach([StackFilter.all] + StackFilter.heroFilters) { filter in
                    Text(filter.tileLabel(merged: true) + " \(counts[filter] ?? 0)").tag(filter)
                }
            }
        } label: {
            HStack(spacing: 10) {
                (Text(Self.short(selection)) + Text(verbatim: " \(count)").fontWeight(.semibold))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(style.secondaryText.color)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(selection.accessibilityLabel(count: count, merged: true))
        .accessibilityHint(T("stack.filter.title"))
        .accessibilityIdentifier("filterMenu")
    }

    @ViewBuilder
    private var spread: some View {
        ForEach(StackFilter.heroFilters) { filter in
            if filter != StackFilter.heroFilters.first { Spacer(minLength: PhoneSize.isNarrow ? 8 : 16) }
            button(filter)
        }
    }

    private var sliding: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) { ForEach(StackFilter.heroFilters) { button($0).id($0) } }.padding(.horizontal, 20)
            }
            .onAppear { proxy.scrollTo(selection, anchor: .center) }
        }
    }

    private func button(_ filter: StackFilter) -> some View {
            let on = filter == selection
            let count = counts[filter] ?? 0
            let style = SurfaceStyle.current
            return Button {
                Haptics.tick()
                WWMotion.change { onSelect(filter.tapped(current: selection)) }
            } label: {
                (Text(Self.short(filter)) + Text(verbatim: " \(count)").fontWeight(.semibold))
                    .font((PhoneSize.isNarrow ? Font.footnote : .subheadline).weight(on ? .semibold : .regular))
                    .foregroundStyle(on ? style.primaryText.color : style.secondaryText.color)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: true, vertical: true)
                    .padding(.vertical, 4)
                    .overlay(alignment: .bottom) {
                        if on { Rectangle().fill(style.accent.color).frame(height: 2) }
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(filter.accessibilityLabel(count: count, merged: true))
            .accessibilityHint(T(on ? "stack.filter.hint.again" : "stack.filter.hint"))
            .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
            .accessibilityIdentifier("filter.\(filter)")
    }
}

/// Ein Teil als Kachel (groß oder halb so breit): Foto mit Preis-Ecke, Name, nächster Schritt.
struct WareTile: View {
    let item: ClosetItem
    let content: StackRowContent
    var hero = false
    var heroHeight: CGFloat = 256
    @State private var weakness: PhotoWeakness?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Schwaches Foto schon auf der Startseite nennen; der Tipp führt zum Teil, dort lässt es sich neu aufnehmen.
    private var weakLine: String? {
        item.stage.isSold ? nil : weakness.map { $0.text + " · " + T("show.photo.retake") }
    }

    var body: some View {
        let line = WareLine.make(content, item: item)
        let price = content.priceOpen ? nil : content.price
        let sold = item.stage.isSold
        // Sehr große Schrift: alle Teile in der Bauart des großen, untereinander.
        let large = typeSize.isAccessibilitySize
        let height = large ? LargePhoto.limit : hero ? heroHeight : sold ? StartLayout.soldHeight(PhoneSize.size) : StartLayout.tileHeight
        VStack(alignment: .leading, spacing: 10) {
            // Die Ecke trägt den Preis, nach dem Verkauf den Erlös in Orchidee.
            PhotoCorner(data: hero || large ? (item.showcasePhoto ?? content.photo) : content.photo, label: price, kind: hero || large ? .hero : .tile,
                        height: height, shape: ItemShape.of(item.analysis), sold: sold, onWeakness: { weakness = $0 })
            WareCaption(title: content.title, line: WareLine(text: sold && !large ? WareLine.soldTiny(item) : line.shown(item, large: large), open: line.open),
                        weakLine: weakLine)
                .padding(.horizontal, 8)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([content.title, price, line.text, weakLine].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityHint(T("stack.row.menuHint"))
    }
}

struct WareCaption: View {
    let title: String
    let line: WareLine
    var weakLine: String? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(style.primaryText.color)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
            if !line.text.isEmpty {
                Text(line.text).font(.subheadline.weight(line.open ? .medium : .regular))
                    .foregroundStyle(line.open ? style.accentText.color : style.secondaryText.color)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
            }
            if let weakLine {
                Text(weakLine).font(.subheadline.weight(.medium)).foregroundStyle(style.accentText.color)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Ein Teil als Zeile (ab 12 Teilen, auf niedrigen iPhones und in der Suche): Foto 64, Name, darunter Stand und Börsen einzeilig, Preis rechts.
struct WareRow: View {
    let item: ClosetItem
    let content: StackRowContent
    /// In der Gruppe „Begonnen“.
    var begun = false
    /// Unter „Einnahmen“ sind alle Zeilen verkauft; dort bleibt der Betrag in Tinte, nur die Summe zählt.
    var plainPrice = false
    /// Neue Gestaltung (`LookVariant.bold`): freigestelltes Bild und der fehlende Schritt beim Namen.
    var cutout = false
    @State private var weakness: PhotoWeakness?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        let large = typeSize.isAccessibilitySize
        let line = cutout ? FreeLine.make(content, item: item, begun: begun) : WareLine.make(content, item: item, begun: begun)
        let price = content.priceOpen ? nil : content.price
        let weak = cutout && !item.stage.isSold ? FreeWords.weak(weakness) : nil
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 14))
        layout {
            if cutout {
                CutoutPicture(item: item, photo: content.photo, box: large ? CGSize(width: 150, height: 120) : CGSize(width: 68, height: 56)) { weakness = $0 }
            } else {
                WareThumb(data: content.photo, side: large ? 120 : 64, shape: ItemShape.of(item.analysis))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(content.title).font(.body).foregroundStyle(style.primaryText.color)
                    .lineLimit(large ? nil : 2)
                Text(line.shown(item, large: large)).font(.subheadline.weight(line.open ? .medium : .regular))
                    .foregroundStyle(line.open ? style.accentText.color : style.secondaryText.color)
                    .lineLimit(large ? nil : 1)
                if let weak { Text(weak).font(.subheadline.weight(.medium)).foregroundStyle(style.accentText.color) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            if !large { Spacer(minLength: 4) }
            if let price {
                Text(price).font(.title3).foregroundStyle(item.stage.isSold && !plainPrice ? style.accentText.color : style.primaryText.color).lineLimit(1).layoutPriority(1)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([content.title, price, line.text, weak].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityHint(T("stack.row.menuHint"))
    }
}

/// Kleines quadratisches Foto; Möbel und Geräte ganz.
struct WareThumb: View {
    let data: Data?
    let side: CGFloat
    var shape: ItemShape = .wearable
    @State private var loaded: PhotoLook?

    var body: some View {
        let look = data.flatMap { PhotoLook.cached(for: $0, points: side) } ?? loaded
        SurfaceStyle.current.secondaryButtonFill.color
            .frame(width: side, height: side)
            .overlay {
                if let look {
                    if shape.showsWhole {
                        Image(uiImage: look.image).resizable().scaledToFit().padding(4)
                    } else {
                        Image(uiImage: look.image).resizable().scaledToFill()
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityHidden(true)
            .task(id: data.map { ThumbCache.key($0, pixels: side) }) {
                guard let data else { return }
                loaded = await PhotoLook.load(for: data, points: side)
            }
    }
}

/// Leerer Start: ein Beispielfoto mit Preis zeigt in einer Sekunde, was herauskommt; das Wort „Beispiel“ hält es ehrlich. Ein Tipp aufs
/// Foto öffnet ebenfalls die Kamera.
struct EmptyShowcase: View {
    let onScan: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 0) {
            Button {
                Haptics.tap()
                onScan()
            } label: {
                PhotoCorner(data: SamplePhoto.data("demo-photo"), label: Money.format(30), kind: .draft,
                            height: typeSize.isAccessibilitySize ? LargePhoto.limit : StartLayout.exampleHeight(PhoneSize.size), note: T("corner.example"))
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isButton)
            .accessibilityLabel(T("stack.scan.first"))
            .accessibilityIdentifier("emptyShowcase")
            .padding(.horizontal, 12)
            VStack(alignment: .leading, spacing: 7) {
                Text(T("show.empty.title")).font(.title.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                Text(T("show.empty.body")).font(.body).foregroundStyle(style.secondaryText.color)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.top, PhoneSize.isShort ? 17 : 20)
        }
    }
}

/// Fuß des leeren Starts: wie viele Teile gratis sind und der eine Knopf.
struct EmptyStartBar: View {
    /// `nil`: Zugang ist frei, dann steht hier nichts.
    let freeLeft: Int?
    let onScan: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        BottomArea {
            if let freeLeft {
                Text(T("stack.free", freeLeft)).font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 6)
            }
            Button {
                Haptics.tap()
                onScan()
            } label: {
                HStack(spacing: 10) {
                    if !typeSize.isAccessibilitySize { Image(systemName: "camera").font(.system(size: 19, weight: .medium)).accessibilityHidden(true) }
                    ButtonText(T("stack.scan.first"), short: NewSurface.isOn ? T("scan.button.new") : T("scan.button"))
                }
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
            .accessibilityHint(T("ww277.create.hint"))
            .accessibilityIdentifier("createListing")
        }
    }
}

/// Unten: Suche links, Kamera rechts. Bei „Verkauft“ steht statt der offenen Suche der Knopf „Verkauf eintragen“.
struct StartBar: View {
    @Binding var search: String
    var searches: Bool
    var onSell: (() -> Void)?
    let onScan: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        let style = SurfaceStyle.current
        HStack(spacing: 12) {
            if let onSell, search.isEmpty, !focused {
                Button(action: onSell) { ButtonText(T("earn3.sell"), short: T("ads.fill")) }
                    .buttonStyle(SurfacePrimaryButtonStyle())
                    .accessibilityIdentifier("enterSale")
            } else if searches {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundStyle(style.secondaryTextOnTint.color).accessibilityHidden(true)
                    TextField(T("ww277.search"), text: $search, prompt: Text(T("ww277.search")).foregroundStyle(style.secondaryTextOnTint.color))
                        .font(.body)
                        .foregroundStyle(style.primaryText.color)
                        .focused($focused)
                        .submitLabel(.search)
                        .autocorrectionDisabled()
                        .accessibilityIdentifier("searchItems")
                    if !search.isEmpty {
                        Button { search = ""; focused = false } label: {
                            Image(systemName: "xmark.circle.fill").foregroundStyle(style.secondaryTextOnTint.color).frame(width: 44, height: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("show.search.clear"))
                    }
                }
                .padding(.leading, 18).padding(.trailing, search.isEmpty ? 18 : 4)
                .frame(minHeight: 52)
                .background(style.secondaryButtonFill.color, in: Capsule())
                .contentShape(Capsule())
                .onTapGesture { focused = true }
            } else {
                Spacer(minLength: 0)
            }
            Button {
                Haptics.tap()
                onScan()
            } label: {
                Image(systemName: "camera")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(style.onAccent.color)
                    .frame(width: 64, height: 64)
                    .background(style.accentFill.color, in: Circle())
                    .padding(.vertical, -4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("scan.title"))
            .accessibilityHint(T("ww277.create.hint"))
            .accessibilityIdentifier("createListing")
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, PhoneSize.hasHomeBar && !focused ? 0 : 12)
        .background { BarGround() }
    }
}

/// Kopf der Gruppe „Verkauft“: Erlös im gewählten Zeitraum, antippbar.
struct SoldHeader: View {
    let items: [ClosetItem]
    @Binding var period: EarningsPeriod
    @Environment(\.dynamicTypeSize) private var typeSize

    static func caption(_ period: EarningsPeriod, now: Date = .now) -> String {
        switch period {
        case .week: return T("show.sold.week")
        case .month: return T("show.sold.month", now.local(.dateTime.month(.wide)))
        case .year: return T("show.sold.year")
        case .all: return T("show.sold.all")
        }
    }

    var body: some View {
        let style = SurfaceStyle.current
        let result = Selling.periodEarnings(items, period: period)
        let currency = EarningsOne.currency(of: items)
        VStack(alignment: .leading, spacing: 0) {
            Menu {
                Picker(T("earn.period.title"), selection: $period) {
                    ForEach(EarningsPeriod.allCases, id: \.self) { Text(T("earn.period.\($0)")).tag($0) }
                }
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    BigNumber(text: Money.exact(result.revenue, currency: currency.code), size: 56)
                    if !typeSize.isAccessibilitySize { SoldCaption(period: period) }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Money.exact(result.revenue, currency: currency.code) + " " + Self.caption(period))
            .accessibilityHint(T("earn.period.title"))
            if result.profitCount > 0 {
                Text(T("earn.period.profit") + " " + Money.exact(result.profit, currency: currency.code))
                    .font(.subheadline).foregroundStyle(style.secondaryText.color)
            }
            if currency.isMixed {
                Text(T("earn3.mixedCurrency", currency.codes.joined(separator: ", ")))
                    .font(.footnote).foregroundStyle(style.secondaryText.color).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// „im Dezember verkauft ⌄“. Bei sehr großer Schrift steht die Zeile unter Betrag und runden Knöpfen über die volle Breite.
struct SoldCaption: View {
    let period: EarningsPeriod

    var body: some View {
        HeaderCaption(text: SoldHeader.caption(period), symbol: "chevron.down")
    }
}

/// VoiceOver liest den Text schon mit der großen Zahl.
/// „noch nicht verkauft“ und rechts daneben, wie viele Teile gratis sind; zu lang für eine Zeile, untereinander.
struct TotalCaption: View {
    let text: String
    /// `nil`: Zugang ist frei, dann steht hier nur der Text.
    let freeLeft: Int?

    var body: some View {
        if let freeLeft {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    Text(text).accessibilityHidden(true)
                    Spacer(minLength: 0)
                    free(freeLeft)
                }
                .lineLimit(1)
                VStack(alignment: .leading, spacing: 2) {
                    Text(text).accessibilityHidden(true)
                    free(freeLeft)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .font(.subheadline).foregroundStyle(SurfaceStyle.current.secondaryText.color)
        } else {
            HeaderCaption(text: text).accessibilityHidden(true)
        }
    }

    private func free(_ left: Int) -> some View {
        Text(T("show.free.left", left)).accessibilityLabel(T("stack.free", left)).accessibilityIdentifier("freeLeft")
    }
}

/// Zeile unter der großen Zahl. Sehr große Schrift: Wort für Wort umbrochen, nie mit Trennstrich mitten im Wort.
struct HeaderCaption: View {
    let text: String
    var symbol: String? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        Group {
            if typeSize.isAccessibilitySize {
                let words = LargeType.words(text)
                FlowLayout(spacing: 8) {
                    ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                        // Der Pfeil gehört zum letzten Wort und steht auf dessen Grundlinie, nie allein zwischen zwei Zeilen.
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(verbatim: word).lineLimit(1)
                            if let symbol, index == words.count - 1 { Image(systemName: symbol).font(.footnote.weight(.semibold)) }
                        }
                    }
                }
            } else if let symbol {
                (Text(text) + Text(verbatim: " ") + Text(Image(systemName: symbol)).font(.footnote.weight(.semibold)))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(text).fixedSize(horizontal: false, vertical: true)
            }
        }
        .font(.subheadline).foregroundStyle(style.secondaryText.color)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }
}
