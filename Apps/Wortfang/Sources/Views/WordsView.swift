import SwiftUI
import PhotoCore

/// „Wörter“: jedes Wort mit dem Ausschnitt seines Dings, alphabetisch, nach dem, was heute fehlt, oder nach Foto.
/// Ein Wort antippen klappt es auf: Foto mit Schild, Übersetzung, Satz, Ton, Üben und Bearbeiten.
/// Gezählt werden eigene Wörter und alles schon Geübte; ungeübte Wörter des Startpakets stehen im Reiter daneben.
struct WordsView: View {
    @Environment(WortSpeicher.self) private var store
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard
    @AppStorage(AppRecipe.minutesKey) private var minuten = 10
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onRound: () -> Void
    let onCatch: () -> Void
    @State private var ansicht = "az"
    @State private var sucht = false
    @State private var suche = ""
    @FocusState private var fokus: Bool

    private struct Abschnitt: Identifiable {
        let id: String
        var titel: String?
        let woerter: [WordCard]
    }

    var body: some View {
        let szenen = store.sceneList(language: target)
        let alle = szenen.flatMap(\.words)
        let meine = Register.meine(alle)
        let stand = store.stand(language: target, minuten: minuten)
        let pruefen = alle.filter(\.needsReview)
        let teile = abschnitte(szenen: szenen, alle: alle, meine: meine, stand: stand, pruefen: pruefen)
        // Neue Gestaltung: Noch kein eigenes und kein geübtes Wort, dann stehen hier die Wörter der ersten Runde.
        let leer: Bool = LookVariant.shown(lookRaw) == .bold && !sucht && ansicht == "az" && meine.isEmpty
        let erste: [WordCard] = leer && !stand.fertig ? stand.runde : []
        return NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    SeitenKopf(titel: meine.isEmpty ? T("words.title") : TN("words.count", meine.count),
                               symbol: sucht ? "xmark" : "magnifyingglass", ansage: sucht ? T("common.close") : suchHinweis) {
                        sucht.toggle()
                        suche = ""
                        fokus = sucht
                    }
                    if sucht {
                        SuchFeld(hinweis: suchHinweis, text: $suche, fokus: $fokus).padding(.vertical, 6)
                    } else {
                        TextReiter(reiter: reiter(pruefen: pruefen.count), wahl: $ansicht).padding(.top, -6)
                    }
                    if !erste.isEmpty {
                        ErsteWoerter(runde: erste)
                    } else if teile.isEmpty {
                        Text(leerText).schrift(.text).foregroundStyle(Stil.leise)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 12)
                    }
                    ForEach(teile) { teil in
                        if let titel = teil.titel {
                            Text(titel).schrift(.zwischen).foregroundStyle(Stil.tinte)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 14)
                                .padding(.bottom, 4)
                                .accessibilityAddTraits(.isHeader)
                        }
                        WortListe(woerter: teil.woerter, fehlt: stand.fehlt)
                    }
                    if ansicht == "review" && !teile.isEmpty && !sucht {
                        Text(T("words.review.note")).schrift(.klein).foregroundStyle(Stil.leise)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 12)
                    }
                }
                .padding(.horizontal, Stil.rand)
                .padding(.top, 1)
                .padding(.bottom, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if leer { ersterFuss(runde: !erste.isEmpty) }
            }
            .wortGrund()
            .unterUhr()
            .navigationDestination(for: UUID.self) { id in SceneDetailView(sceneID: id) }
            .toolbar(.hidden, for: .navigationBar)
        }
        // Der letzte Vorschlag ist geprüft: Der Reiter verschwindet, also zurück zur Liste.
        .onChange(of: pruefen.isEmpty) { _, leer in if leer && ansicht == "review" { ansicht = "az" } }
    }

    /// Erster Tag: Runde starten oder ein Foto machen; ohne Runde bleibt das Foto.
    private func ersterFuss(runde: Bool) -> some View {
        VStack(spacing: 2) {
            if runde {
                Button(T("today.round.start"), action: onRound).buttonStyle(WortTaste())
                Button(T("today.catch.title"), action: onCatch).buttonStyle(WortLinkTaste())
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            } else {
                Button(T("today.catch.title"), action: onCatch).buttonStyle(WortTaste())
            }
        }
        .festerFuss()
    }

    private var suchHinweis: String { T("words.search.both", Lernsprache.name(Erklaersprache.code), Lernsprache.name(target)) }

    private var leerText: String {
        if sucht { return T("scenes.search.none") }
        switch ansicht {
        case "heute": return T("today.none")
        case "starter": return T("scenes.starter.missing", Lernsprache.name(target))
        default: return T("words.mine.empty")
        }
    }

    private func reiter(pruefen: Int) -> [(id: String, titel: String)] {
        var liste = [(id: "az", titel: T("words.tab.az")), (id: "heute", titel: T("tab.today")), (id: "foto", titel: T("words.tab.scene"))]
        if pruefen > 0 { liste.append((id: "review", titel: T("words.tab.review", pruefen))) }
        liste.append((id: "starter", titel: T("scenes.filter.starter")))
        return liste
    }

    /// Was der Reiter oder die Suche zeigt.
    private func abschnitte(szenen: [SceneEntry], alle: [WordCard], meine: [WordCard], stand: Tagesstand, pruefen: [WordCard]) -> [Abschnitt] {
        func einer(_ woerter: [WordCard]) -> [Abschnitt] { woerter.isEmpty ? [] : [Abschnitt(id: "liste", woerter: woerter)] }
        if sucht {
            let frage = Eingabe.normal(suche)
            let treffer = frage.isEmpty ? meine : RundenPlan.einmalig(alle).filter {
                Eingabe.normal($0.display).contains(frage) || Eingabe.normal($0.translation).contains(frage)
            }
            return einer(Register.sortiert(treffer))
        }
        switch ansicht {
        case "heute": return einer(stand.runde)
        case "review": return einer(Register.sortiert(pruefen))
        case "foto":
            let ids = Set(meine.map(\.id))
            return szenen.compactMap { szene -> Abschnitt? in
                let woerter = szene.words.filter { ids.contains($0.id) }
                return woerter.isEmpty ? nil : Abschnitt(id: szene.id.uuidString, titel: szene.displayTitle, woerter: woerter)
            }
        case "starter":
            return szenen.filter(\.isStarter).map { Abschnitt(id: $0.id.uuidString, titel: $0.displayTitle, woerter: $0.words) }
        default: return einer(Register.sortiert(meine))
        }
    }
}

