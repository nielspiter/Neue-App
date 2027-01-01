import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// WW-0071 (nur mit `NewSurface.isOn`): Karte im Teil aus dem Stapel. Je gewählter Börse (Einrichtung WW-0070) eine Zeile
/// mit Häkchen „eingestellt“; ein Tipper öffnet die Assistenten-Seite dieser Börse. Darunter „Börsen ändern“.
/// Ohne eigene Animationen (Bewegung nur über `WWMotion`; hier ändert sich nichts animiert).
struct BoerseAssistantCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Bindable var item: ClosetItem
    let confirmed: Set<String>
    let edits: [String: String]
    let editsOwner: UUID?
    /// WW-0074: weitere Aufnahme-Fotos (Ergebnisseite); aus dem Stapel heraus leer.
    var extraPhotos: [Data] = []
    /// Damit sich die Karte nach „Börsen ändern“ auffrischt (nur zum Beobachten, gelesen wird über `BoerseSetup.load`).
    @AppStorage(BoerseSetup.chosenKey) private var chosenRaw = ""
    @AppStorage(BoerseSetup.doneKey) private var setupDone = false
    /// WW-0186 (Bewertung 09:18 Nr. 6): Zählt hoch, wenn VoiceOver auf die Überschrift springen soll (nach „Andere Börse wählen“).
    var focusTick = 0
    @AccessibilityFocusState private var headerFocused: Bool

    var body: some View {
        // Liest beide gespeicherten Werte, damit sich die Karte nach einer Änderung im Profil sicher neu zeichnet.
        let _ = (chosenRaw, setupDone)
        let setup = BoerseSetup.load()
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("boerse.card.title"), systemImage: "doc.on.clipboard")
                    .font(theme.font(.body, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($headerFocused)
                    .onChange(of: focusTick) { _, _ in headerFocused = true }
                Text(T("boerse.card.lead"))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(setup.boersen) { boerse in
                        NavigationLink {
                            BoerseAssistantView(boerse: boerse, item: item, confirmed: confirmed, edits: edits,
                                                editsOwner: editsOwner, extraPhotos: extraPhotos)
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
        // WW-0186 (Bewertung 09:18 Nr. 5): dieselbe Regel wie die Häkchen-Tafel, auch für älteren Bestand.
        let listed = item.isAlreadyOn(boerse.id)
        // WW-0103: Name und Stand bei größter Schrift untereinander.
        let large = LargeType.stacks(dynamicTypeSize)
        let inner = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        return HStack(spacing: 12) {
            Image(systemName: listed ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(listed ? theme.accent : Color.quietText)
                .accessibilityHidden(true)
            inner {
                Text(boerse.name).font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
                if !large { Spacer(minLength: 8) }
                Text(listed ? T("boerse.card.listed") : T("boerse.card.open"))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
            }
            if large { Spacer(minLength: 0) }
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(Color.quietText)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// WW-0071 (nur mit `NewSurface.isOn`): Assistenten-Seite einer Börse. Oben der große Knopf („Titel kopieren und Vinted
/// öffnen“), darunter alle Felder in der Reihenfolge des Formulars der Börse, Auswahlfelder in den Wörtern der Börse.
/// Kopiert wird nur in die Zwischenablage dieses Geräts, mit Ablauf (`BoerseClipboard`); übertragen wird nichts.
struct BoerseAssistantView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// WW-0103: Beschreibung aufgeklappt („Mehr zeigen“).
    @State private var descriptionOpen = false
    @Environment(\.dismiss) private var dismissView
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    let boerse: Boerse
    @Bindable var item: ClosetItem
    let confirmed: Set<String>
    let edits: [String: String]
    let editsOwner: UUID?
    /// Weitere Fotos der Aufnahme (ohne das Hauptfoto), wo sie noch vorliegen (WW-0073). Aus dem Stapel heraus gibt es sie nicht
    /// mehr (ein Teil speichert nur ein Foto): Dann legt der Assistent das Übergabefoto des Teils ab.
    var extraPhotos: [Data] = []
    /// WW-0179: direkt geöffnet (nach „Inserat weitergeben“): Knopf „Andere Börse wählen“ führt zur Börsen-Karte zurück.
    var onOtherBoerse: (() -> Void)? = nil
    /// WW-0182: Merkt sich die Börse als „zuletzt benutzt“ (selbst gewählt); die Häkchen-Tafel setzt `false`.
    var remembersChoice = true
    /// WW-0215: „Änderung übernehmen“: nur die seit der Übergabe geänderten Felder (nur mit Vorschau „Anzeige je Börse“).
    var onlyChanges = false

    /// Zuletzt mit dem großen Knopf kopiertes Feld (gespeichert in `BoerseProgress`, 24 Stunden).
    @State private var lastCopied: BoerseField?
    @State private var copiedField: BoerseField?
    @State private var opening: PlatformOpening?
    /// WW-0073: ruhiger Hinweis, wenn die Fotos nicht abgelegt werden konnten (die Börse öffnet trotzdem).
    @State private var photoNotice: QuietNotice?
    /// WW-0161: Ansage zum Öffnen, die erst bei der Rückkehr in die App kommt (Webseite außerhalb geöffnet).
    @State private var pendingOpenSay: String?
    @Environment(\.scenePhase) private var scenePhase

    private var owner: String { boerse.clipboardOwner(itemID: item.id) }

    /// WW-0227: „Änderung übernehmen“ mit Vorschau „Anzeige je Börse“: nur die geänderten Felder kopieren, kein Formular für
    /// eine neue Anzeige öffnen, am Ende „Bei <Börse> geändert“ (merkt den neuen Stand). Eigener Fortschritt, damit ein
    /// früheres Kopieren oder das Häkchen „eingestellt“ den Anfang nicht überspringt.
    private var updateMode: Bool { onlyChanges && PreviewFlag.ads.isOn }

    /// WW-0227: Felder, die seit der Übergabe weggefallen sind (bei der Börse von Hand löschen).
    private var removedSinceHandover: [BoerseField] {
        let current = item.helperPlan(boerse: boerse, setup: BoerseSetup.load(), showPrice: showPrice).steps
        if case .changed(_, let removed) = item.handoverKnowledge(current, on: boerse.id, photos: item.photoFingerprint) {
            return removed
        }
        return []
    }
    private var progressOwner: String { updateMode ? owner + "|update" : owner }

    @ViewBuilder
    private func updateButton(_ steps: [BoerseStep], next: Int, style: SurfaceStyle) -> some View {
        let copy = BoerseAssistant.copySteps(steps)
        if next >= 0, next < copy.count {
            SurfacePrimaryButton(action: { copyNext(copy[next]) }) {
                Text(BoerseAssistant.mainTitle(.copyOnly(copy[next]), boerse: boerse))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, style.spacing.s)
            }
            // Wer die Felder über die Zeilen kopiert hat, kann den neuen Stand auch hier merken.
            TextButton(T("assist.updated", boerse.name), systemImage: "checkmark", strong: false) { recordUpdated() }
        } else {
            SurfacePrimaryButton(action: { recordUpdated() }) {
                Label(T("assist.updated", boerse.name), systemImage: "checkmark")
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, style.spacing.s)
            }
            TextButton(T("boerse.assist.again"), strong: false) { remember(nil) }
        }
    }

    /// WW-0227: Änderung bei der Börse eingetragen: aktuellen Stand (alle Werte, Fotos) als übergeben merken.
    private func recordUpdated() {
        Haptics.tick()
        var snapshot = BoerseChanges.snapshot(item.helperPlan(boerse: boerse, setup: BoerseSetup.load(), showPrice: showPrice).steps)
        snapshot[BoerseChanges.photosKey] = item.photoFingerprint
        item.recordHandedOver(boerse.id, now: .now, values: snapshot)
        context.keep()
        remember(nil)
        Announce.say(T("assist.updated.done", boerse.name))
    }

    /// WW-0225: Nur die Fotos waren neu und sind bei der Börse ausgetauscht: aktuellen Stand als übergeben merken.
    private func recordPhotosSwapped() {
        var snapshot = BoerseChanges.snapshot(item.helperPlan(boerse: boerse, setup: BoerseSetup.load(), showPrice: showPrice).steps)
        snapshot[BoerseChanges.photosKey] = item.photoFingerprint
        item.recordHandedOver(boerse.id, now: .now, values: snapshot)
        context.keep()
        Announce.say(T("assist.photosSwapped.done"))
    }

    /// WW-0213: Die Anzeige hat sich seit dem Prüfen geändert (oder ist noch nie geprüft): nichts kopieren, erst prüfen.
    private func needsCheckCard(_ changed: [BoerseField], style: SurfaceStyle) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // WW-0235: schon einmal geprüft und seither geändert → „seit dem Prüfen geändert“ statt „noch nicht geprüft“.
            Text(T(item.draft(on: boerse.id)?.checkedValues == nil ? "assist.check.first" : "assist.check.changed", boerse.name))
                .textRole(.bodyStrong)
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if !changed.isEmpty {
                Text(T("assist.check.fields", changed.map(BoerseAssistant.fieldName).joined(separator: ", ")))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            NavigationLink {
                AdReviewView(item: item, start: boerse.id)
            } label: {
                Text(T("assist.check.open"))
            }
            .buttonStyle(SurfacePrimaryButtonStyle())
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// WW-0213 (Vorschau „Anzeige je Börse“): Plan aus der geprüften Anzeige dieser Börse; ohne Schalter `nil` (wie bisher).
    private var plan: BoerseHelperPlan? {
        guard PreviewFlag.ads.isOn else { return nil }
        return item.helperPlan(boerse: boerse, setup: BoerseSetup.load(), showPrice: showPrice, onlyChanges: onlyChanges)
    }

    private var steps: [BoerseStep] {
        switch plan {
        case .ready(let steps)?: return steps
        case .needsCheck?: return []
        case .legacy(let steps)? where onlyChanges: return steps
        default: return legacySteps
        }
    }

    private var legacySteps: [BoerseStep] {
        guard let facts = BoerseAssistant.facts(for: item, boerse: boerse, setup: BoerseSetup.load(), showPrice: showPrice,
                                                confirmed: confirmed, edits: edits, editsOwner: editsOwner) else { return [] }
        return BoerseAssistant.steps(for: boerse, facts: facts)
    }

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    var body: some View {
        let _ = previewWatch.signature
        let style = SurfaceStyle.current
        let plan = self.plan
        let steps = self.steps
        let mustCheck: [BoerseField]? = { if case .needsCheck(let changed)? = plan { return changed }; return nil }()
        let next = BoerseProgress.nextIndex(copySteps: BoerseAssistant.copySteps(steps), lastCopied: lastCopied,
                                            order: boerse.fields)
        let action = BoerseAssistant.mainAction(steps: steps, next: next, listed: item.isListed(on: boerse.id))
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("boerse.assist.title", boerse.name))
                    .textRole(.title)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                // WW-0243: Ohne Foto nichts von der Mediathek versprechen; sagen, dass die Fotos bei der Börse gewählt werden.
                Text(item.boersePhotos().isEmpty ? T("boerse.assist.lead.noPhoto", boerse.name) : T("boerse.assist.lead", boerse.name))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                // WW-0179: Nach dem direkten Öffnen bleibt jede andere Börse sichtbar mit einem Tipp erreichbar.
                if let onOtherBoerse {
                    TextButton(T("boerse.assist.other"), systemImage: "arrow.left.arrow.right") { onOtherBoerse() }
                }
                // WW-0081: Direkt bei eBay (nur sichtbar, wenn eBay-Schlüssel und Vermittler bereit sind).
                if boerse.id == .ebay, !updateMode { EbayConnectCard(item: item) }  // WW-0227: keine zweite Anzeige beim Ändern
                if boerse.setsTitleItself {
                    Text(T("boerse.assist.aiTitle", boerse.name))
                        .textRole(.note)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let photoNotice {
                    // WW-0164: Die Karte sagt sich nicht selbst an; die Ansage kommt verbunden mit dem Öffnen-Ergebnis.
                    QuietNoticeCard(notice: photoNotice, surfaced: true, announces: false) { action in
                        if action == .openSettings { ShareFailure.openSettings() } else { self.photoNotice = nil }
                    }
                }
                if let opening, opening != .app {
                    openingNotice(opening, style: style)
                }
                if onlyChanges, plan != nil, mustCheck == nil, !steps.isEmpty {
                    // WW-0220: Änderung in der bestehenden Anzeige, keine zweite anlegen.
                    Text(T("assist.existing", boerse.name))
                        .textRole(.bodyStrong)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    // WW-0225: Fotos auch neu: sagen, sonst gälten sie nach dem Übergeben stillschweigend als erledigt.
                    if item.photosChangedSinceHandover(on: boerse.id) {
                        Text(T("assist.photosToo"))
                            .textRole(.note)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if let mustCheck {
                    needsCheckCard(mustCheck, style: style)
                } else if steps.isEmpty, onlyChanges, plan != nil, item.photosChangedSinceHandover(on: boerse.id) {
                    // WW-0225: nur die Fotos sind neu. Mit „Fotos ausgetauscht“ merkt sich die App den neuen Stand (sonst bliebe
                    // „geändert: Fotos“ für immer stehen).
                    Text(T("assist.photosChanged", boerse.name))
                        .textRole(.body)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("assist.photosSwapped")) { recordPhotosSwapped() }
                        .buttonStyle(SurfacePrimaryButtonStyle())
                } else if steps.isEmpty, updateMode, !removedSinceHandover.isEmpty {
                    // WW-0227: Nur weggefallene Felder (z. B. Preis ausgeblendet): dort löschen, dann den neuen Stand merken.
                    Text(T("assist.removedOnly", boerse.name,
                           removedSinceHandover.map(BoerseAssistant.fieldName).joined(separator: ", ")))
                        .textRole(.body)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("assist.updated", boerse.name)) { recordUpdated() }
                        .buttonStyle(SurfacePrimaryButtonStyle())
                } else if steps.isEmpty, onlyChanges, plan != nil {
                    Text(T("assist.noChanges", boerse.name))
                        .textRole(.body)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                } else if steps.isEmpty {
                    // WW-0106: Ohne Auswertung gibt es nichts zu kopieren: eigener Hinweis mit Weg zurück statt leerer Karte.
                    QuietNoticeCard(notice: .assistantNoFacts(boerse: boerse.name), surfaced: true, announces: false) { _ in dismissView() }
                } else {
                if updateMode { updateButton(steps, next: next, style: style) } else { mainButton(action, style: style) }
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                        if index > 0 { Divider() }
                        stepRow(step, done: isCopied(step), style: style)
                    }
                }
                .surfaceCard()
                }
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
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active, let text = pendingOpenSay else { return }
            pendingOpenSay = nil
            Announce.sayAfterTransition(text)
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // WW-0179: Diese Börse ist jetzt die zuletzt benutzte (nächstes „Inserat weitergeben“ öffnet sie direkt).
            BoerseDirect.helperShown(boerse.id, remembersChoice: remembersChoice)
            // WW-0227: Beim Ändern immer beim ersten geänderten Feld anfangen (kein gemerkter Fortschritt, sonst könnten neu
            // geänderte Felder übersprungen und als übergeben gemerkt werden).
            lastCopied = updateMode ? nil : BoerseProgress.lastCopied(owner: progressOwner, now: .now)
            // W-12: Liegt noch ein eigener Text eines anderen Teils oder einer anderen Börse darin, wird er entfernt.
            HandoverClipboard.enter(owner: owner)
        }
    }

    // MARK: Großer Knopf

    @ViewBuilder
    private func mainButton(_ action: BoerseAssistant.MainAction, style: SurfaceStyle) -> some View {
        switch action {
        case .copyAndOpen(let step):
            SurfacePrimaryButton(action: { copyAndOpen(step) }) {
                Text(BoerseAssistant.mainTitle(action, boerse: boerse))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, style.spacing.s)
            }
        case .copyOnly(let step):
            SurfacePrimaryButton(action: { copyNext(step) }) {
                Text(BoerseAssistant.mainTitle(action, boerse: boerse))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, style.spacing.s)
            }
            // Kein erneutes Öffnen des Einstell-Links (neues, leeres Formular möglich): selbst zurückwechseln.
            Text(T("boerse.assist.switchBack", boerse.name))
                .textRole(.note)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        case .markListed:
            SurfacePrimaryButton(action: { setListed(true) }) {
                Label(BoerseAssistant.mainTitle(action, boerse: boerse), systemImage: "checkmark")
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, style.spacing.s)
            }
            TextButton(T("boerse.assist.again"), strong: false) { remember(nil) }
        case .done:
            Label(BoerseAssistant.mainTitle(action, boerse: boerse), systemImage: "checkmark.circle.fill")
                .textRole(.bodyStrong)
                .foregroundColor(style.accent.color)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
    }

    /// Erstes Feld: kopieren und die Börse öffnen (App, sonst Webseite).
    private func copyAndOpen(_ step: BoerseStep) {
        Haptics.tick()
        copy(step)
        // Das nächste Feld steht schon bereit, wenn der Verkäufer zurückkommt.
        remember(step.field)
        let item = self.item
        let boerse = self.boerse
        let more = extraPhotos
        // WW-0197: übergebene Feldwerte merken (für „Änderung übernehmen“). WW-0225: Bei „nur Geändertes“ trotzdem alle
        // aktuellen Werte merken (sonst gälten danach alle übrigen Felder als geändert), dazu der Fingerabdruck der Fotos.
        let full: [BoerseStep] = onlyChanges && plan != nil
            ? item.helperPlan(boerse: boerse, setup: BoerseSetup.load(), showPrice: showPrice).steps : steps
        var snapshot = BoerseChanges.snapshot(full.isEmpty ? steps : full)
        snapshot[BoerseChanges.photosKey] = item.photoFingerprint
        Task { @MainActor in
            // WW-0073: Fotos vorbereiten, bevor die Börse das erste Mal öffnet. Hinweis nur bei Zugriff verweigert oder Fehler.
            let outcome = await BoersePhotoHook.prepare(item: item, more: more)
            photoNotice = outcome.notice()
            let result = await PlatformOpening.openOnDevice(boerse: boerse)
            opening = result
            // WW-0194: Stand „An <Börse> übergeben“, nur wenn App oder Webseite der Börse wirklich aufging.
            // Inzwischen gelöscht: nichts mehr eintragen.
            if result != .failed, item.modelContext != nil, !item.isDeleted {
                item.recordHandedOver(boerse.id, now: .now, values: snapshot)
                context.keep()
            }
            // WW-0153/0164 (A19): eine verbundene Ansage aus Foto-Hinweis und Öffnen-Ergebnis. Ging die Webseite außerhalb
            // der App auf, kommt sie bei der Rückkehr (die App meldet beim Absprung womöglich noch „aktiv“).
            if let text = BoerseAssistantAnnounce.text(notice: photoNotice.map(Announce.noticeText), opening: result, boerse: boerse.name) {
                // WW-0166: Ging App oder Webseite auf, verlässt man die App: Ansage bei der Rückkehr.
                if BoerseAssistantAnnounce.speaksNow(opening: result) { Announce.say(text) } else { pendingOpenSay = text }
            }
        }
    }

    /// Weiteres Feld: nur kopieren. Eine Start-Adresse der Börsen-App ohne Formular ist nicht belegt, darum öffnet
    /// Wiederwert hier nichts (Gerätetest W-12).
    private func copyNext(_ step: BoerseStep) {
        Haptics.tick()
        copy(step)
        remember(step.field)
    }

    private func copy(_ step: BoerseStep) {
        BoerseClipboard.copy(step.value, owner: owner)
        copiedField = step.field
        // WW-0104: Wer nicht sieht, erfährt, dass kopiert wurde.
        Announce.say(Announce.copiedText(field: BoerseAssistant.fieldName(step.field)))
    }

    private func remember(_ field: BoerseField?) {
        lastCopied = field
        guard !updateMode else { return }
        BoerseProgress.save(field, owner: progressOwner, now: .now)
    }

    private func isCopied(_ step: BoerseStep) -> Bool {
        guard step.copies, let lastCopied, let last = boerse.fields.firstIndex(of: lastCopied),
              let position = boerse.fields.firstIndex(of: step.field) else { return false }
        return position <= last
    }

    private func setListed(_ listed: Bool) {
        Haptics.tick()
        item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, boerse.id, listed: listed)
        // WW-0085: auch als Anzeige je Börse mit Zeitpunkt festhalten.
        item.recordListed(boerse.id, listed: listed, now: .now)
        if listed, item.stage < .listed {
            // Erstes „eingestellt“: das Teil gilt als online (wie „Ist das Inserat online?“), sonst nur speichern.
            markOnline(item, context: context)
        } else {
            context.keep()
        }
    }

    // MARK: Zeilen

    private func stepRow(_ step: BoerseStep, done: Bool, style: SurfaceStyle) -> some View {
        // WW-0103: Feldname und „Kopieren“ bei größter Schrift untereinander.
        let large = LargeType.stacks(dynamicTypeSize)
        let head = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: style.spacing.xs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: style.spacing.s))
        let isDescription = step.field == .description
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            head {
                Text(BoerseAssistant.fieldName(step.field))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                if done {
                    Image(systemName: "checkmark")
                        .font(.footnote)
                        .foregroundColor(style.accent.color)
                        .accessibilityLabel(T("boerse.assist.copiedMark"))
                }
                if !large { Spacer(minLength: 0) }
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
                .lineLimit(LargeType.lineLimit(isDescription: isDescription, expanded: descriptionOpen))
                .fixedSize(horizontal: false, vertical: true)
            // WW-0103: Der Verkäufer sieht, was er kopiert: lange Beschreibung mit „Mehr zeigen“ statt fester Grenze.
            if isDescription, LargeType.offersMore(step.value) {
                TextButton(T(descriptionOpen ? "boerse.assist.less" : "boerse.assist.more")) {
                    Haptics.tick()
                    descriptionOpen.toggle()
                }
            }
            if !step.copies {
                Text(hint(for: step))
                    .textRole(.note)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, style.spacing.s)
    }

    /// Hinweis unter einem Feld, das nicht kopiert wird.
    private func hint(for step: BoerseStep) -> String {
        if BoerseAssistant.copyFields.contains(step.field) { return T("boerse.assist.notCopied", boerse.name) }
        switch step.source {
        case .boerseWord: return T("boerse.assist.tapWord", boerse.name)
        case .boerseWordUnverified: return T("boerse.assist.probableWord", boerse.name)
        case .appText: return T("boerse.assist.ownWord", boerse.name)
        case .aiSuggestion: return T("boerse.assist.aiCategory", boerse.name)
        }
    }

    // MARK: App fehlt oder Öffnen klappte nicht

    private func openingNotice(_ opening: PlatformOpening, style: SurfaceStyle) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            if opening == .web {
                Text(T("boerse.assist.appNotOpened", boerse.name))
                    .textRole(.bodyStrong)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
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

/// WW-0164: Was VoiceOver nach dem Antippen von „Fotos ablegen und Börse öffnen“ hört (reine Regel für Tests).
enum BoerseAssistantAnnounce {
    /// WW-0166/0180: Ging nichts auf, bleibt die App vorn: sofort sagen. Öffnete App oder Webseite, verlässt man die
    /// App: erst bei der Rückkehr sagen.
    static func speaksNow(opening: PlatformOpening) -> Bool { opening == .failed }

    static func text(notice: String?, opening: PlatformOpening, boerse: String) -> String? {
        let open: String?
        switch opening {
        case .app: open = nil
        case .web: open = T("boerse.assist.appNotOpened", boerse)
        case .failed: open = T("boerse.assist.openFailed", boerse)
        }
        let text = Announce.sentences([notice, open])  // WW-0170: kein doppelter Punkt
        return text.isEmpty ? nil : text
    }
}
