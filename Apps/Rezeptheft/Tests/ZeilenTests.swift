import XCTest
@testable import Rezeptheft

/// Zutatenzeilen, wie sie in Kochbüchern und auf Rezeptseiten stehen, in acht Sprachen. Jede einzelne falsche Zeile lässt den Test scheitern.
final class ZeilenTests: XCTestCase {
    /// Zeile | Menge (Spanne „2-3“) | Einheit („-“ = keine) | Name
    static let gelesen = """
        500 g Mehl | 500 | g | Mehl
        250g Butter | 250 | g | Butter
        1,5 kg Kartoffeln | 1.5 | kg | Kartoffeln
        1.500 g Kartoffeln | 1500 | g | Kartoffeln
        0,75 l Gemüsebrühe | 0.75 | l | Gemüsebrühe
        1/2 TL Salz | 0.5 | tsp | Salz
        evtl. 2 EL Zucker | 2 | tbsp | Zucker
        eventuell 1 Chili | 1 | - | Chili
        1 1/2 EL Honig | 1.5 | tbsp | Honig
        1½ TL Backpulver | 1.5 | tsp | Backpulver
        ¾ Tasse Reis | 0.75 | cup | Reis
        1 1⁄2 TL Zimt | 1.5 | tsp | Zimt
        2-3 Knoblauchzehen | 2-3 | - | Knoblauchzehen
        2 – 3 EL Öl | 2-3 | tbsp | Öl
        2 bis 3 Möhren | 2-3 | - | Möhren
        1–1½ TL Salz | 1-1.5 | tsp | Salz
        200–250 g Mehl | 200-250 | g | Mehl
        1.000–1.200 g Rinderbraten | 1000-1200 | g | Rinderbraten
        ca. 500 g Kartoffeln | 500 | g | Kartoffeln
        ca.500 g Hackfleisch | 500 | g | Hackfleisch
        etwa 200 ml Milch | 200 | ml | Milch
        ungefähr 3 EL Sahne | 3 | tbsp | Sahne
        knapp 100 ml Wasser | 100 | ml | Wasser
        gut 1 kg Kürbis | 1 | kg | Kürbis
        ~ 30 g Hefe | 30 | g | Hefe
        Spaghetti 320 g | 320 | g | Spaghetti
        Mehl: 500 g | 500 | g | Mehl
        Butter - 125 g | 125 | g | Butter
        Eier 4 | 4 | - | Eier
        Tomaten (400 g) | 400 | g | Tomaten
        Kartoffeln ca. 500 g | 500 | g | Kartoffeln
        Kartoffeln, 500 g | 500 | g | Kartoffeln
        Salz 1 Prise | 1 | pinch | Salz
        eine Zwiebel | 1 | - | Zwiebel
        eine halbe Gurke | 0.5 | - | Gurke
        ein halbes Bund Petersilie | 0.5 | bunch | Petersilie
        anderthalb Liter Wasser | 1.5 | l | Wasser
        zwei Eier | 2 | - | Eier
        drei bis vier Tomaten | 3-4 | - | Tomaten
        zwölf Garnelen | 12 | - | Garnelen
        Viertelliter Milch | 250 | ml | Milch
        1/8 l Weißwein | 0.125 | l | Weißwein
        1 Pfund Hackfleisch | 500 | g | Hackfleisch
        1/2 Pfund Quark | 250 | g | Quark
        20 dag Mehl | 200 | g | Mehl
        1 gehäufter EL Zucker | 1 | tbsp | Zucker
        2 gestr. TL Backpulver | 2 | tsp | Backpulver
        3 Essl. Essig | 3 | tbsp | Essig
        1 Teel. Senf | 1 | tsp | Senf
        1 Msp. Muskat | 1 | - | Muskat
        1 Pck. Vanillezucker | 1 | pack | Vanillezucker
        1 Dose Tomaten | 1 | can | Tomaten
        1 Dose/n Kidneybohnen | 1 | can | Kidneybohnen
        1 kleine Dose Mais | 1 | can | Mais
        1 Zwiebel(n) | 1 | - | Zwiebel
        2 Zwiebeln, fein gewürfelt | 2 | - | Zwiebeln, fein gewürfelt
        500 g Mehl Type 405 | 500 | g | Mehl Type 405
        200 g Sahne (30 % Fett) | 200 | g | Sahne (30 % Fett)
        150 g + 50 g Butter | 200 | g | Butter
        1 kg 200 g Mehl | 1.2 | kg | Mehl
        1 EL + 1 TL Speisestärke | 1.333 | tbsp | Speisestärke
        1 Zwiebel (ca. 100 g) | 1 | - | Zwiebel (ca. 100 g)
        2 x 200 g Steak | 400 | g | Steak
        1 gr. Zwiebel | 1 | - | gr. Zwiebel
        3 Viertel Liter Brühe | 0.75 | l | Brühe
        1 Stück Ingwer (2 cm) | 1 | piece | Ingwer (2 cm)
        4 Lachsfilets à 150 g | 4 | - | Lachsfilets à 150 g
        Saft von 2 Zitronen | 2 | - | Zitronen
        Saft einer halben Zitrone | 0.5 | - | Zitrone
        Abrieb von 1 Orange | 1 | - | Orange
        2 cups flour | 2 | cup | flour
        1 ½ cups milk | 1.5 | cup | milk
        1-1/2 cups sugar | 1.5 | cup | sugar
        1-1 1/2 cups water | 1-1.5 | cup | water
        3/4 cup brown sugar | 0.75 | cup | brown sugar
        1 1⁄2 tsp salt | 1.5 | tsp | salt
        2 to 3 tablespoons olive oil | 2-3 | tbsp | olive oil
        1 or 2 garlic cloves | 1-2 | - | garlic cloves
        about 2 cups milk | 2 | cup | milk
        approx. 500 g potatoes | 500 | g | potatoes
        around 3 tbsp yoghurt | 3 | tbsp | yoghurt
        roughly 1 lb ground beef | 1 | lb | ground beef
        1 lb 2 oz beef | 1.125 | lb | beef
        1 cup plus 2 tbsp flour | 1.125 | cup | flour
        8 oz. cream cheese | 8 | oz | cream cheese
        12 fl oz stock | 12 | floz | stock
        1 stick butter | 4 | oz | butter
        2 sticks unsalted butter | 8 | oz | unsalted butter
        1 quart chicken stock | 4 | cup | chicken stock
        1 pint heavy cream | 2 | cup | heavy cream
        a pinch of salt | 1 | pinch | salt
        half an onion | 0.5 | - | onion
        half a cup of sugar | 0.5 | cup | sugar
        a quarter cup of oil | 0.25 | cup | oil
        one onion, chopped | 1 | - | onion, chopped
        two eggs | 2 | - | eggs
        a dozen eggs, beaten | 12 | - | eggs, beaten
        1 (14 oz) can chopped tomatoes | 1 | can | chopped tomatoes
        1 14-oz can coconut milk | 1 | can | coconut milk
        2 (15-ounce) cans black beans | 2 | can | black beans
        2 x 400 g tins tomatoes | 2 | can | tomatoes
        2 400 g cans tomatoes | 2 | can | tomatoes
        a 400 g tin of chickpeas | 1 | can | chickpeas
        2 cups (480 ml) milk | 2 | cup | milk
        200 g (7 oz) dark chocolate | 200 | g | dark chocolate
        250 g/9 oz plain flour | 250 | g | plain flour
        1 heaped tsp cinnamon | 1 | tsp | cinnamon
        2 level tbsp cocoa powder | 2 | tbsp | cocoa powder
        juice of 1 lemon | 1 | - | lemon
        Juice of half a lemon | 0.5 | - | lemon
        zest and juice of 2 limes | 2 | - | limes
        flour, 500 g | 500 | g | flour
        eggs: 3 | 3 | - | eggs
        1 clove garlic | 1 | clove | garlic
        1 large egg | 1 | - | large egg
        3 slices bread | 3 | slice | bread
        200 g de farine | 200 | g | farine
        1 500 g de farine | 1500 | g | farine
        1 000 à 1 200 g de bœuf | 1000-1200 | g | bœuf
        environ 200 g de sucre | 200 | g | sucre
        env. 3 pommes | 3 | - | pommes
        1/2 citron | 0.5 | - | citron
        un demi-citron | 0.5 | - | citron
        une pincée de sel | 1 | pinch | sel
        un quart de litre de lait | 0.25 | l | lait
        2 c. à s. d’huile d’olive | 2 | tbsp | huile d’olive
        1 c. à soupe de miel | 1 | tbsp | miel
        2 cuillères à café de levure | 2 | tsp | levure
        2 cuillères à soupe bombées de sucre | 2 | tbsp | sucre
        2 à 3 gousses d’ail | 2-3 | clove | ail
        25 cl de crème | 25 | cl | crème
        1 boîte de tomates | 1 | can | tomates
        2 boîtes de tomates (400 g) | 2 | can | tomates
        1 sachet de levure chimique | 1 | pack | levure chimique
        jus d’un citron | 1 | - | citron
        jus de 2 citrons | 2 | - | citrons
        le zeste d’un citron | 1 | - | citron
        œufs : 3 | 3 | - | œufs
        farine 250 g | 250 | g | farine
        deux oignons | 2 | - | oignons
        1 tasse de riz | 1 | cup | riz
        1 botte de radis | 1 | bunch | radis
        1,5 dl de lait | 1.5 | dl | lait
        12 g de sel | 12 | g | sel
        200 g de harina | 200 | g | harina
        aprox. 300 g de arroz | 300 | g | arroz
        unos 200 g de queso | 200 | g | queso
        medio limón | 0.5 | - | limón
        media cebolla | 0.5 | - | cebolla
        2 cucharadas de aceite | 2 | tbsp | aceite
        2 cucharadas colmadas de azúcar | 2 | tbsp | azúcar
        1 cdta de sal | 1 | tsp | sal
        1 cucharadita de comino | 1 | tsp | comino
        1 1/2 tazas de leche | 1.5 | cup | leche
        de 2 a 3 tomates | 2-3 | - | tomates
        2 a 3 tomates | 2-3 | - | tomates
        2 o 3 ajos | 2-3 | - | ajos
        1 lata de atún | 1 | can | atún
        1 lata de tomate (400 g) | 1 | can | tomate
        3 dientes de ajo | 3 | clove | ajo
        una pizca de sal | 1 | pinch | sal
        zumo de 1 limón | 1 | - | limón
        zumo de medio limón | 0.5 | - | limón
        huevos: 4 | 4 | - | huevos
        arroz 300 g | 300 | g | arroz
        un cuarto de litro de leche | 0.25 | l | leche
        1 manojo de perejil | 1 | bunch | perejil
        dos huevos | 2 | - | huevos
        1 sobre de levadura | 1 | pack | levadura
        1.200 ml de caldo | 1200 | ml | caldo
        320 g di spaghetti | 320 | g | spaghetti
        Spaghetti 320 g | 320 | g | Spaghetti
        Uova 4 | 4 | - | Uova
        Farina 00 250 g | 250 | g | Farina 00
        Farina: 250 g | 250 | g | Farina
        Burro 100 g | 100 | g | Burro
        Guanciale 150 g | 150 | g | Guanciale
        Pecorino romano 50 g | 50 | g | Pecorino romano
        Olio extravergine d’oliva 2 cucchiai | 2 | tbsp | Olio extravergine d’oliva
        Sale 1 pizzico | 1 | pinch | Sale
        Aglio 1 spicchio | 1 | clove | Aglio
        Latte intero 500 ml | 500 | ml | Latte intero
        circa 200 g di zucchero | 200 | g | zucchero
        mezzo limone | 0.5 | - | limone
        mezza cipolla | 0.5 | - | cipolla
        una cipolla | 1 | - | cipolla
        due uova | 2 | - | uova
        2 cucchiai di olio | 2 | tbsp | olio
        1 cucchiaino raso di sale | 1 | tsp | sale
        1 bustina di lievito | 1 | pack | lievito
        succo di 1 limone | 1 | - | limone
        succo di mezzo limone | 0.5 | - | limone
        1 barattolo di ceci (400 g) | 1 | jar | ceci
        3-4 foglie di basilico | 3-4 | - | foglie di basilico
        un etto di prosciutto | 100 | g | prosciutto
        1 mazzetto di prezzemolo | 1 | bunch | prezzemolo
        1/2 bicchiere di vino bianco | 0.5 | - | bicchiere di vino bianco
        200 g de açúcar | 200 | g | açúcar
        cerca de 300 g de arroz | 300 | g | arroz
        2 colheres de sopa de azeite | 2 | tbsp | azeite
        2 colheres (sopa) de manteiga | 2 | tbsp | manteiga
        1 colher de chá de sal | 1 | tsp | sal
        1 colher (chá) de fermento | 1 | tsp | fermento
        1 xícara (chá) de leite | 1 | cup | leite
        1 1/2 xícara de farinha | 1.5 | cup | farinha
        meia cebola | 0.5 | - | cebola
        meio limão | 0.5 | - | limão
        1 lata de leite condensado (395 g) | 1 | can | leite condensado
        2 dentes de alho | 2 | clove | alho
        uma pitada de sal | 1 | pinch | sal
        sumo de 1 limão | 1 | - | limão
        suco de 2 limões | 2 | - | limões
        dois ovos | 2 | - | ovos
        ovos: 3 | 3 | - | ovos
        farinha 500 g | 500 | g | farinha
        1 pacote de natas | 1 | pack | natas
        2 a 3 batatas | 2-3 | - | batatas
        1 molho de coentros | 1 | - | molho de coentros
        200 g bloem | 200 | g | bloem
        ongeveer 200 g suiker | 200 | g | suiker
        ca. 3 dl melk | 3 | dl | melk
        1 el olijfolie | 1 | tbsp | olijfolie
        1 afgestreken tl zout | 1 | tsp | zout
        2 eetlepels boter | 2 | tbsp | boter
        1 theelepel kaneel | 1 | tsp | kaneel
        een halve ui | 0.5 | - | ui
        halve citroen | 0.5 | - | citroen
        twee eieren | 2 | - | eieren
        2 tot 3 teentjes knoflook | 2-3 | clove | knoflook
        1 blik tomaten | 1 | can | tomaten
        2 blikken tomaten à 400 g | 2 | can | tomaten
        1 blikje tonijn (160 g) | 1 | can | tonijn
        sap van 1 citroen | 1 | - | citroen
        sap van een halve citroen | 0.5 | - | citroen
        een snufje zout | 1 | pinch | zout
        eieren: 4 | 4 | - | eieren
        bloem 300 g | 300 | g | bloem
        anderhalve liter water | 1.5 | l | water
        1 bosje peterselie | 1 | bunch | peterselie
        3 plakjes ham | 3 | slice | ham
        1 zakje gist | 1 | pack | gist
        4 aardappelen | 4 | - | aardappelen
        200 g mąki | 200 | g | mąki
        ok. 300 g ryżu | 300 | g | ryżu
        około 200 ml mleka | 200 | ml | mleka
        1 szklanka mleka | 1 | cup | mleka
        pół szklanki cukru | 0.5 | cup | cukru
        półtorej szklanki mąki | 1.5 | cup | mąki
        pół cebuli | 0.5 | - | cebuli
        2 łyżki oliwy | 2 | tbsp | oliwy
        1 płaska łyżeczka soli | 1 | tsp | soli
        1 czubata łyżka mąki | 1 | tbsp | mąki
        2-3 ząbki czosnku | 2-3 | clove | czosnku
        2 do 3 marchewek | 2-3 | - | marchewek
        1 puszka pomidorów | 1 | can | pomidorów
        1 puszka pomidorów (400 g) | 1 | can | pomidorów
        szczypta soli | - | - | szczypta soli
        dwa jajka | 2 | - | jajka
        trzy marchewki | 3 | - | marchewki
        sok z 1 cytryny | 1 | - | cytryny
        sok z połowy cytryny | 0.5 | - | cytryny
        jajka: 3 | 3 | - | jajka
        mąka 500 g | 500 | g | mąka
        10 dag masła | 100 | g | masła
        1 pęczek koperku | 1 | bunch | koperku
        1,5 kg ziemniaków | 1.5 | kg | ziemniaków
        1 000 g ziemniaków | 1000 | g | ziemniaków
        """

