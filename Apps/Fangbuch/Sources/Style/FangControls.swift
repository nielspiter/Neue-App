import SwiftUI
import PhotoCore

/// Runder Knopf oben links (Schließen, Zurück): 32 pt groß, 44 pt Tippfläche. Auf einem Foto immer hell.
struct FangCircleButton: View {
    let symbol: String
    let label: String
    var onPhoto = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(onPhoto ? Color(red: 0.043, green: 0.043, blue: 0.047) : FangStyle.ink)
                .frame(width: 32, height: 32)
                .background(Circle().fill(onPhoto ? Color.white.opacity(0.92) : FangStyle.shade))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Kopfzeile eigener Seiten: runder Knopf links, Titel in der Mitte.
struct FangHeader: View {
    let title: String
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            FangCircleButton(symbol: symbol, label: label, action: action)
            Text(title)
                .font(FangStyle.font(17, .semibold))
                .foregroundStyle(FangStyle.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 14)
        .background(FangStyle.paper)
    }
}

/// Zeile einer Liste: Text, darunter leiser die Angabe, rechts Wert, Verweis oder Pfeil. Haarlinie unten.
struct FangRow<Trailing: View>: View {
    let title: String
    var detail: String? = nil
    var detailTint: Color = FangStyle.sub
    var minHeight: CGFloat = 52
    var ruled = true
    @ViewBuilder let trailing: Trailing

    var body: some View {
        FangStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(title)
                if let detail {
                    Text(detail)
                        .font(FangStyle.font(15))
                        .foregroundStyle(detailTint)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 4)
            trailing
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: detail == nil ? minHeight : max(minHeight, 68), alignment: .leading)
        .overlay(alignment: .bottom) {
            if ruled { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
        }
        .contentShape(Rectangle())
    }
}

/// Feiner Pfeil rechts in einer Zeile.
struct FangChevron: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize {
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(FangStyle.tick)
                .accessibilityHidden(true)
        }
    }
}

/// Wert rechts in einer Zeile, dahinter der Pfeil.
struct FangValue: View {
    let text: String
    var chevron = true

    var body: some View {
        HStack(spacing: 10) {
            if !text.isEmpty {
                Text(text)
                    .font(FangStyle.font(17))
                    .monospacedDigit()
                    .foregroundStyle(FangStyle.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            if chevron { FangChevron() }
        }
    }
}

/// Verbleib des Fischs: zwei Felder nebeneinander, bei sehr großer Schrift untereinander.
struct FateSwitch: View {
    @Binding var released: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        layout {
            field(T("result.log.released"), on: released, large: large) { released = true }
            field(T("result.log.kept"), on: !released, large: large) { released = false }
        }
        .padding(3)
        .background(FangStyle.shade, in: RoundedRectangle(cornerRadius: large ? 20 : 14, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("result.log.fate"))
    }

    private func field(_ title: String, on: Bool, large: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            Text(title)
                .font(FangStyle.font(15, on ? .semibold : .medium))
                .foregroundStyle(on ? FangStyle.ink : FangStyle.sub)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: large ? 62 : 44)
                .background {
                    if on {
                        RoundedRectangle(cornerRadius: large ? 17 : 11, style: .continuous)
                            .fill(FangStyle.dynamic(light: 0xFFFFFF, dark: 0x2A2D33))
                            .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Seite mit Knöpfen am unteren Rand. Bei den großen Schriftgrößen rollen die Knöpfe mit dem Inhalt mit, damit Platz zum Lesen bleibt.
struct FangActionPage<Content: View, Actions: View, More: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Foto bis unter die Statusleiste.
    var bleeds = false
    @ViewBuilder let content: Content
    @ViewBuilder let actions: Actions
    /// Was zum Weiterlesen folgt: bei großer Schrift erst nach den Knöpfen.
    @ViewBuilder let more: More

    var body: some View {
        let large = typeSize.isAccessibilitySize
        ScrollView {
            VStack(spacing: 0) {
                content
                if large { buttons.padding(.top, 16) }
                more
            }
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .ignoresSafeArea(edges: bleeds ? .top : [])
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !large {
                buttons
                    .padding(.top, 12)
                    .background(alignment: .top) {
                        FangStyle.paper
                            .ignoresSafeArea(edges: .bottom)
                            .overlay(alignment: .top) { fade.offset(y: -20) }
                    }
            }
        }
        .background(FangStyle.paper.ignoresSafeArea())
    }

    private var buttons: some View {
        VStack(spacing: 0) { actions }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.bottom, 4)
    }

    private var fade: some View {
        LinearGradient(colors: [FangStyle.paper.opacity(0), FangStyle.paper], startPoint: .top, endPoint: .bottom)
            .frame(height: 20)
            .allowsHitTesting(false)
    }
}

/// Leere Seite: das Lineal liegt bereit, darunter der Umriss für den ersten Fisch, ein Satz und höchstens ein leiser Weg.
struct EmptyTape: View {
    var species: FishSpecies = .perch
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MeasureTape(top: 40)
            FishOnTape(picture: .outline(.of(species)), length: 34, top: 40).padding(.top, 12)
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(FangStyle.font(28, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 330, alignment: .leading)
                if let actionTitle {
                    FangLink(title: actionTitle, action: action).padding(.top, 6)
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 26)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
