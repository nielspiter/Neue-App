import SwiftUI
import SwiftData
import PhotoCore

/// Start nach Grundstil „Haarlinie“ (Entwurf entwuerfe/leicht/haarlinie/1-entdecken.html): Datum + Name, Bestimmen-Feld mit vier
/// Foto-Plätzen (Blatt, Blüte, Stamm, ganze Pflanze) und einem schwarzen Hauptknopf, darunter nur die Aufgaben von heute,
/// der letzte Beleg, ein offener Doktor-Fall und der Lichtmesser. Abschnitte nur durch feine Linien getrennt.
struct StartView: View {
    let onScan: () -> Void
    let onDoctor: () -> Void
    let onGarden: () -> Void

    @Query(sort: \Specimen.createdAt, order: .reverse) private var specimens: [Specimen]
    @Query(sort: \DoctorCase.createdAt, order: .reverse) private var cases: [DoctorCase]
    @State private var showsLight = false
    /// Eben abgehakt (Blattkunde-D16): bleibt kurz mit „Gegossen ✓“ stehen, dann verschwindet die Zeile.
    @State private var justWatered: [Specimen] = []
    @Environment(\.modelContext) private var context

    private func markWatered(_ plant: Specimen) {
        Watering.markWatered(plant)
        try? context.save()
        justWatered.append(plant)
        Task {
            await Watering.schedule(for: plant)
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.easeOut(duration: 0.25)) { justWatered.removeAll { $0.id == plant.id } }
        }
    }

    /// Gartenpflanzen, die heute (oder überfällig) gegossen werden wollen; eben abgehakte bleiben kurz stehen.
    private var dueToday: [Specimen] {
        let due = Watering.dueToday(specimens)
        return due + justWatered.filter { plant in !due.contains { $0.id == plant.id } }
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
                        SectionHead(title: T("start.latest"), trailing: T("start.counts", specimens.count, specimens.filter(\.inGarden).count))
                        LatestSpecimenCard(specimen: latest, analysis: analysis)
                    }
                } else {
                    EmptySpecimenCard(onScan: onScan)
                }

                VStack(spacing: 0) {
                    if let open = cases.first(where: \.isOpen) {
                        Button(action: onDoctor) { OpenCaseRow(doctorCase: open) }.buttonStyle(.plain)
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

    /// Start: eine Frage, ein Knopf (Prüfung 22.12., Blattkunde-D3). Mehrere Fotos erklärt erst die Kamera.
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(PlantLanguage.locale)))
                .font(.system(size: 13))
                .foregroundStyle(Herb.mute)
            Text(T("start.question"))
                .font(.system(size: 30, weight: .semibold))
                .foregroundStyle(Herb.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 12)
    }

    /// Nur die Aufgaben von heute (Gießen); tippen öffnet den Garten.
    private var todayBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            if dueToday.isEmpty {
                Label(T("start.today.none"), systemImage: "drop")
                    .font(.system(size: 15))
                    .foregroundStyle(Herb.mute)
            } else {
                SectionHead(title: T("start.today"), trailing: T(dueToday.count == 1 ? "start.today.count.one" : "start.today.count", dueToday.count))
                    .padding(.bottom, 4)
                ForEach(Array(dueToday.prefix(4).enumerated()), id: \.element.id) { index, plant in
                    let done = justWatered.contains { $0.id == plant.id }
                    HStack(spacing: 12) {
                        SpecimenThumb(photo: plant.photo, size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(plant.displayName).font(.system(size: 15, weight: .medium)).foregroundStyle(Herb.ink).lineLimit(1)
                            Text(done ? T("water.today.done") : Watering.dueLabel(lastWatered: plant.lastWatered, everyDays: plant.waterEveryDays))
                                .font(.system(size: 14)).foregroundStyle(Herb.mute)
                        }
                        Spacer(minLength: 8)
                        // Abhaken wirkt wirklich: gegossen = jetzt, nächster Termin wird neu geplant (Blattkunde-P3).
                        // Knopf sagt, was er tut (Blattkunde-D16, kurz, damit die Zeile flach bleibt); danach kurz „Gegossen ✓“.
                        Button { markWatered(plant) } label: {
                            Label(done ? T("watered.done") : T("watered.mark.short"), systemImage: done ? "checkmark" : "drop.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Herb.water)
                                .lineLimit(1)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Herb.water.opacity(0.12)))
                        }
                        .buttonStyle(.plain)
                        .disabled(done)
                        .fixedSize()
                        .accessibilityLabel(done ? T("watered.done") : T("start.watered.a11y", plant.displayName))
                        .accessibilityIdentifier("start.watered.\(plant.number)")
                    }
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onGarden)
                    if index < min(dueToday.count, 4) - 1 { HairLine() }
                }
            }
        }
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
                Text(title).font(.system(size: 16, weight: .medium)).foregroundStyle(Herb.ink)
                Text(detail).font(.system(size: 14)).foregroundStyle(Herb.mute).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if !trailing.isEmpty {
                Text(trailing).font(.system(size: 13, weight: .medium)).foregroundStyle(Herb.violet)
            }
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Herb.mute)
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
        HStack(alignment: .top, spacing: 16) {
            SpecimenSheet(specimen: specimen, analysis: analysis)
                .frame(width: 176)
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    FieldLabel(T("start.certainty"))
                    ConfidenceBars(level: analysis.confidenceLevel)
                }
                if !analysis.features.isEmpty {
                    Text(T("start.recognized", analysis.features.count))
                        .font(.system(size: 14))
                        .foregroundStyle(Herb.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(alignment: .leading, spacing: 4) {
                    toxLine(T("tox.kids"), analysis.toxicity.humans)
                    toxLine(T("tox.cat.short"), analysis.toxicity.cats)
                    toxLine(T("tox.dog.short"), analysis.toxicity.dogs)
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
            Text(who).font(.system(size: 13)).foregroundStyle(Herb.mute)
            Text(level.label).font(.system(size: 13, weight: .medium)).foregroundStyle(level.isHarmful ? Herb.warn : Herb.ink)
        }
    }
}