    /// Zeilen, deren Menge nicht eindeutig ist: Sie dürfen nie still als sicher gelten.
    static let unsicher = """
        1OO g Mehl
        l00 g Mehl
        5O g Zucker
        1O Eier
        2OO ml Milch
        I00 g Butter
        1|2 l Wasser
        O,5 l Milch
        10/12 Garnelen
        5/4 Tassen Reis
        1/0 TL Salz
        0 g Mehl
        1-2-3 Eier
        5-3 Eier
        2 EL Öl + 1 EL für die Form
        4 EL Zucker und 2 EL Honig
        1 EL Butter oder 2 EL Öl
        250 g Butter, davon 50 g geschmolzen
        100 g Zucker plus 2 EL zum Bestreuen
        3 Eier und 2 Eigelb
        1 TL Salz, 1/2 TL Pfeffer
        2 Zwiebeln oder 3 Schalotten
        300 g Mehl und etwas mehr (2 EL)und 1 Ei
        200 g Mehl 100 g Zucker
        Mehl Type 405
        Mehl 405
        Mehl Type 550 oder 1050
        Milch 3,5 %
        Eier Größe 3
        Zitrone (Saft von 1/2)
        Salz (2 Prisen) und Pfeffer
        Für die Soße 200 ml Sahne
        Sahne 200 ml geschlagen
        Käse 45 % Fett
        Ofen auf 180 Grad
        Backpapier 26 cm
        Vitamin B12
        250 g
        3 EL
        500 ml
        1 Dose
        etwas Salz
        etwas Feta nach Geschmack
        ein paar Zweige Thymian
        einige Blätter Basilikum
        ein wenig Zucker
        ein bisschen Öl
        Pfeffer nach Geschmack
        2 cups flour + 1 tbsp for dusting
        1 tbsp butter or 2 tbsp oil
        2 tbsp sugar and 1 tsp salt
        3 eggs plus 1 yolk
        1 cup milk, 2 tbsp reserved
        1 onion or 2 shallots
        flour 500 g sifted
        cans of 400 g tomatoes and 2 onions
        size 3 eggs
        oven at 350
        some parsley
        a few sprigs of thyme
        a little oil
        salt to taste
        pepper as needed
        some 200 g flour
        1O0 g sugar
        2½½ cups milk
        1/2/3 cup sugar
        3/2 cups milk
        2O0 ml cream
        7up
        2 c. à s. d’huile + 1 c. à s. pour le moule
        3 œufs et 2 jaunes
        2 c. à s. de sucre et 1 c. à c. de sel
        1 oignon ou 2 échalotes
        200 g de beurre dont 50 g fondu
        1 c. à s. de beurre ou 2 c. à s. d’huile
        farine T55
        un peu de sel
        quelques feuilles de basilic
        sel au goût
        sucre à volonté
        lait 3 % écrémé
        four à 180
        1OO g de farine
        2O cl de crème
        farine 200 g tamisée
        crème 30 % entière
        250 g
        2 cl
        50 g de sucre 20 g de sel
        1 jaune et 2 blancs
        10/20 olives
        2 c. à s.
        100 g de sucre plus 2 c. à s. pour saupoudrer
        lait (1/2 l) ou 1 yaourt
        2 cucharadas de aceite y 1 cucharada de vinagre
        1 cebolla o 2 chalotas
        3 huevos y 2 yemas
        200 g de azúcar + 2 cucharadas para espolvorear
        1 cucharada de mantequilla o 2 cucharadas de aceite
        sal al gusto
        un poco de sal
        algunas hojas de menta
        algunos dientes de ajo
        1OO g de harina
        5O ml de leche
        harina 200 g tamizada
        leche 3 % entera
        horno a 180
        250 g de mantequilla, 50 g derretida
        2 cdas
        400 g
        250 ml
        1/0 taza de arroz
        huevos talla 3
        10/12 gambas
        1 limón y 1/2 naranja
        2 cucchiai di olio e 1 cucchiaio di aceto
        1 cipolla o 2 scalogni
        3 uova e 2 tuorli
        200 g di zucchero + 2 cucchiai per la teglia
        Farina 00
        4/5 cucchiai di olio
        6/8 pomodorini
        2 tazas y tres de harina
        1 vaso y medio de agua
        1 Dose und eine halbe Zwiebel
        8/10 olive nere
        Farina tipo 1
        Latte 3 % intero
        sale q.b.
        olio qb
        un po' di sale
        un poco di burro
        1OO g di farina
        2O0 ml di latte
        forno a 180
        250 g di burro, 50 g fuso
        3 cucchiai
        200 ml
        1 cucchiaio di burro o 2 cucchiai di olio
        farina 200 g setacciata
        uova taglia 3
        10/12 gamberi
        1/0 tazza di riso
        1 limone e 1/2 arancia
        2 colheres de sopa de azeite e 1 colher de sopa de vinagre
        1 cebola ou 2 chalotas
        3 ovos e 2 gemas
        200 g de açúcar + 2 colheres de sopa para polvilhar
        sal a gosto
        um pouco de sal
        1OO g de farinha
        5O ml de leite
        farinha 200 g peneirada
        leite 3 % gordo
        forno a 180
        250 g de manteiga, 50 g derretida
        2 colheres de sopa
        300 g
        1 colher de sopa de manteiga ou 2 colheres de sopa de óleo
        farinha tipo 55
        ovos tamanho 3
        10/12 camarões
        1/0 xícara de arroz
        1 limão e 1/2 laranja
        2 el olie en 1 el azijn
        1 ui of 2 sjalotten
        3 eieren en 2 dooiers
        200 g suiker + 2 el om te bestrooien
        zout naar smaak
        een beetje zout
        enkele blaadjes munt
        1OO g bloem
        5O ml melk
        bloem 200 g gezeefd
        melk 3 % vol
        oven op 180
        250 g boter, 50 g gesmolten
        2 el
        400 g
        1 el boter of 2 el olie
        eieren maat 3
        10/12 garnalen
        1/0 kopje rijst
        1 citroen en 1/2 sinaasappel
        2 łyżki oliwy i 1 łyżka octu
        1 cebula lub 2 szalotki
        3 jajka i 2 żółtka
        200 g cukru + 2 łyżki do posypania
        sól do smaku
        trochę soli
        kilka listków bazylii
        1OO g mąki
        5O ml mleka
        mąka 200 g przesiana
        mleko 3 % tłuste
        piekarnik 180
        250 g masła, 50 g roztopionego
        2 łyżki
        300 g
        1 łyżka masła lub 2 łyżki oleju
        mąka typ 450
        jajka rozmiar 3
        10/12 krewetek
        1/0 szklanki ryżu
        1 cytryna i 1/2 pomarańczy
        """

