import SwiftUI
import PhotoCore

// Neue Gestaltung des Foto-Ergebnisses (`LookVariant.bold`): Das Foto führt über die ganze Breite, direkt darunter steht das Urteil.

/// Maße des Kopfes.
enum PlateSize {
    /// Sichtbare Höhe ohne Uhr und Home-Balken; darunter liegen iPhone SE und mini.
    static func isSmall(_ height: CGFloat) -> Bool { height > 0 && height < 740 }

    /// Unterkante des Fotos über dem Urteil, gerechnet von der Oberkante der Seite (`page` mit Statusleiste). Auf kleinen iPhones niedriger,
    /// damit Frage, Antworten und Hinweis im ersten Bild bleiben.
    static func photo(page: CGFloat, isSmall: Bool) -> CGFloat {
        let share: CGFloat = isSmall ? 0.3 : 0.345
        return min(320, max(200, page * share))
    }

    static func plate(_ height: CGFloat) -> CGFloat {
        guard height > 0 else { return 160 }
        if isSmall(height) { return height < 660 ? 112 : 128 }
        let grown: CGFloat = 168 + (height - 810) * 0.4
        return min(180, max(148, grown))
    }

    /// Weißer Rand um das Foto.
    static let ring: CGFloat = 5
    /// Abstand zwischen Bild und Text.
    static let gap: CGFloat = 14

    /// iPhones ohne Aussparung haben eine niedrige Statusleiste: Dort bleibt darunter Luft, sonst klebt der Kopf an der Uhr.
    static func air(_ safeTop: CGFloat) -> CGFloat { safeTop > 0 && safeTop < 30 ? 10 : 0 }
}

/// Kopf des Ergebnisses: das Foto über die ganze Breite bis an den oberen Rand, unten darauf der Name des Gerichts. Direkt darunter steht das Urteil.
struct PhotoHeader: View {
    let photo: UIImage?
    /// Unterkante des Fotos.
    let height: CGFloat
    /// Höhe der Statusleiste; 0 auf Seiten mit eigener Titelleiste.
    let clock: CGFloat
    /// Abstand ohne Foto: Dann stehen nur Name und Urteil da.
    let topInset: CGFloat
    let name: String
    /// Zweite Zeile („Beispiel“).
    var note: String = ""

    /// iPhones ohne Aussparung haben eine deckende Statusleiste: Dort beginnt das Foto darunter.
    private var start: CGFloat { clock < 30 ? clock : 0 }

    var body: some View {
        if let photo {
            picture(photo)
                .frame(height: max(height - start, 0))
                .padding(.top, start)
        } else {
            DishName(name: name, note: note, onPhoto: false)
                .padding(.horizontal, Pass.side)
                .padding(.top, topInset)
        }
    }

    private func picture(_ photo: UIImage) -> some View {
        Color.clear
            .overlay {
                Image(uiImage: photo).resizable().interpolation(.high).scaledToFill().accessibilityHidden(true)
            }
            .overlay(alignment: .top) { if start < clock { veil } }
            .overlay(alignment: .bottom) { label }
            .clipped()
            // Das gefüllte Bild ragt unsichtbar über seinen Rahmen und finge sonst Tipps daneben ab.
            .allowsHitTesting(false)
    }

    /// Uhr und Akku bleiben auch auf dunklen Fotos lesbar.
    private var veil: some View {
        LinearGradient(colors: [Pass.background.opacity(0.85), Pass.background.opacity(0)], startPoint: .top, endPoint: .bottom)
            .frame(height: clock + 16)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var label: some View {
        if !name.isEmpty || !note.isEmpty {
            DishName(name: name, note: note, onPhoto: true)
                .padding(.horizontal, Pass.side)
                .padding(.top, 44)
                .padding(.bottom, 12)
                .background {
                    LinearGradient(stops: [.init(color: Color.black.opacity(0), location: 0), .init(color: Color.black.opacity(0.62), location: 0.5),
                                           .init(color: Color.black.opacity(0.78), location: 1)], startPoint: .top, endPoint: .bottom)
                }
        }
    }
}

/// Kopf der Hilfe zu einem Foto ohne Urteil: das Foto klein als Teller, denn hier führen die Schritte zum nächsten.
struct PlateHeader: View {
    let photo: UIImage?
    /// Oberkante des Bildes.
    let top: CGFloat
    let plate: CGFloat

    var body: some View {
        PlatePhoto(image: photo, size: plate, ring: PlateSize.ring)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, Pass.side + PlateSize.ring)
            .padding(.trailing, Pass.side)
            .padding(.top, top)
            .padding(.bottom, PlateSize.gap)
    }
}

/// Name des Gerichts, so groß, dass kein Wort mitten im Wort umbricht. Lange Namen enden mit „…“, jede Zutat steht unten einzeln.
private struct DishName: View {
    let name: String
    let note: String
    /// Weiß auf dem Verlauf des Fotos, sonst in Tinte.
    let onPhoto: Bool

