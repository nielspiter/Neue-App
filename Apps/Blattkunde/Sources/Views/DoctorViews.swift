import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Doktor“: offene und abgeschlossene Fälle, neuer Fall.
struct DoctorView: View {
    let onNewCase: () -> Void
    @Query(sort: \DoctorCase.createdAt, order: .reverse) private var cases: [DoctorCase]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(T("doc.title"))
                        .font(HerbFont.name(32, relativeTo: .largeTitle))
                        .foregroundStyle(Herb.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("doc.intro"))
                        .font(HerbFont.text(15))
                        .foregroundStyle(Herb.mute)
                    Button(action: onNewCase) {
                        Label(T("doc.new"), systemImage: "camera")
                    }
                    .buttonStyle(BlockButtonStyle())
                    if cases.isEmpty {
                        Sheet(dashed: true) {
                            Text(T("doc.empty"))
                                .font(HerbFont.text(14))
                                .foregroundStyle(Herb.mute)
                        }
                    } else {
                        CaseList(cases: cases)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 120)
            }
            .herbSheet()
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct CaseList: View {
    let cases: [DoctorCase]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(cases) { item in
                NavigationLink {
                    CaseDetailView(doctorCase: item)
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        SpecimenThumb(photo: item.photo, size: 46)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("doc.case.number", String(format: "%02d", item.number), item.createdAt.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                                .font(HerbFont.mono(11))
                                .foregroundStyle(Herb.violet)
                            Text(item.diagnosis?.problem ?? "")
                                .font(HerbFont.text(15, weight: .semibold))
                                .foregroundStyle(Herb.ink)
                                .multilineTextAlignment(.leading)
                            Text(item.diagnosis?.plantName ?? "")
                                .font(HerbFont.text(13))
                                .foregroundStyle(Herb.mute)
                        }
                        Spacer()
                        Stamp(text: item.isOpen ? T("stamp.open") : T("stamp.closed"), color: item.isOpen ? Herb.violet : Herb.mute)
                    }
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
                Rectangle().fill(Herb.line).frame(height: 1)
            }
        }
    }
}

/// Fallblatt (Soll V7): das eine, das jetzt hilft; Ursachen A–C mit Wahrscheinlichkeit und Prüfhinweis; Schritte; Nachkontrolle.
struct CaseSheet: View {
    let diagnosis: Diagnosis
    let number: Int
    let date: Date
    let photo: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("doc.case.header", String(format: "%02d", number), diagnosis.plantName.uppercased(with: PlantLanguage.locale),
                       date.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                    .font(HerbFont.mono(11))
                    .foregroundStyle(Herb.violet)
                Text(diagnosis.problem)
                    .font(HerbFont.name(26, relativeTo: .title))
                    .foregroundStyle(Herb.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            HStack(alignment: .top, spacing: 14) {
                Group {
                    if let photo {
                        Image(uiImage: photo).resizable().scaledToFill()
                    } else {
                        LeafGlyph().padding(18)
                    }
                }
                .frame(width: 110, height: 120)
                .clipped()
                .background(Herb.card)
                .overlay(Rectangle().strokeBorder(Herb.line, lineWidth: 1))
                VStack(alignment: .leading, spacing: 4) {
                    FieldLabel(T("doc.quickfix"))
                    Text(diagnosis.quickFix)
                        .font(HerbFont.text(17, relativeTo: .headline, weight: .bold))
                        .foregroundStyle(Herb.ink)
                }
                .padding(.leading, 10)
                .overlay(alignment: .leading) { Rectangle().fill(Herb.violet).frame(width: 2) }
            }
            if !diagnosis.causes.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    FieldLabel(T("doc.causes"), color: Herb.ink)
                    ForEach(Array(diagnosis.causes.enumerated()), id: \.offset) { index, cause in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(alignment: .firstTextBaseline) {
                                Text("\(["A", "B", "C"][min(index, 2)]) · \(cause.title)")
                                    .font(HerbFont.text(16, weight: .bold))
                                Spacer()
                                LikelihoodMarks(level: cause.level)
                            }
                            Text(T("doc.check", cause.check))
                                .font(HerbFont.text(14))
                                .foregroundStyle(Herb.mute)
                        }
                        .foregroundStyle(Herb.ink)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            if !diagnosis.steps.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    FieldLabel(T("doc.steps"), color: Herb.ink)
                    ForEach(Array(diagnosis.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(index + 1).").font(HerbFont.mono(12, bold: true))
                            Text(step).font(HerbFont.text(15))
                        }
                        .foregroundStyle(Herb.ink)
                    }
                }
            }
        }
    }
}