    static func rows(_ text: String) -> [String] {
        text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// Alle Zeilen, bei denen Menge, Einheit oder Name nicht stimmen.
    static func wrongReads() -> [String] {
        rows(gelesen).compactMap { row in
            let part = row.components(separatedBy: " | ")
            guard part.count == 4 else { return "Zeile falsch geschrieben: " + row }
            let line = IngredientParser.parse(part[0])
            let bounds = part[1] == "-" ? [] : part[1].split(separator: "-").compactMap { Double($0) }
            let upper = bounds.last, lower = bounds.count == 2 ? bounds.first : nil
            func same(_ a: Double?, _ b: Double?) -> Bool { a == nil ? b == nil : b.map { abs($0 - a!) < 0.001 } ?? false }
            let ok = same(line.quantity, upper) && same(line.lower, lower) && (line.unit?.rawValue ?? "-") == part[2] && line.name == part[3]
            return ok ? nil : "\(row)  →  \(line.lower.map { "\($0)-" } ?? "")\(line.quantity.map { "\($0)" } ?? "-") | \(line.unit?.rawValue ?? "-") | \(line.name)"
        }
    }

    func testEveryLineIsReadRight() {
        XCTAssertGreaterThanOrEqual(Self.rows(Self.gelesen).count, 200)
        XCTAssertEqual(Self.wrongReads(), [])
    }

    func testUnclearLinesAreNeverSure() {
        XCTAssertGreaterThanOrEqual(Set(Self.rows(Self.unsicher)).count, 200)
        XCTAssertEqual(Self.rows(Self.unsicher).filter { IngredientParser.parse($0).confident }, [])
    }

    /// Keine unsichere Zeile verliert ihren Wortlaut, auch nicht umgerechnet.
    func testUnclearLinesKeepTheirWords() {
        let wrong = Self.rows(Self.unsicher).filter { IngredientFormat.full(IngredientParser.parse($0).scaled(by: 2)) != $0 }
        XCTAssertEqual(wrong, [])
    }

    /// Zweimal so viele Personen: überall genau das Doppelte, auch bei Spannen.
    func testEveryLineDoubles() {
        for row in Self.rows(Self.gelesen) {
            let line = IngredientParser.parse(row.components(separatedBy: " | ")[0])
            let twice = line.scaled(by: 2)
            XCTAssertEqual(twice.quantity, line.quantity.map { $0 * 2 }, row)
            XCTAssertEqual(twice.lower, line.lower.map { $0 * 2 }, row)
        }
    }

    /// Enthält eine Zeile eine Ziffer und wurde keine Menge gelesen, wird nachgefragt.
    func testDigitWithoutAmountIsNeverSure() {
        for row in Self.rows(Self.gelesen).map({ $0.components(separatedBy: " | ")[0] }) + Self.rows(Self.unsicher) {
            let line = IngredientParser.parse(row)
            if line.quantity == nil, NumberReader.hasNumber(row) { XCTAssertFalse(line.confident, row) }
        }
    }

    func testAboutStaysVisible() {
        XCTAssertEqual(IngredientFormat.full(IngredientParser.parse("ca. 500 g Kartoffeln").scaled(by: 2)), "ca. 1000 g Kartoffeln")
        XCTAssertTrue(IngredientFormat.full(IngredientParser.parse("about 2 eggs")).hasPrefix("about 2 "))
    }

    func testRangeStaysARange() {
        let line = IngredientParser.parse("2–3 Knoblauchzehen")
        XCTAssertEqual(IngredientFormat.full(line), "2–3 Knoblauchzehen")
        XCTAssertEqual(IngredientFormat.full(line.scaled(by: 2)), "4–6 Knoblauchzehen")
        let us = UnitSystem.convert(IngredientParser.parse("500–1000 g Mehl"), to: .us)
        XCTAssertEqual(us.lower ?? 0, 1.102, accuracy: 0.01)
        XCTAssertEqual(us.quantity ?? 0, 2.205, accuracy: 0.01)
    }

    // MARK: Zeiten

    /// Text | Sekunden
    static let zeiten = """
        1/2 Stunde ruhen lassen | 1800
        1 1/2 Stunden backen | 5400
        3/4 Std. garen | 2700
        ½ Std. | 1800
        1½ Stunden | 5400
        1,5 Stunden | 5400
        1 1⁄2 Stunden | 5400
        eine halbe Stunde kühlen | 1800
        anderthalb Stunden schmoren | 5400
        eineinhalb Stunden schmoren | 5400
        zweieinhalb Stunden | 9000
        eine Viertelstunde ziehen lassen | 900
        eine Dreiviertelstunde | 2700
        1:30 Stunden | 5400
        0:45 Std. | 2700
        36 Stunden marinieren | 129600
        zehn Minuten | 600
        1 Std. und 15 Min. | 4500
        20–25 Minuten | 1200
        30 Sek. | 30
        Bake 1 1/2 hours | 5400
        1/2 hour | 1800
        3/4 hour | 2700
        half an hour | 1800
        an hour and a half | 5400
        one and a half hours | 5400
        a quarter of an hour | 900
        twenty-five minutes | 1500
        2 1/2 hrs | 9000
        1 hour 30 minutes | 5400
        1/2 heure au frais | 1800
        1 1/2 heures | 5400
        3/4 heure | 2700
        une demi-heure | 1800
        une heure et demie | 5400
        un quart d’heure | 900
        trois quarts d’heure | 2700
        cuire 1h30 | 5400
        1 h 30 | 5400
        1 h 30 min | 5400
        1/2 hora | 1800
        1 1/2 horas | 5400
        3/4 hora | 2700
        media hora | 1800
        una hora y media | 5400
        un cuarto de hora | 900
        veinte minutos | 1200
        1/2 ora | 1800
        1 1/2 ore | 5400
        3/4 ora | 2700
        mezz’ora | 1800
        mezza ora | 1800
        un’ora e mezza | 5400
        un quarto d’ora | 900
        tre quarti d’ora | 2700
        1/2 hora de forno | 1800
        meia hora | 1800
        uma hora e meia | 5400
        1 1/2 horas de forno | 5400
        1/2 uur | 1800
        1 1/2 uur | 5400
        3/4 uur | 2700
        een half uur | 1800
        een halfuur | 1800
        anderhalf uur | 5400
        een kwartier | 900
        drie kwartier | 2700
        1/2 godziny | 1800
        1 1/2 godziny | 5400
        3/4 godziny | 2700
        pół godziny | 1800
        półtorej godziny | 5400
        kwadrans | 900
        """

    func testEveryTimeIsReadRight() {
        for row in Self.rows(Self.zeiten) {
            let part = row.components(separatedBy: " | ")
            XCTAssertEqual(StepTimes.find(in: part[0]).map(\.seconds), [Int(part[1]) ?? 0], part[0])
        }
    }

    func testNoTimerWithoutADuration() {
        for text in ["Bei 200 Grad backen.", "a second bowl", "une seconde fois", "2 Eier", "um 12:30 h servieren", "7/8 von 9", "Den Herd auf Stufe 2 stellen"] {
            XCTAssertEqual(StepTimes.find(in: text), [], text)
        }
    }

    func testTotalTimeUsesTheSameReader() {
        XCTAssertEqual(RecipeReader.timeHint("Gesamtzeit: 1 1/2 Stunden")?.minutes, 90)
        XCTAssertEqual(RecipeReader.minutes("1/2 Stunde"), 30)
        XCTAssertEqual(RecipeReader.parseText("Brot\nZubereitungszeit: 3/4 Std.\n500 g Mehl\n10 g Salz").minutes, 45)
    }
}

/// Zusammenzählen auf der Einkaufsliste: Gleiches gehört zusammen, Unterschiedliches nie.
final class ZusatzTests: XCTestCase {
    /// Zwei Zeilen, die dieselbe Ware meinen.
    static let gleich = """
        1 Zwiebel, fein gewürfelt | 2 Zwiebeln
        1 Zwiebel, in Ringe geschnitten | 2 Zwiebeln, gehackt
        200 g Tomaten, gewürfelt | 300 g Tomaten
        1 Tomate (reif) | 2 Tomaten
        100 g Butter, weich | 50 g Butter
        100 g Butter (zimmerwarm) | 50 g Butter, geschmolzen
        50 g Butter für die Form | 100 g Butter für die Form
        2 Eier (Größe M) | 3 Eier
        2 Eier, getrennt | 3 Eier, verquirlt
        60 g Parmesan, gerieben | 40 g Parmesan
        1 l Gemüsebrühe, heiß | 500 ml Gemüsebrühe
        2 Zitronen, Saft und Schale | 1 Zitrone
        Saft von 1 Zitrone | 2 Zitronen
        3 Knoblauchzehen | 2 Zehen Knoblauch
        2 Knoblauchzehen, gepresst | 1 Knoblauchzehe
        2 EL Petersilie, gehackt | 1 EL Petersilie
        500 g Kartoffeln, geschält und gewürfelt | 1 kg Kartoffeln
        200 g Mehl, gesiebt | 300 g Mehl
        2 EL Zucker (nach Geschmack) | 1 EL Zucker
        2 Dosen Tomaten (je 400 g) | 1 Dose Tomaten (400 g)
        1 Dose Mais | 2 Dosen Mais
        1 onion, finely diced | 2 onions
        2 garlic cloves, crushed | 1 garlic clove, minced
        100 g butter, softened | 50 g butter, melted
        1 lemon, juice and zest | 2 lemons
        juice of 1 lemon | 1 lemon
        60 g parmesan, freshly grated | 40 g parmesan
        2 eggs, beaten | 1 egg
        1 (14 oz) can tomatoes | 1 can tomatoes (14 oz)
        1 oignon, finement haché | 2 oignons
        60 g de parmesan, râpé | 40 g de parmesan
        50 g de beurre, fondu | 100 g de beurre
        jus d’un citron | 2 citrons
        1 cebolla, picada fina | 2 cebollas
        100 g de mantequilla, derretida | 50 g de mantequilla
        2 huevos, batidos | 1 huevos
        1 cipolla, tritata finemente | 2 cipolle
        60 g di parmigiano, grattugiato | 40 g di parmigiano
        100 g di burro, fuso | 50 g di burro
        1 cebola, picada finamente | 2 cebolas
        100 g de manteiga, derretida | 50 g de manteiga
        1 ui, fijngesnipperd | 2 uien
        60 g kaas, geraspt | 40 g kaas
        2 eieren, geklopt | 1 ei
        1 cebula, drobno posiekana | 2 cebule
        60 g parmezanu, startego | 40 g parmezanu
        100 g masła, roztopionego | 50 g masła
        """

