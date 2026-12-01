# Guida per l'operatore

Questa guida spiega come usare la dashboard del rover agricolo MEDEA per preparare un lavoro,
avviarlo e seguirlo. Non servono conoscenze di informatica o di ROS.

> **Bozza.** La guida descrive la versione in sviluppo (ottobre 2026). Il collegamento con il rover
> passa da un programma ponte (bridge) provato finora con un rover simulato: alcune schermate e alcuni
> nomi cambieranno. Le immagini vengono dal rover simulato.

## Prima di tutto: la sicurezza

- **La dashboard non è l'arresto di emergenza.** In caso di pericolo premi il **fungo di emergenza**
  sul rover, che agisce sui motori senza passare dal WiFi. **Il fungo non spegne il resto del rover e va provato
  prima dell'uso** (al 01/12/2026 non è ancora stato verificato): chiedi al tecnico come togliere corrente. Il
  pulsante **FERMA** della dashboard chiede al rover di fermarsi, ma il comando viaggia sulla rete e potrebbe
  arrivare in ritardo.
- Prima di avviare un lavoro controlla che nell'area non ci siano persone o animali, che il rover sia
  in vista e che la batteria sia carica.

## Avviare il programma

Apri **QGroundControl** dall'icona sul desktop del computer. Si apre la schermata **Guida**, con la
mappa. Quando il rover è acceso e collegato alla rete, il programma si collega da solo.

## La schermata Guida

![Schermata Guida con il rover al lavoro](img/operatore-guida.jpg)

*Nell'immagine il rover è simulato.*

1. **Pulsante Q** (in alto a sinistra): apre il menu.
2. **Stato del rover**, il riquadro colorato accanto alla Q. Serve solo da leggere:

   | Stato | Colore | Cosa vuol dire |
   | --- | --- | --- |
   | *Non collegato* | grigio | La dashboard non riceve dati dal rover. |
   | *Avvio in corso* | grigio | Il rover si sta accendendo: aspetta. |
   | *Pronto* | verde | Il rover è fermo e può ricevere un lavoro. |
   | *Al lavoro* | blu | Il rover sta eseguendo il lavoro. |
   | *In pausa* | giallo | Il rover è fermo con i motori spenti; il lavoro è sospeso e si può riprendere. |
   | *Rientro* | blu | Il rover torna al punto di partenza. |
   | *Guida manuale* | viola | Il rover è guidato a mano (joystick o radiocomando). |
   | *Guasto* | arancione | Qualcosa non funziona: l'avviso al centro dice cosa. |
   | *Arresto di emergenza* | rosso | È stato premuto il fungo o è scattata una sicurezza. |

3. **Indicatori** (in alto a destra):
   - **posizione**: *RTK fisso* (verde, la precisione giusta per lavorare), *RTK float* (giallo,
     aspetta che diventi fisso), *GPS senza RTK* (arancione, precisione di qualche metro), *Nessuna
     posizione* (rosso);
   - **joystick**, solo se al computer è collegato un controller (verde mentre guida il rover). La batteria del
     rover non compare: il rover non la misura, va controllata a bordo.
4. **Riquadro del lavoro** (in alto a sinistra), quando sul rover c'è un lavoro: percentuale fatta,
   punto verso cui va il rover (*Punto 3 di 12*), quanto manca in metri e in minuti, velocità in km/h.
   **Registro eventi** apre, nello stesso riquadro, l'elenco dei messaggi del rover con l'ora (i più
   recenti in alto); i pulsanti in basso restano utilizzabili.
5. **Mappa**: la freccia rossa è il rover; la linea arancione con i numeri è il lavoro caricato sul
   rover; il numero verde è il punto verso cui il rover sta andando; la linea rossa è il tragitto già
   fatto; la casetta verde è il punto di partenza.
6. **Video** della camera (in basso a sinistra). Tocca il riquadro per scambiare video e mappa.
   *IN ATTESA DEL VIDEO* vuol dire che la camera non sta inviando immagini.
7. **Valori** (in basso a destra): velocità, distanza dal punto di partenza, tempo di lavoro, distanza
   percorsa; accanto c'è la bussola.
