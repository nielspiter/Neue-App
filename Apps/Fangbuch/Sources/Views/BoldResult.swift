import SwiftUI
import UIKit
import PhotoCore

/// Was auf der Fangkarte angetippt wurde.
enum ResultAction {
    case close, confirm, species, measure, save, rule, entry
    case choose(SpeciesChoice)
}

/// Die Fangkarte der neuen Gestaltung (`LookVariant.bold`): das Foto randlos, darunter eine große Aussage und rechts die Länge; muss der Fisch
/// zurück, steht das rot über dem Foto (im Blindvergleich am Gerät 3:0 klarer). Dann Hinweise, die Regel mit ihrer Quelle, leise Gewässer, Köder und Verbleib, unten der nächste Schritt.
/// Nur Bild und Worte; gerechnet und gespeichert wird in `CatchResultView`.
struct BoldResult<When: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    let ends: FishEnds?
    let info: LengthInfo
    let minSize: Double
    /// Woher die Länge kommt.
    let lengthNote: String
    let answer: CatchAnswer
    /// Farbe der Aussage, wenn sie nicht nach der Art fragt.
    let tint: Color
    let source: String
    /// Die Art unter der Aussage; `nil`, wenn die Überschrift sie schon nennt oder Arten zur Wahl stehen.
    let name: String?
    /// Nur der Name der Art, für das Verbot: Dort steht sie groß unter dem Foto.
    let speciesName: String
    /// So weit unter dem Fisch liegt die Linie, die Maul und Schwanzende verbindet.
    let join: CGFloat
    /// Vorschlag der Auswertung für „Ja, Bachforelle“.
    let suggestion: String
    let choices: [SpeciesChoice]
    let isDemo: Bool
    let step: CatchAnswer.Step
    /// Ein Verbot gilt nur, weil die Art noch offen ist.
    let asksSpecies: Bool
    let saveTitle: String
    let place: String
    let offersBoth: Bool
    /// „Entnommen“ gewählt, obwohl etwas dagegen spricht.
    let warnsKeep: Bool
    @Binding var released: Bool
    let act: (ResultAction) -> Void
    @ViewBuilder let when: When

    @State private var wordsHeight: CGFloat = 0
    @State private var headHeight: CGFloat = 0
    @State private var isRolled = false

    private var large: Bool { typeSize.isAccessibilitySize }
    private var isSmall: Bool { FangScreen.bounds.height < 700 }
    /// Muss der Fisch zurück, steht das als Erstes oben auf ruhiger Fläche, erst darunter das Foto.
    private var isStop: Bool { answer.isBan && !large }
    private var gap: CGFloat { isSmall ? 8 : 14 }
    private var textSize: CGFloat { isSmall ? 15 : 16 }

    var body: some View {
        Group {
            if isStop {
                stopPage
            } else {
                GeometryReader { geo in
                    page(top: geo.safeAreaInsets.top)
                }
                .overlay(alignment: .top) { clockGround }
            }
        }
        .overlay(alignment: .topTrailing) { closeButton }
        .statusBarTone(isRolled || isStop ? .eigen : .hell)
    }

    // MARK: Verbot

    /// Das Verbot bleibt stehen, auch wenn die Seite rollt.
    private var stopPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            stopHead
            FangActionPage(holds: true) {
                VStack(alignment: .leading, spacing: 0) {
                    BoldHero(image: image, ends: ends, info: info, minSize: minSize, top: 0, below: wordsHeight, join: join, isGone: $isRolled)
                    words
                }
            } actions: {
                actions
            } more: {
                EmptyView()
            }
        }
    }

    private var stopHead: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: VerdictText.Mark.stop.rawValue)
                .resizable()
                .scaledToFit()
                .foregroundStyle(tint)
                .frame(width: isSmall ? 24 : 27, height: isSmall ? 24 : 27)
                .padding(.top, 4)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                title.padding(.trailing, 48)
                if let strong = answer.strong { line(strong, textSize, FangStyle.ink, .semibold) }
                if let rule = answer.rule { line(rule, textSize, FangStyle.ink) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, isSmall ? 4 : 8)
        .padding(.bottom, isSmall ? 8 : 14)
    }

    /// Art groß, darunter leise, wenn sie noch nicht bestätigt ist. Antippen ändert sie.
    private var stopName: some View {
        Button { act(.species) } label: {
            VStack(alignment: .leading, spacing: 2) {
                ViewThatFits(in: .horizontal) {
                    bigName(isSmall ? 24 : 27).lineLimit(1)
                    bigName(22).lineLimit(1)
                    bigName(19).lineLimit(1)
                    bigName(19)
                }
                if name != speciesName {
                    Text(T("species.unconfirmed.group"))
                        .font(FangStyle.font(14))
                        .foregroundStyle(FangStyle.sub)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(minHeight: 44, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(CatchTable.list(T("result.species.change"), name ?? speciesName))
    }

    private func bigName(_ size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(speciesName)
                .font(FangStyle.font(size, .semibold))
                .foregroundStyle(FangStyle.ink)
                .multilineTextAlignment(.leading)
            EditMark()
        }
    }

    private func page(top: CGFloat) -> some View {
        FangActionPage(holds: true) {
            VStack(alignment: .leading, spacing: 0) {
                // Bei großer Schrift muss nur die Aussage im ersten Bild stehen, sonst alles.
                BoldHero(image: image, ends: ends, info: info, minSize: minSize, top: top, below: large ? headHeight : wordsHeight,
                         isGone: $isRolled)
                words
            }
        } actions: {
            actions
        } more: {
            EmptyView()
        }
        .ignoresSafeArea(edges: .top)
    }

    /// Ist das Foto weggerollt, läuft kein Text hinter der Uhr.
    private var clockGround: some View {
        Color.clear
            .frame(height: 1)
            .background(FangStyle.paper, ignoresSafeAreaEdges: .top)
            .opacity(isRolled ? 1 : 0)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var closeButton: some View {
        Button { act(.close) } label: {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isStop ? FangStyle.ink : Color.black)
                .frame(width: 40, height: 40)
                .background(Circle().fill(isStop ? FangStyle.shade : Color.white))
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
        .accessibilityShowsLargeContentViewer { Label(T("common.close"), systemImage: "xmark") }
        .padding(.top, 2)
        .padding(.trailing, 14)
    }

    // MARK: Worte

    private var words: some View {
        VStack(alignment: .leading, spacing: 0) {
            head.readsHeight($headHeight)
            if info.best == nil { noLength }
            // Kann es eine geschonte Art sein, steht das vor der Auswahl.
            if !answer.hints.isEmpty { hintBox.padding(.top, gap) }
            if !choices.isEmpty { choiceList }
            ruleBlock.padding(.top, isSmall ? 6 : 12)
            if warnsKeep { keepWarning }
            quietRow.padding(.top, isSmall ? 2 : 8)
            when
            if large { ForEach(links) { link in FangLink(title: link.title) { act(link.action) } } }
        }
        .padding(.horizontal, FangStyle.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .readsHeight($wordsHeight)
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: 0) {
            if isDemo {
                Text(CoreText.current("demo.pill"))
                    .font(FangStyle.font(13, .semibold))
                    .foregroundStyle(FangStyle.warn)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 2)
            }
            if large {
                statement
                if info.best != nil { lengthBlock(.leading).padding(.top, 4) }
            } else {
                HStack(alignment: .top, spacing: 12) {
                    Group {
                        if isStop { stopName } else { statement }
                    }
                    .frame(minWidth: 140, maxWidth: .infinity, alignment: .leading)
                    if info.best != nil {
                        lengthBlock(.trailing)
                            .fixedSize()
                            .layoutPriority(1)
                    }
                }
            }
        }
        .padding(.top, isSmall ? 10 : 18)
    }

    private var statement: some View {
        VStack(alignment: .leading, spacing: 2) {
            title
            if let name { nameLine(name) }
        }
    }

    private var titleColor: Color { answer.isQuestion ? FangStyle.ink : tint }

    /// So groß, wie es ohne Trennung mitten im Wort geht.
    private var title: some View {
        let sizes: [CGFloat] = large ? [46, 40, 36, 32] : (isSmall ? [28, 26, 24, 22] : [30, 28, 26, 24])
        let broken: String = CatchAnswer.broken(answer.title)
        return ViewThatFits(in: .horizontal) {
            titleText(answer.title, sizes[0])
            titleText(broken, sizes[0])
            titleText(broken, sizes[1])
            titleText(broken, sizes[2])
            titleText(broken, sizes[3])
            lastTitle(sizes[3])
        }
        .foregroundStyle(titleColor)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(answer.title)
        .accessibilityAddTraits(.isHeader)
    }

    private func titleFont(_ size: CGFloat) -> Font {
        large ? .system(size: size, weight: .semibold) : FangStyle.font(size, .semibold)
    }

    private func titleText(_ text: String, _ size: CGFloat) -> some View {
        Text(text)
            .font(titleFont(size))
            .tracking(-0.4)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Ein einzelnes langes Wort wird kleiner, mehrere brechen um.
    @ViewBuilder private func lastTitle(_ size: CGFloat) -> some View {
        if answer.title.contains(" ") {
            titleText(answer.title, size)
        } else {
            Text(answer.title).font(titleFont(size)).lineLimit(1).minimumScaleFactor(0.5)
        }
    }

    /// Die Art, wo die Überschrift das Urteil nennt; der Stift zeigt, dass sie sich ändern lässt.
    private func nameLine(_ name: String) -> some View {
        Button { act(.species) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(name)
                    .font(FangStyle.font(textSize, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                EditMark()
            }
            .frame(minHeight: isSmall ? 30 : 34, alignment: .leading)
            .contentShape(Rectangle().inset(by: -6))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(CatchTable.list(T("result.species.change"), name))
    }

    private var numberSize: CGFloat {
        if large { return 40 }
        if isStop { return isSmall ? 32 : 38 }
        return isSmall ? 28 : 30
    }

    private func lengthBlock(_ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 0) {
            BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: numberSize)
            Text(lengthNote)
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.sub)
            if step != .measure { measureLink }
        }
    }

    private var measureLink: some View {
        Button { act(.measure) } label: {
            Text(T("result.measure.action"))
                .font(FangStyle.font(15, .semibold))
                .foregroundStyle(FangStyle.chartreuse)
                .frame(minWidth: 44, minHeight: 44, alignment: large ? .leading : .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Der leere Teil der Tippfläche zählt nicht als Abstand zu den Worten darüber und darunter.
        .padding(.vertical, large ? 0 : -9)
    }

    private var noLength: some View {
        VStack(alignment: .leading, spacing: 0) {
            line(T("length.noReference"), textSize, FangStyle.sub)
            if step != .measure { FangLink(title: T("result.measure.action")) { act(.measure) } }
        }
        .padding(.top, 4)
    }

    // MARK: Art unsicher

    /// Zwei bis drei Arten mit Merkmal; Antippen bestätigt die Art.
    private var choiceList: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !answer.isQuestion {
                line(T("species.choice.title"), 15, FangStyle.ink, .semibold).padding(.bottom, 4)
            }
            ForEach(choices) { choice in choiceRow(choice).wholeRow(!large) }
            FangLink(title: T("result.species.edit")) { act(.species) }.wholeRow(!large)
        }
        .padding(.top, isSmall ? 4 : 10)
    }

    private func choiceRow(_ choice: SpeciesChoice) -> some View {
        Button { act(.choose(choice)) } label: {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(choice.name).font(FangStyle.font(17, .semibold)).foregroundStyle(FangStyle.ink)
                    if !choice.trait.isEmpty {
                        Text(choice.trait).font(FangStyle.font(isSmall ? 14 : 15)).foregroundStyle(FangStyle.sub)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                FangChevron()
            }
            .padding(.vertical, isSmall ? 5 : 8)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Hinweise und Regel

    /// Verwechslung und Gewässer: gelb, solange die Art offen ist; neben einem Verbot ruhiger, damit das Rot führt.
    private var hintBox: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(answer.hints, id: \.self) { hint in
                hintText(hint)
                    .foregroundStyle(FangStyle.ink)
                    .lineSpacing(1)
                    .fixedSize(horizontal: false, vertical: true)
                    .wholeLines(textSize)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, isSmall ? 9 : 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: FangStyle.corner, style: .continuous).fill(answer.isBan ? FangStyle.shade : FangStyle.warnSoft))
        .accessibilityElement(children: .combine)
        .wholeRow(!large)
    }

    private func hintText(_ hint: CatchAnswer.Hint) -> Text {
        let space: String = hint.strong.isEmpty || hint.rest.isEmpty ? "" : " "
        let first: Text = Text(verbatim: hint.strong).font(FangStyle.font(textSize, .semibold))
        let second: Text = Text(verbatim: space + hint.rest).font(FangStyle.font(textSize))
        return first + second
    }

    /// Die Regel in einem Satz, darunter klein Zeitraum, Quelle und der Weg zum Amt. Antippen öffnet die ganze Regel.
    private var ruleBlock: some View {
        Button { act(.rule) } label: {
            VStack(alignment: .leading, spacing: isSmall ? 3 : 6) {
                if !isStop, let strong = answer.strong { line(strong, textSize, FangStyle.ink, .semibold) }
                if !isStop, let rule = answer.rule { line(rule, textSize, FangStyle.ink) }
                sourceText
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .wholeLines(13, always: true)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .multilineTextAlignment(.leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("verdict.rule"))
    }

    private var sourceText: Text {
        let parts: [String] = [answer.season, source].compactMap { $0 }.map { $0.hasSuffix(".") ? $0 : $0 + "." }
        let origin: Text = Text(verbatim: parts.joined(separator: " ") + " ").font(FangStyle.font(13)).foregroundColor(FangStyle.sub)
        let link: Text = Text(verbatim: T("verdict.rule").glued).font(FangStyle.font(13, .semibold)).foregroundColor(FangStyle.chartreuse)
        return origin + link
    }

    private func line(_ words: String, _ size: CGFloat, _ color: Color, _ weight: Font.Weight = .regular) -> some View {
        Text(words)
            .font(FangStyle.font(size, weight))
            .foregroundStyle(color)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .wholeLines(size, always: true)
    }

    /// Die Warnung steht über der Zeile, in der man es ändert, nie unter dem Knopf.
    private var keepWarning: some View {
        Text(T("result.log.keepWarning"))
            .font(FangStyle.font(15, .semibold))
            .foregroundStyle(FangStyle.bad)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
    }

    // MARK: Gewässer, Köder und Verbleib

    private var quietRow: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(FangStyle.hairline).frame(height: 1)
            FangStack(alignment: .center, spacing: 12) {
                entryButton
                if offersBoth { FateSwitch(released: $released).frame(maxWidth: large ? CGFloat.infinity : 216) } else { fateButton }
            }
            .padding(.top, isSmall ? 2 : 6)
        }
        // Wer gerade „Doch entnommen?“ gewählt hat, behält den Weg zurück im Blick, auch wenn die Warnung ihn nach unten schiebt.
        .wholeRow(!large && !warnsKeep)
    }

    private var entryButton: some View {
        Button { act(.entry) } label: {
            HStack(spacing: 4) {
                labelled(T("entry.empty"), place.isEmpty ? nil : place, color: FangStyle.ink, side: .leading)
                FangChevron()
            }
            .frame(minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("water.at.change"))
    }

    /// „Zurückgesetzt“, darunter „Doch entnommen?“: leise, aber immer erreichbar. Danach nennt der Knopf die neue Wahl.
    private var fateButton: some View {
        Button {
            Haptics.tick()
            withAnimation(FangMotion.quick) { released.toggle() }
        } label: {
            labelled(T(released ? "result.log.released" : "result.log.kept"), T(released ? "result.fate.kept" : "result.fate.released"),
                     color: FangStyle.chartreuse, side: large ? .leading : .trailing)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .layoutPriority(1)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("result.log.fate"))
    }

    /// Kleine Beschriftung über ihrem Wert; ohne Wert ist sie selbst die Zeile.
    private func labelled(_ label: String, _ value: String?, color: Color, side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 1) {
            Text(label)
                .font(FangStyle.font(value == nil ? 15 : 12))
                .foregroundStyle(value == nil ? FangStyle.ink : FangStyle.sub)
            if let value { Text(value).font(FangStyle.font(15)).foregroundStyle(color) }
        }
        .lineLimit(large ? nil : 1)
        .minimumScaleFactor(0.75)
        .multilineTextAlignment(side == .trailing ? .trailing : .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Knöpfe

    private struct SecondLink: Identifiable {
        let id: Int
        let title: String
        let action: ResultAction
    }

    /// Was unter dem Hauptknopf steht; bei sehr großer Schrift im rollenden Teil, damit der Hauptknopf stehen bleibt.
    private var links: [SecondLink] {
        switch step {
        case .confirm: return [SecondLink(id: 0, title: T("result.species.edit"), action: .species), SecondLink(id: 1, title: saveTitle, action: .save)]
        case .choose: return []
        case .measure: return [SecondLink(id: 1, title: saveTitle, action: .save)]
        case .save: return asksSpecies ? [SecondLink(id: 0, title: T("verdict.confirmSpecies"), action: .species)] : []
        }
    }

    @ViewBuilder private var actions: some View {
        switch step {
        case .confirm: Button(T("result.yes", suggestion)) { act(.confirm) }.buttonStyle(FangPrimaryButtonStyle())
        // Hier sind die Arten darüber der nächste Schritt, darum ist der Knopf heller.
        case .choose: Button(saveTitle) { act(.save) }.buttonStyle(FangSoftButtonStyle())
        case .measure: Button(T("result.measure.action")) { act(.measure) }.buttonStyle(FangPrimaryButtonStyle())
        case .save: Button(saveTitle) { act(.save) }.buttonStyle(FangPrimaryButtonStyle())
        }
        if !large, !links.isEmpty { linkRow }
    }

    private var linkRow: some View {
        ViewThatFits(in: .horizontal) {
            linkLine(16)
            linkLine(15)
            linkLine(14)
            VStack(spacing: 0) { ForEach(links) { linkButton($0, 15) } }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
    }

    private func linkLine(_ size: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(links) { link in
                if link.id == links.last?.id, links.count > 1 { Spacer(minLength: 14) }
                linkButton(link, size)
            }
        }
    }

    private func linkButton(_ link: SecondLink, _ size: CGFloat) -> some View {
        Button { act(link.action) } label: {
            Text(link.title)
                .font(FangStyle.font(size, .semibold))
                .foregroundStyle(FangStyle.chartreuse)
                .lineLimit(1)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
