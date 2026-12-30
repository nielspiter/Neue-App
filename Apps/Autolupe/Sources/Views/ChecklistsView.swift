import SwiftUI
import PhotoCore

/// Checklisten zum Abhaken vor Ort: kurze Zeile, großer Kreis. Tipp auf den Kreis hakt ab, Tipp auf den Text zeigt,
/// worauf genau zu achten ist. Häkchen je Auto der Garage.
struct ChecklistsView: View {
    @Environment(GarageStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var openKey: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Lupe.groupGap) {
                    head
                    ForEach(Checklist.allCases) { list in
                        section(list)
                    }
                    Text(T("lists.legal")).lupe(.note).foregroundStyle(Lupe.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Lupe.margin)
                .padding(.top, 12)
                .padding(.bottom, Lupe.groupGap)
            }
            .lupeTopBar()
            .lupeScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            if UserDefaults.standard.bool(forKey: "shotOpenFinding") { openKey = Checklist.drive.itemKeys.first }
        }
    }

    /// Titel und klein daneben das Auto, für das die Häkchen gelten. Die Liste beginnt gleich darunter.
    private var head: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                TitleText(text: T("tab.lists"))
                Text(store.currentCar?.displayName ?? T("lists.general")).lupe(.body).foregroundStyle(Lupe.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize, let car = store.currentCar {
                CarPicture(paint: car.paint, form: car.form, height: 88)
            }
        }
    }

    private func section(_ list: Checklist) -> some View {
        let carID = store.currentCar?.id
        let done = store.checkedCount(list, car: carID)
        return VStack(alignment: .leading, spacing: 0) {
            LupeStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(T(list.titleKey)).lupe(.head).foregroundStyle(Lupe.fg)
                    .accessibilityAddTraits(.isHeader)
                LupeSpacer()
                Text(T("lists.count", done, list.itemKeys.count)).lupe(.mono)
                    .foregroundStyle(done == list.itemKeys.count ? Lupe.ac : Lupe.mute)
            }
            ProgressLine(done: done, total: list.itemKeys.count)
                .padding(.top, 8)
                .padding(.bottom, 6)
            if list == .drive, let inspection = store.currentCar.flatMap({ store.latestInspection(for: $0.id) }) {
                if !inspection.driveStops.isEmpty { StopNotice(stops: inspection.driveStops).padding(.vertical, 8) }
                // Eine offene Frage zu einer Leuchte steht auch hier: Sie entscheidet, ob gefahren wird.
                if let wait = inspection.driveWait {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(wait).lupe(.rowTitle).foregroundStyle(Lupe.warn)
                            .fixedSize(horizontal: false, vertical: true)
                        LampQuestions(inspectionID: inspection.id)
                    }
                    .padding(.vertical, 8)
                }
            }
            ForEach(list.itemKeys, id: \.self) { key in
                item(key, car: carID)
            }
        }
    }

    private func item(_ key: String, car: UUID?) -> some View {
        let on = store.isChecked(key, car: car)
        let isOpen = openKey == key
        return HStack(alignment: .top, spacing: 0) {
            Button {
                store.toggle(key, car: car)
                Haptics.tick()
            } label: {
                ZStack {
                    if on {
                        Circle().fill(Lupe.btn)
                        Glyph(kind: .check, size: 14, lineWidth: 2).foregroundStyle(Lupe.onAc)
                    } else {
                        Circle().strokeBorder(Lupe.dot, lineWidth: 2)
                    }
                }
                .frame(width: 26, height: 26)
                .frame(width: 44, height: 48, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T(key))
            .accessibilityValue(T(on ? "state.done" : "state.open"))
            Button {
                Haptics.tick()
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { openKey = isOpen ? nil : key }
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(T(key)).font(.body).foregroundStyle(on ? Lupe.mute : Lupe.fg)
                            .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                            .minimumScaleFactor(0.85)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        Glyph(kind: .chevron, size: 10)
                            .foregroundStyle(Lupe.dot)
                            .rotationEffect(.degrees(isOpen ? -90 : 90))
                    }
                    .frame(minHeight: 48)
                    if isOpen {
                        Text(T(key + ".d")).lupe(.body).foregroundStyle(Lupe.mute)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, 12)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T(isOpen ? "a11y.collapse" : "a11y.expand"))
        }
    }
}
