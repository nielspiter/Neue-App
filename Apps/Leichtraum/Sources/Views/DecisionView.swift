import SwiftUI
import SwiftData
import PhotoCore

/// Ein Ding in einer Liste: Name, unsicher erkannt, Stand rechts.
struct ItemLine: View {
    let item: PlanItem
    /// Raum dazu, wenn die Liste mehrere Räume zeigt.
    var spaceName: String?

    var body: some View {
        ValueRow(title: item.name, detail: detail, value: state)
    }

    private var detail: String? {
        let parts = [spaceName, item.sure ? nil : T("item.unsure")].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private var state: String {
        guard let decision = item.decision else { return T("decide") }
        if decision == .keep { return T("decision.keep.gone") }
        return item.isDone ? decision.gone : decision.todo
    }
}

/// Ein Ding je Seite: im Foto hervorgehoben, Frage, vier Stapel als Flächen. Entscheiden tut der Mensch; danach geht es weiter, Zurücknehmen geht 5 Sekunden lang.
struct DecisionView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BadgeStore.self) private var badges
    let space: Space
    let startID: String

    @State private var currentID: String?
    @State private var isFinished = false
    @State private var undo: Undo?
    @State private var saveFailed = false
    /// Wann die Seite zuletzt zum nächsten Ding gewechselt hat.
    @State private var turnedAt = Date.distantPast

    private struct Undo: Equatable {
        let token = UUID()
        let before: PlanItem
        let text: String
    }

    private var item: PlanItem? {
        let id = currentID ?? startID
        return space.items.first { $0.id == id }
    }

    /// Der zweite Tipp eines Doppeltipps trifft schon das nächste Ding, das noch niemand gelesen hat. Er zählt nicht.
    nonisolated static func isDoubleTap(since turn: Date, now: Date = .now) -> Bool {
        let gap: TimeInterval = now.timeIntervalSince(turn)
        return gap >= 0 && gap < 0.4
    }

    var body: some View {
        // In einem anderen Reiter gelöscht: Seine Felder darf niemand mehr lesen.
        if space.isGone {
            Color.clear.onAppear { dismiss() }
        } else {
            content
        }
    }

    private var content: some View {
        ScrollView {
            if isFinished {
                finished
            } else if let item {
                page(item)
            }
        }
        .subHeader(isFinished ? space.name : item?.name ?? space.name)
        .leichtPage()
        .safeAreaInset(edge: .bottom, spacing: 0) { bottom }
        .saveAlert($saveFailed)
        .task(id: undo?.token) {
            // Mit VoiceOver bleibt „Zurücknehmen“ stehen: Fünf Sekunden reichen nicht, um hinzufinden.
            guard undo != nil, !UIAccessibility.isVoiceOverRunning else { return }
            try? await Task.sleep(for: .seconds(5))
            if !Task.isCancelled { withAnimation(.easeInOut(duration: 0.2)) { undo = nil } }
        }
    }

    private func page(_ item: PlanItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let image = PhotoStore.sharp(space.beforePhoto) {
                WithCutout(item: item, space: space) { cutout in
                    FocusPhoto(image: image, box: item.box ?? space.zones.first { $0.name == item.zone }?.box, highlights: item.box != nil,
                               cutout: cutout, height: 208)
                }
                .id(item.id)
            }
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: item.question.isEmpty ? T("decide.fallback") : item.question).padding(.top, 14)
                if !item.sure {
                    Text(TimeText.sentence(T("item.unsure"))).font(.subheadline).foregroundStyle(Style.mute).padding(.top, 6)
                }
                if let care = item.care {
                    Text(care.note).font(.body).foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                }
                if !item.reason.isEmpty {
                    Text(TimeText.sentence(item.reason)).font(.body).foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                }
                choices(item).padding(.top, 16)
                notes(item)
            }
            .padding(.horizontal, Style.gutter)
        }
        .padding(.bottom, 28)
    }

    /// Zwei mal zwei Flächen, in größter Schrift untereinander.
    private func choices(_ item: PlanItem) -> some View {
        let count = typeSize.isAccessibilitySize ? 1 : 2
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: count), spacing: 10) {
            ForEach(Decision.allCases) { decision in tile(item, decision) }
        }
    }

    /// Gelb ist der Vorschlag, solange nichts entschieden ist. Danach trägt die eigene Wahl Rand und Haken.
    private func tile(_ item: PlanItem, _ decision: Decision) -> some View {
        let isChosen = item.decision == decision
        let isSuggested = item.shownSuggestion == decision
        let isYellow = isSuggested && item.decision == nil
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        return Button { choose(item, decision) } label: {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(decision.title).font(.body.weight(.semibold))
                    if isSuggested { Text(T("item.suggested")).font(.subheadline) }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                Spacer(minLength: 0)
                if isChosen { Image(systemName: "checkmark").font(.body.weight(.semibold)).accessibilityHidden(true) }
            }
            .foregroundStyle(isYellow ? Style.onYellow : Style.ink)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 78)
            .background(isYellow ? Style.yellow : Style.soft, in: shape)
            .overlay { if isChosen { shape.strokeBorder(Style.ink, lineWidth: 2) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    @ViewBuilder
    private func notes(_ item: PlanItem) -> some View {
        if item.worthALook {
            Text(T("item.worth")).font(.subheadline).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
        if let decision = item.decision {
            Button { space.toggleDone(itemID: item.id); Haptics.tick(); save() } label: {
                HStack(spacing: 12) {
                    CheckCircle(isOn: item.isDone)
                    Text(decision.doneLabel).font(.body).foregroundStyle(Style.ink)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(item.isDone ? .isSelected : [])
            .padding(.top, 12)
        } else if let following = waiting(after: item.id).first {
            let count = waiting(after: item.id).count
            Text(count == 1 ? T("decide.then.one", following.name) : T("decide.then", count, following.name))
                .font(.subheadline).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
    }

    private var finished: some View {
        VStack(alignment: .leading, spacing: 10) {
            PageTitle(text: T("decide.all.title")).padding(.top, 14)
            Text(T("decide.all.sub")).font(.body).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Style.gutter)
    }

    private var bottom: some View {
        VStack(spacing: 12) {
            if let undo {
                UndoLine(text: undo.text) { takeBack(undo) }.transition(.opacity)
            }
            if isFinished { Button(T("after.done")) { dismiss() }.buttonStyle(.yellow) }
        }
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, undo != nil || isFinished ? 12 : 0)
        .frame(maxWidth: .infinity)
        .background(Style.page, ignoresSafeAreaEdges: .bottom)
    }

    /// Unentschiedene Dinge, zuerst die nach dem gerade gezeigten.
    private func waiting(after id: String) -> [PlanItem] {
        let items = space.items
        let index = items.firstIndex { $0.id == id } ?? 0
        return (items.dropFirst(index + 1) + items.prefix(index)).filter { $0.decision == nil }
    }

    private func choose(_ item: PlanItem, _ decision: Decision) {
        guard !Self.isDoubleTap(since: turnedAt) else { return }
        Haptics.tick()
        let wasOpen = item.decision == nil
        space.decide(item.id, decision)
        save()
        guard wasOpen else { return }
        turnedAt = .now
        withAnimation(.easeInOut(duration: 0.25)) {
            undo = Undo(before: item, text: T("decide.undo.text", item.name, decision.title))
            if let next = waiting(after: item.id).first { currentID = next.id } else { isFinished = true }
        }
    }

    private func takeBack(_ undo: Undo) {
        space.restore(undo.before)
        save()
        withAnimation(.easeInOut(duration: 0.25)) {
            currentID = undo.before.id
            isFinished = false
            self.undo = nil
        }
    }

    private func save() {
        if !context.keep() { saveFailed = true }
        Achievements.evaluate(context: context, badges: badges)
    }
}
