import SwiftUI
import PhotoCore

/// Eine der zwei Aufnahmen bei „Ist das zweimal dieselbe Sache?“.
struct TwinSide {
    let data: Data?
    let piece: Furniture
    let color: PieceColor
    /// „Neues Foto“, „Schon in der Liste“ oder „Foto 2“.
    let title: String
}

/// Alles, was die Seite zu einer Frage zeigt.
struct TwinCase {
    /// Platz der Sache in der Auswertung, ab 0.
    let index: Int
    let sides: [TwinSide]
    /// Der gemeinsame Name; heißen beide verschieden, je eine Zeile mit der Aufnahme davor.
    let names: [String]
    let value: String
    let yes: String
    let no: String
    /// Was nach der Antwort kommt.
    let next: String

    /// „Danach: 7 Sachen auswählen“, bei mehreren offenen Fragen „Danach noch 2 Fragen“.
    static func next(open: Int, items: Int) -> String {
        open > 1 ? T("twin.then.ask", open - 1) : T("twin.then", items)
    }
}

/// Vor der Liste nur diese eine Entscheidung (neue Gestaltung): die Frage groß, darunter beide Aufnahmen über die ganze Breite, die Antworten
/// fest im Daumenbereich. Bei größter Schrift rollt alles zusammen.
struct TwinQuestionPage<RoomMenu: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    let twin: TwinCase
    let isDemo: Bool
    let roomMenu: RoomMenu
    let onAnswer: (Bool) -> Void
    /// Nimmt die vorige Antwort zurück; nil, solange es keine gibt.
    let onUndo: (() -> Void)?
    let onClose: () -> Void

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            ScrollView { page(geo.size) }
                .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !big {
                answers
                    .padding(.top, 8)
                    .padding(.bottom, 10)
                    .background(Tone.page)
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            roomMenu
            Spacer(minLength: 0)
            RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
                .accessibilityIdentifier("result.close")
        }
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 4)
        .background(Tone.page)
    }

    private func page(_ size: CGSize) -> some View {
        TwinStack(fold: big ? nil : size.height) {
            head
            ForEach(twin.sides.indices, id: \.self) { number in
                picture(twin.sides[number], isFirst: number == 0)
                    .layoutValue(key: TwinPhotoKey.self, value: true)
            }
            names
            if big { answers.padding(.bottom, 20) }
        }
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("twin.ask.twice")).font(.title.weight(.semibold)).foregroundStyle(Tone.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("twin.question")
            // In sehr großer Schrift verdeckte das Schild das Foto.
            if isDemo, big { Text(T("result.demo")).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink) }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 10)
        .padding(.bottom, 14)
    }

    private func picture(_ side: TwinSide, isFirst: Bool) -> some View {
        TwinPicture(side: side)
            .overlay(alignment: .bottomLeading) { tag(side.title).padding(12) }
            .overlay(alignment: .topTrailing) {
                if isDemo, isFirst, !big { tag(T("result.demo")).padding(12) }
            }
            .accessibilityElement(children: .combine)
    }

    private func tag(_ text: String) -> some View {
        Text(text).font(.footnote.weight(.semibold)).foregroundStyle(Tone.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Tone.page, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var names: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(twin.names.indices, id: \.self) { number in
                Text(twin.names[number]).font(nameFont).foregroundStyle(Tone.ink)
            }
            Text(twin.value).font(.subheadline).foregroundStyle(Tone.mute)
        }
        .multilineTextAlignment(.leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, PageGrid.side)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .accessibilityElement(children: .combine)
    }

    private var nameFont: Font { twin.names.count > 1 ? Font.subheadline : Font.body.weight(.semibold) }

    // MARK: Antworten

    private var answers: some View {
        let layout = big ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        return VStack(spacing: 4) {
            layout {
                answer(twin.yes, isSame: true).accessibilityIdentifier("twin.same.\(twin.index + 1)")
                answer(twin.no, isSame: false).accessibilityIdentifier("twin.extra.\(twin.index + 1)")
            }
            .fixedSize(horizontal: false, vertical: true)
            after
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, PageGrid.side)
    }

    /// Beide Antworten sind gleichwertig und sehen gleich aus.
    private func answer(_ text: String, isSame: Bool) -> some View {
        Button { onAnswer(isSame) } label: {
            Text(text).font(.body.weight(.semibold)).foregroundStyle(Tone.onLine)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 54, maxHeight: .infinity)
                .background(Tone.line, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
    }

    @ViewBuilder private var after: some View {
        if let onUndo {
            let layout = big ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                nextText
                if !big { Spacer(minLength: 0) }
                Button(action: onUndo) {
                    Text(T("common.undo")).font(.subheadline.weight(.semibold)).foregroundStyle(Tone.line)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressDim())
                .accessibilityIdentifier("twin.undo")
            }
        } else {
            nextText.frame(maxWidth: .infinity, minHeight: 32)
        }
    }

    private var nextText: some View {
        Text(twin.next).font(.subheadline).foregroundStyle(Tone.mute)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("twin.next")
    }
}

