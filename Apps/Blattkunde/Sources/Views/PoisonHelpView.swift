import SwiftUI
import PhotoCore

/// Zeile mit Hörer: öffnet die Nummern für das eigene Land.
struct PoisonHelpRow: View {
    /// Im Warnfeld der unsicheren Bestimmung ein weißer Knopf, sonst eine Zeile in Warnschrift.
    var filled = false
    /// Neue Gestaltung unter dem Giftfeld: ein umrandeter Knopf über die ganze Breite. Gefüllt bleibt allein der Hauptknopf unten.
    var outlined = false
    @State private var showsHelp = false

    var body: some View {
        Button { showsHelp = true } label: {
            if filled || outlined { pill } else { line }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("poison.open")
        .sheet(isPresented: $showsHelp) { PoisonHelpView() }
    }

    private var line: some View {
        Label(T("poison.open"), systemImage: "phone")
            .font(HerbFont.scaled(17, weight: .semibold))
            .foregroundStyle(Herb.warn)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
    }

    /// Weiß auf dem orangeroten Warnfeld, hell wie dunkel gleich; auf der Seite mit Rand in Warnfarbe.
    private var pill: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        return ViewThatFits(in: .horizontal) {
            call(17).lineLimit(1)
            call(16).lineLimit(1)
            call(17).fixedSize(horizontal: false, vertical: true)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .foregroundStyle(outlined ? Herb.warn : Herb.toxic)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(outlined ? Color.clear : Color.white, in: shape)
        .overlay { if outlined { shape.strokeBorder(Herb.warn, lineWidth: 1.5) } }
        .contentShape(shape)
    }

    private func call(_ size: CGFloat) -> some View {
        Adaptive(spacing: 7) {
            Image(systemName: "phone.fill").accessibilityHidden(true)
            Text(T("poison.open")).multilineTextAlignment(.leading)
        }
        .font(HerbFont.scaled(size, weight: .semibold))
    }
}

/// Verdacht auf Vergiftung: zuerst Lebensgefahr, dann Mensch, dann Tier; jede Nummer ein Knopf zum Anrufen.
struct PoisonHelpView: View {
    /// Land laut iPhone, für unterwegs umstellbar. Wird nicht gespeichert.
    @State private var region = PoisonHelp.deviceRegion ?? ""
    @Environment(\.dismiss) private var dismiss
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    private var help: PoisonHelp { PoisonHelp.forRegion(region) }

    var body: some View {
        if LookVariant.shown(lookRaw) == .bold { PoisonHelpQuickView() } else { classic }
    }

    private var classic: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    PageTitle(T("poison.title"))
                    danger
                    people
                    block(T("poison.animals"), T("poison.animals.body"))
                    text(T("poison.bring"))
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .herbSheet()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(coreText("common.close")) { dismiss() } }
            }
        }
    }

    private var danger: some View {
        VStack(alignment: .leading, spacing: 10) {
            block(T("poison.danger"), T("poison.danger.body"))
            if let line = help.emergency { CallButton(line: line, isUrgent: true) }
        }
    }

    private var people: some View {
        VStack(alignment: .leading, spacing: 10) {
            switch help.people {
            case .center(let line):
                block(T("poison.people"), T("poison.people.center"))
                CallButton(line: line)
                if let key = help.hoursKey { text(T(key)) }
            case .regional(let lines):
                block(T("poison.people"), T("poison.people.regional"))
                ForEach(lines) { CallButton(line: $0) }
            case .healthLine(let line):
                block(T("poison.people"), T("poison.people.healthline"))
                CallButton(line: line)
            case .doctor:
                block(T("poison.people"), T("poison.people.doctor"))
            case .emergencyOnly:
                block(T("poison.people"), T("poison.people.emergency"))
            case .unknown:
                block(T("poison.people"), T("poison.people.unknown"))
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            Picker(T("poison.country"), selection: $region) {
                ForEach(PoisonHelp.countryChoices, id: \.self) { code in Text(PoisonHelp.countryName(code)).tag(code) }
            }
            .pickerStyle(.menu)
            .tint(Herb.jade)
            .frame(minHeight: 44)
            .padding(.leading, -12)
        }
    }

    private func block(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionTitle(title)
            text(body)
        }
    }

    private func text(_ body: String) -> some View {
        Text(body).font(HerbFont.scaled(17)).foregroundStyle(Herb.ink).fixedSize(horizontal: false, vertical: true)
    }
}

extension PoisonHelp {
    /// Das Land des iPhones steht immer in der Liste, auch ohne eigenen Eintrag.
    static var countryChoices: [String] {
        let own = deviceRegion ?? ""
        let sorted = listed.sorted { countryName($0).localizedCompare(countryName($1)) == .orderedAscending }
        return sorted.contains(own) ? sorted : [own] + sorted
    }

    static func countryName(_ code: String) -> String {
        code.isEmpty ? T("poison.country.none") : (PlantLanguage.locale.localizedString(forRegionCode: code) ?? code)
    }
}

/// Nummer als Knopf; iOS fragt vor dem Anruf noch einmal nach.
struct CallButton: View {
    let line: PoisonHelp.Line
    var isUrgent = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button { if let url = line.url { openURL(url) } } label: {
            HStack(spacing: 12) {
                Image(systemName: "phone.fill").font(HerbFont.scaled(17)).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    if !line.place.isEmpty { Text(line.place).font(HerbFont.scaled(15)) }
                    Text(line.number).font(HerbFont.scaled(20, weight: .semibold)).monospacedDigit()
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(isUrgent ? Color.white : Herb.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Herb.radius, style: .continuous).fill(isUrgent ? Herb.toxic : Herb.card))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("poison.call.a11y", [line.place, line.number].filter { !$0.isEmpty }.joined(separator: ", ")))
    }
}
