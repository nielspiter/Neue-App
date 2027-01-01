import SwiftUI
import UIKit
import SwiftData
import PhotosUI
import PhotoCore

/// Ein gespeicherter Check: die Naht zum Check davor, Urteil, drei Bereiche und was man daran ändern kann.
struct CheckDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Bindable var check: HairCheck
    /// Bereich, mit dem die Seite öffnet.
    var zone: HairZone?
    @State private var pendingPhoto: HairZone?
    @State private var confirmsDelete = false
    @State private var gone = false
    /// Der Schalter bleibt stehen, auch wenn er hier gerade ausgeschaltet wurde.
    @State private var showsLoss = false
    @State private var picked: HairZone?
    @Query(sort: \HairCheck.date) private var allChecks: [HairCheck]
    @Query private var treatments: [Treatment]
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        // Nach dem Löschen nichts mehr aus dem Check lesen, bis die Seite zu ist.
        if gone { Ink.page.ignoresSafeArea() } else { page }
    }

    /// Großes Bild: die Wahl, sonst der veränderte Bereich, sonst der erste mit Foto.
    private func shownZone(_ story: HairMath.Story?) -> HairZone {
        if let picked { return picked }
        if let zone, check.zonePhoto(zone) != nil { return zone }
        if let zone = story?.change.zone, check.zonePhoto(zone) != nil { return zone }
        return HairZone.allCases.first { check.zonePhoto($0) != nil } ?? .hairline
    }

    private var page: some View {
        let story = HairMath.story(of: check, in: allChecks)
        let zone = shownZone(story)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ZoneCompare(zone: zone, before: story?.previousCheck?.zoneImage(zone), after: check.zoneImage(zone),
                            joined: joined(story), labelTop: 16, marks: marksChange(story, zone)) {
                    PhotoLabel(text: story?.previousDate?.dayMonth ?? "")
                } trailing: {
                    PhotoLabel(text: check.date.dayMonth)
                }
                .frame(height: 340)
                SampleNote()
                VStack(alignment: .leading, spacing: 0) {
                    if let story, let analysis = check.analysis {
                        verdict(story, analysis)
                    } else {
                        Text(T("import.detail")).font(.body).foregroundStyle(Ink.text)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ZoneTiles(tiles: tiles(story), selection: Binding(get: { zone }, set: { picked = $0 }))
                        .padding(.top, 20)
                    if tiles(story).contains(where: { $0.step == .medium }) { MediumNote().padding(.top, 10) }
                    if let analysis = check.analysis {
                        if !analysis.summary.isEmpty {
                            Text(analysis.summary).font(.body).foregroundStyle(Ink.text)
                                .fixedSize(horizontal: false, vertical: true).padding(.top, 24)
                        }
                        Findings(analysis: analysis).padding(.top, 28)
                        correction.padding(.top, 28)
                    }
                    VStack(spacing: 0) {
                        if check.zonePhoto(zone) != nil, check.photoCount > 1 {
                            Button { pendingPhoto = zone } label: { LinkRow(title: T("photo.delete", zone.title), symbol: "trash") }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("photo.delete")
                        }
                        Button { confirmsDelete = true } label: { LinkRow(title: T("check.delete"), symbol: "trash") }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("check.delete")
                        Hairline()
                    }
                    .padding(.top, 28)
                    if check.analysis != nil {
                        Text(T("disclaimer")).font(.footnote).foregroundStyle(Ink.muted)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 18)
                    }
                }
                .padding(.horizontal, Ink.margin)
                .padding(.top, 18)
                .padding(.bottom, 32)
            }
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
                if context.sichernOderMelden() { AnswerCache.clear() }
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

    /// Wie im Ergebnis: Nach wenigen Tagen wird nichts markiert.
    private func marksChange(_ story: HairMath.Story?, _ zone: HairZone) -> Bool {
        guard let story, let before = story.previousDate else { return false }
        guard !HairMath.isTooSoon(last: before, now: check.date) else { return false }
        return story.change.hasChanged(zone)
    }

    /// Naht nur zwischen zwei Checks, die beide zählen.
    private func joined(_ story: HairMath.Story?) -> Bool { story?.isComparable == true && check.countsForTrend }

    @ViewBuilder private func verdict(_ story: HairMath.Story, _ analysis: HairAnalysis) -> some View {
        Text(analysis.hasZones ? story.title : T("result.closeUp")).headline(29)
        if let sentence = sentence(story) {
            Text(sentence).font(.body).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
        }
        if let reason = check.trendExclusion {
            Text(reason).font(.body.weight(.medium)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        }
        StoryNotes(story: story, weakReason: check.weakReason,
                   showsTreatment: HairMath.showsTreatmentNote(story.verdict, treatments: treatments, plan: planStore.plan))
        if analysis.hasZones {
            FeelingSection(story: story, feeling: Binding(get: { check.feeling }, set: { check.feeling = $0; context.sichernOderMelden() }),
                           hasLoss: check.hasLoss)
        }
        // Ein Versehen lässt sich zurücknehmen, eine offene Frage beantworten.
        let hint = DoctorHint(check)
        if hint != nil || showsLoss {
            DoctorSection(hint: hint, loss: Binding(get: { check.hasLoss }, set: { check.hasLoss = $0; showsLoss = true; context.sichernOderMelden() }),
                          showsSwitch: showsLoss || check.showsLossSwitch) {
                check.declineQuestions()
                context.sichernOderMelden()
            }
            .padding(.top, 20)
        }
    }

    private func sentence(_ story: HairMath.Story) -> String? {
        if story.isInterrupted { return T("interrupted.d") }
        if story.startsNew { return T("result.newStart") }
        guard let before = story.previousDate else { return story.verdict == .pending ? T("verdict.pending.d") : nil }
        switch story.verdict {
        case .thinner where HairMath.isTooSoon(last: before, now: check.date): return T("result.soon")
        case .denser where HairMath.isTooSoon(last: before, now: check.date): return T("result.soon")
        case .pending where HairMath.isTooSoon(last: before, now: check.date): return T("result.soon")
        case .pending: return T("verdict.pending.d")
        case .thinner: return T("result.thinner", before.dayMonth)
        case .denser: return T("result.denser", before.dayMonth)
        case .unchanged: return HairWords.apart(before, check.date)
        case .first, .notComparable: return nil
        }
    }

    private func tiles(_ story: HairMath.Story?) -> [ZoneTile] {
        HairZone.allCases.map { zone in
            let image = check.zoneImage(zone)
            let level = check.isImported ? nil : story?.levels[zone]?.label ?? T("zone.notVisible")
            return ZoneTile(zone: zone, before: image == nil ? nil : story?.previousCheck?.zoneImage(zone), after: image,
                            joined: joined(story),
                            change: HairWords.change(old: story?.previous[zone], new: story?.levels[zone], trend: story?.change.trends[zone],
                                                     strong: story?.change.strong.contains(zone) == true),
                            step: image == nil || check.isImported ? nil : story?.levels[zone],
                            level: image == nil ? T("result.missing") : level,
                            note: HairWords.note(old: story?.previous[zone], new: story?.levels[zone], trend: story?.change.trends[zone],
                                                 strong: story?.change.strong.contains(zone) == true))
        }
    }

    private func deleteCheck() {
        gone = true
        context.delete(check)
        // Auch die Antwort der KI zu diesen Fotos soll nicht auf dem iPhone liegen bleiben.
        if context.sichernOderMelden() { AnswerCache.clear() }
        dismiss()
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
            if canRestart {
                Button(action: restart) { LinkRow(title: T("restart.cta")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("check.restart")
                Hairline()
            } else if check.startsNew {
                Text(T("restart.active")).font(.subheadline).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Nach Schneiden, Färben oder Rasieren kann ein Check, der gut genug ist, neues Startbild werden.
    private var canRestart: Bool { check.canStartNew }

    private func restart() {
        check.startNew()
        if context.sichernOderMelden() { Haptics.success() }
    }

    private func set(_ value: String) {
        check.correction = value
        if context.sichernOderMelden() { Haptics.success() }
    }
}

/// Was sonst auf den Fotos zu sehen ist, als schlichte Zeilen. Im Ergebnis und auf der Detailseite gleich.
struct Findings: View {
    let analysis: HairAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("result.about")).sectionTitle().padding(.bottom, 12)
            if analysis.hasZones {
                PairRow(title: T("result.stage"), value: analysis.stageLine)
                ForEach(analysis.stageNotes, id: \.self) { note($0) }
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
    @State private var isSaved = false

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
        .interactiveDismissDisabled(!photos.isEmpty)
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
                    ZonePhoto(image: photos[zone].flatMap(UIImage.init(data:))).frame(width: 48, height: 64)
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
        let loaded = try? await item.loadTransferable(type: Data.self)
        // Inzwischen ein anderes Foto gewählt (das alte kam erst aus iCloud): Das spätere gilt.
        guard items[zone] == item else { return }
        guard let data = loaded,
              let image = ImagePrep.downsampled(data: data, maxSide: 1600),
              let jpeg = image.jpegData(compressionQuality: 0.8) else {
            failed = true
            // Dasselbe Foto lässt sich so gleich noch einmal antippen.
            items[zone] = nil
            return
        }
        photos[zone] = jpeg
    }

    private func save() {
        // Ein schneller zweiter Tipp legt dasselbe Foto sonst zweimal in den Verlauf.
        guard !isSaved else { return }
        let check = HairCheck(importedOn: date, photos: photos)
        context.insert(check)
        do {
            try context.save()
            isSaved = true
            Haptics.success()
            dismiss()
        } catch {
            // An den Fotos liegt es nicht; sie bleiben ausgewählt.
            context.delete(check)
            Sicherungsfehler.zeigen()
        }
    }
}
