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

    /// Gartenpflanzen, die heute (oder überfällig) gegossen werden wollen.
    private var dueToday: [Specimen] {
        specimens.filter(\.inGarden).filter {
            (Watering.daysUntilDue(lastWatered: $0.lastWatered, everyDays: $0.waterEveryDays) ?? 999) <= 0
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                Sheet { identifyBlock }
                Sheet { todayBlock }

                if let latest = specimens.first, let analysis = latest.analysis {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHead(title: T("start.latest"), trailing: T("start.counts", specimens.count, specimens.filter(\.inGarden).count))
                            .padding(.top, 4)
                        LatestSpecimenCard(specimen: latest, analysis: analysis)
                        ToxicGrid(toxicity: analysis.toxicity)
                    }
                } else {
                    EmptySpecimenCard(onScan: onScan)
                }

                if let open = cases.first(where: \.isOpen) {
                    OpenCaseRow(doctorCase: open)
                } else {
                    Button(action: onDoctor) {
                        Label(T("start.doctor"), systemImage: "stethoscope")
                    }
                    .buttonStyle(OutlineButtonStyle())
                }

                Button { showsLight = true } label: {
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("start.light")).font(.system(size: 16, weight: .medium)).foregroundStyle(Herb.ink)
                            Text(T("start.light.body")).font(.system(size: 14)).foregroundStyle(Herb.mute)
                        }
                        Spacer()
                        Image(systemName: "sun.max").font(.system(size: 18, weight: .light)).foregroundStyle(Herb.violet)
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Herb.mute)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(Herb.style == .haarlinie ? 0 : 16)
                .background(
                    RoundedRectangle(cornerRadius: Herb.radius, style: .continuous)
                        .fill(Herb.style == .haarlinie ? Color.clear : Herb.card)
                        .shadow(color: .black.opacity(Herb.style == .lichtblatt ? 0.05 : 0), radius: 8, y: 4)
                )
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 120)
        }
        .herbSheet()
        .sheet(isPresented: $showsLight) { LightMeterView() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(PlantLanguage.locale)))
                .font(.system(size: 13))
                .foregroundStyle(Herb.mute)
            Text(AppRecipe.displayName)
                .font(HerbFont.name(32, relativeTo: .largeTitle))
                .foregroundStyle(Herb.ink)
                .accessibilityAddTraits(.isHeader)
        }
    }

    /// Bestimmen-Feld: vier Foto-Plätze zeigen, was die KI sicherer macht (Soll P1, bis zu 4 Fotos).
    private var identifyBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHead(title: T("start.identify.title"))
            Text(T("start.identify.body"))
                .font(.system(size: 15))
                .foregroundStyle(Herb.mute)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                slot(T("start.slot.leaf"), filled: true)
                slot(T("scan.extra.flower"), filled: false)
                slot(T("start.slot.stem"), filled: false)
                slot(T("scan.extra.whole"), filled: false)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("start.identify.body"))
            .onTapGesture(perform: onScan)
            Button(action: onScan) {
                Label(T("start.photo"), systemImage: "camera")
            }
            .buttonStyle(BlockButtonStyle())
            .accessibilityHint(T("start.scan.hint"))
        }
    }

    private func slot(_ title: String, filled: Bool) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(filled ? Herb.ochre : Color.clear)
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Herb.line, style: StrokeStyle(lineWidth: 1, dash: filled ? [] : [4, 3]))
                if filled {
                    LeafGlyph().padding(14)
                } else {
                    Image(systemName: "plus").font(.system(size: 15, weight: .light)).foregroundStyle(Herb.mute)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(filled ? Herb.ink : Herb.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    /// Nur die Aufgaben von heute (Gießen); tippen öffnet den Garten.
    private var todayBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHead(title: T("start.today"), trailing: dueToday.isEmpty ? "" : T("start.today.count", dueToday.count))
                .padding(.bottom, 8)
            if dueToday.isEmpty {
                Text(T("start.today.none"))
                    .font(.system(size: 15))
                    .foregroundStyle(Herb.mute)
                    .padding(.vertical, 4)
            } else {
                ForEach(Array(dueToday.prefix(4).enumerated()), id: \.element.id) { index, plant in
                    HStack(spacing: 12) {
                        SpecimenThumb(photo: plant.photo, size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(plant.displayName).font(.system(size: 15, weight: .medium)).foregroundStyle(Herb.ink).lineLimit(1)
                            Text(Watering.dueLabel(lastWatered: plant.lastWatered, everyDays: plant.waterEveryDays))
                                .font(.system(size: 14)).foregroundStyle(Herb.mute)
                        }
                        Spacer()
                        Circle().strokeBorder(Herb.line, lineWidth: 1.5).frame(width: 22, height: 22)
                    }
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onGarden)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                    if index < min(dueToday.count, 4) - 1 { HairLine() }
                }
            }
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
