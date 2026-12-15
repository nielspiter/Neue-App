# Gegenlesen: frage-uebersetzung-folenda-1

Stand: 2026-12-15 01:45 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/uebersetzung-folenda-auftrag.md docs/qualitaet/gegenlesen/eingabe/uebersetzung-folenda-texte.md · geschätzte Kosten: 1.08 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

**Kennzeichnung:** **S** = sicherer Fehler oder Widerspruch im vorliegenden Text; **G** = Sprach-, Landes- oder Rechtsbegriff aus dem Gedächtnis, nicht extern verifiziert; **E** = redaktionelle Einschätzung bzw. geschätztes Platzproblem. Bei den Rechtsbegriffen gehe ich von DE, GB, FR, ES, IT, PT, NL und PL aus. Zeilenlängen sind ohne tatsächliche Schriftgröße und verfügbare Breite nicht abschließend prüfbar. Gleichartige Fehler sind zusammengefasst; bei längeren Texten bezeichnet `…` den unveränderten Teil.

| Schlüssel | Sprache | alt | neu | Grund |
|---|---|---|---|---|
| `tab.archive` | EN | Files | Archive | **S** – `paywall.headline` und `paywall.b.unlimited` nennen denselben Bereich „archive“. „Files“ ist außerdem mit Apples Dateien-App verwechselbar. |
| `tab.archive` | FR | Dossier | Archives | **S** – Akte und Mappe heißen bislang beide „Dossier“. Die übergeordnete Ebene muss unterscheidbar sein. |
| `tab.emergency` | DE | Notfallmappe | Notfall | **E** – Bei fünf Tabs auf kleinen iPhones knapp. Nur die Tab-Beschriftung kürzen, nicht den Seitentitel. |
| `tab.emergency` | EN | Emergency file | Emergency | **E** – Platzrisiko in der Tab-Leiste. |
| `tab.emergency` | FR | Dossier d'urgence | Urgence | **E** – Deutlich zu lang für einen von fünf Tabs. |
| `tab.emergency` | ES | Carpeta de emergencia | Emergencia | **E** – Sehr wahrscheinliche Kürzung. |
| `tab.emergency` | IT | Cartella d'emergenza | Emergenza | **E** – Sehr wahrscheinliche Kürzung. |
| `tab.emergency` | PT | Pasta de emergência | Emergência | **E** – Sehr wahrscheinliche Kürzung. |
| `tab.emergency` | PL | Teczka awaryjna | Awaryjna | **E** – Platzrisiko. Kurzform nur zusammen mit einem eindeutigen Mappensymbol; vollständigen Namen als Seitentitel und für VoiceOver erhalten. |
| `folder.ids` | PT | Documentos de identificação | Identificação | **E** – Für eine Mappenzeile mit Status und Anzahl unnötig lang. |
| `kind.idCard` | PT | Cartão de cidadão | Cartão de Cidadão | **G** – Schreibweise der portugiesischen Dokumentbezeichnung. |
| `kind.lease`, `q.first.home` | FR | Bail de location | Contrat de location | **G** – „Bail de location“ ist redundant; „Contrat de location“ ist für Privathaushalte verständlicher. |
| `kind.utility` | PL | Umowa na energię | Umowa na prąd lub gaz | **G** – Die bisherige Bezeichnung ist ungewöhnlich und lässt den Gasvertrag nicht klar erkennen. |
| `kind.contents` | EN | Home contents | Contents insurance | **G** – Gemeint ist die Versicherung, nicht der Hausrat selbst. |
| `kind.contents` | FR | Assurance habitation | Assurance du mobilier | **G** – „Assurance habitation“ umfasst je nach Vertrag wesentlich mehr als Hausrat. Falls tatsächlich die gesamte Wohnungsversicherung gemeint ist, bestehende Bezeichnung behalten und die deutsche Kategorie entsprechend erweitern. |
| `kind.contents` | ES | Seguro de hogar | Seguro de contenido | **G** – Hausrat ist „contenido“, nicht die gesamte Wohngebäude- und Hausratversicherung. |
| `kind.contents` | IT | Assicurazione casa | Assicurazione del contenuto | **G** – „Assicurazione casa“ ist weiter gefasst als Hausrat. |
| `kind.contents` | PL | Ubezpieczenie mieszkania | Ubezpieczenie ruchomości domowych | **G** – Wohnungsversicherung und Hausratversicherung sind nicht deckungsgleich. |
| `kind.policy` | DE | Police | Versicherungsschein | **E** – „Police“ ist korrekt, aber für die Zielgruppe unnötig fachsprachlich. |
| `kind.registration` | EN | Vehicle registration | Registration certificate (V5C) | **G** – Im britischen Kontext ist der V5C das einschlägige Dokument. „Vehicle registration“ bezeichnet auch den Vorgang. |
| `kind.registration` | PT | Documento único | Documento Único Automóvel | **G** – Unvollständiger Dokumentname. Bei Platzmangel: `DUA`. |
| `kind.inspectionReport` | EN | Inspection report | MOT test certificate | **G** – Britische Entsprechung der Fahrzeug-Hauptuntersuchung. Nicht für eine internationale englische Version übernehmen. |
| `kind.inspectionReport` | FR | Contrôle technique | Procès-verbal de contrôle technique | **G** – Bisher steht dort die Untersuchung, nicht der Prüfbericht. Kurzform bei Platzmangel: `Rapport de contrôle technique`. |
| `kind.inspectionReport` | IT | Revisione | Certificato di revisione | **G** – Untersuchung und Dokument sind nicht dasselbe. |
| `kind.inspectionReport` | PT | Inspeção | Ficha de inspeção | **G** – Portugiesische Bezeichnung des Prüfungsdokuments. |
| `kind.inspectionReport` | PL | Przegląd techniczny | Zaświadczenie o badaniu technicznym | **G** – Bisher der umgangssprachliche Name der Untersuchung, nicht des Nachweises. |
| `kind.livingWill` | NL | Wilsverklaring | Medische wilsverklaring | **G** – „Wilsverklaring“ allein kann auch andere Willenserklärungen bezeichnen. |
| `kind.livingWill` | PL | Oświadczenie pro futuro | Oświadczenie woli dotyczące leczenia | **G** – Lateinischer Fachbegriff, für die Zielgruppe ungeeignet. Beschreibende Bezeichnung statt eines vermeintlich gleichwertigen deutschen Rechtsinstituts. |
| `kind.powerOfAttorney` | EN | Power of attorney | Lasting power of attorney | **G** – Für England und Wales ist die bisherige Bezeichnung zu allgemein. Schottland und Nordirland haben abweichende Systeme; dort nicht ungeprüft verwenden. |
| `kind.powerOfAttorney` | FR | Procuration | Mandat de protection future | **G** – Eine gewöhnliche Vollmacht ist keine Vorsorgevollmacht. |
| `kind.powerOfAttorney` | ES | Poder notarial | Poder preventivo | **G** – Die notarielle Form beschreibt nicht den Vorsorgezweck. |
| `kind.powerOfAttorney` | IT | Procura | Procura per futura incapacità | **G** – Allgemeine Vollmacht zu weit gefasst. Beschreibender Begriff; kein Anspruch auf rechtliche Gleichwertigkeit. |
| `kind.powerOfAttorney` | PT | Procuração | Procuração para futura incapacidade | **G** – Der Vorsorgezweck fehlt. Nicht mit der engeren Gesundheitsvollmacht gleichsetzen. |
| `kind.powerOfAttorney` | NL | Volmacht | Volmacht bij wilsonbekwaamheid | **G** – Die bisherige Bezeichnung umfasst auch gewöhnliche Vollmachten. |
| `kind.powerOfAttorney` | PL | Pełnomocnictwo | Pełnomocnictwo na wypadek utraty zdolności do działania | **G** – Bisher jede Vollmacht. Beschreibende, keine behauptete amtliche Entsprechung. Wegen Länge und Rechtslage vor Veröffentlichung lokal prüfen. |
| `kind.reference` | DE | Zeugnis | Arbeitszeugnis | **S** – Im Arbeitsordner ist die bisherige Bezeichnung mehrdeutig. |
| `kind.reference` | EN | Reference | Employment reference | **G** – Ohne Arbeitsbezug mehrdeutig. |
| `kind.reference` | ES | Certificado de empresa | Certificado de trabajo | **G** – „Certificado de empresa“ bezeichnet in Spanien insbesondere ein Dokument für die Arbeitslosenverwaltung. Für ein Empfehlungsschreiben wäre dagegen `Carta de recomendación` richtig. |
| `kind.reference` | IT | Referenze | Lettera di referenze | **G** – Konkretes Dokument statt allgemeiner Referenzen. |
| `kind.reference` | PT | Declaração de trabalho | Certificado de trabalho | **G** – Passenderer Begriff für den Nachweis nach Ende eines Arbeitsverhältnisses. |
| `certainty.sure` | DE | sicher erkannt | mit hoher Sicherheit erkannt | **E** – „Sicher“ klingt bei automatisch erkannten, möglicherweise rechtlich wichtigen Fristen nach einer Gewährleistung. |
| `certainty.sure` | EN | clearly recognised | high confidence | **E** – „Clearly“ bezeichnet eher Lesbarkeit als die Zuverlässigkeit der Zuordnung. |
| `certainty.sure` | FR | reconnu avec certitude | fiabilité élevée | **E** – Keine absolute Gewissheit behaupten; zugleich unabhängig vom Geschlecht des Bezugsworts. |
| `certainty.sure` | ES | reconocido con seguridad | confianza alta | **E** – Absolute Sicherheit vermeiden. |
| `certainty.sure` | IT | riconosciuto con certezza | elevata affidabilità | **E** – Absolute Sicherheit und falsche Geschlechtsanpassung bei „scadenza“ vermeiden. |
| `certainty.sure` | PT | reconhecido com certeza | confiança elevada | **E** – Absolute Gewissheit vermeiden. |
| `certainty.sure` | NL | zeker herkend | hoge betrouwbaarheid | **E** – Keine fehlerfreie Erkennung suggerieren. |
| `certainty.sure` | PL | rozpoznano na pewno | wysoka pewność | **G** – „Rozpoznano na pewno“ klingt unnatürlich und zu absolut. |
| `certainty.likely` | IT | probabile – controlla | probabile – da verificare | **S** – „Controlla“ ist die vertrauliche Anrede. |
| `certainty.likely` | PL | prawdopodobnie – sprawdź | prawdopodobne – do sprawdzenia | **G** – Neutrale Statusmeldung statt direkter persönlicher Aufforderung. |
| `certainty.manual` | FR | saisi par vous | saisie manuelle | **G** – Unnatürlich; als Status unabhängig vom Geschlecht des Bezugsworts formulieren. |
| `certainty.manual` | ES | introducido por usted | introducción manual | **G** – Das ausdrücklich gesetzte „usted“ wirkt hier übersetzt und unnötig förmlich. |
| `certainty.manual` | IT | inserito da te | inserimento manuale | **S** – „Te“ verletzt die vorgegebene Anrede. |
| `certainty.manual` | PT | introduzido por si | introdução manual | **E** – Neutrale, kürzere Statusangabe. |
| `certainty.manual` | PL | wpisane przez Ciebie | wpisano ręcznie | **S** – Explizite vertrauliche Anrede; außerdem unnötige Großschreibung des Pronomens im UI. |
| `certainty.check` | IT | controlla | da verificare | **S** – Vertrauliche Anrede. |
| `certainty.check` | PL | sprawdź | do sprawdzenia | **E** – Neutraler Status statt Aufforderung. |
| `deadline.expires` | PL | ważny do | data ważności | **G** – „Ważny“ ist männlich und passt beispielsweise nicht zu `umowa` oder `polisa`. |
| `deadline.cancelBy` | ES | cancelable hasta | plazo de cancelación hasta | **G** – Bei Vertragskündigungen unpräzise. Je nach konkretem Vertrag kann auch `plazo de baja hasta` zutreffen. |
| `deadline.cancelBy` | PT | cancelável até | prazo para denunciar o contrato até | **G** – „Cancelar“ ist bei einer ordentlichen Vertragskündigung nicht immer der passende Begriff. Bei gemischten Vertragsarten neutraler: `fim do prazo de cancelamento`. |
| `deadline.cancelBy` | NL | opzeggen vóór | uiterlijk opzeggen op | **S** – „Vóór“ schließt den angezeigten Tag aus. Das deutsche „bis“ ist hier als einschließlich verstanden. Bei echten Vertragsdaten muss die App diese Unterscheidung korrekt abbilden. |
| `deadline.inspection` | FR | contrôle avant le | contrôle au plus tard le | **S** – „Avant le“ bedeutet vor dem angegebenen Tag, nicht spätestens an diesem Tag. |
| `deadline.inspection` | ES | inspección antes del | inspección a más tardar el | **S** – Gleicher Ein-Tages-Unterschied. |
| `deadline.inspection` | NL | keuring vóór | keuring uiterlijk op | **S** – Gleicher Ein-Tages-Unterschied. |
| `deadline.warrantyEnd` | NL | garantie tot | garantie tot en met | **G** – Bei einschließlich geltendem Garantiedatum eindeutiger. |
| `deadline.notFound` | DE | Frist nicht erkannt – bitte eintragen | Keine Frist erkannt. Bitte eintragen. | **E** – Natürlichere Fehlermeldung; bei einer einzelnen Zeile besser `Frist bitte eintragen`. |
| `deadline.notFound` | EN | No deadline recognised – please enter one | No deadline found. Please enter one. | **G** – „Found“ ist bei nicht gefundenen Daten idiomatischer. |
| `deadline.notFound` | IT | Scadenza non riconosciuta – inseriscila | Nessuna scadenza rilevata. Inserire la data. | **S** – Vertrauliche Anrede. |
| `deadline.notFound` | PT | Prazo não reconhecido – introduza-o | Prazo não detetado. Introduza a data. | **G** – Das angehängte Pronomen ist unnötig steif. Die tatsächlich benötigte Eingabe ist das Datum. |
| `deadline.notFound` | NL | Termijn niet herkend – vul hem in | Geen termijn gevonden. Vul de datum in. | **G** – „Vul hem in“ wirkt bei einer Frist unbeholfen. |
| `deadline.notFound` | PL | Nie rozpoznano terminu – wpisz go | Nie wykryto terminu. Proszę podać datę. | **G** – Höfliche, geschlechtsneutrale Formulierung. |
| `archive.meta.plan`, `archive.plan` | DE | Aktenplan | Mappenübersicht | **E** – „Aktenplan“ ist Verwaltungsfachsprache. Die Ansicht zeigt Mappen und ihren Stand. |
| `archive.meta.plan`, `archive.plan` | EN | Filing plan | Folders | **G** – „Filing plan“ klingt nach einer organisatorischen Vorschrift, nicht nach der Übersicht einer Haushalts-App. |
| `archive.meta.plan`, `archive.plan` | FR | Plan de classement | Vos dossiers | **E** – Für eine private Ablage unnötig förmlich. |
| `archive.meta.plan`, `archive.plan` | ES | Plan de archivo | Carpetas | **G** – Unnatürliche Bezeichnung für eine Mappenübersicht. |
| `archive.meta.plan`, `archive.plan` | IT | Piano d'archivio | Cartelle | **G** – Unübliche und bürokratische Bezeichnung. |
| `archive.meta.plan`, `archive.plan` | PT | Plano de arquivo | Pastas | **G** – Verwaltungsbegriff statt verständlicher Navigation. |
| `archive.meta.plan`, `archive.plan` | NL | Archiefplan | Mappenoverzicht | **G** – Bezeichnet eher ein Organisationskonzept als die sichtbare Übersicht. |
| `archive.meta.plan`, `archive.plan` | PL | Plan akt | Teczki | **G** – „Plan akt“ klingt nach Behördenablage. |
| `archive.meta.household` | IT | Casa %@ | Famiglia %@ | **S** – `me.household` nennt dieselbe Einheit „Famiglia“. |
| `archive.meta.household` | PT | Casa %@ | Agregado familiar %@ | **S** – Haushalt und Haus sind nicht dasselbe. |
| `archive.meta.household` | PL | Gospodarstwo %@ | Domownicy: %@ | **G** – „Gospodarstwo“ ohne „domowe“ kann insbesondere einen landwirtschaftlichen Betrieb bezeichnen. |
| `archive.meta.count`, `emergency.papers`, `me.papers` | EN | `%d papers` | `%d documents` | **G** – „Papers“ ist als Sammelbegriff möglich, als zählbare digitale Dokumente aber unnatürlich und mehrdeutig. |
| `archive.meta.count`, `emergency.papers`, `me.papers` | NL | `%d papieren` | `%d documenten` | **G** – Bei der Anzahl digitaler Dokumente ist „documenten“ klarer. |
| `archive.allDeadlines` | FR | `les %d ›` | `Tout voir (%d) ›` | **G** – Die bisherige Beschriftung ist ohne ergänzendes Substantiv unklar. |
| `archive.allDeadlines` | ES | `los %d ›` | `Ver todos (%d) ›` | **G** – Als eigenständiger Verweis unvollständig. |
| `archive.allDeadlines` | IT | `tutte e %d ›` | `Vedi tutte (%d) ›` | **G** – Die bisherige Konstruktion ist als Link unelegant und funktioniert bei eins schlecht. |
| `archive.noDeadlines` | DE | Noch keine Fristen. Scannen Sie einen Ausweis oder Vertrag – das Ablaufdatum wird erkannt. | Noch keine Fristen. Scannen Sie einen Ausweis oder Vertrag. Folenda sucht nach Fristen. | **S** – Die garantierte Erkennung widerspricht `deadline.notFound` und den Unsicherheitsstufen. Außerdem haben nicht alle Verträge ein Ablaufdatum. |
| `archive.noDeadlines` | EN | … the expiry date is recognised. | No deadlines yet. Scan an ID or a contract. Folenda will look for deadlines. | **S** – Kein Erfolg versprechen. |
| `archive.noDeadlines` | FR | … la date d'expiration est reconnue. | Aucune échéance pour l'instant. Scannez une pièce d'identité ou un contrat. Folenda y cherche les échéances. | **S** – Kein Erfolg versprechen. |
| `archive.noDeadlines` | ES | … se reconoce la fecha de caducidad. | Aún no hay plazos. Escanee un documento de identidad o un contrato. Folenda buscará los plazos. | **S** – Kein Erfolg versprechen. |
| `archive.noDeadlines` | IT | Scansiona un documento o un contratto: la data di scadenza viene riconosciuta. | Nessuna scadenza. Basta scansionare un documento d'identità o un contratto. Folenda cerca le scadenze. | **S** – Vertrauliche Anrede, fehlender Ausweisbezug und Erfolgsgarantie. |
| `archive.noDeadlines` | PT | … a data de validade é reconhecida. | Ainda não há prazos. Digitalize um documento de identificação ou um contrato. A Folenda procura os prazos. | **S** – Kein Erfolg versprechen. |
| `archive.noDeadlines` | NL | … de vervaldatum wordt herkend. | Nog geen termijnen. Scan een identiteitsbewijs of contract. Folenda zoekt naar termijnen. | **S** – Kein Erfolg versprechen. |
| `archive.noDeadlines` | PL | Zeskanuj dowód lub umowę – data ważności zostanie rozpoznana. | Brak terminów. Po zeskanowaniu dowodu lub umowy Folenda wyszuka terminy. | **S** – Keine erfolgreiche Erkennung garantieren; neutraler Satzbau. |
| `archive.complete` | FR | `%d sur %d complets` | `Dossiers complets : %d sur %d` | **G** – Beseitigt den falschen Plural bei einem vollständigen Ordner. |
| `archive.complete` | ES | `%d de %d completas` | `Carpetas completas: %d de %d` | **G** – Singularproblem und fehlendes Bezugswort. |
| `archive.complete` | IT | `%d di %d complete` | `Cartelle complete: %d su %d` | **G** – „Su“ ist bei einer Teilmenge natürlicher; kein Kongruenzproblem bei eins. |
| `archive.complete` | PT | `%d de %d completas` | `Pastas completas: %d de %d` | **G** – Kein Kongruenzproblem bei eins. |
| `archive.complete` | PL | `%d z %d kompletne` | `Kompletne teczki: %d z %d` | **S** – Die Adjektivform passt nicht zu allen möglichen Anzahlen. |
| `archive.col.folder` | NL | Map · stand | Map · status | **G** – „Stand“ wirkt hier wie eine direkte Übersetzung des Deutschen. |
| `archive.recent` | NL | Onlangs opgeborgen | Onlangs gearchiveerd | **G** – „Opbergen“ wirkt bei digitalen Dokumenten zu gegenständlich. Einheitlich `archiveren` verwenden. |
| `archive.recent` | PL | Ostatnio dodane | Ostatnio zapisane | **S** – Ablegen wechselt in der App zwischen „dodawać“ und „zapisywać“. |
| `folder.missing` | FR | `%@ manquant` | `Il manque : %@` | **S** – Falsche Konkordanz etwa bei `Carte d'identité manquant`. |
| `folder.missing` | IT | `manca %@` | `Da aggiungere: %@` | **G** – „Manca“ passt nicht zu pluralischen Dokumentnamen wie „Referenze“. |
| `folder.meta` | EN | `Folder %@ · %d papers` | `Folder %@ · %d documents` | **G** – Terminologie für digitale Dokumente. |
| `folder.meta` | NL | `Map %@ · %d papieren` | `Map %@ · %d documenten` | **G** – Terminologie für digitale Dokumente. |
| `folder.check` | FR | Complétude | État du dossier | **E** – „Complétude“ ist Fachsprache. |
| `folder.check` | ES | Integridad | Estado de la carpeta | **G** – „Integridad“ kann Datenintegrität oder Unversehrtheit bedeuten, nicht zwingend Vollständigkeit. |
| `folder.check` | PT | Completude | Estado da pasta | **E** – Unnötig abstrakt für die Zielgruppe. |
| `folder.papers` | EN / NL | Papers / Papieren | Documents / Documenten | **G** – Einheitliche Bezeichnung für digitale Dokumente. |
| `folder.emptyHint` | IT | Ancora niente. Tocca «Scansiona» in basso. | La cartella è vuota. Tocchi «Scansiona» in basso. | **S** – Im erklärenden Satz höfliche Anrede. Der tatsächliche Schaltflächenname bleibt unverändert. |
| `folder.emptyHint` | PL | Nic tu jeszcze nie ma. Dotknij „Skanuj” na dole. | Teczka jest pusta. Aby dodać dokument, wystarczy wybrać „Skanuj” na dole. | **E** – Neutraler Erklärungstext ohne persönliche Aufforderung. |
| `check.missing` | FR | manquant | à ajouter | **S** – Als Status für beliebige Dokumentnamen nicht geschlechtsneutral. |
| `check.notNeeded`, `check.markNotNeeded` | ES | no lo necesito / No lo necesito | no es necesario / No es necesario | **G** – Das männliche Objektpronomen passt nicht zuverlässig zu weiblichen Dokumentbezeichnungen. |
| `check.needAgain` | ES | Sí lo necesito | Vuelve a ser necesario | **G** – Gleiche Problematik; Statusänderung eindeutiger. |
| `check.needAgain` | IT | Serve comunque | È necessario | **G** – „Comunque“ bedeutet eher „trotzdem“ als das Rückgängigmachen einer früheren Auswahl. |
| `search.placeholder` | EN | `Search %d papers` | `Search %d documents` | **G** – Terminologie. |
| `search.placeholder` | NL | `Zoeken in %d papieren` | `Zoeken in %d documenten` | **G** – Terminologie. |
| `search.none` | EN | Nothing found. The title and the recognised text are searched. | Nothing found. Folenda searches titles and recognised text. | **G** – Umständliches Passiv und unpassender Singular. |
| `search.none` | NL | Niets gevonden. Er wordt gezocht in titel en herkende tekst. | Niets gevonden. Folenda doorzoekt titels en herkende tekst. | **G** – Der bisherige Satz wirkt wie eine technische Systemmeldung. |
| `deadlines.meta` | DE | `%d Fristen · %d Erinnerungen an` | `Fristen: %d · Erinnerungen aktiv: %d` | **E** – „Erinnerungen an“ liest sich zunächst wie ein abgebrochener Satz. Zugleich unabhängig vom Numerus. |
| `deadlines.meta` | EN | `%d deadlines · %d reminders on` | `Deadlines: %d · Active reminders: %d` | **E** – Unbeholfene Kurzform; zugleich unabhängig vom Numerus. |
| `deadlines.meta` | NL | `%d termijnen · %d herinneringen aan` | `Termijnen: %d · Actieve herinneringen: %d` | **G** – „Herinneringen aan“ wirkt wie ein unvollständiger Ausdruck. |
| `deadlines.empty` | DE | … mit der Stelle im Papier, aus der sie stammt. | Noch keine Fristen. Erkannte Fristen erscheinen hier mit der zugehörigen Textstelle. | **E** – Zu verschachtelt; der geforderte einheitliche Begriff „Textstelle“ fehlt. |
| `deadlines.empty` | EN | … with the passage it comes from. | No deadlines yet. Each detected deadline appears here with the relevant text excerpt. | **G** – Unnatürliches „passage it comes from“. Terminus: `text excerpt`. |
| `deadlines.empty` | FR | … avec le passage dont elle provient. | Aucune échéance pour l'instant. Chaque échéance détectée apparaît ici avec l'extrait correspondant. | **G** – Kürzer und natürlicher. Terminus: `extrait`. |
| `deadlines.empty` | ES | … con el pasaje del que procede. | Aún no hay plazos. Cada plazo detectado aparece aquí con el fragmento de texto correspondiente. | **G** – „Pasaje“ klingt literarisch. Terminus: `fragmento de texto`. |
| `deadlines.empty` | IT | … con il passo da cui proviene. | Nessuna scadenza. Le scadenze rilevate appaiono qui con il relativo estratto di testo. | **G** – „Passo“ ist hier unnötig literarisch. |
| `deadlines.empty` | PT | … com o excerto de onde vem. | Ainda não há prazos. Cada prazo detetado aparece aqui com o respetivo excerto de texto. | **G** – „De onde vem“ ist umgangssprachlich und ungenau. |
| `deadlines.empty` | NL | … met de passage waaruit hij komt. | Nog geen termijnen. Elke gevonden termijn staat hier met het bijbehorende tekstfragment. | **G** – Unnatürliche wörtliche Übersetzung. |
| `deadlines.empty` | PL | … z fragmentem, z którego pochodzi. | Brak terminów. Każdy wykryty termin pojawi się tutaj wraz z odpowiednim fragmentem tekstu. | **G** – Unbeholfene Konstruktion; klarer Begriff für Textstelle. |
| `deadlines.reminds` | DE | `erinnert %@` | `Erinnerung: %@` | **G** – Der bisherigen Beschriftung fehlt bei einem Datum die Präposition. Doppelpunkt funktioniert auch mit relativen Zeitangaben. |
| `deadlines.reminds` | EN | `reminds %@` | `Reminder: %@` | **G** – „Reminds“ benötigt normalerweise ein Objekt. |
| `deadlines.reminds`, `doc.remindOn` | ES | `aviso el %@` | `Recordatorio: %@` | **S** – Sonst durchgehend „recordatorio“. |
| `deadlines.reminds` | NL | `herinnert %@` | `Herinnering: %@` | **G** – Kein vollständiger niederländischer Ausdruck vor einem Datum. |
| `deadlines.reminds` | PL | `przypomni %@` | `Przypomnienie: %@` | **G** – „Przypomni“ ohne Subjekt wirkt als Status ungewöhnlich. |
| `deadlines.notFound` | FR | Non reconnu | Non détectée | **S** – „Échéance“ ist weiblich. |
| `deadlines.notFound` | IT | Non riconosciuto | Non rilevata | **S** – „Scadenza“ ist weiblich. |
| `deadlines.enter` | IT | `%@ – inserisci la scadenza` | `%@ – inserire la scadenza` | **S** – Vertrauliche Anrede. |
| `deadlines.enter` | PL | `%@ – wpisz termin` | `%@ – proszę podać termin` | **E** – Höflicher, neutraler Hinweis. |
| `deadlines.allowNotif` | DE | Erinnerungen erlauben, damit keine Frist verstreicht › | Erinnerungen erlauben › | **E** – Zu lang für eine Aktionszeile; die App kann außerdem das Verstreichen einer Frist nicht ausschließen. |
| `deadlines.allowNotif` | EN | Allow reminders so no deadline slips by › | Allow reminders › | **E** – Zu lang und zu werblich. |
| `deadlines.allowNotif` | FR | Autoriser les rappels pour ne manquer aucune échéance › | Autoriser les rappels › | **E** – Deutlich zu lang. |
| `deadlines.allowNotif` | ES | Permitir recordatorios para no perder ningún plazo › | Permitir recordatorios › | **E** – Deutlich zu lang. |
| `deadlines.allowNotif` | IT | Consenti i promemoria per non perdere scadenze › | Attivare i promemoria › | **E** – Zu lang; neutraler Aktionsname. |
| `deadlines.allowNotif` | PT | Permitir lembretes para não perder prazos › | Permitir lembretes › | **E** – Zu lang. |
| `deadlines.allowNotif` | NL | Herinneringen toestaan zodat geen termijn verloopt › | Herinneringen toestaan › | **E** – Zu lang und sachlich überzogen. |
| `deadlines.allowNotif` | PL | Zezwól na przypomnienia, by nie przegapić terminu › | Włącz przypomnienia › | **E** – Zu lang. Kurze Imperative sind als polnische Schaltflächenbeschriftung üblich. |
| `deadlines.notifDenied` | IT | Le notifiche sono disattivate. Consentile nelle impostazioni dell'iPhone. | Le notifiche sono disattivate. Può attivarle nelle Impostazioni dell'iPhone. | **S** – „Consentile“ ist vertraulich; außerdem den Namen der Einstellungen korrekt verwenden. |
| `deadlines.notifDenied` | PL | Powiadomienia są wyłączone. Włącz je w ustawieniach iPhone'a. | Powiadomienia są wyłączone. Można je włączyć w ustawieniach iPhone'a. | **E** – Neutraler Erklärungstext. |
| `doc.meta` | NL | `%@ · opgeborgen %@` | `%@ · gearchiveerd op %@` | **G** – Einheitliches Ablegen und fehlende Präposition vor dem Datum. |
| `doc.meta` | PL | `%@ · dodano %@` | `%@ · zapisano %@` | **S** – Einheitlicher Begriff für Ablegen. |
| `doc.daysAgo` | EN | `passed %d days ago` | `expired %d days ago` | **G** – Bei einem Ablaufdatum ist „expired“ die natürliche Form. Falls derselbe Schlüssel auch für andere Fristarten verwendet wird: `Deadline passed %d days ago`. |
| `doc.delete` | EN / NL | Delete paper / Papier verwijderen | Delete document / Document verwijderen | **G** – Gemeint ist das digitale Dokument. |
| `doc.deleteConfirm` | EN | Delete the paper and its PDF from this iPhone? | Delete the document and its PDF from this iPhone? | **G** – Terminologie. |
| `doc.deleteConfirm` | NL | Papier en pdf van deze iPhone verwijderen? | Document en pdf van deze iPhone verwijderen? | **G** – Terminologie. |
| `doc.gone` | EN | This paper no longer exists. | This document is no longer available. | **G** – Natürlicher und sachlich zutreffender: Das Originalpapier kann weiterhin existieren. |
| `doc.gone` | NL | Dit papier bestaat niet meer. | Dit document is niet meer beschikbaar. | **G** – Gleicher Bedeutungsfehler. |
| `doc.gone` | DE | Dieses Papier gibt es nicht mehr. | Dieses Papier ist nicht mehr verfügbar. | **E** – Das physische Papier ist nicht notwendigerweise verschwunden. |
| `emergency.meta` | IT | Un PDF per i tuoi cari | Un PDF per i suoi cari | **S** – „Tuoi“ ist vertrauliche Anrede. |
| `emergency.forWhom` | NL | Voor wie is hij? | Voor wie is de noodmap? | **G** – Unklarer und unnatürlicher Pronomenbezug. |
| `emergency.for.doctor` | DE | Für die Hausärztin / den Hausarzt | Für die Hausarztpraxis | **E** – Für eine Auswahlzeile lang und typografisch unruhig. Nur verwenden, wenn die Praxis als Empfänger tatsächlich gemeint ist. |
| `emergency.custom` | EN | Put it together yourself | Custom selection | **G** – Als Auswahlbezeichnung zu umständlich. |
| `emergency.custom` | ES | Elegir usted mismo | Selección personalizada | **G** – „Usted mismo“ ist unnötig persönlich und männlich markiert. |
| `emergency.custom` | IT | Componi da te | Selezione personalizzata | **S** – Vertrauliche Anrede. |
| `emergency.custom` | PT | Escolher sozinho | Seleção personalizada | **G** – „Sozinho“ bedeutet eher „allein“, ist männlich markiert und trifft die Funktion schlecht. |
| `emergency.custom.detail` | IT | Spunta le cartelle una per una | Selezionare le singole cartelle | **S** – Vertrauliche Anrede im Erklärungstext. |
| `emergency.custom.detail` | PL | Zaznacz teczki pojedynczo | Wybór poszczególnych teczek | **E** – Neutraler Beschreibungstext. |
| `emergency.withToc`, `emergency.addContacts`, `emergency.editContacts`, `sheet.local.2` | EN | contact sheet | contact list | **G** – „Contact sheet“ bezeichnet im Englischen insbesondere einen fotografischen Kontaktabzug. Bei einer Scanner-App besonders missverständlich. |
| dieselben | ES | hoja de contactos | lista de contactos | **G** – Auch hier mögliche Verwechslung mit einem fotografischen Kontaktbogen. |
| dieselben | IT | foglio contatti | elenco dei contatti | **G** – Natürlicher Begriff für eine Kontaktliste. Artikel und Satzanschluss entsprechend anpassen. |
| dieselben | PT | folha de contactos | lista de contactos | **G** – Missverständliche wörtliche Übersetzung. |
| dieselben | NL | contactblad | contactenlijst | **G** – „Contactblad“ ist keine eindeutige Bezeichnung für diese Liste. |
| `emergency.addContacts` | EN | Fill in the contact sheet | Add contacts | **G** – Kürzere, natürliche Schaltflächenbeschriftung. |
| `emergency.editContacts` | EN | `Edit contact sheet (%d)` | `Edit contacts (%d)` | **G** – Die Anzahl zählt Kontakte, nicht Kontaktblätter. |
| `emergency.editContacts` | FR | `Modifier la fiche de contacts (%d)` | `Modifier les contacts (%d)` | **E** – Unnötig lange Aktionszeile. |
| `emergency.editContacts` | ES | `Editar hoja de contactos (%d)` | `Editar contactos (%d)` | **E** – Kürzer und eindeutiger. |
| `emergency.editContacts` | IT | `Modifica foglio contatti (%d)` | `Modifica contatti (%d)` | **G** – Unnatürlicher Begriff; kürzer. |
| `emergency.editContacts` | PT | `Editar folha de contactos (%d)` | `Editar contactos (%d)` | **E** – Kürzer und eindeutiger. |
| `emergency.editContacts` | NL | `Contactblad (%d) wijzigen` | `Contacten wijzigen (%d)` | **G** – Natürlichere Aktionszeile. |
| `emergency.note` | DE | Wird erst beim Teilen erstellt und liegt bis dahin nur auf diesem iPhone. Nichts landet in einer fremden Wolke. | Das PDF entsteht erst beim Teilen. Die Dokumente bleiben bis dahin auf diesem iPhone. Sie wählen, wohin Sie das PDF senden. | **S** – Ein noch nicht erstelltes PDF kann nicht bereits auf dem iPhone liegen. „Fremde Wolke“ ist unnatürlich; über das Teilen kann der Nutzer durchaus einen Cloud-Dienst wählen. |
| `emergency.note` | EN | Created only when you share it and kept on this iPhone until then. Nothing goes to a third-party cloud. | The PDF is created when you share it. Until then, the documents stay on this iPhone. You choose where to send the PDF. | **S** – Gleicher logischer Widerspruch und zu absolute Cloud-Aussage. |
| `emergency.note` | FR | Créé seulement au moment du partage et conservé sur cet iPhone jusque-là. Rien n'atterrit dans un cloud tiers. | Le PDF est créé au moment du partage. Jusque-là, les documents restent sur cet iPhone. Vous choisissez où envoyer le PDF. | **S** – Gleicher Widerspruch; „atterrit“ ist zudem zu salopp. |
| `emergency.note` | ES | Se crea solo al compartir y hasta entonces está solo en este iPhone. Nada va a una nube ajena. | El PDF se crea al compartirlo. Hasta entonces, los documentos permanecen en este iPhone. Usted elige adónde enviar el PDF. | **S** – Gleicher Widerspruch. |
| `emergency.note` | IT | Viene creato solo alla condivisione e fino ad allora resta su questo iPhone. Niente finisce in un cloud altrui. | Il PDF viene creato al momento della condivisione. Fino ad allora i documenti restano su questo iPhone. La destinazione la sceglie lei. | **S** – Gleicher Widerspruch und unnatürliche Cloud-Formulierung. |
| `emergency.note` | PT | Só é criado ao partilhar e até lá está apenas neste iPhone. Nada vai para uma nuvem alheia. | O PDF é criado no momento da partilha. Até lá, os documentos ficam neste iPhone. O destino do PDF é da sua escolha. | **S** – Gleicher Widerspruch; neutrale PT-PT-Anrede. |
| `emergency.note` | NL | Wordt pas bij het delen gemaakt en staat tot dan alleen op deze iPhone. Niets komt in een vreemde cloud. | De pdf wordt pas gemaakt bij het delen. Tot die tijd blijven de documenten op deze iPhone. U kiest waarheen u de pdf stuurt. | **S** – Gleicher Widerspruch. |
| `emergency.note` | PL | Powstaje dopiero przy udostępnianiu i do tego czasu jest tylko na tym iPhonie. Nic nie trafia do obcej chmury. | PDF powstaje dopiero przy udostępnianiu. Do tego czasu dokumenty pozostają na tym iPhonie. Miejsce wysłania pliku można wybrać samodzielnie. | **S** – Gleicher Widerspruch; keine persönliche Anrede. |
| `emergency.pdf.asof` | ES | `Estado a %@` | `Actualizado el %@` | **G** – „Estado a“ klingt auf einem Dokumentdeckblatt unvollständig. |
| `contacts.hint` | EN | The sheet goes at the end of the emergency file. | The contact list appears at the end of the emergency file. | **S** – An geänderten Begriff für Kontaktliste anpassen. |
| `contacts.hint` | ES | La hoja va al final de la carpeta de emergencia. | La lista aparece al final de la carpeta de emergencia. | **S** – Terminologie. |
| `contacts.hint` | IT | Il foglio va alla fine della cartella d'emergenza. | L'elenco è alla fine della cartella d'emergenza. | **S** – Terminologie. |
| `contacts.hint` | PT | A folha fica no fim da pasta de emergência. | A lista fica no fim da pasta de emergência. | **S** – Terminologie. |
| `contacts.hint` | NL | Het blad komt achteraan in de noodmap. | De contactenlijst staat achter in de noodmap. | **S** – Terminologie. |
| `filing.recognizing` | DE | Text wird erkannt – Sie können schon ablegen | Texterkennung läuft. Ablegen ist schon möglich. | **E** – Unklar, was abgelegt wird. Bei einzeiliger Anzeige besser `Ablegen bereits möglich`. |
| `filing.recognizing` | EN | Reading text – you can file it already | Reading text. You can file the document now. | **G** – Unnatürliche Wortstellung und mehrdeutiges „it“. |
| `filing.recognizing` | FR | Lecture du texte – vous pouvez déjà classer | Lecture en cours. Vous pouvez déjà classer le document. | **G** – „Classer“ ohne Objekt wirkt hier unvollständig. |
| `filing.recognizing` | IT | Lettura del testo – puoi già archiviare | Lettura in corso. Può già archiviare il documento. | **S** – „Puoi“ statt höflichem „Può“. |
| `filing.recognizing` | NL | Tekst wordt gelezen – u kunt al opbergen | Tekst wordt gelezen. U kunt het document al archiveren. | **G** – Unnatürliches „opbergen“ und fehlendes Objekt. |
| `filing.recognizing` | PL | Odczyt tekstu – możesz już zapisać | Odczyt tekstu trwa. Dokument można już zapisać. | **S** – „Możesz“ ist ausdrückliche vertrauliche Anrede. |
| `filing.slip` | DE | Laufzettel · Vorschlag | Vorschlag zum Ablegen | **E** – „Laufzettel“ ist Behörden- und Betriebsjargon. Die App schlägt eine Zuordnung vor, keinen Umlauf. |
| `filing.slip` | EN | Routing slip · suggestion | Filing suggestion | **G** – „Routing slip“ ist ein Begleitzettel zur Weiterleitung an andere Personen. |
| `filing.slip` | FR | Bordereau · proposition | Proposition de classement | **G** – „Bordereau“ bezeichnet ein anderes Dokument. |
| `filing.slip` | ES | Hoja de ruta · propuesta | Propuesta de archivo | **G** – „Hoja de ruta“ bedeutet eher Fahrplan oder Roadmap. |
| `filing.slip` | IT | Scheda · proposta | Proposta di archiviazione | **G** – Funktion des Vorschlags bislang unklar. |
| `filing.slip` | PT | Ficha · sugestão | Sugestão de arquivo | **G** – Unnatürliche Zusammensetzung. |
| `filing.slip` | NL | Routebriefje · voorstel | Archiveringsvoorstel | **G** – „Routebriefje“ wirkt wie eine erfundene Übertragung. |
| `filing.slip` | PL | Karta obiegowa · propozycja | Proponowane przypisanie | **G** – „Karta obiegowa“ ist ein konkreter Lauf- oder Abmeldezettel und hier sachlich falsch. |
| `filing.file` | EN | File it like this | File document | **G** – Unnatürliche Hauptaktion. |
| `filing.file` | NL | Zo opbergen | Document archiveren | **G** – Einheitlicher digitaler Ablagebegriff. |
| `filing.file` | PL | Zapisz tak | Zapisz dokument | **G** – „Zapisz tak“ klingt wie eine wörtliche Übersetzung. |
| `filing.storedHere` | DE | Die PDF wird nur auf diesem iPhone gespeichert. | Das PDF wird nur auf diesem iPhone gespeichert. | **S** – In `emergency.meta` und an anderen Stellen wird das Neutrum verwendet. Beide Formen sind möglich, aber nicht beliebig wechseln. |
| `filing.saveFailed` | EN | Filing did not work. Is the iPhone storage full? | Couldn't file the document. Is your iPhone storage full? | **G** – Wörtliche, unnatürliche Fehlermeldung. |
| `filing.saveFailed` | NL | Opbergen is mislukt. Is de opslag van de iPhone vol? | Archiveren mislukt. Is de opslagruimte van uw iPhone vol? | **G** – Terminologie und natürliche Formulierung. |
| `filing.idNote` | DE | Ausweis-Kopie: nur für eigene Zwecke aufbewahren. Nummern, die Sie nicht brauchen, dürfen Sie vor dem Weitergeben schwärzen. | Ausweiskopie: Bewahren Sie sie für den eigenen Gebrauch auf. Prüfen Sie vor dem Teilen, welche Angaben der Empfänger benötigt. | **E/G** – „Dürfen Sie“ ist eine pauschale rechtliche Erlaubnis. Entscheidend sind Zweck, Empfänger und nationale Vorschriften, nicht allein der Bedarf des Nutzers. |
| `filing.idNote` | EN | … You may black out numbers you don't need before passing it on. | ID copy: keep it for personal use. Before sharing, check which details the recipient needs. | **E/G** – Keine allgemeine rechtliche Erlaubnis suggerieren. |
| `filing.idNote` | FR | … Vous pouvez masquer les numéros inutiles avant de la transmettre. | Copie de pièce d'identité : à conserver pour votre usage personnel. Avant tout envoi, vérifiez les informations nécessaires au destinataire. | **E/G** – Gleiche rechtliche Unschärfe. |
| `filing.idNote` | ES | … Puede tachar los números que no necesite antes de compartirla. | Copia del documento de identidad: consérvela para uso personal. Antes de compartirla, compruebe qué datos necesita el destinatario. | **E/G** – „Tachar“ garantiert bei digitalen Dokumenten zudem keine wirksame Schwärzung. |
| `filing.idNote` | IT | Copia del documento: conservala … puoi oscurare … | Copia del documento d'identità: la conservi per uso personale. Prima di condividerla, verifichi quali dati servono al destinatario. | **S/G** – Vertrauliche Anrede, fehlender Ausweisbezug und pauschale Erlaubnis. |
| `filing.idNote` | PT | Copia do documento … Pode ocultar … | Cópia do documento de identificação: para uso pessoal. Antes de a partilhar, verifique de que dados o destinatário necessita. | **E/G** – Ausweisbezug und Empfängerbedarf klarstellen. |
| `filing.idNote` | NL | … mag u vóór het delen zwart maken. | Kopie van een identiteitsbewijs: voor eigen gebruik. Controleer vóór het delen welke gegevens de ontvanger nodig heeft. | **E/G** – „Mag u“ ist eine zu pauschale rechtliche Aussage. |
| `filing.idNote` | PL | … przechowuj … możesz zaczernić … | Kopia dokumentu tożsamości: do użytku własnego. Przed udostępnieniem warto sprawdzić, jakich danych potrzebuje odbiorca. | **S/G** – Vertrauliche Anrede, ungenauer Dokumenttyp und rechtliche Unschärfe. |
| `person.household` | IT | Tutta la casa | Tutta la famiglia | **S** – Das Haus ist nicht die Personengruppe. Einheitlich mit `me.household`. |
| `person.household` | PT | Toda a casa | Todo o agregado familiar | **G** – Gemeint sind die Haushaltsmitglieder, nicht das Gebäude. |
| `person.household` | PL | Całe gospodarstwo | Wszyscy domownicy | **G** – Natürlichere Bezeichnung für die beteiligten Personen. |
| `lock.reason` | EN | Unlock your files | Unlock the archive | **S** – Einheitlich mit `tab.archive`. |
| `lock.reason` | FR | Déverrouiller le dossier | Déverrouiller les archives | **S** – Akte statt einzelner Mappe. |
| `lock.title` | FR | Verrouillé par Face ID | Verrouillage par Face ID | **G** – Neutraler Sperrbildschirmtext ohne unklaren männlichen Bezug. |
| `lock.title` | PL | Zablokowane Face ID | Blokada Face ID | **G** – Die alte Form kann auch bedeuten, Face ID selbst sei gesperrt. |
| `me.meta` | EN | `%d papers · %d deadlines` | `Documents: %d · Deadlines: %d` | **G** – Dokumentbegriff und Numerus. |
| `me.meta` | NL | `%d papieren · %d termijnen` | `Documenten: %d · Termijnen: %d` | **G** – Dokumentbegriff und Numerus. |
| `me.stamp.body` | DE | … Kein Konto, keine Wolke, keine Werbung. | … Kein Folenda-Konto, keine eigene Cloud, keine Werbung. | **S/E** – „Keine Wolke“ ist unnatürlich und weiter gefasst als `sheet.never.1`. Ein Apple-Konto kann für Käufe erforderlich sein. |
| `me.stamp.body` | EN | Your papers, deadlines and recognised texts … No account, no cloud, no ads. | Your documents, deadlines and recognised text are stored on this iPhone. No Folenda account, no cloud storage by Folenda, no ads. | **G/E** – „Recognised text“ als Sammelbegriff; Dokumentterminologie und präzisere Cloud-Aussage. |
| `me.stamp.body` | IT | I tuoi documenti, scadenze e testi riconosciuti … | I suoi documenti, le scadenze e i testi riconosciuti sono conservati su questo iPhone. Nessun account Folenda, nessun cloud di Folenda, nessuna pubblicità. | **S** – „Tuoi“ verletzt die Anrede; Aufzählung grammatisch verbessern. |
| `me.stamp.body` | NL | Uw papieren, termijnen en herkende teksten … | Uw documenten, termijnen en herkende tekst staan op deze iPhone. Geen Folenda-account, geen eigen cloud, geen reclame. | **G/E** – Digitale Dokumente und präzisere Cloud-Aussage. |
| `me.stamp.body` | PL | Twoje dokumenty, terminy i rozpoznane teksty … | Dokumenty, terminy i rozpoznane teksty są przechowywane na tym iPhonie. Bez konta Folenda, własnej chmury i reklam. | **S** – „Twoje“ ist ausdrücklich vertraulich. |
| `me.stamp.body` | FR / ES / PT | Pas de cloud / Sin nube / Sem nuvem | Pas de stockage sur les serveurs de Folenda / Sin almacenamiento en servidores de Folenda / Sem armazenamento nos servidores da Folenda | **E** – Eigene Speicherung von möglichen Gerätesicherungen und ausdrücklich gewählten Freigabezielen unterscheiden. Nur verwenden, wenn technisch zutreffend. |
| `me.stamp.ai` | DE | KI-Auslesen nur, wenn Sie es je Papier antippen. | Die KI liest ein Papier nur auf Ihren Wunsch aus. | **G** – „Es antippen“ hat keinen eindeutigen Bezug. „Je Papier antippen“ klingt technisch und übersetzt. |
| `me.stamp.ai` | EN | AI reading only when you tap it for a paper. | AI reads a document only when you request it. | **G** – Erkennbar wörtliche Übersetzung. |
| `me.stamp.ai` | ES | Lectura con IA solo si la toca en cada documento. | La IA solo lee un documento cuando usted lo solicita. | **G** – „La toca“ lässt offen, was berührt werden soll. |
| `me.stamp.ai` | IT | Lettura con IA solo se la tocchi per un documento. | L'IA legge un documento solo su sua richiesta. | **S** – „Tocchi“ zusammen mit „se“ hier als vertraulicher Indikativ; die Aktion bleibt zudem unklar. |
| `me.stamp.ai` | PT | Leitura por IA apenas se tocar nela em cada documento. | A IA só lê um documento a pedido. | **G** – Unnatürlicher Pronomenbezug. |
| `me.stamp.ai` | NL | AI-uitlezen alleen als u daar per papier op tikt. | AI leest een document alleen op uw verzoek. | **G** – Unnatürliche Wortbildung und unklarer Bezug. |
| `me.stamp.ai` | PL | Odczyt przez AI tylko po dotknięciu przy danym dokumencie. | Odczyt dokumentu przez AI tylko na żądanie. | **G** – „Po dotknięciu przy“ ist sprachlich misslungen. |
| `me.stamp.stats` | DE | `%d Papiere · übertragen: nichts` | `Papiere: %d · automatisch hochgeladen: 0` | **E** – „Übertragen: nichts“ widerspricht vom Nutzer veranlassten Freigaben. Nur eine tatsächlich zutreffende Aussage anzeigen; keine erfundene Messung. |
| `me.stamp.stats` | EN | `%d papers · transferred: none` | `Documents: %d · No automatic uploads` | **E** – Manuelle Freigaben von automatischen Übertragungen unterscheiden. |
| `me.stamp.stats` | FR | `%d documents · transférés : aucun` | `Documents : %d · Aucun envoi automatique` | **E** – Gleiche Präzisierung. |
| `me.stamp.stats` | ES | `%d documentos · enviados: ninguno` | `Documentos: %d · Sin envíos automáticos` | **E** – Gleiche Präzisierung. |
| `me.stamp.stats` | IT | `%d documenti · inviati: nessuno` | `Documenti: %d · Nessun invio automatico` | **E** – Gleiche Präzisierung. |
| `me.stamp.stats` | PT | `%d documentos · enviados: nenhum` | `Documentos: %d · Sem envios automáticos` | **E** – Gleiche Präzisierung. |
| `me.stamp.stats` | NL | `%d papieren · verstuurd: geen` | `Documenten: %d · Geen automatische uploads` | **E** – Gleiche Präzisierung. |
| `me.stamp.stats` | PL | `dokumenty: %d · wysłane: żadne` | `Dokumenty: %d · Bez automatycznej wysyłki` | **E** – Gleiche Präzisierung. |
| `me.household` | PT | Agregado | Agregado familiar | **G** – Alleinstehendes „Agregado“ ist unvollständig. |
| `me.household` | PL | Gospodarstwo | Domownicy | **G** – Natürlichere Bezeichnung für einen Bereich zur Verwaltung von Personen. |
| `me.householdName` | PT | Nome da família, p. ex. Berger | Nome do agregado familiar, p. ex. Berger | **S** – „Família“ und „agregado familiar“ sind nicht deckungsgleich. |
| `me.householdName` | PL | Nazwa gospodarstwa, np. Berger | Nazwa domu, np. Berger | **G** – „Nazwa gospodarstwa“ klingt nach einem Hof- oder Betriebsnamen. |
| `me.icloud` | DE | Sicherung in Ihrer iCloud | iCloud-Backup | **G** – Übliche, kürzere Produktbezeichnung. |
| `me.icloud` | EN | Backup to your iCloud | iCloud Backup | **G** – Unnatürliches „your iCloud“. |
| `me.icloud` | FR | Sauvegarde dans votre iCloud | Sauvegarde iCloud | **G** – Übliche Bezeichnung. |
| `me.icloud` | ES | Copia en su iCloud | Copia de seguridad en iCloud | **G** – „Copia“ allein bezeichnet nicht eindeutig ein Backup. |
| `me.icloud` | IT | Backup nel tuo iCloud | Backup su iCloud | **S** – Vertrauliche Anrede und unübliche Präposition. |
| `me.icloud` | PT | Cópia no seu iCloud | Cópia de segurança em iCloud | **G** – Üblicher PT-PT-Begriff. |
| `me.icloud` | NL | Back-up in uw iCloud | iCloud-reservekopie | **G** – Übliche niederländische iPhone-Terminologie. |
| `me.icloud` | PL | Kopia w Twoim iCloud | Backup w iCloud | **S/G** – Vertrauliche Anrede; neutraler Produktbegriff. |
| `me.later` | FR / IT / PT / PL | bientôt / in arrivo / em breve / wkrótce | plus tard / più avanti / mais tarde / w późniejszym terminie | **S** – „Kommt später“ bedeutet nicht zwingend „bald“. Keine zeitliche Erwartung erzeugen, die im Ausgangstext nicht zugesagt wird. |
| `me.price.yearly` | DE | `%@ im Jahr · unbegrenzt Papiere` | `%@ im Jahr · Papiere ohne Limit` | **G** – „Unbegrenzt Papiere“ ist grammatisch unsauber. |
| `me.price.yearly` | EN | `%@ per year · unlimited papers` | `%@ per year · unlimited documents` | **G** – Digitale Dokumente. |
| `me.price.yearly` | NL | `%@ per jaar · onbeperkt papieren` | `%@ per jaar · geen documentlimiet` | **G** – Unnatürliche Wortverbindung. |
| `me.price.both` | EN | `%@ per year or %@ once` | `%@ per year or a one-time payment of %@` | **G** – „Once“ ist bei Kaufoptionen weniger eindeutig. Bei Platzmangel: `%@ yearly or %@ one-time`. |
| `me.price.both` | FR | `%@ par an ou %@ une fois` | `%@ par an ou %@ en une fois` | **G** – Idiomatischere Zahlungsangabe. |
| `me.price.both` | ES | `%@ al año o %@ una vez` | `%@ al año o %@ en un solo pago` | **G** – „Una vez“ ist keine natürliche Kaufoptionsbezeichnung. |
| `me.price.both` | PT | `%@ por ano ou %@ uma vez` | `%@ por ano ou %@ num pagamento único` | **G** – Einmalkauf eindeutig benennen. |
| `me.freeNote` | EN | Free: `%d papers` … | Free: `%d documents` … | **G** – Terminologie. |
| `me.freeNote` | NL | Gratis: `%d papieren` … | Gratis: `%d documenten` … | **G** – Terminologie. |
| `me.freeNote`, `paywall.sub` | PT | assinatura semanal | subscrição semanal | **G** – „Subscrição“ ist im portugiesischen App- und Kaufkontext die passendere PT-PT-Bezeichnung. |
| `me.freeNote` | PL | `Za darmo: dokumenty (%d) i jedna teczka awaryjna (rodzina).` | `Bezpłatnie: limit dokumentów: %d oraz jedna teczka awaryjna dla rodziny.` | **G** – Die Zahl in Klammern wirkt wie eine Bestandsanzeige, nicht wie die kostenlose Obergrenze. |
| `me.datasheet` | FR | Fiche de données : quoi et où | Données et lieux de stockage | **G** – Unvollständige, übersetzt wirkende Überschrift. |
| `me.datasheet` | IT | Scheda dati: cosa e dove | Dati e archiviazione | **G** – „Cosa e dove“ ist ohne Verb zu vage. |
| `me.datasheet` | PT | Ficha de dados: o quê e onde | Dados e armazenamento | **G** – Unnatürliche Übertragung des deutschen Wortspiels. |
| `me.datasheet` | PL | Karta danych: co i gdzie | Dane i miejsce przechowywania | **G** – „Karta danych“ klingt nach einem technischen Produktdatenblatt. |
| `sheet.out.title` | DE | Geht nur hinaus, wenn Sie es tun | Was Sie selbst teilen | **G** – „Wenn Sie es tun“ ist unklar und unfreiwillig komisch. |
| `sheet.out.title` | EN | Leaves only when you send it | What you choose to share | **G** – Unklarer Bezug von „it“. |
| `sheet.out.title` | FR | Ne sort que si vous l'envoyez | Ce que vous partagez | **G** – Wörtliche, unnatürliche Übersetzung. |
| `sheet.out.title` | ES | Solo sale si usted lo envía | Lo que comparte | **G** – „Sale“ lässt offen, was wohin gelangt. |
| `sheet.out.title` | IT | Esce solo se lo invii tu | Contenuti condivisi su richiesta | **S** – Vertrauliche Anrede und unklarer Bezug. |
| `sheet.out.title` | PT | Só sai se for você a enviar | O que é partilhado a pedido | **S** – Ausdrückliches „você“ widerspricht der gewünschten neutralen PT-PT-Formulierung. |
| `sheet.out.title` | NL | Gaat alleen weg als u het verstuurt | Wat u zelf deelt | **G** – „Gaat weg“ klingt nach Verschwinden oder Löschen. |
| `sheet.out.title` | PL | Wychodzi tylko, gdy to wyślesz | Dane udostępniane na żądanie | **S** – Vertrauliche Anrede und wörtliche Übersetzung. |
| `sheet.out.1` | DE | Eine PDF oder die Notfallmappe, die Sie über „Teilen“ selbst verschicken. | Ein PDF oder die Notfallmappe, die Sie über „Teilen“ versenden. | **S** – PDF-Genus vereinheitlichen. |
| `sheet.out.1` | IT | Un PDF o la cartella d'emergenza che invii tu tramite «Condividi». | Un PDF o la cartella d'emergenza inviati tramite «Condividi». | **S** – Vertrauliche Anrede. |
| `sheet.out.1` | PL | PDF lub teczka awaryjna, którą sam wysyłasz przez „Udostępnij”. | Plik PDF lub teczka awaryjna wysyłane za pomocą opcji „Udostępnij”. | **S** – „Sam wysyłasz“ ist vertraulich und zusätzlich männlich markiert. |
| `sheet.out.2` | DE | Käufe laufen über Apple; wir sehen keine Papiere. | Apple wickelt Käufe ab. Folenda erhält dabei keine Dokumente. | **E** – Käufe sind keine Dokumentfreigabe. „Dabei“ begrenzt die Aussage auf den tatsächlichen Vorgang. Diese Zeile gehört in allen Sprachen nicht unter „Was Sie selbst teilen“, sondern unter eine eigene Überschrift „Käufe“. |
| `sheet.out.2` | EN | Purchases go through Apple; we never see your papers. | Apple handles purchases. Folenda receives no documents during a purchase. | **E** – Zu absolute Aussage und uneinheitlicher Dokumentbegriff. |
| `sheet.out.2` | NL | Aankopen lopen via Apple; wij zien geen papieren. | Apple verwerkt aankopen. Folenda ontvangt daarbij geen documenten. | **G** – Präzisere Aussage und Terminologie. |
| `sheet.never.1` | DE | … keine eigene Wolke. | … keine eigene Cloud. | **G** – „Wolke“ ist hier keine übliche deutsche Produktbezeichnung. |
| `sheet.never.1` | FR | … pas de cloud maison. | … pas de cloud propre à Folenda. | **G** – „Cloud maison“ ist zu salopp und mehrdeutig. |
| `paywall.headline` | DE | Die ganze Akte, ohne Grenze | Ihre Akte ohne Papierlimit | **E** – „Ohne Grenze“ klingt übersetzt und behauptet mehr als die belegte Aufhebung des Dokumentlimits. |
| `paywall.headline` | EN | Your whole archive, no limit | Your archive, unlimited documents | **E** – Benennen, was tatsächlich unbegrenzt ist. |
| `paywall.headline` | FR | Tout votre dossier, sans limite | Vos archives, sans limite de documents | **S** – Akte und Mappe unterscheiden. |
| `paywall.headline` | NL | Uw hele archief, zonder grens | Uw archief zonder documentlimiet | **G** – „Zonder grens“ ist im Preiskontext unidiomatisch. |
| `paywall.headline` | PL | Całe akta bez limitu | Akta bez limitu dokumentów | **E** – Unklarer Umfang der bisherigen Zusage. |
| `paywall.sub` | DE | Ein fairer Preis im Jahr oder einmal. Kein Wochenabo, kein Wasserzeichen. | Jahresabo oder Einmalkauf. Kein Wochenabo, kein Wasserzeichen. | **G** – „Im Jahr oder einmal“ ist schlechtes Deutsch. „Fair“ ist eine unbelegte Werbewertung. Die Kaufarten ausdrücklich benennen. |
| `paywall.sub` | EN | A fair price per year or once. No weekly plan, no watermark. | Annual subscription or one-time purchase. No weekly subscription, no watermark. | **G** – „Per year or once“ klingt nicht muttersprachlich; „plan“ ist weniger eindeutig als „subscription“. |
| `paywall.sub` | FR | Un prix juste par an ou en une fois. … | Abonnement annuel ou achat unique. Sans abonnement hebdomadaire ni filigrane. | **G** – Kaufarten statt einer unnatürlichen Preisbewertung. |
| `paywall.sub` | ES | Un precio justo al año o una sola vez. … | Suscripción anual o compra única. Sin suscripción semanal ni marca de agua. | **G** – Kaufarten eindeutig benennen. |
| `paywall.sub` | IT | Un prezzo onesto all'anno o una tantum. … | Abbonamento annuale o acquisto unico. Nessun abbonamento settimanale, nessuna filigrana. | **E** – Klarer und weniger werblich. |
| `paywall.sub` | PT | Um preço justo por ano ou uma única vez. … | Subscrição anual ou compra única. Sem subscrição semanal nem marca de água. | **G** – PT-PT-Kaufbegriffe. |
| `paywall.sub` | NL | Een eerlijke prijs per jaar of eenmalig. … | Jaarabonnement of eenmalige aankoop. Geen weekabonnement, geen watermerk. | **G** – „Een prijs eenmalig“ ist hier unnötig verkürzt. |
| `paywall.sub` | PL | Uczciwa cena rocznie lub jednorazowo. … | Abonament roczny lub zakup jednorazowy. Bez abonamentu tygodniowego i znaku wodnego. | **G** – Die bisherige Verbindung von „cena“ mit den Adverbien ist unbeholfen. |
| `paywall.b.unlimited` | DE | Papiere in der Akte | Unbegrenzt viele Papiere | **E** – Der entscheidende bezahlte Vorteil fehlt, sofern er nicht bereits separat durch eine sichtbare Zahl oder ein `∞` ausgedrückt wird. |
| `paywall.b.unlimited` | EN | Papers in your archive | Unlimited documents | **E** – Gleiche Bedingung. |
| `paywall.b.unlimited` | FR | Documents dans le dossier | Documents illimités | **E** – Gleiche Bedingung; außerdem Akte/Mappe. |
| `paywall.b.unlimited` | ES | Documentos en el archivo | Documentos ilimitados | **E** – Gleiche Bedingung. |
| `paywall.b.unlimited` | IT | Documenti nell'archivio | Documenti illimitati | **E** – Gleiche Bedingung. |
| `paywall.b.unlimited` | PT | Documentos no arquivo | Documentos ilimitados | **E** – Gleiche Bedingung. |
| `paywall.b.unlimited` | NL | Papieren in het archief | Onbeperkt documenten opslaan | **E** – Gleiche Bedingung. |
| `paywall.b.unlimited` | PL | Dokumenty w aktach | Dokumenty bez limitu | **E** – Gleiche Bedingung. |
| `paywall.b.deadlines` | DE | Notfallmappe für jeden Empfänger und selbst zusammengestellt | Notfallmappe: alle Vorlagen und freie Auswahl | **S/E** – Grammatisch schiefe Verknüpfung. Außerdem heißt der Schlüssel „deadlines“, enthält aber keine Fristen. Zuordnung im Code prüfen; gegebenenfalls in `paywall.b.emergency` umbenennen. |
| `paywall.b.deadlines` | EN | Emergency file for every recipient and your own selection | Emergency file: all templates and custom selection | **G** – Unnatürliche Verknüpfung zweier unterschiedlicher Vorteile. |
| `paywall.b.deadlines` | FR | Dossier d'urgence pour chaque destinataire et sur mesure | Dossier d'urgence : tous les modèles et sélection personnalisée | **E** – Klarere Benennung der beiden Funktionen; zweizeilig vorsehen. |
| `paywall.b.deadlines` | ES | Carpeta de emergencia para cada destinatario y a medida | Carpeta de emergencia: todas las plantillas y selección personalizada | **E** – „Para cada destinatario“ suggeriert beliebige Empfängerprofile statt der angebotenen Vorlagen. |
| `paywall.b.deadlines` | IT | Cartella d'emergenza per ogni destinatario e su misura | Cartella d'emergenza: tutti i modelli e selezione personalizzata | **E** – Gleiche Präzisierung. |
| `paywall.b.deadlines` | PT | Pasta de emergência para cada destinatário e à medida | Pasta de emergência: todos os modelos e seleção personalizada | **E** – Gleiche Präzisierung. |
| `paywall.b.deadlines` | NL | Noodmap voor elke ontvanger en zelf samengesteld | Noodmap: alle sjablonen en eigen selectie | **G** – Bisher unnatürliche Verbindung von Präpositionalgruppe und Partizip. |
| `paywall.b.deadlines` | PL | Teczka awaryjna dla każdego odbiorcy i własny wybór | Teczka awaryjna: wszystkie szablony i własny wybór | **G** – Grammatisch schiefe Verknüpfung. |
| `paywall.b.local` | DE | Alles Weitere wie gratis: auf dem Gerät, mit Face ID | Auch gratis: lokale Speicherung und Face ID | **E** – Unnatürliche Formulierung. Kostenlose Funktionen nicht als zusätzliche Kaufleistung erscheinen lassen. |
| `paywall.b.local` | EN | Everything else as in the free version: on the device, with Face ID | Also free: on-device storage and Face ID | **G** – Zu lang und unnötig indirekt. |
| `paywall.b.local` | FR | Le reste comme en gratuit : sur l'appareil, avec Face ID | Aussi en version gratuite : stockage local et Face ID | **G** – „Comme en gratuit“ klingt nicht natürlich. |
| `paywall.b.local` | ES | Lo demás igual que gratis: en el dispositivo, con Face ID | También gratis: almacenamiento local y Face ID | **G** – Unnatürliche Verkürzung. |
| `paywall.b.local` | IT | Il resto come nella versione gratuita: sul dispositivo, con Face ID | Anche gratis: archiviazione locale e Face ID | **E** – Unnötig lang. |
| `paywall.b.local` | PT | O resto como na versão grátis: no dispositivo, com Face ID | Também grátis: armazenamento local e Face ID | **E** – Unnötig lang. |
| `paywall.b.local` | NL | De rest zoals gratis: op het toestel, met Face ID | Ook gratis: lokale opslag en Face ID | **G** – „Zoals gratis“ ist unnatürlich. |
| `paywall.b.local` | PL | Reszta jak w wersji darmowej: na urządzeniu, z Face ID | Także bezpłatnie: zapis na urządzeniu i Face ID | **E** – Klarere Abgrenzung. |
| `paywall.b.nowatermark` | DE | Nie Wasserzeichen, nie Werbung | Keine Wasserzeichen, keine Werbung | **G** – Natürliche deutsche Verneinung; einheitlich mit den übrigen Texten. |
| `paywall.b.nowatermark` | EN | Never a watermark, never ads | No watermarks, no ads | **E** – Unnötig werblicher Rhythmus. |
| `paywall.b.nowatermark` | ES | Nunca marca de agua ni anuncios | Sin marcas de agua ni anuncios | **G** – „Nunca marca de agua“ ist elliptisch und unnatürlich. |
| `paywall.b.nowatermark` | PT | Nunca marca de água nem anúncios | Sem marcas de água nem anúncios | **G** – Gleicher Fehler. |
| `paywall.b.nowatermark` | NL | Nooit watermerk, nooit reclame | Geen watermerk, geen reclame | **G** – Fehlender Artikel und unnatürliche Negation. |
| `paywall.b.nowatermark` | PL | Nigdy znaku wodnego ani reklam | Bez znaku wodnego i reklam | **G** – „Nigdy“ ohne Verb funktioniert hier nicht natürlich. |
| `paywall.free` | DE | `Gratis bleiben %d Papiere und eine Notfallmappe.` | `Gratis: %d Papiere und die Notfallmappe für die Familie.` | **S** – `me.freeNote` schränkt die kostenlose Notfallmappe auf Familie ein. Auf der Kaufseite fehlt diese wesentliche Einschränkung. |
| `paywall.free` | EN | `Free: %d papers and one emergency file.` | `Free: %d documents and one emergency file for your family.` | **S** – Gleiche fehlende Einschränkung. |
| `paywall.free` | FR | `Gratuit : %d documents et un dossier d'urgence.` | `Gratuit : %d documents et un dossier d'urgence pour la famille.` | **S** – Gleiche fehlende Einschränkung. |
| `paywall.free` | ES | `Gratis: %d documentos y una carpeta de emergencia.` | `Gratis: %d documentos y una carpeta de emergencia para la familia.` | **S** – Gleiche fehlende Einschränkung. |
| `paywall.free` | IT | `Gratis: %d documenti e una cartella d'emergenza.` | `Gratis: %d documenti e una cartella d'emergenza per la famiglia.` | **S** – Gleiche fehlende Einschränkung. |
| `paywall.free` | PT | `Grátis: %d documentos e uma pasta de emergência.` | `Grátis: %d documentos e uma pasta de emergência para a família.` | **S** – Gleiche fehlende Einschränkung. |
| `paywall.free` | NL | `Gratis: %d papieren en één noodmap.` | `Gratis: %d documenten en één noodmap voor de familie.` | **S** – Gleiche fehlende Einschränkung. |
| `paywall.free` | PL | `Za darmo: dokumenty (%d) i jedna teczka awaryjna.` | `Bezpłatnie: limit dokumentów: %d i jedna teczka awaryjna dla rodziny.` | **S** – Gleiche fehlende Einschränkung. |
| `q.welcome.title` | ES | `Bienvenido a %@` | `Le damos la bienvenida a %@` | **E** – Die bisherige Begrüßung ist männlich markiert. Platzbedarf prüfen. |
| `q.welcome.title` | IT | `Benvenuto in %@` | `Benvenuti in %@` | **E** – Neutrale Begrüßung einer gemischten Nutzerschaft statt männlicher Einzelansprache. |
| `q.welcome.title` | PT | `Bem-vindo ao %@` | `Boas-vindas a %@` | **G** – Vermeidet Geschlechtsfestlegung der angesprochenen Person und einen möglicherweise falschen Artikel vor dem App-Namen. |
| `q.welcome.title` | PL | `Witaj w %@` | `Witamy w %@` | **S** – „Witaj“ ist die vertrauliche Singularanrede. |
| `q.welcome.sub` | PL | Ważne dokumenty domu – uporządkowane i pod ręką. | Ważne dokumenty domowników – uporządkowane i pod ręką. | **G** – „Dokumenty domu“ klingt nach Unterlagen über das Gebäude. |
| `q.welcome.b1` | DE | Abfotografieren, als PDF in die richtige Mappe | Scannen und als PDF in der richtigen Mappe ablegen | **S** – „Abfotografieren“ wechselt den zentralen Aktionsbegriff; im zweiten Satzteil fehlt ein Verb. |
| `q.welcome.b1` | EN | Snap it, file it as a PDF in the right folder | Scan and file as a PDF in the right folder | **G** – „Snap it“ ist zu salopp; Kernausdruck „Scan“ verwenden. |
| `q.welcome.b1` | FR | Photographier, classer en PDF dans le bon dossier | Scanner et classer le PDF dans le bon dossier | **S** – Scannen einheitlich benennen. |
| `q.welcome.b1` | ES | Fotografiar y archivar como PDF en la carpeta correcta | Escanear y archivar el PDF en la carpeta correcta | **S** – Scannen einheitlich benennen. |
| `q.welcome.b1` | IT | Fotografa e archivia come PDF nella cartella giusta | Scansionare e archiviare il PDF nella cartella giusta | **S** – Vertrauliche Anrede und wechselnder Scan-Begriff. |
| `q.welcome.b1` | PT | Fotografar e arquivar em PDF na pasta certa | Digitalizar e arquivar o PDF na pasta certa | **S** – Scannen einheitlich benennen. |
| `q.welcome.b1` | NL | Fotograferen, als pdf in de juiste map | Scannen en de pdf in de juiste map archiveren | **S** – Einheitliche Begriffe für Scannen und Ablegen; Verb ergänzen. |
| `q.welcome.b1` | PL | Zrób zdjęcie – PDF trafi do właściwej teczki | Skanowanie i zapis PDF w odpowiedniej teczce | **S** – Vertrauliche Anrede; automatische korrekte Zuordnung wird fälschlich zugesichert, obwohl die App einen Vorschlag macht. |
| `q.welcome.b2` | ES | Fechas de caducidad y plazos de preaviso con aviso | Recordatorios de caducidad y plazos de preaviso | **G** – „Preaviso con aviso“ ist stilistisch misslungen; „recordatorio“ einheitlich verwenden. |
| `q.welcome.b2` | PT | Datas de validade e prazos de rescisão com lembrete | Lembretes de validade e de prazos de pré-aviso | **G** – „Rescisão“ und Kündigungsfrist sind nicht in jedem Vertragskontext dasselbe. |
| `q.welcome.b3` | ES | Carpeta de emergencia para los suyos en un PDF | Carpeta de emergencia para sus familiares en un PDF | **E** – „Los suyos“ wirkt hier unnötig werblich und vertraulich. |
| `q.welcome.b3` | IT | Cartella d'emergenza per i tuoi cari in un PDF | Cartella d'emergenza per i suoi cari in un PDF | **S** – Vertrauliche Anrede. |
| `q.first.title` | ES | ¿Qué archiva primero? | ¿Qué desea archivar primero? | **G** – Bisher klingt es nach einer Gewohnheit, nicht nach der aktuellen Auswahl. |
| `q.first.title` | IT | Cosa archivi per primo? | Quale documento desidera archiviare per primo? | **S** – „Archivi“ ist hier vertrauliche Anrede. Der neue Bezug von „primo“ ist eindeutig das Dokument. |
| `q.first.title` | PT | O que arquiva primeiro? | Qual é o primeiro documento a arquivar? | **G** – Natürlichere neutrale PT-PT-Frage. |
| `q.first.title` | NL | Wat bergt u eerst op? | Wat wilt u als eerste archiveren? | **G** – Digitaler Ablagebegriff. |
| `q.first.title` | PL | Co zapiszesz najpierw? | Który dokument zapisać najpierw? | **S** – „Zapiszesz“ ist vertrauliche Anrede. |
| `q.first.ids` | PT | Cartão de cidadão ou passaporte | Cartão de Cidadão ou passaporte | **G** – Einheitliche Dokumentbezeichnung. |
| `q.finish` | EN | Scan the first paper | Scan your first document | **G** – Natürlichere Hauptaktion und einheitlicher Dokumentbegriff. |
| `q.finish` | NL | Eerste papier scannen | Eerste document scannen | **G** – Einheitlicher Dokumentbegriff. |

