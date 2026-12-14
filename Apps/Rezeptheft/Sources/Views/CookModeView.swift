import SwiftUI
import UIKit
import PhotoCore

/// Kochmodus: ein Schritt pro Seite in großer Schrift, Zutaten einblendbar, Bildschirm bleibt an.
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
            TabView(selection: $step) {
                ForEach(0..<steps.count, id: \.self) { index in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            Kicker(T("cook.step", index + 1, steps.count), color: Palette.tomato)
                            Text(steps[index])
                                .font(.system(.title, design: .serif, weight: .regular))
                                .foregroundStyle(Palette.ink)
                                .lineSpacing(6)
                                .fixedSize(horizontal: false, vertical: true)
                            if index == step && !stepIngredients.isEmpty {
                                VStack(alignment: .leading, spacing: 6) {
                                    Kicker(T("cook.inStep"))
                                    ForEach(Array(stepIngredients.enumerated()), id: \.offset) { _, line in
                                        Text(IngredientFormat.full(line))
                                            .font(.title3)
                                            .foregroundStyle(Palette.ink)
                                    }
                                }
                                .heftCard(padding: 14, radius: 14)
                            }
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: step)
            bottomBar
        }
        .paperBackground()
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            RoundIconButton(symbol: "xmark", label: T("common.close")) { dismiss() }
            VStack(alignment: .leading, spacing: 2) {
                Text(recipe.title)
                    .font(.heft(.headline))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Text(T("cook.screenOn"))
                    .font(.caption)
                    .foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 8)
            Button {
                Haptics.tick()
                withAnimation(.easeInOut(duration: 0.2)) { showIngredients.toggle() }
            } label: {
                Label(T("detail.ingredients"), systemImage: showIngredients ? "list.bullet.circle.fill" : "list.bullet.circle")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.tomato)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var ingredientPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("common.servings", servings))
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.muted)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(IngredientFormat.amount(line))
                            .font(.body.weight(.semibold))
                            .monospacedDigit()
                            .frame(width: 80, alignment: .trailing)
                        Text(IngredientFormat.name(line))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .foregroundStyle(Palette.ink)
                }
            }
            .padding(14)
        }
        .frame(maxHeight: 220)
        .background(Palette.card)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    private var bottomBar: some View {
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                ForEach(0..<steps.count, id: \.self) { i in
                    Capsule()
                        .fill(i <= step ? Palette.tomato : Palette.line)
                        .frame(height: 4)
                }
            }
            .accessibilityHidden(true)
            HStack(spacing: 10) {
                Button {
                    Haptics.tick()
                    if step > 0 { step -= 1 }
                } label: {
                    Label(T("cook.back"), systemImage: "chevron.left")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(OutlineButtonStyle())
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
                    if isLast {
                        Label(T("cook.done"), systemImage: "checkmark")
                    } else {
                        Label(T("cook.next"), systemImage: "chevron.right")
                    }
                }
                .buttonStyle(FilledButtonStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Palette.paper)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}