8. **Pulsanti del rover** (in basso al centro): compaiono solo quelli utili in quel momento, vedi
   [Eseguire il lavoro](#eseguire-il-lavoro).
9. **Avvisi** (al centro, in alto): arresto di emergenza, guasto, lavoro completato o non completato,
   vedi [Avvisi](#avvisi).

## Il menu

![Menu dell'operatore](img/operatore-menu.jpg)

Tocca la **Q** in alto a sinistra:

- **Guida**: la schermata per seguire il rover.
- **Pianifica**: per preparare un lavoro.
- **Chiudi**: chiude il programma (se c'è un lavoro non salvato chiede conferma).

Le impostazioni sono riservate al tecnico e non compaiono nel menu.

## Preparare un lavoro

Apri il menu e scegli **Pianifica**.

### 1. Indica il punto di partenza

Il pannello a destra dice *Clicca sulla mappa per impostare la posizione*: tocca la mappa dove si
trova il rover (di solito vicino alla freccia rossa). Compare la casetta verde, che puoi trascinare.

### 2. Scegli il tipo di lavoro

![Modelli di piano disponibili per il rover](img/operatore-modelli.jpg)

Sotto *Modelli di piano* scegli:

| Tipo di lavoro | Quando usarlo |
| --- | --- |
| **Lavoro in campo** | Il rover lavora lungo le file di una coltura, con le voltate in capezzagna. È il lavoro di tutti i giorni. |
| **Percorso** | Il rover segue una strada, un filare o una linea che disegni tu. |
| **Perimetro** | Il rover gira lungo il bordo di un campo o di un'area. |
| **Nessun modello** | Piano vuoto: aggiungi tu i punti da raggiungere, uno per uno. |

Lavoro in campo, Percorso e Perimetro aggiungono alla fine **Ritorno alla partenza**: finito il lavoro, il
rover torna al punto di partenza. Con *Nessun modello* lo aggiungi tu con il pulsante **Rientra**
della barra a sinistra.

### 3a. Lavoro in campo

![Un lavoro in campo su un frutteto](img/operatore-campo.jpg)

1. Scegli **Lavoro in campo**. In alto compaiono gli *Strumenti poligono*.
2. Indica il campo, in uno di questi modi:
   - **dal rover** (il più preciso): premi **Cancella gli angoli**, porta il rover in un angolo del campo
     e premi **Angolo dal rover**, poi nell'angolo successivo e così via, girando intorno al campo. Con
     tre angoli il campo compare sulla mappa;
   - **sulla mappa**: **Base** crea un rettangolo da trascinare sui confini, **Traccia** permette di
     toccare gli angoli uno dopo l'altro (poi **Fine tracciamento**), **Carica KML/SHP...** carica un
     confine preparato con un altro programma. La mappa satellitare può essere spostata di qualche metro:
     controlla che le file cadano davvero sulle piante.
3. **Punto di partenza:** di solito un angolo del campo. Metti la casetta verde dove si trova il rover,
   accanto all'angolo da cui deve cominciare: così il rover non attraversa il campo per arrivare alla prima
   fila (con **Cambia punto di partenza** scegli l'angolo giusto).
4. Nel pannello a destra, sotto **Lavoro**:
   - **Ambiente**: *Campo aperto* o *Serra*;
   - **Tipo di lavoro**: mappatura, rilevamento infestanti, diserbo, mappatura NDVI o NDRE, irrorazione;
   - **Velocità** in km/h (1,8 di solito, al massimo 3; più veloce il rover segue peggio le voltate).
5. Sotto **Coltura e file**:
   - **Coltura**: vigneto, frutteto, orticole in pieno campo, mais, orticole in serra. Propone da sola i
     valori sotto, che puoi correggere;
   - **Interfila**: distanza tra due file;
   - **File da lavorare**: quante file fare, contate dal lato giallo (0 = tutte quelle del campo);
   - **Prima fila dal bordo**: distanza della prima fila dal lato giallo;
   - **Capezzagna**: lo spazio a fine fila dove il rover gira;
   - **Voltate**: *Automatiche* (a U; se le file sono troppo vicine per girare, il rover lavora una fila sì e
     una no e torna indietro per quelle saltate, così gira sempre largo; *A U saltando file* fa lo stesso)
     oppure *A goccia*: le file in ordine, e tra due file vicine il rover si allarga in capezzagna e rientra
     nella fila accanto (curva più difficile da seguire per il rover).
6. Sulla mappa le **file** sono le linee verdi, il **lato giallo** del campo è quello a cui sono parallele.
   Se le file vanno nell'altro verso premi **Cambia direzione delle file**.
7. Sotto *Statistiche* trovi quante file ci sono nel campo e quante ne lavori, il tipo di voltata, la
   lunghezza del percorso e il **tempo stimato**.

Finito il lavoro il rover torna dal lato della partenza **lungo la capezzagna** (e, se serve, lungo la prima
fila), mai in diagonale sopra la coltura, e si ferma nel punto della capezzagna dove il lavoro era cominciato,
rivolto fuori dal campo. Prima e dopo ogni
voltata percorre qualche metro dritto in capezzagna, per entrare nella fila già dritto.

Se compare un avviso arancione (non rosso) il lavoro si può fare, ma con attenzione: *Dopo alcune voltate il rover ha solo
X m di capezzagna per raddrizzarsi* vuol dire che entrando in quelle file può ancora ondeggiare e toccare la
coltura. Se il campo lo permette aumenta la **Capezzagna** (nelle statistiche, *Dritto prima delle file* deve
arrivare ad almeno 3 m).

Se compare un avviso rosso il lavoro non si può caricare sul rover. I casi più comuni:

- *Le voltate a fine fila escono dal campo*: lo spazio a fine fila non basta per girare. Aumenta la
  **Capezzagna** se il campo lo permette, altrimenti chiedi al tecnico di controllare il raggio di sterzata;
- *Una voltata vicino al lato del campo ne esce*: le voltate a goccia sporgono di lato. Scegli
  **Automatiche**, oppure aumenta **Prima fila dal bordo** o lavora una fila in meno;
- *Il rientro alla partenza esce dal campo*: dopo l'ultima fila il rover torna girando in capezzagna e lo
  spazio non basta. Aumenta la **Capezzagna**;
- *Nel campo non entra nessuna fila*: il campo è troppo piccolo o le file vanno nella direzione sbagliata
  (prova **Cambia direzione delle file**);
- *La capezzagna è troppo larga per questo campo*: il campo è troppo stretto rispetto allo spazio a fine
  fila.

### 3b. Percorso

![Un percorso con andata e ritorno](img/operatore-percorso.jpg)

1. Scegli **Percorso**. In alto compaiono gli *Strumenti polilinea*.
2. Premi **Traccia** e tocca sulla mappa i punti del percorso, nell'ordine in cui il rover deve
   passarci. Quando hai finito premi **Fine tracciamento**.
   In alternativa **Base** crea un percorso di esempio da modificare, e **Carica KML/SHP...** carica un
   percorso preparato con un altro programma.
3. Per correggere il percorso:
   - trascina i pallini bianchi per spostare i punti;
   - tocca il **+** a metà di un tratto per aggiungere un punto;
   - tocca un punto e scegli *Rimuovi vertice* per toglierlo.
4. Nel pannello a destra puoi scegliere:
   - **Andata e ritorno**: arrivato in fondo, il rover torna indietro lungo lo stesso percorso;
   - **Ripetizioni**: quante volte ripetere il percorso.

   Sotto *Statistiche* trovi la lunghezza del percorso e la distanza totale da percorrere.

### 3c. Perimetro

![Un perimetro con distanza dal bordo di 20 m](img/operatore-perimetro.jpg)

1. Scegli **Perimetro**. In alto compaiono gli *Strumenti poligono*.
2. Disegna l'area:
   - **Base** crea un rettangolo: trascina gli angoli sui confini del campo;
   - **Traccia**: tocca gli angoli del campo uno dopo l'altro, poi **Fine tracciamento**;
   - **Carica KML/SHP...** carica un confine preparato con un altro programma.
3. Nel pannello a destra puoi scegliere:
   - **Distanza dal bordo**: quanti metri più all'interno del confine deve passare il rover (per
     esempio per stare lontano da una recinzione). Il giro del rover è la linea sottile dentro l'area;
   - **Giri**: quante volte girare intorno all'area;
   - **Senso opposto**: gira nell'altro verso;
   - **Cambia punto di partenza**: sposta l'angolo da cui il rover comincia il giro.

Se la distanza dal bordo è troppo grande per l'area compare un avviso: riducila, altrimenti il lavoro
non si può salvare né caricare sul rover.

### 3d. Punti a mano (waypoint)

1. Scegli **Nessun modello**.
2. Premi **Waypoint** nella barra a sinistra e tocca sulla mappa i punti da raggiungere, in ordine.
   Ogni tocco aggiunge un punto numerato. Premi di nuovo **Waypoint** per smettere di aggiungere punti.

### 4. Salva il lavoro (facoltativo)

**Salva** (in alto) salva il lavoro in un file, per riusarlo un altro giorno; **Apri** lo riapre.
**Cancella** svuota il piano (chiede conferma).

### 5. Carica il lavoro sul rover

Premi **Carica sul veicolo** (in alto). Il pulsante è evidenziato quando il lavoro sullo schermo è
diverso da quello sul rover. Appena il rover ha ricevuto il lavoro, il programma passa da solo alla
schermata **Guida**, da dove lo avvii.

Se compare *Il piano ha elementi incompleti*, un elemento non è finito: nell'elenco a destra è
segnato con un punto interrogativo rosso. Di solito manca da disegnare il percorso o l'area.

## Eseguire il lavoro

![I pulsanti del rover: pronto, al lavoro e in pausa](img/operatore-pulsanti.jpg)

1. Dopo **Carica sul veicolo** sei già nella schermata **Guida** (altrimenti: menu → **Guida**).
   Controlla sulla mappa che la linea arancione sia il lavoro giusto e che lo stato sia *Pronto*.
2. Premi **Avvia lavoro** e conferma con **Sì**. Il rover si mette in moto da solo e lo stato diventa
   *Al lavoro*. Segui il lavoro sulla mappa, nel riquadro del lavoro e nel video.
3. Durante il lavoro i pulsanti in basso sono:
   - **FERMA** (rosso, il più grande): il rover si ferma subito e spegne i motori. Il lavoro **non** si
     perde: resta sospeso (*In pausa*);
   - **Torna alla base**: prima di muovere il rover la dashboard **mostra sulla mappa, in azzurro, la strada che
     farà da dove si trova**; in basso compaiono **Conferma rientro** e **Annulla**. Controlla che la strada sia
     libera e conferma. Il rover interrompe il lavoro, torna al punto di partenza
     (*Rientro*) e si ferma. Il punto di partenza è dove il rover si trovava all'avvio del lavoro: prima del
     primo lavoro, e quando il rover è già lì, il pulsante non c'è. **Il rover non gira dentro le file**: finisce
     la fila che sta facendo e, se quella va verso il fondo del campo, anche la voltata e la fila successiva, finché
     esce in capezzagna dal lato della partenza; poi va lungo la capezzagna fino al punto dove il lavoro era
     cominciato e **torna alla base per la stessa strada fatta all'andata**, senza tagliare dritto su terreno che
     non conosce (recinzioni, fossi). Se finire il lavoro è più corto, lo finisce. Se il ritorno non si può fare
     senza passare sulle file, compare "**Ritorno automatico non disponibile, pilotarlo a mano**": riporta il
     rover con il joystick.
4. Quando il rover è *In pausa* i pulsanti sono:
   - **Riprendi**: il rover riparte da dove si era fermato;
   - **Torna alla base**: come sopra;
   - **Termina lavoro** (chiede conferma): il lavoro viene chiuso e non si può più riprendere, solo
     ricominciare da capo con *Avvia lavoro*. Il rover resta dov'è.
5. Finito il lavoro il rover si ferma (*Pronto*) e compare l'avviso verde **Lavoro completato**. Il
   lavoro resta sul rover: per ripeterlo basta premere di nuovo **Avvia lavoro**.

Se il rover non può eseguire un comando, in alto compare un riquadro giallo con il motivo, per esempio
*Avvia lavoro: nessun lavoro caricato*. Toccalo per chiuderlo.

**FERMA** agisce subito, senza conferma, ed è l'unico modo di fermare il rover dalla dashboard: non fa
mai perdere il lavoro. Premuto mentre un lavoro si sta avviando, annulla l'avvio. **Non è l'arresto di emergenza**: in
caso di pericolo premi il fungo sul rover.

Se compare *FERMA: il rover non ha ancora risposto, la richiesta si ripete*, **il rover potrebbe essere ancora in
movimento**: premi il fungo. La dashboard continua a chiedere l'arresto, mostra *In pausa* solo dopo la risposta del
rover e fino ad allora non lo fa ripartire (*il rover non ha ancora risposto alla richiesta di arresto*). **Controlla
sempre a vista che le ruote siano ferme**: la risposta dice solo che il rover ha ricevuto la richiesta.

### Guida manuale con il joystick

Se al computer è collegato un controller PS4 o PS5, in alto compare l'icona del joystick e in basso a destra, sopra
la bussola, il pulsante **Guida con il joystick**.

1. Premi **Guida con il joystick** e conferma: il lavoro in corso va in pausa e lo stato diventa *Guida manuale*.
2. Tieni premuti **L1 e R1** (i due tasti dietro, in alto): stick destro avanti/indietro, stick sinistro per sterzare.
   Se lasci L1 o R1 il rover si ferma.
3. Premi **Termina guida manuale**: il rover si ferma e spegne i motori. Con **Riprendi** il lavoro continua da dove
   si trova il rover: i punti che hai già passato guidando a mano non vengono rifatti. Se a mano hai portato il
   rover alla fine del lavoro (o alla base durante un rientro), il lavoro è concluso e il rover resta fermo.

Fuori dalla guida manuale toccare il controller non fa nulla. **All'inizio della guida manuale lo sterzo può muoversi
da solo verso il centro, anche senza L1 e R1**: nessuno deve essere vicino alle ruote.

### Se la dashboard si scollega

Se il computer perde il collegamento con il rover (WiFi, programma chiuso) per più di 3 secondi, il rover riceve la
richiesta di fermarsi e spegnere i motori, ripetuta finché risponde. Quando il collegamento torna compare l'avviso con
l'ora della richiesta: **non è la conferma che le ruote siano ferme, guarda il rover**. Dopo la risposta lo stato è
*In pausa*; il rover **non riparte da solo**: premi **Riprendi**.

### Avvisi

![Avvisi: arresto di emergenza, lavoro non completato, lavoro completato](img/operatore-avvisi.jpg)

- **Arresto di emergenza** (rosso): è stato premuto il fungo o è scattata una sicurezza. Il rover è
  fermo e la dashboard non mostra pulsanti: controlla il rover e sblocca il fungo a bordo. La dashboard
  non può riattivarlo.
- **Guasto** (arancione): il rover segnala un problema e dice quale, per esempio *Guasto: il GPS non
  risponde*. Chiama il tecnico.
- **Lavoro completato** (verde) e **Lavoro non completato** (rosso, con il motivo): restano finché non
  premi **Chiudi**. Un lavoro interrotto da un arresto di emergenza o da un guasto non si riprende: va
  avviato di nuovo.

## Problemi comuni

| Cosa vedi | Cosa fare |
| --- | --- |
| *Non collegato* | Il rover non è collegato. Controlla che sia acceso e che il computer sia sulla rete del rover. Se il problema resta, chiama il tecnico. |
| *Avvio in corso* per più di qualche minuto | Il rover non riesce ad avviarsi: chiama il tecnico. |
| *Arresto di emergenza* | Controlla il rover, poi sblocca il fungo a bordo. Il lavoro interrotto va avviato di nuovo. |
| *Guasto* | Leggi l'avviso e chiama il tecnico. |
| *Guida manuale* | Qualcuno sta guidando il rover a mano: la dashboard non mostra pulsanti finché la guida manuale non finisce. |
| *RTK float* o *GPS senza RTK* | La posizione non è abbastanza precisa: aspetta qualche minuto all'aperto prima di avviare il lavoro. |
| *IN ATTESA DEL VIDEO* | La camera non invia immagini. Controlla che sia accesa; se il problema resta, chiama il tecnico. |
| *Il piano ha elementi incompleti* | Finisci di disegnare l'elemento segnato con il punto interrogativo rosso. |
| *Nessun lavoro sul rover* (sopra i pulsanti) o *nessun lavoro caricato* | Prepara il lavoro e caricalo: *Pianifica* → **Carica sul veicolo**. |
| Riquadro giallo con un messaggio del rover | Leggi il motivo: il rover non ha eseguito il comando o segnala un problema. Toccalo per chiuderlo. |
| *il rover non ha risposto* o *Il rover non è collegato* | Controlla che il rover sia acceso e in rete, poi riprova. Se il problema resta, chiama il tecnico. |
| Avviso sulla distanza dal bordo (Perimetro) | Riduci la *Distanza dal bordo*. |
| Serve cambiare un'impostazione (video, collegamento, lingua...) | Chiama il tecnico: le impostazioni sono nascoste di proposito. |
