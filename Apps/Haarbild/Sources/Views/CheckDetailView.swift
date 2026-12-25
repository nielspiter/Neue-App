import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Ein gespeicherter Check: Urteil, Haarfeld, die eigenen Fotos und was man daran ändern kann.
struct CheckDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var check: HairCheck
    @State private var pendingPhoto: HairZone?
    @State private var confirmsDelete = false
    @State private var gone = false
    @Query(sort: \HairCheck.date) private var allChecks: [HairCheck]

    var body: some View {
        // Nach dem Löschen nichts mehr aus dem Check lesen, bis die Seite zu ist.
        if gone { Ink.page.ignoresSafeArea() } else { page }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let story = HairMath.story(of: check, in: allChecks), let analysis = check.analysis {
                    if let date = story.previousDate {
                        Text(T("result.vs", date.dayMonth)).font(.subheadline).foregroundStyle(Ink.muted).padding(.bottom, 6)
                    }
                    Text(story.verdict.title).headline()
                    LiveHaarfeld(levels: story.levels, previous: story.previous).padding(.top, 26)
                    ZoneLevels(levels: story.levels).padding(.top, 12)
                    ChangeKey(story: story).padding(.top, 12)
                    if let reason = check.trendExclusion {
                        Text(reason).font(.body.weight(.medium)).foregroundStyle(Ink.text)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
                    }
                    if analysis.seeDoctor {
                        DoctorNote(text: analysis.doctorReason.isEmpty ? T("doctor.generic") : analysis.doctorReason)
                            .padding(.top, 24)
                    }
                    if !analysis.summary.isEmpty {
                        Text(analysis.summary).font(.body).foregroundStyle(Ink.text)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                    }
                    photos.padding(.top, 28)
                    Findings(analysis: analysis).padding(.top, 28)
                    correction.padding(.top, 28)
                } else {
                    Text(T("import.detail")).font(.body).foregroundStyle(Ink.text)
                        .fixedSize(horizontal: false, vertical: true).padding(.bottom, 20)
                    photos
                }
                Button { confirmsDelete = true } label: { LinkRow(title: T("check.delete")) }
                    .buttonStyle(.plain)
                    .padding(.top, 28)
                    .accessibilityIdentifier("check.delete")
                Hairline()
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Ink.page.ignoresSafeArea())
        .navigationTitle(check.date.mediumDay)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .confirmationDialog(T("photo.delete.title"), isPresented: Binding(
            get: { pendingPhoto != nil }, set: { if !$0 { pendingPhoto = nil } }
        ), titleVisibility: .visible, presenting: pendingPhoto) { zone in
            Button(T("common.delete"), role: .destructive) {
                check.removePhoto(zone)
                try? context.save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .confirmationDialog(T("timeline.delete.title"), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(T("common.delete"), role: .destructive, action: deleteCheck)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("timeline.delete.body"))
        }
    }

    private func deleteCheck() {
        gone = true
        context.delete(check)
        try? context.save()
        dismiss()
    }

    private var photos: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(HairZone.allCases) { zone in
                VStack(alignment: .leading, spacing: 4) {
                    ZonePhoto(data: check.zonePhoto(zone)).aspectRatio(3.0 / 4.0, contentMode: .fit)
                    Text(zone.title).font(.footnote).foregroundStyle(Ink.muted)
                        .lineLimit(1).minimumScaleFactor(0.7)
                    if check.zonePhoto(zone) != nil, check.photoCount > 1 {
                        Button { pendingPhoto = zone } label: {
                            Image(systemName: "trash").font(.footnote).foregroundStyle(Ink.text)
                                .frame(width: 44, height: 44, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("photo.delete", zone.title))
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    /// Ergebnis nachträglich korrigieren: Der Check bleibt gespeichert, zählt aber nicht mehr für Vergleiche.
    private var correction: some View {
        let current = CheckCorrection(rawValue: check.correction)
        return VStack(alignment: .leading, spacing: 8) {
            Text(T("correction.title")).sectionTitle()
            Text(current.map { T("correction.active", $0.title) } ?? T("correction.body"))
                .font(.subheadline).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
            Menu {
                ForEach(CheckCorrection.allCases) { fix in
                    Button(fix.title) { set(fix.rawValue) }
                }
                if current != nil {
                    Divider()
                    Button(T("correction.undo"), role: .destructive) { set("") }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(current == nil ? T("correction.cta") : T("correction.change")).font(.body.weight(.medium))
                    Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                }
                .foregroundStyle(Ink.text)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
        }
    }

    private func set(_ value: String) {
        check.correction = value
        try? context.save()
        Haptics.success()
    }
}

/// Was sonst auf den Fotos zu sehen ist, als schlichte Zeilen. Im Ergebnis und auf der Detailseite gleich.
struct Findings: View {
    let analysis: HairAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("result.about")).sectionTitle().padding(.bottom, 12)
            if analysis.hasZones {
                PairRow(title: T("result.stage"), value: analysis.hasStage
                        ? T("result.stage.value", analysis.hairScale.title, analysis.stageText) : T("scale.none"))
                note(analysis.hasStage ? analysis.hairScale.describe(analysis.stageLow) : T("scale.none.d"))
                if !analysis.pattern.isEmpty { note(analysis.pattern) }
            }
            ForEach(comments) { PairRow(title: HairZone.title(for: $0.zone), value: $0.comment) }
            PairRow(title: T("result.scalp"), value: scalpTitle(analysis.scalp))
            if !analysis.scalpNote.isEmpty { note(analysis.scalpNote) }
            if !analysis.hairType.isEmpty { PairRow(title: T("result.hairType"), value: analysis.hairType) }
            if let condition = analysis.hairCondition, !condition.isEmpty {
                PairRow(title: T("result.condition"), value: condition)
            }
            PairRow(title: T("result.confidence"), value: conf(analysis.confidence))
            Hairline()
            Text(T("result.estimate")).font(.footnote).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
    }

    private var comments: [ZoneRating] { analysis.visibleZones.filter { !$0.comment.isEmpty } }

    private func note(_ text: String) -> some View {
        Text(text).font(.subheadline).foregroundStyle(Ink.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 12)
    }
}

func scalpTitle(_ value: String) -> String {
    switch value {
    case "healthy": return T("scalp.healthy")
    case "dry": return T("scalp.dry")
    case "oily": return T("scalp.oily")
    case "flaky": return T("scalp.flaky")
    case "irritated": return T("scalp.irritated")
    default: return T("scalp.not_visible")
    }
}

/// Sicherheit der Schätzung in Worten, überall gleich.
func conf(_ value: String) -> String {
    switch value {
    case "high": return T("conf.high")
    case "low": return T("conf.low")
    default: return T("conf.medium")
    }
}

/// Ältere Fotos mit Datum aus der Mediathek übernehmen, damit der Verlauf früher beginnt. Ohne KI-Einschätzung.
struct ImportPhotosSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var date = Calendar.current.date(byAdding: .month, value: -3, to: .now) ?? .now
    @State private var items: [HairZone: PhotosPickerItem] = [:]
    @State private var photos: [HairZone: Data] = [:]
    @State private var failed = false

    var body: some View {
        SheetFrame(title: T("import.title"), button: T("common.save"), disabled: photos.isEmpty,
                   onClose: { dismiss() }, onButton: save) {
            DatePicker(T("import.date"), selection: $date, in: ...Date.now, displayedComponents: .date)
                .font(.body)
                .tint(Ink.text)
            VStack(spacing: 0) {
                ForEach(HairZone.allCases) { zone in picker(zone) }
                Hairline()
            }
            if failed {
                Text(T("import.failed")).font(.body.weight(.medium)).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(T("import.foot")).font(.subheadline).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func picker(_ zone: HairZone) -> some View {
        VStack(spacing: 0) {
            Hairline()
            PhotosPicker(selection: Binding(
                get: { items[zone] },
                set: { item in
                    items[zone] = item
                    Task { await load(item, for: zone) }
                }
            ), matching: .images) {
                HStack(spacing: 14) {
                    ZonePhoto(data: photos[zone]).frame(width: 48, height: 64)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(zone.title).font(.body).foregroundStyle(Ink.text)
                        Text(photos[zone] == nil ? T("import.pick") : T("import.picked"))
                            .font(.subheadline).foregroundStyle(Ink.muted)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    @MainActor
    private func load(_ item: PhotosPickerItem?, for zone: HairZone) async {
        failed = false
        guard let item else { return }
        // Neu kodiert und verkleinert: Ort und Kameradaten aus dem Original fallen dabei weg.
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = ImagePrep.downsampled(data: data, maxSide: 1600),
              let jpeg = image.jpegData(compressionQuality: 0.8) else {
            failed = true
            return
        }
        photos[zone] = jpeg
    }

    private func save() {
        let check = HairCheck(importedOn: date, photos: photos)
        context.insert(check)
        do {
            try context.save()
            Haptics.success()
            dismiss()
        } catch {
            context.delete(check)
            failed = true
        }
    }
}