/// Drei Kästchen für die Wahrscheinlichkeit (wie die Sicherheits-Balken).
struct LikelihoodMarks: View {
    let level: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<3, id: \.self) { index in
                Rectangle()
                    .fill(index < level ? Herb.ink : Color.clear)
                    .overlay(Rectangle().strokeBorder(Herb.ink, lineWidth: 1))
                    .frame(width: 12, height: 8)
            }
        }
        .accessibilityLabel(ConfidenceBars.label(level))
    }
}

/// Ergebnis der Diagnose direkt nach den Fotos.
struct DiagnosisResultView: View {
    let image: UIImage
    let diagnosis: Diagnosis
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: (Bool) -> Void

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var cases: [DoctorCase]
    @Query private var specimens: [Specimen]

    private var nextNumber: Int { Ledger.nextNumber(existing: cases.map(\.number)) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if isDemo { DemoMark() }
                CaseSheet(diagnosis: diagnosis, number: nextNumber, date: .now, photo: image)
                Sheet(dashed: true) {
                    HStack {
                        Text(T("doc.recheck", recheckDate.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                            .font(HerbFont.text(15, weight: .semibold))
                            .foregroundStyle(Herb.ink)
                        Spacer()
                        Stamp(text: T("stamp.planned"))
                    }
                }
                Text(T("doc.disclaimer"))
                    .font(HerbFont.text(12, relativeTo: .caption))
                    .foregroundStyle(Herb.mute)
                Button(action: onRetake) {
                    Label(T("doc.retake"), systemImage: "camera")
                }
                .buttonStyle(OutlineButtonStyle())
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 0) {
                Button { onDone(false) } label: { Text(T("doc.close")) }
                    .buttonStyle(BlockButtonStyle())
                    .frame(maxWidth: 140)
                Button(action: save) { Label(T("doc.save"), systemImage: "calendar.badge.clock") }
                    .buttonStyle(BlockButtonStyle(violet: true))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Herb.sheet)
        }
        .herbSheet()
    }

    private var recheckDate: Date {
        Calendar.current.date(byAdding: .day, value: diagnosis.recheckDays, to: .now) ?? .now
    }

    private func save() {
        let item = DoctorCase(number: nextNumber, diagnosis: diagnosis, photo: PhotoStore.jpeg(image))
        context.insert(item)
        try? context.save()
        Achievements.evaluate(specimens: specimens, cases: cases + [item], badges: badges)
        let number = item.number
        let plant = diagnosis.plantName
        let days = diagnosis.recheckDays
        Task {
            if await Reminders.requestPermission() {
                await Reminders.scheduleOnce(id: "pflanzen.recheck.\(number)", afterDays: days, hour: 18,
                                             title: AppRecipe.displayName, body: T("rem.recheck", plant))
            }
        }
        onDone(true)
    }
}

/// Gespeicherter Fall: Fallblatt, Nachkontrolle erledigen oder Fall schließen.
struct CaseDetailView: View {
    @Bindable var doctorCase: DoctorCase
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Query private var cases: [DoctorCase]
    @Query private var specimens: [Specimen]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let diagnosis = doctorCase.diagnosis {
                    CaseSheet(diagnosis: diagnosis, number: doctorCase.number, date: doctorCase.createdAt,
                              photo: doctorCase.photo.flatMap(UIImage.init(data:)))
                }
                if doctorCase.isOpen {
                    if let recheck = doctorCase.recheckAt {
                        Text(T("doc.recheck", recheck.formatted(.dateTime.day().month(.twoDigits).locale(PlantLanguage.locale))))
                            .font(HerbFont.text(15, weight: .semibold))
                            .foregroundStyle(Herb.ink)
                    }
                    Button {
                        doctorCase.closedAt = .now
                        try? context.save()
                        Reminders.cancel(["pflanzen.recheck.\(doctorCase.number)"])
                        Achievements.evaluate(specimens: specimens, cases: cases, badges: badges)
                    } label: {
                        Label(T("doc.healed"), systemImage: "checkmark")
                    }
                    .buttonStyle(BlockButtonStyle(violet: true))
                } else if let closed = doctorCase.closedAt {
                    Text(T("doc.closed.on", closed.formatted(.dateTime.day().month(.twoDigits).year().locale(PlantLanguage.locale))))
                        .font(HerbFont.mono(12))
                        .foregroundStyle(Herb.mute)
                }
            }
            .padding(20)
        }
        .herbSheet()
    }
}
