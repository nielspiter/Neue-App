import SwiftUI

/// Heute (Platz 1 „Etappe zuerst“): oben die Tagesetappe groß mit einem Knopf, darunter die Strecke (Lernkasten als Fahrbahn)
/// und die ehrliche Prüfungsreife als Spanne mit Begründung. Markenzeichen: Etappe und Strecke.
struct TodayView: View {
    @Environment(LearningStore.self) private var store
    @Environment(AppNav.self) private var nav

    var body: some View {
        let plan = store.todayPlan
        let r = store.readiness
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(examLine).font(AppFont.small).foregroundStyle(Palette.muted)
                    Spacer()
                    Text(T("today.classB")).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                .padding(.top, 8)
                Text(T("today.kicker")).font(AppFont.smallBold).foregroundStyle(Palette.muted)
                    .padding(.top, 22)
                Text(plan.total == 0 ? T("today.free") : T("today.leg", store.data.doneDays.count + 1))
                    .font(AppFont.hero).foregroundStyle(Palette.ink)
                    .lineLimit(2).minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                if plan.total > 0 {
                    Text(T("today.count", plan.total, plan.review)).font(AppFont.bodyBold).foregroundStyle(Palette.ink)
                    Text(T("today.minutes", max(2, plan.total * 50 / 60))).font(AppFont.body).foregroundStyle(Palette.muted)
                    LaneButton(title: T("today.go")) {
                        nav.session = Session(kind: .leg, questions: store.todayQuestions())
                    }
                    .padding(.top, 18)
                } else {
                    Text(T("today.freeText")).font(AppFont.body).foregroundStyle(Palette.ink).padding(.top, 4)
                    LaneButton(title: T("today.examInstead"), filled: false) { nav.tab = "exam" }.padding(.top, 18)
                }

                LaneDivider().padding(.vertical, 26)

                HStack(alignment: .firstTextBaseline) {
                    Text(T("today.track")).font(AppFont.section).foregroundStyle(Palette.ink)
                    Spacer()
                    Text(T("today.questions", store.bank.count)).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                LaneBar(counts: store.counts).padding(.top, 12)
                HStack(spacing: 0) {
                    ForEach(Stage.allCases, id: \.self) { s in
                        VStack(alignment: .leading, spacing: 0) {
                            Text("\(store.counts[s] ?? 0)").font(AppFont.number(26, relativeTo: .title2)).foregroundStyle(Palette.ink)
                            Text(T(s.titleKey)).font(AppFont.small).foregroundStyle(Palette.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.top, 8)

                LaneDivider().padding(.vertical, 26)

                HStack(alignment: .firstTextBaseline) {
                    Text(T("today.readiness")).font(AppFont.section).foregroundStyle(Palette.ink)
                    Spacer()
                    Text(T("today.certainty", T("certainty.\(r.confidence)"))).font(AppFont.small).foregroundStyle(Palette.muted)
                }
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(r.low)–\(r.high) %").font(AppFont.number(48)).foregroundStyle(Palette.ink)
                        // Leuchtstift aus dem App-Symbol unter der Schlüsselzahl (Markenzeichen)
                        .background(alignment: .bottom) { Palette.marker.frame(height: 12).offset(y: -4) }
                    Text(T("today.passChance")).font(AppFont.body).foregroundStyle(Palette.muted)
                }
                .padding(.top, 6)
                RangeBar(low: r.low, high: r.high).padding(.top, 8)
                Text(reason(r)).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                Text(T("today.estimateNote")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 6)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
    }

    private var examLine: String {
        guard let d = store.data.examDate, let left = store.daysLeft else { return T("today.noDate") }
        return T("today.examOn", d.formatted(.dateTime.day().month(.twoDigits).locale(AppLang.locale)), left)
    }

    private func reason(_ r: Readiness.Estimate) -> String {
        guard let weak = r.weakest else { return T("today.reason.none") }
        let passed = store.data.exams.filter(\.passed).count
        return T("today.reason", T(weak.titleKey), store.counts(topic: weak)[.shaky] ?? 0, passed, store.data.exams.count)
    }
}

/// Spanne auf einer feinen Skala 0–100 mit Strich „sicher ab 85“.
struct RangeBar: View {
    let low: Int
    let high: Int
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.line).frame(height: 2)
                Capsule().fill(Palette.ink)
                    .frame(width: max(6, w * CGFloat(high - low) / 100), height: 6)
                    .offset(x: w * CGFloat(low) / 100)
                Rectangle().fill(Palette.muted).frame(width: 1, height: 14).offset(x: w * 0.85)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: 16)
        .accessibilityElement()
        .accessibilityLabel(T("today.range.a11y", low, high))
    }
}
