import SwiftUI
import SwiftData
import PhotoCore

/// Start nach Grundstil „Haarlinie“ (Entwurf entwuerfe/leicht/haarlinie/1-entdecken.html): Datum + Name, Bestimmen-Feld mit vier
/// Foto-Plätzen (Blatt, Blüte, Stamm, ganze Pflanze) und einem schwarzen Hauptknopf, darunter nur die Aufgaben von heute,
/// der letzte Beleg, ein offener Doktor-Fall und der Lichtmesser. Abschnitte nur durch feine Linien getrennt.
struct StartView: View {
    let onScan: () -> Void
    let onDoctor: () -> Void
    /// Öffnet einen vorhandenen Fall (nicht die Kamera für einen neuen).
    let onOpenCase: (DoctorCase) -> Void
    let onGarden: () -> Void

    @Query(sort: \Specimen.createdAt, order: .reverse) private var specimens: [Specimen]
    @Query(sort: \DoctorCase.createdAt, order: .reverse) private var cases: [DoctorCase]
    @State private var showsLight = false
    /// Eben abgehakt (Blattkunde-D16): bleibt einige Sekunden mit „Gegossen ✓“ und „Rückgängig“ stehen, dann verschwindet die Zeile.
    /// Nur die Kennungen: Ein inzwischen gelöschter Beleg fällt so von selbst heraus.
    @State private var justWatered: [PersistentIdentifier] = []
    @Environment(\.modelContext) private var context
    @Environment(\.herbToday) private var today

    private func markWatered(_ plant: Specimen) {
        let id = plant.id
        guard !justWatered.contains(id) else { return }
        Watering.markWatered(plant)
        try? context.save()
        justWatered.append(id)
        Task {
            await Watering.scheduleAll(context: context)
            try? await Task.sleep(for: .seconds(6))
            withAnimation(.easeOut(duration: 0.25)) { justWatered.removeAll { $0 == id } }
        }
    }

    private func undoWatered(_ plant: Specimen) {
        Watering.undoLast(.water, plant)
        try? context.save()
        justWatered.removeAll { $0 == plant.id }
        Task { await Watering.scheduleAll(context: context) }
    }

    /// Gartenpflanzen, die heute (oder überfällig) gegossen werden wollen; eben abgehakte bleiben kurz stehen.
    private var dueToday: [Specimen] {
        let due = Set(Watering.dueToday(specimens, now: today).map(\.id))
        return specimens.filter { due.contains($0.id) || justWatered.contains($0.id) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                Button(action: onScan) {
                    Label(T("start.photo"), systemImage: "camera")
                }
                .buttonStyle(BlockButtonStyle())
                .accessibilityHint(T("start.scan.hint"))

                todayBlock

                if let latest = specimens.first, let analysis = latest.analysis {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHead(title: T("start.latest"), trailing: TN("start.counts", specimens.count, specimens.count, specimens.filter(\.inGarden).count))
                        LatestSpecimenCard(specimen: latest, analysis: analysis)
                    }
                } else {
                    EmptySpecimenCard(onScan: onScan)
                }

                VStack(spacing: 0) {
                    if let open = openCase {
                        Button { onOpenCase(open) } label: { OpenCaseRow(doctorCase: open) }.buttonStyle(.plain)
                    } else {
                        Button(action: onDoctor) {
                            StartRow(symbol: "stethoscope", title: T("start.doctor"), detail: T("start.doctor.body"))
                        }
                        .buttonStyle(.plain)
                    }
                    HairLine()
                    Button { showsLight = true } label: {
                        StartRow(symbol: "sun.max", title: T("start.light"), detail: T("start.light.body"))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 120)
        }
        .herbSheet()
        .sheet(isPresented: $showsLight) { LightMeterView() }
    }

    /// Offener Fall für den Start: zuerst einer, dessen Nachkontrolle fällig ist, sonst der neueste.
    private var openCase: DoctorCase? {
        let open = cases.filter(\.isOpen)
        return open.first { $0.isRecheckDue(now: today) } ?? open.first
    }