    /// Zwei Zeilen, die nie zu einer Menge werden dürfen.
    static let verschieden = """
        200 g Mehl, glutenfrei | 300 g Mehl
        200 g Mehl (glutenfrei) | 300 g Mehl
        200 g Nudeln (glutenfrei) | 100 g Nudeln
        200 ml Milch, laktosefrei | 300 ml Milch
        200 ml Milch (laktosefrei) | 300 ml Milch
        200 ml Sahne, laktosefrei | 200 ml Sahne, vegan
        100 g Butter, vegan | 100 g Butter
        200 g Joghurt, zuckerfrei | 200 g Joghurt
        50 g Schokolade (ohne Nüsse) | 50 g Schokolade
        100 g Tomaten, getrocknet | 400 g Tomaten
        400 g Tomaten (Dose) | 400 g Tomaten
        100 g Mandeln, gehackt | 100 g Mandeln
        100 g Haselnüsse, gemahlen | 50 g Haselnüsse
        200 g Lachs, geräuchert | 300 g Lachs
        500 g Erbsen, tiefgekühlt | 200 g Erbsen
        1 TL Pfeffer, gemahlen | 1 TL Pfeffer
        500 ml Milch, 3,5 % Fett | 500 ml Milch, 1,5 % Fett
        500 g Mehl (Type 405) | 500 g Mehl (Type 1050)
        200 ml Sahne, Salz, Pfeffer | 200 ml Sahne
        1 Dose Tomaten | 400 g Tomaten
        1 Dose Tomaten (400 g) | 1 Dose Tomaten (800 g)
        1 Dose Tomaten (400 g) | 1 Dose Tomaten
        1 Glas Rotkohl | 250 g Rotkohl
        1 Bund Petersilie | 2 EL Petersilie
        1 Tasse Milch | 200 ml Milch
        2 Eier, vegan | 2 Eier
        200 g flour, gluten-free | 300 g flour
        200 g flour (gluten free) | 300 g flour
        200 g flour (GF) | 300 g flour
        200 g flour, GF | 300 g flour
        200 g flour(GF) | 300 g flour
        200 g flour (g.f.) | 300 g flour
        200 g GF flour | 300 g flour
        200 ml milk (LF) | 300 ml milk
        100 g butter (DF) | 100 g butter
        200 ml milk, lactose-free | 300 ml milk
        100 g butter, vegan | 100 g butter
        100 g tomatoes, sun-dried | 400 g tomatoes
        100 g almonds, chopped | 100 g almonds
        1 can tomatoes | 400 g tomatoes
        200 g salmon, smoked | 300 g salmon
        200 g de farine, sans gluten | 300 g de farine
        200 ml de lait, sans lactose | 300 ml de lait
        100 g de tomates, séchées | 400 g de tomates
        1 boîte de tomates | 400 g de tomates
        200 g de harina, sin gluten | 300 g de harina
        200 ml de leche, sin lactosa | 300 ml de leche
        1 lata de tomate | 400 g de tomate
        200 g di farina, senza glutine | 300 g di farina
        200 ml di latte, senza lattosio | 300 ml di latte
        1 barattolo di ceci | 400 g di ceci
        200 g de farinha, sem glúten | 300 g de farinha
        200 ml de leite, sem lactose | 300 ml de leite
        200 g bloem, glutenvrij | 300 g bloem
        200 ml melk, lactosevrij | 300 ml melk
        1 blik tomaten | 400 g tomaten
        200 g mąki, bezglutenowej | 300 g mąki
        200 ml mleka, bez laktozy | 300 ml mleka
        1 puszka pomidorów | 400 g pomidorów
        """

