import SwiftUI
import SwiftData
import PhotoCore

/// Eine Zutat allein: das Wort mit seinem Abstand zur Kante, darunter Datum, Menge und was damit geschehen ist.
struct ItemPage: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Bindable var item: PantryItem
    @State private var name: String
    @State private var date: Date

    init(item: PantryItem) {
        self.item = item
        _name = State(initialValue: item.name)
        _date = State(initialValue: item.useBy)
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var days: Int { item.daysLeft() }
    private var rot: CGFloat { Kante.rotBreite(gross: isLarge) }
    /// Rot ist nur „heute“ (oder schon drüber). Davor ist die Kante grau.
    private var isDue: Bool { days <= 0 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                scene
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge { Text(Tage.lang(days)).font(.title2.weight(.semibold)).padding(.bottom, 8) }
                    Text(dueText).font(.title2.weight(.semibold))
                    Text(noteText).font(.subheadline).foregroundStyle(Kante.grau).padding(.top, 4)
                    if item.category == "meat_fish" { Warnung(text: T("pantry.meatWarn.long")).padding(.top, 12) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Kante.rand)
                .padding(.top, 24)
                fields.padding(.horizontal, Kante.rand).padding(.top, 16)
                if isLarge { buttons }
            }
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .seite()
        .safeAreaInset(edge: .bottom, spacing: 0) { if !isLarge { buttons.background(Kante.grund) } }
        .onDisappear(perform: store)
    }

    // MARK: Bild

    private var scene: some View {
        VStack(alignment: .leading, spacing: 0) {
            RunderKnopf(symbol: "xmark", label: T("common.close")) { dismiss() }
                .padding(.leading, Kante.rand)
                .padding(.top, 8)
            word.frame(height: 160, alignment: .bottom).zIndex(1)
            Brett(dicke: 7).padding(.trailing, rot)
        }
        .overlay(alignment: .bottomTrailing) {
            if !isLarge {
                Text(Tage.kurz(days)).font(.body.weight(.semibold)).foregroundStyle(isDue ? Color.white : Kante.tinte)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal, 6)
                    .frame(width: rot)
                    .padding(.bottom, 14)
                    .accessibilityHidden(true)
            }
        }
        .background(alignment: .trailing) { (isDue ? Kante.rot : Kante.flaeche).frame(width: rot) }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var word: some View {
        let room = Kante.breite - rot - Kante.rand
        if isDue {
            let size = Kante.passend(item.name, 60, platz: room)
            KippWort(name: item.name, groesse: size, kante: rot, hoechsterUeberstand: 80, zeilen: isLarge ? 3 : 1, ganzerBuchstabe: isLarge)
                .accessibilityAddTraits(.isHeader)
        } else {
            let fit = Kante.einzeln(breiteBei92: Kante.wortBreite(item.name, 92), tage: days, platz: room)
            Text(item.name)
                .font(.system(size: fit.groesse, weight: .semibold))
                .tracking(-0.025 * fit.groesse)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.bottom, -0.12 * fit.groesse)
                .padding(.leading, Kante.rand)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, rot + fit.abstand)
                .accessibilityAddTraits(.isHeader)
                .accessibilityValue(Tage.lang(days))
        }
    }

    // MARK: Angaben

    private var dueText: String {
        let day = item.useBy.formatted(.dateTime.weekday(.wide).day().month(.wide))
        return T(days < 0 ? "item.over" : "item.due", day)
    }

    private var noteText: String { T(item.isEstimate ? "item.note.estimate" : "item.note.own") }

    private var fields: some View {
        VStack(alignment: .leading, spacing: 0) {
            Linie()
            Button {
                PantryActions.extend(item, context: context)
                date = item.useBy
            } label: {
                HStack {
                    Text(T("pantry.extend"))
                    Spacer()
                    Image(systemName: "plus").foregroundStyle(Kante.grau).accessibilityHidden(true)
                }
                .frame(minHeight: 57)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Linie()
            field(T("pantry.edit.date")) {
                DatePicker(T("pantry.edit.date"), selection: $date, displayedComponents: .date).labelsHidden().tint(Kante.tinte)
            }
            Linie()
            field(T("item.amount")) {
                TextField(T("pantry.add.amount"), text: $item.amount).multilineTextAlignment(isLarge ? .leading : .trailing)
            }
            Linie()
            field(T("item.name")) {
                TextField(T("item.name"), text: $name).multilineTextAlignment(isLarge ? .leading : .trailing)
            }
            Linie()
            DisclosureGroup {
                Text(T("pantry.dates.body")).font(.subheadline).foregroundStyle(Kante.grau)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 8)
            } label: {
                Text(T("pantry.dates.title")).foregroundStyle(Kante.tinte).multilineTextAlignment(.leading)
            }
            // Pfeile sind überall grau.
            .tint(Kante.grau)
            .frame(minHeight: 57)
        }
        .font(.body)
        .submitLabel(.done)
        .onChange(of: date) { _, new in
            guard !Calendar.current.isDate(new, inSameDayAs: item.useBy) else { return }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                item.useBy = new
                item.isEstimate = false
            }
        }
    }

    @ViewBuilder
    private func field<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        if isLarge {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                content().foregroundStyle(Kante.grau)
            }
            .padding(.vertical, 12)
        } else {
            HStack(spacing: 12) {
                Text(title)
                Spacer(minLength: 0)
                content().foregroundStyle(Kante.grau)
            }
            .frame(minHeight: 57)
        }
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            Button(T("pantry.wasted")) { finish(used: false) }.buttonStyle(KantenKnopf(hell: true))
            Button(T("pantry.used")) { finish(used: true) }.buttonStyle(KantenKnopf())
        }
        .padding(.horizontal, Kante.rand)
        .padding(.vertical, 12)
    }

    private func finish(used: Bool) {
        PantryActions.mark(item, used: used, context: context)
        dismiss()
    }

    private func store() {
        // Ein leerer Name wird nicht übernommen.
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, trimmed != item.name { item.name = trimmed }
        PantryActions.save(context)
    }
}

