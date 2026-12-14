import SwiftUI
import SwiftData
import PhotoCore

/// Start nach Entwurf Platz 1: Name mit Zählern, großer Foto-Knopf, letzter Beleg als Herbar-Etikett, Gift-Felder,
/// Gießstreifen der Woche, offener Doktor-Fall.
struct StartView: View {
    let onScan: () -> Void
    let onDoctor: () -> Void
    let onGarden: () -> Void

    @Query(sort: \Specimen.createdAt, order: .reverse) private var specimens: [Specimen]
    @Query(sort: \DoctorCase.createdAt, order: .reverse) private var cases: [DoctorCase]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                Button(action: onScan) {
                    Label(T("start.scan"), systemImage: "camera")
                }
                .buttonStyle(BlockButtonStyle())
                .accessibilityHint(T("start.scan.hint"))

                if let latest = specimens.first, let analysis = latest.analysis {
                    LatestSpecimenCard(specimen: latest, analysis: analysis)
                    ToxicGrid(toxicity: analysis.toxicity)
                } else {
                    EmptySpecimenCard(onScan: onScan)
                }

                let garden = specimens.filter(\.inGarden)
                if !garden.isEmpty {
                    WeekStrip(plants: Array(garden.prefix(4)), title: T("start.week"))
                        .onTapGesture(perform: onGarden)
                }

                if let open = cases.first(where: \.isOpen) {
                    OpenCaseRow(doctorCase: open)
                } else {
                    Button(action: onDoctor) {
                        Label(T("start.doctor"), systemImage: "stethoscope")
                    }
                    .buttonStyle(OutlineButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 120)
        }
        .herbSheet()
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(AppRecipe.displayName)
                .font(HerbFont.name(32, relativeTo: .largeTitle))
                .foregroundStyle(Herb.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Text(T("start.counts", specimens.count, specimens.filter(\.inGarden).count))
                .font(HerbFont.mono(11))
                .foregroundStyle(Herb.mute)
        }
    }
}

/// Letzter Beleg als Herbar-Etikett: gezeichnetes Blatt/Foto, Klebestreifen, Etikett mit Nummer, Name, Sicherheit.
struct LatestSpecimenCard: View {
    let specimen: Specimen
    let analysis: PlantID

    var body: some View {
        Sheet {
            HStack(alignment: .bottom, spacing: 14) {
                ZStack(alignment: .bottomLeading) {
                    SpecimenThumb(photo: specimen.photo, size: 104)
                    Tape(width: 40).offset(x: 30, y: 6)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("label.number", Ledger.format(specimen.number), specimen.createdAt.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                        .font(HerbFont.mono(11))
                        .foregroundStyle(Herb.violet)
                    Text(analysis.commonName)
                        .font(HerbFont.name(22))
                        .foregroundStyle(Herb.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Text(analysis.botanicalName)
                        .font(HerbFont.botanical(15))
                        .foregroundStyle(Herb.mute)
                    ConfidenceBars(level: analysis.confidenceLevel)
                        .padding(.top, 4)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Herb.line, lineWidth: 1))
            }
            if !analysis.features.isEmpty {
                Text(T("start.recognized", analysis.features.count))
                    .font(HerbFont.mono(11))
                    .foregroundStyle(Herb.violet)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Herb.ochre))
                    .padding(.top, 8)
            }
        }
        .accessibilityElement(children: .combine)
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
        Sheet(dashed: true) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("start.case", String(format: "%02d", doctorCase.number), doctorCase.diagnosis?.plantName ?? ""))
                        .font(HerbFont.text(15, weight: .semibold))
                        .foregroundStyle(Herb.ink)
                    if let recheck = doctorCase.recheckAt {
                        Text(T("start.case.recheck", recheck.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                            .font(HerbFont.text(14))
                            .foregroundStyle(Herb.mute)
                    }
                }
                Spacer()
                Stamp(text: T("stamp.open"))
            }
        }
        .accessibilityElement(children: .combine)
    }
}