/// Eine Aufnahme, so groß wie ihr Platz. Ohne Foto steht dort das Bild aus dem Modell.
struct TwinPicture: View {
    let side: TwinSide

    /// Ganze Seitenbreite in voller Schärfe.
    private static let pixels = 1_300

    var body: some View {
        Tone.soft
            .overlay { picture }
            .clipped()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var picture: some View {
        if let data = side.data, let image = Thumbs.image(data, maxPixel: Self.pixels) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            GeometryReader { proxy in
                ItemThumb(data: nil, piece: side.piece, color: side.color, size: proxy.size.height)
                    .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
    }
}

struct TwinPhotoKey: LayoutValueKey {
    static let defaultValue = false
}

/// Höhe der zwei Aufnahmen: Was Frage und Name übrig lassen, teilen sie sich, damit alles ins erste Bild passt.
enum TwinFold {
    /// Zwischen den beiden Aufnahmen.
    static let gap: CGFloat = 3

    static func photo(room: CGFloat, fixed: CGFloat, count: Int, width: CGFloat) -> CGFloat {
        guard count > 0 else { return 0 }
        let free: CGFloat = room - fixed - gap * CGFloat(count - 1)
        let most: CGFloat = count == 1 ? width * 0.8 : width * 0.64
        return min(max(free / CGFloat(count), width * 0.36), most)
    }
}

/// Frage, Aufnahmen und Name untereinander.
struct TwinStack: Layout {
    /// Höhe des ersten Bildes; nil = die Seite rollt, die Aufnahmen sind halb so hoch wie breit.
    var fold: CGFloat?

    private func heights(_ subviews: Subviews, width: CGFloat) -> [CGFloat] {
        var out: [CGFloat] = []
        var fixed: CGFloat = 0
        var count = 0
        for subview in subviews {
            if subview[TwinPhotoKey.self] {
                count += 1
                out.append(0)
            } else {
                let height: CGFloat = subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
                fixed += height
                out.append(height)
            }
        }
        var photo: CGFloat = width * 0.5
        if let fold { photo = TwinFold.photo(room: fold, fixed: fixed, count: count, width: width) }
        for (index, subview) in subviews.enumerated() where subview[TwinPhotoKey.self] { out[index] = photo }
        return out
    }

    /// Abstand nur zwischen zwei Aufnahmen.
    private func space(after index: Int, _ subviews: Subviews) -> CGFloat {
        guard index + 1 < subviews.count else { return 0 }
        let isBetween: Bool = subviews[index][TwinPhotoKey.self] && subviews[index + 1][TwinPhotoKey.self]
        return isBetween ? TwinFold.gap : 0
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.replacingUnspecifiedDimensions().width
        var total: CGFloat = 0
        for (index, height) in heights(subviews, width: width).enumerated() { total += height + space(after: index, subviews) }
        return CGSize(width: width, height: total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y: CGFloat = bounds.minY
        for (index, height) in heights(subviews, width: bounds.width).enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX, y: y), anchor: .topLeading,
                                  proposal: ProposedViewSize(width: bounds.width, height: height))
            y += height + space(after: index, subviews)
        }
    }
}
