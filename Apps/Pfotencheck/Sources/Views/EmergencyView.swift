import SwiftUI
import SwiftData
import PhotoCore

/// Notfall: zuerst die zwei Knöpfe, dann drei Zeichen am eigenen Tier und die vollständige Liste. Immer frei, ohne Abo, ohne Foto, ohne Netz lesbar.
struct EmergencyView: View {
    @Query(filter: #Predicate<Pet> { $0.passedAt == nil }, sort: \Pet.createdAt) private var pets: [Pet]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""
    @State private var species: Species?
    @State private var showFood = false
    @State private var example = DemoPet.dogLook()
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Das Tier im Bild: das gewählte, wenn es zur gezeigten Tierart gehört.
    private var pictured: Pet? {
        let own = pets.first { $0.id.uuidString == selectedRaw } ?? pets.first
        return own?.species == shown ? own : pets.first { $0.species == shown }
    }

    /// Eigenes Tier, sonst beim Hund der Beispielhund: Wo man hinsehen muss, zeigt auch er.
    private var signsLook: (look: PetLook, isExample: Bool)? {
        if let own = PetLook(pictured) {
            if SignMap.signs(own.anchors, shown).isEmpty { return nil }
            return (look: own, isExample: false)
        }
        guard shown == .dog, let example else { return nil }
        return (look: example, isExample: true)
    }

    private var shown: Species {
        species ?? (pets.first { $0.id.uuidString == selectedRaw } ?? pets.first)?.species ?? .dog
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("emergency.headline")).font(AppFont.text(.title, .semibold)).foregroundStyle(Palette.ink)
                                .accessibilityAddTraits(.isHeader)
                                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                            Text(T("emergency.sub")).font(AppFont.body).foregroundStyle(Palette.muted)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                        VStack(spacing: 6) {
                            EmergencyActions()
                            VetContactHint()
                            PoisonHelpRow()
                        }
                        if !typeSize.isAccessibilitySize, let map = signsLook {
                            VStack(alignment: .leading, spacing: 6) {
                                signsTitle
                                SignMap(look: map.look, signs: SignMap.signs(map.look.anchors, shown)).frame(height: 380)
                                    .padding(.horizontal, 8)
                                    .background { StageBackdrop().clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)) }
                                if map.isExample {
                                    Text(T("welcome.example")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                                        .frame(maxWidth: .infinity)
                                }
                                quickLinks(proxy)
                            }
                        } else {
                            // Ohne Bild beginnt die Liste gleich darunter: Der Sprung dorthin wäre doppelt.
                            quickLinks(proxy, listsSigns: false)
                        }
                        signs.id("signs")
                        TextSection(title: T("emergency.onTheWay")) {
                            Sentences(items: (1...4).map { T("emergency.way.\($0)") })
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            VetDisclaimer()
                            SourceLink(title: T("emergency.source"), url: Triage.sourceURL)
                            Text(T("emergency.status")).font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
            .paper()
            .sheet(isPresented: $showFood) { FoodCheckView(petID: pictured?.id) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var signsTitle: some View {
        Text(T("emergency.signs")).font(AppFont.section).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Zur vollständigen Liste weiter unten und zur Gift-Liste.
    private func quickLinks(_ proxy: ScrollViewProxy, listsSigns: Bool = true) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 16))
        return layout {
            if listsSigns {
                Button { withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { proxy.scrollTo("signs", anchor: .top) } } label: {
                    quickLabel(T("emergency.allSigns", Triage.redFlags(for: shown).count), "chevron.down")
                }
            }
            if listsSigns, !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            Button { showFood = true } label: { quickLabel(T("emergency.food"), "chevron.right") }
        }
        .buttonStyle(.plain)
    }

    private func quickLabel(_ title: String, _ symbol: String) -> some View {
        HStack(spacing: 8) {
            Text(title).font(AppFont.text(.body, .medium)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
            Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted).accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private var signs: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("emergency.allSigns", Triage.redFlags(for: shown).count)).font(AppFont.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: 8) {
                ForEach(Species.allCases) { item in
                    WordChip(title: T("species.\(item.rawValue)"), selected: item == shown) { species = item }
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Triage.redFlags(for: shown)) { flag in
                    Hairline()
                    flag.text().font(AppFont.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 12)
                }
            }
            .padding(.top, 4)
        }
    }
}

/// Schon vor dem ersten Tier (Begrüßung, Fragen, Name): ein Tipp zur Notfall-Seite, ohne etwas auszufüllen.
struct EmergencyDoor: View {
    @State private var isOpen = false

    var body: some View {
        RoundButton(symbol: "cross.case", label: T("tab.emergency")) { isOpen = true }
            .sheet(isPresented: $isOpen) {
                EmergencyView()
                    // Eigene Zeile, damit der Knopf die Überschrift nicht verdeckt.
                    .safeAreaInset(edge: .top, spacing: 0) {
                        CloseButton { isOpen = false }
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                            .background(Palette.page)
                    }
            }
    }
}

