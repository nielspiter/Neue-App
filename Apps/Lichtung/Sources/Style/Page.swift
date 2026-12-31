import SwiftUI
import PhotoCore

/// Kopf einer Seite.
enum PageStyle {
    /// Hauptseite: Titel in der Kopfzeile
    case main
    /// Unterseite: runder Zurück-Knopf in der Kopfzeile, Titel darunter
    case sub
    /// Kopfzeile nur mit `trailing`; den Titel setzt der Inhalt
    case bare
    /// Keine Kopfzeile: Der Inhalt beginnt ganz oben
    case absent
}

private struct PageHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// Sichtbare Höhe der Seite ohne Fuß und Menüleiste. 0, solange sie noch nicht gemessen ist.
    var pageHeight: CGFloat {
        get { self[PageHeightKey.self] }
        set { self[PageHeightKey.self] = newValue }
    }
}

/// Eine Seite von FotoSaldo: Kopfzeile überall gleich hoch, Inhalt, darunter fest der eine Knopf auf deckendem Grund. Rollt der Inhalt,
/// trennt ihn eine feine Linie vom Fuß; ausgeblendet oder durchscheinend ist nichts.
struct LPage<Content: View>: View {
    let title: String
    var head: PageStyle = .main
    /// Rechts in der Kopfzeile (Stand, Teilen, Schließen).
    var trailing: AnyView? = nil
    /// Eigener Weg zurück, wenn die Seite nicht über die Navigation geöffnet wurde.
    var onBack: (() -> Void)? = nil
    var foot: AnyView? = nil
    /// Bei Bedienhilfen-Schrift rollt der Knopf am Ende mit. Auf langen Auswahllisten bleibt er fest, sonst fände ihn niemand.
    var footRolls = true
    /// Unter dem Fuß liegt die Menüleiste.
    var hasMenu = false
    /// Die Kopfzeile rollt nicht mit: Das Schließen-Kreuz bleibt immer erreichbar.
    var pinsHead = false
    @Environment(\.isPageShown) private var isPageShown
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var contentHeight: CGFloat = 0
    @State private var viewHeight: CGFloat = 0
    @State private var isScrolled = false

    private static var space: String { "page" }

    /// Unter der Statusleiste läuft Gerolltes weich aus, statt mitten in einer Zeile abgeschnitten zu sein.
    private var topFade: some View {
        let stops = [Gradient.Stop(color: LStyle.bg, location: 0), Gradient.Stop(color: LStyle.bg, location: 0.45),
                     Gradient.Stop(color: LStyle.bg.opacity(0), location: 1)]
        return LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
            .frame(height: typeSize.isAccessibilitySize ? 52 : 28)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var headLine: some View { PageHead(title: title, head: head, trailing: trailing, onBack: onBack) }

    private var rollsFoot: Bool { footRolls && typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            if pinsHead { headLine.padding(.horizontal, LStyle.gutter).background(LStyle.bg) }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if !pinsHead, head != .absent { headLine }
                    content()
                    if rollsFoot, let foot { foot.padding(.top, 24) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, LStyle.gutter)
                .padding(.bottom, 16)
                .background { HeightReader { contentHeight = $0 } }
                .background { ScrollReader(space: Self.space) { isScrolled = $0 } }
            }
            .coordinateSpace(name: Self.space)
            .background { HeightReader { viewHeight = $0 } }
            .environment(\.pageHeight, viewHeight)
            // Beim Rollen steht nie Text hinter Uhr und Kamera.
            .overlay(alignment: .top) { Color.clear.frame(height: 1).background(LStyle.bg, ignoresSafeAreaEdges: .top) }
            .overlay(alignment: .top) {
                // Unter festem Kopf trennt eine Linie, wie über dem Fuß; ein Verlauf ließe dort halbe Zeilen stehen.
                if isScrolled { if pinsHead { ThinRule() } else { topFade } }
            }
            if !rollsFoot, let foot {
                // Auf einer verdeckten Hauptseite behält der Fuß nur seinen Platz; sonst fand VoiceOver den Hauptknopf weiter.
                Group { if isPageShown { foot } else { foot.hidden() } }
                    .padding(.horizontal, LStyle.gutter)
                    .padding(.top, 12)
                    .padding(.bottom, hasMenu ? 12 : 8)
                    .frame(maxWidth: .infinity)
                    .background(LStyle.bg)
                    .overlay(alignment: .top) { if contentHeight > viewHeight + 1 { ThinRule() } }
            }
        }
        .background(LStyle.bg.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Meldet die Höhe der Fläche, hinter der er liegt.
struct HeightReader: View {
    let changed: (CGFloat) -> Void

    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { changed(geo.size.height) }
                .onChange(of: geo.size.height) { _, new in changed(new) }
        }
    }
}

/// Meldet, ob der Inhalt, hinter dem er liegt, nach oben gerollt ist.
private struct ScrollReader: View {
    let space: String
    let changed: (Bool) -> Void

    var body: some View {
        GeometryReader { geo in
            let isScrolled = geo.frame(in: .named(space)).minY < -4
            Color.clear
                .onAppear { changed(isScrolled) }
                .onChange(of: isScrolled) { _, new in changed(new) }
        }
    }
}

