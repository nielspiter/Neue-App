"""Zweite Runde der Zutaten-Tabelle (Nachprüfung 27.12.2026, N8): häufige Zusatzstoffe und Zutaten in acht Sprachen.

Quelle für Name, Nummer und Stoff: Verordnung (EG) Nr. 1333/2008 Anhang II (Unionsliste) und Verordnung (EU) Nr. 231/2012
(Spezifikationen), dieselben Rechtsakte wie in docs/lexikon-kandidaten.md (Q1). Frei von offener Herkunft steht hier nur, was schon
nach seiner Stoffart nicht vom Tier kommt (Salze, Mineralien, Algen, Zellulose, Stärke, Süßstoffe, künstliche Farbstoffe).
Was je nach Herkunft verschieden ist, bleibt „unclear“ und nennt den Grund.
"""
LANGS = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

# Grund je Stoffart, in der Reihenfolge von LANGS.
WHY = {
 "dye": ["Farbstoff, chemisch hergestellt.", "Colour, made synthetically.", "Colorant, fabriqué chimiquement.", "Colorante, fabricado químicamente.", "Colorante, prodotto chimicamente.", "Corante, fabricado quimicamente.", "Kleurstof, chemisch gemaakt.", "Barwnik wytwarzany chemicznie."],
 "synth": ["Chemisch hergestellt, nicht aus Tieren.", "Made synthetically, not from animals.", "Fabriqué chimiquement, pas à partir d'animaux.", "Fabricado químicamente, no a partir de animales.", "Prodotto chimicamente, non da animali.", "Fabricado quimicamente, não a partir de animais.", "Chemisch gemaakt, niet uit dieren.", "Wytwarzany chemicznie, nie ze zwierząt."],
 "mineral": ["Mineralisches Salz oder Mineral.", "A mineral salt or mineral.", "Sel minéral ou minéral.", "Sal mineral o mineral.", "Sale minerale o minerale.", "Sal mineral ou mineral.", "Mineraal zout of mineraal.", "Sól mineralna lub minerał."],
 "plant": ["Wird aus Pflanzen gewonnen.", "Obtained from plants.", "Obtenu à partir de plantes.", "Se obtiene de plantas.", "Si ricava da piante.", "Obtém-se de plantas.", "Wordt uit planten gewonnen.", "Otrzymywany z roślin."],
 "algae": ["Verdickungsmittel aus Braunalgen.", "Thickener from brown seaweed.", "Épaississant tiré d'algues brunes.", "Espesante de algas pardas.", "Addensante da alghe brune.", "Espessante de algas castanhas.", "Verdikkingsmiddel uit bruinwieren.", "Substancja zagęszczająca z brunatnic."],
 "cellulose": ["Wird aus Zellulose hergestellt, der Faser von Pflanzen.", "Made from cellulose, the fibre of plants.", "Fabriqué à partir de cellulose, la fibre des plantes.", "Se fabrica con celulosa, la fibra de las plantas.", "Prodotto dalla cellulosa, la fibra delle piante.", "Fabricado a partir de celulose, a fibra das plantas.", "Gemaakt van cellulose, de vezel van planten.", "Wytwarzany z celulozy, włókna roślin."],
 "starch": ["Wird aus Stärke hergestellt, z. B. aus Mais oder Kartoffeln.", "Made from starch, e.g. maize or potato.", "Fabriqué à partir d'amidon, par ex. de maïs ou de pomme de terre.", "Se fabrica con almidón, p. ej. de maíz o patata.", "Prodotto dall'amido, ad es. di mais o patata.", "Fabricado a partir de amido, p. ex. de milho ou batata.", "Gemaakt van zetmeel, bijv. van mais of aardappel.", "Wytwarzany ze skrobi, np. kukurydzianej lub ziemniaczanej."],
 "sugar": ["Zuckeraustauschstoff aus Stärke oder Zucker.", "Sugar substitute made from starch or sugar.", "Substitut du sucre fabriqué à partir d'amidon ou de sucre.", "Sustituto del azúcar a partir de almidón o azúcar.", "Sostituto dello zucchero da amido o zucchero.", "Substituto do açúcar a partir de amido ou açúcar.", "Suikervervanger uit zetmeel of suiker.", "Zamiennik cukru ze skrobi lub cukru."],
 "ferment": ["Wird durch Gärung mit Bakterien oder Hefen aus Zucker gewonnen.", "Made by fermenting sugar with bacteria or yeast.", "Obtenu par fermentation du sucre avec des bactéries ou des levures.", "Se obtiene fermentando azúcar con bacterias o levaduras.", "Si ottiene per fermentazione dello zucchero con batteri o lieviti.", "Obtém-se por fermentação do açúcar com bactérias ou leveduras.", "Gemaakt door suiker te vergisten met bacteriën of gisten.", "Otrzymywany przez fermentację cukru z udziałem bakterii lub drożdży."],
 "lactate": ["Salz der Milchsäure. Der Name meint die Säure, nicht Milch.", "A salt of lactic acid. The name refers to the acid, not to milk.", "Sel de l'acide lactique. Le nom désigne l'acide, pas le lait.", "Sal del ácido láctico. El nombre se refiere al ácido, no a la leche.", "Sale dell'acido lattico. Il nome indica l'acido, non il latte.", "Sal do ácido láctico. O nome refere-se ao ácido, não ao leite.", "Zout van melkzuur. De naam slaat op het zuur, niet op melk.", "Sól kwasu mlekowego. Nazwa dotyczy kwasu, nie mleka."],
 "sulphite": ["Konservierungsstoff, chemisch hergestellt, oft in Trockenfrüchten und Wein.", "Preservative, made synthetically, often in dried fruit and wine.", "Conservateur fabriqué chimiquement, souvent dans les fruits secs et le vin.", "Conservante fabricado químicamente, frecuente en frutas secas y vino.", "Conservante prodotto chimicamente, spesso in frutta secca e vino.", "Conservante fabricado quimicamente, frequente em frutos secos e vinho.", "Conserveermiddel, chemisch gemaakt, vaak in gedroogd fruit en wijn.", "Konserwant wytwarzany chemicznie, często w suszonych owocach i winie."],
 "caramel": ["Brauner Farbstoff aus erhitztem Zucker.", "Brown colour made from heated sugar.", "Colorant brun obtenu en chauffant du sucre.", "Colorante marrón de azúcar calentado.", "Colorante bruno da zucchero riscaldato.", "Corante castanho de açúcar aquecido.", "Bruine kleurstof uit verhitte suiker.", "Brązowy barwnik z podgrzanego cukru."],
 # offen, mit Grund
 "phosphate": ["Meist aus Mineralien, kann aber auch aus Tierknochen stammen. Die Packung sagt es meist nicht.", "Mostly made from minerals, but can also come from animal bones. The pack usually does not say.", "Le plus souvent d'origine minérale, mais peut aussi provenir d'os d'animaux. L'emballage ne le précise généralement pas.", "Casi siempre de minerales, pero también puede proceder de huesos de animales. El envase no suele indicarlo.", "Per lo più da minerali, ma può venire anche da ossa di animali. La confezione di solito non lo dice.", "Quase sempre de minerais, mas também pode vir de ossos de animais. A embalagem normalmente não o diz.", "Meestal uit mineralen, maar kan ook uit dierlijke botten komen. De verpakking zegt het meestal niet.", "Zwykle z minerałów, ale może też pochodzić z kości zwierząt. Opakowanie zwykle tego nie podaje."],
 "enzyme": ["Enzym. Kann aus Magen oder Bauchspeicheldrüse von Schwein oder Rind kommen oder von Mikroorganismen. Die Packung sagt es meist nicht.", "Enzyme. Can come from the stomach or pancreas of pigs or cattle, or from microorganisms. The pack usually does not say.", "Enzyme. Peut provenir de l'estomac ou du pancréas de porc ou de bœuf, ou de micro-organismes. L'emballage ne le précise généralement pas.", "Enzima. Puede proceder del estómago o del páncreas de cerdo o vacuno, o de microorganismos. El envase no suele indicarlo.", "Enzima. Può venire dallo stomaco o dal pancreas di maiale o bovino, oppure da microrganismi. La confezione di solito non lo dice.", "Enzima. Pode vir do estômago ou do pâncreas de porco ou vaca, ou de microrganismos. A embalagem normalmente não o diz.", "Enzym. Kan uit de maag of alvleesklier van varken of rund komen, of van micro-organismen. De verpakking zegt het meestal niet.", "Enzym. Może pochodzić z żołądka lub trzustki świni albo bydła lub z mikroorganizmów. Opakowanie zwykle tego nie podaje."],
 "protein": ["Zerlegtes Eiweiß. Es kann aus Soja, Weizen, Milch oder Fleisch stammen.", "Broken-down protein. It can come from soy, wheat, milk or meat.", "Protéine décomposée. Elle peut provenir de soja, de blé, de lait ou de viande.", "Proteína descompuesta. Puede proceder de soja, trigo, leche o carne.", "Proteina scomposta. Può venire da soia, frumento, latte o carne.", "Proteína decomposta. Pode vir de soja, trigo, leite ou carne.", "Afgebroken eiwit. Het kan uit soja, tarwe, melk of vlees komen.", "Rozłożone białko. Może pochodzić z soi, pszenicy, mleka lub mięsa."],
 "nisin": ["Wird von Bakterien gebildet, oft auf einem Nährboden mit Milch.", "Formed by bacteria, often on a growth medium with milk.", "Produite par des bactéries, souvent sur un milieu contenant du lait.", "La producen bacterias, a menudo en un medio con leche.", "Prodotta da batteri, spesso su un terreno con latte.", "Produzida por bactérias, muitas vezes num meio com leite.", "Wordt door bacteriën gevormd, vaak op een voedingsbodem met melk.", "Wytwarzana przez bakterie, często na pożywce z mlekiem."],
 "blood": ["Tierisches Blut oder Teile davon. Für halal und koscher ist Blut von jedem Tier ausgeschlossen.", "Animal blood or parts of it. For halal and kosher, blood from any animal is ruled out.", "Sang animal ou ses composants. Pour le halal et le casher, le sang de tout animal est exclu.", "Sangre animal o partes de ella. Para halal y kosher queda excluida la sangre de cualquier animal.", "Sangue animale o sue parti. Per halal e kosher il sangue di qualsiasi animale è escluso.", "Sangue animal ou partes dele. Para halal e kosher, o sangue de qualquer animal está excluído.", "Dierlijk bloed of delen ervan. Voor halal en koosjer is bloed van elk dier uitgesloten.", "Krew zwierzęca lub jej składniki. Dla halal i koszeru krew każdego zwierzęcia jest wykluczona."],
 "offal": ["Organe vom Tier, z. B. Leber. Tierart und Schlachtung stehen nicht immer dabei.", "Animal organs, e.g. liver. The species and slaughter are not always stated.", "Organes d'animaux, par ex. le foie. L'espèce et l'abattage ne sont pas toujours indiqués.", "Órganos de animales, p. ej. hígado. La especie y el sacrificio no siempre se indican.", "Organi di animali, ad es. fegato. La specie e la macellazione non sono sempre indicate.", "Órgãos de animais, p. ex. fígado. A espécie e o abate nem sempre são indicados.", "Organen van dieren, bijv. lever. Diersoort en slacht staan er niet altijd bij.", "Narządy zwierząt, np. wątroba. Gatunek i ubój nie zawsze są podane."],
 "rum": ["Aroma mit Rumgeschmack. Es kann Rum oder Alkohol enthalten oder nur danach schmecken; die Packung sagt es meist nicht.", "Flavouring that tastes of rum. It may contain rum or alcohol, or only taste of it; the pack usually does not say.", "Arôme au goût de rhum. Il peut contenir du rhum ou de l'alcool, ou seulement en avoir le goût ; l'emballage ne le précise généralement pas.", "Aroma con sabor a ron. Puede contener ron o alcohol, o solo saber a ron; el envase no suele indicarlo.", "Aroma al gusto di rum. Può contenere rum o alcol, oppure averne solo il gusto; la confezione di solito non lo dice.", "Aroma com sabor a rum. Pode conter rum ou álcool, ou apenas saber a rum; a embalagem normalmente não o diz.", "Aroma met rumsmaak. Het kan rum of alcohol bevatten of er alleen naar smaken; de verpakking zegt het meestal niet.", "Aromat o smaku rumu. Może zawierać rum lub alkohol albo tylko tak smakować; opakowanie zwykle tego nie podaje."],
 "vinegar": ["Essig ist kein Alkohol mehr. Woraus er gemacht ist, steht hier nicht; Essig aus Wein braucht für koscher eine Aufsicht.", "Vinegar is no longer alcohol. What it was made from is not stated here; for kosher, vinegar made from wine needs supervision.", "Le vinaigre n'est plus de l'alcool. Son origine n'est pas indiquée ici ; pour le casher, un vinaigre de vin exige une surveillance.", "El vinagre ya no es alcohol. Aquí no se indica de qué está hecho; para kosher, el vinagre de vino necesita supervisión.", "L'aceto non è più alcol. Qui non è scritto da cosa è fatto; per kosher, l'aceto di vino richiede una supervisione.", "O vinagre já não é álcool. Aqui não se indica de que é feito; para kosher, o vinagre de vinho precisa de supervisão.", "Azijn is geen alcohol meer. Waarvan hij is gemaakt, staat hier niet; voor koosjer heeft wijnazijn toezicht nodig.", "Ocet nie jest już alkoholem. Nie podano, z czego powstał; dla koszerności ocet winny wymaga nadzoru."],
 "baking": ["Mischung aus Natron, einer Säure und Stärke. Als Säure dient manchmal Weinstein, das kann für koscher zählen.", "A mix of baking soda, an acid and starch. The acid is sometimes cream of tartar, which can matter for kosher.", "Mélange de bicarbonate, d'un acide et d'amidon. L'acide est parfois de la crème de tartre, ce qui peut compter pour le casher.", "Mezcla de bicarbonato, un ácido y almidón. El ácido es a veces crémor tártaro, que puede contar para kosher.", "Miscela di bicarbonato, un acido e amido. L'acido è a volte cremor tartaro, che può contare per kosher.", "Mistura de bicarbonato, um ácido e amido. O ácido é por vezes cremor tártaro, o que pode contar para kosher.", "Mengsel van zuiveringszout, een zuur en zetmeel. Het zuur is soms wijnsteen, dat kan voor koosjer tellen.", "Mieszanka sody, kwasu i skrobi. Kwasem bywa kamień winny, co może mieć znaczenie dla koszerności."],
}
ASK = ["Woraus wird die Zutat „{}“ in Ihrem Produkt gewonnen, und wenn aus einem Tier, aus welchem?",
       "What is the ingredient “{}” in your product made from, and if from an animal, which one?",
       "À partir de quoi l'ingrédient « {} » de votre produit est-il fabriqué et, s'il est d'origine animale, de quel animal ?",
       "¿De qué se obtiene el ingrediente «{}» de su producto y, si es de origen animal, de qué animal?",
       "Da che cosa si ottiene l'ingrediente «{}» nel vostro prodotto e, se di origine animale, da quale animale?",
       "De que é obtido o ingrediente «{}» do vosso produto e, se for de origem animal, de que animal?",
       "Waarvan is het ingrediënt ‘{}’ in uw product gemaakt, en als het van een dier komt, van welk dier?",
       "Z czego otrzymywany jest składnik „{}” w Państwa produkcie, a jeśli ze zwierzęcia, to z jakiego?"]

