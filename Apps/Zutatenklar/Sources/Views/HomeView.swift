import SwiftUI
import SwiftData
import PhotoCore

/// Was oben auf „Start“ groß steht. Reine Auswahl, getestet.
enum HomeSpot: Equatable {
    /// Der Hersteller ist gefragt: diese Zutat ist noch offen.
    case question(check: Check, item: IngredientResult)
    /// Das zuletzt geprüfte Produkt.
    case latest(Check)
    /// Noch nichts geprüft: das Beispiel.
    case example

    static func pick(_ checks: [Check], profile: DietProfile) -> HomeSpot {
        for check in checks where check.waitsForAnswer {
            if let item = bigItem(Rules.results(for: check.reading ?? .empty, overrides: check.overrides, profile: profile), only: .unclear) {
                return .question(check: check, item: item)
            }
        }
        return checks.first.map { .latest($0) } ?? .example
    }

    /// Die auffällige Zutat, die groß gezeigt wird: offene Herkunft zuerst, kurze Namen vor langen.
    static func bigItem(_ results: [IngredientResult], only wanted: Verdict? = nil) -> IngredientResult? {
        let flagged = results.filter { wanted == nil ? $0.worst != .fits : $0.worst == wanted }
        let origin = flagged.filter(\.originOpen)
        return (origin.isEmpty ? flagged : origin).min { $0.ingredient.printed.count < $1.ingredient.printed.count }
    }
}

