# Erzeugt STORE.md: App-Store-Texte in 8 Sprachen, prüft die Längen (Name/Untertitel ≤30, Werbetext ≤170, Stichwörter ≤100).
import pathlib
T = {
"de": dict(name="Wohnidee: Einrichten mit KI", sub="Raum fotografieren, Plan holen",
 promo="Zimmer fotografieren, Stil und Budget wählen: Farben, Möbel und Licht für genau Ihren Raum, mit grobem Preis und Plan bis zum Nachher-Foto.",
 kw="einrichten,wohnzimmer,raumplaner,deko,wandfarbe,möbel,stil,renovieren,inneneinrichtung,ideen,budget",
 desc="""Wohnidee macht aus einem Foto Ihres Zimmers einen Plan, den Sie wirklich umsetzen können.

So geht es:
• Stil und Budget wählen (16 Stile, 100 € bis frei)
• Zimmer fotografieren
• Vorschlag bekommen: Stil, Farben mit Namen und eine Liste der Schritte mit grobem Preis

Ihr Raum bleibt Ihr Raum: Fenster, Türen und Heizkörper bleiben, wo sie sind, und werden im Vorschlag genannt.

Der Fahrplan führt Schritt für Schritt bis zum Nachher-Foto. Haken Sie ab, was erledigt ist, und sehen Sie Vorher und Nachher nebeneinander.

Weitere Werkzeuge: Haus außen, Garten & Balkon, Farbe & Boden, ein einzelnes Teil ändern.

Ehrlich: Die ersten drei Vorschläge sind gratis. Danach Jahres- oder Monatsabo, kein Wochenabo, jederzeit kündbar. Räume, Fahrplan und Fotos bleiben nur auf Ihrem iPhone gespeichert; zur Auswertung geht das Foto kurz an einen KI-Dienst und wird dort nicht gespeichert.

Preise sind grobe Richtwerte. In 8 Sprachen, wählbar im Profil."""),
"en": dict(name="Wohnidee: AI Room Ideas", sub="Snap your room, get a plan",
 promo="Photograph a room, pick a style and budget: colours, furniture and light for exactly your space, with rough prices and a plan up to the after photo.",
 kw="interior,decor,room,design,living room,paint colour,furniture,style,makeover,home,budget,ideas",
 desc="""Wohnidee turns a photo of your room into a plan you can actually carry out.

How it works:
• Pick a style and budget (16 styles, from 100 € to open)
• Photograph your room
• Get a proposal: style, named colours and a list of steps with rough prices

Your room stays your room: windows, doors and radiators stay where they are and are named in the proposal.

The plan guides you step by step to the after photo. Tick off what is done and see before and after side by side.

More tools: house exterior, garden & balcony, colour & floor, change one piece.

Honest: your first three proposals are free. Then a yearly or monthly subscription, no weekly plan, cancel any time. Rooms, plans and photos are stored only on your iPhone; for the analysis the photo is briefly sent to an AI service and not stored there.

Prices are rough guides. In 8 languages, selectable in your profile."""),
"fr": dict(name="Wohnidee : déco avec l’IA", sub="Photographiez, obtenez un plan",
 promo="Photographiez une pièce, choisissez style et budget : couleurs, meubles et lumière pour votre espace, avec prix indicatifs et plan jusqu’à la photo après.",
 kw="décoration,intérieur,salon,peinture,meubles,style,rénovation,idées,aménagement,budget,maison",
 desc="""Wohnidee transforme la photo de votre pièce en un plan réalisable.

Comment ça marche :
• Choisissez un style et un budget (16 styles, de 100 € à libre)
• Photographiez votre pièce
• Recevez une proposition : style, couleurs nommées et liste d’étapes avec prix indicatifs

Votre pièce reste la vôtre : fenêtres, portes et radiateurs restent en place et sont cités dans la proposition.

Le plan vous guide étape par étape jusqu’à la photo après. Cochez ce qui est fait et comparez avant et après.

Autres outils : façade, jardin & balcon, couleur & sol, changer un élément.

En toute transparence : les trois premières propositions sont gratuites. Ensuite abonnement annuel ou mensuel, sans formule hebdomadaire, résiliable à tout moment. Pièces, plans et photos sont enregistrés uniquement sur votre iPhone ; pour l’analyse, la photo est brièvement envoyée à un service d’IA et n’y est pas conservée.

Prix indicatifs. En 8 langues, au choix dans le profil."""),
"es": dict(name="Wohnidee: decora con IA", sub="Haz una foto y recibe un plan",
 promo="Fotografía una habitación, elige estilo y presupuesto: colores, muebles y luz para tu espacio, con precios orientativos y un plan hasta la foto final.",
 kw="decoración,interiores,salón,pintura,muebles,estilo,reforma,ideas,hogar,presupuesto,diseño",
 desc="""Wohnidee convierte la foto de tu habitación en un plan que de verdad puedes llevar a cabo.

Así funciona:
• Elige estilo y presupuesto (16 estilos, de 100 € a libre)
• Fotografía tu habitación
• Recibe una propuesta: estilo, colores con nombre y una lista de pasos con precios orientativos

Tu espacio sigue siendo tuyo: ventanas, puertas y radiadores se quedan donde están y aparecen en la propuesta.

El plan te guía paso a paso hasta la foto del después. Marca lo hecho y compara antes y después.

Más herramientas: fachada, jardín y balcón, color y suelo, cambiar una pieza.

Con transparencia: las tres primeras propuestas son gratis. Después, suscripción anual o mensual, sin plan semanal, cancelable cuando quieras. Espacios, planes y fotos se guardan solo en tu iPhone; para el análisis la foto se envía brevemente a un servicio de IA y no se guarda allí.

Precios orientativos. En 8 idiomas, a elegir en el perfil."""),
"it": dict(name="Wohnidee: arredare con l’IA", sub="Fotografa e ricevi un piano",
 promo="Fotografa una stanza, scegli stile e budget: colori, mobili e luci per il tuo spazio, con prezzi indicativi e un piano fino alla foto dopo.",
 kw="arredamento,interni,soggiorno,pittura,mobili,stile,ristrutturare,idee,casa,budget,design",
 desc="""Wohnidee trasforma la foto della tua stanza in un piano davvero realizzabile.

Come funziona:
• Scegli stile e budget (16 stili, da 100 € a libero)
• Fotografa la stanza
• Ricevi una proposta: stile, colori con nome e un elenco di passi con prezzi indicativi

La tua stanza resta la tua: finestre, porte e termosifoni restano dove sono e sono indicati nella proposta.

Il piano ti guida passo dopo passo fino alla foto dopo. Spunta ciò che è fatto e confronta prima e dopo.

Altri strumenti: esterno di casa, giardino e balcone, colore e pavimento, cambia un pezzo.

In trasparenza: le prime tre proposte sono gratis. Poi abbonamento annuale o mensile, nessun piano settimanale, disdicibile in qualsiasi momento. Stanze, piani e foto sono salvati solo sul tuo iPhone; per l’analisi la foto viene inviata brevemente a un servizio di IA e non vi viene conservata.

Prezzi indicativi. In 8 lingue, a scelta nel profilo."""),
"pt": dict(name="Wohnidee: decorar com IA", sub="Fotografe e receba um plano",
 promo="Fotografe uma divisão, escolha estilo e orçamento: cores, móveis e luz para o seu espaço, com preços indicativos e um plano até à foto final.",
 kw="decoração,interiores,sala,pintura,móveis,estilo,remodelação,ideias,casa,orçamento,design",
 desc="""A Wohnidee transforma a foto da sua divisão num plano que pode mesmo pôr em prática.

Como funciona:
• Escolha estilo e orçamento (16 estilos, de 100 € a livre)
• Fotografe a divisão
• Receba uma proposta: estilo, cores com nome e uma lista de passos com preços indicativos

O seu espaço continua a ser seu: janelas, portas e radiadores ficam onde estão e são indicados na proposta.

O plano guia-o passo a passo até à foto depois. Assinale o que está feito e compare antes e depois.

Mais ferramentas: fachada, jardim e varanda, cor e pavimento, mudar uma peça.

Com transparência: as três primeiras propostas são grátis. Depois, assinatura anual ou mensal, sem plano semanal, cancelável a qualquer momento. Espaços, planos e fotos ficam guardados só no seu iPhone; para a análise, a foto é enviada brevemente a um serviço de IA e não é guardada lá.

Preços indicativos. Em 8 idiomas, à escolha no perfil."""),
"nl": dict(name="Wohnidee: inrichten met AI", sub="Foto maken, plan krijgen",
 promo="Fotografeer een kamer, kies stijl en budget: kleuren, meubels en licht voor precies uw ruimte, met grove prijzen en een plan tot de nafoto.",
 kw="interieur,inrichten,woonkamer,muurverf,meubels,stijl,verbouwen,ideeën,wonen,budget,design",
 desc="""Wohnidee maakt van een foto van uw kamer een plan dat u echt kunt uitvoeren.

Zo werkt het:
• Kies stijl en budget (16 stijlen, van 100 € tot vrij)
• Fotografeer uw kamer
• Ontvang een voorstel: stijl, kleuren met naam en een lijst stappen met grove prijzen

Uw ruimte blijft uw ruimte: ramen, deuren en radiatoren blijven waar ze zijn en staan in het voorstel.

Het stappenplan leidt u stap voor stap naar de nafoto. Vink af wat klaar is en zie voor en na naast elkaar.

Meer hulpmiddelen: buitenkant, tuin & balkon, kleur & vloer, één stuk veranderen.

Eerlijk: de eerste drie voorstellen zijn gratis. Daarna een jaar- of maandabonnement, geen weekabonnement, altijd opzegbaar. Ruimtes, plannen en foto's worden alleen op uw iPhone bewaard; voor de analyse gaat de foto kort naar een AI-dienst en wordt daar niet bewaard.

Prijzen zijn grove richtwaarden. In 8 talen, te kiezen in het profiel."""),
"pl": dict(name="Wohnidee: wnętrza z AI", sub="Zrób zdjęcie, dostań plan",
 promo="Sfotografuj pokój, wybierz styl i budżet: kolory, meble i światło dla Twojego wnętrza, z orientacyjnymi cenami i planem aż do zdjęcia po.",
 kw="wnętrza,aranżacja,salon,farba,meble,styl,remont,pomysły,dom,budżet,dekoracje",
 desc="""Wohnidee zamienia zdjęcie Twojego pokoju w plan, który naprawdę zrealizujesz.

Jak to działa:
• Wybierz styl i budżet (16 stylów, od 100 € do dowolnego)
• Sfotografuj pokój
• Otrzymaj propozycję: styl, kolory z nazwami i listę kroków z orientacyjnymi cenami

Twoje wnętrze pozostaje Twoje: okna, drzwi i grzejniki zostają na miejscu i są wymienione w propozycji.

Plan prowadzi krok po kroku aż do zdjęcia po. Odhaczaj zrobione i porównuj przed i po.

Więcej narzędzi: elewacja, ogród i balkon, kolor i podłoga, zmiana jednego elementu.

Uczciwie: pierwsze trzy propozycje są bezpłatne. Potem subskrypcja roczna lub miesięczna, bez planu tygodniowego, z możliwością rezygnacji w każdej chwili. Pokoje, plany i zdjęcia są zapisane tylko na Twoim iPhonie; do analizy zdjęcie jest na chwilę wysyłane do usługi AI i nie jest tam przechowywane.

Ceny są orientacyjne. W 8 językach, do wyboru w profilu."""),
}
LIM = dict(name=30, sub=30, promo=170, kw=100, desc=4000)
errs = [f"{l}.{k}: {len(v[k])}>{m}" for l, v in T.items() for k, m in LIM.items() if len(v[k]) > m]
assert not errs, errs
out = ["# Wohnidee: Store-Paket (Entwurf, Stand 14.12.2026)", "",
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
