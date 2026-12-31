import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) für zwei Zustände: Aus dem Foto wurde kein Vorschlag, und der Fahrplan ist noch leer.

/// Warum aus einem Foto kein Vorschlag wurde, mit Überschrift und dem einen Satz, der beim nächsten Foto hilft.
enum FotoProblem: String, CaseIterable {
    case tooDark = "too_dark"
    case tooClose = "too_close"
    case blurry
    case noRoom = "no_room"
    /// Das Foto ist gut, aber alles, was sich ändern ließe, soll bleiben.
    case keeps
    /// Kein Grund genannt.
    case other

    static func of(_ proposal: InteriorProposal) -> FotoProblem {
        if proposal.photoProblem == InteriorProposal.nothingLeft { return .keeps }
        return FotoProblem(rawValue: proposal.photoProblem) ?? .other
    }

    func title(_ tool: Tool) -> String {
        switch self {
        case .tooDark: return T("problem.dark.t")
        case .tooClose: return T("problem.close.t")
        case .blurry: return T("problem.blurry.t")
        case .keeps: return T("keep.nothing.title")
        case .other: return T("problem.other.t")
        case .noRoom:
            switch tool {
            case .exterior: return T("problem.house.t")
            case .garden: return T("problem.garden.t")
            case .room, .color, .swap: return T("result.unusable")
            }
        }
    }

    /// Eigener Hinweis der App; nennt die Auswertung selbst einen Grund, steht dieser da.
    func help(_ tool: Tool) -> String {
        switch self {
        case .tooDark: return T("problem.dark.d")
        case .tooClose: return T("problem.close.d")
        case .blurry: return T("problem.blurry.d")
        case .keeps: return T("problem.keeps.next")
        case .other, .noRoom:
            switch tool {
            case .exterior: return T("problem.house.d")
            case .garden: return T("problem.garden.d")
            case .room, .color, .swap: return T("problem.room.d")
            }
        }
    }

    /// Das Beispielzimmer hilft nur bei Innenräumen und nur, wenn das Foto das Problem war.
    func showsExample(_ tool: Tool) -> Bool { self != .keeps && tool.asksRoomKind }
}

/// Kein Vorschlag: oben das eigene Foto, der Grund als Überschrift, was hilft, und ein Beispielfoto zum Vergleichen.
struct KeinVorschlag: View {
    let photo: UIImage
    let proposal: InteriorProposal
    let request: ScanRequest
    let onRetake: () -> Void
    let onClose: () -> Void
    /// Zurück zur Auswahl vor der Kamera, wenn zu viel bleiben sollte.
    let onChoose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var problem: FotoProblem { FotoProblem.of(proposal) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    private var advice: String {
        let said: String = proposal.room.summary.trimmingCharacters(in: .whitespacesAndNewlines)
        return problem == .keeps || said.isEmpty ? problem.help(request.tool) : said
    }

    var body: some View {
        FotoSeite(height: isLarge ? .fixed(220) : .fills(least: 190, most: 340)) { height in
            RaumFoto(image: photo, marks: .none, height: height, isUnderClock: true)
                .overlay(alignment: .bottomLeading) {
                    FotoSchild(text: T("result.photo"))
                        .padding(.horizontal, Grundriss.gutter)
                        .padding(.bottom, 14)
                        .accessibilityHidden(true)
                }
                .overlay(alignment: .topLeading) {
                    RundKnopf(symbol: "xmark", label: coreText("common.close"), isOnPhoto: true, action: onClose)
                        .accessibilityIdentifier("problem.close")
                        .padding(.horizontal, Grundriss.gutter)
                        .modifier(UnterUhr())
                }
        } content: {
            VStack(alignment: .leading, spacing: 20) {
                words
                if problem == .keeps { kept }
                if problem.showsExample(request.tool) { example }
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 20)
            .padding(.bottom, 20)
        }
        .festerFuss {
            if problem == .keeps {
                Button(T("problem.choose"), action: onChoose)
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("problem.choose")
            } else {
                Button(action: onRetake) { Label(T("result.retake"), systemImage: "camera") }
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("problem.retake")
            }
        }
        .grundrissScreen()
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 10) {
            GrundrissTitle(title: problem.title(request.tool), font: Grundriss.page)
            if problem == .keeps { Text(T("problem.keeps.d")).font(Grundriss.body) }
            Text(advice).font(Grundriss.body)
            Text(T("problem.free")).font(Grundriss.strong)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Was vor der Kamera als „bleibt so“ angetippt war.
    @ViewBuilder private var kept: some View {
        let items: [Keep] = Keep.allCases.filter { request.keeps.contains($0) }
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Abschnitt(T("keep.title")).padding(.bottom, 4)
                ForEach(items) { item in
                    HStack(spacing: 12) {
                        Image(systemName: "lock.fill").font(.system(size: 15, weight: .semibold)).foregroundStyle(Grundriss.mute)
                            .accessibilityHidden(true)
                        Text(item.title).font(Grundriss.body)
                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: 48)
                    Hairline()
                }
            }
        }
    }

    private var example: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 210)
            .overlay { Image(uiImage: Beispielraum.image(after: 0) ?? UIImage()).resizable().scaledToFill() }
            .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
            .overlay(alignment: .topLeading) { FotoSchild(text: T("problem.example")).padding(14) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("problem.example"))
    }
}

/// Leerer Fahrplan: dieselbe Seite schon mit dem Beispielzimmer gefüllt, zum Antippen, deutlich als Beispiel beschriftet.
struct FahrplanBeispiel: View {
    let onNew: () -> Void
    @State private var mode: PlanTab.Mode
    /// Im Foto, in der Strecke und in der Liste derselbe Schritt.
    @State private var selected = 2
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(mode: PlanTab.Mode, onNew: @escaping () -> Void) {
        self.onNew = onNew
        _mode = State(initialValue: mode)
    }

