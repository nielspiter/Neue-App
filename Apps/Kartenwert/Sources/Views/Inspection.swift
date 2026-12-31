import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Das Zeichen dieser App: an jeder Seite der Karte ein kurzer Strich, dahinter die Zahl, wie der Rand verteilt ist
/// (links 56, rechts 44). Beides gibt es nur, wenn der Nutzer selbst gemessen hat.
struct EdgeMeasure<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var guides: CenteringGuides?
    @ViewBuilder let content: Content
    @State private var showsNumbers = true

    var body: some View {
        content
            .overlay(alignment: .leading) {
                HStack(spacing: 4) { number(.left, 0); tick(isUpright: false) }
                    .fixedSize()
                    .alignmentGuide(.leading) { $0[.trailing] + 4 }
            }
            .overlay(alignment: .trailing) {
                HStack(spacing: 4) { tick(isUpright: false); number(.right, 1) }
                    .fixedSize()
                    .alignmentGuide(.trailing) { $0[.leading] - 4 }
            }
            .overlay(alignment: .top) {
                VStack(spacing: 2) { number(.top, 2); tick(isUpright: true) }
                    .fixedSize()
                    .alignmentGuide(.top) { $0[.bottom] + 4 }
            }
            .overlay(alignment: .bottom) {
                VStack(spacing: 2) { tick(isUpright: true); number(.bottom, 3) }
                    .fixedSize()
                    .alignmentGuide(.bottom) { $0[.top] - 4 }
            }
            .accessibilityElement(children: .combine)
            .accessibilityValue(guides.map { T("center.result", CenteringGuides.text($0.horizontal), CenteringGuides.text($0.vertical)) } ?? "")
            .onChange(of: guides) { old, new in
                // Frisch gemessen: Die Zahlen erscheinen nacheinander.
                guard old == nil, new != nil, !reduceMotion else { return }
                showsNumbers = false
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 350_000_000)
                    showsNumbers = true
                }
            }
    }

    @ViewBuilder
    private func tick(isUpright: Bool) -> some View {
        if guides != nil {
            Capsule().fill(KWStyle.ac).frame(width: isUpright ? 2 : 8, height: isUpright ? 8 : 2)
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private func number(_ side: CenteringGuides.Side, _ index: Int) -> some View {
        if let guides {
            Text(verbatim: "\(guides.value(side))")
                .font(.system(size: 13, weight: .medium)).monospacedDigit()
                .foregroundStyle(KWStyle.ac)
                .opacity(showsNumbers ? 1 : 0)
                .animation(showsNumbers ? .easeOut(duration: 0.2).delay(Double(index) * 0.08) : nil, value: showsNumbers)
                .accessibilityHidden(true)
        }
    }
}

/// Vier Prüfpunkte nebeneinander; in sehr großer Schrift als Zeilen. Ohne `onTap` nur zum Ansehen.
struct InspectionScores: View {
    @Environment(\.kwOnColor) private var isOnColor
    @Environment(\.dynamicTypeSize) private var typeSize
    let condition: CardCondition
    let guides: CenteringGuides?
    var selection: InspectionPart?
    /// Spalten linksbündig wie der Text darüber, mit gleichen Lücken: Die erste beginnt am linken, die letzte endet am rechten Rand.
    var isSpread = false
    /// Alle vier Noten klein in einer Zeile: „Zentrierung 8/10  Ecken 8  Kanten 9  Oberfläche 9“.
    var isCompact = false
    var onTap: ((InspectionPart) -> Void)?

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 0) {
                ForEach(InspectionPart.allCases) { part in
                    button(part) {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(part.title)
                                .font(KWStyle.body(17))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                            Spacer(minLength: 0)
                            VStack(alignment: .trailing, spacing: 0) {
                                Text(T("cond.score", part.score(condition))).font(KWStyle.figure(17, relativeTo: .body))
                                    .lineLimit(1).minimumScaleFactor(0.6)
                                if let ratio = Self.ratio(part, guides) {
                                    Text(ratio).font(KWStyle.body(15, relativeTo: .subheadline)).monospacedDigit().foregroundStyle(KWStyle.quiet(isOnColor))
                                }
                            }
                            .layoutPriority(1)
                        }
                        .fontWeight(selection == part ? .semibold : nil)
                        .foregroundStyle(KWStyle.fg)
                        .frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
                    }
                    KWHairline()
                }
            }
        } else if isCompact {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                ForEach(InspectionPart.allCases) { part in
                    if part != InspectionPart.allCases.first { Spacer(minLength: 6) }
                    button(part) { small(part) }
                }
            }
        } else {
            HStack(alignment: .top, spacing: 0) {
                ForEach(InspectionPart.allCases) { part in
                    if isSpread, part != InspectionPart.allCases.first { Spacer(minLength: 8) }
                    // Erst die Spalten in voller Breite, der Rest verteilt sich auf die Lücken.
                    button(part) { tab(part) }.layoutPriority(1)
                }
            }
            .padding(.horizontal, isSpread ? 0 : -6)
        }
    }

    /// Name leise, Note kräftig; wovon sie zählt, steht nur bei der ersten.
    private func small(_ part: InspectionPart) -> some View {
        let isFirst = part == InspectionPart.allCases.first
        let quiet = KWStyle.quiet(isOnColor)
        let name = Text(part.title + "\u{00A0}").foregroundColor(quiet)
        let mark = Text(verbatim: "\(part.score(condition))").fontWeight(.semibold).foregroundColor(KWStyle.fg)
        let scale = Text(verbatim: isFirst ? "/10" : "").foregroundColor(quiet)
        return (name + mark + scale)
            .font(KWStyle.body(13, relativeTo: .footnote))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(minWidth: 44, minHeight: 44, alignment: isFirst ? .leading : .center)
    }

    private func tab(_ part: InspectionPart) -> some View {
        let isOn = selection == part
        return VStack(alignment: isSpread ? .leading : .center, spacing: 0) {
            score(part.score(condition), isOn: isOn)
            Text(part.title)
                .font(KWStyle.body(13, weight: isOn ? .semibold : .regular, relativeTo: .footnote))
                .foregroundStyle(isOn ? KWStyle.fg : KWStyle.quiet(isOnColor))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if let ratio = Self.ratio(part, guides) {
                Text(ratio).font(.system(size: 13, weight: .medium)).monospacedDigit().foregroundStyle(KWStyle.quiet(isOnColor)).padding(.top, 1)
            }
        }
        .padding(.horizontal, isSpread ? 0 : 2)
        .padding(.top, 2)
        .padding(.bottom, 11)
        .frame(minWidth: 44, maxWidth: isSpread ? nil : .infinity, minHeight: 62, alignment: isSpread ? .topLeading : .top)
        .overlay(alignment: .bottom) {
            if isOn { Capsule().fill(KWStyle.fg).frame(width: 28, height: 2.5).padding(.bottom, 2) }
        }
    }

    /// Die Note groß, „von 10“ klein daneben; ist die Spalte zu schmal, „8/10“.
    private func score(_ value: Int, isOn: Bool) -> some View {
        let words = Self.scoreWords()
        let number = Text(verbatim: "\(value)").font(KWStyle.figure(24, relativeTo: .title2)).fontWeight(isOn ? .semibold : .regular)
            .foregroundColor(KWStyle.fg)
        func quiet(_ text: String) -> Text { Text(verbatim: text).font(KWStyle.body(13, relativeTo: .footnote)).foregroundColor(KWStyle.quiet(isOnColor)) }
        return ViewThatFits(in: .horizontal) {
            (quiet(words.before) + number + quiet(words.after)).fixedSize()
            (number + quiet("/10")).lineLimit(1).minimumScaleFactor(0.6)
        }
    }

    /// Was in „%d von 10“ vor und nach der Zahl steht.
    static func scoreWords() -> (before: String, after: String) {
        let parts = T("cond.score").components(separatedBy: "%d")
        return (parts.first ?? "", parts.count > 1 ? parts[1] : "")
    }

    /// Selbst gemessenes Verhältnis unter der Note der Zentrierung („56:44“). Groß steht überall die Note, bis 10.
    static func ratio(_ part: InspectionPart, _ guides: CenteringGuides?) -> String? {
        part == .centering ? guides.map { CenteringGuides.text($0.worst) } : nil
    }

    @ViewBuilder
    private func button<Label: View>(_ part: InspectionPart, @ViewBuilder label: () -> Label) -> some View {
        let spoken = [T("cond.score", part.score(condition)), Self.ratio(part, guides) ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
        if let onTap {
            Button {
                Haptics.tick()
                onTap(part)
            } label: { label().contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityLabel(part.title)
                .accessibilityValue(spoken)
                .accessibilityAddTraits(selection == part ? .isSelected : [])
        } else {
            label()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(part.title)
                .accessibilityValue(spoken)
        }
    }
}

/// Die vier Noten mit Überschrift „Vom Foto geschätzt“, wo oben der eigene Zustand des Nutzers steht.
struct PhotoScores: View {
    let condition: CardCondition
    let guides: CenteringGuides?
    let onTap: (InspectionPart) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            KWSectionTitle(T("cond.byPhoto"))
            InspectionScores(condition: condition, guides: guides, onTap: onTap)
        }
    }
}