OK4 = ("ok", "ok", "ok", "ok")
UN4 = ("unclear",) * 4
# id | Stoffart | Namen in acht Sprachen | weitere Suchwörter
SAFE = """
e102|dye|Tartrazin|Tartrazine|Tartrazine|Tartrazina|Tartrazina|Tartrazina|Tartrazine|Tartrazyna|
e104|dye|Chinolingelb|Quinoline yellow|Jaune de quinoléine|Amarillo de quinoleína|Giallo di chinolina|Amarelo de quinoleína|Chinolinegeel|Żółcień chinolinowa|
e110|dye|Gelborange S|Sunset yellow FCF|Jaune orangé S|Amarillo anaranjado S|Giallo tramonto FCF|Amarelo-sol FCF|Zonnegeel FCF|Żółcień pomarańczowa|sunset yellow,gelborange
e122|dye|Azorubin|Azorubine (carmoisine)|Azorubine|Azorrubina|Azorubina|Azorrubina|Azorubine|Azorubina|carmoisine
e124|dye|Cochenillerot A (Ponceau 4R)|Ponceau 4R (cochineal red A)|Ponceau 4R|Rojo cochinilla A|Rosso cocciniglia A|Ponceau 4R|Ponceau 4R|Czerwień koszenilowa A|cochenillerot a,cochineal red a,rouge cochenille a,ponceau 4r
e129|dye|Allurarot AC|Allura red AC|Rouge allura AC|Rojo allura AC|Rosso allura AC|Vermelho allura AC|Allurarood AC|Czerwień allura AC|allurarot,allura red
e132|dye|Indigotin|Indigo carmine|Indigotine|Indigotina|Indigotina|Indigotina|Indigotine|Indygotyna|indigokarmin,indigo carmine,carmin d'indigo,carmín de índigo,indygokarmin
e133|dye|Brillantblau FCF|Brilliant blue FCF|Bleu brillant FCF|Azul brillante FCF|Blu brillante FCF|Azul brilhante FCF|Briljantblauw FCF|Błękit brylantowy FCF|brillantblau,brilliant blue
e151|dye|Brillantschwarz BN|Brilliant black BN|Noir brillant BN|Negro brillante BN|Nero brillante BN|Negro brilhante BN|Briljantzwart BN|Czerń brylantowa BN|brillantschwarz,brilliant black
e140|plant|Chlorophylle|Chlorophylls|Chlorophylles|Clorofilas|Clorofille|Clorofilas|Chlorofylen|Chlorofile|chlorophyll,chlorofyl,clorofila,clorofilla
e141|plant|Kupferkomplexe der Chlorophylle|Copper complexes of chlorophylls|Complexes cuivriques de chlorophylles|Complejos cúpricos de clorofilas|Complessi rameici delle clorofille|Complexos cúpricos de clorofilas|Kopercomplexen van chlorofylen|Kompleksy miedziowe chlorofili|kupferhaltige komplexe der chlorophylle,kupferchlorophyllin
e150b|caramel|Sulfitlaugen-Zuckerkulör|Caustic sulphite caramel|Caramel de sulfite caustique|Caramelo de sulfito cáustico|Caramello solfito-caustico|Caramelo sulfítico cáustico|Sulfietkaramel|Karmel siarczynowy|
e150c|caramel|Ammoniak-Zuckerkulör|Ammonia caramel|Caramel ammoniacal|Caramelo amónico|Caramello ammoniacale|Caramelo amoniacal|Ammoniakkaramel|Karmel amoniakalny|
e153|plant|Pflanzenkohle|Vegetable carbon|Charbon végétal|Carbón vegetal|Carbone vegetale|Carvão vegetal|Plantaardige koolstof|Węgiel roślinny|
e160d|plant|Lycopin|Lycopene|Lycopène|Licopeno|Licopene|Licopeno|Lycopeen|Likopen|
e161b|plant|Lutein|Lutein|Lutéine|Luteína|Luteina|Luteína|Luteïne|Luteina|
e171|mineral|Titandioxid|Titanium dioxide|Dioxyde de titane|Dióxido de titanio|Biossido di titanio|Dióxido de titânio|Titaandioxide|Dwutlenek tytanu|
e203|synth|Calciumsorbat|Calcium sorbate|Sorbate de calcium|Sorbato cálcico|Sorbato di calcio|Sorbato de cálcio|Calciumsorbaat|Sorbinian wapnia|
e210|synth|Benzoesäure|Benzoic acid|Acide benzoïque|Ácido benzoico|Acido benzoico|Ácido benzoico|Benzoëzuur|Kwas benzoesowy|
e212|synth|Kaliumbenzoat|Potassium benzoate|Benzoate de potassium|Benzoato potásico|Benzoato di potassio|Benzoato de potássio|Kaliumbenzoaat|Benzoesan potasu|
e220|sulphite|Schwefeldioxid|Sulphur dioxide|Anhydride sulfureux|Dióxido de azufre|Anidride solforosa|Dióxido de enxofre|Zwaveldioxide|Dwutlenek siarki|sulfur dioxide,sulfite,sulphites,sulfites,sulfitos,solfiti,sulfieten,siarczyny,dioxyde de soufre
e221|sulphite|Natriumsulfit|Sodium sulphite|Sulfite de sodium|Sulfito sódico|Solfito di sodio|Sulfito de sódio|Natriumsulfiet|Siarczyn sodu|sodium sulfite
e223|sulphite|Natriummetabisulfit|Sodium metabisulphite|Métabisulfite de sodium|Metabisulfito sódico|Metabisolfito di sodio|Metabissulfito de sódio|Natriummetabisulfiet|Pirosiarczyn sodu|natriumdisulfit,disulfite de sodium,sodium metabisulfite,natriumdisulfiet,disolfito di sodio
e224|sulphite|Kaliummetabisulfit|Potassium metabisulphite|Métabisulfite de potassium|Metabisulfito potásico|Metabisolfito di potassio|Metabissulfito de potássio|Kaliummetabisulfiet|Pirosiarczyn potasu|kaliumdisulfit,disulfite de potassium,potassium metabisulfite
e251|mineral|Natriumnitrat|Sodium nitrate|Nitrate de sodium|Nitrato sódico|Nitrato di sodio|Nitrato de sódio|Natriumnitraat|Azotan sodu|
e252|mineral|Kaliumnitrat|Potassium nitrate|Nitrate de potassium|Nitrato potásico|Nitrato di potassio|Nitrato de potássio|Kaliumnitraat|Azotan potasu|salpeter
e260|ferment|Essigsäure|Acetic acid|Acide acétique|Ácido acético|Acido acetico|Ácido acético|Azijnzuur|Kwas octowy|
e261|synth|Kaliumacetate|Potassium acetates|Acétates de potassium|Acetatos de potasio|Acetati di potassio|Acetatos de potássio|Kaliumacetaten|Octany potasu|kaliumacetat,acétate de potassium
e262|synth|Natriumacetate|Sodium acetates|Acétates de sodium|Acetatos de sodio|Acetati di sodio|Acetatos de sódio|Natriumacetaten|Octany sodu|natriumacetat,natriumdiacetat,sodium acetate,sodium diacetate,diacétate de sodium,acétate de sodium,acetato de sodio,acetato di sodio
e263|synth|Calciumacetat|Calcium acetate|Acétate de calcium|Acetato cálcico|Acetato di calcio|Acetato de cálcio|Calciumacetaat|Octan wapnia|
e280|synth|Propionsäure|Propionic acid|Acide propionique|Ácido propiónico|Acido propionico|Ácido propiónico|Propionzuur|Kwas propionowy|
e281|synth|Natriumpropionat|Sodium propionate|Propionate de sodium|Propionato sódico|Propionato di sodio|Propionato de sódio|Natriumpropionaat|Propionian sodu|
e282|synth|Calciumpropionat|Calcium propionate|Propionate de calcium|Propionato cálcico|Propionato di calcio|Propionato de cálcio|Calciumpropionaat|Propionian wapnia|
e296|synth|Äpfelsäure|Malic acid|Acide malique|Ácido málico|Acido malico|Ácido málico|Appelzuur|Kwas jabłkowy|apfelsäure
e297|synth|Fumarsäure|Fumaric acid|Acide fumarique|Ácido fumárico|Acido fumarico|Ácido fumárico|Fumaarzuur|Kwas fumarowy|
e301|synth|Natriumascorbat|Sodium ascorbate|Ascorbate de sodium|Ascorbato sódico|Ascorbato di sodio|Ascorbato de sódio|Natriumascorbaat|Askorbinian sodu|natrium-l-ascorbat
e302|synth|Calciumascorbat|Calcium ascorbate|Ascorbate de calcium|Ascorbato cálcico|Ascorbato di calcio|Ascorbato de cálcio|Calciumascorbaat|Askorbinian wapnia|
e307|plant|Alpha-Tocopherol|Alpha-tocopherol|Alpha-tocophérol|Alfa-tocoferol|Alfa-tocoferolo|Alfa-tocoferol|Alfa-tocoferol|Alfa-tokoferol|
e316|synth|Natriumisoascorbat|Sodium erythorbate|Érythorbate de sodium|Eritorbato sódico|Eritorbato di sodio|Eritorbato de sódio|Natriumerythorbaat|Izoaskorbinian sodu|natriumerythorbat,érythorbate de sodium
e320|synth|Butylhydroxyanisol (BHA)|Butylated hydroxyanisole (BHA)|Butylhydroxyanisol|Butilhidroxianisol|Butilidrossianisolo|Butil-hidroxianisol|Butylhydroxyanisol|Butylohydroksyanizol|
e321|synth|Butylhydroxytoluol (BHT)|Butylated hydroxytoluene (BHT)|Butylhydroxytoluène|Butilhidroxitolueno|Butilidrossitoluolo|Butil-hidroxitolueno|Butylhydroxytolueen|Butylohydroksytoluen|
e325|lactate|Natriumlactat|Sodium lactate|Lactate de sodium|Lactato sódico|Lattato di sodio|Lactato de sódio|Natriumlactaat|Mleczan sodu|natriumlaktat
e326|lactate|Kaliumlactat|Potassium lactate|Lactate de potassium|Lactato potásico|Lattato di potassio|Lactato de potássio|Kaliumlactaat|Mleczan potasu|kaliumlaktat
e327|lactate|Calciumlactat|Calcium lactate|Lactate de calcium|Lactato cálcico|Lattato di calcio|Lactato de cálcio|Calciumlactaat|Mleczan wapnia|calciumlaktat
e332|synth|Kaliumcitrate|Potassium citrates|Citrates de potassium|Citratos de potasio|Citrati di potassio|Citratos de potássio|Kaliumcitraten|Cytryniany potasu|kaliumcitrat,potassium citrate,citrate de potassium
e333|synth|Calciumcitrate|Calcium citrates|Citrates de calcium|Citratos de calcio|Citrati di calcio|Citratos de cálcio|Calciumcitraten|Cytryniany wapnia|calciumcitrat,calcium citrate,tricalciumcitrat,citrate de calcium
e338|mineral|Phosphorsäure|Phosphoric acid|Acide phosphorique|Ácido fosfórico|Acido fosforico|Ácido fosfórico|Fosforzuur|Kwas fosforowy|
e339|mineral|Natriumphosphate|Sodium phosphates|Phosphates de sodium|Fosfatos de sodio|Fosfati di sodio|Fosfatos de sódio|Natriumfosfaten|Fosforany sodu|natriumphosphat,trinatriumphosphat,dinatriumphosphat,sodium phosphate,phosphate de sodium
e340|mineral|Kaliumphosphate|Potassium phosphates|Phosphates de potassium|Fosfatos de potasio|Fosfati di potassio|Fosfatos de potássio|Kaliumfosfaten|Fosforany potasu|kaliumphosphat,dikaliumphosphat,potassium phosphate,phosphate de potassium
e385|synth|Calciumdinatrium-EDTA|Calcium disodium EDTA|EDTA calcio-disodique|EDTA cálcico disódico|EDTA calcio disodico|EDTA de cálcio dissódico|Calciumdinatrium-EDTA|Sól wapniowo-disodowa EDTA|calcium-dinatrium-edta
e392|plant|Extrakt aus Rosmarin|Extracts of rosemary|Extraits de romarin|Extractos de romero|Estratti di rosmarino|Extratos de rosmaninho|Rozemarijnextracten|Ekstrakt z rozmarynu|rosmarinextrakt,rosemary extract,extracts of rosemary,extrait de romarin,extracto de romero,estratto di rosmarino,extrato de alecrim,rozemarijnextract
e400|algae|Alginsäure|Alginic acid|Acide alginique|Ácido algínico|Acido alginico|Ácido algínico|Alginezuur|Kwas alginowy|
e401|algae|Natriumalginat|Sodium alginate|Alginate de sodium|Alginato sódico|Alginato di sodio|Alginato de sódio|Natriumalginaat|Alginian sodu|
e404|algae|Calciumalginat|Calcium alginate|Alginate de calcium|Alginato cálcico|Alginato di calcio|Alginato de cálcio|Calciumalginaat|Alginian wapnia|
e413|plant|Traganth|Tragacanth|Gomme adragante|Goma tragacanto|Gomma adragante|Goma adragante|Tragacanth|Guma tragakantowa|tragant
e417|plant|Tarakernmehl|Tara gum|Gomme tara|Goma tara|Gomma di tara|Goma de tara|Taragom|Guma tara|taragummi
e418|ferment|Gellan|Gellan gum|Gomme gellane|Goma gellan|Gomma di gellano|Goma gelana|Gellangom|Guma gellan|gellan
e420|sugar|Sorbit|Sorbitol|Sorbitol|Sorbitol|Sorbitolo|Sorbitol|Sorbitol|Sorbitol|sorbitsirup
e421|sugar|Mannit|Mannitol|Mannitol|Manitol|Mannitolo|Manitol|Mannitol|Mannitol|
e425|plant|Konjak|Konjac|Konjac|Konjac|Konjac|Konjac|Konjac|Konjak|konjakgummi,konjac gum,glucomannan
e451|mineral|Triphosphate|Triphosphates|Triphosphates|Trifosfatos|Trifosfati|Trifosfatos|Trifosfaten|Trifosforany|
e452|mineral|Polyphosphate|Polyphosphates|Polyphosphates|Polifosfatos|Polifosfati|Polifosfatos|Polyfosfaten|Polifosforany|
e460|cellulose|Cellulose|Cellulose|Cellulose|Celulosa|Cellulosa|Celulose|Cellulose|Celuloza|zellulose,mikrokristalline cellulose,microcrystalline cellulose
e461|cellulose|Methylcellulose|Methyl cellulose|Méthylcellulose|Metilcelulosa|Metilcellulosa|Metilcelulose|Methylcellulose|Metyloceluloza|methylcellulose
e464|cellulose|Hydroxypropylmethylcellulose|Hydroxypropyl methyl cellulose|Hydroxypropylméthylcellulose|Hidroxipropilmetilcelulosa|Idrossipropilmetilcellulosa|Hidroxipropilmetilcelulose|Hydroxypropylmethylcellulose|Hydroksypropylometyloceluloza|
e466|cellulose|Carboxymethylcellulose|Carboxymethyl cellulose|Carboxyméthylcellulose|Carboximetilcelulosa|Carbossimetilcellulosa|Carboximetilcelulose|Carboxymethylcellulose|Karboksymetyloceluloza|cellulosegummi,cellulose gum,gomme de cellulose,natriumcarboxymethylcellulose
e501|mineral|Kaliumcarbonate|Potassium carbonates|Carbonates de potassium|Carbonatos de potasio|Carbonati di potassio|Carbonatos de potássio|Kaliumcarbonaten|Węglany potasu|kaliumcarbonat,potassium carbonate,carbonate de potassium
e503|mineral|Ammoniumcarbonate (Hirschhornsalz)|Ammonium carbonates|Carbonates d'ammonium|Carbonatos de amonio|Carbonati di ammonio|Carbonatos de amónio|Ammoniumcarbonaten|Węglany amonu|ammoniumcarbonat,hirschhornsalz,ammoniumhydrogencarbonat,ammonium bicarbonate,carbonate acide d'ammonium,bicarbonate d'ammonium,bicarbonato de amonio,bicarbonato d'ammonio,carbonato acido d'ammonio
e504|mineral|Magnesiumcarbonate|Magnesium carbonates|Carbonates de magnésium|Carbonatos de magnesio|Carbonati di magnesio|Carbonatos de magnésio|Magnesiumcarbonaten|Węglany magnezu|magnesiumcarbonat
e507|mineral|Salzsäure|Hydrochloric acid|Acide chlorhydrique|Ácido clorhídrico|Acido cloridrico|Ácido clorídrico|Zoutzuur|Kwas solny|
e508|mineral|Kaliumchlorid|Potassium chloride|Chlorure de potassium|Cloruro potásico|Cloruro di potassio|Cloreto de potássio|Kaliumchloride|Chlorek potasu|
e509|mineral|Calciumchlorid|Calcium chloride|Chlorure de calcium|Cloruro cálcico|Cloruro di calcio|Cloreto de cálcio|Calciumchloride|Chlorek wapnia|
e511|mineral|Magnesiumchlorid|Magnesium chloride|Chlorure de magnésium|Cloruro magnésico|Cloruro di magnesio|Cloreto de magnésio|Magnesiumchloride|Chlorek magnezu|nigari
e516|mineral|Calciumsulfat|Calcium sulphate|Sulfate de calcium|Sulfato cálcico|Solfato di calcio|Sulfato de cálcio|Calciumsulfaat|Siarczan wapnia|calcium sulfate
e524|mineral|Natriumhydroxid|Sodium hydroxide|Hydroxyde de sodium|Hidróxido sódico|Idrossido di sodio|Hidróxido de sódio|Natriumhydroxide|Wodorotlenek sodu|natronlauge
e535|synth|Natriumferrocyanid|Sodium ferrocyanide|Ferrocyanure de sodium|Ferrocianuro sódico|Ferrocianuro di sodio|Ferrocianeto de sódio|Natriumferrocyanide|Żelazocyjanek sodu|
e551|mineral|Siliciumdioxid|Silicon dioxide|Dioxyde de silicium|Dióxido de silicio|Biossido di silicio|Dióxido de silício|Siliciumdioxide|Dwutlenek krzemu|siliziumdioxid,kieselsäure,silica
e553b|mineral|Talkum|Talc|Talc|Talco|Talco|Talco|Talk|Talk|
e575|ferment|Glucono-delta-lacton|Glucono-delta-lactone|Glucono-delta-lactone|Glucono-delta-lactona|Glucono-delta-lattone|Glucono-delta-lactona|Glucono-delta-lacton|Glukono-delta-lakton|
e620|ferment|Glutaminsäure|Glutamic acid|Acide glutamique|Ácido glutámico|Acido glutammico|Ácido glutâmico|Glutaminezuur|Kwas glutaminowy|
e902|plant|Candelillawachs|Candelilla wax|Cire de candelilla|Cera de candelilla|Cera di candelilla|Cera de candelilha|Candelillawas|Wosk candelilla|
e905|mineral|Mikrokristallines Wachs|Microcrystalline wax|Cire microcristalline|Cera microcristalina|Cera microcristallina|Cera microcristalina|Microkristallijne was|Wosk mikrokrystaliczny|mikrokristalline wachse
e941|mineral|Stickstoff|Nitrogen|Azote|Nitrógeno|Azoto|Azoto|Stikstof|Azot|
e942|mineral|Distickstoffmonoxid|Nitrous oxide|Protoxyde d'azote|Óxido nitroso|Protossido di azoto|Protóxido de azoto|Distikstofmonoxide|Podtlenek azotu|lachgas
e952|synth|Cyclamat|Cyclamate|Cyclamates|Ciclamato|Ciclamati|Ciclamatos|Cyclamaat|Cyklaminian|natriumcyclamat,sodium cyclamate,cyclamate de sodium,cyklaminian sodu,ciclamato sódico,natriumcyclamaat,ciclamato di sodio
e953|sugar|Isomalt|Isomalt|Isomalt|Isomalt|Isomalto|Isomalte|Isomalt|Izomalt|
e954|synth|Saccharin|Saccharin|Saccharine|Sacarina|Saccarina|Sacarina|Sacharine|Sacharyna|saccharin-natrium,natriumsaccharin,sodium saccharin,saccharine sodique
e959|synth|Neohesperidin DC|Neohesperidine DC|Néohespéridine DC|Neohesperidina DC|Neoesperidina DC|Neo-hesperidina DC|Neohesperidine DC|Neohesperydyna DC|neohesperidin
e961|synth|Neotam|Neotame|Néotame|Neotamo|Neotame|Neotame|Neotaam|Neotam|
e962|synth|Aspartam-Acesulfam-Salz|Salt of aspartame-acesulfame|Sel d'aspartame-acésulfame|Sal de aspartamo y acesulfamo|Sale di aspartame-acesulfame|Sal de aspartame-acessulfame|Aspartaam-acesulfaamzout|Sól aspartamu i acesulfamu|
e967|sugar|Xylit|Xylitol|Xylitol|Xilitol|Xilitolo|Xilitol|Xylitol|Ksylitol|birkenzucker
e968|ferment|Erythrit|Erythritol|Érythritol|Eritritol|Eritritolo|Eritritol|Erythritol|Erytrytol|
e1200|sugar|Polydextrose|Polydextrose|Polydextrose|Polidextrosa|Polidestrosio|Polidextrose|Polydextrose|Polidekstroza|
e1404|starch|Oxidierte Stärke|Oxidised starch|Amidon oxydé|Almidón oxidado|Amido ossidato|Amido oxidado|Geoxideerd zetmeel|Skrobia utleniona|
e1412|starch|Distärkephosphat|Distarch phosphate|Phosphate de diamidon|Fosfato de dialmidón|Fosfato di diamido|Fosfato de diamido|Dizetmeelfosfaat|Fosforan diskrobiowy|
e1414|starch|Acetyliertes Distärkephosphat|Acetylated distarch phosphate|Phosphate de diamidon acétylé|Fosfato de dialmidón acetilado|Fosfato di diamido acetilato|Fosfato de diamido acetilado|Geacetyleerd dizetmeelfosfaat|Acetylowany fosforan diskrobiowy|
e1420|starch|Acetylierte Stärke|Acetylated starch|Amidon acétylé|Almidón acetilado|Amido acetilato|Amido acetilado|Geacetyleerd zetmeel|Skrobia acetylowana|
e1422|starch|Acetyliertes Distärkeadipat|Acetylated distarch adipate|Adipate de diamidon acétylé|Adipato de dialmidón acetilado|Adipato di diamido acetilato|Adipato de diamido acetilado|Geacetyleerd dizetmeeladipaat|Acetylowany adypinian diskrobiowy|
e1450|starch|Stärkenatriumoctenylsuccinat|Starch sodium octenyl succinate|Octénylsuccinate d'amidon sodique|Octenilsuccinato sódico de almidón|Ottenilsuccinato di amido e sodio|Octenilsuccinato sódico de amido|Zetmeelnatriumoctenylsuccinaat|Sól sodowa oktenylobursztynianu skrobi|
caffeine|synth|Koffein|Caffeine|Caféine|Cafeína|Caffeina|Cafeína|Cafeïne|Kofeina|
vitb6|synth|Vitamin B6|Vitamin B6|Vitamine B6|Vitamina B6|Vitamina B6|Vitamina B6|Vitamine B6|Witamina B6|pyridoxin,pyridoxinhydrochlorid,pyridoxine
vitb12|ferment|Vitamin B12|Vitamin B12|Vitamine B12|Vitamina B12|Vitamina B12|Vitamina B12|Vitamine B12|Witamina B12|cyanocobalamin,cyanocobalamine,cianocobalamina,cyjanokobalamina
""".strip().splitlines()

