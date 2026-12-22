import SwiftUI
import SwiftData
import PhotoCore

/// „Verfahren“ (Platz 1 = V2 „Register nach Klage-Art“ + Restitu-D3): je Klage zwei Zeilen (Name 17 pt, Stand 15 pt in Akzent),
/// Kläger und Art erst im Einzelbild. „Betrifft Sie“ steht oben auf heller Fläche. Die Liste wird nachgeladen (Sammelklagen-P4).
@MainActor
struct ProceedingsView: View {
    @Environment(AppNav.self) private var nav
    @Query private var cases: [CaseFile]
    @State private var store = CatalogStore.shared
    @State private var selected: Proceeding?
    @State private var country: String?

    private var joined: Set<String> { Set(cases.map(\.proceedingID).filter { !$0.isEmpty }) }

    var body: some View {
        let list = store.proceedings
        let mine = list.filter { joined.contains($0.id) }
        let others = ProceedingCatalog.filtered(list.filter { !joined.contains($0.id) }, country: country)
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                ScreenHeader(title: T("tab.proceedings"))
                Text(T("proc.intro")).font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                freshness
                if !mine.isEmpty { yours(mine) }
                if ProceedingCatalog.countries(list).count > 1 { countryFilter(list) }
                let unverified = list.filter { !$0.verified }.count
                if unverified > 0 {
                    // Nur für die Einträge, die wirklich niemand im Register nachgesehen hat (Zahl statt Pauschalsatz).
                    Label(TPlural("proc.unverified.hint", count: list.count, unverified, list.count), systemImage: "info.circle")
                        .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("unverifiedHint")
                }
                let groups = ProceedingCatalog.grouped(others)
                ForEach(groups.indices, id: \.self) { i in
                    let kind = groups[i].0, items = groups[i].1
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("proc.kind.\(kind.rawValue)")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
                            .padding(.bottom, 2)
                        ForEach(Array(items.enumerated()), id: \.element.id) { j, p in
                            Button { selected = p } label: { row(p, divider: j > 0) }.buttonStyle(.plain)
                        }
                    }
                }
                Link(destination: ProceedingCatalog.registerURL) {
                    Text(T("proc.register")).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
                }
                Text(T("proc.disclaimer")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Palette.paper)
        .sheet(item: $selected) { p in NavigationStack { ProceedingDetail(proceeding: p) } }
        .task { await store.refreshIfNeeded() }
        .refreshable { await store.refresh() }
    }

    /// Stand der Liste; älter als 30 Tage deutlich auf heller Fläche.
    @ViewBuilder private var freshness: some View {
        let day = store.updated.map { $0.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale)) } ?? "–"
        if store.isStale {
            StaleListHint(updated: store.updated)
        } else {
            Text(T("proc.updated", day)).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .accessibilityIdentifier("catalogUpdated")
        }
    }

    /// „Betrifft Sie“ als erster Eintrag, abgesetzt mit heller Fläche.
    private func yours(_ items: [Proceeding]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("proc.yours")).font(Typo.text(13, .semibold, .footnote)).foregroundStyle(Palette.accent)
            ForEach(items) { p in
                Button { selected = p } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(p.localTitle()).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink).lineLimit(1)
                        statusLine(p).font(Typo.text(15, .regular, .subheadline)).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.tint, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    /// Land als eigener Filter (nur wenn es mehr als ein Land gibt): feine Textknöpfe, Akzent nur für die Auswahl.
    private func countryFilter(_ list: [Proceeding]) -> some View {
        HStack(spacing: 18) {
            filterButton(T("proc.country.all"), nil)
            ForEach(ProceedingCatalog.countries(list), id: \.self) { code in
                filterButton(Locale(identifier: AppLang.current).localizedString(forRegionCode: code) ?? code, code)
            }
        }
    }

    private func filterButton(_ title: String, _ code: String?) -> some View {
        Button { country = code } label: {
            Text(title).font(Typo.text(15, country == code ? .semibold : .regular, .callout))
                .foregroundStyle(country == code ? Palette.accent : Palette.muted)
        }
        .buttonStyle(.plain)
    }

    /// Lauf 2 D5: Stand allein (15 pt), Akzent nur bei „Anmeldung offen“, sonst grau. „Angaben prüfen“ steht einmal über der Liste.
    private func statusLine(_ p: Proceeding) -> Text {
        Text(T("proc.reg.\(p.registrationState.rawValue)"))
            .foregroundColor(p.registrationState == .open ? Palette.accent : Palette.muted)
    }

    private func row(_ p: Proceeding, divider: Bool) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(p.localTitle()).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.85)
                statusLine(p).font(Typo.text(15, .regular, .subheadline)).lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Palette.muted)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .top) { if divider { Rectangle().fill(Palette.line).frame(height: 1) } }
        .contentShape(Rectangle())
    }
}

