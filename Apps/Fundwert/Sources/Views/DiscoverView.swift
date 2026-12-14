import SwiftUI
import SwiftData
import PhotoCore

/// Start: Wert der Vitrine, nächste Prüfung, zwei Wege zum Foto, zuletzt Entdecktes.
struct DiscoverView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    let onScan: () -> Void
    let onFlea: () -> Void
    let onCollection: () -> Void
    var onFurniture: () -> Void = {}
    var onMark: () -> Void = {}
    @State private var showGuides = false
    /// Werkzeug „Zustand prüfen“: öffnet die Merkmal-Checkliste des nächsten Stücks.
    @State private var conditionFind: Find?

    private var totals: Valuation.Totals { Valuation.totals(of: finds) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Platz 1 nach Abstimmung mit Astra (entwuerfe/abstimmung.md): Fundbuch-Aufbau.
                    // Oben die Frage und genau ein großer Aufnahme-Knopf, darunter „Standpreis prüfen“ als zweite Handlung.
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("inv.start.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("inv.start.lead")).font(InvFont.text(16)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        captureBar
                        Button(action: onFlea) {
                            HStack {
                                Text(T("inv.start.flea")).font(InvFont.text(16, weight: .bold))
                                Spacer()
                                Image(systemName: "arrow.right").font(.subheadline.weight(.bold))
                            }
                            .foregroundStyle(Inv.blue)
                            .padding(.vertical, 14)
                            .frame(minHeight: 48)
                            .contentShape(Rectangle())
                            .overlay(alignment: .bottom) { Rectangle().fill(Inv.ink).frame(height: 1) }
                        }
                        .buttonStyle(.plain)
                    }
                    if let latest = finds.first {
                        // Fundbuch: der letzte Fund als Inventarkarte mit Stempel, darunter höchstens zwei weitere.
                        InvLabel(T("home.recent"))
                        NavigationLink { FindDetailView(find: latest) } label: {
                            KarteiKarte(find: latest, nummer: Inventar.nummer(latest, in: finds))
                        }
                        .buttonStyle(.plain)
                        VStack(spacing: 0) {
                            ForEach(finds.dropFirst().prefix(2)) { find in
                                NavigationLink { FindDetailView(find: find) } label: { FundZeile(find: find) }
                                    .buttonStyle(.plain)
                            }
                        }
                        if finds.count > 3 {
                            Button(action: onCollection) {
                                Text(T("inv.start.all", finds.count)).font(InvFont.text(15, weight: .semibold)).foregroundStyle(Inv.blue)
                                    .frame(minHeight: 44)
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        erstesStueck
                    }
                    nextCheck
                    // Weitere Werkzeuge als Registerliste (kein Kachelraster), unter dem Fundbuch.
                    VStack(alignment: .leading, spacing: 0) {
                        InvLabel(T("home.tools"))
                        RegisterRow(key: "A", title: T("collection.furniture"), detail: T("inv.tool.furniture.d"), action: onFurniture)
                        RegisterRow(key: "B", title: T("home.mode.mark"), detail: T("inv.tool.mark.d"), action: onMark)
                        RegisterRow(key: "C", title: T("home.tool.condition"), detail: T("inv.tool.condition.d")) {
                            if let find = Valuation.nextUp(finds) ?? finds.first(where: \.inCollection) { conditionFind = find } else { onScan() }
                        }
                        NavigationLink { AntiqueGuidesView() } label: {
                            RegisterLabel(key: "D", title: T("guide.row"), detail: T("inv.tool.guides.d"))
                        }
                        .buttonStyle(.plain)
                    }
                    if totals.count > 0 { cabinet }
                    Text(T("inv.start.footer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle("Fundwert")
            .solidHeader()
            .navigationDestination(isPresented: $showGuides) { AntiqueGuidesView() }
            .navigationDestination(item: $conditionFind) { FindDetailView(find: $0) }
            .onAppear {
                // Nur für automatische Bildschirmfotos: `-shotGuides YES` öffnet die Leitfäden.
                if UserDefaults.standard.bool(forKey: "shotGuides") { showGuides = true }
            }
        }
    }

    /// Breiter Aufnahme-Balken in Tinte; rechts der Gratis-Rest.
    private var captureBar: some View {
        Button(action: onScan) {
            HStack(spacing: 12) {
                Image(systemName: "camera.fill").font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("inv.start.capture")).font(InvFont.text(18, weight: .bold))
                    Text(T("inv.start.capture.d")).font(InvFont.text(13, relativeTo: .caption)).opacity(0.8)
                }
                Spacer(minLength: 8)
                if !core.purchases.hasAccess {
                    Text(T("inv.free", core.gate.freeScansLeft)).font(InvFont.mono(11)).opacity(0.75)
                }
            }
            .foregroundStyle(Inv.paper)
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
            .background(Inv.ink)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(core.purchases.hasAccess ? "" : T("home.free.line", core.gate.freeScansLeft))
    }

    /// Bestand: eine Zeile mit Kartenzahl und grober Gesamtspanne.
    private var cabinet: some View {
        Button(action: onCollection) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("home.cabinet")).font(InvFont.text(16, weight: .bold)).foregroundStyle(Inv.ink)
                    Text(totals.count == 0 ? T("home.cabinet.empty") : T("home.cabinet.pieces", totals.count))
                        .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                if totals.count > 0 {
                    Text(Money.range(totals.estimate)).font(InvFont.mono(14, bold: true)).foregroundStyle(Inv.stamp)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(Inv.card)
            .overlay(Rectangle().strokeBorder(Inv.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("home.cabinet.hint"))
    }

    /// Der Nutzer weiß immer, was als Nächstes kommt.
    @ViewBuilder
    private var nextCheck: some View {
        if let find = Valuation.nextUp(finds) {
            NavigationLink { FindDetailView(find: find) } label: {
                Card {
                    HStack(spacing: 14) {
                        FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 54)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(T("next.label")).font(theme.font(.caption, weight: .bold)).foregroundStyle(AppRecipe.brass)
                            Text(nextTitle(find)).font(theme.font(.headline, weight: .bold)).multilineTextAlignment(.leading)
                            Text(find.title).font(theme.font(.subheadline)).foregroundStyle(.secondary).lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.secondary)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    /// Erster Start ohne Funde: zeigen, was ein Foto bestimmen kann (keine erfundenen Funde).
    private var erstesStueck: some View {
        VStack(alignment: .leading, spacing: 10) {
            InvLabel(T("inv.first.label"))
            ForEach(["inv.first.what", "inv.first.age", "inv.first.value", "inv.first.mark"], id: \.self) { key in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Rectangle().fill(Inv.stamp).frame(width: 8, height: 8).accessibilityHidden(true)
                    Text(T(key)).font(InvFont.text(16)).foregroundStyle(Inv.ink).fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(T("next.first.body")).font(InvFont.text(14, relativeTo: .footnote)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Inv.card)
        .overlay(Rectangle().strokeBorder(Inv.line, lineWidth: 1))
    }

    private func nextTitle(_ find: Find) -> String {
        switch Valuation.stage(of: find) {
        case .estimated: return Valuation.nextCheck(find).map { T("next.check", $0.title) } ?? T("next.checkAll")
        case .checked: return T("next.document")
        case .documented: return T("next.appraise")
        case .appraised: return T("next.decide")
        case .decided: return ""
        }
    }

}

/// Feldname in Mono, wie auf einer Karteikarte (ohne Großbuchstaben als Schmuck, Leitfaden).
struct InvLabel: View {
    let title: String
    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(InvFont.mono(11))
            .tracking(0.7)
            .foregroundStyle(.secondary)
            .padding(.top, 6)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Register-Zeile: Buchstabe im Kästchen, Titel, kurze Angabe rechts.
private struct RegisterRow: View {
    let key: String
    let title: String
    let detail: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { RegisterLabel(key: key, title: title, detail: detail) }
            .buttonStyle(.plain)
    }
}

/// Inhalt einer Register-Zeile (auch für Navigationslinks).
private struct RegisterLabel: View {
    let key: String
    let title: String
    let detail: String

    var body: some View {
            HStack(spacing: 12) {
                Text(key)
                    .font(InvFont.mono(12, bold: true))
                    .frame(width: 24, height: 24)
                    .overlay(Rectangle().strokeBorder(Inv.ink, lineWidth: 1))
                    .accessibilityHidden(true)
                Text(title).font(InvFont.text(16, weight: .semibold)).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Text(detail).font(InvFont.mono(11)).foregroundStyle(.secondary).multilineTextAlignment(.trailing)
            }
            .foregroundStyle(Inv.ink)
            .padding(.vertical, 12)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}

/// Karteikarte des zuletzt eingeordneten Stücks: zwei Kartenkanten dahinter, Nummer, Titel, Spanne mit Stempel, Wert-Lineal.
private struct KarteiKarte: View {
    let find: Find
    let nummer: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("INV. \(nummer) · \(find.createdAt.formatted(.dateTime.day().month(.twoDigits).year().locale(FundLanguage.locale)))")
                Spacer()
                if let category = find.analysis?.object.categoryTitle { Text(category) }
            }
            .font(InvFont.mono(11))
            .foregroundStyle(.secondary)
            HStack(alignment: .center, spacing: 12) {
                FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 64)
                VStack(alignment: .leading, spacing: 3) {
                    Text(find.title).font(InvFont.head(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                        .lineLimit(2).multilineTextAlignment(.leading)
                    if let period = find.analysis?.period.label, !period.isEmpty {
                        Text(period).font(InvFont.text(12, relativeTo: .caption)).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
            }
            if let analysis = find.analysis, !Valuation.isValueUnclear(analysis) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(Money.range(analysis.value.normalized))
                        .font(InvFont.mono(24, relativeTo: .title2, bold: true))
                        .foregroundStyle(Inv.stamp)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Stempel(text: T("inv.stamp.estimated"))
                }
                WertLineal(estimate: analysis.value, asking: find.askingPrice)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Inv.card)
        .overlay(Rectangle().strokeBorder(Inv.ink, lineWidth: 1))
        .background(alignment: .top) {
            // Zwei Kartenkanten dahinter: der Karteikasten.
            ZStack(alignment: .top) {
                Rectangle().fill(Inv.card).overlay(Rectangle().strokeBorder(Inv.line, lineWidth: 1))
                    .frame(height: 20).padding(.leading, 14).padding(.trailing, -4).offset(y: -14)
                Rectangle().fill(Inv.card).overlay(Rectangle().strokeBorder(Inv.line, lineWidth: 1))
                    .frame(height: 20).padding(.leading, 7).padding(.trailing, 2).offset(y: -7)
            }
        }
        .padding(.top, 14)
        .accessibilityElement(children: .combine)
    }
}

/// Weitere Funde im Fundbuch: Foto, Name, Herkunft, Spanne in Mono.
private struct FundZeile: View {
    let find: Find

    var body: some View {
        HStack(spacing: 12) {
            FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(find.title).font(InvFont.text(16, weight: .bold)).foregroundStyle(Inv.ink).lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(herkunft).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 8)
            if let analysis = find.analysis, !Valuation.isValueUnclear(analysis) {
                Text(Money.range(analysis.value.normalized)).font(InvFont.mono(14, bold: true)).foregroundStyle(Inv.stamp)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .padding(.vertical, 10)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }

    private var herkunft: String {
        let ort = find.askingPrice > 0 ? T("inv.origin.flea") : (find.analysis?.object.categoryTitle ?? "")
        let tag = find.createdAt.formatted(.dateTime.day().month(.abbreviated).locale(FundLanguage.locale))
        return [ort, tag].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}
