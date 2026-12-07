import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// WW-0071 (nur mit `NewSurface.isOn`): Karte im Teil aus dem Stapel. Je gewählter Börse (Einrichtung WW-0070) eine Zeile
/// mit Häkchen „eingestellt“; ein Tipper öffnet die Assistenten-Seite dieser Börse. Darunter „Börsen ändern“.
/// Ohne eigene Animationen (Bewegung nur über `WWMotion`; hier ändert sich nichts animiert).
struct BoerseAssistantCard: View {
    @Environment(\.theme) private var theme
    @Bindable var item: ClosetItem
    let confirmed: Set<String>
    let edits: [String: String]
    let editsOwner: UUID?
    /// Damit sich die Karte nach „Börsen ändern“ auffrischt (nur zum Beobachten, gelesen wird über `BoerseSetup.load`).
    @AppStorage(BoerseSetup.chosenKey) private var chosenRaw = ""
    @AppStorage(BoerseSetup.doneKey) private var setupDone = false

    var body: some View {
        // Liest beide gespeicherten Werte, damit sich die Karte nach einer Änderung im Profil sicher neu zeichnet.
        let _ = (chosenRaw, setupDone)
        let setup = BoerseSetup.load()
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("boerse.card.title"), systemImage: "doc.on.clipboard")
                    .font(theme.font(.body, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text(T("boerse.card.lead"))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(setup.boersen) { boerse in
                        NavigationLink {
                            BoerseAssistantView(boerse: boerse, item: item, confirmed: confirmed, edits: edits,
                                                editsOwner: editsOwner)
                        } label: {
                            row(boerse)
                        }
                        .buttonStyle(.plain)
                    }
                }
                NavigationLink {
                    BoerseSetupView()
                } label: {
                    QuietRowLabel(title: T("boerse.card.change"), systemImage: "slider.horizontal.3")
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func row(_ boerse: Boerse) -> some View {
        let listed = item.isListed(on: boerse.id)
        return HStack(spacing: 12) {
            Image(systemName: listed ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(listed ? theme.accent : Color.quietText)
                .accessibilityHidden(true)
            Text(boerse.name).font(theme.font(.body))
            Spacer(minLength: 8)
            Text(listed ? T("boerse.card.listed") : T("boerse.card.open"))
                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.quietText)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Fortschritt je Teil und Börse (nur im Arbeitsspeicher): Wer zwischendurch zurück in den Stapel geht, findet beim
/// nächsten Öffnen der Seite dasselbe nächste Feld. Nach einem Neustart beginnt die Seite wieder beim ersten Feld.
@MainActor
enum BoerseProgress {
    static var next: [String: Int] = [:]
}

/// WW-0071 (nur mit `NewSurface.isOn`): Assistenten-Seite einer Börse. Oben der große Knopf („Titel kopieren und Vinted
/// öffnen“), darunter alle Felder in der Reihenfolge des Formulars der Börse, Auswahlfelder in den Wörtern der Börse.
/// Kopiert wird nur in die Zwischenablage dieses Geräts, mit Ablauf (`BoerseClipboard`); übertragen wird nichts.
struct BoerseAssistantView: View {
    @Environment(\.modelContext) private var context
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    let boerse: Boerse
    @Bindable var item: ClosetItem
    let confirmed: Set<String>
    let edits: [String: String]
    let editsOwner: UUID?

    @State private var next = 0
    @State private var copiedField: BoerseField?
    @State private var opening: PlatformOpening?

    private var owner: String { boerse.clipboardOwner(itemID: item.id) }

    private var steps: [BoerseStep] {
        guard let facts = BoerseAssistant.facts(for: item, boerse: boerse, setup: BoerseSetup.load(), showPrice: showPrice,
                                                confirmed: confirmed, edits: edits, editsOwner: editsOwner) else { return [] }
        return BoerseAssistant.steps(for: boerse, facts: facts)
    }

    var body: some View {
        let style = SurfaceStyle.current
        let steps = self.steps
        let action = BoerseAssistant.mainAction(steps: steps, next: next, listed: item.isListed(on: boerse.id))
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("boerse.assist.title", boerse.name))
                    .textRole(.title)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("boerse.assist.lead", boerse.name))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                if boerse.setsTitleItself {
                    Text(T("boerse.assist.aiTitle", boerse.name))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let opening, opening != .app {
                    openingNotice(opening, style: style)
                }
                mainButton(action, style: style)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                        if index > 0 { Divider() }
                        stepRow(step, done: isCopied(step, in: steps), style: style)
                    }
                }
                .surfaceCard()
                Toggle(isOn: Binding(get: { item.isListed(on: boerse.id) }, set: { setListed($0) })) {
                    Text(T("boerse.assist.listedToggle", boerse.name))
                        .textRole(.bodyStrong)
                        .foregroundColor(style.primaryText.color)
                }
                .tint(style.accent.color)
                .frame(minHeight: 44)
                Text(T("boerse.assist.privacy", Int(BoerseClipboard.lifetime / 60)))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, style.spacing.m)
            .padding(.vertical, style.spacing.l)
        }
        .background(style.background.color.ignoresSafeArea())
        .navigationTitle(boerse.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            next = BoerseProgress.next[owner] ?? 0
            // W-12: Liegt noch ein eigener Text eines anderen Teils oder einer anderen Börse darin, wird er entfernt.
            HandoverClipboard.enter(owner: owner)
        }
    }