@MainActor
struct ProceedingDetail: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Query private var cases: [CaseFile]
    @State private var store = CatalogStore.shared
    let proceeding: Proceeding

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(proceeding.localTitle()).font(Typo.head(28)).foregroundStyle(Palette.ink)
                if store.isStale { StaleListHint(updated: store.updated) }
                Text("\(proceeding.plaintiff) ./. \(proceeding.defendant)").font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.muted)
                Rectangle().fill(Palette.line).frame(height: 1)
                labeled(T("proc.affected"), proceeding.localAffected())
                if let court = proceeding.court {
                    labeled(T("proc.court"), court + (proceeding.caseNumber.map { " · " + T("proc.casenumber", $0) } ?? ""))
                }
                labeled(T("proc.reg"), registrationText)
                labeled(T("proc.type"), T(proceeding.remedy ? "proc.remedy.long" : "proc.model.long"))
                if proceeding.registrationState != .closed { labeled(T("proc.deadline"), T("proc.deadline.rule")) }
                if let asOf = proceeding.asOf.flatMap(ProceedingCatalog.day) {
                    labeled(T("proc.asof"), asOf.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale)))
                }
                if !proceeding.verified {
                    Text(T("proc.unverified.long")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Link(T("proc.source"), destination: proceeding.source).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
                Link(T("proc.register.entry"), destination: proceeding.registerLink).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
                if proceeding.registrationState != .closed {
                    MainButton(title: T("proc.prepare")) { prepare() }.padding(.top, 8)
                }
                Text(T("proc.free")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
            }
            .padding(20)
        }
        .background(Palette.paper)
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
    }

    /// Stand der Anmeldung laut Quelle, mit „offen seit …“, falls bekannt.
    private var registrationText: String {
        let state = T("proc.reg.\(proceeding.registrationState.rawValue).long")
        guard let since = proceeding.openSince.flatMap(ProceedingCatalog.day) else { return state }
        let day = since.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))
        return state + " " + T("proc.openSince", day)
    }

    private func labeled(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted)
            Text(value).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Legt eine Akte „Anmeldung vorbereiten“ an (eine je Verfahren).
    private func prepare() {
        if let existing = cases.first(where: { $0.proceedingID == proceeding.id }) {
            dismiss()
            nav.tab = .files
            nav.openCase = existing
            return
        }
        guard Ledger.canAdd(openCount: cases.filter(\.isOpen).count, hasAccess: core.purchases.hasAccess) else {
            core.isPaywallPresented = true
            return
        }
        let c = CaseFile(kind: .proceeding, counterparty: proceeding.defendant, reference: proceeding.localTitle())
        c.proceedingID = proceeding.id
        context.insert(c)
        try? context.save()
        dismiss()
        nav.tab = .files
        nav.openCase = c
    }
}

/// Hinweis „Liste älter als 30 Tage“ (Sammelklagen-P4), auf der Liste und im Einzelbild.
struct StaleListHint: View {
    let updated: Date?

    var body: some View {
        let day = updated.map { $0.formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale)) } ?? "–"
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "exclamationmark.circle").foregroundStyle(Palette.accent)
            Text(T("proc.stale", day)).font(Typo.text(15, .medium, .callout)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.tint, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityIdentifier("catalogStale")
    }
}
