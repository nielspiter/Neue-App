import SwiftUI
import PhotoCore

/// Eine Fragenrunde, die als Vollbild startet.
struct Session: Identifiable {
    enum Kind: Equatable { case leg, topic(Topic), flagged, sign(String), exam, retry }
    let id = UUID()
    let kind: Kind
    let questions: [Question]
}

@MainActor @Observable
final class AppNav {
    /// Startplatz; `-startTab topics|exam|signs|me` nur für automatische Bildschirmfotos.
    var tab = UserDefaults.standard.string(forKey: "startTab") ?? "today"
    var session: Session?
}

/// Menüleiste: Heute · Themen · Prüfung · Schilder · Ich. Eigene Leiste mit Verkehrszeichen-Formen als Symbole
/// (Raute, Quadrat, Achteck, Dreieck, Kreis); der aktive Platz ist gefüllt in Signalgelb mit Markierung oben.
struct RootView: View {
    @Environment(LearningStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var nav = AppNav()

    private struct TabItem: Identifiable {
        let id: String
        let key: String
        let form: SignForm
    }

    private let items = [
        TabItem(id: "today", key: "tab.today", form: .diamond), TabItem(id: "topics", key: "tab.topics", form: .square),
        TabItem(id: "exam", key: "tab.exam", form: .octagon), TabItem(id: "signs", key: "tab.signs", form: .triangle),
        TabItem(id: "me", key: "tab.me", form: .circle)
    ]

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch nav.tab {
                case "topics": TopicsView()
                case "exam": ExamHomeView()
                case "signs": SignsView()
                case "me": ProfileView()
                default: TodayView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            bar
        }
        .asphalt()
        .environment(nav)
        .preferredColorScheme(.light)
        .fullScreenCover(item: $nav.session) { s in
            SessionView(session: s).environment(store).environment(nav).environment(core)
        }
    }

    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                let on = nav.tab == item.id
                Button {
                    if !on { Haptic.tap() }
                    nav.tab = item.id
                } label: {
                    VStack(spacing: 5) {
                        Capsule().fill(on ? Palette.marker : .clear).frame(width: 24, height: 3)
                        ZStack {
                            if on {
                                SignFormShape(form: item.form).fill(Palette.accent)
                            } else {
                                SignFormShape(form: item.form).stroke(Palette.muted, lineWidth: 1.6)
                            }
                        }
                        .frame(width: 22, height: 22)
                        .padding(.top, 4)
                        Text(T(item.key))
                            .font(AppFont.text(11, weight: on ? .heavy : .regular, relativeTo: .caption2))
                            .foregroundStyle(on ? Palette.ink : Palette.muted)
                            .lineLimit(1).minimumScaleFactor(0.75)
                    }
                    .frame(maxWidth: .infinity, minHeight: 60, alignment: .top)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T(item.key))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .background(Palette.card.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { LaneDivider(color: Palette.muted) }
    }
}

/// Vollbild-Ablauf: Fragen → bei Prüfung das Ergebnis, sonst „Etappe geschafft“.
struct SessionView: View {
    let session: Session
    @Environment(LearningStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var result: ExamRecord?
    @State private var wrong: [Question]?
    @State private var readinessBefore: Readiness.Estimate?

    var body: some View {
        Group {
            if let result, let wrong {
                ExamResultView(record: result, wrong: wrong, before: readinessBefore, onDone: { dismiss() })
            } else if let wrong {
                LegDoneView(session: session, wrong: wrong, onDone: { dismiss() })
            } else {
                QuizView(mode: session.kind == .exam ? .exam : .practice(title: ""), questions: session.questions, countsForLeg: session.kind == .leg) { w in
                    if session.kind == .exam {
                        readinessBefore = store.readiness
                        result = store.addExam(questions: session.questions, wrong: w)
                    } else if session.kind == .leg {
                        store.finishLeg()
                    }
                    wrong = w
                }
            }
        }
        .asphalt()
    }
}

/// Nach einer Übungsrunde: wie viele richtig, wohin die Fragen gerückt sind.
struct LegDoneView: View {
    let session: Session
    let wrong: [Question]
    let onDone: () -> Void
    @Environment(LearningStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(session.kind == .leg ? T("done.leg") : T("done.round"))
                .font(AppFont.small).foregroundStyle(Palette.muted)
            Text(T("done.title", session.questions.count - wrong.count, session.questions.count))
                .font(AppFont.number(44)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(wrong.isEmpty ? T("done.allRight") : T("done.wrongBack", wrong.count))
                .font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            LaneBar(counts: store.counts)
            if store.streak > 1 {
                Text(T("done.streak", store.streak)).font(AppFont.bodyBold).foregroundStyle(Palette.accent)
            }
            Spacer()
            LaneButton(title: T("common.done"), systemImage: "checkmark", action: onDone)
        }
        .padding(20)
    }
}
