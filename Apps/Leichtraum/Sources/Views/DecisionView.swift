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

/// Ein Ding je Seite: Ausschnitt, Frage, vier Stapel. Entscheiden tut der Mensch; danach geht es weiter, Zurücknehmen geht 5 Sekunden lang.
struct DecisionView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    let space: Space
    let startID: String

    @State private var currentID: String?
    @State private var isFinished = false
    @State private var undo: Undo?

    private struct Undo: Equatable {
        let token = UUID()
        let before: PlanItem
        let text: String
    }

    private var item: PlanItem? {
        let id = currentID ?? startID
        return space.items.first { $0.id == id }
    }

    var body: some View {
        ScrollView {
            if isFinished {
                finished
            } else if let item {
                page(item)
            }
        }
        .leichtPage()
        .safeAreaInset(edge: .bottom, spacing: 0) { bottom }
        .navigationTitle(isFinished ? space.name : item?.name ?? space.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Style.page, for: .navigationBar)
        .task(id: undo?.token) {
            guard undo != nil else { return }
            try? await Task.sleep(for: .seconds(5))
            if !Task.isCancelled { withAnimation(.easeInOut(duration: 0.2)) { undo = nil } }
        }
    }

    private func page(_ item: PlanItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let image = PhotoStore.image(space.beforePhoto) {
                FocusPhoto(image: image, box: item.box ?? space.zones.first { $0.name == item.zone }?.box, highlights: item.box != nil, height: 230)
            }
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: item.question.isEmpty ? T("decide.fallback") : item.question).padding(.top, 14)
                if !item.sure {
                    Text(TimeText.sentence(T("item.unsure"))).font(.subheadline).foregroundStyle(Style.mute).padding(.top, 6)
                }
                VStack(spacing: 0) {
                    ForEach(Decision.allCases) { decision in
                        if decision != .keep { Hairline() }
                        row(item, decision)
                    }
                }
                .padding(.top, 12)
                notes(item)
            }
            .padding(.horizontal, Style.gutter)
        }
        .padding(.bottom, 28)
    }

    private func row(_ item: PlanItem, _ decision: Decision) -> some View {
        let isChosen = item.decision == decision
        return Button { choose(item, decision) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(decision.title).font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                    if item.suggestion == decision {
                        Text(item.reason.isEmpty ? T("item.suggested") : T("item.hint", item.reason)).font(.subheadline).foregroundStyle(Style.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: isChosen ? "checkmark" : "chevron.right")
                    .font(isChosen ? .body.weight(.semibold) : .footnote.weight(.semibold))
                    .foregroundStyle(isChosen ? Style.ink : Style.mute)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 62)
            .contentShape(Rectangle())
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
                HStack(spacing: 12) {
                    Text(undo.text).font(.subheadline).foregroundStyle(Style.ink).lineLimit(2)
                    Spacer(minLength: 0)
                    Button(T("decide.undo")) { takeBack(undo) }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Style.ink)
                        .frame(minHeight: 44)
                }
                .padding(.horizontal, 16)
                .background(Style.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .transition(.opacity)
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
        Haptics.tick()
        let wasOpen = item.decision == nil
        space.decide(item.id, decision)
        save()
        guard wasOpen else { return }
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
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
    }
}
