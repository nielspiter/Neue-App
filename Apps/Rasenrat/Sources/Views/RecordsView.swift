import SwiftUI
import SwiftData
import PhotoCore

/// Alle Befunde: Stellen mit ihren Fotos, die Entwicklung und jede Prüfung einzeln.
struct FindingsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]

    var body: some View {
        let spots = Spots.names(checks)
        let courses = Spots.courses(checks)
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                if !spots.isEmpty { spotList(spots) }
                if !courses.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(T("home.trend"))
                        ForEach(courses) { course in
                            Text(course.spot.isEmpty ? T("spot.whole") : course.spot).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                                .padding(.top, course.id == courses.first?.id ? 0 : 12)
                            TraitHistory(checks: course.checks)
                        }
                        Text(T("home.trend.d")).font(.footnote).foregroundStyle(Rasen.mute)
                    }
                }
                history
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Rasen.margin)
            .padding(.vertical, 16)
        }
        .rasenSubpage(T("findings.title"))
    }

    private func spotList(_ spots: [String]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("home.spots"))
            ForEach(spots, id: \.self) { spot in
                let all = Spots.checks(spot, in: checks)
                if spot != spots.first { Hairline() }
                NavigationLink(value: Route.spot(spot)) {
                    PhotoRow(photo: all.last?.photo, title: spot, detail: all.count == 1 ? T("spot.count.one") : T("spot.count", all.count))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("home.history"))
            if checks.isEmpty { Text(T("findings.empty")).font(.body).foregroundStyle(Rasen.mute).padding(.top, 6) }
            ForEach(checks) { check in
                if check.id != checks.first?.id { Hairline() }
                NavigationLink(value: Route.check(check.id)) {
                    PhotoRow(photo: check.photo, title: check.headline.isEmpty ? T("home.history.untitled") : check.headline,
                             detail: [check.date.shortDay, check.spot].filter { !$0.isEmpty }.joined(separator: ", "))
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) { delete(check) } label: { Label(T("common.delete"), systemImage: "trash") }
                }
                .accessibilityAction(named: T("common.delete")) { delete(check) }
            }
        }
    }

    private func delete(_ check: LawnCheck) {
        context.delete(check)
        try? context.save()
    }
}

/// Zeile mit kleinem Foto.
struct PhotoRow: View {
    let photo: Data?
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 12) {
            LawnThumb(data: photo)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                Text(detail).font(.subheadline).foregroundStyle(Rasen.mute)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Chevron()
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

/// Eine Stelle über die Zeit: erstes und letztes Foto nebeneinander, alle Befunde mit Datum.
struct SpotDetailView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \LawnCheck.date, order: .reverse) private var checks: [LawnCheck]
    let spot: String
    let onScan: () -> Void

    var body: some View {
        let all = Spots.checks(spot, in: checks)
        Group {
            if typeSize.isAccessibilitySize { page(all) } else { page(all).bottomBar(fade: 12) { button } }
        }
        .rasenSubpage("")
    }

    private func page(_ all: [LawnCheck]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TitleText(spot)
                Text(T("spot.followup.free")).font(.subheadline).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                photos(all).padding(.top, 16)
                if typeSize.isAccessibilitySize { button.padding(.top, 16) }
                if all.filter(\.countsForTraits).count >= 2 {
                    TraitHistory(checks: Array(all.filter(\.countsForTraits).suffix(6))).padding(.top, 26)
                    Text(T("home.trend.d")).font(.footnote).foregroundStyle(Rasen.mute).wholeLine().padding(.top, 8)
                }
                VStack(spacing: 0) {
                    ForEach(all.reversed()) { check in
                        VStack(spacing: 0) {
                            if check.id != all.last?.id { Hairline() }
                            NavigationLink(value: Route.check(check.id)) {
                                PhotoRow(photo: check.photo, title: check.date.shortDay, detail: check.headline)
                            }
                            .buttonStyle(.plain)
                        }
                        .wholeLine()
                    }
                }
                .padding(.top, 22)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Rasen.margin)
            .padding(.bottom, 24)
        }
    }

    @ViewBuilder private func photos(_ all: [LawnCheck]) -> some View {
        if let first = all.first, let last = all.last {
            HStack(alignment: .top, spacing: 10) {
                photo(first, label: all.count > 1 ? T("spot.before") : "")
                if all.count > 1 { photo(last, label: T("spot.now")) }
            }
        }
    }

    private func photo(_ check: LawnCheck, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            WidePhoto(data: check.photo, height: 190)
            VStack(alignment: .leading, spacing: 0) {
                if !label.isEmpty { Text(label).font(.subheadline.weight(.semibold)).foregroundStyle(Rasen.ink) }
                Text(check.date.shortDay).font(.subheadline).foregroundStyle(Rasen.mute)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var button: some View {
        Button(action: onScan) { Label(T("spot.followup"), systemImage: "camera") }.buttonStyle(PillStyle())
    }
}

/// Tagebuch: abgehakte Schritte und eigene Einträge, neueste zuerst.
struct DiaryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var marks: [CareMark]
    @Query(sort: \DiaryEntry.date, order: .reverse) private var entries: [DiaryEntry]
    @State private var adding = false

    var body: some View {
        let items = DiaryItem.merge(marks: marks, entries: entries)
        Group {
            if items.isEmpty { empty } else { list(items) }
        }
        .rasenSubpage(T("home.diary"))
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { adding = true } label: { Image(systemName: "plus") }.accessibilityLabel(T("diary.log"))
            }
        }
        .sheet(isPresented: $adding) { DiaryEntrySheet() }
    }

    /// Noch nichts gemacht: Der Rasen steht hoch.
    @ViewBuilder private var empty: some View {
        let button = Button { adding = true } label: { Label(T("diary.log"), systemImage: "plus") }.buttonStyle(PillStyle())
        let content = ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                StripView(height: 128, progress: 0, showsMower: false).padding(.horizontal, -Rasen.margin)
                TitleText(T("diary.none")).padding(.top, 14)
                Text(T("diary.empty")).font(.body).foregroundStyle(Rasen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                if typeSize.isAccessibilitySize { button.padding(.top, 20) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Rasen.margin)
            .padding(.bottom, 24)
        }
        if typeSize.isAccessibilitySize { content } else { content.bottomBar { button } }
    }

    private func list(_ items: [DiaryItem]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(items) { item in
                    if item.id != items.first?.id { Hairline() }
                    row(item)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Rasen.margin)
            .padding(.vertical, 12)
        }
    }

    private func row(_ item: DiaryItem) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(item.title).font(.body.weight(.semibold)).foregroundStyle(Rasen.ink)
                if !item.note.isEmpty { Text(item.note).font(.subheadline).foregroundStyle(Rasen.ink) }
                Text(item.date.shortDay).font(.subheadline).foregroundStyle(Rasen.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            // Abgehakte Schritte nimmt man im Kalender zurück, nur eigene Einträge lassen sich hier löschen.
            if let id = item.entryID {
                Menu {
                    Button(role: .destructive) { delete(id) } label: { Label(T("common.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis").foregroundStyle(Rasen.mute).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(T("common.delete"))
            }
        }
        .padding(.vertical, 10)
        .frame(minHeight: 56)
    }

    private func delete(_ id: UUID) {
        for entry in entries where entry.id == id { context.delete(entry) }
        try? context.save()
    }
}
