# Changelog — QGroundControl per il rover MEDEA

Modifiche del fork `IntelligentSystemsLabUTV/qgroundcontrol`, ramo `medea-hmi`, rispetto a
QGroundControl **v5.1.5** (commit upstream `3a67d31`). Il fork è la dashboard (HMI) del rover agricolo
autonomo del progetto MEDEA (Tor Vergata DICII – DAUSY, con CREA-IT).

Guide d'uso: [guida per l'operatore](guida-operatore.md), [guida per il tecnico](guida-tecnico.md).

## Principi seguiti

- **Utenti finali:** agricoltori che non usano ROS. Le prime schermate devono essere semplici e in
  italiano; tutto ciò che è tecnico sta dietro la **modalità avanzata** (modalità tecnico).
- **Nascondere, non cancellare:** le funzioni per droni non sono state rimosse dal codice. Tornano
  visibili scegliendo un altro veicolo in *Impostazioni → Generali → Preferenze veicolo* o attivando la
  modalità avanzata. Così il fork resta vicino a upstream e gli aggiornamenti a nuove versioni di
  QGroundControl generano meno conflitti.
- **Seguire il tipo di veicolo:** dove possibile l'interfaccia si adatta al tipo del veicolo collegato
  (o a quello scelto per la pianificazione), come già fa upstream. Un drone collegato a questa versione
  continua a vedere i propri comandi.
- **Codice di upstream:** stile, Fact System, null-check sui veicoli e Conventional Commits come da
  `AGENTS.md`. Le funzioni nuove hanno test unitari.

---

## 2026-12-01

### Guida manuale: il controller è attivo solo in guida manuale

**Perché.** Nella prima prova sul rover, dopo la calibrazione, il controller è rimasto attivo fuori dalla guida manuale:
il pannello lo spegneva solo quando la modalità cambiava, e la casella *Attiva* e la finestra dopo la calibrazione
potevano riaccenderlo. Il bridge ignora gli stick fuori dalla guida manuale, ma un pulsante con un'azione assegnata
avrebbe potuto mandare un comando. La barra scriveva *Sì (guida manuale)* guardando solo l'impostazione.

**Cosa.** `RoverManualDrivePanel` accende il controller solo quando comincia la guida manuale e, fuori da quella, lo
spegne chiunque lo abbia acceso. Non lo riaccende mai da solo: né mentre la guida manuale sta finendo, né se lo spegne
QGroundControl (per esempio perché non è calibrato). `RoverJoystickIndicator` guarda anche la modalità. Con il rover
collegato `JoystickComponent` nasconde *Attiva* e non propone di attivare il controller. Per gli altri veicoli non
cambia nulla.

### Nessun crash alla chiusura dopo aver tolto un Lavoro in campo

**Perché.** Sul portatile del rover il programma è andato in crash alla chiusura. La mappa di Qt conserva puntatori
semplici alle viste aggiunte con `addMapItemView` e li usa quando viene distrutta: `FieldWorkMapVisual` distruggeva le
sue due viste senza toglierle dalla mappa.

**Cosa.** `FieldWorkMapVisual` toglie le viste con `removeMapItemView` prima di distruggerle.

### Sempre in italiano

**Perché.** Sul portatile, con il sistema in inglese, anche la dashboard era in inglese.

**Cosa.** `AppSettings::defaultLanguage()` è l'italiano, qualunque sia la lingua del computer (l'inglese nei test). Non
c'è più la voce *Sistema*; una lingua scelta a mano resta. I nomi sulla mappa seguono ancora la lingua del computer.

## 2026-11-18

### Lavoro in campo: voltate e rientro oltre la fine delle file sotto le ruote

**Perché.** Controllando le ruote del rover (carreggiata 1,29 m, passo 1,08 m) lungo i lavori di 300 campi casuali,
in alcuni campi con un lato obliquo una voltata o il rientro lungo la capezzagna passavano sulla punta di una fila
(fino a 0,25 m dentro la fascia). Due cause: la voltata partiva oltre la fine della **linea della passata**, ma le
file accanto, dove passano le ruote, con il lato obliquo finiscono più in là; e partiva anche solo 0,5 m (o 0) dopo,
mentre le ruote stanno 0,54 m avanti e dietro il centro e, sterzando su tutti e due gli assi, si spostano di lato
appena il rover gira.

**Cosa.** `farthestEnd` considera ogni fila di coltura (anche quelle non lavorate) entro mezza carreggiata più mezza
fascia dalle passate che la voltata attraversa, una voltata a goccia compresa la parte che sporge; voltate e rientro
cominciano e finiscono 0,6 m oltre (`kWheelClearance`). Nei 300 campi: nessuna ruota sulle file fuori dalle passate
(prima 5 campi); 9 campi con capezzagna stretta ora sono rifiutati con la capezzagna necessaria; i 300 lavori sono
costruiti dal vero `path_planner`; nessun rientro del bridge passa sulle file. Test `_testUTurns` aggiornato (tratto
dritto di 3,1 m: 0,6 + 2,5).

## 2026-11-15

### Guida: Torna alla base mostra prima la strada sulla mappa

**Perché.** L'operatore deve vedere da dove passerà il rover prima che si muova.

