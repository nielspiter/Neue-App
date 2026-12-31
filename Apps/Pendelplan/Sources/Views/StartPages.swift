import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`) der zwei Seiten, auf denen noch nichts steht: „Heute“ ohne Plan und „Ausgaben“ ohne Ausgabe.
// Beide stellen gleich die erste Frage, und das Bild ist die Antwort zum Antippen.

extension StreetLook {
    /// Zwei Wochen eines Rhythmus über die ganze Zeile.
    static let choice = StreetLook(height: 34, roof: 12, edge: 3.5, gap: 5, showsNames: false, showsWindows: false)
}

/// „Heute“ ohne Plan: die vier häufigsten Rhythmen als Straßen. Antippen öffnet den Assistenten mit diesem Rhythmus.
struct RhythmStart: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let names: ParentNames
    let onPick: (PlanModel) -> Void
    /// Alle Vorlagen und das eigene Muster, im Assistenten.
    let onOther: () -> Void
    let onScan: () -> Void

    nonisolated static let models: [PlanModel] = [.weekly, .twoTwoFiveFive, .twoTwoThree, .alternateWeekends]

    /// Vierzehn Nächte ab Montag, gerechnet wie die Vorschau im Assistenten: Es beginnt immer „du“.
    nonisolated static func nights(_ model: PlanModel) -> [Bool] {
        // 1. Januar 2024 ist ein Montag.
        PatternText.nights(PlanDraft(today: CivilDay(2024, 1, 1)).plan(model))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenTitle(T("wizard.title.1"))
                Text(T("start.rhythm.text"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                legend.padding(.top, 12)
                ForEach(Self.models) { row($0) }
                ArrowRow(text: T("start.rhythm.other"), isStrong: true, action: onOther)
                TextButton(T("today.photo"), action: onScan)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Style.gutter)
            .padding(.top, 12)
            .padding(.bottom, 26)
        }
    }

    /// Welche Dachform und Farbe wer ist, und dass jede Straße zwei Wochen zeigt.
    private var legend: some View {
        let stacked = typeSize >= .xxxLarge
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 18))
        return layout {
            ForEach(ParentRole.allCases, id: \.self) { role in
                HStack(spacing: 7) {
                    HouseMark(role)
                    Text(names(role)).foregroundStyle(Style.ink).lineLimit(stacked ? nil : 1)
                }
            }
            Text(T("start.rhythm.weeks")).foregroundStyle(Style.mute).lineLimit(stacked ? nil : 1)
        }
        .font(Style.text(.subheadline))
        .accessibilityElement(children: .combine)
    }

    private func detail(_ model: PlanModel) -> String {
        guard model == .alternateWeekends else { return T("model.\(model.rawValue).sub") }
        return T("model.alternateWeekends.sub.named", T("at.other", names(.other)))
    }

    private func row(_ model: PlanModel) -> some View {
        Button {
            Haptics.tick()
            onPick(model)
        } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("model.\(model.rawValue)"))
                        .font(Style.text(.body, weight: .semibold))
                        .foregroundStyle(Style.ink)
                    Text(detail(model))
                        .font(Style.text(.subheadline))
                        .foregroundStyle(Style.mute)
                    FittedStreet(runs: RangeBand.runs(Self.nights(model)), look: .choice)
                        .padding(.top, 8)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                RowArrow()
            }
            .padding(.vertical, 11)
            .rowRule()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

/// „Ausgaben“ ohne Ausgabe: Wer hat bezahlt? Antippen eines Hauses öffnet eine neue Ausgabe mit dieser Person.
struct PaidByStart: View {
    @Environment(\.fold) private var fold
    @Environment(\.dynamicTypeSize) private var typeSize
    let names: ParentNames
    @ScaledMetric(relativeTo: .subheadline) private var stepSide: CGFloat = 28
    let onPick: (ParentRole) -> Void

    /// Auf niedrigen Bildschirmen flacher, damit die drei Schritte darunter noch ins Bild passen.
    nonisolated static func height(fold: CGFloat, isLarge: Bool) -> CGFloat {
        isLarge || (fold > 0 && fold < 600) ? 150 : 210
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScreenTitle(T("start.paid.title"))
            Text(T("start.paid.text"))
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            houses
                .padding(.horizontal, -Style.gutter)
                .padding(.top, 20)
            VStack(alignment: .leading, spacing: 12) {
                step(1, T("start.paid.step1"))
                step(2, T("start.paid.step2"))
                step(3, T("start.paid.step3", names(.other)))
            }
            .padding(.top, 18)
        }
    }

    private var houses: some View {
        let height = Self.height(fold: fold, isLarge: typeSize.isAccessibilitySize)
        return VStack(spacing: 0) {
            HStack(spacing: 12) {
                ForEach(ParentRole.allCases, id: \.self) { house($0, height: height) }
            }
            .padding(.horizontal, Style.gutter)
            GroundLine()
        }
    }

    private func house(_ role: ParentRole, height: CGFloat) -> some View {
        Button {
            Haptics.tick()
            onPick(role)
        } label: {
            HouseBody(role: role, roof: height * 0.3, edge: 10)
                .overlay(alignment: .bottom) {
                    VStack(spacing: 8) {
                        Text(names(role))
                            .font(Style.head(.title2))
                            .foregroundStyle(Style.onHome(role))
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .padding(.horizontal, 10)
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(role == .me ? Color.white : Style.home(.other))
                            .frame(width: Style.tap, height: Style.tap)
                            .background(Style.onHome(role), in: Circle())
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.bottom, height * 0.11)
                }
                .frame(height: height)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(role == .me ? T("expenses.paid.me") : T("expenses.paid.other", names(.other)))
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(Style.number(.subheadline, weight: .semibold))
                .foregroundStyle(Style.ink)
                .frame(width: stepSide, height: stepSide)
                .background(Style.soft, in: Circle())
            Text(text)
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}