/// Zustand in Worten, gefundene Spuren und woher das Urteil kommt.
struct ConditionNotes: View {
    @Environment(\.kwOnColor) private var isOnColor
    let condition: CardCondition

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("grade.\(condition.safeGrade).help"))
            ForEach(Array(condition.shownFlaws.enumerated()), id: \.offset) { _, flaw in
                Text(ConditionText.sentence(flaw)).foregroundStyle(KWStyle.fg)
            }
            Text(T("cond.photoNote"))
        }
        .font(KWStyle.body(15, relativeTo: .subheadline))
        .foregroundStyle(KWStyle.quiet(isOnColor))
        .fixedSize(horizontal: false, vertical: true)
    }
}

enum ConditionText {
    /// Befund als Überschrift: großer Anfang, kein Punkt am Ende.
    static func headline(_ text: String) -> String {
        let full = sentence(text)
        return full.hasSuffix(".") && !full.hasSuffix("..") ? String(full.dropLast()) : full
    }

    /// Freier Satz mit Punkt am Ende und großem Anfang.
    static func sentence(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let last = trimmed.last else { return "" }
        let capital = trimmed.prefix(1).uppercased() + trimmed.dropFirst()
        return ".!?…".contains(last) ? capital : capital + "."
    }
}

/// Die Karte unter der Lupe: oben der Zustand (hier änderbar) und die vier Prüfpunkte als Reiter, darunter das eigene Foto ganz nah und
/// was darauf zu sehen ist.
struct InspectionPage<Tools: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Foto der Karte; `nil` = keins gespeichert.
    let image: UIImage?
    let name: String
    /// Die Karte ist sauber ausgeschnitten. Nur dann stimmen Nahansicht und Messung.
    let isCut: Bool
    /// Vier Eckausschnitte mit Tisch; leer = Ausschnitte aus dem Kartenfoto.
    let corners: [UIImage]
    let condition: CardCondition
    let guides: CenteringGuides?
    @State var part: InspectionPart
    let onMeasure: (CenteringGuides) -> Void
    /// Angaben der Karte und was mit geänderten geschieht. Das Blatt gehört zu dieser Seite, sie bleibt dabei offen.
    let analysis: CardAnalysis
    let onEdit: (CardAnalysis) -> Void
    @ViewBuilder var tools: Tools

    @State private var showMeasure = false
    @State private var showEdit = false
    @State private var isRolled = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                verdict.padding(.bottom, 14)
                // In großer Schrift vor den Prüfpunkten das Bild; sie folgen als Zeilen.
                if !typeSize.isAccessibilitySize { scores.padding(.bottom, 14) }
                picture.frame(maxWidth: .infinity)
                caption.padding(.top, 20)
                if typeSize.isAccessibilitySize { scores.padding(.top, 20) }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.top, 8)
            .padding(.bottom, 32)
            .kwRolled($isRolled)
        }
        .kwRollSpace()
        .kwScreen(isRolled: isRolled)
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if Tools.self != EmptyView.self { ToolbarItemGroup(placement: .topBarTrailing) { tools } }
        }
        .onAppear {
            if ScreenshotSupport.showsMeasure { showMeasure = true }
            if ScreenshotSupport.showsGrades { showEdit = true }
        }
        .fullScreenCover(isPresented: $showMeasure) {
            if let image { CenteringSheet(image: image, guides: guides ?? .start, onSave: onMeasure) }
        }
        // Ganze Seite statt Blatt: Über einem Blatt sähe man Reste der verdeckten Knöpfe.
        .fullScreenCover(isPresented: $showEdit) {
            // Hier geht es nur um den Zustand; die übrigen Angaben ändert das Menü der Karte.
            GradeSheet(grade: condition.safeGrade, corner: ownCorner) { onEdit(analysis.with(facts: analysis.card, grade: $0)) }
        }
    }

    /// Zustand insgesamt, wer ihn bestimmt hat, und der Weg, ihn zu ändern.
    private var verdict: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 12))
        let line = T("result.conditionLine", condition.word), origin = ConditionRow.origin(condition)
        return layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(line).font(.system(size: KWStyle.fitted(line, size: KWStyle.scaled(22, .title2), width: KWStyle.narrowest), weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text(origin).font(KWStyle.body(15, relativeTo: .subheadline, fitting: origin)).foregroundStyle(KWStyle.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(T("fix.short")) { showEdit = true }
                .buttonStyle(.kwPill)
                .fixedSize()
                .accessibilityLabel(T("fix.short") + ", " + line)
        }
    }

    private var scores: some View {
        InspectionScores(condition: condition, guides: guides, selection: part) { tapped in
            withAnimation(.easeOut(duration: 0.2)) { part = tapped }
        }
    }

    private var cornerImages: [UIImage] { corners.count == 4 ? corners : image?.cgImage.map { CardCutout.corners($0) } ?? [] }

    /// Die auffälligste Ecke des eigenen Fotos zum Vergleichen mit den Beispielen.
    private var ownCorner: GradePage.Corner? {
        guard isCut else { return nil }
        let images = cornerImages, index = CornerPick.first(images)
        return images.indices.contains(index) ? GradePage.Corner(image: images[index], index: index) : nil
    }

    @ViewBuilder
    private var picture: some View {
        switch part {
        case .corners where isCut && image != nil:
            CornerLoupe(images: cornerImages)
        case .edges where isCut && image != nil:
            if let image { EdgeStrips(image: image) }
        case .centering:
            EdgeMeasure(guides: guides) { CardFace(image: image, name: name, width: typeSize.isAccessibilitySize ? 170 : 230) }
                .padding(.vertical, 32)
        default:
            KWZoom { CardFace(image: image, name: name, width: 270) }
                .clipShape(RoundedRectangle(cornerRadius: 13.5, style: .continuous))
        }
    }

    /// Der Befund als Satz; gehört keiner zu diesem Prüfpunkt, die Note. Darunter, was der Zustand heißt.
    private var caption: some View {
        let flaws = part == InspectionPart.weakest(condition) ? condition.shownFlaws.map(ConditionText.headline).filter { !$0.isEmpty } : []
        let title = flaws.first ?? T("inspect.score", part.title, part.score(condition))
        return VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title))
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(flaws.dropFirst().enumerated()), id: \.offset) { _, flaw in
                Text(flaw).font(KWStyle.body(15, relativeTo: .subheadline, fitting: flaw))
            }
            quiet(T("grade.\(condition.safeGrade).help"))
            if let hint { quiet(hint) }
            if part == .centering, isCut, image != nil {
                Button(guides == nil ? T("center.measure") : T("center.again")) { showMeasure = true }
                    .buttonStyle(.kwLink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline, fitting: text)).foregroundStyle(KWStyle.mute)
    }

    private var hint: String? {
        if part != .surface, !isCut { return T("inspect.notCut") }
        switch part {
        case .centering:
            guard let guides else { return T("center.none") }
            return T("center.result", CenteringGuides.text(guides.horizontal), CenteringGuides.text(guides.vertical))
        case .corners: return nil
        case .edges: return T("inspect.edges") + " " + T("inspect.tap")
        case .surface: return T("inspect.surface") + " " + T("inspect.tap")
        }
    }
}

