import SwiftUI

/// Rückfrage oder Hinweis auf deckendem Grund. Die durchscheinenden Fenster von iOS sind über bunten Schildern schlecht lesbar.
struct Notice: Identifiable {
    struct Action: Identifiable {
        enum Weight { case main, plain, danger }
        let id = UUID()
        let title: String
        var weight = Weight.main
        let run: () -> Void
    }
    let id = UUID()
    let title: String
    let text: String
    var actions: [Action] = []
    /// Beschriftung zum Schließen ohne Folgen.
    var cancel: String = T("common.cancel")

    /// Der Lernstand lässt sich nicht speichern (iPhone voll).
    static var saveFailed: Notice { Notice(title: T("me.section.learn"), text: T("data.saveFailed"), cancel: T("common.close")) }
}

extension View {
    func notice(_ item: Binding<Notice?>) -> some View { modifier(NoticeSheet(item: item)) }
}

private struct NoticeSheet: ViewModifier {
    @Binding var item: Notice?
    /// Läuft erst, wenn das Blatt zu ist: Zwei Fenster gleichzeitig zeigt iOS nicht.
    @State private var pending: (() -> Void)?

    func body(content: Content) -> some View {
        content.sheet(item: $item, onDismiss: {
            let run = pending
            pending = nil
            run?()
        }) { n in
            NoticeBody(notice: n) { action in
                pending = action?.run
                item = nil
            }
        }
    }
}

private struct NoticeBody: View {
    let notice: Notice
    let choose: (Notice.Action?) -> Void
    @State private var height: CGFloat = 320

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(notice.title).font(AppFont.head(24, relativeTo: .title2)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(notice.text).font(AppFont.body).foregroundStyle(Palette.ink).padding(.top, 10).padding(.bottom, 22)
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(notice.actions) { button($0) }
                    UnderlineButton(title: notice.cancel) { choose(nil) }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24).padding(.top, 36).padding(.bottom, 12)
            .background {
                GeometryReader { geo in
                    Color.clear
                        .onAppear { height = geo.size.height }
                        .onChange(of: geo.size.height) { _, h in height = h }
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.bg)
    }

    @ViewBuilder private func button(_ a: Notice.Action) -> some View {
        switch a.weight {
        case .main: LaneButton(title: a.title) { choose(a) }
        case .plain: LaneButton(title: a.title, filled: false) { choose(a) }
        case .danger:
            Button { choose(a) } label: {
                Text(a.title).font(AppFont.text(17, weight: .semibold, relativeTo: .headline)).foregroundStyle(Palette.bad)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 22).padding(.vertical, 6).frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                    .overlay { Capsule().stroke(Palette.bad, lineWidth: 1) }
                    .contentShape(Rectangle())
            }
            .buttonStyle(QuietPress())
        }
    }
}