    private func merged(_ row: String) -> [ShoppingLine] {
        ShoppingMerger.merge(row.components(separatedBy: " | ").enumerated().map { .init(line: IngredientParser.parse($0.element), recipe: "R\($0.offset)") })
    }

    func testSameThingIsAddedUp() {
        for row in ZeilenTests.rows(Self.gleich) { XCTAssertEqual(merged(row).count, 1, row) }
    }

    func testDifferentThingsStayApart() {
        for row in ZeilenTests.rows(Self.verschieden) {
            let lines = merged(row)
            XCTAssertEqual(lines.count, 2, row)
            XCTAssertTrue(lines.allSatisfy { $0.recipes.count == 1 }, row)
        }
    }

    /// Kein Zusatz geht auf der Liste verloren: Er steht im Namen oder darunter.
    func testAdditionStaysVisible() {
        for (text, addition) in [("200 g Mehl, glutenfrei", "glutenfrei"), ("200 g Nudeln (glutenfrei)", "glutenfrei"), ("200 ml Milch, laktosefrei", "laktosefrei"),
                                 ("1 Zwiebel, fein gehackt", "fein gehackt"), ("200 g Tomaten, getrocknet", "getrocknet"), ("200 ml Sahne, Salz, Pfeffer", "Pfeffer"),
                                 ("100 g butter, vegan", "vegan")] {
            let line = merged(text)[0]
            XCTAssertTrue((line.name + " " + (line.note ?? "")).contains(addition), text)
        }
    }