    /// Start: eine Frage, ein Knopf (Prüfung 22.12., Blattkunde-D3). Mehrere Fotos erklärt erst die Kamera.
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(today.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(PlantLanguage.locale)))
                .font(HerbFont.scaled(13))
                .foregroundStyle(Herb.mute)
            Text(T("start.question"))
                .font(HerbFont.scaled(30, weight: .semibold))
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 12)
    }

    /// Nur die Aufgaben von heute (Gießen); Tippen auf die Pflanze öffnet den Garten.
    private var todayBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            if dueToday.isEmpty {
                Label(T("start.today.none"), systemImage: "drop")
                    .font(HerbFont.scaled(15))
                    .foregroundStyle(Herb.mute)
            } else {
                SectionHead(title: T("start.today"), trailing: T(dueToday.count == 1 ? "start.today.count.one" : "start.today.count", dueToday.count))
                    .padding(.bottom, 4)
                ForEach(Array(dueToday.prefix(4).enumerated()), id: \.element.id) { index, plant in
                    todayRow(plant, done: justWatered.contains(plant.id))
                    if index < min(dueToday.count, 4) - 1 { HairLine() }
                }
                if dueToday.count > 4 {
                    Button(action: onGarden) {
                        Text(TN("start.today.more", dueToday.count - 4, dueToday.count - 4))
                            .font(HerbFont.scaled(15, weight: .medium))
                            .foregroundStyle(Herb.violet)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    /// Abhaken wirkt wirklich: gegossen = jetzt, nächster Termin wird neu geplant (Blattkunde-P3). Der Knopf sagt, was er tut
    /// (Blattkunde-D16); danach lässt sich ein Fehlgriff einige Sekunden lang zurücknehmen.
    private func todayRow(_ plant: Specimen, done: Bool) -> some View {
        Adaptive {
            HStack(spacing: 12) {
                SpecimenThumb(photo: plant.photo, size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(plant.displayName)
                        .font(HerbFont.scaled(15, weight: .medium))
                        .foregroundStyle(Herb.ink)
                        .lineLimit(2)
                    Text(done ? T("watered.done") : Watering.dueLabel(for: plant, now: today))
                        .font(HerbFont.text(14))
                        .foregroundStyle(Herb.mute)
                }
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onGarden)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            Button { if done { undoWatered(plant) } else { markWatered(plant) } } label: {
                Label(done ? T("undo") : T("watered.mark.short"), systemImage: done ? "arrow.uturn.backward" : "drop.fill")
                    .font(HerbFont.scaled(14, weight: .semibold))
                    .foregroundStyle(done ? Herb.ink : Herb.water)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 44)
                    .background(Capsule().fill((done ? Herb.mute : Herb.water).opacity(0.12)))
            }
            .buttonStyle(.plain)
            .fixedSize()
            .accessibilityLabel(done ? T("undo") : T("start.watered.a11y", plant.displayName))
            .accessibilityIdentifier("start.watered.\(plant.number)")
        }
        .padding(.vertical, 8)
    }
}

/// Zeile ohne Karte (Start: Doktor, Lichtmesser).
struct StartRow: View {
    let symbol: String
    let title: String
    let detail: String
    var trailing: String = ""

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .regular))
                .foregroundStyle(Herb.violet)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(HerbFont.scaled(16, weight: .medium)).foregroundStyle(Herb.ink)
                Text(detail).font(HerbFont.scaled(14)).foregroundStyle(Herb.mute).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if !trailing.isEmpty {
                Text(trailing).font(HerbFont.scaled(13, weight: .medium)).foregroundStyle(Herb.violet)
            }
            Image(systemName: "chevron.right").font(HerbFont.scaled(13, weight: .semibold)).foregroundStyle(Herb.mute)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Letzter Beleg als Herbarblatt (Blattkunde-D1): eigenes Foto auf weißem Blatt, daneben Sicherheit und Gift-Kurzinfo.
struct LatestSpecimenCard: View {
    let specimen: Specimen
    let analysis: PlantID

    var body: some View {
        Adaptive(alignment: .top, spacing: 16) {
            SpecimenSheet(specimen: specimen, analysis: analysis)
                .frame(width: 176)
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    FieldLabel(T("start.certainty"))
                    ConfidenceBars(level: analysis.confidenceLevel)
                }
                if !analysis.features.isEmpty {
                    Text(TN("start.recognized", analysis.features.count, analysis.features.count))
                        .font(HerbFont.scaled(14))
                        .foregroundStyle(Herb.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(alignment: .leading, spacing: 4) {
                    toxLine(T("tox.kids"), analysis.shownToxicity.humans)
                    toxLine(T("tox.cat.short"), analysis.shownToxicity.cats)
                    toxLine(T("tox.dog.short"), analysis.shownToxicity.dogs)
                }
            }
            .padding(.top, 4)
            // Grundstil „Kühlbogen“ = hellgraue Flächen, „Haarlinie“ = nur Linien. Ohne diese Fläche sah der Start in beiden
            // Stilen Pixel für Pixel gleich aus (Nachprüfung Lauf 2: 9-start-haarlinie = 9-start-kuehlbogen). Die Fläche liegt
            // neben dem Herbarblatt und macht den Start nicht höher.
            .padding(Herb.style == .kuehlbogen ? 12 : 0)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Herb.radius, style: .continuous)
                .fill(Herb.style == .kuehlbogen ? Herb.card : Color.clear))
        }
        .accessibilityElement(children: .combine)
    }

    private func toxLine(_ who: String, _ level: ToxicLevel) -> some View {
        HStack(spacing: 6) {
            Circle().fill(level.isHarmful ? Herb.warn : Herb.line).frame(width: 7, height: 7)
            Text(who).font(HerbFont.scaled(13)).foregroundStyle(Herb.mute)
            Text(level.label).font(HerbFont.scaled(13, weight: .medium)).foregroundStyle(level.isHarmful ? Herb.warn : Herb.ink)
        }
    }
}

struct EmptySpecimenCard: View {
    let onScan: () -> Void

    var body: some View {
        Button(action: onScan) {
        Sheet(dashed: true) {
            HStack(spacing: 14) {
                LeafGlyph(color: Herb.mute).frame(width: 56, height: 72)
                VStack(alignment: .leading, spacing: 6) {
                    FieldLabel(T("start.empty.label"))
                    Text(T("start.empty.title"))
                        .font(HerbFont.name(19))
                        .foregroundStyle(Herb.ink)
                    Text(T("start.empty.body"))
                        .font(HerbFont.text(14))
                        .foregroundStyle(Herb.mute)
                }
            }
        }
        }
        .buttonStyle(.plain)
    }
}

/// Offener Doktor-Fall; ist die Nachkontrolle fällig, sagt die Zeile das.
struct OpenCaseRow: View {
    let doctorCase: DoctorCase
    @Environment(\.herbToday) private var today

    var body: some View {
        StartRow(
            symbol: "stethoscope",
            title: T("start.case", String(format: "%02d", doctorCase.number), doctorCase.diagnosis?.shownName ?? T("plant.generic")),
            detail: detail,
            trailing: T("stamp.open")
        )
    }

    private var detail: String {
        if doctorCase.isRecheckDue(now: today) { return T("start.case.due") }
        guard let day = doctorCase.recheckAt else { return "" }
        return T("start.case.recheck", day.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale)))
    }
}