    // MARK: Großer Knopf

    @ViewBuilder
    private func mainButton(_ action: BoerseAssistant.MainAction, style: SurfaceStyle) -> some View {
        switch action {
        case .copyAndOpen(let step, let first):
            SurfacePrimaryButton(action: { copyAndOpen(step, first: first) }) {
                Text(BoerseAssistant.mainTitle(action, boerse: boerse))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, style.spacing.s)
            }
        case .markListed:
            SurfacePrimaryButton(action: { setListed(true) }) {
                Label(BoerseAssistant.mainTitle(action, boerse: boerse), systemImage: "checkmark")
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, style.spacing.s)
            }
            TextButton(T("boerse.assist.again"), strong: false) { setNext(0) }
        case .done:
            Label(BoerseAssistant.mainTitle(action, boerse: boerse), systemImage: "checkmark.circle.fill")
                .textRole(.bodyStrong)
                .foregroundColor(style.accent.color)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
    }

    private func copyAndOpen(_ step: BoerseStep, first: Bool) {
        Haptics.tick()
        copy(step)
        // Das nächste Feld steht schon bereit, wenn der Verkäufer zurückkommt.
        setNext(next + 1)
        let item = self.item
        let boerse = self.boerse
        Task { @MainActor in
            // Anschluss WW-0072: Fotos vorbereiten, bevor die Börse das erste Mal öffnet. Bis dahin nicht angeschlossen.
            if first, let prepare = BoersePhotoHook.prepare { await prepare(item, boerse) }
            let result = await PlatformOpening.openOnDevice(boerse: boerse)
            opening = result
        }
    }

    private func copy(_ step: BoerseStep) {
        BoerseClipboard.copy(step.value, owner: owner)
        copiedField = step.field
    }

    private func setNext(_ value: Int) {
        next = value
        BoerseProgress.next[owner] = value
    }

    private func isCopied(_ step: BoerseStep, in steps: [BoerseStep]) -> Bool {
        guard step.copies, let index = BoerseAssistant.copySteps(steps).firstIndex(of: step) else { return false }
        return index < next
    }

    private func setListed(_ listed: Bool) {
        Haptics.tick()
        item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, boerse.id, listed: listed)
        if listed, item.stage < .listed {
            // Erstes „eingestellt“: das Teil gilt als online (wie „Ist das Inserat online?“), sonst nur speichern.
            markOnline(item, context: context)
        } else {
            try? context.save()
        }
    }

    // MARK: Zeilen

    private func stepRow(_ step: BoerseStep, done: Bool, style: SurfaceStyle) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                Text(BoerseAssistant.fieldName(step.field))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                if done {
                    Image(systemName: "checkmark")
                        .font(.footnote)
                        .foregroundColor(style.accent.color)
                        .accessibilityLabel(T("boerse.assist.copiedMark"))
                }
                Spacer(minLength: 0)
                if step.copies {
                    TextButton(copiedField == step.field ? T("boerse.assist.copied") : T("plan.copy"), systemImage: "doc.on.doc") {
                        Haptics.tick()
                        copy(step)
                    }
                    .accessibilityLabel(T("plan.copy.a11y", BoerseAssistant.fieldName(step.field)))
                }
            }
            Text(step.value)
                .textRole(step.copies ? .body : .bodyStrong)
                .foregroundColor(style.primaryText.color)
                .lineLimit(step.field == .description ? 6 : nil)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
            if !step.copies {
                Text(step.source == .boerseWord ? T("boerse.assist.tapWord", boerse.name)
                                                : T("boerse.assist.ownWord", boerse.name))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, style.spacing.s)
    }

    // MARK: App fehlt oder Öffnen klappte nicht

    private func openingNotice(_ opening: PlatformOpening, style: SurfaceStyle) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            if opening == .web {
                Text(T("share.appMissing.title", boerse.name))
                    .textRole(.bodyStrong)
                    .foregroundColor(style.primaryText.color)
                Text(T("share.appMissing.body", boerse.name))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                if let store = boerse.appStoreLink {
                    // Nur die feste Adresse des App-Store-Eintrags (`Boerse.appStoreLink`), keine Daten.
                    TextButton(T("boerse.assist.appStore"), systemImage: "arrow.down.app") {
                        UIApplication.shared.open(store)
                    }
                }
            } else {
                Text(T("boerse.assist.openFailed", boerse.name))
                    .textRole(.note)
                    .foregroundColor(style.primaryText.color)
            }
            TextButton(T("quiet.ok"), strong: false) { self.opening = nil }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .surfaceCard()
    }
}