struct EmptySpecimenCard: View {
    let onScan: () -> Void

    var body: some View {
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
        .onTapGesture(perform: onScan)
    }
}

/// Gießstreifen der Woche (Soll V8): Mo–So, heute hervorgehoben, Tropfen an Gießtagen.
struct WeekStrip: View {
    let plants: [Specimen]
    let title: String

    var body: some View {
        let days = Watering.weekDays()
        let today = Calendar.current.startOfDay(for: .now)
        VStack(alignment: .leading, spacing: 6) {
            FieldLabel(title, color: Herb.ink)
            HStack(spacing: 0) {
                Color.clear.frame(maxWidth: .infinity)
                ForEach(days, id: \.self) { day in
                    Text(day.formatted(.dateTime.weekday(.abbreviated).locale(PlantLanguage.locale)))
                        .font(HerbFont.mono(10))
                        .foregroundStyle(day == today ? Herb.violet : Herb.mute)
                        .frame(width: 30)
                }
            }
            ForEach(plants) { plant in
                let week = Watering.week(lastWatered: plant.lastWatered, everyDays: plant.waterEveryDays)
                HStack(spacing: 0) {
                    Text(plant.displayName)
                        .font(HerbFont.text(14))
                        .foregroundStyle(Herb.ink)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                        Group {
                            if week[index] {
                                Image(systemName: "drop.fill")
                                    .font(.system(size: 12))
                                    .foregroundStyle(day == today ? Herb.violet : Herb.ink)
                            } else {
                                Text("·").font(HerbFont.mono(12)).foregroundStyle(Herb.line)
                            }
                        }
                        .frame(width: 30, height: 24)
                        .background(day == today ? Herb.violet.opacity(0.08) : Color.clear)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("week.a11y", plant.displayName, Watering.dueLabel(lastWatered: plant.lastWatered, everyDays: plant.waterEveryDays)))
                Rectangle().fill(Herb.line).frame(height: 1)
            }
        }
    }
}

struct OpenCaseRow: View {
    let doctorCase: DoctorCase

    var body: some View {
        StartRow(
            symbol: "stethoscope",
            title: T("start.case", String(format: "%02d", doctorCase.number), doctorCase.diagnosis?.plantName ?? ""),
            detail: doctorCase.recheckAt.map { T("start.case.recheck", $0.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))) } ?? "",
            trailing: T("stamp.open")
        )
    }
}
