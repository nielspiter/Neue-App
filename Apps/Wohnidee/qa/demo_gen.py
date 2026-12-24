# Erzeugt Resources/DemoProposal-<sprache>.json (Beispiel-Vorschlag) aus der deutschen Fassung DemoProposal.json.
# Reihenfolge je Sprache: Zusammenfassung, 3 x bleibt, Stil, Idee, 5 x (Farbe, Verwendung), 5 x (Schritt, Beschreibung), vermeiden, Miete
import copy, json, pathlib
R = pathlib.Path(__file__).resolve().parent.parent / "Resources"
T = {
"en": ["Bright living room with windows on the left and a grey sofa.","2 windows on the left wall","Door on the right","Radiator under the window","Japandi, calm and warm","Fewer pieces, light wood and sage as a calm wall colour; the sofa stays and gets linen cushions.",
 "Rice white","Ceiling, frames","Light oak","Table, shelf","Sage","Wall behind the sofa","Ink","Lamp, picture frame","Clay","Cushions, vase",
 "Paint the wall behind the sofa sage","Tape the edges, roll twice, matt paint.","Light linen curtains down to the floor","Rail 15 cm above the window, plain light curtains.","Low coffee table in light oak","Round or oval, at most 40 cm high, replaces the glass table.","Two warm floor lamps","One next to the sofa, one in the dark corner on the right; 2700 kelvin.","Less decoration on the shelf","Three groups of ceramics, books and a plant, store the rest.",
 "Dark furniture on the window wall would make the room look smaller.","Sage is easy to paint over; repaint white before moving out if your lease asks for it."],
"fr": ["Salon lumineux avec fenêtres à gauche et canapé gris.","2 fenêtres sur le mur de gauche","Porte à droite","Radiateur sous la fenêtre","Japandi, calme et chaleureux","Moins d’objets, du bois clair et un mur sauge ; le canapé reste et reçoit des coussins en lin.",
 "Blanc riz","Plafond, cadres","Chêne clair","Table, étagère","Sauge","Mur derrière le canapé","Encre","Lampe, cadre","Argile","Coussins, vase",
 "Peindre en sauge le mur derrière le canapé","Protéger les bords, deux passages au rouleau, peinture mate.","Rideaux légers en lin jusqu’au sol","Tringle 15 cm au-dessus de la fenêtre, rideaux clairs et unis.","Table basse en chêne clair","Ronde ou ovale, 40 cm de haut au maximum, remplace la table en verre.","Deux lampadaires à lumière chaude","Un près du canapé, un dans le coin sombre à droite ; 2700 kelvins.","Moins de déco sur l’étagère","Trois groupes : céramique, livres et une plante, ranger le reste.",
 "Des meubles sombres côté fenêtre rendraient la pièce plus petite.","La sauge se recouvre facilement ; repeindre en blanc avant de partir si le bail le demande."],
"es": ["Salón luminoso con ventanas a la izquierda y sofá gris.","2 ventanas en la pared izquierda","Puerta a la derecha","Radiador bajo la ventana","Japandi, tranquilo y cálido","Menos piezas, madera clara y salvia en la pared; el sofá se queda y recibe cojines de lino.",
 "Blanco arroz","Techo, marcos","Roble claro","Mesa, estante","Salvia","Pared detrás del sofá","Tinta","Lámpara, marco","Arcilla","Cojines, jarrón",
 "Pintar de salvia la pared detrás del sofá","Proteger los bordes, dos manos con rodillo, pintura mate.","Cortinas ligeras de lino hasta el suelo","Barra 15 cm por encima de la ventana, cortinas claras y lisas.","Mesa de centro baja de roble claro","Redonda u ovalada, 40 cm de alto como máximo, sustituye la mesa de cristal.","Dos lámparas de pie de luz cálida","Una junto al sofá, otra en el rincón oscuro de la derecha; 2700 kelvin.","Menos decoración en el estante","Tres grupos de cerámica, libros y una planta; guardar el resto.",
 "Los muebles oscuros junto a la ventana harían el espacio más pequeño.","El salvia se cubre con facilidad; vuelve a pintar de blanco antes de irte si el contrato lo pide."],
"it": ["Soggiorno luminoso con finestre a sinistra e divano grigio.","2 finestre sulla parete sinistra","Porta a destra","Radiatore sotto la finestra","Japandi, calmo e caldo","Meno oggetti, legno chiaro e salvia alla parete; il divano resta e riceve cuscini di lino.",
 "Bianco riso","Soffitto, cornici","Rovere chiaro","Tavolo, scaffale","Salvia","Parete dietro il divano","Inchiostro","Lampada, cornice","Argilla","Cuscini, vaso",
 "Dipingere di salvia la parete dietro il divano","Proteggere i bordi, due mani a rullo, pittura opaca.","Tende leggere di lino fino a terra","Bastone 15 cm sopra la finestra, tende chiare in tinta unita.","Tavolino basso in rovere chiaro","Rotondo o ovale, alto al massimo 40 cm, sostituisce quello in vetro.","Due lampade da terra a luce calda","Una accanto al divano, una nell’angolo buio a destra; 2700 kelvin.","Meno oggetti sullo scaffale","Tre gruppi di ceramiche, libri e una pianta, riporre il resto.",
 "Mobili scuri vicino alla finestra farebbero sembrare la stanza più piccola.","Il salvia si copre facilmente; ridipingi di bianco prima di andartene se il contratto lo chiede."],
"pt": ["Sala luminosa com janelas à esquerda e sofá cinzento.","2 janelas na parede esquerda","Porta à direita","Radiador debaixo da janela","Japandi, calmo e acolhedor","Menos peças, madeira clara e sálvia na parede; o sofá fica e recebe almofadas de linho.",
 "Branco arroz","Teto, molduras","Carvalho claro","Mesa, estante","Sálvia","Parede atrás do sofá","Tinta","Candeeiro, moldura","Barro","Almofadas, jarra",
 "Pintar de sálvia a parede atrás do sofá","Proteger os cantos, duas demãos a rolo, tinta mate.","Cortinas leves de linho até ao chão","Varão 15 cm acima da janela, cortinas claras e lisas.","Mesa de centro baixa em carvalho claro","Redonda ou oval, no máximo 40 cm de altura, substitui a mesa de vidro.","Dois candeeiros de pé de luz quente","Um ao lado do sofá, outro no canto escuro à direita; 2700 kelvin.","Menos decoração na estante","Três grupos de cerâmica, livros e uma planta; arrumar o resto.",
 "Móveis escuros junto à janela fariam o espaço parecer mais pequeno.","A sálvia cobre-se facilmente; volte a pintar de branco antes de sair se o contrato o exigir."],
"nl": ["Lichte woonkamer met ramen links en een grijze bank.","2 ramen in de linkermuur","Deur rechts","Radiator onder het raam","Japandi, rustig en warm","Minder spullen, licht hout en salie als rustige muurkleur; de bank blijft en krijgt linnen kussens.",
 "Rijstwit","Plafond, lijsten","Licht eiken","Tafel, kast","Salie","Muur achter de bank","Inkt","Lamp, fotolijst","Klei","Kussens, vaas",
 "Muur achter de bank in salie","Randen afplakken, twee keer rollen, matte verf.","Lichte linnen gordijnen tot de vloer","Roede 15 cm boven het raam, lichte effen gordijnen.","Lage salontafel van licht eiken","Rond of ovaal, hoogstens 40 cm hoog, vervangt de glazen tafel.","Twee warme staande lampen","Eén naast de bank, één in de donkere hoek rechts; 2700 kelvin.","Minder spullen op de kast","Drie groepjes met keramiek, boeken en een plant, de rest opbergen.",
 "Donkere meubels bij het raam maken de ruimte kleiner.","Salie is makkelijk over te schilderen; schilder weer wit voor u vertrekt als het huurcontract dat vraagt."],
"pl": ["Jasny salon z oknami po lewej i szarą sofą.","2 okna w lewej ścianie","Drzwi po prawej","Grzejnik pod oknem","Japandi, spokojnie i ciepło","Mniej rzeczy, jasne drewno i szałwia na ścianie; sofa zostaje i dostaje lniane poduszki.",
 "Biel ryżowa","Sufit, ramy","Jasny dąb","Stolik, regał","Szałwia","Ściana za sofą","Atrament","Lampa, rama obrazu","Glina","Poduszki, wazon",
 "Pomaluj ścianę za sofą na szałwiowo","Oklej krawędzie, dwie warstwy wałkiem, matowa farba.","Lekkie lniane zasłony do podłogi","Karnisz 15 cm nad oknem, jasne zasłony bez wzoru.","Niski stolik z jasnego dębu","Okrągły lub owalny, najwyżej 40 cm wysokości, zamiast szklanego.","Dwie ciepłe lampy stojące","Jedna przy sofie, druga w ciemnym kącie po prawej; 2700 kelwinów.","Mniej ozdób na regale","Trzy grupy: ceramika, książki i roślina, resztę schowaj.",
 "Ciemne meble przy oknie pomniejszyłyby pokój.","Szałwię łatwo zamalować; przed wyprowadzką pomaluj na biało, jeśli wymaga tego umowa."],
}
base = json.loads((R / "DemoProposal.json").read_text(encoding="utf-8"))
for code, texts in T.items():
    assert len(texts) == 28, (code, len(texts))
    it = iter(texts); d = copy.deepcopy(base)
    d["room"]["summary"] = next(it); d["keeps"] = [next(it) for _ in range(3)]
    d["style_title"] = next(it); d["idea"] = next(it)
    for c in d["palette"]: c["name"] = next(it); c["use"] = next(it)
    for c in d["changes"]: c["title"] = next(it); c["detail"] = next(it)
    d["avoid"] = next(it); d["renter_note"] = next(it)
    (R / f"DemoProposal-{code}.json").write_text(json.dumps(d, ensure_ascii=False), encoding="utf-8")
