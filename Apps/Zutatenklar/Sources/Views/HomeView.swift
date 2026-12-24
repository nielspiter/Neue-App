import SwiftUI
import SwiftData
import PhotoCore

/// Start: eine Frage, für wen geprüft wird, ein großer Knopf. Darunter offene Herstellerfragen und die letzten Prüfungen
/// als schlichte Zeilen (Gestaltungsbericht D3).
struct HomeView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    let onScan: () -> Void
    let onRest: (Check) -> Void
    let onShowShelf: () -> Void
    let onShowProfile: () -> Void

    @State private var opened: Check?

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }
    private var openQuestions: [Check] { checks.filter(\.waitsForAnswer) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("home.title")).font(ZKStyle.head(34))
                        .foregroundStyle(ZKStyle.ink).accessibilityAddTraits(.isHeader)
                    checkedFor
                    scanButton.padding(.top, 20)
                    if !openQuestions.isEmpty { questions.padding(.top, 28) }
                    if checks.isEmpty {
                        howItWorks.padding(.top, 36)
                    } else {
                        recent.padding(.top, 32)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .background(ZKStyle.page.ignoresSafeArea())
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1).background(ZKStyle.page, ignoresSafeAreaEdges: .top)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.home"))
            .navigationDestination(item: $opened) { check in
                CheckDetailView(check: check, onRest: onRest)
            }
        }
    }

    // MARK: Für wen geprüft wird

    private var checkedFor: some View {
        Button(action: onShowProfile) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(T("home.for", profile.diets.map(\.title).joined(separator: ", ")))
                    .font(ZKStyle.text(17)).multilineTextAlignment(.leading)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                    .accessibilityHidden(true)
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

    // MARK: Hauptknopf

    private var scanButton: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: onScan) {
                Label(T("home.frame.tap"), systemImage: "camera")
            }
            .buttonStyle(ZKBlockButtonStyle(height: 60))
            if !core.purchases.hasAccess {
                Text(core.gate.freeScansLeft == 1 ? T("home.free.one") : T("home.free", core.gate.freeScansLeft))
                    .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
            }
        }
    }

    // MARK: Offene Herstellerfragen

    private var questions: some View {
        Button {
            if openQuestions.count == 1 { opened = openQuestions.first } else { onShowShelf() }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: "envelope").font(.system(size: 18)).foregroundStyle(ZKStyle.accentInk).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(openQuestions.count == 1 ? T("home.questions.one") : T("home.questions", openQuestions.count))
                        .font(ZKStyle.text(16, weight: .semibold))
                    Text(openQuestions.prefix(3).map(\.shortName).joined(separator: ", "))
                        .font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute).lineLimit(2)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(ZKStyle.ink)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("home.questions.hint"))
    }

    // MARK: Erster Start

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach([("plan.step.photo", "plan.step.photo.d"), ("plan.step.clarify", "plan.step.clarify.d"),
                     ("plan.step.shelf", "plan.step.shelf.d")], id: \.0) { step in
                VStack(alignment: .leading, spacing: 3) {
                    Text(T(step.0)).font(ZKStyle.text(16, weight: .semibold))
                    Text(T(step.1)).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                }
                .foregroundStyle(ZKStyle.ink)
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Zuletzt

    private var recent: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("home.recent"))
            ForEach(Array(checks.prefix(4).enumerated()), id: \.element.id) { index, check in
                if index > 0 { ZKRule() }
                Button { opened = check } label: { CheckLine(check: check, profile: profile) }
                    .buttonStyle(.plain)
            }
            if checks.count > 4 {
                Button(T("home.all"), action: onShowShelf).buttonStyle(ZKLinkButtonStyle()).padding(.top, 4)
            }
        }
    }
}

/// Eine Zeile für ein geprüftes Produkt (Start und Verlauf): Name, darunter Urteil als Punkt und Wort, dann das Datum.
struct CheckLine: View {
    let check: Check
    let profile: DietProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(check.displayName).font(ZKStyle.text(17, weight: .semibold)).lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 6)
                if check.onList {
                    Image(systemName: "cart").font(.system(size: 13, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                        .accessibilityLabel(T("list.title"))
                }
                if check.onShelf {
                    Image(systemName: "star.fill").font(.system(size: 13, weight: .semibold)).foregroundStyle(ZKStyle.accent)
                        .accessibilityLabel(T("shelf.kept"))
                }
            }
            FlowLayout(spacing: 8) {
                StatusMark(status: Rules.status(check, profile: profile))
                Text(detail).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
            }
        }
        .foregroundStyle(ZKStyle.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        let date = check.date.dayMonth
        if check.waitsForAnswer { return "\(date) · \(T("shelf.asked"))" }
        if check.makerAnswered { return "\(date) · \(T("shelf.answered"))" }
        return date
    }
}

/// Abschnittstitel in ruhiger, normaler Schreibweise.
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(ZKStyle.text(20, weight: .bold)).foregroundStyle(ZKStyle.ink)
            .padding(.bottom, 4)
            .accessibilityAddTraits(.isHeader)
    }
}
