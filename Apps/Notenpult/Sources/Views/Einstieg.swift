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
    /// Die Seite ist länger als der Platz über dem Knopf: Dann trennt ihn eine feine Linie.
    @State private var isLong = false
    @State private var page = min(2, max(0, UserDefaults.standard.integer(forKey: "shotPage")))

    var body: some View {
        VStack(spacing: 0) {
            if page > 0 {
                SheetHead(symbol: "chevron.left", onClose: { go(page - 1) })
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
                    .padding(.top, page == 0 ? 0 : Stil.underHead)
                    .padding(.bottom, page == 0 ? 0 : 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(GeometryReader { inner in
                        let long = inner.size.height > geo.size.height + 1
                        Color.clear.onAppear { isLong = long }.onChange(of: long) { _, now in isLong = now }
                    })
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            mainButton
                .buttonStyle(PultButtonStyle(kind: skips ? .secondary : .primary))
                .pultLargeLabel()
                .accessibilityIdentifier("continue")
                .pultMargins()
                .padding(.top, 12)
                .padding(.bottom, Stil.isSmall ? 12 : 4)
                .overlay(alignment: .top) { Hairline().opacity(page > 0 && isLong ? 1 : 0) }
        }
        .pultBackground()
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    /// Noch kein Instrument gewählt: Der Knopf ist dann nur der leise Ausweg, die Antwort sind die Zeilen darüber.
    private var skips: Bool { page == 1 && instrument.isEmpty }

    /// Auf allen drei Seiten an derselben Stelle.
    private var mainButton: some View {
        Button(page == 0 ? T("setup.begin") : page == 1 ? Self.forward(instrument) : T("setup.done")) {
            if page < 2 {
                go(page + 1)
            } else {
                Haptics.success()
                onDone()
            }
        }
    }

    /// Beim Instrument: „Überspringen“ nur, solange nichts gewählt ist.
    static func forward(_ instrument: String) -> String { T(instrument.isEmpty ? "setup.skip" : "setup.next") }

    private func go(_ new: Int) {
        if reduceMotion { page = new } else { withAnimation(.easeInOut(duration: 0.25)) { page = new } }
    }

    /// Die Treppe füllt den Platz zwischen Namen und Titel.
    private func welcome(_ height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "NotaVolta").stil(.title3, .medium, Stil.accent).padding(.top, 8)
            LadderSketch(noteHeight: large ? 50 : Stil.isSmall ? 70 : 96, thickness: 5)
                .frame(minHeight: large ? 110 : 160, maxHeight: large ? 110 : .infinity)
                .padding(.top, large ? 4 : 14)
            PultTitle(T("q.welcome.title")).padding(.top, large ? 20 : Stil.isSmall ? 20 : 44)
            Text(T("q.welcome.line")).stil(.body, .regular, Stil.muted)
                // Bei größter Schrift passt der ganze Satz über den Knopf.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, 8)
                .padding(.bottom, large ? 16 : 14)
        }
        .frame(minHeight: height, alignment: .top)
    }

    private var instruments: some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(T("q.instrument.title")).padding(.bottom, Stil.isSmall ? 4 : 12)
            ForEach(Instrument.allCases) { item in
                choice(item.title, isOn: instrument == item.rawValue, height: 48) {
                    instrument = item.rawValue
                    Haptics.tick()
                    go(2)
                }
                if item != Instrument.allCases.last { Hairline() }
            }
        }
    }

    private var habits: some View {
        VStack(alignment: .leading, spacing: 0) {
            PultTitle(T("q.level.title")).padding(.bottom, 8)
            ForEach(Level.all, id: \.self) { item in
                choice(Level.title(item), isOn: level == item, height: 51) {
                    level = item
                    Haptics.tick()
                }
                if item != Level.all.last { Hairline() }
            }
            PultTitle(T("q.minutes.title")).padding(.top, Stil.isSmall ? 20 : 40)
            minuteChoice.padding(.top, 16)
            Text(T("setup.minutes")).stil(.subheadline, .regular, Stil.muted).padding(.top, 8).accessibilityHidden(true)
        }
    }

    /// Fünf gleich breite Knöpfe, nur die Zahl.
    private var minuteChoice: some View {
        ButtonRow(spacing: 8) {
            ForEach([10, 20, 30, 45, 60], id: \.self) { value in
                ChoicePill(title: "\(value)", isOn: minutes == value, height: 52, style: .title3, fills: true) { minutes = value }
                    .accessibilityLabel(T("diary.minutes", value))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func choice(_ title: String, isOn: Bool, height: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title).stil().multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if isOn { Image(systemName: "checkmark").font(.system(size: 15, weight: .medium)).foregroundStyle(Stil.accent) }
            }
            .frame(maxWidth: .infinity, minHeight: large ? 72 : height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