**Cosa.** *Torna alla base* chiede al rover la strada che farebbe da dove si trova e la disegna in azzurro,
inquadrandola tutta; in basso **Conferma rientro** e **Annulla** (FERMA resta). Mentre il rover lavora la strada
viene chiesta di nuovo ogni 2 s. Protocollo: `MAV_CMD_REQUEST_MESSAGE(DEBUG_FLOAT_ARRAY)`, risposta in messaggi
`DEBUG_FLOAT_ARRAY` `RTL_PATH` (punti in metri dalla base). Se il ritorno non è fattibile il rover lo rifiuta con
"Ritorno automatico non disponibile, pilotarlo a mano". `MedeaRoverJobStatus::returnPreview`; test
`MedeaRoverJobStatusTest::_testReturnPreviewCoordinates`.

### Lavoro in campo: campi casuali per provare il rover

`FieldWorkComplexItemTest::_dumpRandomFields` (solo con `MEDEA_FIELD_DUMP=<json>`): campi casuali con i waypoint
del Lavoro in campo, per `medea_bridge/tools/return_check.py` (senza ROS) e `return_sim.py` (simulatore).

### Guida: la mappa segue il rover prima che arrivi al bordo

**Perché.** La mappa si spostava solo quando il rover usciva dallo schermo o finiva sotto un angolo degli strumenti:
il rover restava a lungo vicino al bordo, anche sotto il riquadro *Lavoro* (che non è tra gli "inset" della mappa), e
ogni tanto la mappa saltava.

**Cosa.** `FlyViewMap.qml` (`recenterNeeded`): con un rover la mappa si ricentra appena il rover esce dal 40% centrale
della vista. Dopo uno spostamento a mano della mappa restano i 10 secondi di attesa di serie.

### Lavoro in campo: le file che causano l'avviso arancione sono cerchiate sulla mappa

**Perché.** L'avviso "dopo alcune voltate il rover ha solo N m di capezzagna per raddrizzarsi" non diceva quali
voltate: con il campo di *Base* e i valori di serie sono solo due (i passaggi da un gruppo di file al successivo,
negli angoli del campo), ma bisognava indovinarlo.

**Cosa.** `FieldWorkComplexItem::shortRunIns` (ingressi nelle file raggiunti con meno di 3 m dritti dopo la voltata),
disegnati in `FieldWorkMapVisual.qml` come cerchi arancioni quando il lavoro è selezionato; il testo dell'avviso lo
dice. Test in `FieldWorkComplexItemTest`.

### Guida: FERMA c'è anche quando i motori sono accesi e lo stato dice Pronto o In pausa

**Perché.** Lo stato mostrato viene da ciò che il bridge capisce dai log del rover. Se sbaglia (rover in movimento,
stato *Pronto*), il pulsante FERMA non c'era e il bridge lo rifiutava ("nessun lavoro in corso").

**Cosa.** `RoverJobControls.qml`: FERMA visibile anche con il rover armato negli stati *Pronto* e *In pausa*. Nel
bridge FERMA non viene più rifiutato: manda sempre `pause` (facoltativa senza lavoro in corso) e `arm(false)`.

### Pianifica: la home resta dove è stata messa quando si sceglie un modello di piano

**Perché.** In *Pianifica* si mette la home con un clic sulla mappa (i modelli di piano si abilitano solo dopo), poi si
sceglie un modello (*Lavoro in campo*, *Percorso*, *Perimetro*): la home si spostava da sola, 30 m a nord del centro
della mappa. Ci si accorgeva dello spostamento disegnando il campo (pulsante *Base*), quando compare la linea dalla
home al primo punto. Succede anche in QGroundControl di serie con i modelli per droni.

**Causa.** Ogni modello (`PlanCreator::createPlan`) comincia con `PlanMasterController::removeAll()`, che ricrea anche
l'elemento delle impostazioni di missione e quindi cancella la home appena messa; al primo elemento inserito
`MissionController::_setPlannedHomePositionFromFirstCoordinate` ne inventa una nuova, 30 m a nord della prima
coordinata (qui il centro della mappa).

**Cosa.** `PlanCreator::_removeAllKeepPlannedHome()`: svuota il piano e rimette la home che c'era. La usano tutti i
modelli (anche Survey, Corridor Scan, Structure Scan e il piano vuoto). *Cancella* continua a togliere anche la home.

**Test.** `PlanMasterControllerTest::_testPlanCreatorKeepsPlannedHome` (tutti i modelli del rover); a mano con
l'interfaccia: home in un angolo della mappa, *Lavoro in campo*, *Base*: la home non si muove.

## 2026-11-11

### Lavoro in campo: comincia e finisce nello stesso punto, ritorno lungo la capezzagna

**Perché.** *Torna alla base* andava dritto dall'uscita dalle file alla base: su terreno che nessuno ha controllato
(una recinzione, un fosso). Il rover deve tornare solo dove può andare: il lavoro e la strada fatta all'andata.