    private var changes: [InteriorProposal.Change] { DemoProposal.proposal?.changes ?? [] }
    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var pictureHeight: CGFloat { UIScreen.main.bounds.height < 700 ? 130 : 176 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    GrundrissTitle(title: T("tab.plan"))
                    Text(T("plan.example.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                }
                Umschalter(options: [(value: PlanTab.Mode.steps, title: T("plan.mode.steps")),
                                     (value: PlanTab.Mode.shopping, title: T("plan.mode.shopping"))], selection: $mode)
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("plan.example.mode")
                switch mode {
                case .steps: steps
                case .shopping: shopping
                }
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 4)
            .rollEnde()
            .padding(.bottom, 12)
        }
        .festerFuss {
            Button(action: onNew) { Label(T("ideas.first.photo"), systemImage: "camera") }
                .buttonStyle(.grundriss)
                .accessibilityIdentifier("plan.example.photo")
        }
        .toolbar(.hidden, for: .navigationBar)
        .statusBarShield()
        .grundrissScreen()
    }

    // MARK: Schritte

    @ViewBuilder private var steps: some View {
        if let image = Beispielraum.image(after: 0) {
            VStack(spacing: 0) {
                RaumFoto(image: image, changes: changes, selected: selected, marks: .all, tag: T("ideas.example.label"),
                         height: pictureHeight, keepsFree: Beispielraum.keepsFree(after: 0), onSelect: pick)
                Budgetstrecke(changes: changes, budget: BeispielZimmer.budget, selected: selected, onSelect: pick)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            // Für die Vorlesehilfe sagt die Liste darunter alles.
            .accessibilityHidden(true)
        }
        VStack(alignment: .leading, spacing: 0) {
            sum.padding(.bottom, 4)
            ForEach(changes.indices, id: \.self) { index in
                Button { pick(index) } label: { stepRow(index) }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(index == selected ? .isSelected : [])
                Hairline()
            }
        }
    }

    private func pick(_ index: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) { selected = index }
    }

    private func stepRow(_ index: Int) -> some View {
        let isNow: Bool = index == selected
        return AdaptiveRow(alignment: .center, spacing: 12) {
            NummerKreis(number: index + 1, isNow: isNow)
            name(changes[index].title, isStrong: isNow)
            price(changes[index])
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: Einkauf

    private var shopping: some View {
        VStack(alignment: .leading, spacing: 0) {
            FotoSchild(text: T("ideas.example.label"))
                .overlay { Capsule().strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline) }
                .padding(.bottom, 10)
            sum.padding(.bottom, 4)
            ForEach(Self.shoppingOrder(changes), id: \.self) { index in
                shoppingRow(changes[index])
                Hairline()
            }
        }
    }

    /// Dieselbe Reihenfolge wie auf der echten Einkaufsliste: nach Art der Anschaffung, ohne Schritte, die nichts kosten.
    static func shoppingOrder(_ changes: [InteriorProposal.Change]) -> [Int] {
        ShoppingGroup.allCases.flatMap { group in
            changes.indices.filter { changes[$0].isPurchase && ShoppingGroup(kind: changes[$0].kind) == group }
        }
    }

    private func shoppingRow(_ change: InteriorProposal.Change) -> some View {
        AdaptiveRow(alignment: .center, spacing: 12) {
            Image(systemName: ShoppingGroup(kind: change.kind).symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Grundriss.ink)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Grundriss.card))
                .accessibilityHidden(true)
            name(change.title, isStrong: false)
            price(change)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Gemeinsam

    private func name(_ text: String, isStrong: Bool) -> some View {
        Text(text)
            .font(isStrong ? Grundriss.strong : Grundriss.body)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func price(_ change: InteriorProposal.Change) -> some View {
        Text(change.priceText).font(Grundriss.note).foregroundStyle(Grundriss.mute).lineLimit(1).fixedSize()
    }

    @ViewBuilder private var sum: some View {
        if let proposal = DemoProposal.proposal {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("strip.sum", proposal.totalText, BeispielZimmer.budget.euro)).font(Grundriss.noteStrong)
                Text(T("shop.estimates")).font(Grundriss.small).foregroundStyle(Grundriss.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
        }
    }
}

#if DEBUG
/// Nur für Bildschirmfotos: `-shotScan YES -shotProblem too_dark|too_close|blurry|no_room|keeps` zeigt die Seite ohne Vorschlag.
@MainActor
enum ProblemFoto {
    static var problem: FotoProblem? {
        UserDefaults.standard.string(forKey: "shotProblem").flatMap { FotoProblem(rawValue: $0) }
    }

    static func proposal(_ real: InteriorProposal) -> InteriorProposal {
        guard let problem else { return real }
        var copy = real
        copy.isSpace = problem == .keeps
        copy.photoProblem = problem.rawValue
        copy.changes = []
        copy.room.summary = problem == .keeps ? T("keep.nothing.text") : ""
        return copy
    }

    /// Das Beispielzimmer bei fast keinem Licht.
    static func photo(_ image: UIImage) -> UIImage {
        guard problem == .tooDark else { return image }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: image.size, format: format).image { context in
            image.draw(in: CGRect(origin: .zero, size: image.size))
            UIColor.black.withAlphaComponent(0.76).setFill()
            context.fill(CGRect(origin: .zero, size: image.size), blendMode: .normal)
        }
    }
}
#endif