/// Liste von Wörtern, von denen eines aufgeklappt sein kann. Auch für die Stapel unter „Ich“.
struct WortListe: View {
    @Environment(WortSpeicher.self) private var store
    let woerter: [WordCard]
    let fehlt: Set<UUID>
    @State private var offen: UUID?
    @State private var editing: WordCard?
    @State private var ueben: WordCard?

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(woerter) { word in
                WortEintrag(
                    word: word, szene: store.scene(containing: word.id), fehltHeute: fehlt.contains(word.id), offen: offen == word.id,
                    onToggle: { withAnimation(.easeInOut(duration: Motion.select)) { offen = offen == word.id ? nil : word.id } },
                    onUeben: { ueben = word },
                    onBearbeiten: { editing = word },
                    onBestaetigen: { store.bestaetige(word.id) }
                )
            }
        }
        .sheet(item: $editing) { word in
            WordEditSheet(word: word, kopien: store.kopien(von: word.id).count, onSave: { store.update($0) },
                          onDelete: { store.deleteWord(word.id, ueberall: $0) })
        }
        .fullScreenCover(item: $ueben) { word in
            RoundView(einzelWort: word, onClose: { ueben = nil })
        }
        #if DEBUG
        // Nur Bildschirmfotos: `-shotWort bicchiere` klappt dieses Wort auf.
        .onAppear {
            guard offen == nil, let lemma = UserDefaults.standard.string(forKey: "shotWort") else { return }
            offen = woerter.first { $0.lemma == lemma }?.id
        }
        #endif
    }
}