**Cosa.** Il lavoro comincia e finisce nello stesso punto della capezzagna, sulla linea della prima passata, e finisce
lungo la capezzagna della partenza oltre la fine di tutte le file (dopo una voltata sulla passata più vicina se l'ultima
finisce dall'altra parte). Il bridge registra la strada dell'andata e, a lavoro finito o con *Torna alla base*, la
rifà al contrario, prendendo se serve il tratto in capezzagna come scorciatoia.

### Lavoro in campo: entrare nelle file dritti e finire fuori dal campo

**Perché.** Nel simulatore *Torna alla base* a fine lavoro faceva un giro sopra le file (il lavoro finiva all'inizio
della prima fila rivolto verso il campo) e le file non sembravano dritte: uscito da una voltata il rover ondeggia per
qualche metro e la voltata finiva esattamente all'inizio della fila, quindi entrava nella fila ancora storto. Con
0,35 m di scarto una ruota tocca già la fascia della fila che il rover scavalca.

**Cosa.**

- Il lavoro comincia in capezzagna con un tratto dritto prima della prima fila; ogni voltata ha prima e dopo un
  tratto dritto in capezzagna, fino a 4 m, quanto ci sta lasciando la voltata a 0,65 m dal bordo del campo.
- Il lavoro finisce in capezzagna dal lato della partenza, rivolto fuori dal campo.
- Avviso arancione (non bloccante, gli errori restano rossi) se dopo una voltata restano meno di 3 m per
  raddrizzarsi; nelle statistiche *Dritto prima delle file*.
- La conferma di *Torna alla base* dice che il rover prima finisce la fila ed esce dal lato della partenza.
- Provato l'11/11 con QGroundControl vero (Xvfb) sul simulatore: campo dell'utente con capezzagna 8 m, *Torna alla
  base* a metà della prima fila → fine fila, voltata, fila di ritorno, uscita in capezzagna, base; nessuna ruota sulle
  file.

### Lavoro in campo: voltate che il rover può seguire

**Perché.** Nel simulatore un lavoro in campo si fermava dopo un minuto con "Lavoro interrotto: rover fuori
traiettoria" e la traccia mostrava giri completi e angoli stretti. Il planner del rover (`trackify`) unisce ogni
coppia di waypoint con archi e tratti dritti: dalle direzioni stimate dai punti vicini, nelle voltate campionate ogni
metro, aggiungeva giri di 360° (967 m di traiettoria per un lavoro di 164 m), che calpesterebbero le file e su cui il
rover si ferma. Il rientro alla partenza aveva poi due angoli vivi (74° e 106°), impossibili per il rover.

**Cosa.**

- Ogni waypoint del Lavoro in campo porta in `param4` la **direzione esatta del percorso** (gradi bussola), anche
  nelle voltate (`FieldWorkComplexItem::_waypointYaw`, nuovo metodo virtuale `_waypointYaw` di
  `TransectStyleComplexItem`, NaN per gli altri pattern come prima). Con queste direzioni il planner segue le voltate
  a pochi centimetri.
- **Rientro alla partenza** come una voltata in capezzagna (a U o a goccia, oltre l'estremità più lontana delle file
  in mezzo), poi lungo la prima passata: niente più angoli vivi. Avviso nuovo se non sta nel campo.
- Le voltate (anche *A U saltando file*) vanno oltre l'estremità più lontana delle file che scavalcano.
- **Voltate automatiche = a U saltando file** quando le passate sono più vicine di due raggi; nuova scelta *A goccia*
  (le voltate automatiche di prima). *A U saltando file* resta per i piani già salvati.
- *Raggio di sterzata*: minimo 1,2 m (il rover non gira più stretto di circa 1 m e il planner vuole margine).
- Aprendo un `.plan` il percorso del Lavoro in campo viene ricalcolato invece di riusare i waypoint salvati.
- **Velocità di serie 1,8 km/h (0,5 m/s)** invece di 2,8 km/h, per il Lavoro in campo e per le statistiche della
  missione: nel simulatore, con voltate di 2 m, lo scarto massimo dalla traiettoria scende da 0,84 m a 0,37 m (il
  rover si ferma oltre 1 m).
- Test: `_testWaypointHeadings` (la corda tra due waypoint sta a metà delle loro direzioni), voltate automatiche che
  saltano file, capezzagna per le voltate a U e a goccia.

Il bridge, dalla sua parte, passa queste direzioni al rover, usa archi a 0,9 volte la voltata più stretta e rifiuta un
lavoro se il percorso calcolato dal rover si allontana di più di 1 m dal disegno.

---

## 2026-11-08

### Collegamento con il rover via ROS 2, sicurezza e guida manuale

**Cosa.**

- *Impostazioni → Telemetria → Emit heartbeat* (`sendGCSHeartbeat`) è nascosto e quindi sempre acceso
  (`QGCCorePlugin::adjustSettingMetaData`).
- Nessun joystick è abilitato all'avvio: `joystickEnabledVehiclesIds` è nascosto, quindi vuoto a ogni avvio.
- Barra in alto del rover MEDEA: niente batteria; al suo posto `RoverJoystickIndicator.qml` (solo se un joystick è
  collegato, verde mentre guida il rover; la pagina mostra modello e batteria del controller).
- Schermata Guida: `RoverManualDrivePanel.qml` (in basso a destra), con *Guida con il joystick* (conferma, poi
  modalità 5 del rover), istruzioni L1+R1, barre di velocità e sterzo, *Termina guida manuale*. Il joystick viene
  abilitato per il veicolo solo mentre il rover è in *Guida manuale*.
- *Guida con il joystick* è disattivato, con un avviso, finché il controller non è stato calibrato: QGroundControl
  non manda `MANUAL_CONTROL` da un joystick mai calibrato, nemmeno da un gamepad che la pagina dà per "Pronto".
- *Torna alla base* compare solo quando il rover ha un punto di partenza (`Vehicle.homePosition` valida: il bridge
  manda `HOME_POSITION` dall'avvio del primo lavoro); prima il bridge lo rifiutava con un messaggio.
- Dopo la prima prova con PS4 e PS5 veri:
  - il "modo radiocomando" di ogni joystick (`JoystickSettingsV2/<nome>/transmitterMode`) è nascosto, quindi sempre 2
    (`QGCCorePlugin::adjustSettingMetaData`): il PS5 era stato calibrato in modo 1 e guidava avanti e sterzo con lo
    stesso stick;
  - crash di QGroundControl staccando il controller con la pagina *Configura → Joystick* aperta
    (`JoystickConfigController` teneva il puntatore al joystick cancellato da `JoystickManager`): ora si azzera con
    `QObject::destroyed`;
  - pannello *Guida con il joystick* sopra la bussola (prima la copriva);
  - *Torna alla base* nascosto anche quando il rover è già entro 2 m dalla base (come il bridge, `job.at_home_m`);
  - icona del rover sulla mappa in scala (1,5 m, misurata sulla mappa con `fromCoordinate`), mai più piccola di una
    freccia leggibile né più grande di un quarto della mappa; prima restava grande a ogni zoom e copriva le file.
- Dopo la seconda prova: la pagina *Configura → Joystick* non mostra più la scelta *Modalità 1-4* (confondeva, e il
  modo è comunque sempre 2; resta per i radiocomandi); per un rover la Plan View non propone più **Survey** e
  **Scansione corridoio** (modelli e pattern per droni, `QGCCorePlugin::planCreators` e `complexMissionItemNames`):
  restano Lavoro in campo, Percorso, Perimetro e Nessun modello. I piani salvati con un Survey si aprono ancora.
- Traduzioni italiane; `MedeaRoverFirmwarePluginTest` controlla i nuovi indicatori.

**Perché.**

- Il bridge (ora un nodo ROS 2 sulla Jetson, repository `medea_hmi`) ferma il rover quando QGroundControl smette di
  mandare l'heartbeat: se il tecnico lo spegnesse, il rover non partirebbe o si fermerebbe subito.
- Il rover non ha una scheda che misura le batterie: l'indicatore mostrava sempre un valore sconosciuto.
- Guida manuale decisa con il CREA (D11): il controller sta al laptop, e deve comandare il rover solo quando
  l'operatore lo ha chiesto esplicitamente, mai per un tocco accidentale.

**Come si prova.** `bin/medea.sh` del repository `medea_hmi` (simulatore del rover + bridge + QGroundControl) e un
controller PS4/PS5 collegato al PC; `bin/bridge_sim.sh drive` mostra i comandi che arrivano al rover (procedura nella
[guida per il tecnico](guida-tecnico.md#guida-manuale-con-il-joystick)).

---

## 2026-10-26

### Lavoro in campo nella Pianificazione

**Cosa.**

- Nuovo modello di piano e pattern **Lavoro in campo** (`FieldWorkComplexItem`, primo tra i modelli per
  i rover): il rover lavora lungo le file di una coltura, con le voltate in capezzagna.
  - **Campo** disegnato sulla mappa o preso dal rover: *Angolo dal rover* aggiunge come angolo la
    posizione attuale del rover (RTK, più precisa della mappa satellitare), *Ricomincia il campo*.
  - **Operatore:** ambiente (campo aperto / serra), coltura (vigneto, frutteto, orticole in pieno campo,
    mais, orticole in serra, personalizzata), tipo di lavoro (mappatura, rilevamento infestanti,
    diserbo, NDVI, NDRE, irrorazione), velocità in km/h (2,8 di serie, massimo 3), direzione delle file
    (parallele al lato evidenziato in giallo), punto di partenza.
  - **Tecnico** (modalità avanzata, *Coltura e rover*): interfila, larghezza della fascia coltivata, file
    per passata, prima fila dal bordo, capezzagna, raggio di sterzata. La coltura propone i primi quattro
    (valori indicativi da confermare con il CREA).
  - **Percorso:** passate alternate al centro delle file scavalcate; capezzagna come fascia lungo ogni
    lato incontrato dalle file (anche obliquo); voltate a U se le passate distano almeno due raggi,
    altrimenti a goccia, campionate circa ogni metro. Se una voltata esce dal campo, se la fascia
    coltivata non lascia spazio alle ruote o se nel campo non entra nessuna fila, il lavoro non si può
    salvare né caricare e l'editor spiega perché.
  - **Statistiche:** file, passate, carreggiata necessaria, tipo di voltata, lunghezza, tempo stimato,
    area. Sulla mappa le file in verde.
  - Al rover arriva un `MAV_CMD_DO_CHANGE_SPEED` con la velocità di lavoro prima del primo waypoint;
    ambiente, coltura e tipo di lavoro restano nel file `.plan`.
- `TransectStyleComplexItem` (upstream): due metodi virtuali (`_entryMissionItemCount`,
  `_appendEntryMissionItems`) per gli elementi di missione che un pattern mette prima del primo waypoint.
- **Fly View:** con il rover e più di 30 punti si vedono solo la partenza e il punto in corso, non
  centinaia di numeri.
- **Test:** `FieldWorkComplexItemTest` (file e voltate a goccia e a U, velocità prima del primo punto,
  capezzagna troppo stretta o troppo larga, fascia troppo larga, preset delle colture, lato obliquo,
  direzione e partenza, salvataggio e caricamento).

**Perché.** Dopo la chiamata con il CREA il percorso nel campo lo calcola la dashboard (sul rover non
c'è un planner): l'operatore deve indicare il campo e la coltura, non i singoli punti. Il Survey di
upstream non conosce file, capezzagna e raggio di sterzata, e le sue passate a zig-zag avrebbero fatto
girare il rover sopra la coltura.

### Lavoro in campo: impostazioni dell'operatore, voltate saltando file, rientro lungo la capezzagna

**Cosa.**

- L'editor ha tre sezioni: **Lavoro** (ambiente, tipo di lavoro, velocità), **Coltura e file**
  (coltura, interfila, *File da lavorare*, prima fila dal bordo, capezzagna, *Voltate*) per l'operatore,
  **Rover** (fascia coltivata, file per passata, raggio di sterzata) solo in modalità avanzata.
- *File da lavorare* (nuovo): le prime N file dal lato giallo, 0 = tutte. Le statistiche distinguono *File
  nel campo* e *File da lavorare*.
- *Voltate* (nuovo): *Automatiche* (come prima) o *A U saltando file*: passate in gruppi intercalati così che
  tutte le voltate siano a U.
- **Rientro lungo la capezzagna:** finita l'ultima passata il percorso torna all'inizio della prima lungo la
  capezzagna (e lungo la prima passata se serve); prima il ritorno alla partenza tagliava in diagonale sul
  campo.
- *Ricomincia il campo* diventa **Cancella gli angoli**, con una riga che spiega come prendere gli angoli
  dal rover.
- Un messaggio nuovo quando una voltata a goccia esce dal lato del campo (prima diceva di allargare la
  capezzagna, che non serviva).
- Test: file da lavorare, voltate saltando file, rientro lungo la capezzagna.

**Perché.** Prova dell'utente: un agricoltore deve poter impostare quante file fare, la capezzagna e il tipo
di voltata senza la modalità tecnico; i dati che dipendono dal rover restano al tecnico. Il rientro in
diagonale sarebbe passato sopra la coltura.

### Schermata Guida del rover: stati, FERMA, avanzamento e avvisi

**Cosa.**

- **Stati del rover** (FirmwarePlugin MEDEA): le modalità diventano gli stati macchina delle regole
  operative del CREA, con nomi pensati per l'operatore: *Pronto*, *Al lavoro*, *In pausa*, *Rientro*,
  *Guida manuale*, *Arresto di emergenza* (prima *Fermo*, *Lavoro*, *Pausa*, *Manuale*, *Emergenza*) e
  due nuovi, non selezionabili: *Avvio in corso* (custom_mode 7) e *Guasto* (8).
- **Barra in alto:** lo stato del rover è una pillola colorata (grigio, verde, blu, giallo, viola,
  arancione, rosso) al posto di *Pronto/Motori accesi* + modalità; in modalità operatore la modalità non
  è più ripetuta accanto. L'indicatore GPS diventa **indicatore di posizione** a parole: *RTK fisso*,
  *RTK float*, *GPS senza RTK*, *Nessuna posizione* (`RoverPositionIndicator.qml`).
- **Pulsanti** (`RoverJobControls.qml`): **FERMA** (rosso, il più grande) al posto di *Pausa* e *Stop*:
  ferma il rover e spegne i motori, il lavoro resta sospeso. Da *In pausa*: **Riprendi**, **Torna alla
  base** e **Termina lavoro** (con conferma; è lo STOP delle regole operative, chiude il lavoro). In
  *Avvio in corso* e *Guida manuale* compare solo una spiegazione; in *Guasto* e *Arresto di emergenza*
  nessun pulsante.
- **Riquadro del lavoro** (`RoverJobPanel.qml`, in alto a sinistra): percentuale e barra di
  avanzamento, punto in corso (*Punto 3 di 12*), distanza e tempo che mancano, velocità in km/h,
  pulsante **Registro eventi** (i messaggi del rover con l'ora). Il registro si apre dentro il riquadro e
  non in una finestra modale, così **FERMA** resta raggiungibile mentre il rover si muove.
- **Avvisi** (`RoverStatusBanner.qml`, al centro): *Arresto di emergenza* e *Guasto* (con il motivo)
  finché durano; *Lavoro completato* e *Lavoro non completato* (con il motivo) finché l'operatore non
  li chiude o non carica un altro lavoro.
- Nuovo `MedeaRoverJobStatus` (C++, `QML_ELEMENT`, un'istanza nella Fly View esposta in
  `globals.roverJobStatusFlyView`): stato macchina, colore, avanzamento sul lavoro caricato (dalla
  posizione di partenza al punto di `MISSION_CURRENT`), tempo rimanente con la velocità media
  dell'ultimo minuto, esito del lavoro da `MISSION_CURRENT.mission_state`.
- **Modalità operatore:** nascosto il pulsante rosso di registrazione video della Fly View.
- **Velocità di crociera** predefinita per le statistiche: 0,78 m/s (2,8 km/h, la velocità delle
  lavorazioni in campo), minimo 0,1 m/s.
- **Test:** nuovo `MedeaRoverJobStatusTest` (stati, distanza percorsa lungo il lavoro);
  `MedeaRoverFirmwarePluginTest` aggiornato per gli 8 stati.

**Perché.** Dopo la chiamata con S. Figorilli (CREA) la dashboard segue gli stati macchina e gli stati
della missione delle sue regole operative, e la gestione del lavoro passa alla dashboard (decisioni in
`docs/integrazione-ros2.md` del repository `medea_hmi`):

- l'operatore deve capire a colpo d'occhio cosa fa il rover: prima c'erano due indicazioni (stato e
  modalità) con parole tecniche, ora un solo stato colorato;
- un solo modo di fermare il rover, che non fa mai perdere il lavoro: con *Pausa* e *Stop* affiancati
  era facile chiudere il lavoro per sbaglio;
- l'arresto di emergenza è il fungo elettrico: la dashboard lo mostra e spiega cosa fare, ma non lo
  comanda; il pulsante rosso rotondo della registrazione si poteva scambiare per un arresto;
- avanzamento in percentuale e lavoro completato/non completato sono richiesti esplicitamente dalle
  regole operative;
- satelliti e HDOP non dicono niente a un agricoltore; "RTK fisso" sì.

---

## 2026-10-20

### Pulsanti del rover nella schermata Guida (FirmwarePlugin MEDEA)

**Cosa.**

- Nuovo **FirmwarePlugin del rover MEDEA** (`src/FirmwarePlugin/MedeaRover/`): lo usano i rover e le
  barche MAVLink con autopilota generico, cioè il rover presentato dal bridge Kafka ↔ MAVLink
  (`src/medea_bridge` nel repository `medea_hmi`). Gli altri veicoli generici restano al plugin di base.
  - Modalità riconosciute dal numero (custom_mode 1-6) e mostrate con nomi tradotti: *Fermo*,
    *Lavoro*, *Pausa*, *Rientro*, *Manuale*, *Emergenza*.
  - *Avvia* invia `MAV_CMD_MISSION_START` (o `MAV_CMD_DO_PAUSE_CONTINUE` 1 se il rover è in pausa),
    *Pausa* `MAV_CMD_DO_PAUSE_CONTINUE` 0, *Rientro* `MAV_CMD_NAV_RETURN_TO_LAUNCH`. Il rover si arma da
    solo quando parte.
  - I comandi sono inviati senza il messaggio generico "comando negato": il motivo di un rifiuto arriva
    dal rover come messaggio di errore e compare da solo in alto.
  - Nella barra in alto restano solo GPS e batteria.
- `FirmwarePluginManager`: la classe di firmware "generica" compare una sola volta anche se una factory
  ne gestisce una parte.
- **Fly View:** nuovo pannello `RoverJobControls.qml` in basso al centro, con pulsanti grandi che
  compaiono secondo lo stato del rover. Ci sono *Avvia lavoro* e *Torna alla partenza*, che chiedono
  conferma, poi *Pausa*, *Riprendi* e *Stop*, che agiscono subito.
- **Comandi generici nascosti:** per questo rover `GuidedActionsController.roverJobUI` spegne le azioni
  guidate di QGroundControl e le loro richieste automatiche (*Avvia missione*, *Continua missione*,
  arma/disarma, *Vai qui*). Sono nascosti anche il pulsante *Rientra*, la barra degli strumenti a
  sinistra e il menu *Azioni* (tranne in modalità avanzata) e la finestra *Piano completato*.
- **Plan View:** dopo un caricamento riuscito sul rover il programma passa da solo alla schermata Guida.
- **Barra in alto, modalità operatore:** con un veicolo collegato, toccando lo stato o la modalità non
  si apre più nessun pannello. Per i rover armati lo stato dice *Motori accesi* invece di *In volo*;
  "Flying" ora è tradotto *In volo*, prima era *In movimento*.
- **Test:** `MedeaRoverFirmwarePluginTest` verifica quali veicoli ricevono il plugin e come vengono
  mappate le modalità.
- **Guide:** descrivono il collegamento con il bridge, i pulsanti del rover e le prove con il rover finto,
  con immagini nuove (`operatore-guida.jpg`, `operatore-pulsanti.jpg`).

**Perché.** Nella prima prova con il bridge si vedeva quanto era scomodo il percorso dell'operatore:

- QGroundControl trattava il rover come veicolo generico e i suoi pulsanti davano *Guided mode not
  supported by Vehicle*;
- per partire servivano più passi (armare dal pannello di stato, poi *Avvia missione*);
- toccando la Q, lo stato e la modalità si aprivano tre pannelli diversi, e il menu delle modalità
  era vuoto.

Ora il lavoro si avvia con un pulsante e una conferma, e si vedono solo i comandi utili in quel momento.
Il resto non è cancellato: torna con la modalità avanzata o con un altro tipo di veicolo.

---

## 2026-10-19

### Modalità operatore e modalità tecnico

**Cosa.** La *Advanced Mode* di upstream è ora **spenta a ogni avvio** (non viene salvata). Senza
modalità avanzata l'operatore vede:

- nel menu principale solo **Guida**, **Pianifica** e **Chiudi** (Analizza, Configura e Impostazioni
  sono nascosti);
- gli indicatori della barra in alto (GPS, batteria, modalità, collegamento...) senza la parte
  "espandi" che porta alle impostazioni;
- nella Fly View, il pannello della camera senza l'ingranaggio delle impostazioni (griglia,
  adattamento, ripristino e formattazione della memoria della camera);
- nel pannello Remote ID (se il veicolo lo supporta), gli stati non aprono più le impostazioni;
- nella Plan View: niente scelta firmware/tipo di veicolo, niente sezioni *Predefiniti*, *Punti di
  raccolta* (rally), *Trasforma* e *Impostazioni iniziali della camera*, niente livello *Punti di raccolta*
  nel selettore dei livelli;
- nessuna finestra di domande al primo avvio (veicolo e unità di misura sono già impostati).

La modalità avanzata si attiva dal menu principale **tenendo premuto** sulla scritta della versione
(su desktop anche Shift+clic) e confermando; il messaggio di conferma è stato riscritto per il
personale tecnico. In modalità avanzata compare la scritta rossa "Modalità avanzata" e torna tutto.
Il gesto funziona in ogni build: in upstream stava sulla riga della data, che compare solo nelle build
giornaliere, quindi nelle build di rilascio la modalità avanzata non era raggiungibile.

**Perché.** L'operatore non deve arrivare per caso a impostazioni che possono rendere il rover
inutilizzabile. Si riusa il meccanismo esistente di upstream invece di crearne uno nuovo, e la
pressione prolungata evita attivazioni accidentali (prima su mobile bastava un tocco).

**Dove.** `QGCCorePlugin` (`_showAdvancedUI`, `showAdvancedUIMessage`, `showInitialSetup*`),
`Toolbar/SelectViewDropdown.qml`, `QmlControls/ToolIndicatorPage.qml`, `PlanView/PlanTreeView.qml`
(`rowHeightProvider`), `PlanView/PlanEditLayers.qml`, `PlanView/PlanInfoEditor.qml`,
`FlightMap/Widgets/PhotoVideoControl.qml`, `Toolbar/RemoteIDIndicatorPage.qml`.

**Nota.** Su tablet, prima un tocco sulla versione apriva la modalità avanzata e la pressione prolungata
mostrava le aree touch (debug). Ora la pressione prolungata apre la modalità avanzata; le aree touch
restano disponibili con Ctrl+clic su desktop.

### Nuovi tipi di lavoro: Percorso e Perimetro

**Cosa.** Due nuovi modelli di piano e pattern di missione, disponibili **solo per i veicoli di terra**
(per i droni l'elenco resta quello di upstream):

- **Percorso** (`PathComplexItem`): il rover segue una linea disegnata sulla mappa, tracciata a
  clic o caricata da KML/SHP. Opzioni: *Andata e ritorno* (alla fine torna indietro lungo lo stesso
  percorso), *Ripetizioni*.
- **Perimetro** (`PerimeterComplexItem`): il rover gira lungo il bordo di un'area disegnata sulla
  mappa. Opzioni: *Distanza dal bordo* (il giro viene spostato verso l'interno), *Giri*,
  *Senso opposto*, *Cambia punto di partenza*. Se la distanza dal bordo è troppo grande per l'area,
  l'editor lo segnala e il piano non si può salvare né caricare sul veicolo.

Entrambi generano solo waypoint (`MAV_CMD_NAV_WAYPOINT`): niente camera, niente decollo, niente
estensioni di virata. Insieme ai Waypoint semplici e al Survey ("copertura campo") coprono i lavori
noti oggi: seguire un percorso, controllare il perimetro, seguire dei waypoint.

**Perché.** I pattern di upstream sono pensati per i droni (fotogrammetria, scansione di strutture).
Le classi nuove derivano da `TransectStyleComplexItem`, come Survey e Corridor Scan, quindi
riusano salvataggio nei file `.plan`, statistiche, visualizzazione sulla mappa e caricamento sul
veicolo. Per aggiungere altri tipi di lavoro basta copiarne una.

**Dove.** `src/MissionManager/{Path,Perimeter}{ComplexItem,PlanCreator}.{h,cc}`,
`{Path,Perimeter}.SettingsGroup.json`, `src/PlanView/{Path,Perimeter}{Editor,MapVisual}.qml`,
registrazione in `QGCCorePlugin::complexMissionItemNames/planCreators/createComplexMissionItem`.
Test: `test/MissionManager/{Path,Perimeter}ComplexItemTest`.

Nella visualizzazione comune dei pattern (`TransectStyleMapVisuals.qml`) è stata aggiunta l'opzione
`showTransectPairArrows`: le frecce sulla seconda e sulla penultima passata presuppongono passate di
due punti (Survey) e, su un percorso fatto di una sola passata con molti punti, comparivano lontano
dal tracciato. Percorso e Perimetro le disattivano; per gli altri pattern non cambia nulla.

### Video sempre attivo

**Cosa.** Il video non si può più disattivare:

- la sorgente predefinita è **"Stream video UDP h.264"** sulla porta 5600, quindi il riquadro video
  compare nella Fly View senza configurare nulla;
- dall'elenco delle sorgenti è stata tolta la voce "Stream video disattivato": nelle impostazioni si
  sceglie solo il profilo (UDP h.264/h.265, RTSP, TCP, MPEG-TS, camere USB). Una configurazione salvata
  con il video disabilitato torna alla sorgente predefinita;
- le opzioni *Stream video attivo* e quella che fermava lo stream quando il veicolo viene disarmato
  sono nascoste e forzate (stream sempre attivo, mai fermato al disarmo).

**Perché.** Il video delle camere del rover (RGB e termica) fa parte della dashboard; l'operatore
non deve doverlo attivare e non deve poterlo spegnere per sbaglio. Il tecnico sceglie solo il profilo.

**Dove.** `src/Settings/VideoSettings.cc` (`_setDefaults`, elenco sorgenti) e
`QGCCorePlugin::adjustSettingMetaData`. La sorgente predefinita sta in `VideoSettings` e non nel core
plugin, così un file di override delle impostazioni (vedi la guida tecnica) può ancora cambiarla.

**Verificato** con stream di prova UDP (`gst-launch-1.0`) e RTSP (`mediamtx`). Con il decoder
automatico uno stream H.264 in profilo *high* non veniva mostrato, in profilo *baseline* sì: chiedere
che le camere inviino H.264 baseline o main.

### Traduzioni

- Tradotti in italiano tutti i testi nuovi (Percorso, Perimetro, messaggio della modalità avanzata) e
  due impostazioni video presenti nel codice di v5.1.5 ma assenti dal catalogo
  (*Latenza jitter RTP*, *Riconnessione automatica se si perde lo stream*).

### Test e strumenti

- Nuovi test unitari: `PathComplexItemTest` e `PerimeterComplexItemTest` (generazione dei waypoint,
  andata e ritorno, ripetizioni e giri, distanza dal bordo anche troppo grande, punto di partenza e
  senso, salvataggio e caricamento).
- Test di interfaccia di upstream (`test/QmlUITests`) adattati: girano con la configurazione di serie
  (veicolo offline PX4 multirotore, scala 100%, nessun veicolo preferito, modalità avanzata), perché
  l'interfaccia da drone che verificano esiste ancora; il test del cambio lingua usa l'italiano, dato
  che il cinese non è più compilato; il test delle impostazioni video si aspetta l'opzione "disabilita
  al disarmo" nascosta. Nuovo test `TopLevelViewsTest::_testOperatorModeHidesTechnicianViews`.
- Il controllo ortografico `typos` (solo inglese) esclude `docs/medea/`, scritto in italiano, come già
  le altre documentazioni non inglesi; l'hook usa `--force-exclude` perché l'esclusione valga anche per
  i file passati da pre-commit.

---

## 2026-10-19 — commit precedenti

### Rover come veicolo predefinito (`d1711d1ba`)

**Cosa.**

- Veicolo preferito e veicolo per la pianificazione offline: **Rover** con firmware MAVLink generico.
- Velocità di crociera per le stime di durata della missione: 1 m/s (era 15 m/s, valore da aereo).
- Connessione automatica a Pixhawk, radio SiK e LibrePilot disattivata; restano UDP (usata dal futuro
  bridge Kafka → MAVLink) e RTK GPS.
- Con "Rover" come veicolo preferito sono nascoste le pagine *ADSB Server* e *Remote ID* e le
  impostazioni di altitudine guidata, raggio di loiter, transizione VTOL, decollo obbligatorio e
  atterraggi multipli.
- Per i veicoli di terra: niente pulsanti Decollo/Atterra nella Fly View; griglia della telemetria con
  velocità, distanza da casa, tempo e distanza percorsa (senza altitudine e velocità verticale); nella
  Plan View le statistiche della missione al posto del profilo del terreno; i modelli Survey e Corridor
  Scan non inseriscono più il decollo.

**Perché.** Il veicolo è un rover di terra: le funzioni per droni confondono l'operatore. Sono
nascoste e non rimosse (vedi i principi).

### Unità europee e scala dell'interfaccia (`456382808`)

**Cosa.** Metri, km/h, ettari, °C e grammi indipendentemente dalla lingua del sistema; nomi delle
unità di velocità traducibili; scala dell'interfaccia al 115%; mappa centrata sull'Italia al primo avvio.

**Perché.** Utenti italiani, spesso su tablet o PC all'aperto: valori leggibili senza configurare nulla.

### Lingue (`3c90c9a27`)

**Cosa.** Menu delle lingue ridotto a Sistema, English, Français, Italiano, Español; tolta la voce di
debug della pseudo-localizzazione.

**Perché.** Solo le lingue utili al progetto (tradotte o da tradurre). Il rumeno non esiste in
QGroundControl e andrebbe tradotto da zero.

### Traduzione italiana (`d8d614e10`, `28e7f737e`)

**Cosa.** Traduzione a mano di tutte le parti visibili agli utenti: interfaccia principale,
impostazioni, comandi di missione, valori di telemetria, collegamenti, mappe. Le parole chiave di
ricerca delle impostazioni hanno l'italiano e l'inglese. Restano in inglese la configurazione dei
veicoli PX4/ArduPilot, la sezione Analizza e i nomi propri (RTK, GPS, Pixhawk...).

**Perché.** I cataloghi italiani di upstream erano vuoti (solo testo inglese sincronizzato da Crowdin).

**Attenzione.** Il bot Crowdin di upstream modifica spesso i file `.ts`: aspettarsi conflitti quando si
aggiorna a una nuova versione di QGroundControl.

### Nota sul fork nel README (`a06d379b8`)

Indica la versione di upstream da cui parte il fork.