/// Start: für wen geprüft wird, groß die offene Zutat oder das letzte Ergebnis, darunter die letzten Prüfungen. Der
/// Fotografieren-Knopf steht fest über der Leiste.
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: () -> Void
    let onRest: (Check) -> Void
    let onShowShelf: () -> Void
    let onShowProfile: () -> Void

    @State private var opened: OpenedCheck?

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var big: Bool { typeSize.isAccessibilitySize }

    /// Geöffnetes Produkt; `answering` = gleich die Antwort des Herstellers zu dieser Zutat eintragen.
    private struct OpenedCheck: Hashable {
        let check: Check
        var answering: Int?
    }

    var body: some View {
        let profile = self.profile
        let spot = HomeSpot.pick(checks, profile: profile)
        NavigationStack {
            // Nur ganze Zeilen: So viele der letzten Prüfungen, wie über den Knopf passen. Erst wenn nicht einmal der Kopf passt (größte Schrift,
            // kleines iPhone), rollt die Seite.
            ViewThatFits(in: .vertical) {
                page(spot, profile, rows: 3)
                page(spot, profile, rows: 2)
                page(spot, profile, rows: 1)
                page(spot, profile, rows: 0)
                ScrollView { page(spot, profile, rows: 3) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(ZKStyle.page.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) { scanButton }
            .clearsShell()
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1).background(ZKStyle.page, ignoresSafeAreaEdges: .top)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.home"))
            .navigationDestination(item: $opened) { opened in
                CheckDetailView(check: opened.check, onScan: onScan, onRest: onRest, answering: opened.answering).clearsShell()
            }
        }
        .measuresShell()
        .shotScreen(checks.isEmpty ? "start-leer" : "start")
    }

    /// `rows`: höchstens so viele der letzten Prüfungen.
    private func page(_ spot: HomeSpot, _ profile: DietProfile, rows: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            header(profile)
            top(spot, profile).padding(.top, big ? 16 : 14)
            if checks.isEmpty { howItWorks.padding(.top, 32) }
            recent(spot, profile, rows: rows)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, ZKStyle.margin)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    // MARK: Kopf

    private func header(_ profile: DietProfile) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                checkedFor(profile).lineLimit(1).fixedSize()
                Spacer(minLength: 0)
                freeLine.lineLimit(1).fixedSize()
            }
            VStack(alignment: .leading, spacing: 0) {
                checkedFor(profile)
                freeLine
            }
        }
    }

    private func checkedFor(_ profile: DietProfile) -> some View {
        Button(action: onShowProfile) {
            HStack(spacing: 6) {
                Text(T("home.for", profile.diets.map(\.title).joined(separator: ", ")))
                    .font(ZKStyle.text(17, weight: .semibold)).multilineTextAlignment(.leading)
                Image(systemName: "chevron.right").font(ZKStyle.text(13, weight: .bold)).accessibilityHidden(true)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("home.profile.hint"))
    }

    @ViewBuilder private var freeLine: some View {
        if !core.purchases.hasAccess {
            let left = ScreenshotSupport.freeScansLeft(core.gate)
            Text(left == 1 ? T("home.free.one") : T("home.free", left))
                .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
        }
    }

    private var scanButton: some View {
        Button(action: onScan) {
            Label(T("home.frame.tap"), systemImage: "camera").labelStyle(.titleAndIcon)
        }
        .buttonStyle(ZKBlockButtonStyle(kind: .camera))
        .accessibilityIdentifier("home.scan")
        .padding(.horizontal, ZKStyle.margin)
        .padding(.bottom, 14)
        // Deckend vom Knopf bis unter die Menüleiste: Darunter ist nie ein Rest der Liste zu sehen.
        .background { ZKStyle.page.padding(.bottom, -200).allowsHitTesting(false) }
    }

    // MARK: Große Stelle

    @ViewBuilder private func top(_ spot: HomeSpot, _ profile: DietProfile) -> some View {
        switch spot {
        case .question(let check, let item): question(check, item, profile)
        case .latest(let check): latest(check, profile)
        case .example: example(profile)
        }
    }

    private func question(_ check: Check, _ item: IngredientResult, _ profile: DietProfile) -> some View {
        let waiting = checks.filter(\.waitsForAnswer).count
        return VStack(alignment: .leading, spacing: 0) {
            titleRow(check, profile)
            TracesText(reading: check.reading, size: 15)
            MarkerHero(title: item.ingredient.printed, field: item.field, verdict: item.worst).padding(.top, 10)
            if let asked = check.askedMakerAt {
                Text(HomeWording.asked(asked)).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
            }
            Button(T("shelf.waiting.enter")) { opened = OpenedCheck(check: check, answering: item.index) }
                .buttonStyle(ZKBlockButtonStyle(kind: .soft, wide: big, height: 44))
                .padding(.top, 14)
            if waiting > 1 {
                Button(T("home.questions", waiting), action: onShowShelf)
                    .buttonStyle(ZKLinkButtonStyle())
                    .accessibilityHint(T("home.questions.hint"))
                    .padding(.top, 4)
            }
        }
    }

    private func titleRow(_ check: Check, _ profile: DietProfile) -> some View {
        let status = Rules.status(check, profile: profile)
        let name = Text(check.shortName).font(ZKStyle.text(17, weight: .semibold)).foregroundStyle(ZKStyle.ink)
        return Button { opened = OpenedCheck(check: check) } label: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    name.lineLimit(1).fixedSize()
                    Spacer(minLength: 0)
                    StatusMark(status: status).fixedSize()
                }
                VStack(alignment: .leading, spacing: 4) {
                    name.multilineTextAlignment(.leading)
                    StatusMark(status: status)
                }
            }
            .frame(minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    /// Das letzte Produkt, wenn keine Frage offen ist: seine Liste, Auffälliges zuerst.
    private func latest(_ check: Check, _ profile: DietProfile) -> some View {
        let results = Rules.results(for: check.reading ?? .empty, overrides: check.overrides, profile: profile)
        let status = Rules.status(check, profile: profile)
        return Button { opened = OpenedCheck(check: check) } label: {
            VStack(alignment: .leading, spacing: 12) {
                Text(check.shortName).font(ZKStyle.text(17, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                    .multilineTextAlignment(.leading)
                StatusMark(status: status, size: 17)
                if !results.isEmpty { MarkedText(short: results, incomplete: status == .incomplete, size: 23, line: 39, tint: ZKStyle.ink) }
                TracesText(reading: check.reading, size: 15)
            }
            .padding(.top, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Erster Start

    /// Klar als Beispiel benannt; das Urteil rechnet die App mit dem eigenen Profil.
    @ViewBuilder private func example(_ profile: DietProfile) -> some View {
        if let demo = DemoData.reading(),
           let item = HomeSpot.bigItem(Rules.results(for: demo, overrides: [:], profile: profile)) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("mark.example", demo.product.name, profile.diets.map(\.title).joined(separator: ", ")))
                    .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).fixedSize(horizontal: false, vertical: true)
                MarkerHero(title: item.ingredient.printed, field: item.field, verdict: item.worst)
            }
            .padding(.top, 10)
        }
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach([("plan.step.photo", "plan.step.photo.d"), ("plan.step.clarify", "plan.step.clarify.d"),
                     ("plan.step.shelf", "plan.step.shelf.d")], id: \.0) { step in
                VStack(alignment: .leading, spacing: 3) {
                    Text(T(step.0)).font(ZKStyle.text(17, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                    Text(T(step.1)).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Zuletzt

    @ViewBuilder private func recent(_ spot: HomeSpot, _ profile: DietProfile, rows: Int) -> some View {
        let rest = checks.filter { check in
            switch spot {
            case .question(let shown, _), .latest(let shown): return shown !== check
            case .example: return true
            }
        }
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                if rows > 0 { SectionTitle(T("home.recent")) }
                ForEach(Array(rest.prefix(rows).enumerated()), id: \.element.id) { index, check in
                    if index > 0 { ZKRule() }
                    Button { opened = OpenedCheck(check: check) } label: { CheckLine(check: check, profile: profile) }
                        .buttonStyle(.plain)
                }
                if rest.count > rows { Button(T("home.all"), action: onShowShelf).buttonStyle(ZKLinkButtonStyle()) }
            }
            .padding(.top, rows > 0 ? 28 : 12)
        }
    }
}

/// „Gestern beim Hersteller gefragt.“ Reine Rechenlogik, getestet.
enum HomeWording {
    static func asked(_ date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0
        switch days {
        case ..<1: return T("home.asked.today")
        case 1: return T("home.asked.yesterday")
        default: return T("home.asked.days", days)
        }
    }
}
