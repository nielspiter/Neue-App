import SwiftUI
import SwiftData
import PhotoCore

/// „Heute“ in der neuen Gestaltung: Die Wasserlinie ist das Lineal, darunter liegen ein oder zwei Fänge in wahrer Länge, der Rekord zuerst.
/// Uhrzeit, Rekord und der Weg ins Fangbuch bleiben. Weitere Fänge, Gewässer, Köder und Schonzeiten folgen beim Rollen (`rows`).
struct BoldToday<Log: View, Rows: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    /// Das gemeinsame Gewässer; leer, wenn die Fänge an verschiedenen hängen.
    let place: String
    /// Höchstens zwei Fänge mit Länge, der führende zuerst.
    let items: [Catch]
    let records: Set<PersistentIdentifier>
    let now: Date
    /// „Noch 1 Foto gratis“ oder der Hinweis kurz vor der Obergrenze.
    let line: String?
    let onScan: () -> Void
    let onManual: () -> Void
    let onOpen: (Catch) -> Void
    @ViewBuilder let log: Log
    @ViewBuilder let rows: Rows
    @State private var barHeight: CGFloat = 130

    private var large: Bool { typeSize.isAccessibilitySize }
    private var entries: [BoldTodayMath.Entry] {
        items.map { item in
            BoldTodayMath.Entry(cm: item.lengthCm, end: item.shownLength.span?.upperBound ?? item.lengthCm, ratio: FishPicture.of(item).ratio)
        }
    }

    var body: some View {
        GeometryReader { geo in
            let room = max(geo.size.height - barHeight, 0)
            let plan = BoldTodayMath.plan(width: geo.size.width, room: room, fish: entries)
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 0) {
                        head(plan)
                        water(plan, room: room)
                        VStack(alignment: .leading, spacing: 0) {
                            if large { quietWays.padding(.horizontal, FangStyle.gutter) }
                            rows
                        }
                        .padding(.bottom, 24)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        // Vor dem Grund: Nur die Schrift wechselt in die dunkle Fassung, die Wassertiefe folgt dem Gerät.
                        .environment(\.colorScheme, .dark)
                        .background(BoldWater.deep)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [BoldWater.deep.opacity(0), BoldWater.deep], startPoint: .top, endPoint: .bottom)
                        .frame(height: 18)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                bar
            }
        }
        // Beim Ziehen über den Anfang hinaus kommt Himmel, über das Ende hinaus tiefes Wasser.
        .background {
            VStack(spacing: 0) {
                BoldWater.skyTop
                BoldWater.deep
            }
            .ignoresSafeArea()
        }
        // Hinter der Uhr bleibt immer Himmel, auch wenn die Seite gerollt ist.
        .safeAreaInset(edge: .top, spacing: 0) {
            BoldWater.skyTop
                .frame(height: 1)
                .background(BoldWater.skyTop.ignoresSafeArea(edges: .top))
                .accessibilityHidden(true)
        }
    }

    // MARK: Über Wasser

    private func head(_ plan: BoldTodayMath.Plan) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(FangStyle.font(32, .semibold))
                .foregroundStyle(FangStyle.ink)
                .lineLimit(large ? 2 : 1)
                .minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            FangStack(alignment: .center, spacing: 8) {
                if !place.isEmpty {
                    // Bei wenig Himmel (kleines iPhone) stehen dahinter Bäume: Dann bekommt das Gewässer denselben hellen Grund wie der Verweis.
                    let isOnTrees = !large && plan.sky < BoldTodayMath.openSky
                    Text(place)
                        .font(FangStyle.font(isOnTrees ? 15 : 17, .medium))
                        .foregroundStyle(FangStyle.ink)
                        .lineLimit(large ? 2 : 1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, isOnTrees ? 13 : 0)
                        .frame(minHeight: isOnTrees ? 36 : 0)
                        .background(Capsule().fill(FangStyle.paper.opacity(isOnTrees ? 0.9 : 0)))
                }
                Spacer(minLength: 0)
                log
            }
            // Bei großer Schrift bleibt unter den Worten ein Streifen Ufer frei.
            if large { Spacer(minLength: 96) }
        }
        .padding(.horizontal, FangStyle.gutter)
        .frame(maxWidth: .infinity, minHeight: large ? 0 : plan.sky, alignment: .topLeading)
        .background { BoldShore() }
        .clipped()
    }

    // MARK: Unter Wasser

    private func water(_ plan: BoldTodayMath.Plan, room: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BoldRuler(scale: plan.scale, marks: items.map(\.lengthCm))
            VStack(alignment: .leading, spacing: large ? 28 : 8) {
                ForEach(Array(items.enumerated()), id: \.element.persistentModelID) { index, item in
                    Button { onOpen(item) } label: { hung(item, index: index, plan: plan) }
                        .buttonStyle(.plain)
                }
            }
            .environment(\.colorScheme, .dark)
            // Über dem Knopf läuft die Seite weich aus: Davor endet die letzte Zeile.
            Spacer(minLength: BoldTodayMath.foot)
        }
        .frame(maxWidth: .infinity, minHeight: large ? 0 : max(room - plan.sky, 0), alignment: .topLeading)
        .background { BoldWaterColumn() }
        .overlay(alignment: .top) { BoldWaveLine().offset(y: -10) }
    }

    private func hung(_ item: Catch, index: Int, plan: BoldTodayMath.Plan) -> some View {
        let span = item.shownLength.span
        let band: ClosedRange<CGFloat>? = span.map { CGFloat($0.lowerBound) * plan.scale...CGFloat($0.upperBound) * plan.scale }
        let fish = BoldFish(figure: .of(item.fishSpecies), length: CGFloat(item.lengthCm) * plan.scale, band: band,
                            tint: index == 0 ? 0.5 : 0.7)
        return Group {
            if index == 1, plan.isBeside, !large {
                HStack(alignment: .top, spacing: 16) {
                    fish
                    VStack(alignment: .leading, spacing: 0) {
                        number(item, plan)
                        words(item, size: 18)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    fish
                    if large {
                        VStack(alignment: .leading, spacing: 0) {
                            number(item, plan)
                            words(item, size: 20)
                        }
                        .padding(.top, 10)
                    } else {
                        HStack(alignment: .center, spacing: 16) {
                            number(item, plan).layoutPriority(1)
                            words(item, size: 20)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .padding(.leading, BoldTodayMath.left)
        .padding(.trailing, FangStyle.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func number(_ item: Catch, _ plan: BoldTodayMath.Plan) -> some View {
        // Eine Spanne ist länger als eine Zahl und darum etwas kleiner.
        let size: CGFloat = item.shownLength.span == nil ? plan.numberSize : min(plan.numberSize, 48)
        return BigNumber(number: item.lengthLabel.number, unit: T("table.cm"), size: size, tint: .white)
    }

    /// Art, Rekord und Zeit; Geschätztes sagt es dazu.
    private func words(_ item: Catch, size: CGFloat) -> some View {
        let guessed = item.lengthLabel.origin == .estimated ? T("length.estimated.word") : ""
        return VStack(alignment: .leading, spacing: 1) {
            Text(item.displaySpecies)
                .font(FangStyle.font(size, .semibold))
                .foregroundStyle(FangStyle.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            if records.contains(item.persistentModelID) {
                Text(T("record.new"))
                    .font(FangStyle.font(17, .bold))
                    .foregroundStyle(FangStyle.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            Text(CatchTable.list(guessed, timeText(item), place.isEmpty ? item.water : ""))
                .font(FangStyle.font(15, .medium))
                .foregroundStyle(FangStyle.ink)
                .lineLimit(large ? 3 : 1)
                .minimumScaleFactor(0.6)
        }
    }

    /// Heute die Uhrzeit, sonst der Tag dazu.
    private func timeText(_ item: Catch) -> String {
        guard !item.clock.isDate(item.date, inSameDayAs: now) else { return CatchTable.timeText(item.date, calendar: item.clock) }
        return CatchTable.whenText(item.date, now: now, calendar: item.clock)
    }

    // MARK: Fester Knopf

    private var bar: some View {
        VStack(spacing: 4) {
            Button {
                Haptics.tap()
                onScan()
            } label: {
                if large {
                    Text(T("scan.short"))
                } else {
                    HStack(spacing: 10) {
                        Image(systemName: "camera").font(.system(size: 18, weight: .semibold)).accessibilityHidden(true)
                        Text(T("scan.button"))
                    }
                }
            }
            .buttonStyle(BoldWaterButtonStyle())
            .accessibilityLabel(T("scan.button"))
            // Bei großer Schrift stehen die leisen Wege oben beim Rollen, sonst bliebe für den Fisch kein Platz.
            if !large { quietWays }
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 10)
        .padding(.bottom, large ? 10 : 2)
        .environment(\.colorScheme, .dark)
        .background {
            ZStack {
                BoldWater.deep
                Color.clear
                    .overlay { Image("szene-grund").resizable().scaledToFill() }
                    .clipped()
                    .opacity(0.45)
                LinearGradient(stops: [.init(color: BoldWater.deep, location: 0), .init(color: BoldWater.deep.opacity(0.3), location: 0.5),
                                       .init(color: BoldWater.deep, location: 1)], startPoint: .top, endPoint: .bottom)
            }
            .accessibilityHidden(true)
        }
        .readsHeight($barHeight)
    }

    private var quietWays: some View {
        FangStack(spacing: 8) {
            if let line {
                Text(line)
                    .font(FangStyle.font(15))
                    .foregroundStyle(FangStyle.ink)
                    .lineLimit(large ? nil : 2)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
            Button(action: onManual) {
                HStack(spacing: 5) {
                    Text(T("manual.button")).multilineTextAlignment(.leading)
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).accessibilityHidden(true)
                }
                .font(FangStyle.font(15, .semibold))
                .foregroundStyle(FangStyle.ink)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