### Schlüsselübergreifende Plural- und Formatfehler

| Schlüssel | Sprache | alt | neu | Grund |
|---|---|---|---|---|
| `archive.meta.count`, `emergency.papers`, `me.papers` | DE | `%d Papiere` | Einzahl: `%d Papier` · Mehrzahl: `%d Papiere` | **S** – Sonst erscheint beispielsweise „1 Papiere“. |
| dieselben | EN | `%d papers` | `%d document` / `%d documents` | **S** – Numerus und Terminologie. |
| dieselben | FR | `%d documents` | `%d document` / `%d documents` | **S** – Numerus. |
| dieselben | ES / PT | `%d documentos` | `%d documento` / `%d documentos` | **S** – Numerus. |
| dieselben | IT | `%d documenti` | `%d documento` / `%d documenti` | **S** – Numerus. |
| dieselben | NL | `%d papieren` | `%d document` / `%d documenten` | **S** – Numerus und Terminologie. |
| `folder.meta` | DE, EN, FR, ES, IT, PT, NL | `… %@ · %d` + feste Mehrzahl | Jeweils vollständige Einzahl- und Mehrzahlvariante mit `%@` und `%d` | **S** – Eine Mappe mit genau einem Dokument ist ein regulärer Zustand. |
| `search.placeholder` | DE | `Suchen in %d Papieren` | `In %d Papier suchen` / `In %d Papieren suchen` | **S** – Fehlender Singular und richtige Kasusform beachten. |
| `search.placeholder` | EN, FR, ES, IT, PT, NL | Feste Mehrzahl nach `%d` | Jeweils Singular und Plural des Dokumentbegriffs | **S** – Auch die Suche über nur ein Dokument ist möglich. |
| `search.results` | EN / FR / ES / IT / PT / NL | `%d results` / `%d résultats` / `%d resultados` / `%d risultati` / `%d resultados` / `%d resultaten` | Singular ergänzen: `%d result` / `%d résultat` / `%d resultado` / `%d risultato` / `%d resultado` / `%d resultaat` | **S** – Sonst „1 results“ und entsprechende Fehler in fünf weiteren Sprachen. |
| `folder.gaps` | DE | `%d fehlen` | `%d fehlt` / `%d fehlen` | **S** – Verbkongruenz. |
| `folder.gaps` | FR | `%d manquants` | `%d manquant` / `%d manquants` | **S** – Numerus. |
| `folder.gaps` | ES | `faltan %d` | `falta %d` / `faltan %d` | **S** – Verbkongruenz. |
| `folder.gaps` | IT | `ne mancano %d` | `ne manca %d` / `ne mancano %d` | **S** – Verbkongruenz. |
| `folder.gaps` | PT | `faltam %d` | `falta %d` / `faltam %d` | **S** – Verbkongruenz. |
| `folder.gaps` | NL | `%d ontbreken` | `%d ontbreekt` / `%d ontbreken` | **S** – Verbkongruenz. |
| `deadlines.meta` | FR | `%d échéances · %d rappels actifs` | `Échéances : %d · Rappels actifs : %d` | **S** – Zwei voneinander unabhängige Anzahlen. Mit vorangestellten Kategorien entfallen vier mögliche Singular-/Plural-Kombinationen. |
| `deadlines.meta` | ES | `%d plazos · %d recordatorios activos` | `Plazos: %d · Recordatorios activos: %d` | **S** – Gleicher Fehler. |
| `deadlines.meta` | IT | `%d scadenze · %d promemoria attivi` | `Scadenze: %d · Promemoria attivi: %d` | **S** – „Promemoria“ bleibt zwar unverändert, aber „attivi“ nicht. |
| `deadlines.meta` | PT | `%d prazos · %d lembretes ativos` | `Prazos: %d · Lembretes ativos: %d` | **S** – Zwei unabhängige Anzahlen. |
| `me.meta` | DE / FR / ES / IT / PT | Zwei feste Mehrzahlen mit `%d` | DE `Papiere: %d · Fristen: %d`<br>FR `Documents : %d · Échéances : %d`<br>ES `Documentos: %d · Plazos: %d`<br>IT `Documenti: %d · Scadenze: %d`<br>PT `Documentos: %d · Prazos: %d` | **S** – Zwei voneinander unabhängige Anzahlen. |
| `doc.pages`, `emergency.pages`, `filing.pages` | DE / EN / FR / ES / IT / PT / NL | Feste Mehrzahl nach `%d` | Einzahl ergänzen: `%d Seite` / `%d page` / `%d page` / `%d página` / `%d pagina` / `%d página` / `%d pagina` | **S** – Einseitige Scans sind ein elementarer Anwendungsfall. |
| `emergency.pagesShort` | EN / IT | `%d pp.` | Einzahl `%d p.` · Mehrzahl `%d pp.` | **G** – „pp.“ ist die Pluralabkürzung. |
| `emergency.pagesShort` | ES / PT | `%d pág.` | `%d pág.` / `%d págs.` | **G** – Abkürzung im Plural anpassen. |
| `emergency.share` | DE, EN, FR, ES, IT, PT, NL | `… %d` + feste Seitenmehrzahl | Einzahlvariante mit `%d` und jeweiligem Singular von Seite ergänzen | **S** – Sofern die Notfallmappe tatsächlich nur eine Seite haben kann. |
| `filing.reading` | DE | `%d Seiten werden gelesen …` | `%d Seite wird gelesen …` / `%d Seiten werden gelesen …` | **S** – Substantiv und Verb müssen wechseln. |
| `filing.reading` | EN / FR / ES / IT / PT | Feste Seitenmehrzahl | Einzahl: `Reading %d page …` / `Lecture de %d page …` / `Leyendo %d página…` / `Lettura di %d pagina…` / `A ler %d página…` | **S** – Einseitiger Scan. |
| `filing.reading` | NL | `%d pagina's worden gelezen …` | `%d pagina wordt gelezen …` / `%d pagina's worden gelezen …` | **S** – Substantiv und Verb müssen wechseln. |
| `deadlines.gap` | DE / EN / ES / IT / PT / NL | Feste Monatsmehrzahl | Einzahl ergänzen: `%d Monat ohne Frist` / `%d month without a deadline` / `%d mes sin plazos` / `%d mese senza scadenze` / `%d mês sem prazos` / `%d maand zonder termijn` | **S** – Sofern auch ein einzelner Monat als Lücke angezeigt wird. Französisch `mois` ist unverändert. |
| `lead.days` | DE / EN / FR / ES / IT / PT / NL / PL | Feste Tagesmehrzahl | Einzahl: `%d Tag vorher` / `%d day before` / `%d jour avant` / `%d día antes` / `%d giorno prima` / `%d dia antes` / `%d dag vooraf` / `%d dzień wcześniej` | **S** – Gerade die Erinnerung einen Tag vorher darf nicht grammatisch falsch sein. |
| `lead.weeks` | DE / EN / FR / ES / IT / PT / NL | Feste Wochenmehrzahl | Einzahl: `%d Woche vorher` / `%d week before` / `%d semaine avant` / `%d semana antes` / `%d settimana prima` / `%d semana antes` / `%d week vooraf` | **S** – Fehlender Singular. |
| `lead.weeks` | PL | `tygodnie wcześniej: %d` | `%d tydzień wcześniej` / `%d tygodnie wcześniej` / `%d tygodni wcześniej` | **G** – Die bisherige Umgehung der polnischen Flexion klingt nach einem Formularfeld. Kategorien `one`, `few`, `many` verwenden. |
| `lead.months` | DE / EN / ES / IT / PT / NL | Feste Monatsmehrzahl | Einzahl: `%d Monat vorher` / `%d month before` / `%d mes antes` / `%d mese prima` / `%d mês antes` / `%d maand vooraf` | **S** – Fehlender Singular. |
| `lead.months` | PL | `miesiące wcześniej: %d` | `%d miesiąc wcześniej` / `%d miesiące wcześniej` / `%d miesięcy wcześniej` | **G** – Polnische Pluralformen statt unnatürlicher Umstellung. |
| `doc.inDays` | DE / EN / FR / ES / IT / PT / NL / PL | Feste Tagesmehrzahl | Einzahl: `in %d Tag` / `in %d day` / `dans %d jour` / `dentro de %d día` / `tra %d giorno` / `daqui a %d dia` / `over %d dag` / `za %d dzień` | **S** – Fehlender Singular. |
| `doc.daysAgo` | DE / EN / FR / ES / IT / PT / NL / PL | Feste Tagesmehrzahl | Einzahl: `vor %d Tag abgelaufen` / `expired %d day ago` / `dépassée depuis %d jour` / `vencido hace %d día` / `scaduta da %d giorno` / `terminou há %d dia` / `%d dag geleden verstreken` / `minął %d dzień temu` | **S** – Fehlender Singular. |
| `me.freeNote`, `paywall.free` | DE, EN, FR, ES, IT, PT, NL | `%d` + feste Mehrzahl | Einzahlvarianten mit unverändertem `%d`, falls das Gratislimit den Wert eins annehmen kann | **S** – Kein aktueller Anzeigefehler, wenn das Limit garantiert immer größer als eins ist. |
| `deadline.expires`, `deadline.cancelBy`, `deadline.inspection`, `deadline.warrantyEnd`, `deadlines.reminds`, `doc.meta`, `doc.remindOn` | IT | `il` bzw. `al` vor einem dynamisch eingesetzten Datum | Datumsanschluss sprachabhängig formatieren oder neutral mit Doppelpunkt, z. B. `Scadenza: %@`, `Promemoria: %@`, `Garanzia fino a: %@` | **G** – Italienisch verlangt beispielsweise `l'8 marzo` und `l'11 aprile` statt `il 8 marzo` und `il 11 aprile`. Die endgültige Korrektur hängt von der tatsächlichen Datumsformatierung ab. Bei Schlüsseln ohne Platzhalter den Doppelpunkt vor das separat dargestellte Datum setzen, keinen Platzhalter hinzufügen. |
| Sämtliche betroffenen Zählschlüssel | alle | Nur eine statische Zeichenkette pro Schlüssel | Pluralvarianten im String Catalog beziehungsweise in der verwendeten Lokalisierungsschicht hinterlegen; sämtliche vorhandenen Platzhalter je Variante erhalten | **S/G** – Die vorliegende Textdatei enthält keine entsprechenden Varianten. Ob der Code sie bereits anderweitig bereitstellt, ist nicht ersichtlich. Insbesondere französische Null und polnische Mehrzahlformen nicht durch eine globale `Anzahl == 1`-Logik behandeln. |