    var body: some View {
        ViewThatFits(in: .horizontal) {
            // Kurze Namen so groß wie die Frage darunter: Sie stehen als eigene Überschrift auf dem Foto.
            if name.count <= 24 {
                lines(22).frame(minWidth: widest(22), idealWidth: widest(22), maxWidth: .infinity, alignment: .leading)
            }
            lines(17).frame(minWidth: widest(17), idealWidth: widest(17), maxWidth: .infinity, alignment: .leading)
            lines(15).frame(minWidth: widest(15), idealWidth: widest(15), maxWidth: .infinity, alignment: .leading)
            lines(12).frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func lines(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            if !name.isEmpty {
                Text(name).font(Pass.body(size, bold: true)).foregroundStyle(onPhoto ? Color.white : Pass.ink).lineLimit(onPhoto ? 2 : 3)
            }
            if !note.isEmpty {
                Text(note).font(Pass.body(Self.noteSize(size))).foregroundStyle(onPhoto ? Color.white : Pass.mute)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private static func noteSize(_ size: CGFloat) -> CGFloat { size > 17 ? 17 : size }

    /// Das längste Wort mit etwas Luft; nach einem Bindestrich darf die Zeile enden.
    private func widest(_ size: CGFloat) -> CGFloat {
        let bold: CGFloat = Self.longest(name, TextMass.scaled(size), .semibold)
        let plain: CGFloat = Self.longest(note, TextMass.scaled(Self.noteSize(size)), .regular)
        return ceil(max(bold, plain) * 1.06)
    }

    private static func longest(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight) -> CGFloat {
        let words: [String] = text.replacingOccurrences(of: "-", with: "- ").split(separator: " ").map(String.init)
        return words.map { TextMass.width($0, size, weight) }.max() ?? 0
    }
}

/// Das Urteil so groß, wie es in eine Zeile passt; sonst in der kleinsten Größe über mehrere Zeilen.
struct BigVerdict: View {
    let text: String
    /// Von groß nach klein.
    let sizes: [CGFloat]
    /// Farbe des Urteils; Zeichen und Worte darunter sagen dasselbe.
    var color: Color = Pass.ink

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(sizes, id: \.self) { size in
                Text(text).font(Pass.head(size, relativeTo: .largeTitle)).lineLimit(1)
            }
            Text(text).font(Pass.head(sizes.last ?? 36, relativeTo: .largeTitle)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(color)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Der Hinweis zu jedem Ergebnis: kurz und immer zu sehen, der volle Wortlaut einen Tipp entfernt.
struct EstimateNotice: View {
    let analysis: FoodCheckAnalysis
    let verdict: Verdict
    @State private var showsAll = false

    /// Der volle Wortlaut mit allen Grenzen, der Erkennung und den ganzen Quellen.
    static func full(_ analysis: FoodCheckAnalysis, verdict: Verdict) -> String {
        let limit: String = verdict == .ok ? T("result.note.limit") + " " : ""
        let confidence: String = T("confidence.\(analysis.shownConfidence)")
        let sources: [String] = FittingCondition.sources(analysis).map { T("result.from.table", $0) + "." }
        return (["\(limit)\(T("result.note.all")) \(confidence)."] + sources).joined(separator: "\n\n")
    }

    var body: some View {
        let more: Text = Text(verbatim: T("common.more")).fontWeight(.semibold).underline()
        let words: Text = Text(verbatim: T("result.note.short") + " ") + more
        Button { showsAll = true } label: {
            words.font(Pass.body(13, relativeTo: .footnote)).foregroundStyle(Pass.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("result.notice")
        .sheet(isPresented: $showsAll) { EstimateSheet(text: Self.full(analysis, verdict: verdict)) }
    }
}

private struct EstimateSheet: View {
    @Environment(\.dismiss) private var dismiss
    let text: String

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(text).font(Pass.body(17)).foregroundStyle(Pass.ink).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Pass.side)
            }
            .passBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
        .tint(Pass.ink)
        .presentationDetents([.medium, .large])
    }
}

/// Kein Urteil möglich: erst die sichere Antwort, dann drei Schritte zum besseren Foto.
struct UnreadableHelp: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: UIImage?
    /// Was der Dienst zum Foto sagt; oft leer.
    let note: String
    let isFood: Bool
    let topInset: CGFloat
    let plate: CGFloat
    let isSmall: Bool

    static let steps = ["scan.tip.1", "scan.tip.2", "scan.tip.3"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if typeSize.isAccessibilitySize {
                Color.clear.frame(height: topInset + 8)
            } else {
                PlateHeader(photo: photo, top: topInset, plate: plate)
            }
            VStack(alignment: .leading, spacing: isSmall ? 10 : 14) {
                Text(T("result.unusable.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                    .accessibilityAddTraits(.isHeader)
                if isFood { Text(T("todo.ask")).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink) }
                if !note.isEmpty { Text(note).font(Pass.body(16)).foregroundStyle(Pass.ink) }
                Text(T("result.unusable.steps")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
                ForEach(Array(Self.steps.enumerated()), id: \.offset) { index, key in
                    step(index + 1, T(key))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Pass.side)
            .padding(.top, isSmall ? 4 : 10)
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(Pass.capped(15, bold: true, upTo: .accessibilityMedium)).foregroundStyle(Pass.onButton)
                .padding(5)
                .frame(minWidth: 28, minHeight: 28)
                .background(Pass.button, in: Circle())
            Text(text).font(Pass.body(17)).foregroundStyle(Pass.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