    func testShortDietWordsAreOneGood() {
        XCTAssertEqual(IngredientParser.key(for: "flour (GF)"), IngredientParser.key(for: "flour, g.f."))
        XCTAssertNotEqual(IngredientParser.key(for: "flour (GF)"), IngredientParser.key(for: "flour"))
        XCTAssertEqual(IngredientParser.key(for: "Zwiebel(n)"), IngredientParser.key(for: "Zwiebel"), "nur eine Endung")
    }

    func testStapleHidesOnlyItself() {
        XCTAssertNotEqual(IngredientParser.key(for: "Mehl"), IngredientParser.key(for: "Mehl, glutenfrei"))
        XCTAssertEqual(IngredientParser.key(for: "Salz"), IngredientParser.key(for: "Salz (nach Geschmack)"))
    }

    // MARK: Gebinde

    func testCanStaysACanOnTheList() {
        let lines = merged("1 Dose Tomaten (400 g) | 400 g Tomaten")
        let can = lines.first { $0.unit == .can }
        XCTAssertEqual(can?.quantity, 1)
        XCTAssertEqual(can?.size, PackSize(value: 400, unit: .g))
        XCTAssertEqual(can?.aisle, .pantry)
        XCTAssertEqual(lines.first { $0.unit == .g }?.quantity, 400)
        let two = merged("2 Dosen à 400 g Tomaten | 1 Dose Tomaten (400 g)")[0]
        XCTAssertEqual(two.quantity, 3)
        XCTAssertTrue(ShoppingMerger.formatted(two).contains("je 400 g"))
    }

    /// Was auf der Liste steht, wird wieder genauso gelesen (Bild im Laden).
    func testListTextReadsBack() {
        for text in ["2 Dosen Tomaten (400 g)", "2–3 Zehen Knoblauch", "ca. 500 g Kartoffeln"] {
            let line = merged(text)[0]
            let again = IngredientParser.parse(ShoppingMerger.formatted(line))
            XCTAssertEqual(again.quantity, line.quantity, text)
            XCTAssertEqual(again.lower, line.lower, text)
            XCTAssertEqual(again.size, line.size, text)
        }
    }

    // MARK: Spannen und Löffel

