import SwiftUI
import PhotoCore

/// Zeile mit Hörer: öffnet die Nummern für das eigene Land.
struct PoisonHelpRow: View {
    @State private var showsHelp = false

    var body: some View {
        Button { showsHelp = true } label: {
            Label(T("poison.open"), systemImage: "phone")
                .font(HerbFont.scaled(17, weight: .semibold))
                .foregroundStyle(Herb.warn)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("poison.open")
        .sheet(isPresented: $showsHelp) { PoisonHelpView() }
    }
}

/// Verdacht auf Vergiftung: zuerst Lebensgefahr, dann Mensch, dann Tier; jede Nummer ein Knopf zum Anrufen.
struct PoisonHelpView: View {
    /// Land laut iPhone, für unterwegs umstellbar. Wird nicht gespeichert.
    @State private var region = PoisonHelp.deviceRegion ?? ""
    @Environment(\.dismiss) private var dismiss

    private var help: PoisonHelp { PoisonHelp.forRegion(region) }

    var body: some View {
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
                ForEach(choices, id: \.self) { code in Text(name(code)).tag(code) }
            }
            .pickerStyle(.menu)
            .tint(Herb.jade)
            .frame(minHeight: 44)
            .padding(.leading, -12)
            if help.emergency != nil, let day = Calendar(identifier: .gregorian).date(from: PoisonHelp.checkedOn) {
                Text(T("poison.checked", day.formatted(.dateTime.day().month(.wide).year().locale(PlantLanguage.locale))))
                    .font(HerbFont.scaled(13))
                    .foregroundStyle(Herb.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Das Land des iPhones steht immer in der Liste, auch ohne eigenen Eintrag.
    private var choices: [String] {
        let own = PoisonHelp.deviceRegion ?? ""
        let sorted = PoisonHelp.listed.sorted { name($0).localizedCompare(name($1)) == .orderedAscending }
        return sorted.contains(own) ? sorted : [own] + sorted
    }

    private func name(_ code: String) -> String {
        code.isEmpty ? T("poison.country.none") : (PlantLanguage.locale.localizedString(forRegionCode: code) ?? code)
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
