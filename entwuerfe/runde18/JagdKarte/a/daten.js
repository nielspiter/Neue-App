// EINE Quelle für alle Seiten. Alles Sichtbare wird hieraus gerechnet.
const D={
 heute:new Date(2026,11,20), licht:'16:59', probeTage:7, erinnerTag:5,
 revier:'Hirschberg',
 wind:[['jetzt','SW',3],['15:00','SW',4],['16:00','W',4]],          // SeatOutlook.picks um 14:05
 sitze:{oak:{n:'Eichenkanzel',p:[-425,501],gut:['S','SW','W']},meadow:{n:'Wiesenleiter',p:[495,668],gut:['N','NO']},stream:{n:'Bachsitz',dx:-9,p:[283,-223],gut:['W','NW']},thicket:{n:'Dickungsrand',dx:12,p:[-495,-612],gut:['S','SW']}},
 erlen:[{p:[-330,560],gut:['N']},{p:[420,430],gut:['SW']},{p:[120,-260],gut:['SW']}], // SampleGround.neighbourSeats
 strecke:[ // [Monat,Tag,Name,Art,Sitz,Uhr,kg,Wind,Ort]
  [12,20,'Überläufer','s','oak','16:34',42,'W',[-605,560],'weiblich'],[12,2,'Schmalreh','r','oak','16:31',14,'W',[-170,720]],[11,28,'Überläufer','s','stream','16:48',38,'NW',[400,-20]],[11,21,'Fuchs','f','thicket','7:40',null,'SW',[-396,-434]],
  [11,9,'Ricke','r','meadow','16:58',16,'N',[640,790]],[11,9,'Rehkitz','r','meadow','16:50',9,'N',[411,868]],[10,17,'Frischling','s','stream','18:20',21,'W',[110,-60]],[5,12,'Rehbock','r','oak','5:50',17,'S',[-800,300]]],
 preis:{jahr:22.99,monat:2.99}
};
const GR={N:0,NO:45,O:90,SO:135,S:180,SW:225,W:270,NW:315},LANG={N:'Nord',NO:'Nordost',O:'Ost',SO:'Südost',S:'Süd',SW:'Südwest',W:'West',NW:'Nordwest'};
const fit=(gut,w)=>{const d=Math.min(...gut.map(g=>Math.abs((GR[g]-GR[w]+540)%360-180)));return d<1?'good':d<46?'knapp':'bad'}; // wie WindFit.rate
const min=t=>{const[h,m]=t.split(':').map(Number);return h*60+m};
const laenge=b=>b<=2?330:b==3?450:570; // ScentFlag.length
const MON=['Januar','Februar','März','April','Mai','Juni','Juli','August','September','Oktober','November','Dezember'],MK=['Jan','Feb','März','Apr','Mai','Juni','Juli','Aug','Sep','Okt','Nov','Dez'];
const plusTage=n=>{const d=new Date(D.heute);d.setDate(d.getDate()+n);return d.getDate()+'. '+MON[d.getMonth()]};
const eur=x=>x.toFixed(2).replace('.',',')+'\u00a0€';