### Noten je Sprache

**Bewertungsskala:** 1 = mangelhaft, 2 = schwach, 3 = brauchbar mit deutlichem Korrekturbedarf, 4 = gut, 5 = veröffentlichungsreif. Die Noten sind meine redaktionelle Einschätzung der **vorliegenden Fassung**, nicht der korrigierten Texte.

| Sprache | Note | Ausschlaggebende Fehler |
|---|---:|---|
| DE – Deutsch | **4/5** | Fehlende Singularformen, Verwaltungsjargon, unpräzise Datenschutz- und Erkennungszusagen, teilweise schwache Kauftexte. |
| EN – Englisch (GB) | **3/5** | Zahlreiche erkennbare Übersetzungen aus dem Deutschen, insbesondere „papers“, „routing slip“, „contact sheet“ und Kauftexte. |
| FR – Französisch | **3/5** | Akte und Mappe nicht unterschieden, grammatische Kongruenzfehler, einzelne falsche Rechtsbegriffe und sperrige Formulierungen. |
| ES – Spanisch (ES) | **3/5** | Unpräzise Vertrags- und Dokumentbegriffe, Datumsgrenzen, mehrere wörtliche Übertragungen und fehlende Singularformen. |
| IT – Italienisch | **2/5** | Systematischer Wechsel zwischen vertraulicher und höflicher Anrede, Geschlechts- und Datumsprobleme. Verletzt eine ausdrückliche Vorgabe des Auftrags. |
| PT – Portugiesisch (PT) | **3/5** | Teilweise unpräzise Landesbegriffe, uneinheitlicher Haushaltsbegriff, unnatürliche Formulierungen und einzelne Verstöße gegen die gewünschte neutrale Anrede. |
| NL – Niederländisch | **3/5** | Unnatürliche digitale Ablagebegriffe, direkte Übersetzungen, besonders problematische inklusive/exklusive Datumsgrenzen. |
| PL – Polnisch | **2/5** | Wiederholt ausdrücklich vertrauliche oder männlich markierte Anrede, unnatürliche Umgehung von Pluralformen, Behördenbegriffe und unpräzise Rechtsübertragungen. |
