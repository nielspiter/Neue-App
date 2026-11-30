import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Zeitreise: zwei Checks derselben Zone überblenden oder nebeneinander zeigen, Veränderung je Zone, alle Checks.
struct TimelineScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]
    @Query(sort: \Treatment.start) private var treatments: [Treatment]
    @State private var reportURL: URL?

    let onCheck: () -> Void

    enum Mode: String, CaseIterable, Identifiable {
        case blend, side
        var id: String { rawValue }
    }

    @State private var zone: HairZone = .hairline
    @State private var beforeID: UUID?
    @State private var afterID: UUID?
    @State private var blend: Double = 1
    @State private var mode: Mode = .blend
    @State private var pendingDelete: HairCheck?
    @State private var showImport = false

    private var before: HairCheck? { checks.first { $0.id == beforeID } ?? checks.first }
    private var after: HairCheck? { checks.first { $0.id == afterID } ?? checks.last }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if checks.count < 2 {
                        Card {
                            EmptyStateView(
                                systemImage: "square.2.layers.3d",
                                title: T("timeline.empty.title"),
                                message: checks.isEmpty ? T("timeline.empty.none") : T("timeline.empty.one")
                            )
                        }
                    } else if let before, let after {
                        Picker(T("timeline.zone"), selection: $zone) {
                            ForEach(HairZone.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        datePickers(before: before, after: after)
                        viewer(before: before, after: after)
                        deltas(before: before, after: after)
                    }
                    if !checks.isEmpty {
                        SectionHeader(T("timeline.all"), trailing: "\(checks.count)")
                        ForEach(Array(checks.reversed())) { check in
                            NavigationLink {
                                CheckDetailView(check: check)
                            } label: {
                                CheckRow(check: check, levels: HairMath.heldLevels(of: check, in: checks))
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) { pendingDelete = check } label: {
                                    Label(T("common.delete"), systemImage: "trash")
                                }
                            }
                        }
                        Text(T("timeline.deleteHint")).font(.caption).foregroundStyle(.secondary)
                    }
                    Label(T("timeline.private"), systemImage: "lock.fill").font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.timeline"))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showImport = true } label: {
                        Label(T("import.button"), systemImage: "photo.badge.plus")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if !checks.isEmpty {
                        // PDF erst auf Tipp erzeugen: mit vielen Fotos dauert das und soll den Verlauf nicht beim Öffnen bremsen.
                        Button {
                            reportURL = HairReport.makePDF(checks: checks, treatments: treatments)
                        } label: {
                            Label(T("report.share"), systemImage: "doc.richtext")
                        }
                    }
                }
            }
            .sheet(isPresented: Binding(get: { reportURL != nil }, set: { if !$0 { reportURL = nil } })) {
                if let reportURL {
                    ShareSheet(items: [reportURL])
                        .presentationDetents([.medium, .large])
                }
            }
            .sheet(isPresented: $showImport) { ImportPhotosSheet() }
            .confirmationDialog(T("timeline.delete.title"), isPresented: Binding(
                get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }
            ), titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) {
                    if let pendingDelete { context.delete(pendingDelete) }
                    try? context.save()
                    pendingDelete = nil
                }
                Button(T("common.cancel"), role: .cancel) { pendingDelete = nil }
            } message: {
                Text(T("timeline.delete.body"))
            }
        }
    }

    private func datePickers(before: HairCheck, after: HairCheck) -> some View {
        HStack(spacing: 10) {
            dateMenu(title: T("timeline.before"), selected: before) { beforeID = $0 }
            Image(systemName: "arrow.right").foregroundStyle(.secondary)
            dateMenu(title: T("timeline.after"), selected: after) { afterID = $0 }
        }
    }

    private func dateMenu(title: String, selected: HairCheck, choose: @escaping (UUID) -> Void) -> some View {
        Menu {
            ForEach(checks) { check in
                Button(check.date.formatted(date: .abbreviated, time: .omitted)) { choose(check.id) }
            }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    Text(selected.date.shortDay).font(theme.font(.subheadline, weight: .semibold))
                    Image(systemName: "chevron.up.chevron.down").font(.caption2)
                }
                .foregroundStyle(theme.accent)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface()
        }
        .accessibilityLabel("\(title): \(selected.date.formatted(date: .long, time: .omitted))")
    }

    @ViewBuilder
    private func viewer(before: HairCheck, after: HairCheck) -> some View {
        let old = before.zonePhoto(zone)
        let new = after.zonePhoto(zone)
        Card(padding: 12) {
            VStack(spacing: 12) {
                // Gut sichtbarer Umschalter (der Standard-Umschalter verschwand auf der hellen Karte).
                HStack(spacing: 8) {
                    modeButton(.blend, title: T("timeline.mode.blend"), symbol: "square.on.square")
                    modeButton(.side, title: T("timeline.mode.side"), symbol: "rectangle.split.2x1")
                }

                if old == nil || new == nil {
                    EmptyStateView(systemImage: zone.symbol, title: T("timeline.noZone.title"),
                                   message: T("timeline.noZone.body", zone.title))
                } else if mode == .blend {
                    ZStack {
                        ZonePhoto(data: old, cornerRadius: 16)
                        ZonePhoto(data: new, cornerRadius: 16).opacity(blend)
                    }
                    .frame(height: 380)
                    .overlay(alignment: .topLeading) {
                        tag(blend < 0.5 ? before.date.shortDay : after.date.shortDay)
                    }
                    .overlay(alignment: .bottomTrailing) { comparableMark(before: before, after: after) }
                    HStack(spacing: 10) {
                        Text(before.date.shortDay).font(.caption).foregroundStyle(.secondary)
                        Slider(value: $blend, in: 0...1)
                            .tint(theme.accent)
                            .accessibilityLabel(T("timeline.blend.a11y"))
                        Text(after.date.shortDay).font(.caption).foregroundStyle(.secondary)
                    }
                    Text(T("timeline.blend.hint")).font(.caption).foregroundStyle(.secondary)
                } else {
                    HStack(spacing: 8) {
                        ZonePhoto(data: old, cornerRadius: 14).frame(height: 260).overlay(alignment: .topLeading) { tag(before.date.shortDay) }
                        ZonePhoto(data: new, cornerRadius: 14).frame(height: 260).overlay(alignment: .topLeading) { tag(after.date.shortDay) }
                    }
                    .overlay(alignment: .bottomTrailing) { comparableMark(before: before, after: after) }
                }
            }
        }
    }

    private func modeButton(_ value: Mode, title: String, symbol: String) -> some View {
        let selected = mode == value
        return Button {
            withAnimation(.snappy) { mode = value }
        } label: {
            Label(title, systemImage: symbol)
                .font(theme.font(.subheadline, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .foregroundStyle(selected ? theme.onAccent : theme.accent)
                .background(selected ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(theme.accent.opacity(0.1)), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// Marke am Bild: dürfen diese beiden Checks verglichen werden? Gleiche Regel wie Pfeile, Diagramm und Ergebnis.
    private func comparableMark(before: HairCheck, after: HairCheck) -> some View {
        let ok = before.countsForTrend && after.countsForTrend
        return Label(ok ? T("timeline.mark.ok") : T("trend.notComparable"),
                     systemImage: ok ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background((ok ? Color.green : Color.orange).opacity(0.85), in: Capsule())
            .padding(8)
    }

    private func tag(_ text: String) -> some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(.black.opacity(0.45), in: Capsule())
            .padding(8)
    }

    private func deltas(before: HairCheck, after: HairCheck) -> some View {
        let weeks = HairMath.weeksBetween(before.date, after.date)
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(T("timeline.change")).font(theme.heading(.headline))
                    Spacer()
                    Text(T("timeline.weeks", weeks)).font(.caption).foregroundStyle(.secondary)
                }
                HStack(spacing: 10) {
                    ForEach(HairZone.allCases) { zone in
                        VStack(spacing: 4) {
                            Text(zone.title).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                            // Gehaltene Stufen aus derselben Quelle wie Ergebnis und Fahrplan (Messlatte Nr. 37).
                            if let oldLevel = HairMath.heldLevels(of: before, in: checks)[zone],
                               let newLevel = HairMath.heldLevels(of: after, in: checks)[zone],
                               after.density(zone) != nil {
                                let old = oldLevel.representative, new = newLevel.representative
                                Text(newLevel.title)
                                    .font(.system(.subheadline, design: theme.fontDesign).weight(.semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                if !after.countsForTrend || !before.countsForTrend {
                                    Text(T("trend.notComparable")).font(.caption2.weight(.bold)).foregroundStyle(.orange)
                                } else {
                                    TrendBadge(change: new - old)
                                }
                            } else {
                                Text("–").font(theme.font(.subheadline))
                                Text(T("zone.notVisible")).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .combine)
                    }
                }
                Text(T("timeline.change.d")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

/// Zeile in der Liste aller Checks.
struct CheckRow: View {
    @Environment(\.theme) private var theme
    let check: HairCheck
    /// Gezeigte Stufen (HairMath.heldLevels), gleiches Wort wie im Ergebnis und im Fahrplan.
    let levels: [HairZone: DensityLevel]

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 12) {
                ZonePhoto(data: check.photo, cornerRadius: 12).frame(width: 52, height: 68)
                VStack(alignment: .leading, spacing: 3) {
                    Text(check.date.formatted(date: .long, time: .omitted)).font(theme.font(.subheadline, weight: .semibold))
                    if check.isImported {
                        Label(T("import.row"), systemImage: "photo").font(theme.font(.caption)).foregroundStyle(.secondary)
                    } else {
                        Text(HairZone.allCases.compactMap { zone in levels[zone].map { "\(zone.title): \($0.title)" } }.joined(separator: " · "))
                            .font(theme.font(.caption)).foregroundStyle(.secondary).lineLimit(2)
                    }
                    if !check.isImported, let reason = check.trendExclusion {
                        Label(reason, systemImage: "pencil.and.outline").font(.caption2).foregroundStyle(.orange)
                    }
                    if let analysis = check.analysis, analysis.hasStage {
                        Text(T("today.stage", analysis.hairScale.title, analysis.stageText)).font(.caption2).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
        }
    }
}

/// Ein gespeicherter Check im Detail.
struct CheckDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Bindable var check: HairCheck
    @State private var pendingPhoto: HairZone?
    @Query(sort: \HairCheck.date) private var allChecks: [HairCheck]

    private var levels: [HairZone: DensityLevel] { HairMath.heldLevels(of: check, in: allChecks) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 8) {
                    ForEach(HairZone.allCases) { zone in
                        VStack(spacing: 4) {
                            ZonePhoto(data: check.zonePhoto(zone), cornerRadius: 14).frame(height: 150)
                                .contextMenu {
                                    if check.zonePhoto(zone) != nil, check.photoCount > 1 {
                                        Button(role: .destructive) { pendingPhoto = zone } label: {
                                            Label(T("photo.delete"), systemImage: "trash")
                                        }
                                    }
                                }
                            Text(zone.title).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                        }
                    }
                }
                if let analysis = check.analysis {
                    Card {
                        HStack(spacing: 16) {
                            ScalpMap(density: { levels[$0]?.representative }).frame(width: 100)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(T("result.stage")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                Text(analysis.hasStage ? analysis.stageText : "–")
                                    .font(.system(.title, design: theme.fontDesign).weight(.semibold))
                                    .foregroundStyle(theme.gradient)
                                Text(analysis.hasStage ? analysis.hairScale.title : T("scale.none")).font(theme.font(.caption))
                            }
                        }
                    }
                    if !analysis.summary.isEmpty {
                        Card { Text(analysis.summary).font(theme.font(.subheadline)) }
                    }
                    if analysis.seeDoctor {
                        DoctorCard(text: analysis.doctorReason.isEmpty ? T("doctor.generic") : analysis.doctorReason)
                    }
                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(HairZone.allCases) { zone in
                                ZoneDots(zone: zone, value: levels[zone]?.representative,
                                         comment: analysis.zones.first { $0.zone == zone.rawValue }?.comment)
                            }
                        }
                    }
                    correctionCard
                } else {
                    Card {
                        Label(T("import.detail"), systemImage: "photo").font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                }
                Text(T("photo.delete.hint")).font(.caption).foregroundStyle(.secondary)
            }
            .padding(20)
        }
        .confirmationDialog(T("photo.delete.title"), isPresented: Binding(
            get: { pendingPhoto != nil }, set: { if !$0 { pendingPhoto = nil } }
        ), titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive) {
                if let pendingPhoto { check.removePhoto(pendingPhoto) }
                try? context.save()
                pendingPhoto = nil
            }
            Button(T("common.cancel"), role: .cancel) { pendingPhoto = nil }
        }
        .screenBackground()
        .navigationTitle(check.date.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Ergebnis nachträglich korrigieren: Der Check bleibt gespeichert, zählt aber nicht mehr für Vergleiche.
    private var correctionCard: some View {
        let current = CheckCorrection(rawValue: check.correction)
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("correction.title")).font(theme.heading(.headline))
                Text(current == nil ? T("correction.body") : T("correction.active", current!.title))
                    .font(theme.font(.caption))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Menu {
                    ForEach(CheckCorrection.allCases) { fix in
                        Button { set(fix.rawValue) } label: { Label(fix.title, systemImage: fix.symbol) }
                    }
                    if current != nil {
                        Divider()
                        Button(role: .destructive) { set("") } label: { Label(T("correction.undo"), systemImage: "arrow.uturn.backward") }
                    }
                } label: {
                    Label(current == nil ? T("correction.cta") : T("correction.change"), systemImage: "pencil.and.outline")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(theme.accent)
                }
            }
        }
    }

    private func set(_ value: String) {
        check.correction = value
        try? context.save()
        Haptics.success()
    }
}

/// Ältere Fotos mit Datum aus der Mediathek übernehmen, damit der Verlauf früher beginnt. Ohne KI-Einschätzung.
struct ImportPhotosSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var date = Calendar.current.date(byAdding: .month, value: -3, to: .now) ?? .now
    @State private var items: [HairZone: PhotosPickerItem] = [:]
    @State private var photos: [HairZone: Data] = [:]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("import.date"), selection: $date, in: ...Date.now, displayedComponents: .date)
                } footer: {
                    Text(T("import.date.foot"))
                }
                Section {
                    ForEach(HairZone.allCases) { zone in
                        PhotosPicker(selection: Binding(
                            get: { items[zone] },
                            set: { item in
                                items[zone] = item
                                Task { await load(item, for: zone) }
                            }
                        ), matching: .images) {
                            HStack(spacing: 12) {
                                ZonePhoto(data: photos[zone], cornerRadius: 10).frame(width: 44, height: 58)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(zone.title).font(theme.font(.subheadline, weight: .semibold))
                                    Text(photos[zone] == nil ? T("import.pick") : T("import.picked"))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                } footer: {
                    Text(T("import.foot"))
                }
            }
            .navigationTitle(T("import.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("import.save")) { save() }.disabled(photos.isEmpty)
                }
            }
        }
    }

    private func load(_ item: PhotosPickerItem?, for zone: HairZone) async {
        guard let item, let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        // Neu kodiert und verkleinert: Ort und Kameradaten aus dem Original fallen dabei weg.
        let size = image.size
        let scale = min(1, 1600 / max(size.width, size.height, 1))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let resized = UIGraphicsImageRenderer(size: target).image { _ in image.draw(in: CGRect(origin: .zero, size: target)) }
        await MainActor.run { photos[zone] = resized.jpegData(compressionQuality: 0.8) }
    }

    private func save() {
        context.insert(HairCheck(importedOn: date, photos: photos))
        try? context.save()
        Haptics.success()
        dismiss()
    }
}
