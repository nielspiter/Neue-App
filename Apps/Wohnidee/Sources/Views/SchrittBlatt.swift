import SwiftUI
import UIKit
import PhotoCore

/// Ein Schritt zum Ansehen: oben seine Stelle im eigenen Foto und in der Strecke, darunter worauf es ankommt,
/// Suchwörter zum Kopieren, eigene Maße und Notizen. „Bearbeiten“ öffnet alles andere.
struct SchrittBlatt: View {
    let target: StepTarget
    let onChange: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    @State private var note: String
    @State private var isEditing = false
    @State private var isCopied = false
    /// Der Schritt wurde im Bearbeiten gelöscht: nichts mehr speichern, seine Nummer gehört jetzt dem nächsten.
    @State private var isGone = false

    init(target: StepTarget, onChange: @escaping () -> Void) {
        self.target = target
        self.onChange = onChange
        _note = State(initialValue: SchrittBlatt.change(target)?.note ?? "")
    }

    private static func change(_ target: StepTarget) -> InteriorProposal.Change? {
        guard let index = target.index, let changes = target.room.proposal?.changes, changes.indices.contains(index) else { return nil }
        return changes[index]
    }

    var body: some View {
        VStack(spacing: 0) {
            if !showsPlace { controls(isOnPhoto: false).padding(.bottom, 8) }
            ScrollView {
                if !isGone, let change = Self.change(target) {
                    VStack(spacing: 0) {
                        if showsPlace { place }
                        page(change)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .grundrissScreen()
        .onDisappear(perform: saveNote)
        // Wird die App im Hintergrund beendet, ist die getippte Notiz schon gesichert.
        .onChange(of: scenePhase) { _, phase in if phase != .active { saveNote() } }
        .sheet(isPresented: $isEditing) {
            StepEditor(target: target, onDone: edited, onDelete: {
                isGone = true
                dismiss()
            })
        }
    }

    /// Mit Foto und bekannter Stelle; in größter Schrift stehen Name und Preis zuerst.
    private var showsPlace: Bool {
        guard !isGone, !typeSize.isAccessibilitySize, let spot = Self.change(target)?.spot else { return false }
        return spot.isVisible && target.room.stageImage != nil
    }

    /// Wo der Schritt im Zimmer passiert und wie viel vom Budget er braucht.
    private var place: some View {
        VStack(spacing: 0) {
            RoomHero(room: target.room, selected: target.index, marks: .selected, height: 230, topBlocked: 68)
                .overlay(alignment: .top) { controls(isOnPhoto: true) }
            Budgetstrecke(changes: target.room.proposal?.changes ?? [], budget: target.room.budget, done: target.room.done,
                          selected: target.index)
        }
        .padding(.bottom, 16)
    }

    private func controls(isOnPhoto: Bool) -> some View {
        HStack {
            RundKnopf(symbol: "xmark", label: coreText("common.close"), isOnPhoto: isOnPhoto) { dismiss() }
            Spacer(minLength: 12)
            // Auf dem Foto bleibt nur das Kreuz: „Bearbeiten“ steht dort bei den Angaben, die es ändert.
            if !isOnPhoto { editButton }
        }
        .padding(.horizontal, Grundriss.gutter)
        .padding(.top, 16)
    }

    private var editButton: some View {
        Button {
            saveNote()
            isEditing = true
        } label: {
            Text(T("step.change"))
                .font(showsPlace ? Grundriss.strong : Grundriss.body)
                .foregroundStyle(Grundriss.ink)
                .lineLimit(1)
                .frame(minHeight: PremiumMetrics.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityIdentifier("step.change")
    }

    /// Name und Preis, daneben ein Beispiel für das gesuchte Stück.
    private func head(_ change: InteriorProposal.Change) -> some View {
        let piece = typeSize.isAccessibilitySize ? nil : Musterstueck.passend(zu: change, room: target.room.proposal?.room.kind)
        return HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                GrundrissTitle(title: change.title, font: piece == nil ? Grundriss.title : Grundriss.page)
                Text(price(change)).font(Grundriss.body).foregroundStyle(Grundriss.mute)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let piece { MusterKarte(piece: piece) }
        }
    }

    private func page(_ change: InteriorProposal.Change) -> some View {
        VStack(alignment: .leading, spacing: 28) {
            head(change)
            VStack(alignment: .leading, spacing: 6) {
                if !change.detail.isEmpty {
                    Abschnitt(T("step.look"))
                    Text(change.detail).font(Grundriss.body)
                }
                HStack(alignment: .center, spacing: 12) {
                    Text(change.facts).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    if showsPlace {
                        Spacer(minLength: 0)
                        editButton
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            SicherheitsZeilen(hints: Sicherheit.hints(for: change, isFacade: target.room.tool == .exterior))
            if change.isPurchase { search(change.title) }
            VStack(alignment: .leading, spacing: 8) {
                Abschnitt(T("step.own"))
                TextField(T("step.own.placeholder"), text: $note, axis: .vertical)
                    .font(Grundriss.body)
                    .lineLimit(1...6)
                    .padding(16)
                    .frame(minHeight: 54)
                    .grundrissBox()
                    .accessibilityLabel(T("step.own"))
                    .accessibilityIdentifier("step.own")
            }
        }
        .padding(.horizontal, Grundriss.gutter)
        .padding(.top, 8)
        .padding(.bottom, PremiumMetrics.section)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func price(_ change: InteriorProposal.Change) -> String {
        if let paid = change.paid { return T("step.paid.v", paid.euro) }
        return change.isPurchase ? change.estimateText : change.priceText
    }

    /// Die App öffnet selbst keinen Shop: Die Wörter gehen nur in die Zwischenablage.
    private func search(_ words: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Abschnitt(T("step.search"))
            AdaptiveRow(alignment: .center, spacing: 12) {
                Text(words).font(Grundriss.body).textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button {
                    UIPasteboard.general.string = words
                    Haptics.success()
                    isCopied = true
                } label: {
                    Text(isCopied ? T("step.copied") : T("step.copy")).font(Grundriss.strong)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .fixedSize()
                .accessibilityIdentifier("step.copy")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .grundrissBox()
        }
    }

    private func edited() {
        note = Self.change(target)?.note ?? ""
        isCopied = false
        onChange()
    }

    private func saveNote() {
        guard !isGone, let index = target.index, var change = Self.change(target) else { return }
        let clean = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean != change.note ?? "" else { return }
        change.note = clean.isEmpty ? nil : clean
        target.room.replaceStep(at: index, with: change)
        onChange()
    }
}

/// Kommt beim Abhaken, wenn der Schritt etwas kostet: einmal nach dem bezahlten Preis fragen. Das Feld darf leer bleiben.
struct BezahltBlatt: View {
    let target: StepTarget
    /// Hakt den Schritt ab; aus der Einkaufsliste gilt er nur als gekauft.
    var ticksStep = true
    /// Nach dem Festhalten; erst hier wird abgehakt. Abbrechen lässt alles, wie es war.
    let onDone: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var amount = ""
    @State private var asksDiscard = false

    private var change: InteriorProposal.Change? {
        guard let index = target.index, let changes = target.room.proposal?.changes, changes.indices.contains(index) else { return nil }
        return changes[index]
    }

    private var hasAmount: Bool { StepEditor.amount(amount) != nil }

    private var showsBudget: Bool { target.room.budget > 0 && change != nil }

    private var detents: Set<PresentationDetent> {
        if typeSize.isAccessibilitySize { return [.large] }
        return showsBudget ? [.fraction(0.62), .large] : [.medium, .large]
    }

    /// Was der eingetippte Preis für das Budget bedeutet, noch vor dem Abhaken.
    private var budget: some View {
        let room = target.room
        let index = target.index ?? 0
        return BudgetVorschau(changes: room.changes(paying: StepEditor.amount(amount), at: index), budget: room.budget,
                              done: ticksStep ? room.done.union([index]) : room.done, selected: ticksStep ? nil : index, isWide: true)
    }

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(leading: .init(title: T("common.cancel")) { if hasAmount { asksDiscard = true } else { dismiss() } }).padding(.top, 16)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 8) {
                        GrundrissTitle(title: T("paid.title"), font: Grundriss.name)
                        if let change {
                            Text(change.isUnpriced ? change.title + ", " + change.priceText : T("paid.d", change.title, change.priceText)).font(Grundriss.body).foregroundStyle(Grundriss.mute)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        HStack(spacing: 8) {
                            TextField("", text: $amount)
                                .keyboardType(.decimalPad)
                                .accessibilityLabel(T("paid.title"))
                                .accessibilityIdentifier("paid.amount")
                            Text("€").foregroundStyle(Grundriss.mute).accessibilityHidden(true)
                        }
                        .font(.custom(Grundriss.regularFont, size: 34, relativeTo: .title))
                        .padding(.horizontal, 16)
                        .frame(minHeight: 72)
                        .grundrissBox()
                        .padding(.top, 12)
                        Text(T("paid.optional")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, Grundriss.gutter)
                    .padding(.top, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if showsBudget { budget.padding(.top, 20) }
                }
                .rollEnde()
                .padding(.bottom, 12)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .festerFuss {
            Button(T("plan.tick")) {
                if let index = target.index { target.room.recordPrice(StepEditor.amount(amount), at: index) }
                dismiss()
                onDone()
            }
            .buttonStyle(.grundrissDone)
            .accessibilityIdentifier("paid.done")
        }
        .grundrissScreen()
        .ungesichert(hasAmount, asks: $asksDiscard) { dismiss() }
        .presentationDetents(detents)
        .onAppear { if UserDefaults.standard.string(forKey: "shotStart") == "bezahlt" { amount = "240" } }
    }
}
