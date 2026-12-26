import SwiftUI
import SwiftData
import PhotoCore

/// Die Sammlung: alle Stücke auf Brettern mit derselben Preisskala, darunter wie auf einem Kassenzettel die Summe. Möbel haben ihren eigenen Bereich.
struct CollectionView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(filter: #Predicate<Find> { $0.inCollection == true }, sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @Query(sort: \Piece.createdAt, order: .reverse) private var pieces: [Piece]
    /// `furniture` = Möbel, alles andere = Fundstücke (auch die früheren Werte „timeline“ und „category“).
    @AppStorage("fundwert.collectionMode") private var mode = "finds"
    /// Gruppen in der Liste: leer = keine, `century` = Jahrhundert, `kind` = Art.
    @AppStorage("fundwert.group") private var gruppe = ""
    @AppStorage("fundwert.sort") private var sortRaw = Valuation.SortOrder.newest.rawValue
    @AppStorage("fundwert.shelf") private var shelf = ""
    @State private var suche = ""
    @State private var sucht = false
    @FocusState private var suchfeld: Bool
    @State private var showGuide = false
    @State private var sicherung: Sicherungswunsch?
    @State private var exportItem: BackupItem?
    @State private var exportFailed = false
    @State private var shotFind: Find?
    @State private var shotPiece: Piece?
    let onScan: () -> Void
    let onFurniture: () -> Void
    let onSplit: () -> Void

    private var gross: Bool { typeSize.isAccessibilitySize }
    private var moebel: Bool { mode == "furniture" }
    private var leer: Bool { finds.isEmpty && pieces.isEmpty }
    private var sortedFinds: [Find] { Valuation.sorted(finds, by: Valuation.SortOrder(rawValue: sortRaw) ?? .newest) }
    /// Regal nur, solange es das noch gibt.
    private var regal: String { shelves.contains(shelf) ? shelf : "" }
    private var visibleFinds: [Find] { Valuation.filtered(sortedFinds, shelf: regal, search: suche) }
    private var shelves: [String] { Valuation.shelves(of: finds) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Seitentitel(text: T("tab.collection")) { menu }
                    if leer { leereSammlung } else { inhalt }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.top, 3)
                .padding(.bottom, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !gross { KnopfLeiste(linie: false) { fuss } }
            }
            .hauptseite()
            .sheet(item: $exportItem, onDismiss: Ablage.clear) { item in ShareSheet(items: [item.url]) }
            .sheet(isPresented: $showGuide) { FurnitureGuideView() }
            .alert(T("export.failed"), isPresented: $exportFailed) { Button(T("common.ok")) {} }
            .sicherung($sicherung)
            .navigationDestination(item: $shotFind) { FindDetailView(find: $0) }
            .navigationDestination(item: $shotPiece) { PieceDetailView(piece: $0) }
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotDetail YES` öffnet das neueste Stück, `-shotPiece YES` das neueste Möbel.
                if UserDefaults.standard.bool(forKey: "shotPiece"), shotPiece == nil { shotPiece = pieces.first }
                if UserDefaults.standard.bool(forKey: "shotDetail"), shotFind == nil { shotFind = sortedFinds.first }
            }
        }
    }

    // MARK: Liste

    @ViewBuilder
    private var inhalt: some View {
        RegisterTabs(selection: Binding(get: { moebel ? "furniture" : "finds" }, set: { mode = $0 }), tabs: [
            ("finds", T("collection.finds")), ("furniture", T("collection.furniture"))
        ])
        .padding(.top, 4)
        .padding(.bottom, 12)
        if moebel { moebelliste } else { fundliste }
        if gross { fuss.padding(.top, 20) }
        hinweise.padding(.top, 20)
    }

    @ViewBuilder
    private var fundliste: some View {
        if sucht || finds.count > 6 { suchzeile.padding(.bottom, 12) }
        if !regal.isEmpty { regalzeile.padding(.bottom, 8) }
        if visibleFinds.isEmpty {
            Text(finds.isEmpty ? T("collection.empty.body") : T("search.none", suche.isEmpty ? regal : suche))
                .font(InvFont.text(17)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
        switch gruppe {
        case "century":
            ForEach(Valuation.eras(of: visibleFinds)) { era in abschnitt(era.title, era.finds) }
        case "kind":
            ForEach(arten, id: \.name) { art in abschnitt(art.name, art.finds) }
        default:
            stuecke(visibleFinds.map { Schaustueck($0) })
        }
    }

    /// Nach Art, die größte Gruppe zuerst.
    private var arten: [(name: String, finds: [Find])] {
        let groups = Dictionary(grouping: visibleFinds) { find -> String in
            let category = find.analysis?.object.category ?? "other"
            return ObjectFacts.categories.contains(category) ? category : "other"
        }
        let keys = groups.keys.sorted { lhs, rhs in
            let l = groups[lhs]?.count ?? 0, r = groups[rhs]?.count ?? 0
            return l != r ? l > r : lhs < rhs
        }
        return keys.map { (name: T("cat.\($0)"), finds: groups[$0] ?? []) }
    }

    private func abschnitt(_ title: String, _ items: [Find]) -> some View {
        let sum = Valuation.totals(of: items)
        return VStack(alignment: .leading, spacing: 8) {
            Reihe {
                CatalogHeading(title)
            } trailing: {
                if sum.count > 1 {
                    Text(Money.span(sum.estimate)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).monospacedDigit()
                }
            }
            stuecke(items.map { Schaustueck($0) })
        }
        .padding(.bottom, 20)
    }

    private func stuecke(_ list: [Schaustueck]) -> some View {
        let skala = self.skala
        return LazyVStack(alignment: .leading, spacing: gross ? 28 : 14) {
            ForEach(list) { stueck in
                Offen(stueck: stueck) { Regalzeile(stueck: stueck, skala: skala) }
            }
        }
    }

    /// Möbel mit eigener Rechnung je Stück: behalten, herrichten oder verkaufen.
    private var moebelliste: some View {
        VStack(alignment: .leading, spacing: 16) {
            stuecke(pieces.map { Schaustueck($0) })
            Text(T("furniture.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 0) {
                Rectangle().fill(Inv.line).frame(height: 1)
                Button { showGuide = true } label: { InvZeile(title: T("furniture.guide")) }.buttonStyle(.plain)
            }
        }
    }

    private var suchzeile: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Inv.blue).accessibilityHidden(true)
            TextField(T("search.prompt"), text: $suche).focused($suchfeld).submitLabel(.search)
            if sucht || !suche.isEmpty {
                Button {
                    suche = ""
                    sucht = false
                    suchfeld = false
                } label: {
                    Image(systemName: "xmark").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue)
                        .frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("search.end"))
            }
        }
        .font(InvFont.text(17))
        .padding(.leading, 16)
        .padding(.trailing, sucht || !suche.isEmpty ? 0 : 16)
        .frame(minHeight: 48)
        .background(Inv.card, in: Capsule())
    }

    /// Gewähltes Regal mit Kreuz zum Zurücknehmen.
    private var regalzeile: some View {
        Button { shelf = "" } label: {
            HStack(spacing: 8) {
                Text(T("shelf.label", regal)).lineLimit(2)
                Image(systemName: "xmark").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
            .font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.paper)
            .padding(.horizontal, 16).padding(.vertical, 6)
            .background(Inv.ink, in: Capsule())
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("shelf.clear"))
    }

    // MARK: Summe und Knopf

    @ViewBuilder
    private var fuss: some View {
        if leer {
            Button(action: onScan) { Label(T("inv.start.capture"), systemImage: "camera") }.buttonStyle(.haupt)
        } else {
            VStack(spacing: 12) {
                if !suchfeld {
                    VStack(spacing: 0) {
                        summe
                        Rectangle().fill(Inv.line).frame(height: 1)
                        Button(action: onSplit) { InvZeile(title: T("split.row")) }.buttonStyle(.plain)
                    }
                }
                Button(action: moebel ? onFurniture : onScan) { Label(T(moebel ? "furniture.scan" : "inv.start.capture"), systemImage: "camera") }
                    .buttonStyle(.haupt)
            }
        }
    }

    /// Eine Skala für alles, was gerade zu sehen ist.
    private var skala: Preisskala? {
        Preisskala.gemeinsam(moebel ? pieces.map { Stueckwert.von($0) } : visibleFinds.map { Stueckwert.von($0) })
    }

    /// Ergebnis der gezeigten Stücke: Spanne und wie viele darin stecken.
    private var ergebnis: (titel: String, wert: PriceEstimate)? {
        if moebel {
            let sum = Selling.summary(of: pieces)
            guard sum.high > 0 else { return nil }
            return (T("furniture.total"), PriceEstimate(low: sum.low, typical: sum.typical, high: sum.high, currency: sum.currency))
        }
        let sum = Valuation.totals(of: visibleFinds)
        guard sum.count > 0 else { return nil }
        return (Valuation.sumTitle(sum.count), sum.estimate)
    }

    @ViewBuilder
    private var summe: some View {
        if let ergebnis {
            VStack(alignment: .leading, spacing: 0) {
                // Gehört zu den Brettern darüber und bleibt beim Rollen stehen.
                if let skala {
                    SkalaAchse(skala: skala, schmal: !gross).frame(maxWidth: gross ? .infinity : 170).padding(.bottom, 8)
                }
                Rectangle().fill(Inv.ink).frame(height: 2)
                Regalreihe(ausrichtung: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(ergebnis.titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                        Text(T("inv.stamp.estimated")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                } rechts: {
                    Text(Money.span(ergebnis.wert)).font(InvFont.head(20, relativeTo: .title3)).monospacedDigit().foregroundStyle(Inv.ink)
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
                .padding(.vertical, 9)
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// Was in der Summe fehlt und wie sie zu lesen ist.
    private var hinweise: some View {
        let sum = Selling.summary(of: pieces), totals = Valuation.totals(of: visibleFinds)
        let unklar = moebel ? sum.unclear : totals.unclearCount, fremd = moebel ? sum.foreign : totals.foreignCount
        return VStack(alignment: .leading, spacing: 8) {
            if unklar > 0 { StatusPunkt(text: TZ("collection.unclear", unklar, unklar), color: Inv.warn) }
            if fremd > 0 { StatusPunkt(text: TZ("collection.foreign", fremd, fremd), color: Inv.warn) }
            if !moebel, !finds.isEmpty {
                Text(T("collection.total.hint")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Leer

    private var leereSammlung: some View {
        VStack(alignment: .leading, spacing: 10) {
            Preisbrett(tiefe: 30, kante: 11).padding(.top, 150).padding(.bottom, 24)
            Text(T("collection.empty.title")).font(InvFont.head(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("collection.empty.body")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
            if gross { fuss.padding(.top, 12) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Menü

    private var menu: some View {
        Menu {
            if !leer {
                if !moebel, !finds.isEmpty {
                    Button { sucht = true; suchfeld = true } label: { Label(T("search.start"), systemImage: "magnifyingglass") }
                    Picker(T("sort.title"), selection: $sortRaw) {
                        ForEach(Valuation.SortOrder.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    .pickerStyle(.menu)
                    Picker(T("group.title"), selection: $gruppe) {
                        Text(T("group.none")).tag("")
                        Text(T("group.century")).tag("century")
                        Text(T("collection.byCategory")).tag("kind")
                    }
                    .pickerStyle(.menu)
                    if !shelves.isEmpty {
                        Picker(T("shelf.title"), selection: Binding(get: { regal }, set: { shelf = $0 })) {
                            Text(T("shelf.all")).tag("")
                            ForEach(shelves, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu)
                    }
                }
                Section {
                    ShareLink(item: Valuation.inventory(of: sortedFinds, furniture: pieces), subject: Text(T("inventory.subject"))) {
                        Label(T("inventory.share"), systemImage: "list.bullet.rectangle.portrait")
                    }
                    if !finds.isEmpty {
                        Button(action: exportPDF) { Label(T("export.pdf.collection"), systemImage: "doc.richtext") }
                    }
                    Button(action: exportCSV) { Label(T("export.csv"), systemImage: "tablecells") }
                }
                Button { sicherung = .erstellen } label: { Label(T("backup.make"), systemImage: "externaldrive.badge.plus") }
            }
            Button { sicherung = .einspielen } label: { Label(T("backup.restore"), systemImage: "externaldrive.badge.checkmark") }
        } label: {
            Kopfkreis(symbol: "ellipsis")
        }
        .accessibilityLabel(T("collection.more"))
    }

    private func exportPDF() {
        if let url = PDFReport.collection(visibleFinds) { exportItem = BackupItem(url: url) } else { exportFailed = true }
    }

    private func exportCSV() {
        do {
            // Im Bereich „Möbel“ die Tabelle der Möbel, sonst die der Stücke.
            let furniture = moebel || finds.isEmpty
            let url = try Ablage.file(T("export.pdf.collection.file") + (furniture ? " " + T("collection.furniture") : "") + ".csv")
            let table = furniture ? Selling.exportCSV(pieces) : Valuation.csv(of: visibleFinds)
            try Valuation.csvFile(table).write(to: url, options: .atomic)
            exportItem = BackupItem(url: url)
        } catch {
            exportFailed = true
        }
    }
}

extension Valuation {
    /// „Alle 3 zusammen“ mit geschütztem Leerzeichen, damit die Zahl nie allein in einer Zeile steht; bei einem Stück nur „1 Stück“.
    static func sumTitle(_ count: Int) -> String {
        count == 1 ? T("count.piece") : T("collection.sum", count).replacingOccurrences(of: "\(count) ", with: "\(count)\u{00A0}")
    }
}

/// Aufteilung der Sammlung: links 170 pt für das Brett, rechts der Text. Bei sehr großer Schrift untereinander.
struct Regalreihe<Links: View, Rechts: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var ausrichtung: VerticalAlignment = .bottom
    @ViewBuilder let links: () -> Links
    @ViewBuilder let rechts: () -> Rechts

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) {
                links()
                rechts()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: ausrichtung, spacing: 20) {
                links().frame(width: 170, alignment: .leading)
                rechts().frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Ein Stück der Liste: links auf dem Brett an seinem Preis, rechts Name, Zeit und Spanne.
struct Regalzeile: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let stueck: Schaustueck
    /// Skala der ganzen Liste.
    let skala: Preisskala?

    private var gross: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        Regalreihe {
            StueckAufBrett(foto: stueck.foto, teil: skala.flatMap { stueck.wert.teil($0) }, hoehe: gross ? 160 : 84, breite: gross ? 220 : 92,
                           tiefe: gross ? 24 : 14, kante: gross ? 10 : 6, mass: stueck.mass)
        } rechts: {
            VStack(alignment: .leading, spacing: 1) {
                Text(stueck.titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).lineLimit(3)
                if !stueck.zeit.isEmpty {
                    Text(stueck.zeit).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).lineLimit(2)
                }
                if stueck.wert.betrag {
                    Text(stueck.wert.text).font(InvFont.wert(20, relativeTo: .title3)).foregroundStyle(stueck.wert.unklar ? Inv.blue : Inv.ink)
                        .lineLimit(1).minimumScaleFactor(0.6).padding(.top, 1)
                }
                if !stueck.wert.betrag || stueck.wert.eigen || stueck.wert.unklar || stueck.piece != nil {
                    Text(stueck.wert.hinweis).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue).lineLimit(2)
                }
            }
            .multilineTextAlignment(.leading)
        }
    }
}