/// Eine Ecke des eigenen Fotos groß, darunter alle vier zum Antippen. Los geht es mit der auffälligsten; dort liegt
/// ein Kreis um die hellste Stelle.
struct CornerLoupe: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let images: [UIImage]
    @State private var selected: Int?
    @State private var isZoomed = false

    private static let keys = ["inspect.corner.tl", "inspect.corner.tr", "inspect.corner.bl", "inspect.corner.br"]

    var body: some View {
        if images.count == 4 {
            let finding = CornerPick.finding(images)
            let current = selected ?? finding?.index ?? 0
            let spot = finding.flatMap { $0.index == current ? $0.spot : nil }
            VStack(spacing: 14) {
                KWZoom(isZoomed: $isZoomed) { crop(current, zoom: 1) }
                    .id(current)
                    .aspectRatio(353.0 / 360, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay {
                        if let spot, !isZoomed { pointer(to: spot, corner: current) }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T(Self.keys[current]))
                    .accessibilityValue(spot == nil ? "" : T("inspect.spot"))
                    .accessibilityAddTraits(.isImage)
                HStack(spacing: 11) {
                    ForEach(0..<4, id: \.self) { index in thumb(index, isOn: index == current) }
                }
            }
            .frame(maxWidth: 420)
        }
    }

    /// Weißer Kreis um die helle Stelle, mit dunklem Saum, damit er auf hellen und dunklen Karten zu sehen ist.
    private func pointer(to spot: UnitPoint, corner: Int) -> some View {
        GeometryReader { proxy in
            Circle().strokeBorder(.white, lineWidth: 2.5)
                .frame(width: 84, height: 84)
                .background { Circle().strokeBorder(.black.opacity(0.35), lineWidth: 1).padding(-1) }
                .overlay { Circle().strokeBorder(.black.opacity(0.35), lineWidth: 1).padding(2.5) }
                .position(Self.place(spot, corner: corner, image: images[corner].size, frame: proxy.size))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Wo eine Stelle des Fotos im Rahmen liegt: Das Foto füllt den Rahmen und liegt an seiner Kartenecke an.
    static func place(_ spot: UnitPoint, corner: Int, image: CGSize, frame: CGSize) -> CGPoint {
        let ratio = image.width / max(image.height, 1)
        let width = max(frame.width, frame.height * ratio), height = width / max(ratio, 0.01)
        return CGPoint(x: corner % 2 == 0 ? spot.x * width : frame.width - (1 - spot.x) * width,
                       y: corner < 2 ? spot.y * height : frame.height - (1 - spot.y) * height)
    }

    private func thumb(_ index: Int, isOn: Bool) -> some View {
        Button {
            Haptics.tick()
            isZoomed = false
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15)) { selected = index }
        } label: {
            // Gewählt: schwarzer Rahmen mit weißer Fuge.
            crop(index, zoom: 1.4)
                .clipShape(RoundedRectangle(cornerRadius: isOn ? 10 : 14, style: .continuous))
                .padding(isOn ? 4 : 0)
                .frame(maxWidth: .infinity)
                .frame(height: 62)
                .kwPicked(isOn, radius: 14)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(Self.keys[index]))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func crop(_ index: Int, zoom: CGFloat) -> some View { CornerCrop(image: images[index], corner: index, zoom: zoom) }
}

/// Foto einer Kartenecke: füllt die Fläche und bleibt an der Ecke angelegt (0 oben links, 1 oben rechts, 2 unten links, 3 unten rechts).
struct CornerCrop: View {
    let image: UIImage
    let corner: Int
    var zoom: CGFloat = 1

    private static let places: [Alignment] = [.topLeading, .topTrailing, .bottomLeading, .bottomTrailing]

    var body: some View {
        Color.clear.overlay {
            GeometryReader { proxy in
                let ratio = image.size.width / max(image.size.height, 1)
                let width = max(proxy.size.width, proxy.size.height * ratio) * zoom
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: width, height: width / max(ratio, 0.01))
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: Self.places[min(max(corner, 0), 3)])
            }
        }
    }
}

