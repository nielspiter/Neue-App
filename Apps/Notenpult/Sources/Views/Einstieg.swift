import SwiftUI
import PhotoCore

/// Einstieg in zwei Seiten: worum es geht, dann Instrument, Erfahrung und Zeit am Tag. Nichts davon ist Pflicht.
struct Einstieg: View {
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(Instrument.key) private var instrument = ""
    @AppStorage(AppRecipe.levelKey) private var level = ""
    @AppStorage(AppRecipe.minutesKey) private var minutes = 20
    @State private var page = min(1, max(0, UserDefaults.standard.integer(forKey: "shotPage")))

    var body: some View {
        VStack(spacing: 0) {
            if page == 1 {
                HStack {
                    Button { go(0) } label: {
                        Image(systemName: "chevron.left").font(.system(size: 19)).foregroundStyle(Stil.ink)
                            .frame(width: 44, height: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.back"))
                    Spacer()
                }
                .pultMargins()
                .padding(.top, 8)
            }
            GeometryReader { geo in
                ScrollView {
                    Group {
                        if page == 0 { welcome(geo.size.height) } else { setup }
                    }
                    .pultMargins()
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            Button(T(page == 0 ? "setup.begin" : "setup.done")) {
                if page == 0 {
                    go(1)
                } else {
                    Haptics.success()
                    onDone()
                }
            }
            .buttonStyle(.pult)
            .accessibilityIdentifier("continue")
            .pultMargins()
            .padding(.vertical, 10)
        }
        .pultBackground()
    }

    private func go(_ new: Int) {
        if reduceMotion { page = new } else { withAnimation(.easeInOut(duration: 0.25)) { page = new } }
    }

    private func welcome(_ height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "NotaVolta").font(Stil.title(.title3)).foregroundStyle(Stil.accent).padding(.top, 22)
            LadderSketch(height: min(320, max(170, height * 0.45))).padding(.top, 14)
            Text(T("q.welcome.title")).font(Stil.title(.largeTitle)).foregroundStyle(Stil.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 26)
            Text(T("q.welcome.line")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
    }

    private var setup: some View {
        VStack(alignment: .leading, spacing: 0) {
            question(T("q.instrument.title")).padding(.top, 14)
            WordChoice(options: Instrument.allCases.map { (value: $0.rawValue, title: $0.title) }, selection: $instrument)
            question(T("q.level.title")).padding(.top, 34)
            WordChoice(options: Level.all.map { (value: $0, title: Level.title($0)) }, selection: $level)
            question(T("q.minutes.title")).padding(.top, 34)
            WordChoice(options: [10, 20, 30, 45, 60].map { (value: $0, title: T("diary.minutes", $0)) }, selection: $minutes)
        }
    }

    private func question(_ text: String) -> some View { PultTitle(text, style: .title2).padding(.bottom, 14) }
}