/// Bis zu drei Warnzeichen direkt am Tier. Nur wo der Punkt sicher erkannt ist; die vollständige Liste steht immer darunter.
struct SignMap: View {
    let look: PetLook
    let signs: [Sign]

    struct Sign: Identifiable, Equatable {
        let id: String
        let point: PhotoPoint
        /// Beschriftung auf der Seite, auf der der Punkt liegt.
        let isLeft: Bool
    }

    static func signs(_ anchors: PetAnchors, _ species: Species) -> [Sign] {
        guard species == .dog || species == .cat else { return [] }
        let wanted: [(String, PhotoPoint?)] = [
            ("breathing", anchors.points["nose"] ?? anchors.points["mouth"]),
            // Am Bild steht der Bauch nur beim Hund (Magendrehung); die Liste nennt ihn bei jedem Säugetier.
            ("belly", species == .dog ? anchors.points["belly"] : nil),
            ("fracture", anchors.points["leg"])
        ]
        return wanted.compactMap { id, point in point.map { Sign(id: id, point: $0, isLeft: $0.x < anchors.subject.midX) } }
    }

    /// Wie weit die Beschriftung über oder unter ihrem Punkt steht, damit sie neben dem Tier Platz hat.
    private func shift(_ sign: Sign, isWide: Bool) -> CGFloat {
        switch sign.id {
        case "breathing": return sign.isLeft ? 16 : 0
        case "fracture": return -30
        default: return sign.isLeft && isWide ? -52 : 0
        }
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let label: CGFloat = min(92, size.width * 0.27)
            // Das ganze Tier auf ruhiger Fläche: Die Beine stehen sichtbar auf dem Boden.
            let box = CGRect(x: label * 0.8, y: 16, width: size.width - label * 1.6, height: size.height - 32)
            let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
            let isWide = stage.frame.width * look.anchors.subject.rect.width > size.width - label * 2
            ZStack(alignment: .topLeading) {
                PetPhoto(look: look, stage: stage)
                ForEach(signs) { sign in
                    let ring = stage.place(sign.point)
                    // Unter dem Kopf ist das Tier breiter, dort rückt die Beschriftung etwas höher als der Punkt.
                    // Ein breites Tier reicht am Bauch bis unter die Beschriftung, dort rückt sie über den Rücken.
                    let y: CGFloat = ring.y + shift(sign, isWide: isWide)
                    let x: CGFloat = sign.isLeft ? label : size.width - label
                    LinkLine(from: CGPoint(x: x + (sign.isLeft ? 4 : -4), y: y), to: ring, endGap: 15, color: Palette.alarm)
                    SpotRing(color: Palette.alarm, diameter: 24, width: 4).position(ring)
                    Text(T("sign.\(sign.id)")).font(AppFont.text(.subheadline, .semibold)).foregroundStyle(Palette.ink)
                        .typesettingLanguage(Locale.Language(identifier: "und"))  // ganze Wörter statt „har-ter“
                        .lineLimit(4)
                        .minimumScaleFactor(0.75)
                        .multilineTextAlignment(sign.isLeft ? .trailing : .leading)
                        .frame(width: label, height: 84, alignment: sign.isLeft ? .trailing : .leading)
                        .position(x: sign.isLeft ? label / 2 : size.width - label / 2, y: y)
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(signs.map { T("sign.\($0.id)") }.joined(separator: ", "))
    }
}

/// Eigene Praxis hinterlegen, solange keine brauchbare Nummer gespeichert ist.
struct VetContactHint: View {
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @State private var showEditor = false

    var body: some View {
        if Contact.phoneURL(vetPhone) == nil {
            Button(T("emergency.addVet")) { showEditor = true }
                .buttonStyle(QuietButtonStyle())
                .sheet(isPresented: $showEditor) { VetContactEditor() }
        }
    }
}

/// Name und Telefonnummer der eigenen Tierarztpraxis (nur auf dem iPhone gespeichert).
struct VetContactEditor: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Contact.phoneKey) private var vetPhone = ""
    @AppStorage(Contact.nameKey) private var vetName = ""
    @State private var name = ""
    @State private var phone = ""
    @State private var didLoad = false

    /// Leer ist erlaubt (Nummer entfernen), eine unbrauchbare Nummer nicht: Sie fällt sonst erst im Notfall auf.
    private var isUsable: Bool { phone.trimmingCharacters(in: .whitespaces).isEmpty || Contact.phoneURL(phone) != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("vet.name"), text: $name)
                        .textContentType(.organizationName)
                    TextField(T("vet.phone"), text: $phone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                } footer: {
                    Text(isUsable ? T("vet.footer") : T("vet.invalid"))
                }
            }
            .navigationTitle(T("vet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        vetName = name.trimmingCharacters(in: .whitespaces)
                        vetPhone = phone.trimmingCharacters(in: .whitespaces)
                        dismiss()
                    }
                    .disabled(!isUsable)
                }
            }
            .keepsDraft(didLoad && (name != vetName || phone != vetPhone))
            .onAppear {
                guard !didLoad else { return }
                didLoad = true
                name = vetName
                phone = vetPhone
            }
        }
        .presentationDetents([.medium, .large])
    }
}