# id | Grund | Regeln halal,koscher,vegetarisch,vegan | Herkünfte | acht Namen | weitere Suchwörter
OPEN = """
e304|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Ascorbylpalmitat|Ascorbyl palmitate|Palmitate d'ascorbyle|Palmitato de ascorbilo|Palmitato di ascorbile|Palmitato de ascorbilo|Ascorbylpalmitaat|Palmitynian askorbylu|ascorbylstearat,fettsäureester der ascorbinsäure,fatty acid esters of ascorbic acid,esters d'acides gras de l'acide ascorbique
e341|phosphate|unclear,unclear,unclear,unclear|synthetic_or_mineral,animal_unspecified|Calciumphosphate|Calcium phosphates|Phosphates de calcium|Fosfatos de calcio|Fosfati di calcio|Fosfatos de cálcio|Calciumfosfaten|Fosforany wapnia|calciumphosphat,tricalciumphosphat,monocalciumphosphat,dicalciumphosphat,calcium phosphate,phosphate de calcium,phosphate tricalcique,fosfato di calcio,fosfato de calcio,calciumfosfaat
e432|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Polysorbat 20|Polysorbate 20|Polysorbate 20|Polisorbato 20|Polisorbato 20|Polissorbato 20|Polysorbaat 20|Polisorbat 20|
e433|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Polysorbat 80|Polysorbate 80|Polysorbate 80|Polisorbato 80|Polisorbato 80|Polissorbato 80|Polysorbaat 80|Polisorbat 80|
e435|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Polysorbat 60|Polysorbate 60|Polysorbate 60|Polisorbato 60|Polisorbato 60|Polissorbato 60|Polysorbaat 60|Polisorbat 60|
e436|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Polysorbat 65|Polysorbate 65|Polysorbate 65|Polisorbato 65|Polisorbato 65|Polissorbato 65|Polysorbaat 65|Polisorbat 65|
e474|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Zuckerglyceride|Sucroglycerides|Sucroglycérides|Sucroglicéridos|Sucrogliceridi|Sucroglicéridos|Sucroglyceriden|Sacharoglicerydy|
e483|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Stearyltartrat|Stearyl tartrate|Tartrate de stéaryle|Tartrato de estearilo|Tartrato di stearile|Tartarato de estearilo|Stearyltartraat|Winian stearylu|
e493|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Sorbitanmonolaurat|Sorbitan monolaurate|Monolaurate de sorbitane|Monolaurato de sorbitano|Monolaurato di sorbitano|Monolaurato de sorbitano|Sorbitaanmonolauraat|Monolaurynian sorbitanu|
e494|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Sorbitanmonooleat|Sorbitan monooleate|Monooléate de sorbitane|Monooleato de sorbitano|Monooleato di sorbitano|Monooleato de sorbitano|Sorbitaanmonooleaat|Monooleinian sorbitanu|
e495|fat|unclear,unclear,unclear,unclear|plant,animal_unspecified|Sorbitanmonopalmitat|Sorbitan monopalmitate|Monopalmitate de sorbitane|Monopalmitato de sorbitano|Monopalmitato di sorbitano|Monopalmitato de sorbitano|Sorbitaanmonopalmitaat|Monopalmitynian sorbitanu|
e234|nisin|ok,ok_strict_unclear,ok,unclear|microbial,dairy|Nisin|Nisin|Nisine|Nisina|Nisina|Nisina|Nisine|Nizyna|
pepsin|enzyme|unclear,unclear,unclear,unclear|pork,beef,microbial|Pepsin, Trypsin, Pankreatin|Pepsin, trypsin, pancreatin|Pepsine|Pepsina|Pepsina|Pepsina|Pepsine|Pepsyna|pepsin,trypsin,pankreatin,pancreatin,trypsine,tripsina,trypsyna
lipase|enzyme|unclear,unclear,unclear,unclear|pork,beef,microbial|Lipase|Lipase|Lipase|Lipasa|Lipasi|Lipase|Lipase|Lipaza|lipasen,lipases
hydrolysate|protein|unclear,unclear,unclear,unclear|plant,dairy,animal_unspecified|Proteinhydrolysat|Protein hydrolysate|Hydrolysat de protéines|Hidrolizado de proteínas|Idrolizzato proteico|Hidrolisado de proteínas|Eiwithydrolysaat|Hydrolizat białkowy|eiweißhydrolysat,hydrolysiertes eiweiß,hydrolysed protein,hydrolyzed protein,protéines hydrolysées,proteína hidrolizada,proteine idrolizzate,proteína hidrolisada,gehydrolyseerd eiwit,hydrolizowane białko
blood|blood|no,no,no,no|animal_unspecified|Blut und Blutplasma|Blood and blood plasma|Sang et plasma sanguin|Sangre y plasma sanguíneo|Sangue e plasma sanguigno|Sangue e plasma sanguíneo|Bloed en bloedplasma|Krew i osocze krwi|blut,blutplasma,blutmehl,blutwurst,bluteiweiß,blood,blood plasma,plasma sanguin,boudin noir,sangre,morcilla,sangue,sanguinaccio,bloed,bloedplasma,krew,kaszanka
offal|offal|unclear,unclear,no,no|animal_unspecified|Innereien|Offal|Abats|Vísceras|Frattaglie|Miudezas|Orgaanvlees|Podroby|leber,leberwurst,kalbsleber,geflügelleber,niere,nieren,liver,foie,foie gras,hígado,fegato,fígado,leverworst,kippenlever,varkenslever,runderlever,wątroba,wątróbka
rumaroma|rum|unclear,ok_strict_unclear,ok_strict_unclear,ok_strict_unclear|plant,alcohol|Rumaroma|Rum flavouring|Arôme rhum|Aroma de ron|Aroma di rum|Aroma de rum|Rumaroma|Aromat rumowy|rum-aroma,rum aroma,rumaromen,rum flavour,rum flavor,arôme de rhum,aroma al rum,aroma rum
vinegar|vinegar|ok_strict_unclear,unclear,ok,ok|plant|Essig|Vinegar|Vinaigre|Vinagre|Aceto|Vinagre|Azijn|Ocet|essigpulver
bakingpowder|baking|ok,ok_strict_unclear,ok,ok|synthetic_or_mineral,plant|Backpulver|Baking powder|Poudre à lever|Levadura química|Lievito chimico|Fermento em pó|Bakpoeder|Proszek do pieczenia|backtriebmittel backpulver,levure chimique,polvo de hornear,lievito in polvere per dolci
""".strip().splitlines()

