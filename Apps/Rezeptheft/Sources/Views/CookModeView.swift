import SwiftUI
import UIKit
import PhotoCore

/// Kochmodus (Bonschiene: ein Bon pro Schritt): Nummernfelder zum Springen, großer Schritt-Bon mit den Zutaten
/// dieses Schritts, darunter „Danach“; Zutaten einblendbar, Bildschirm bleibt an.
struct CookModeView: View {
    let recipe: SavedRecipe
    let servings: Int
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var showIngredients = false

    private var steps: [String] {
        let list = recipe.steps.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        return list.isEmpty ? [T("cook.noSteps")] : list
    }

    private var lines: [IngredientLine] {
        let factor = Double(servings) / Double(max(1, recipe.servings))
        return recipe.parsedIngredients.map { IngredientFormat.display($0, factor: factor, units: Prefs.units) }
    }

    /// Zutaten, die im aktuellen Schritt vorkommen.
    private var stepIngredients: [IngredientLine] {
        guard step < steps.count else { return [] }
        let text = steps[step].lowercased()
        return lines.filter { line in
            let key = line.key
            return key.count >= 3 && text.contains(key)
        }
    }

    private var isLast: Bool { step >= steps.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if showIngredients { ingredientPanel }
            numberFields
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            TabView(selection: $step) {
                ForEach(0..<steps.count, id: \.self) { index in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            stepBon(index)
                            if index + 1 < steps.count {
                                VStack(alignment: .leading, spacing: 6) {
                                    Kicker(T("cook.after"), color: Palette.mute)
                                    Text(steps[index + 1])
                                        .font(Typo.bodyBold())
                                        .foregroundStyle(Palette.ink)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .dashedBox()
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: step)
            bottomBar
        }
        .steelBackground()
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func stepBon(_ index: Int) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Kicker(T("cook.step", index + 1, steps.count), color: Palette.accent)
            Text(steps[index])
                .font(Typo.step())
                .foregroundStyle(Palette.ink)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            if index == step && !stepIngredients.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    Kicker(T("cook.inStep"), color: Palette.mute)
                        .padding(.bottom, 6)
                    DashedRule()
                    ForEach(Array(stepIngredients.enumerated()), id: \.offset) { _, line in
                        HStack(alignment: .firstTextBaseline, spacing: 14) {
                            if !IngredientFormat.amount(line).isEmpty {
                                Text(IngredientFormat.amount(line))
                                    .font(Typo.amount(20))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                            }
                            Text(IngredientFormat.name(line))
                                .font(Typo.bodyBold(20))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .foregroundStyle(Palette.ink)
                        .padding(.vertical, 8)
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.top, 4)
            }
        }
        .bon(padding: 18, torn: true)
    }

    private var topBar: some View {
        HStack(alignment: .center, spacing: 10) {
            SquareIconButton(symbol: "xmark", label: T("common.close"), size: 52) { dismiss() }
            SquareIconButton(symbol: showIngredients ? "list.bullet.rectangle.fill" : "list.bullet.rectangle",
                             label: T("detail.ingredients"), size: 52) {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { showIngredients.toggle() }
            }
            .accessibilityAddTraits(showIngredients ? .isSelected : [])
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(recipe.title)
                    .font(Typo.amount(15))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
                Text(T("cook.screenOn"))
                    .font(Typo.note())
                    .foregroundStyle(Palette.mute)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    /// Nummernfelder: erledigt (durchgestrichen), aktuell (Bonrot), kommend (Rahmen). Antippen springt.
    @ViewBuilder
    private var numberFields: some View {
        if steps.count <= 6 {
            HStack(spacing: 6) {
                ForEach(0..<steps.count, id: \.self) { i in
                    numberField(i).frame(maxWidth: .infinity)
                }
            }
        } else {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(0..<steps.count, id: \.self) { i in
                            numberField(i).frame(width: 56).id(i)
                        }
                    }
                }
                .onChange(of: step) { _, newValue in
                    withAnimation { proxy.scrollTo(newValue, anchor: .center) }
                }
            }
        }
    }

    private func numberField(_ i: Int) -> some View {
        let current = i == step
        let done = i < step
        return Button {
            Haptics.tick()
            step = i
        } label: {
            Text("\(i + 1)")
                .font(Typo.amount(20))
                .strikethrough(done, color: Palette.mute)
                .foregroundStyle(current ? Palette.onAccent : (done ? Palette.mute : Palette.ink))
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(current ? Palette.accent : (done ? Palette.card : Color.clear))
                .overlay(Rectangle().strokeBorder(done || current ? Color.clear : Palette.ink, lineWidth: Bon.border))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("cook.step", i + 1, steps.count))
        .accessibilityAddTraits(current ? .isSelected : [])
    }

    private var ingredientPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Kicker(T("detail.ingredients.for", servings), color: Palette.mute)
                    .padding(.bottom, 6)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    DashedRule()
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(IngredientFormat.amount(line))
                            .font(Typo.amount(17))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(width: 80, alignment: .trailing)
                        Text(IngredientFormat.name(line))
                            .font(Typo.body())
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .foregroundStyle(Palette.ink)
                    .padding(.vertical, 8)
                }
            }
            .padding(14)
        }
        .frame(maxHeight: 240)
        .background(Palette.card)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    /// Unten fest: „‹ Zurück“ (Rahmen, 1 Teil) und „Weiter ›“ (Bonrot, 2 Teile), beide 76 hoch.
    private var bottomBar: some View {
        HStack(spacing: 10) {
            Button {
                Haptics.tick()
                if step > 0 { step -= 1 }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.system(size: 17, weight: .bold))
                    Text(T("cook.back"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(OutlineButtonStyle(height: 76, fontSize: 18))
            .disabled(step == 0)
            Button {
                Haptics.tap()
                if isLast {
                    recipe.lastCookedAt = .now
                    dismiss()
                } else {
                    step += 1
                }
            } label: {
                HStack(spacing: 8) {
                    Text(isLast ? T("cook.done") : T("cook.next"))
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                    Image(systemName: isLast ? "checkmark" : "chevron.right").font(.system(size: 20, weight: .bold))
                }
            }
            .buttonStyle(FilledButtonStyle(height: 76, fontSize: 22))
            .frame(maxWidth: .infinity)
            .layoutPriority(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Palette.bg)
    }
}
