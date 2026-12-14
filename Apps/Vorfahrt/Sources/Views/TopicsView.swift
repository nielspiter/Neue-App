import SwiftUI

/// Themen (Platz 1 „Themen-Fahrbahnen“): je Themenbereich eine Fahrbahn neu/unsicher/fast/sicher,
/// das unsicherste Thema zuerst; Antippen = nur dieses Thema fahren; unten breit „unsichere üben“.
struct TopicsView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav
    @State private var query = ""

    private var ordered: [Topic] {
        Topic.allCases.sorted { a, b in
            let sa = store.counts(topic: a)[.shaky] ?? 0, sb = store.counts(topic: b)[.shaky] ?? 0
            return sa == sb ? a.rawValue < b.rawValue : sa > sb
        }
    }

    var body: some View {
        let shaky = store.bank.filter { store.state($0.id).stage == .shaky }
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("tab.topics")).font(AppFont.pageTitle).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
                        Spacer()
                        Text(T("topics.sub", Topic.allCases.count, store.bank.count)).font(AppFont.small).foregroundStyle(Palette.muted)
                    }
                    searchField.padding(.top, 12)
                    if !query.trimmingCharacters(in: .whitespaces).isEmpty {
                        searchResults.padding(.top, 10)
                    }
                    legend.padding(.top, 14)
                    Text(T("topics.hint")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 6)
                    ForEach(Array(ordered.enumerated()), id: \.element) { i, t in row(t, first: i == 0).padding(.top, 18) }
                    LaneDivider().padding(.vertical, 22)
                    // Gezielte Filter (Video-Abgleich 14.12.: Zahlenfragen, noch nie gesehen)
                    let numbers = store.bank.filter(\.isNumber)
                    if !numbers.isEmpty {
                        LaneButton(title: T("topics.numbers", numbers.count), systemImage: "number", filled: false) {
                            nav.session = Session(kind: .retry, questions: numbers.shuffled())
                        }
                        .padding(.bottom, 10)
                    }
                    if !store.newQuestions.isEmpty {
                        LaneButton(title: T("topics.unseen", store.newQuestions.count), systemImage: "eye.slash", filled: false) {
                            nav.session = Session(kind: .retry, questions: store.newQuestions.shuffled())
                        }
                        .padding(.bottom, 10)
                    }
                    if !store.flagged.isEmpty {
                        LaneButton(title: T("topics.flagged", store.flagged.count), systemImage: "bookmark", filled: false) {
                            nav.session = Session(kind: .flagged, questions: store.flagged)
                        }
                    }
                    Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 22)
                }
                .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 20)
            }
            if !shaky.isEmpty {
                LaneButton(title: T("topics.practiceShaky", shaky.count)) {
                    nav.session = Session(kind: .retry, questions: shaky.shuffled())
                }
                .padding(.horizontal, 20).padding(.vertical, 10)
            }
        }
    }

    /// Freitextsuche (SOLL 9c, Video-Abgleich): Treffer als Liste, „üben“ startet eine Runde nur mit den Treffern.
    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted).accessibilityHidden(true)
            TextField(T("topics.search"), text: $query)
                .font(AppFont.body).foregroundStyle(Palette.ink)
                .textInputAutocapitalization(.never).autocorrectionDisabled().submitLabel(.search)
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.muted) }
                    .buttonStyle(.plain).frame(minWidth: 44, minHeight: 44).accessibilityLabel(T("common.cancel"))
            }
        }
        .padding(.horizontal, 12).frame(minHeight: 44)
        .overlay(RoundedRectangle(cornerRadius: Radius.small).stroke(Palette.line, lineWidth: 1))
    }

    private var searchResults: some View {
        let hits = QuestionSearch.find(query, in: store.bank)
        return VStack(alignment: .leading, spacing: 8) {
            if hits.isEmpty {
                Text(T("topics.searchNone")).font(AppFont.small).foregroundStyle(Palette.muted)
            } else {
                LaneButton(title: T("topics.searchHits", hits.count), systemImage: "play", filled: false) {
                    nav.session = Session(kind: .retry, questions: hits)
                }
                ForEach(hits.prefix(8)) { q in
                    Button { nav.session = Session(kind: .retry, questions: [q]) } label: {
                        Text(q.text).font(AppFont.body).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    LaneDivider()
                }
            }
        }
    }

    private var legend: some View {
        HStack(spacing: 14) {
            ForEach(Stage.allCases, id: \.self) { s in
                HStack(spacing: 5) {
                    Rectangle().fill(Palette.stage(s)).frame(width: 12, height: 12)
                    Text(T(s.titleKey)).font(AppFont.small).foregroundStyle(Palette.ink)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func row(_ t: Topic, first: Bool) -> some View {
        let c = store.counts(topic: t)
        let total = store.questions(topic: t).count
        return Button {
            nav.session = Session(kind: .topic(t), questions: store.questions(topic: t).shuffled())
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(T(t.titleKey)).font(AppFont.text(17, weight: .bold)).foregroundStyle(Palette.ink)
                    if first && (c[.shaky] ?? 0) > 0 {
                        Text(T("topics.first")).font(AppFont.text(10, weight: .heavy, relativeTo: .caption2))
                            .foregroundStyle(Palette.onAccent).padding(.horizontal, 5).padding(.vertical, 2).background(Palette.accent)
                    }
                    Spacer(minLength: 6)
                    Text(T("topics.shaky", c[.shaky] ?? 0)).font(AppFont.smallBold).foregroundStyle(Palette.bad)
                    + Text(" · " + T("topics.solid", c[.solid] ?? 0, total)).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                LaneBar(counts: c, height: 16, dashed: false)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("topics.a11y.hint"))
    }
}