private struct PageHead: View {
    let title: String
    let head: PageStyle
    let trailing: AnyView?
    let onBack: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 12) {
                if head == .main { heading }
                if head == .sub {
                    RoundButton(symbol: "chevron.left", label: T("nav.back.label")) {
                        if let onBack { onBack() } else { dismiss() }
                    }
                    .accessibilityIdentifier("nav.back")
                }
                if head == .bare {
                    // Der Inhalt darf die ganze Zeile füllen (Monat und Knöpfe im Durchgang).
                    if let trailing { trailing.frame(maxWidth: .infinity, alignment: .trailing) }
                } else {
                    Spacer(minLength: 0)
                    if let trailing { trailing }
                }
            }
            .frame(minHeight: LStyle.headHeight(large: typeSize.isAccessibilitySize))
            if head == .sub { heading }
        }
    }

    private var heading: some View {
        Text(title).lFont(.title).foregroundStyle(LStyle.fg)
            .lineLimit(head == .main ? 1 : nil)
            .minimumScaleFactor(0.7)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Große Zahl der Seite: leicht, die Einheit halb so groß, „ca.“ klein davor.
struct BigNumber: View {
    let bytes: Int64
    var isEstimate = false
    var size: CGFloat = 76
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        let parts = bytes > 0 ? ByteFormat.parts(bytes) : (number: "0", unit: ByteFormat.parts(0).unit)
        // Die Zahl ist schon groß: Sie wächst nur bis 88 mit.
        let height = size * min(max(scale, 0.9), 1.16)
        HStack(alignment: .firstTextBaseline, spacing: height * 0.08) {
            if isEstimate { Text(T("size.circa")).font(.custom(LType.light, fixedSize: height * 0.36)) }
            Text(parts.number).font(.custom(LType.light, fixedSize: height)).tracking(-3)
            Text(parts.unit).font(.custom(LType.light, fixedSize: height * 0.5)).tracking(-0.5)
        }
        .foregroundStyle(LStyle.fg)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Fmt.size(ByteSum(bytes: bytes, isEstimate: isEstimate)))
    }
}

/// Zeile: Name links, Wert rechts, bei Bedarf ein Pfeil. Bei Bedienhilfen-Schrift steht der Wert darunter.
struct LineRow: View {
    let title: String
    var value: String? = nil
    var strongTitle = false
    var strongValue = false
    var mutedTitle = false
    var tint: Color? = nil
    var opens = false
    var isBusy = false
    var minHeight: CGFloat = 49
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 8) {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) { name; state }.padding(.vertical, 10)
                Spacer(minLength: 0)
            } else {
                name
                Spacer(minLength: 8)
                state.multilineTextAlignment(.trailing)
            }
            if isBusy { ProgressView().controlSize(.small) } else if opens { Chevron() }
        }
        .frame(minHeight: minHeight)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text(title).lFont(strongTitle ? .strong : .body).foregroundStyle(tint ?? (mutedTitle ? LStyle.mute : LStyle.fg))
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var state: some View {
        if let value {
            Text(value).lFont(strongValue ? .strong : .body).foregroundStyle(strongValue || mutedTitle ? LStyle.fg : LStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct Chevron: View {
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 13

    var body: some View {
        Image(systemName: "chevron.right").font(.system(size: min(size, 22), weight: .semibold)).foregroundStyle(LStyle.ring)
            .accessibilityHidden(true)
    }
}

/// Überschrift eines Abschnitts mit seinem Wert, bei Bedienhilfen-Schrift untereinander.
struct SectionHead: View {
    let title: String
    var value: String? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        layout {
            Text(title).lFont(.section).foregroundStyle(LStyle.fg).accessibilityAddTraits(.isHeader)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
            if let value { Text(value).lFont(.body).foregroundStyle(LStyle.mute) }
        }
    }
}

/// Erste Durchsicht läuft: Anteil als große Zahl, Balken, ein Satz.
struct ScanningBlock: View {
    @Environment(LibraryStore.self) private var store
    @State private var viewing: LibItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            state.accessibilityElement(children: .combine)
            if !store.finds.isEmpty { found(store.finds).padding(.top, 28) }
        }
        .mediaViewer($viewing)
    }

    private var state: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(Int((store.progress * 100).rounded()))").font(.custom(LType.light, fixedSize: 76)).tracking(-3)
                Text("%").font(.custom(LType.light, fixedSize: 38))
            }
            .foregroundStyle(LStyle.fg)
            .padding(.top, 10)
            ShareBar(fraction: store.progress).padding(.top, 12)
            Text(T("scan.running")).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 24)
            Text(T("scan.running.detail")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
        }
    }

    /// Erste Funde mit wachsender Summe. Nur wenige Vorschaubilder, damit auch eine große Mediathek flüssig bleibt.
    private func found(_ items: [LibItem]) -> some View {
        let title = T("scan.found", Fmt.size(items)) + ", " + TCount("series.count", items.count)
        return VStack(alignment: .leading, spacing: 8) {
            Text(title).lFont(.strong).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(Array(items.prefix(12))) { item in
                        Button { viewing = item } label: {
                            Tile(item: item)
                                .frame(width: 72, height: 72)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel([item.date.map { Fmt.day($0) }, Fmt.size(item)].compactMap { $0 }.joined(separator: ", "))
                        .accessibilityHint(T("viewer.open"))
                    }
                }
            }
            Hint(T("scan.found.hint"))
        }
        .accessibilityIdentifier("scan.found")
    }
}
