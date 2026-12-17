import SwiftUI
import SwiftData
import PhotoCore

/// „Verfahren“ (Platz 1 = V2 „Register nach Klage-Art“ + Auflage 2): Plaketten als grauer Text, Blau nur für „betrifft Sie“.
struct ProceedingsView: View {
    @Environment(AppNav.self) private var nav
    @Query private var cases: [CaseFile]
    @State private var list = ProceedingCatalog.load()
    @State private var selected: Proceeding?
    @State private var country: String?

    private var joined: Set<String> { Set(cases.map(\.proceedingID).filter { !$0.isEmpty }) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ScreenHeader(title: T("tab.proceedings"))
                Text(T("proc.intro")).font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                countryFilter
                let groups = ProceedingCatalog.grouped(ProceedingCatalog.filtered(list, country: country))
                ForEach(groups.indices, id: \.self) { i in
                    let kind = groups[i].0, items = groups[i].1
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("proc.kind.\(kind.rawValue)")).font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.muted)
                            .padding(.bottom, 4)
                        Rectangle().fill(Palette.line).frame(height: 1)
                        ForEach(items) { p in
                            Button { selected = p } label: { row(p) }.buttonStyle(.plain)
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
    }

    /// Land als eigener Filter (Einwand Astra Runde 1): feine Textknöpfe, Akzent nur für die Auswahl.
    private var countryFilter: some View {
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

    private func row(_ p: Proceeding) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(p.title).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                Spacer()
                if joined.contains(p.id) {
                    Text(T("proc.yours")).font(Typo.text(13, .semibold, .footnote)).foregroundStyle(Palette.accent)
                }
            }
            Text("\(p.plaintiff) ./. \(p.defendant)").font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.muted)
            Text([T(p.remedy ? "proc.remedy" : "proc.model"), T("proc.reg.\(p.registrationState.rawValue)")]
                .joined(separator: " · ") + (p.verified ? "" : " · " + T("proc.unverified")))
                .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .contentShape(Rectangle())
    }
}

struct ProceedingDetail: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Query private var cases: [CaseFile]
    let proceeding: Proceeding

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(proceeding.title).font(Typo.head(28)).foregroundStyle(Palette.ink)
                Text("\(proceeding.plaintiff) ./. \(proceeding.defendant)").font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.muted)
                Rectangle().fill(Palette.line).frame(height: 1)
                labeled(T("proc.affected"), proceeding.affected)
                if let court = proceeding.court {
                    labeled(T("proc.court"), court + (proceeding.caseNumber.map { " · " + T("proc.casenumber", $0) } ?? ""))
                }
                labeled(T("proc.reg"), T("proc.reg.\(proceeding.registrationState.rawValue).long"))
                labeled(T("proc.type"), T(proceeding.remedy ? "proc.remedy.long" : "proc.model.long"))
                if proceeding.registrationState != .closed { labeled(T("proc.deadline"), T("proc.deadline.rule")) }
                if let asOf = proceeding.asOf { labeled(T("proc.asof"), asOf) }
                if !proceeding.verified {
                    Text(T("proc.unverified.long")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Link(T("proc.source"), destination: proceeding.source).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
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
        let c = CaseFile(kind: .proceeding, counterparty: proceeding.defendant, reference: proceeding.title)
        c.proceedingID = proceeding.id
        context.insert(c)
        try? context.save()
        dismiss()
        nav.tab = .files
        nav.openCase = c
    }
}