/// Die vier Kanten des Fotos als lange Streifen, linke und rechte liegen quer.
struct EdgeStrips: View {
    let image: UIImage

    var body: some View {
        let strips = Self.strips(image)
        VStack(alignment: .leading, spacing: 14) {
            ForEach(strips) { strip in
                VStack(alignment: .leading, spacing: 5) {
                    Text(T("inspect.edge.\(strip.id)"))
                        .font(KWStyle.body(13, relativeTo: .footnote))
                        .foregroundStyle(KWStyle.mute)
                    KWZoom { Image(uiImage: strip.image).resizable().interpolation(.high).scaledToFit() }
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: 420)
    }

    struct Strip: Identifiable {
        let id: String
        let image: UIImage
    }

    /// Schneidet je Seite einen Streifen von 13 % der Kartenbreite aus.
    static func strips(_ image: UIImage) -> [Strip] {
        guard let source = image.cgImage else { return [] }
        let width = CGFloat(source.width), height = CGFloat(source.height)
        let depth = (width * 0.13).rounded()
        let areas: [(String, CGRect, UIImage.Orientation)] = [
            ("top", CGRect(x: 0, y: 0, width: width, height: depth), .up),
            ("bottom", CGRect(x: 0, y: height - depth, width: width, height: depth), .up),
            ("left", CGRect(x: 0, y: 0, width: depth, height: height), .right),
            ("right", CGRect(x: width - depth, y: 0, width: depth, height: height), .left)
        ]
        return areas.compactMap { name, area, orientation in
            source.cropping(to: area).map { Strip(id: name, image: UIImage(cgImage: $0, scale: 1, orientation: orientation)) }
        }
    }
}

/// Zentrierung selbst messen: vier Linien auf den inneren Rand ziehen. Der Rand ist getönt, die Zahlen laufen mit; beim Ziehen zeigt
/// eine Lupe mitten auf der Karte, wo die Linie liegt. Darunter in Worten, welcher Rand breiter ist.
struct CenteringSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.displayScale) private var displayScale
    let image: UIImage
    let onSave: (CenteringGuides) -> Void
    /// Stand beim Öffnen; weicht er ab, fragt das Schließen nach.
    private let start: CenteringGuides
    @State private var guides: CenteringGuides
    @State private var dragStart: Double?
    @State private var dragged: CenteringGuides.Side?

