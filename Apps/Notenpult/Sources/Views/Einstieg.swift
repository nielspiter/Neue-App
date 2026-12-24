import SwiftUI
import PhotoCore

/// Einstieg in drei Seiten: worum es geht, das Instrument (ein Tipp führt weiter), dann Erfahrung und Zeit am Tag. Nichts davon ist Pflicht.
struct Einstieg: View {
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(Instrument.key) private var instrument = ""
    @AppStorage(AppRecipe.levelKey) private var level = ""
    @AppStorage(AppRecipe.minutesKey) private var minutes = 20
    @State private var page = min(2, max(0, UserDefaults.standard.integer(forKey: "shotPage")))

    var body: some View {
        VStack(spacing: 0) {
            if page > 0 {
                HStack {
                    Button { go(page - 1) } label: {
                        Image(systemName: "chevron.left").font(.system(size: 19)).foregroundStyle(Stil.ink)
                            .frame(width: 44, height: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.back"))
                    Spacer()
                    if page == 1 { Button(T("setup.skip")) { go(2) }.buttonStyle(PultLinkStyle(color: Stil.muted)) }
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .pultMargins()
                .padding(.top, 8)
            }
            GeometryReader { geo in
                ScrollView {
                    Group {
                        switch page {
                        case 0: welcome(geo.size.height)
                        case 1: instruments
                        default: habits
                        }
                    }
                    .pultMargins()
                    .padding(.bottom, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            // Beim Instrument führt der Tipp auf die Zeile weiter; ein Knopf darunter sähe aus wie die Antwort.
            if page != 1 {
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
        }
        .pultBackground()
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    private func go(_ new: Int) {
        if reduceMotion { page = new } else { withAnimation(.easeInOut(duration: 0.25)) { page = new } }
    }

    private func welcome(_ height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "NotaVolta").font(Stil.title(.title3)).foregroundStyle(Stil.accent).padding(.top, 22)
            LadderSketch(height: large ? 84 : min(320, max(170, height * 0.45))).padding(.top, large ? 4 : 14)
            Text(T("q.welcome.title")).font(Stil.title(.largeTitle)).foregroundStyle(Stil.ink)
                .fixedSize(horizontal: false, vertical: true)
                // Bei größter Schrift passt der ganze Satz über den Knopf.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, large ? 18 : 26)
            Text(T("q.welcome.line")).font(Stil.text(.body)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, 10)
        }
    }

    private var instruments: some View {
        VStack(alignment: .leading, spacing: 0) {
            question(T("q.instrument.title")).padding(.top, 6)
            ForEach(Instrument.allCases) { item in
                Button {
                    instrument = item.rawValue
                    Haptics.tick()
                    go(2)
                } label: {
                    HStack(spacing: 8) {
                        Text(item.title).font(Stil.text(.body)).foregroundStyle(Stil.ink).multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        if instrument == item.rawValue {
                            Image(systemName: "checkmark").font(.system(size: 16, weight: .medium)).foregroundStyle(Stil.accent)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 47)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(instrument == item.rawValue ? .isSelected : [])
                if item != Instrument.allCases.last { Hairline() }
            }
        }
    }

    private var habits: some View {
        VStack(alignment: .leading, spacing: 0) {
            question(T("q.level.title")).padding(.top, 14)
            WordChoice(options: Level.all.map { (value: $0, title: Level.title($0)) }, selection: $level)
            question(T("q.minutes.title")).padding(.top, 44)
            WordChoice(options: [10, 20, 30, 45, 60].map { (value: $0, title: T("diary.minutes", $0)) }, selection: $minutes)
        }
    }

    private func question(_ text: String) -> some View { PultTitle(text, style: .title2).padding(.bottom, 14) }
}