/// Etwas von Hand in den Kühlschrank legen.
struct AddItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name = ""
    @State private var amount = ""
    @State private var days = 3
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var category: String { Pantry.category(forName: trimmed) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(text: T("fridge.add"), size: 28).padding(.bottom, 16)
                TextField(T("pantry.add.name"), text: $name).focused($focused).font(.title3).frame(minHeight: 56)
                Linie()
                TextField(T("pantry.add.amount"), text: $amount).frame(minHeight: 56)
                Linie()
                Stepper(days == 1 ? T("pantry.add.days.one") : T("pantry.add.days", days), value: $days, in: 0...60).frame(minHeight: 56)
                if category == "meat_fish" { Warnung(text: T("pantry.meatWarn.long")).padding(.vertical, 8) }
                Button(T("fridge.add.button")) { add() }
                    .buttonStyle(KantenKnopf())
                    .disabled(trimmed.isEmpty)
                    .padding(.top, 16)
                Button(T("common.cancel")) { dismiss() }
                    .buttonStyle(KantenKnopf(hell: true))
                    .padding(.top, 10)
            }
            .submitLabel(.done)
            .padding(Kante.rand)
            .padding(.top, 8)
        }
        .foregroundStyle(Kante.tinte)
        .background(Kante.grund.ignoresSafeArea())
        .onAppear { focused = true }
    }

    private func add() {
        let useBy = Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now
        context.insert(PantryItem(name: trimmed, amount: amount.trimmingCharacters(in: .whitespacesAndNewlines),
                                  category: category, useBy: useBy, estValue: 0, isEstimate: false))
        PantryActions.save(context)
        dismiss()
    }
}