    func testRangeAddsUpAsRange() {
        let line = merged("2–3 Zwiebeln | 1 Zwiebel")[0]
        XCTAssertEqual(line.lower, 3)
        XCTAssertEqual(line.quantity, 4)
        XCTAssertTrue(ShoppingMerger.formatted(line).hasPrefix("3–4 "))
        XCTAssertEqual(line.parts, [ShoppingPart(recipe: "R0", quantity: 3, lower: 2), ShoppingPart(recipe: "R1", quantity: 1)])
        // Die ganze Spanne ist besorgt, wenn der obere Wert besorgt ist; ein Rest bleibt offen.
        let done = ShoppingProgress.rows([line], checks: [.init(key: line.id, quantity: 4, unit: nil)])[0]
        XCTAssertEqual(done.state, .checked)
        let rest = ShoppingProgress.rows([line], checks: [.init(key: line.id, quantity: 3, unit: nil)])[0]
        XCTAssertEqual(rest.line.quantity, 1)
        XCTAssertNil(rest.line.lower)
    }

    func testSpoonsStaySpoons() {
        let line = merged("1 EL Salz | 1 TL Salz")[0]
        XCTAssertEqual(line.unit, .tsp)
        XCTAssertEqual(line.quantity ?? 0, 4, accuracy: 0.001)
        let more = merged("1 EL Öl | 3 TL Öl")[0]
        XCTAssertEqual(more.unit, .tbsp)
        XCTAssertEqual(more.quantity ?? 0, 2, accuracy: 0.001)
    }

    func testLocalCupIsNotConverted() {
        let cup = UnitSystem.convert(IngredientParser.parse("1 Tasse Mehl"), to: .metric)
        XCTAssertEqual(cup.unit, .cup)
        XCTAssertEqual(cup.quantity, 1)
        // Angaben in beiden Maßen gelten wie geschrieben.
        let milk = UnitSystem.convert(IngredientParser.parse("2 cups (480 ml) milk"), to: .metric)
        XCTAssertEqual(milk.quantity, 480)
        XCTAssertEqual(milk.unit, .ml)
    }

    func testUSAmountsFitAMeasuringCup() {
        XCTAssertEqual(UnitSystem.convert(IngredientParser.parse("2 l Wasser"), to: .us).quantity, 8.5)
        XCTAssertEqual(Quantity.format(0.125), "⅛")
        // Kleine Gewichte bleiben stehen, statt zu „0 oz“ zu werden.
        let tiny: [(String, MeasureUnit, Double)] = [("0,1 g Safran", .g, 0.1), ("2 g Hefe", .g, 2), ("200 mg Safran", .mg, 200)]
        for (text, unit, amount) in tiny {
            let small = UnitSystem.convert(IngredientParser.parse(text), to: .us)
            XCTAssertEqual(small.unit, unit, text)
            XCTAssertEqual(small.quantity ?? 0, amount, accuracy: 0.0001, text)
        }
        XCTAssertEqual(UnitSystem.convert(IngredientParser.parse("10 g Hefe"), to: .us).unit, .oz)
    }
}

/// Einlesen: Portionen, Titel, Überschriften, Spalten.
final class EinlesenTests: XCTestCase {
    func testOnlyRealServingsCount() {
        for text in ["1 Springform (26 cm)", "Springform 26 cm", "1 Kuchen", "1 Blech", "100 Plätzchen", "24 cookies", "1 loaf", "26", "0"] {
            if text == "26" { XCTAssertEqual(RecipeReader.servings(text), 26); continue }
            XCTAssertNil(RecipeReader.servings(text), text)
        }
        for (text, count) in [("4", 4), ("4 Portionen", 4), ("Für 6 Personen", 6), ("serves 4-6", 4), ("4 servings (8 tacos)", 4), ("vier Personen", 4), ("Pour 4 personnes", 4), ("12 porcji", 12)] {
            XCTAssertEqual(RecipeReader.servings(text), count, text)
        }
        XCTAssertEqual(RecipeReader.servings(6), 6)
    }

    func testUnknownYieldIsKeptForTheQuestion() {
        let html = """
        <script type="application/ld+json">{"@type":"Recipe","name":"Käsekuchen","recipeYield":"1 Springform (26 cm)",
        "recipeIngredient":["500 g Quark","4 Eier"],"recipeInstructions":[{"@type":"HowToSection","name":"Für den Boden","itemListElement":
        [{"@type":"HowToStep","text":"Mehl und Butter verkneten."},{"@type":"HowToStep","text":"In die Form drücken."}]}]}</script>
        """
        let d = RecipeReader.parseHTML(html, url: nil)
        XCTAssertEqual(d?.servingsKnown, false)
        XCTAssertEqual(d?.yieldText, "1 Springform (26 cm)")
        XCTAssertEqual(d?.steps, ["Für den Boden: Mehl und Butter verkneten.", "In die Form drücken."])
    }

    func testFirstIngredientIsNotTheTitle() {
        let d = RecipeReader.parseText("4 Eier\n200 g Mehl\n1 Prise Salz")
        XCTAssertEqual(d.ingredients, ["4 Eier", "200 g Mehl", "1 Prise Salz"])
        XCTAssertEqual(d.title, T("draft.untitled"))
        XCTAssertEqual(RecipeReader.parseText("3 Bohnen Eintopf\n\n200 g Bohnen").title, "3 Bohnen Eintopf")
    }

    func testYieldLineIsNoIngredient() {
        let d = RecipeReader.parseText("Muffins\nFür 12 Stück\nZutaten\n200 g Mehl\n2 Eier\nZubereitung\nAlles verrühren.")
        XCTAssertEqual(d.title, "Muffins")
        XCTAssertFalse(d.servingsKnown)
        XCTAssertEqual(d.yieldText, "Für 12 Stück")
        XCTAssertEqual(d.parsedIngredients.filter { !$0.isHeading }.map(\.name), ["Mehl", "Eier"])
    }

    func testSubheadsStay() {
        let d = RecipeReader.parseText("Torte\nZutaten\nFür den Teig:\n200 g Mehl\nFür die Creme\n300 g Quark\nZubereitung\nRühren.")
        XCTAssertEqual(d.ingredients, ["Für den Teig:", "200 g Mehl", "Für die Creme:", "300 g Quark"])
        XCTAssertEqual(d.parsedIngredients.map(\.isHeading), [true, false, true, false])
        XCTAssertNil(ReviewQuestion.make(for: d.parsedIngredients[0]))
    }

    func testColumnsComeTogether() {
        XCTAssertEqual(RecipeReader.joinColumns(["250 g", "Mehl", "3", "Eier"]), ["250 g Mehl", "3 Eier"])
        XCTAssertEqual(RecipeReader.joinColumns(["250 g", "3", "1 EL", "Mehl", "Eier", "Zucker"]), ["250 g Mehl", "3 Eier", "1 EL Zucker"])
        // Ungleich viele: nicht raten.
        XCTAssertEqual(RecipeReader.joinColumns(["250 g", "3", "Mehl"]), ["250 g", "3", "Mehl"])
        XCTAssertFalse(IngredientParser.parse("250 g").confident)
    }

