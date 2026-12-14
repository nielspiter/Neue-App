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
                    Text(finds.isEmpty ? T("home.lead.empty") : T("inv.box.count", finds.count))
                        .font(finds.isEmpty ? InvFont.text(17, relativeTo: .body) : InvFont.mono(12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    // Genau ein Aufnahme-Knopf, fest im Inhalt: breiter Tinten-Balken, Gratis-Rest rechts darin.
                    captureBar
                    // Markenzeichen: das zuletzt eingeordnete Stück als Karteikarte mit Stempel und Wert-Lineal.
                    if let latest = finds.first {
                        InvLabel(T("inv.latest"))
                        NavigationLink { FindDetailView(find: latest) } label: {
                            KarteiKarte(find: latest, nummer: Inventar.nummer(latest, in: finds))
                        }
                        .buttonStyle(.plain)
                    }
                    // Werkzeug als Registerliste A–D (kein Kachelraster).
                    VStack(alignment: .leading, spacing: 0) {
                        InvLabel(T("home.tools"))
                        RegisterRow(key: "A", title: T("home.mode.flea"), detail: T("inv.tool.flea.d"), action: onFlea)
                        RegisterRow(key: "B", title: T("collection.furniture"), detail: T("inv.tool.furniture.d"), action: onFurniture)
                        RegisterRow(key: "C", title: T("home.mode.mark"), detail: T("inv.tool.mark.d"), action: onMark)
                        RegisterRow(key: "D", title: T("home.tool.condition"), detail: T("inv.tool.condition.d")) {
                            if let find = Valuation.nextUp(finds) ?? finds.first(where: \.inCollection) { conditionFind = find } else { onScan() }
                        }
                    }
                    cabinet
                    nextCheck
                    NavigationLink { AntiqueGuidesView() } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "book.closed").foregroundStyle(theme.accent).frame(width: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("guide.row")).font(theme.font(.body, weight: .semibold)).foregroundStyle(.primary)
                                Text(T("guide.row.d")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 4)
                            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                        }
                        .padding(16)
                        .frame(minHeight: 44)
                        .cardSurface()
                    }
                    .buttonStyle(.plain)
                    if !finds.isEmpty { recent }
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
                    Text(T("inv.capture")).font(InvFont.text(17, weight: .bold))
                    Text(T("inv.capture.d")).font(InvFont.text(12, relativeTo: .caption)).opacity(0.75)
                }
                Spacer(minLength: 8)
                if !core.purchases.hasAccess {
                    Text(T("inv.free", core.gate.freeScansLeft)).font(InvFont.mono(11)).opacity(0.75)
                }
            }
            .foregroundStyle(Inv.paper)
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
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
        } else if finds.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Text(T("next.label")).font(theme.font(.caption, weight: .bold)).foregroundStyle(AppRecipe.brass)
                    Text(T("next.first.title")).font(theme.heading(.headline))
                    Text(T("next.first.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
        }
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

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            CatalogHeading(T("home.recent"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(finds.prefix(8)) { find in
                        NavigationLink { FindDetailView(find: find) } label: { RecentCard(find: find) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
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
        Button(action: action) {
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
        .buttonStyle(.plain)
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

/// Karte wie ein Etikett in der Vitrine.
private struct RecentCard: View {
    @Environment(\.theme) private var theme
    let find: Find

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            FindThumb(data: find.photo, symbol: find.analysis?.object.categorySymbol ?? "shippingbox.fill", size: 128)
            Text(find.title).font(theme.font(.subheadline, weight: .semibold)).lineLimit(2)
                .multilineTextAlignment(.leading)
            if let value = find.analysis?.value {
                Text(Money.range(value)).font(theme.font(.caption, weight: .bold)).foregroundStyle(theme.accent).monospacedDigit()
            }
        }
        .frame(width: 128, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
