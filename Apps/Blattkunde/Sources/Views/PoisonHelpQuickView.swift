import SwiftUI
import PhotoCore

/// Verdacht auf Vergiftung in der neuen Gestaltung: oben der Notruf als ein großes Feld, darunter „Mensch“ oder „Tier“. So liegt der Rat
/// fürs Tier nicht mehr unter einer langen Liste von Nummern. Nummern und Regeln kommen unverändert aus `PoisonHelp`.
struct PoisonHelpQuickView: View {
    enum Who: CaseIterable {
        case person, animal

        var titleKey: String { self == .person ? "poison.people" : "poison.animals" }
        var symbol: String { self == .person ? "person" : "pawprint" }
    }

    /// Land laut iPhone, für unterwegs umstellbar. Wird nicht gespeichert.
    @State private var region = PoisonHelp.deviceRegion ?? ""
    @State private var who = PoisonHelpQuickView.startsWith
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    /// Mensch zuerst. `-shotPoisonAnimal YES` zeigt auf Bildschirmfotos gleich das Tier.
    private static var startsWith: Who {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "shotPoisonAnimal") ? .animal : .person
        #else
        return .person
        #endif
    }

    private var help: PoisonHelp { PoisonHelp.forRegion(region) }

    var body: some View {
        VStack(spacing: 0) {
            top
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    PageTitle(T("poison.title"))
                    danger
                    choice
                    if who == .person { people } else { text(T("poison.animals.body"), isStrong: true) }
                    text(T("poison.bring") + " " + T("poison.say"))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .herbSheet()
    }

    /// Fest über der Seite: das Land, von dem die Nummern abhängen, und Schließen.
    private var top: some View {
        HStack(spacing: 12) {
            Picker(T("poison.country"), selection: $region) {
                ForEach(PoisonHelp.countryChoices, id: \.self) { code in Text(PoisonHelp.countryName(code)).tag(code) }
            }
            .pickerStyle(.menu)
            .tint(Herb.jade)
            .frame(minHeight: 44)
            .padding(.leading, -12)
            Spacer(minLength: 0)
            CloseCircle { dismiss() }
        }
        .padding(.leading, 20)
        .padding(.trailing, 16)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    // MARK: Lebensgefahr

    @ViewBuilder private var danger: some View {
        if let line = help.emergency {
            Button { call(line) } label: { dangerField(line.number) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("poison.danger") + ". " + T("poison.danger.body") + " " + T("poison.call.a11y", line.number))
                .accessibilityAddTraits(.isButton)
        } else {
            dangerField(nil).accessibilityElement(children: .combine)
        }
    }

    private func dangerField(_ number: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("poison.danger")).font(HerbFont.scaled(20, weight: .semibold))
            Text(T("poison.danger.body")).font(HerbFont.scaled(17))
            if let number {
                HStack(spacing: 12) {
                    Image(systemName: "phone.fill").font(.system(size: 28))
                    Text(number).herbFont(44, cap: 60).monospacedDigit()
                }
                .padding(.top, 6)
            }
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Herb.radius, style: .continuous).fill(Herb.toxic))
        .contentShape(Rectangle())
    }

    // MARK: Mensch oder Tier

    private var choice: some View {
        Adaptive(spacing: 8) {
            ForEach(Who.allCases, id: \.self) { item in
                let isOn = who == item
                Button { who = item } label: {
                    Label(T(item.titleKey), systemImage: item.symbol)
                        .font(HerbFont.scaled(17, weight: .semibold))
                        .foregroundStyle(isOn ? Herb.sheet : Herb.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Capsule().fill(isOn ? Herb.ink : Herb.card))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    @ViewBuilder private var people: some View {
        switch help.people {
        case .center(let line):
            VStack(alignment: .leading, spacing: 10) {
                text(T("poison.people.center"))
                CallButton(line: line)
                if let key = help.hoursKey { text(T(key)) }
            }
        case .regional(let lines):
            VStack(alignment: .leading, spacing: 6) {
                text(T("poison.people.regional"))
                ForEach(lines) { line in
                    row(line)
                    HairLine()
                }
            }
        case .healthLine(let line):
            VStack(alignment: .leading, spacing: 10) {
                text(T("poison.people.healthline"))
                CallButton(line: line)
            }
        case .doctor:
            text(T("poison.people.doctor"), isStrong: true)
        case .emergencyOnly:
            text(T("poison.people.emergency"), isStrong: true)
        case .unknown:
            text(T("poison.people.unknown"), isStrong: true)
        }
    }

    /// Eine Gegend: links die Länder oder die Stadt, rechts die Nummer; die ganze Zeile ruft an.
    private func row(_ line: PoisonHelp.Line) -> some View {
        Button { call(line) } label: {
            HStack(spacing: 12) {
                Adaptive(spacing: 12) {
                    Text(line.place)
                        .font(HerbFont.scaled(15))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(line.number)
                        .font(HerbFont.scaled(17, weight: .semibold))
                        .monospacedDigit()
                        .fixedSize()
                }
                Image(systemName: "phone.fill").font(HerbFont.scaled(15)).foregroundStyle(Herb.jade)
            }
            .foregroundStyle(Herb.ink)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("poison.call.a11y", line.place + ", " + line.number))
        .accessibilityAddTraits(.isButton)
    }

    private func text(_ body: String, isStrong: Bool = false) -> some View {
        Text(body)
            .font(HerbFont.scaled(isStrong ? 20 : 17, weight: isStrong ? .semibold : .regular))
            .foregroundStyle(Herb.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// iOS fragt vor dem Anruf noch einmal nach.
    private func call(_ line: PoisonHelp.Line) {
        if let url = line.url { openURL(url) }
    }
}