    func testUnclearPhotoLinesAreMarked() {
        let d = RecipeReader.parseText("Brot\nZutaten\n500 g Mehl\n10 g Salz", wrapped: true, doubtful: ["500 g Mehl"])
        XCTAssertEqual(d.doubtful, ["500 g Mehl"])
    }
}

/// Timer je Schritt und Stelle.
final class TimerStelleTests: XCTestCase {
    private func item(_ recipe: UUID, _ time: StepTime, step: Int?, spot: Int?) -> CookTimers.Item {
        CookTimers.Item(label: time.text, recipeID: recipe, recipeTitle: "Risotto", servings: 2, end: nil, paused: time.seconds, total: time.seconds,
                        step: step, spot: spot)
    }

    func testSameTimeInTwoStepsMakesTwoTimers() {
        let id = UUID()
        let times = StepTimes.find(in: "10 Minuten kochen.")
        let first = item(id, times[0], step: 0, spot: 0)
        XCTAssertEqual(CookTimers.startable(times, step: 0, recipeID: id, items: [first]).count, 0)
        XCTAssertEqual(CookTimers.startable(times, step: 1, recipeID: id, items: [first]).count, 1)
        XCTAssertEqual(CookTimers.startable(times, step: 0, recipeID: UUID(), items: [first]).count, 1)
    }

    func testSameTimeTwiceInOneStep() {
        let id = UUID()
        let times = StepTimes.find(in: "10 Minuten kochen, wenden, nochmals 10 Minuten kochen.")
        XCTAssertEqual(times.count, 2)
        let left = CookTimers.startable(times, step: 0, recipeID: id, items: [item(id, times[0], step: 0, spot: 0)])
        XCTAssertEqual(left.map(\.spot), [1])
    }

    func testNotificationNamesTheStep() {
        let timer = item(UUID(), StepTime(seconds: 600, text: "10 Minuten"), step: 2, spot: 0)
        XCTAssertTrue(CookTimers.title(timer).contains(T("cook.timer.step", 3)))
        XCTAssertTrue(CookTimers.title(timer).contains("10 Minuten"))
    }

    /// Ein vor dem Update gestarteter Timer (ohne Schritt) bleibt lesbar und sperrt weiter seine Zeit.
    func testOldTimerStillReads() throws {
        let id = UUID()
        let json = """
        [{"id":"\(UUID().uuidString)","label":"10 Minuten","recipeID":"\(id.uuidString)","recipeTitle":"Risotto","servings":2,"paused":600,"total":600,"alerted":false}]
        """
        let old = try JSONDecoder().decode([CookTimers.Item].self, from: Data(json.utf8))
        XCTAssertNil(old[0].step)
        XCTAssertEqual(CookTimers.startable(StepTimes.find(in: "10 Minuten kochen"), step: 4, recipeID: id, items: old).count, 0)
    }
}

/// Gespeicherte Rezepte: Überschriften, unbekannte Portionen, Vorrat, Sicherung, Datenschutz-Datei.
@MainActor
final class SpeicherTests: XCTestCase {
    private func recipe(_ ingredients: [String], known: Bool = true, yield: Int = 2) -> SavedRecipe {
        var d = RecipeDraft()
        d.title = "Torte"
        d.servings = yield
        d.servingsKnown = known
        d.ingredients = ingredients
        d.steps = ["Mehl und Quark verrühren."]
        return SavedRecipe(draft: d)
    }

    func testUnknownServingsAreNotScaledInThePlan() {
        let unknown = recipe(["200 g Mehl"], known: false)
        XCTAssertEqual(unknown.plannedServings(household: 4), 2)
        XCTAssertFalse(unknown.draft.servingsKnown)
        XCTAssertEqual(recipe(["200 g Mehl"]).plannedServings(household: 4), 4)
        let entry = PlanEntry(day: .now, meal: .dinner, recipeID: unknown.id, servings: unknown.plannedServings(household: 4))
        XCTAssertEqual(ShoppingBuilder.lines(entries: [entry], recipes: [unknown], staples: []).first?.quantity, 200)
    }

    func testSubheadsAreNeverBought() {
        let cake = recipe(["Für den Teig:", "200 g Mehl", "Für die Creme:", "300 g Quark"])
        XCTAssertEqual(cake.parsedIngredients.map(\.name), ["Mehl", "Quark"])
        XCTAssertEqual(cake.zutaten.count, cake.parsedIngredients.count)
        let entry = PlanEntry(day: .now, meal: .dinner, recipeID: cake.id, servings: 2)
        XCTAssertEqual(Set(ShoppingBuilder.lines(entries: [entry], recipes: [cake], staples: []).map(\.name)), ["Mehl", "Quark"])
        XCTAssertTrue(RecipeText.text(cake, servings: 2, units: .metric).contains("Für den Teig:"))
    }

    func testStapleDoesNotHideAnotherProduct() {
        let bread = recipe(["200 g Mehl, glutenfrei", "10 g Salz"])
        let entry = PlanEntry(day: .now, meal: .dinner, recipeID: bread.id, servings: 2)
        let staples = Set([PantryStaple(name: "Mehl"), PantryStaple(name: "Salz")].map(\.currentKey))
        XCTAssertEqual(ShoppingBuilder.lines(entries: [entry], recipes: [bread], staples: staples).map(\.name), ["Mehl, glutenfrei"])
    }

    func testBackupKeepsEveryLine() throws {
        let one = recipe(["Für den Teig:", "1/2 TL Salz", "2 Dosen à 400 g Tomaten", "1OO g Zucker"])
        let two = recipe(["1 Zwiebel, fein gewürfelt"], known: false)
        let text = RecipeBackup.text([one, two])
        for line in one.ingredients + two.ingredients + one.steps { XCTAssertTrue(text.contains(line), line) }
        let url = try RecipeBackup.file([one, two])
        XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), text)
        try FileManager.default.removeItem(at: url)
    }

    func testPrivacyFileNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = Dictionary(uniqueKeysWithValues: types.map { ($0["NSPrivacyAccessedAPIType"] as? String ?? "", $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? []) })
        // 1C8F.1: Die Teilen-Erweiterung und die App teilen sich einen Speicher (App-Gruppe).
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
        XCTAssertEqual(reasons["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
    }

    /// Die Größe, die eine Antwort anfügt, wird in jeder Sprache wieder als Größe gelesen.
    func testEachIsReadInEveryLanguage() throws {
        for language in AppLanguage.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let each = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "amount.each", value: nil, table: nil)
            let line = IngredientParser.parse("2 Dosen Tomaten (" + each.replacingOccurrences(of: "%@", with: "400 g") + ")")
            XCTAssertEqual(line.size, PackSize(value: 400, unit: .g), language)
            XCTAssertEqual(line.name, "Tomaten", language)
        }
    }
}