ORIGIN = {"dye": ["synthetic_or_mineral"], "synth": ["synthetic_or_mineral"], "mineral": ["synthetic_or_mineral"], "sulphite": ["synthetic_or_mineral"],
          "plant": ["plant"], "algae": ["plant"], "cellulose": ["plant"], "starch": ["plant"], "sugar": ["plant"], "caramel": ["plant"],
          "ferment": ["microbial"], "lactate": ["microbial"]}


def entries(fat_why):
    """Einträge für Lexicon.json und Übersetzungen je Sprache. `fat_why`: Grund für Fettsäure-Stoffe je Sprache (schon vorhanden)."""
    table, translated = [], {lang: {} for lang in LANGS[2:]}
    whole = set()
    for line in SAFE + OPEN:
        cells = line.split("|")
        opened = line in OPEN
        if opened:
            id, kind, rules, origins, *rest = cells
            rules, origins = rules.split(","), origins.split(",")
        else:
            id, kind, *rest = cells
            rules, origins = OK4, ORIGIN[kind]
        assert len(rest) == 9, line
        names, extra = rest[:8], [k for k in rest[8].split(",") if k]
        why = fat_why if kind == "fat" else dict(zip(LANGS, WHY[kind]))
        number = "" if not (id[0] == "e" and id[1:4].isdigit()) else "E" + id[1:]
        asks = opened and "unclear" in rules and id not in ("vinegar",)
        ask = {lang: ASK[i].format(names[i].split(" (")[0]) if asks else "" for i, lang in enumerate(LANGS)}
        keys = []
        for i, name in enumerate(names[:2]):
            if "," in name: continue
            key = name.split(" (")[0].lower()
            if key not in keys: keys.append(key)
            if i == 1 and key != names[0].split(" (")[0].lower(): whole.add(key)
        for key in extra:
            if key not in keys: keys.append(key)
            if not key.isascii() and any(c in key for c in "äöüß"): continue
            whole.add(key)
        table.append(dict(id=id, e=number, keys=keys, de=names[0], en=names[1], origins=origins, halal=rules[0], kosher=rules[1],
                          vegetarian=rules[2], vegan=rules[3], why_de=why["de"], why_en=why["en"], ask_de=ask["de"], ask_en=ask["en"],
                          group="additive" if number else "ingredient"))
        for i, lang in enumerate(LANGS[2:], 2):
            translated[lang][id] = {"name": names[i], "why": why[lang], "ask": ask[lang]}
    return table, translated, whole
