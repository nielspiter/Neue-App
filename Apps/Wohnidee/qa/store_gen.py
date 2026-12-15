# Erzeugt STORE.md: App-Store-Texte in 8 Sprachen, prüft die Längen (Name/Untertitel ≤30, Werbetext ≤170, Stichwörter ≤100).
import pathlib
T = {
"de": dict(name="Etapio: Einrichten mit KI", sub="Vom Foto zum Einrichtungsplan",
 promo="Zimmer fotografieren, Stil und Budget wählen: Farben, Möbel und Licht für genau Ihren Raum, mit grobem Preis und Plan bis zum Nachher-Foto.",
 kw="einrichten,wohnzimmer,raumplaner,deko,wandfarbe,möbel,stil,renovieren,inneneinrichtung,ideen,budget",
 desc="""Etapio macht aus einem Foto Ihres Zimmers einen Plan, den Sie wirklich umsetzen können.

So geht es:
• Stil und Budget wählen (16 Stile, Budget ab 100 € oder ohne Grenze)
• Zimmer fotografieren
• Vorschlag bekommen: Stil, Farben mit Namen und eine Liste der Schritte mit grobem Preis

Kein Stil passt? Nutzen Sie „Stil aus einem Foto“: Ein Vorbild-Bild, etwa aus dem Netz, gibt die Richtung vor. Die Farbkarte mit Farbcodes können Sie teilen oder kopieren.

Ihr Raum bleibt Ihr Raum: Fenster, Türen und Heizkörper bleiben, wo sie sind, und werden im Vorschlag genannt.

Der Fahrplan führt Schritt für Schritt bis zum Nachher-Foto. Haken Sie ab, was erledigt ist, und sehen Sie Vorher und Nachher nebeneinander.

Weitere Werkzeuge: Haus außen, Garten & Balkon, Farbe & Boden, ein einzelnes Teil ändern.

Ehrlich: Die ersten drei Vorschläge sind gratis. Danach Jahres- oder Monatsabo, kein Wochenabo, jederzeit kündbar. Räume, Fahrplan und Fotos bleiben nur auf Ihrem iPhone gespeichert; zur Auswertung geht das Foto (gegebenenfalls mit Vorbild-Bild) kurz an einen KI-Dienst und wird dort nicht gespeichert.

Preise sind grobe Richtwerte. In 8 Sprachen, wählbar im Profil."""),
"en": dict(name="Etapio: AI Room Ideas", sub="From Photo to Room Design Plan",
 promo="Photograph a room, pick a style and budget: colours, furniture and light for exactly your space, with rough prices and a plan up to the after photo.",
 kw="interior,decor,room,design,living room,paint colour,furniture,style,makeover,home,budget,ideas",
 desc="""Etapio turns a photo of your room into a plan you can actually carry out.

How it works:
• Pick a style and budget (16 styles, budgets from €100 or unlimited)
• Photograph your room
• Get a proposal: style, named colours and a list of steps with rough prices

No style quite right? Use “Style from a photo”: an inspiration picture, for example from the web, sets the direction. Share or copy the colour card with its colour codes.

Your room stays your room: windows, doors and radiators stay where they are and are named in the proposal.

The plan guides you step by step to the after photo. Tick off what’s done and see before and after side by side.

More tools: house exterior, garden & balcony, colour & flooring, swap a single item.

Honest: your first three proposals are free. After that, a yearly or monthly subscription, no weekly subscription, cancel any time. Rooms, plans and photos are stored only on your iPhone; for the analysis the photo (plus any inspiration picture) is briefly sent to an AI service and not stored there.

Prices are rough estimates. Available in 8 languages, selectable in your profile."""),
"fr": dict(name="Etapio : déco avec l’IA", sub="De la photo au plan déco",
 promo="Photographiez une pièce, choisissez style et budget : couleurs, meubles et lumière pour votre espace, avec prix indicatifs et plan jusqu’à la photo « après ».",
 kw="décoration,intérieur,salon,peinture murale,meubles,relooking,rénovation,idées,aménagement,chambre",
 desc="""Etapio transforme la photo de votre pièce en un plan réalisable.

Comment ça marche :
• Choisissez un style et un budget (16 styles, budget à partir de 100 € ou illimité)
• Photographiez votre pièce
• Recevez une proposition : style, couleurs nommées et liste d’étapes avec prix indicatifs

Aucun style ne vous convient ? Choisissez « Style d’après une photo » : une image d’inspiration, par exemple trouvée sur le web, donne la direction. Partagez ou copiez la palette avec ses codes couleur.

Votre pièce reste la vôtre : fenêtres, portes et radiateurs restent en place et sont indiqués dans la proposition.

Le plan vous guide étape par étape jusqu’à la photo « après ». Cochez ce qui est fait et comparez l’avant et l’après côte à côte.

Autres outils : façade, jardin & balcon, couleurs & sols, modifier un seul élément.

En toute transparence : les trois premières propositions sont gratuites. Ensuite, abonnement annuel ou mensuel, sans formule hebdomadaire, résiliable à tout moment. Vos pièces, plans et photos sont enregistrés uniquement sur votre iPhone ; pour l’analyse, la photo (et l’éventuelle image d’inspiration) est brièvement envoyée à un service d’IA qui ne la conserve pas.

Les prix sont indicatifs. Disponible en 8 langues, au choix dans le profil."""),
"es": dict(name="Etapio: decora con IA", sub="De la foto al plan de diseño",
 promo="Fotografía una habitación, elige estilo y presupuesto: colores, muebles y luz para tu espacio, con precios orientativos y un plan hasta la foto final.",
 kw="decoración,interiorismo,salón,pintura paredes,muebles,reforma,ideas,hogar,presupuesto,dormitorio",
 desc="""Etapio convierte la foto de tu habitación en un plan que de verdad puedes llevar a cabo.

Así funciona:
• Elige estilo y presupuesto (16 estilos, presupuesto desde 100 € o sin límite)
• Fotografía tu habitación
• Recibe una propuesta: estilo, colores con nombre y una lista de pasos con precios orientativos

¿Ningún estilo te convence? Usa «Estilo de una foto»: una imagen de inspiración, por ejemplo de internet, marca la dirección. Comparte o copia la carta de colores con sus códigos.

Tu espacio sigue siendo tuyo: ventanas, puertas y radiadores se quedan donde están y se mencionan en la propuesta.

El plan te guía paso a paso hasta la foto del «después». Marca lo que ya está hecho y compara el antes y el después lado a lado.

Más herramientas: fachada, jardín y balcón, color y suelo, cambiar un solo elemento.

Con total transparencia: las tres primeras propuestas son gratis. Después, suscripción anual o mensual, sin suscripción semanal, cancelable cuando quieras. Habitaciones, planes y fotos se guardan solo en tu iPhone; para el análisis, la foto (y, si la hay, la imagen de inspiración) se envía brevemente a un servicio de IA, que no la guarda.

Los precios son orientativos. Disponible en 8 idiomas, que puedes elegir en el perfil."""),
"it": dict(name="Etapio: arredare con l’IA", sub="Dalla foto al piano d’arredo",
 promo="Fotografa una stanza, scegli stile e budget: colori, mobili e illuminazione per il tuo spazio, con prezzi indicativi e un piano fino alla foto del dopo.",
 kw="arredamento,interior design,soggiorno,pittura pareti,mobili,ristrutturazione,idee,casa,camera",
 desc="""Etapio trasforma la foto della tua stanza in un piano davvero realizzabile.

Come funziona:
• Scegli stile e budget (16 stili, budget a partire da 100 € o senza limiti)
• Fotografa la stanza
• Ricevi una proposta: stile, colori con nome e un elenco di passaggi con prezzi indicativi

Nessuno stile ti convince? Usa «Stile da una foto»: un’immagine di ispirazione, ad esempio dal web, indica la direzione. Condividi o copia la palette con i codici colore.

La tua stanza resta la tua: finestre, porte e termosifoni restano dove sono e vengono indicati nella proposta.

Il piano ti guida passo dopo passo fino alla foto del dopo. Spunta ciò che hai completato e confronta il prima e il dopo fianco a fianco.

Altri strumenti: facciata, giardino e balcone, colori e pavimenti, sostituire un singolo elemento.

In tutta trasparenza: le prime tre proposte sono gratis. Poi abbonamento annuale o mensile, nessun abbonamento settimanale, disdicibile in qualsiasi momento. Stanze, piani e foto sono salvati solo sul tuo iPhone; per l’analisi la foto (ed eventualmente l’immagine di ispirazione) viene inviata brevemente a un servizio di IA, che non la conserva.

I prezzi sono indicativi. Disponibile in 8 lingue, selezionabili nel profilo."""),
"pt": dict(name="Etapio: decorar com IA", sub="Da foto ao plano de decoração",
 promo="Fotografe uma divisão, escolha estilo e orçamento: cores, móveis e luz para o seu espaço, com preços indicativos e um plano até à foto final.",
 kw="decoração,interiores,sala de estar,pintar paredes,móveis,remodelação,ideias,casa,quarto,orçamento",
 desc="""A Etapio transforma a foto da sua divisão num plano que pode mesmo pôr em prática.

Como funciona:
• Escolha estilo e orçamento (16 estilos, orçamento a partir de 100 € ou sem limite)
• Fotografe a divisão
• Receba uma proposta: estilo, cores com nome e uma lista de passos com preços indicativos

Nenhum estilo o convence? Use «Estilo de uma foto»: uma imagem de inspiração, por exemplo da internet, define a direção. Partilhe ou copie a paleta de cores com os respetivos códigos.

O seu espaço continua a ser seu: janelas, portas e radiadores ficam onde estão e são referidos na proposta.

O plano guia-o passo a passo até à foto do depois. Marque o que já está feito e compare o antes e o depois lado a lado.

Mais ferramentas: fachada, jardim e varanda, cor e pavimento, alterar um só elemento.

Com toda a transparência: as três primeiras propostas são grátis. Depois, subscrição anual ou mensal, sem subscrição semanal, cancelável a qualquer momento. Divisões, planos e fotos ficam guardados só no seu iPhone; para a análise, a foto (e, se for o caso, a imagem de inspiração) é enviada brevemente a um serviço de IA, que não a guarda.

Os preços são indicativos. Disponível em 8 idiomas, à escolha no perfil."""),
"nl": dict(name="Etapio: inrichten met AI", sub="Van foto naar inrichtingsplan",
 promo="Fotografeer een kamer, kies stijl en budget: kleuren, meubels en licht voor precies uw ruimte, met prijsindicaties en een plan tot aan de eindfoto.",
 kw="interieur,woninginrichting,woonkamer,muurverf,meubels,verbouwen,ideeën,slaapkamer,styling,budget",
 desc="""Etapio maakt van een foto van uw kamer een plan dat u echt kunt uitvoeren.

Zo werkt het:
• Kies stijl en budget (16 stijlen, budget vanaf € 100 of onbeperkt)
• Fotografeer uw kamer
• Ontvang een voorstel: stijl, kleuren met naam en een lijst met stappen en prijsindicaties

Geen stijl die past? Kies ‘Stijl uit een foto’: een voorbeeldafbeelding, bijvoorbeeld van internet, bepaalt de richting. De kleurenkaart met kleurcodes kunt u delen of kopiëren.

Uw ruimte blijft uw ruimte: ramen, deuren en radiatoren blijven waar ze zijn en worden in het voorstel genoemd.

Het stappenplan begeleidt u stap voor stap naar de eindfoto. Vink af wat klaar is en bekijk voor en na naast elkaar.

Meer functies: gevel, tuin & balkon, kleur & vloer, één onderdeel aanpassen.

Eerlijk: de eerste drie voorstellen zijn gratis. Daarna een jaar- of maandabonnement, geen weekabonnement, op elk moment opzegbaar. Kamers, plannen en foto's worden alleen op uw iPhone bewaard; voor de analyse gaat de foto (eventueel met voorbeeldafbeelding) kort naar een AI-dienst en wordt daar niet bewaard.

Prijzen zijn globale indicaties. Beschikbaar in 8 talen, te kiezen in het profiel."""),
"pl": dict(name="Etapio: wnętrza z AI", sub="Od zdjęcia do planu wnętrza",
 promo="Sfotografuj pokój, wybierz styl i budżet: kolory, meble i światło dla Twojego wnętrza, z orientacyjnymi cenami i planem aż do zdjęcia „po”.",
 kw="aranżacja,urządzanie,salon,farba do ścian,meble,remont,pomysły,dom,sypialnia,dekoracje",
 desc="""Etapio zamienia zdjęcie Twojego pokoju w plan, który naprawdę zrealizujesz.

Jak to działa:
• Wybierz styl i budżet (16 stylów, budżet od 100 € lub bez limitu)
• Sfotografuj pokój
• Otrzymaj propozycję: styl, kolory z nazwami i listę kroków z orientacyjnymi cenami

Żaden styl nie pasuje? Wybierz „Styl ze zdjęcia”: zdjęcie inspiracji, np. z internetu, wyznaczy kierunek. Paletę kolorów z kodami możesz udostępnić lub skopiować.

Twoje wnętrze pozostaje Twoje: okna, drzwi i grzejniki zostają na miejscu i są wskazane w propozycji.

Plan prowadzi krok po kroku aż do zdjęcia „po”. Odhaczaj wykonane kroki i porównuj „przed” i „po”.

Więcej narzędzi: elewacja, ogród i balkon, kolory i podłogi, zmiana jednego elementu.

Uczciwie: pierwsze trzy propozycje są bezpłatne. Potem subskrypcja roczna lub miesięczna, bez planu tygodniowego, z możliwością rezygnacji w każdej chwili. Pokoje, plany i zdjęcia są zapisane tylko na Twoim iPhonie; do analizy zdjęcie (ewentualnie razem ze zdjęciem inspiracji) jest na chwilę wysyłane do usługi AI i nie jest tam przechowywane.

Ceny są orientacyjne. Dostępna w 8 językach, do wyboru w profilu."""),
}
LIM = dict(name=30, sub=30, promo=170, kw=100, desc=4000)
errs = [f"{l}.{k}: {len(v[k])}>{m}" for l, v in T.items() for k, m in LIM.items() if len(v[k]) > m]
assert not errs, errs
out = ["# Etapio: Store-Paket (Entwurf, Stand 15.12.2026)", "",
 "Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel der Messlatte und mit dem Ja des Inhabers.",
 "Erzeugt von `qa/store_gen.py` (prüft Längen: Name/Untertitel ≤ 30, Werbetext ≤ 170, Stichwörter ≤ 100).", "",
 "Regeln: kein Konkurrent und keine fremde Marke in Text oder Stichwörtern (Richtlinie 2.3.7); keine Euro-Abopreise, solange nicht in App Store Connect bestätigt;",
 "nie pauschal „alles bleibt auf dem iPhone“ (das Foto geht kurz an den KI-Dienst); Preise heißen „grobe Richtwerte“; nur beschreiben, was die App wirklich kann",
 "(Fassung 1 ohne Bild der Umgestaltung). Die Gegenlese der Fremdsprachen durch ein zweites Modell steht für die Store-Texte noch aus.", ""]
for l, v in T.items():
    out += [f"## {l.upper()}", "", f"- Name ({len(v['name'])}): {v['name']}", f"- Untertitel ({len(v['sub'])}): {v['sub']}",
            f"- Werbetext ({len(v['promo'])}): {v['promo']}", f"- Stichwörter ({len(v['kw'])}): {v['kw']}", "", "Beschreibung:", "", v["desc"], ""]
(pathlib.Path(__file__).resolve().parent.parent / "STORE.md").write_text("\n".join(out), encoding="utf-8")
print("ok", {l: len(v["name"]) for l, v in T.items()})