/// Ein Wort: zu mit Ausschnitt, Übersetzung und nächstem Termin; offen mit seinem Foto.
struct WortEintrag: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    let word: WordCard
    let szene: SceneEntry?
    let fehltHeute: Bool
    let offen: Bool
    let onToggle: () -> Void
    let onUeben: () -> Void
    let onBearbeiten: () -> Void
    let onBestaetigen: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            if offen { artikel } else { zeile }
            Haarlinie()
        }
    }

    // MARK: Zu

    private var zeile: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                WortBild(word: word, seite: 50).accessibilityHidden(true)
                if schriftgroesse.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 2) {
                        wort
                        termin
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    wort.frame(maxWidth: .infinity, alignment: .leading)
                    termin.multilineTextAlignment(.trailing).frame(maxWidth: 130, alignment: .trailing)
                }
                pfeil("chevron.down")
            }
            .padding(.vertical, 8)
            .frame(minHeight: 65)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("words.entry.hint"))
    }

    private var wort: some View { WortZeile(display: word.display, kurz: word.geschlechtKurz, translation: word.translation) }

    private var termin: some View {
        Text(word.planText(now: store.jetzt, fehltHeute: fehltHeute))
            .schrift(.klein)
            .foregroundStyle(fehltHeute ? Stil.fehltText : Stil.leise)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func pfeil(_ symbol: String) -> some View {
        Image(systemName: symbol).font(.system(size: 13, weight: .semibold)).foregroundStyle(Stil.leise).accessibilityHidden(true)
    }

    // MARK: Offen

    private var artikel: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let lage = word.lage, let bild = store.bild(word: word) {
                SzenenFoto(bild: bild, schilder: Schild.aus([word]) { _ in .wort }, ausschnitt: .ding(lage, word.umfang),
                           schrift: schriftgroesse.isAccessibilitySize ? 24 : 18, frei: store.frei(word: word), nachbarn: store.nachbarn(word: word),
                           ansage: word.display.gesetzt)
                    .frame(height: 176)
                    .clipShape(RoundedRectangle(cornerRadius: Stil.radiusFoto, style: .continuous))
                    .onTapGesture(perform: onToggle)
                    .padding(.bottom, 14)
            }
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    if word.lage == nil {
                        Text(word.display.gesetzt).schrift(.textStark).foregroundStyle(Stil.tinte)
                    }
                    Text(word.translation.gesetzt).schrift(word.lage == nil ? .text : .textStark).foregroundStyle(Stil.tinte)
                    if !word.example.isEmpty { Text(word.example.gesetzt).schrift(.notiz).foregroundStyle(Stil.tinte) }
                    if !word.exampleTranslation.isEmpty { Text(word.exampleTranslation.gesetzt).schrift(.notiz).foregroundStyle(Stil.leise) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                TonKnopf(text: word.display, sprache: word.language)
            }
            herkunft.padding(.top, 8)
            if word.needsReview {
                Button(T("words.confirm"), action: onBestaetigen).buttonStyle(WortRandTaste()).padding(.top, 8)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 24) {
                    aktionen
                    Spacer(minLength: 0)
                    schliessen
                }
                VStack(alignment: .leading, spacing: 0) {
                    aktionen
                    schliessen
                }
            }
            .padding(.top, 4)
        }
        .padding(.vertical, 14)
    }

    /// Mehrzahl, Foto und Prüfstand.
    private var herkunft: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !word.plural.isEmpty {
                Text(T("words.plural", word.plural.gesetzt)).schrift(.klein).foregroundStyle(Stil.leise)
            }
            if let szene {
                NavigationLink(value: szene.id) {
                    HStack(spacing: 6) {
                        Text(szene.displayTitle + " · " + pruefstand).schrift(.klein).foregroundStyle(Stil.leise)
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(Stil.leise)
                            .accessibilityHidden(true)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var pruefstand: String {
        if word.needsReview { return T("word.review") }
        return word.istGeprueft ? T("word.status.checked") : T("word.status.suggestion")
    }

    @ViewBuilder
    private var aktionen: some View {
        Button(T("words.practice"), action: onUeben).buttonStyle(WortLinkTaste())
        Button(T("words.edit"), action: onBearbeiten).buttonStyle(WortLinkTaste())
    }

    private var schliessen: some View {
        Button(action: onToggle) {
            HStack(spacing: 8) {
                termin
                pfeil("chevron.up")
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("words.entry.hint"))
    }
}

extension WordCard {
    /// „fehlt heute“, „wieder morgen“, „wieder in 4 Tagen“ oder „neu“.
    func planText(now: Date, fehltHeute: Bool = false) -> String {
        if needsReview { return T("word.plan.waiting") }
        if fehltHeute { return T("word.plan.today") }
        if isNew { return T("word.plan.new") }
        let tage = tageBisDran(now: now)
        return tage == 0 ? T("word.plan.dueNow") : TN("word.plan.in", tage)
    }
}

/// Wort ändern: Grundform, Artikel, Mehrzahl, Satz, Übersetzung. Speichern bestätigt das Wort („bitte prüfen“ entfällt).
struct WordEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: WordCard
    @State private var fragtNach = false
    /// Stand beim Öffnen: Daran erkennt die Korrektur, was der Nutzer geändert hat.
    private let vorher: WordCard
    /// In so vielen Fotos steht dieses Wort.
    let kopien: Int
    let onSave: (WordCard) -> Void
    /// `true`: in allen Fotos löschen.
    let onDelete: ((Bool) -> Void)?

    init(word: WordCard, kopien: Int = 1, onSave: @escaping (WordCard) -> Void, onDelete: ((Bool) -> Void)? = nil) {
        _draft = State(initialValue: word)
        vorher = word
        self.kopien = kopien
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationStack {
            Form {
                WordFields(lemma: $draft.lemma, article: $draft.article, plural: $draft.plural, example: $draft.example,
                           exampleTranslation: $draft.exampleTranslation, translation: $draft.translation)
                Section {
                    SpickzettelBox(article: draft.article, lemma: draft.lemma, plural: draft.plural, language: draft.language,
                                   gender: draft.berichtigt(aus: vorher).gender)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                Section {
                    Text(draft.planText(now: CoreClock.now)).schrift(.text).foregroundStyle(Stil.leise)
                }
                if draft.needsReview {
                    Section {
                        Text(T("edit.review.hint")).foregroundStyle(Stil.tinte)
                    }
                }
                if onDelete != nil {
                    Section {
                        Button(T("edit.delete"), role: .destructive) { fragtNach = true }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .wortGrund()
            .navigationTitle(T("edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            // Geänderte Angaben gehen nicht durch ein Wischen verloren; „Abbrechen“ verwirft sie.
            .interactiveDismissDisabled(draft != vorher)
            .confirmationDialog(T("word.delete.title", vorher.display.gesetzt), isPresented: $fragtNach, titleVisibility: .visible) {
                if kopien > 1 {
                    Button(TN("word.delete.all", kopien), role: .destructive) { loesche(ueberall: true) }
                    Button(T("word.delete.here"), role: .destructive) { loesche(ueberall: false) }
                } else {
                    Button(T("edit.delete"), role: .destructive) { loesche(ueberall: true) }
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        var word = draft.berichtigt(aus: vorher)
                        // Vom Nutzer geprüft: darf in die Wiederholung und gilt als geprüft.
                        word.needsReview = false
                        word.confirmed = true
                        onSave(word)
                        dismiss()
                    }
                    .disabled(draft.lemma.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

extension WordEditSheet {
    private func loesche(ueberall: Bool) {
        onDelete?(ueberall)
        dismiss()
    }
}

/// Eingabefelder eines Worts (für gespeicherte und frisch gefangene Wörter).
struct WordFields: View {
    @Binding var lemma: String
    @Binding var article: String
    @Binding var plural: String
    @Binding var example: String
    @Binding var exampleTranslation: String
    @Binding var translation: String

    var body: some View {
        Section {
            TextField(T("edit.article"), text: $article)
                .textInputAutocapitalization(.never)
            TextField(T("edit.lemma"), text: $lemma)
                .textInputAutocapitalization(.never)
            TextField(T("edit.plural"), text: $plural)
                .textInputAutocapitalization(.never)
        } header: {
            Text(T("edit.section.word"))
        }
        Section {
            TextField(T("edit.translation"), text: $translation)
        } header: {
            Text(T("edit.section.translation"))
        }
        Section {
            TextField(T("edit.example"), text: $example, axis: .vertical)
            TextField(T("edit.exampleTranslation"), text: $exampleTranslation, axis: .vertical)
        } header: {
            Text(T("edit.section.example"))
        }
    }
}