    init(image: UIImage, guides: CenteringGuides, onSave: @escaping (CenteringGuides) -> Void) {
        self.image = image
        self.onSave = onSave
        start = guides
        _guides = State(initialValue: guides)
    }

    var body: some View {
        NavigationStack {
            KWPage(top: 0) {
                KWFirstScreen(sizes: typeSize.isAccessibilitySize ? [200] : [290, 278, 266, 254, 242, 230, 210, 190, 170]) { width in
                    board(width: width)
                        .padding(.vertical, 50)
                        .frame(maxWidth: .infinity)
                    explanation
                }
            } dock: {
                Button(T("common.save")) {
                    Haptics.success()
                    onSave(guides)
                    dismiss()
                }
                .buttonStyle(.kwFilled)
            }
            // Beim Ziehen einer Linie soll die Seite nicht mitrollen.
            .scrollDisabled(dragStart != nil)
            .navigationTitle(T("center.measure"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    DraftCancel(hasChanges: guides != start, isCross: true) { dismiss() }
                }
            }
        }
        .onChange(of: guides.horizontal) { _, share in celebrate(share) }
        .onChange(of: guides.vertical) { _, share in celebrate(share) }
    }

    @ViewBuilder
    private var explanation: some View {
        let isLarge = typeSize.isAccessibilitySize
        VStack(spacing: 2) {
            // Immer gleich hoch, damit die Karte beim Ziehen ihre Größe behält.
            ForEach(guides.widerKeys, id: \.self) { Text(T($0)).lineLimit(isLarge ? nil : 1).minimumScaleFactor(0.6) }
        }
        .font(KWStyle.body(17, weight: .medium))
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        Text(T("center.help"))
            .font(KWStyle.body(15, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.mute)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
    }

    /// Genau mittig fühlt man.
    private func celebrate(_ share: Int) {
        if share == 50, dragStart != nil { Haptics.success() }
    }

    private func board(width: CGFloat) -> some View {
        let size = CGSize(width: width, height: (width / cardAspect).rounded())
        return CardFace(image: image, name: T("choose.photo"), width: width)
            .overlay { tint(size) }
            .clipShape(RoundedRectangle(cornerRadius: width * 0.05, style: .continuous))
            .background { RoundedRectangle(cornerRadius: width * 0.05, style: .continuous).fill(KWStyle.bg).kwShade() }
            .overlay {
                ZStack {
                    ForEach(CenteringGuides.Side.allCases) { side in sideNumber(side, size) }
                    // Heller Saum zuerst, sonst läge er an den Kreuzungen auf den blauen Linien.
                    ForEach(CenteringGuides.Side.allCases) { side in halo(side, size) }
                    ForEach(CenteringGuides.Side.allCases) { side in guideLine(side, size) }
                    if let dragged { loupe(dragged, size) }
                }
                .frame(width: size.width, height: size.height)
            }
    }

    /// Lage einer Linie, auf ganze Bildpunkte gerundet, damit alle vier gleich stark aussehen.
    private func position(_ side: CenteringGuides.Side, _ size: CGSize) -> CGFloat {
        let span = side.isVertical ? size.width : size.height
        let near = side == .left || side == .top
        let raw = near ? guides[side] * span : span - guides[side] * span
        return (raw * displayScale).rounded() / max(displayScale, 1)
    }

    private func tint(_ size: CGSize) -> some View {
        let left = position(.left, size), right = position(.right, size), top = position(.top, size), bottom = position(.bottom, size)
        return Path { path in
            path.addRect(CGRect(origin: .zero, size: size))
            // Gedruckte Rahmen haben meist runde Ecken: Der kleine Zwickel dort gehört zum Rand und ist getönt wie er.
            let radius = size.width * 0.022
            path.addRoundedRect(in: CGRect(x: left, y: top, width: max(right - left, 0), height: max(bottom - top, 0)),
                                cornerSize: CGSize(width: radius, height: radius))
        }
        .fill(KWStyle.margin, style: FillStyle(eoFill: true))
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func sideNumber(_ side: CenteringGuides.Side, _ size: CGSize) -> some View {
        let place: CGPoint
        switch side {
        case .left: place = CGPoint(x: -26, y: size.height / 2)
        case .right: place = CGPoint(x: size.width + 26, y: size.height / 2)
        case .top: place = CGPoint(x: size.width / 2, y: -26)
        case .bottom: place = CGPoint(x: size.width / 2, y: size.height + 26)
        }
        return Text(verbatim: "\(guides.value(side))")
            .font(.system(size: 17, weight: .semibold)).monospacedDigit()
            .foregroundStyle(KWStyle.ac)
            .fixedSize()
            .position(place)
            .accessibilityHidden(true)
    }

    private func halo(_ side: CenteringGuides.Side, _ size: CGSize) -> some View {
        let vertical = side.isVertical, place = position(side, size)
        return Rectangle().fill(.white.opacity(0.85))
            .frame(width: vertical ? 4 : size.width, height: vertical ? size.height : 4)
            .position(x: vertical ? place : size.width / 2, y: vertical ? size.height / 2 : place)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Dreifach vergrößert die Mitte der gezogenen Linie. Die Griffe liegen außerhalb der Karte, der Finger verdeckt die Lupe also nicht.
    private func loupe(_ side: CenteringGuides.Side, _ size: CGSize) -> some View {
        let zoom: CGFloat = 3, diameter: CGFloat = 116
        let vertical = side.isVertical, place = position(side, size)
        let shift = CGSize(width: vertical ? (size.width / 2 - place) * zoom : 0, height: vertical ? 0 : (size.height / 2 - place) * zoom)
        return ZStack {
            KWStyle.bg
            Image(uiImage: image).resizable().interpolation(.high).scaledToFill()
                .frame(width: size.width * zoom, height: size.height * zoom)
                .clipped()
                .offset(shift)
            Rectangle().fill(KWStyle.ac).frame(width: vertical ? 2 : diameter, height: vertical ? diameter : 2)
        }
        .frame(width: diameter, height: diameter)
        .clipShape(Circle())
        .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
        .shadow(color: .black.opacity(0.3), radius: 10, y: 4)
        .position(x: size.width / 2, y: size.height / 2)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func guideLine(_ side: CenteringGuides.Side, _ size: CGSize) -> some View {
        let vertical = side.isVertical
        // 10 vor der Karte bis zum Griff 34 dahinter.
        let span = vertical ? size.width : size.height
        let along = vertical ? size.height : size.width
        let length = along + 44
        let near = side == .left || side == .top
        let place = position(side, size)
        return ZStack {
            Color.clear
            Rectangle().fill(KWStyle.ac)
                .frame(width: vertical ? 2 : length, height: vertical ? length : 2)
            // Griff außerhalb der Karte, damit der Finger den Rand nicht verdeckt.
            Circle().fill(.white)
                .overlay { Circle().strokeBorder(KWStyle.ac, lineWidth: 2) }
                .frame(width: 24, height: 24)
                .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
                .offset(x: vertical ? 0 : length / 2, y: vertical ? length / 2 : 0)
        }
        .frame(width: vertical ? 44 : length + 44, height: vertical ? length + 44 : 44)
        .contentShape(Rectangle())
        .position(x: vertical ? place : size.width / 2 + 12, y: vertical ? size.height / 2 + 12 : place)
        .gesture(
            DragGesture(minimumDistance: 1)
                .onChanged { value in
                    let start = dragStart ?? guides[side]
                    if dragStart == nil {
                        dragStart = start
                        dragged = side
                    }
                    let moved = vertical ? value.translation.width : value.translation.height
                    // Halbe Geschwindigkeit: So lässt sich die Linie fein genug setzen.
                    guides[side] = start + Double(moved / span) * (near ? 0.5 : -0.5)
                }
                .onEnded { _ in
                    dragStart = nil
                    dragged = nil
                }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("inspect.edge.\(side.rawValue)"))
        .accessibilityValue(CenteringGuides.text(vertical ? guides.horizontal : guides.vertical))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: guides[side] += 0.002
            case .decrement: guides[side] -= 0.002
            @unknown default: break
            }
        }
    }
}
