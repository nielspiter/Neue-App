import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`), zwei schwache Zustände: Etikett nicht lesbar (Ergebnis) und noch nie etwas eingetragen (Heute).

// MARK: Etikett nicht lesbar

/// Welche Zeilen der Nährwerttabelle die Rechnung braucht (`LabelValues`): in Europa sind Ballaststoffe schon abgezogen, in den USA und Kanada nicht.
enum LabelGuide {
    enum Row: String, CaseIterable, Identifiable {
        case fat, carbs, fiber, polyols, protein

        var id: String { rawValue }

        var title: String {
            switch self {
            case .fat: return T("macro.fat")
            case .carbs: return T("manual.label.carbs")
            case .fiber: return T("macro.fiber")
            case .polyols: return T("manual.label.polyols")
            case .protein: return T("macro.protein")
            }
        }
    }

    /// Die umrandeten Zeilen, in der Reihenfolge der Tabelle.
    static func needed(_ kind: LabelCarbs.Kind) -> [Row] {
        kind == .total ? [.carbs, .fiber, .polyols] : [.carbs, .polyols]
    }

    /// Nicht auf jeder Packung: Fehlt die Zeile, ist nichts falsch.
    static func isOptional(_ row: Row) -> Bool { row == .polyols }
}

/// Die Tabelle als Bild in der Dose: Umrandet ist, was scharf sein muss; „?“ steht für das, was nicht zu lesen war.
struct LabelGuidePicture: View {
    let kind: LabelCarbs.Kind

    private static let rim: CGFloat = 7
    private var needed: [LabelGuide.Row] { LabelGuide.needed(kind) }

    private var spoken: String {
        let names: [String] = needed.map { LabelGuide.isOptional($0) ? $0.title + " (" + T("guide.ifAny") + ")" : $0.title }
        return T("guide.sub") + " " + names.joined(separator: ", ")
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text(T("guide.table"))
                Spacer(minLength: 0)
                Text(kind == .available ? T("manual.label.per100") : T("manual.label.perPortion"))
            }
            .font(.footnote)
            .foregroundStyle(Tone.mute)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            other(.fat)
            VStack(spacing: 0) {
                ForEach(needed) { row in asked(row) }
            }
            .background(Tone.ground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Tone.ink, lineWidth: 2) }
            other(.protein)
        }
        .padding(Self.rim + 9)
        .background { LunchBox(tiles: [], budget: 1, style: .light) }
        .padding(.bottom, 4)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private func asked(_ row: LabelGuide.Row) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(row.title).font(.body.weight(.semibold))
                if LabelGuide.isOptional(row) { Text(T("guide.ifAny")).font(.footnote).foregroundStyle(Tone.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(T("unit.g", "?")).font(.body.weight(.semibold)).lineLimit(1).fixedSize()
        }
        .foregroundStyle(Tone.ink)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .frame(minHeight: 40)
    }

    private func other(_ row: LabelGuide.Row) -> some View {
        HStack(spacing: 8) {
            Text(row.title).font(.body).foregroundStyle(Tone.mute).lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            Capsule().fill(Tone.tile).frame(width: 34, height: 8)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 34)
    }
}

/// Nummerierter kurzer Schritt.
struct NumberedStep: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(Tone.ink)
                .padding(7)
                .frame(minWidth: 28)
                .background(Tone.soft, in: Capsule())
            Text(text)
                .font(.body)
                .foregroundStyle(Tone.text)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Keine Zahl war lesbar: welche Zeilen gebraucht werden, wie das nächste Foto gelingt, und der Weg ohne Foto.
struct LabelAgainPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage
    var kind: LabelCarbs.Kind = LabelCarbs.Kind.usual(region: AppLanguage.region)
    let onDone: () -> Void
    let onRetake: () -> Void
    let onManual: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                Text(T("guide.sub"))
                    .font(.body)
                    .foregroundStyle(Tone.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
                LabelGuidePicture(kind: kind).padding(.top, 14)
                // Größte Schrift: Der nächste Schritt steht gleich unter dem Bild, die Tipps danach.
                if isLarge { actions.padding(.top, 20) }
                VStack(alignment: .leading, spacing: 8) {
                    NumberedStep(number: 1, text: T("guide.step.1"))
                    NumberedStep(number: 2, text: T("guide.step.2"))
                    NumberedStep(number: 3, text: T("guide.step.3"))
                }
                .padding(.top, 20)
                photo.padding(.top, 18)
            }
            .padding(.horizontal, Metric.margin)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .bottomActions(isFixed: !isLarge) { actions }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(T("result.unreadable.title"))
            Button(action: onDone) { RoundGlyph(systemImage: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
        }
    }

    /// Das eigene Foto bleibt zu sehen; daneben, warum keine Zahl dasteht und dass der Versuch nichts kostet.
    private var photo: some View {
        HStack(spacing: 12) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
            Text(T("guide.noGuess") + " " + T("result.notFood.free"))
                .font(.footnote)
                .foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button(T("open.label.retake"), action: onRetake).buttonStyle(MainButtonStyle())
            Button(T("manual.title"), action: onManual).buttonStyle(SoftButtonStyle())
        }
    }
}

// MARK: Noch nie etwas eingetragen

/// Beispiel zum Ausprobieren, mit denselben Zahlen wie überall in der App (`APP.md`, „Fotos vor dem Store“).
struct TryFood: Identifiable, Equatable {
    let id: String
    let net: Double
    let photo: String

    var name: String {
        switch id {
        case "eggs": return T("try.eggs")
        case "pasta": return T("try.pasta")
        default: return T("seed.tofu")
        }
    }

    static let eggs = TryFood(id: "eggs", net: 3, photo: "demo-ei")
    static let halloumi = TryFood(id: "halloumi", net: 11, photo: "demo-tofu")
    static let pasta = TryFood(id: "pasta", net: 46, photo: "demo-scan")
    static let all: [TryFood] = [eggs, halloumi, pasta]

    /// Was nach diesem Essen frei wäre; unter null ist es mehr, als die Dose fasst.
    func rest(of limit: Double) -> Double { limit - net }

    /// „Halloumi-Salat: 11 g, danach 19 g frei“ oder „Spaghetti: 46 g, 16 g mehr als in die Dose passt“.
    func sentence(limit: Double) -> String {
        let rest: Double = rest(of: limit)
        return rest < 0 ? T("try.over", name, net.whole, (-rest).whole) : T("try.fits", name, net.whole, rest.whole)
    }
}

enum FirstDay {
    /// Nur mit einer Grenze und ohne jeden Schutz-Hinweis: Dort bleibt „Heute“, wie es ist, ohne Beispiele zum Ausprobieren.
    static func shows(_ look: LookVariant, hasMeals: Bool, plan: KetoPlan?) -> Bool {
        guard look == .bold, !hasMeals, let plan else { return false }
        return plan.limit != nil && !plan.hasCaution
    }

    /// Bildschirmfotos: `-shotTry eggs|pasta` wählt ein anderes Beispiel.
    static var start: TryFood {
        #if DEBUG
        let wanted: String? = UserDefaults.standard.string(forKey: "shotTry")
        return TryFood.all.first { $0.id == wanted } ?? .halloumi
        #else
        return .halloumi
        #endif
    }
}

/// Erster Tag: Die eigene Dose mit einem Beispiel darin. Antippen zeigt, wie viel Platz ein Essen braucht. Gespeichert wird davon nichts.
struct FirstDayView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let limit: Double
    let onScan: () -> Void
    let onNoPhoto: () -> Void
    @State private var food = FirstDay.start

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isShort: Bool { UIScreen.main.bounds.height < 700 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("first.title", limit.whole))
            Text(T("first.sub"))
                .font(.body)
                .foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            box.padding(.top, isLarge || isShort ? 12 : 16)
            if isLarge {
                Text(food.sentence(limit: limit))
                    .font(.body)
                    .foregroundStyle(Tone.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 16)
                    // Dieselben Worte spricht schon die Dose.
                    .accessibilityHidden(true)
                AddButtons(onScan: onScan, onNoPhoto: onNoPhoto).padding(.top, 20)
            }
            choices.padding(.top, isLarge ? 28 : isShort ? 16 : 22)
            Text(T("first.note"))
                .font(.footnote)
                .foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    // MARK: Dose

    private var tile: BoxTile {
        BoxTile(id: "try", name: food.name, net: food.net, image: MealPhotos.sample(food.photo), hasCaption: true)
    }

    private var box: some View {
        LunchBox(tiles: [tile], budget: limit) { _, size in
            caption(size)
        } free: { size in
            free(size)
        }
        // „Bewegung reduzieren“: überblenden statt wachsen.
        .id(reduceMotion ? food.id : "")
        .transition(.opacity)
        .frame(height: isLarge ? 172 : isShort ? 184 : 290)
        // Beschriftung auf dem Bild bleibt klein; derselbe Satz steht bei großer Schrift darunter.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(.bottom, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("first.example") + ", " + food.sentence(limit: limit))
    }

    /// In einem sehr schmalen Fach steht nichts; Name und Gramm nennt die gewählte Karte darunter.
    @ViewBuilder
    private func caption(_ size: CGSize) -> some View {
        if size.width >= 80, size.height >= 90 {
            let rest: Double = food.rest(of: limit)
            TileCaption {
                Text(rest < 0 ? T("box.overBy", (-rest).whole) : T("unit.g", food.net.whole))
                    .font(.system(size: 28, weight: .medium))
                    .monospacedDigit()
                Text(T("first.example")).font(.footnote)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
    }

    @ViewBuilder
    private func free(_ size: CGSize) -> some View {
        let rest: Double = food.rest(of: limit)
        if rest >= 0.5, size.width >= 60 {
            let digits: CGFloat = min(size.width * 0.42, size.height * 0.5, 96)
            VStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: digits * 0.06) {
                    Text(rest.whole)
                        .font(.system(size: digits, weight: .light))
                        .tracking(-digits * 0.03)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                    Text("g").font(.system(size: digits * 0.42, weight: .medium))
                }
                Text(T("box.free.word")).font(.system(size: max(digits * 0.24, 15), weight: .semibold))
            }
            .foregroundStyle(Tone.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(.horizontal, 6)
        }
    }

    // MARK: Drei Beispiele

    @ViewBuilder
    private var choices: some View {
        if isLarge {
            VStack(spacing: 10) {
                ForEach(TryFood.all) { item in choice(item) { wide(item) } }
            }
        } else {
            HStack(alignment: .top, spacing: 8) {
                ForEach(TryFood.all) { item in choice(item) { card(item) } }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func choice<Content: View>(_ item: TryFood, @ViewBuilder content: () -> Content) -> some View {
        let isOn: Bool = item == food
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return Button { pick(item) } label: {
            content()
                .padding(8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(isOn ? Tone.ground : Tone.soft, in: shape)
                .overlay { shape.strokeBorder(isOn ? Tone.ink : Color.clear, lineWidth: 2) }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.sentence(limit: limit))
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { pick(item) }
        .accessibilityIdentifier("try." + item.id)
    }

    private func pick(_ item: TryFood) {
        guard item != food else { return }
        Haptics.tick()
        withAnimation(.easeInOut(duration: reduceMotion ? 0.2 : 0.3)) { food = item }
    }

    private func card(_ item: TryFood) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            picture(item)
                .frame(maxWidth: .infinity)
                .frame(height: isShort ? 44 : 76)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            texts(item).padding(.top, 5)
        }
    }

    private func wide(_ item: TryFood) -> some View {
        HStack(spacing: 14) {
            picture(item)
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            texts(item)
        }
    }

    private func texts(_ item: TryFood) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(item.name).font(.footnote).foregroundStyle(Tone.text)
            Text(T("unit.g", item.net.whole)).font(.subheadline.weight(.semibold).monospacedDigit()).foregroundStyle(Tone.text)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Das Foto füllt genau den Platz, den die Karte ihm gibt.
    private func picture(_ item: TryFood) -> some View {
        Tone.tile.overlay {
            if let image = MealPhotos.sample(item.photo) {
                Image(uiImage: image).resizable().scaledToFill()
            }
        }
    }
}
