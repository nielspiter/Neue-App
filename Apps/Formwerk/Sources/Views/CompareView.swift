import SwiftUI
import SwiftData
import PhotoCore

/// Vorher und Nachher: zwei Check-ins wählen, mit Schieberegler übereinander oder nebeneinander vergleichen.
struct CompareView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]

    let onCheckIn: () -> Void

    @State private var beforeID: UUID?
    @State private var afterID: UUID?
    @State private var split: CGFloat = 0.5
    @State private var sideBySide = false
    @State private var shareImage: Image?
    @State private var pendingDelete: CheckIn?

    private var before: CheckIn? { checkIns.first { $0.id == beforeID } ?? checkIns.first }
    private var after: CheckIn? { checkIns.first { $0.id == afterID } ?? checkIns.last }
    private var hideNumbers: Bool { planStore.plan?.hideBodyFat ?? false }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if checkIns.count < 2 {
                        Card {
                            EmptyStateView(
                                systemImage: "rectangle.split.2x1",
                                title: T("compare.empty.title"),
                                message: checkIns.isEmpty ? T("compare.empty.none") : T("compare.empty.one"),
                                actionTitle: checkIns.isEmpty ? T("home.first.cta") : nil,
                                action: checkIns.isEmpty ? onCheckIn : nil
                            )
                        }
                    } else if let before, let after {
                        pickers
                        viewer(before: before, after: after)
                        deltas(before: before, after: after)
                    }
                    if !checkIns.isEmpty {
                        SectionHeader(T("compare.all"), trailing: "\(checkIns.count)")
                        ForEach(Array(checkIns.reversed())) { checkIn in
                            NavigationLink {
                                CheckInDetailView(checkIn: checkIn)
                            } label: {
                                CheckInRow(checkIn: checkIn, hideNumbers: hideNumbers)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) { pendingDelete = checkIn } label: {
                                    Label(T("common.delete"), systemImage: "trash")
                                }
                            }
                        }
                    }
                    Text(T("compare.private")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            .screenBackground()
            .navigationTitle(T("tab.compare"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if checkIns.count >= 2, let shareImage {
                        ShareLink(item: shareImage, preview: SharePreview(T("compare.share"), image: shareImage)) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(T("compare.share"))
                    }
                }
            }
            .task(id: "\(before?.id.uuidString ?? "")\(after?.id.uuidString ?? "")") { renderShare() }
            .confirmationDialog(T("compare.delete.title"), isPresented: Binding(
                get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }
            ), titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) {
                    if let pendingDelete { context.delete(pendingDelete) }
                    try? context.save()
                    pendingDelete = nil
                }
            }
        }
    }

    private var pickers: some View {
        HStack(spacing: 10) {
            picker(title: T("compare.before"), selection: $beforeID, current: before)
            Image(systemName: "arrow.right").foregroundStyle(.secondary)
            picker(title: T("compare.after"), selection: $afterID, current: after)
            Spacer()
            Button {
                withAnimation(.snappy) { sideBySide.toggle() }
            } label: {
                Image(systemName: sideBySide ? "square.split.diagonal" : "rectangle.split.2x1")
                    .font(.body.weight(.semibold))
                    .frame(width: 40, height: 40)
                    .background(theme.accent.opacity(0.12), in: Circle())
            }
            .accessibilityLabel(sideBySide ? T("compare.mode.slider") : T("compare.mode.side"))
        }
    }

    private func picker(title: String, selection: Binding<UUID?>, current: CheckIn?) -> some View {
        Menu {
            ForEach(checkIns) { checkIn in
                Button(checkIn.date.formatted(date: .abbreviated, time: .omitted)) { selection.wrappedValue = checkIn.id }
            }
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                Text(current?.date.shortDay ?? "–").font(theme.font(.subheadline, weight: .bold))
            }
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(Color.secondary.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .accessibilityLabel("\(title): \(current?.date.formatted(date: .long, time: .omitted) ?? "")")
    }

    @ViewBuilder
    private func viewer(before: CheckIn, after: CheckIn) -> some View {
        if sideBySide {
            HStack(spacing: 8) {
                labeled(before, label: T("compare.before"))
                labeled(after, label: T("compare.after"))
            }
            .frame(height: 320)
        } else {
            GeometryReader { geo in
                let width = geo.size.width
                ZStack(alignment: .leading) {
                    CheckInPhoto(data: after.photo, cornerRadius: 0)
                        .frame(width: width, height: geo.size.height)
                    CheckInPhoto(data: before.photo, cornerRadius: 0)
                        .frame(width: width, height: geo.size.height)
                        .mask(alignment: .leading) {
                            Rectangle().frame(width: width * split)
                        }
                    Rectangle().fill(.white).frame(width: 3).offset(x: width * split - 1.5)
                        .shadow(radius: 3)
                    Image(systemName: "arrow.left.and.right")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 38, height: 38)
                        .background(.white, in: Circle())
                        .shadow(radius: 4)
                        .offset(x: width * split - 19)
                }
                .overlay(alignment: .topLeading) { tag(T("compare.before")).padding(10) }
                .overlay(alignment: .topTrailing) { tag(T("compare.after")).padding(10) }
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                    split = min(max(value.location.x / max(width, 1), 0.02), 0.98)
                })
                .accessibilityElement()
                .accessibilityLabel(T("compare.slider"))
                .accessibilityValue("\(Int(split * 100)) %")
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: split = min(split + 0.1, 0.98)
                    case .decrement: split = max(split - 0.1, 0.02)
                    @unknown default: break
                    }
                }
            }
            .frame(height: 420)
        }
    }

    private func labeled(_ checkIn: CheckIn, label: String) -> some View {
        CheckInPhoto(data: checkIn.photo, cornerRadius: theme.cornerRadius)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .topLeading) { tag("\(label) · \(checkIn.date.shortDay)").padding(8) }
    }

    private func tag(_ text: String) -> some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(.black.opacity(0.45), in: Capsule())
    }

    private func deltas(before: CheckIn, after: CheckIn) -> some View {
        let days = Calendar.current.dateComponents([.day], from: before.date, to: after.date).day ?? 0
        let regionDeltas: [RegionDelta] = {
            guard let a = before.analysis, let b = after.analysis else { return [] }
            return CheckInMath.regionDeltas(from: a, to: b)
        }()
        let improved = regionDeltas.filter { Trend(before: $0.before, after: $0.after) == .up }.count
        return Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("compare.between", abs(days))).font(theme.heading(.headline))
                HStack(spacing: 10) {
                    if !regionDeltas.isEmpty {
                        StatTile(value: "\(improved)/\(regionDeltas.count)", label: T("compare.improved"), systemImage: "arrow.up.right")
                    }
                    if !hideNumbers, before.bfHigh > 0, after.bfHigh > 0 {
                        StatTile(value: BodyFatChange.short(before: before.bodyFat, after: after.bodyFat), label: T("compare.bf"), systemImage: "percent")
                            .accessibilityLabel(T("compare.bf") + ": " + BodyFatChange.text(before: before.bodyFat, after: after.bodyFat))
                    }
                    if before.weightKg > 0, after.weightKg > 0 {
                        StatTile(value: signed(after.weightKg - before.weightKg) + " kg", label: T("compare.weight"), systemImage: "scalemass.fill")
                    }
                }
                ForEach(regionDeltas) { item in
                    RegionBar(region: item.region, score: item.after, previous: item.before)
                }
                Text(T("compare.hint")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func signed(_ value: Double) -> String {
        (value > 0 ? "+" : "") + value.formatted(.number.precision(.fractionLength(1)))
    }

    private func renderShare() {
        guard let before, let after, before.id != after.id else { shareImage = nil; return }
        let card = CompareShareCard(before: before.photo, after: after.photo,
                                    beforeDate: before.date.shortDay, afterDate: after.date.shortDay, theme: theme)
        if let image = ShareImage.render(card) { shareImage = Image(uiImage: image) }
    }
}

