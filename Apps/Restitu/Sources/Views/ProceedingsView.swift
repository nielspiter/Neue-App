import SwiftUI
import SwiftData
import PhotoCore

/// „Verfahren“: nach Stand der Anmeldung sortiert. Der Stand steht einmal als Überschrift; jede Zeile sagt, wer betroffen sein
/// kann und bis wann man sich anmelden muss. Die Liste wird nachgeladen (Sammelklagen-P4).
@MainActor
struct ProceedingsView: View {
    @Environment(AppNav.self) private var nav
    @Query private var cases: [CaseFile]
    @State private var store = CatalogStore.shared
    @State private var selected: Proceeding?
    @State private var country: String?
    @Environment(\.today) private var today

    private var joined: Set<String> { Set(cases.map(\.proceedingID).filter { !$0.isEmpty }) }

    var body: some View {
        let list = store.proceedings
        let mine = list.filter { joined.contains($0.id) }
        let shown = ProceedingCatalog.filtered(list.filter { !joined.contains($0.id) }, country: country, now: today)
        // Endet eine Anmeldung bald, steht sie in ihrer Gruppe zuerst.
        let ending = ProceedingCatalog.endingSoon(shown, now: today)
        let others = ending + shown.filter { p in !ending.contains { $0.id == p.id } }
        let groups = ProceedingCatalog.byState(others, now: today)
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 12) {
                    ScreenHeader(title: T("tab.proceedings"))
                    Text(T("proc.intro")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if store.isStale { StaleListHint(updated: store.updated) }
                }
                if !mine.isEmpty { group(T("proc.yours"), mine) }
                if ProceedingCatalog.countries(list).count > 1 { countryFilter(list) }
                ForEach(groups.indices, id: \.self) { i in
                    group(T("proc.reg.\(groups[i].0.rawValue)"), groups[i].1)
                }
                Link(destination: ProceedingCatalog.registerURL) {
                    Text(T("proc.register.all")).multilineTextAlignment(.leading).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("proc.updated", store.updated.map { $0.longDay } ?? "–")).accessibilityIdentifier("catalogLine")
                    Text(T("proc.disclaimer"))
                }
                .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .sheet(item: $selected) { p in NavigationStack { ProceedingDetail(proceeding: p) } }
        .task { await store.refreshIfNeeded() }
        .refreshable { await store.refresh() }
    }

    private func group(_ title: String, _ items: [Proceeding]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(String(title.prefix(1)).uppercased(with: AppLang.locale) + String(title.dropFirst()))
            ForEach(items) { p in
                Button { selected = p } label: { row(p) }.buttonStyle(.plain)
            }
        }
    }

    /// Land als eigener Filter (nur wenn es mehr als ein Land gibt): feine Textknöpfe, Akzent nur für die Auswahl.
    private func countryFilter(_ list: [Proceeding]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 18) {
                filterButton(T("proc.country.all"), nil)
                ForEach(ProceedingCatalog.countries(list), id: \.self) { code in
                    filterButton(Locale(identifier: AppLang.current).localizedString(forRegionCode: code) ?? code, code)
                }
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

    /// Name, wer betroffen sein kann, die Frist – und nur am betreffenden Eintrag, dass er noch nicht geprüft ist.
    private func row(_ p: Proceeding) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(p.localTitle()).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                Text(p.localAffected()).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .lineLimit(3)
                let ends = p.endsSoon(now: today)
                Text(ProceedingLine.deadline(p, now: today)).font(Typo.text(15, ends ? .semibold : .regular, .subheadline))
                    .foregroundStyle(ends ? Palette.accent : Palette.ink)
                if !p.verified {
                    Text(T("proc.unverified.title")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Palette.muted).accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Eine Zeile zur Frist einer Klage: der letzte Tag, sonst der nächste Termin, sonst ehrlich „steht noch nicht fest“.
enum ProceedingLine {
    static func deadline(_ p: Proceeding, now: Date = .now) -> String {
        switch p.state(now: now) {
        case .closed:
            return p.registrationUntil.flatMap { DayKey.date($0) }.map { T("proc.until.over", $0.longDay) } ?? T("proc.reg.closed")
        case .soon: return T("proc.line.soon")
        case .open, .unknown:
            if let until = p.registrationUntil.flatMap({ DayKey.date($0) }) { return T("proc.until", until.longDay) }
            if p.nextEvent == .hearing, let day = p.nextDate.flatMap({ DayKey.date($0) }), Deadlines.daysLeft(until: day, now: now) >= 0 {
                return T("proc.line.hearing", day.longDay)
            }
            return T("proc.line.noDate")
        }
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
    @Environment(\.today) private var today
    let proceeding: Proceeding

    var body: some View {
        let state = proceeding.state(now: today)
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("proc.kind.\(proceeding.kind.rawValue)")).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.muted)
                    Text(proceeding.localTitle()).font(Typo.head(30)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
                if store.isStale { StaleListHint(updated: store.updated) }
                Text(T("proc.parties", proceeding.plaintiff, proceeding.defendant)).font(Typo.text(16, .regular, .callout)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if proceeding.registrationUntil != nil { RegistrationDeadline(proceeding: proceeding) }
                Rectangle().fill(Palette.line).frame(height: 1)
                labeled(T("proc.affected"), proceeding.localAffected())
                if let court = proceeding.court {
                    labeled(T("proc.court"), court + (proceeding.caseNumber.map { " · " + T("proc.casenumber", $0) } ?? ""))
                }
                labeled(T("proc.reg"), registrationText)
                labeled(T("proc.type"), T("proc.kindof.\(proceeding.procedureKind.rawValue)"))
                if state != .closed, proceeding.registrationUntil == nil { labeled(T("proc.deadline"), T("proc.deadline.rule")) }
                if let next = nextText { labeled(T("proc.next"), next) }
                if let asOf = proceeding.asOf.flatMap(ProceedingCatalog.day) {
                    labeled(T("proc.asof"), asOf.longDay)
                }
                Text(T(proceeding.verified ? "proc.verified.long" : "proc.unverified.long")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if state != .closed {
                    Text(T("proc.free")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Link(T("proc.source"), destination: proceeding.source).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
                Link(T("proc.register.entry"), destination: proceeding.registerLink).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.accent)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .safeAreaInset(edge: .bottom) {
            if state != .closed {
                MainButton(title: T("proc.prepare")) { prepare() }
                    .accessibilityIdentifier("prepareRegistration")
                    .padding(.horizontal, 20).padding(.vertical, 10)
                    .background(Palette.paper)
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                            .frame(height: 24).offset(y: -24).allowsHitTesting(false).accessibilityHidden(true)
                    }
            }
        }
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
    }

    /// Stand der Anmeldung laut Quelle, mit „offen seit …“, falls bekannt.
    private var registrationText: String {
        let now = proceeding.state(now: today)
        let state = T("proc.reg.\(now.rawValue).long")
        guard now != .closed, let since = proceeding.openSince.flatMap(ProceedingCatalog.day) else { return state }
        let day = since.longDay
        return state + " " + T("proc.openSince", day)
    }

    /// Nächster Termin; liegt er schon zurück, steht nichts Veraltetes da.
    private var nextText: String? {
        guard let event = proceeding.nextEvent else { return nil }
        guard let date = proceeding.nextDate.flatMap({ DayKey.date($0) }) else { return event == .eugh ? T("proc.next.eugh") : nil }
        guard Deadlines.daysLeft(until: date, now: today) >= 0 else { return nil }
        return T("proc.next.\(event.rawValue)", date.longDay)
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
            // Die Bezahlseite erscheint an der Wurzel der App: erst dieses Blatt schließen, sonst zeigt iOS sie nicht.
            dismiss()
            Task {
                try? await Task.sleep(for: .milliseconds(600))
                core.isPaywallPresented = true
            }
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
        let day = updated.map { $0.longDay } ?? "–"
        Text(T("proc.stale", day)).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
        .accessibilityIdentifier("catalogStale")
    }
}
