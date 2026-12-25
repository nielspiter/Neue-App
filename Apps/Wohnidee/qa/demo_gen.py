# Erzeugt Resources/DemoProposal-<sprache>.json (Beispiel-Vorschlag) aus der deutschen Fassung DemoProposal.json.
# Reihenfolge je Sprache: Zusammenfassung, 3 x bleibt, Stil, Idee, 5 x (Farbe, Verwendung), 5 x (Schritt, Beschreibung), vermeiden, Miete
import copy, json, pathlib
R = pathlib.Path(__file__).resolve().parent.parent / "Resources"
T = {
"en": ["Bright living room with a window on the left and a grey sofa.","Window on the left","Grey sofa","Wooden floor","Japandi, calm and warm","Fewer pieces, light wood and sage as a calm wall colour; the sofa stays and gets linen cushions.",
 "Rice white","Ceiling, frames","Light oak","Table, shelf","Sage","Wall behind the sofa","Ink","Small accents, pictures","Clay","Cushions, vase",
 "Paint the wall behind the sofa sage","Tape the edges, roll twice, matt paint.","Light linen curtains down to the floor","Rail 15 cm above the window, plain light curtains.","Low coffee table in light oak","Round or oval, at most 40 cm high, replaces the glass table.","Large paper lamp instead of the small one","Hangs near the wall, not above people’s heads; warm light at 2700 kelvin.","Move the chest out, put a large plant in the corner","The chest fits in the bedroom. A plant does well in the bright corner.",
 "Dark furniture on the window wall would make the room look smaller.","Sage is easy to paint over; repaint white before moving out if your lease asks for it."],
"fr": ["Salon lumineux avec une fenêtre à gauche et canapé gris.","Fenêtre à gauche","Canapé gris","Parquet","Japandi, calme et chaleureux","Moins d’objets, du bois clair et un mur sauge ; le canapé reste et reçoit des coussins en lin.",
 "Blanc riz","Plafond, cadres","Chêne clair","Table, étagère","Sauge","Mur derrière le canapé","Encre","Petites touches, tableaux","Argile","Coussins, vase",
 "Peindre en sauge le mur derrière le canapé","Protéger les bords, deux passages au rouleau, peinture mate.","Rideaux légers en lin jusqu’au sol","Tringle 15 cm au-dessus de la fenêtre, rideaux clairs et unis.","Table basse en chêne clair","Ronde ou ovale, 40 cm de haut au maximum, remplace la table en verre.","Grande suspension en papier à la place de la petite lampe","Près du mur, pas au-dessus des têtes ; lumière chaude de 2700 kelvins.","Sortir la commode, mettre une grande plante dans l’angle","La commode trouve sa place dans la chambre. L’angle clair convient bien à une plante.",
 "Des meubles sombres côté fenêtre rendraient la pièce plus petite.","La sauge se recouvre facilement ; repeindre en blanc avant de partir si le bail le demande."],
"es": ["Salón luminoso con una ventana a la izquierda y sofá gris.","Ventana a la izquierda","Sofá gris","Suelo de madera","Japandi, tranquilo y cálido","Menos piezas, madera clara y salvia en la pared; el sofá se queda y recibe cojines de lino.",
 "Blanco arroz","Techo, marcos","Roble claro","Mesa, estante","Salvia","Pared detrás del sofá","Tinta","Pequeños detalles, cuadros","Arcilla","Cojines, jarrón",
 "Pintar de salvia la pared detrás del sofá","Proteger los bordes, dos manos con rodillo, pintura mate.","Cortinas ligeras de lino hasta el suelo","Barra 15 cm por encima de la ventana, cortinas claras y lisas.","Mesa de centro baja de roble claro","Redonda u ovalada, 40 cm de alto como máximo, sustituye la mesa de cristal.","Gran lámpara de papel en lugar de la pequeña","Cerca de la pared, no sobre las cabezas; luz cálida de 2700 kelvin.","Quitar la cómoda, poner una planta grande en el rincón","La cómoda cabe en el dormitorio. En el rincón claro crece bien una planta.",
 "Los muebles oscuros junto a la ventana harían el espacio más pequeño.","El salvia se cubre con facilidad; vuelve a pintar de blanco antes de irte si el contrato lo pide."],
"it": ["Soggiorno luminoso con una finestra a sinistra e divano grigio.","Finestra a sinistra","Divano grigio","Pavimento in legno","Japandi, calmo e caldo","Meno oggetti, legno chiaro e salvia alla parete; il divano resta e riceve cuscini di lino.",
 "Bianco riso","Soffitto, cornici","Rovere chiaro","Tavolo, scaffale","Salvia","Parete dietro il divano","Inchiostro","Piccoli accenti, quadri","Argilla","Cuscini, vaso",
 "Dipingere di salvia la parete dietro il divano","Proteggere i bordi, due mani a rullo, pittura opaca.","Tende leggere di lino fino a terra","Bastone 15 cm sopra la finestra, tende chiare in tinta unita.","Tavolino basso in rovere chiaro","Rotondo o ovale, alto al massimo 40 cm, sostituisce quello in vetro.","Grande lampada di carta al posto di quella piccola","Vicino alla parete, non sopra le teste; luce calda a 2700 kelvin.","Via la cassettiera, una grande pianta nell’angolo","La cassettiera sta bene in camera. Nell’angolo luminoso una pianta cresce bene.",
 "Mobili scuri vicino alla finestra farebbero sembrare la stanza più piccola.","Il salvia si copre facilmente; ridipingi di bianco prima di andartene se il contratto lo chiede."],
"pt": ["Sala luminosa com uma janela à esquerda e sofá cinzento.","Janela à esquerda","Sofá cinzento","Chão de madeira","Japandi, calmo e acolhedor","Menos peças, madeira clara e sálvia na parede; o sofá fica e recebe almofadas de linho.",
 "Branco arroz","Teto, molduras","Carvalho claro","Mesa, estante","Sálvia","Parede atrás do sofá","Tinta","Pequenos detalhes, quadros","Barro","Almofadas, jarra",
 "Pintar de sálvia a parede atrás do sofá","Proteger os cantos, duas demãos a rolo, tinta mate.","Cortinas leves de linho até ao chão","Varão 15 cm acima da janela, cortinas claras e lisas.","Mesa de centro baixa em carvalho claro","Redonda ou oval, no máximo 40 cm de altura, substitui a mesa de vidro.","Grande candeeiro de papel em vez do pequeno","Perto da parede, não por cima das cabeças; luz quente de 2700 kelvin.","Tirar a cómoda, pôr uma planta grande no canto","A cómoda cabe no quarto. No canto luminoso uma planta cresce bem.",
 "Móveis escuros junto à janela fariam o espaço parecer mais pequeno.","A sálvia cobre-se facilmente; volte a pintar de branco antes de sair se o contrato o exigir."],
"nl": ["Lichte woonkamer met een raam links en een grijze bank.","Raam links","Grijze bank","Houten vloer","Japandi, rustig en warm","Minder spullen, licht hout en salie als rustige muurkleur; de bank blijft en krijgt linnen kussens.",
 "Rijstwit","Plafond, lijsten","Licht eiken","Tafel, kast","Salie","Muur achter de bank","Inkt","Kleine accenten, schilderijen","Klei","Kussens, vaas",
 "Muur achter de bank in salie","Randen afplakken, twee keer rollen, matte verf.","Lichte linnen gordijnen tot de vloer","Roede 15 cm boven het raam, lichte effen gordijnen.","Lage salontafel van licht eiken","Rond of ovaal, hoogstens 40 cm hoog, vervangt de glazen tafel.","Grote papieren lamp in plaats van de kleine","Bij de muur, niet boven de hoofden; warm licht van 2700 kelvin.","Ladekast eruit, grote plant in de hoek","De ladekast past in de slaapkamer. In de lichte hoek groeit een plant goed.",
 "Donkere meubels bij het raam maken de ruimte kleiner.","Salie is makkelijk over te schilderen; schilder weer wit voor u vertrekt als het huurcontract dat vraagt."],
"pl": ["Jasny salon z oknem po lewej i szarą sofą.","Okno po lewej","Szara sofa","Drewniana podłoga","Japandi, spokojnie i ciepło","Mniej rzeczy, jasne drewno i szałwia na ścianie; sofa zostaje i dostaje lniane poduszki.",
 "Biel ryżowa","Sufit, ramy","Jasny dąb","Stolik, regał","Szałwia","Ściana za sofą","Atrament","Drobne akcenty, obrazy","Glina","Poduszki, wazon",
 "Pomaluj ścianę za sofą na szałwiowo","Oklej krawędzie, dwie warstwy wałkiem, matowa farba.","Lekkie lniane zasłony do podłogi","Karnisz 15 cm nad oknem, jasne zasłony bez wzoru.","Niski stolik z jasnego dębu","Okrągły lub owalny, najwyżej 40 cm wysokości, zamiast szklanego.","Duża papierowa lampa zamiast małej","Przy ścianie, nie nad głowami; ciepłe światło 2700 kelwinów.","Komoda na bok, duża roślina w rogu","Komoda pasuje do sypialni. W jasnym rogu roślina dobrze rośnie.",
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