/// Zeile eines Check-ins in der Liste.
struct CheckInRow: View {
    @Environment(\.theme) private var theme
    let checkIn: CheckIn
    let hideNumbers: Bool

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                CheckInPhoto(data: checkIn.photo, cornerRadius: 12).frame(width: 48, height: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text(checkIn.date.formatted(date: .long, time: .omitted)).font(theme.font(.headline, weight: .semibold))
                    Text(checkIn.analysis?.summary ?? "").font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
                Spacer()
                if !hideNumbers, checkIn.bfHigh > 0 {
                    Text(checkIn.bodyFat.text)
                        .font(theme.font(.subheadline, weight: .bold))
                        .monospacedDigit()
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Gespeicherten Check-in noch einmal ansehen.
struct CheckInDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    let checkIn: CheckIn

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        CheckInPhoto(data: checkIn.photo).frame(width: 180, height: 240)
                        ForEach(Array(checkIn.otherPhotos.enumerated()), id: \.offset) { _, data in
                            CheckInPhoto(data: data).frame(width: 135, height: 180)
                        }
                    }
                }
                if let analysis = checkIn.analysis {
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            if planStore.plan?.hideBodyFat != true {
                                KeyValueRow(T("result.bodyFat"), value: checkIn.bodyFat.text, systemImage: "percent")
                                BodyFatScale(range: checkIn.bodyFat)
                            }
                            if checkIn.weightKg > 0 {
                                KeyValueRow(T("compare.weight"), value: checkIn.weightKg.oneDecimal + " kg", systemImage: "scalemass.fill")
                            }
                            if !analysis.summary.isEmpty { Text(analysis.summary).font(theme.font(.subheadline)) }
                        }
                    }
                    Card {
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(analysis.visibleRegions) { rating in
                                RegionBar(region: rating.region, score: rating.score, comment: rating.comment)
                            }
                        }
                    }
                    ForEach(Array(analysis.focus.enumerated()), id: \.offset) { index, focus in
                        FocusCard(focus: focus, index: index + 1)
                    }
                }
                MedicalDisclaimer()
            }
            .padding(20)
        }
        .screenBackground()
        .navigationTitle(checkIn.date.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Teilen-Bild Vorher/Nachher im Hochformat. Nur auf ausdrücklichen Wunsch des Nutzers.
struct CompareShareCard: View {
    let before: Data?
    let after: Data?
    let beforeDate: String
    let afterDate: String
    let theme: Theme

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                photo(before, date: beforeDate)
                photo(after, date: afterDate)
            }
            Text("Formwerk").font(.system(.headline, design: theme.fontDesign, weight: .heavy)).opacity(0.9)
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(width: 360, height: 560)
        .background(theme.gradient)
        .environment(\.colorScheme, .light)
    }

    private func photo(_ data: Data?, date: String) -> some View {
        VStack(spacing: 6) {
            Group {
                if let data, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Color.white.opacity(0.2)
                }
            }
            .frame(width: 156, height: 430)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            Text(date).font(.caption.weight(.bold))
        }
    }
}
