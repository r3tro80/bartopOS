# bartopOS 2.1 — collaudo release

Il candidato Beta 14 + Update 8 è stato approvato dal manutentore sul bartop. I test automatizzati della release non sostituiscono le prove dal vivo su altri backend.

## Controlli ripetibili

Eseguire dalla radice del repository:

```sh
node tests/unit.js
python3 tests/static.py
```

Risultati attesi della release: 111 gruppi JavaScript, 53 componenti QML raggiungibili, zero errori statici.

## Smoke test per nuove installazioni o upgrade

- Installazione pulita e aggiornamento dalla 2.0: conservare le preferenze, verificare valori validi e fallback; controllo Home/Platform Page, slot indipendenti, Preview, video/audio/logo e icone thumbnail.
- Home: avvio con focus sulla casina e solo Menu/Settings; scendere sul primo gioco disponibile e verificare titolo raccolta in Focus. Provare raccolte vuote/disabilitate, formati diversi e ritorno da Settings/Game Details.
- Grid: passare da Wide/Tall/Square a Box Art e cambiare piattaforma, anche con artwork a proporzioni miste; verificare assenza di sovrapposizioni, focus, badge preferiti e avvio/ritorno.
- List: cinque larghezze e tre allineamenti, cuore, focus con testo lungo; in Full lanciare direttamente, in split Select → Play game → Launch. Controllare anche Toggle favorite, Back e media.
- Wheel: speculare destra/sinistra e tutte le dimensioni, due glow, 100/40% al centro/vicini, fade in scorrimento. Media con e senza video, screenshot multipli, fallback logo, titolo fisso; descrizioni lunghe, opzioni disattivate, audio, sfondo, scanline.
- Home/Grid/List/Wheel: sosta del mouse a 15% superiore/inferiore della viewport, velocità crescente e stessa cadenza del controller al bordo. La Home deve partire sotto la barra sistemi effettiva. Provare arresto ai limiti, cambio input, uscita zona, rotella, drag, cambio vista, filtri e guida.
- Game Details e MediaView: focus Play, cuore, Back e selezione media/relativi; guida contestuale, nessun shortcut preferiti duplicato in Game Details. Confermare il ritorno corretto dalla galleria e dal gioco.
- Tutti i temi: badge Home/Grid in Focus, cuore titolo Accent, contorni media e glow coerenti; verificare Porcelain corallo, scanline e resa media.
- Pacchetto installabile: estrarre in bartopOS, verificare theme.cfg 2.1, assenza file di sviluppo e presenza licenza/risorse. Avviare Pegasus e provare almeno un gioco per vista.

---

## Storico del collaudo (archivio)

# bartopOS 2.1 Beta 14 — collaudo candidato release

- Grid: con il mouse fermo vicino al bordo inferiore sopra/sulla guida, attendere circa 250 ms; la griglia deve avanzare per righe. Fare lo stesso in alto, subito sotto i filtri. Avvicinare il puntatore agli estremi per aumentare la velocità, uscire dalla zona per fermare l'avanzamento. Ripetere in Wide/Tall/Square/Box Art, con ultima riga incompleta, 3–8 colonne e titoli sì/no.
- List: testare sosta in alto e in basso nella colonna giochi, passaggio dalla selezione bloccata (click) allo scroll intenzionale, primo/ultimo gioco. Il pannello info/azioni/media non deve provocare scroll. 
- Wheel: ripetere su entrambi i lati, Small/Medium/Large. Sosta in prossimità della dissolvenza superiore/inferiore, scroll lento e rapido, focus centrale coerente con titolo e media; scroll fermo quando si esce dalla zona. Controllare show help on/off.
- In tutte le viste: tenere il mouse fermo oltre 5 secondi, verificare che lo scroll non si interrompa per la dissolvenza puntatore; usare joystick/tastiera durante lo scroll, cambiare sistema, aprire filtri/Go to/galleria/Settings, trascinare scrollbar, utilizzare rotella, uscire dalla finestra e disabilitare mouse. Il controller si arresta e non riparte senza movimento reale. Controllare click normale, nessun salto al bordo causato da delegate riciclati, nessun accesso involontario ai filtri al primo gioco.
- Favoriti: cuore Grid (anche Box Art) Focus in tutti i temi, disco 60% con contrasto esistente; Home/List/Wheel/Game Details sempre Accent. Dimensioni immutate.
- Ripetere Grid/Box Art test Beta 13 (in particolare Wide/Tall/Square verso Box Art e cambio SNES/Vector), verifica settings legacy e rientro Home.
- 103 gruppi JavaScript superati, 53 QML verificati staticamente con zero errori rilevati. Il collaudo sul vero Pegasus/Qt5 rimane necessario prima della release.

---

# bartopOS 2.1 Beta 13 — collaudo pre-release

- PRIORITÀ Box Art: partire in Wide, aprire Settings, passare a Box Art, tornare, selezionare un sistema mai aperto. Ripetere da Tall e Square, e passando tra SNES (copertine orizzontali/verticali), PC Engine e Vector/Arcade (flyer). Controllare righe senza sovrapposizioni e senza vuoti anomali, formato originale, focus allineato e titolo leggibile. Scorrere avanti/indietro; provare 3–8 colonne, titoli sì/no, filtri, preferiti, salto alfabetico e ritorno da gioco. Provare cambio sistema rapido durante il caricamento, collezione vuota, immagini mancanti, e ritorno a Wide/Tall/Square. Le celle hanno altezza uniforme per sistema, le immagini mantengono le proprie proporzioni; uno spazio non occupato in una singola cella mista è normale.
- Wheel: media sopra, titolo alla stessa quota durante lo scorrimento veloce, anche con asset di proporzioni diverse o assenti. Provare Show media/Show description separatamente e insieme, cuore e metadati sempre presenti se disponibili, descrizioni corte/lunghe, cambio gioco durante lo scroll della descrizione, posizione Wheel speculare. Conferma avvia direttamente; non deve più esserci On game select in Wheel Settings. Home/Grid conservano la propria opzione.
- Preferiti: Grid e Home, tutti i formati e temi (anche Porcelain), badge leggibile e proporzionato all'area effettiva, click non intercettato; List cuore Accent. Collezione Home attiva con titolo Focus al 100% anche nella prima riga.
- Aggiornamento: usare una copia delle preferenze 2.0 e 2.1 beta, provare valori legacy, sconosciuti, chiavi mancanti, valori numerici fuori limite; i valori compatibili restano validi, quelli fuori dominio non rompono il menu. Vecchia azione Wheel ignorata. Verificare anche installazione pulita.
- Test automatici: 100 gruppi JavaScript superati, 52 QML verificati staticamente, zero errori rilevati. Il collaudo visuale sul cabinato è ancora necessario prima della release.

---

# bartopOS 2.1 Beta 12 — collaudo pre-release

- Home: partire a freddo con focus sull'icona casa; premere giù una volta e verificare contorno e pillola del primo gioco immediatamente. Destra deve andare al secondo, giù alla prossima raccolta utile. Ripetere dopo passaggio a un sistema, dopo Settings e dopo avvio gioco. Provare prima raccolta vuota/disabilitata, nessuna raccolta, formati Wide/Tall/Square/Box Art, ripristino di un indice non iniziale e puntatore.
- Home: titolo attivo Accent al 100% anche sulla prima riga e durante scroll al bordo inferiore; focus gioco invariato, titoli e giochi inattivi ancora sfumati. Provare tutti i temi e ripetere navigazione per raccolte correlate in Game Details.
- Wheel: stesso gioco e stesso sfondo, attivare scanline e confrontare Game Details, Wheel e List; verificare resa della texture con schermo 1280×1024, posizione a sinistra/destra e asset assenti, non sopra UI o media. Wheel con Screenshot/Fanart/None; senza scanline e con scanline, verificare la righina in Porcelain sopra Help Buttons, anche con guida nascosta. Lo sfondo deve fondersi gradualmente ai quattro bordi della pagina. Il diverso ritaglio artwork dovuto allo sfondo esteso è intenzionale.
- Porcelain: Focus corallo #E64545, entrambi i glow, pillole, focus e cornici media; Accent invariato. Cuore vuoto text 40%, pieno Accent; fallback titolo senza media/box/logo, anteprima Box Art. Negli altri temi verificare gli stessi ruoli.
- Ripetere smoke test beta 10–11 per settings, migrazione, scroll veloce Wheel, filtri, media, gallery, avvio gioco e ritorno. 95 gruppi JavaScript e 50 QML verificati staticamente; nessuna prova di rendering o playback reale senza Pegasus. Non promuovere a release stabile finché il collaudo sul cabinato non è completato.

---

# bartopOS 2.1 Beta 11 — collaudo

- Con lo stesso gioco, confrontare scanline Wheel e Game Details (asset e opacità identici; il fondo Wheel conserva trasparenza e sfumatura proprie). Attivare/disattivare scanline, cambiare gioco/sistema, Screenshot/Fanart/None; controllare che non resti una texture vecchia o un bordo vivo.
- Nel tema Porcelain verificare se la righina sopra Help Buttons permane con sfondo attivo/disattivo, e scanline attive/disattive. Nessuna correzione specifica introdotta.
- Verificare entrambi i glow, Animate highlight Yes/No, renderer software e logo mancante. Porcelain rubino; negli altri temi il colore segue focusBorder. Cuore Accent e bordo dei media invariati. Provare cambio tema in entrambe le modalità.
- Verificare livelli 100/40/25/15/9/5/2% a riposo e uscita quasi invisibile durante scroll veloce, su entrambe le posizioni Wheel e tutte le dimensioni. Ripetere i controlli Beta 10.
- 93 gruppi JavaScript superati; verifica statica: 49 QML raggiungibili, zero errori rilevati. Rendering, playback e confronto visivo sul cabinato restano da verificare.

---

# bartopOS 2.1 Beta 10 — collaudo

- Background Wheel: avvio a freddo, passare da List a Wheel, selezionare sistemi A/B/C mai visitati e tornare indietro; ogni gioco deve mostrare il proprio sfondo già al primo caricamento. Scorrere rapidamente e fermarsi; nessun asset precedente, nessun fondo vuoto se disponibile. Provare Screenshot/Fanart/None, asset mancanti e software/OpenGL. Centro al 15%, lati e angoli a zero; Show scanlines solo sfondo e solo se selezionato.
- Wheel: Highlight type Oval glow/Logo glow, Animate highlight Yes/No, prova logo trasparente (glow più ampio), titolo senza logo, renderer software (ripiego ovale). In scroll continuo controllare arco arrotondato, opacità 100/60/38/25/15/8/4% a riposo e uscita trasparente; Small/Medium/Large e posizione sinistra/destra.
- Titolo stabile in alto, prova 1941: Counter Attack e 18 Wheeler: American Pro Trucker, titoli corti/lunghi e tutte le modalità List e Game Details. Cuore vuoto 40%, pieno Accent; click e tasto preferiti sincronizzati.
- Wheel combinazioni Show description/Show media: metadati sempre visibili se presenti; Show media No nessun decoder e opzione audio assente, riattivare ripristina scelta audio. Video incluso anche se Home/Grid hanno Allow video thumbnails No. Sequenza screenshot/video/screenshot invariata.
- Settings: verificare ordine General/Home/Grid/List/Wheel/Game Details/Advanced, slot disabilitato lascia comunque le preferenze Home, pulsante Preview e ripristino focus. Audio/logo condizionali a video; scanline Wheel condizionale a background. Passare tra viste preservando focus e valori.
- Migrazione Beta 09: valori globali video ereditati separatamente; modificare Home e verificare Grid e Wheel invariati e viceversa. Provare thumbnail video, audio, hide logo, box art, titoli Home/Grid e raccolte correlate. Game Details background video/audio e List devono restare invariati.
- 91 gruppi di test JavaScript e 49 QML verificati staticamente; playback, rendering reale, caricamento a freddo e performance del glow da collaudare sul bartop Windows. Scroll per sola posizione mouse non implementato.

---

# bartopOS 2.1 Beta 09 — collaudo

- Entrare in Wheel dalla barra: verificare alone ovale pieno, più luminoso al centro e senza anello, solo quando la Wheel ha focus. Provare Animate highlight Yes/No e tutti i temi.
- Con più di 13 giochi, fermarsi lontano dagli estremi: controllare fino a sei loghi sopra e sotto, compressione verticale, sovrapposizione lieve, scala 0,8 e arco speculare. Provare Small/Medium/Large e Wheel a sinistra/destra. Tenere premuto joystick: nessun taglio evidente ai bordi, il logo uscente è quasi invisibile. Controllare i primi/ultimi titoli, collezioni brevi, filtri e salto alfabetico.
- Mouse: verificare che cliccare/puntare i loghi nelle posizioni curve attivi il gioco corretto, anche in caso di sovrapposizione; rotella e filtri invariati. Nessuno scroll automatico per posizione.
- Screenshot e Fanart come sfondo: centro 15%, trasparenza sui quattro lati e angoli, nessun bordo. Provare asset mancanti, None, passaggi rapidi e renderer software. Il fallback Fanart resta quello già implementato.
- Cuore titolo: provare Wheel, List, Game Details, modalità Details/Game Title/Game Logo (e Hide in Game Details: nessun nuovo titolo), titoli lunghi, tutte le palette. Click e comando preferiti devono essere sincronizzati anche con filtro Favorites, rimozione dell'ultimo elemento e barra Play. Nessuna modifica alle tile Grid.
- Ripetere verifica video Beta 08. 87 gruppi JavaScript e controllo statico di 49 QML superati; il rendering e il playback reali richiedono Pegasus Windows sul cabinato.

---

# bartopOS 2.1 Beta 08 — collaudo

- Selezionare una piattaforma dalla barra: verificare che il logo centrale non abbia alone finché il focus resta sulla barra o sui filtri. Entrare nella Wheel: alone bianco ben visibile, solo dietro al game selezionato. Disabilitare Animate highlight e verificare alone fisso.
- Scorrere con tastiera, gamepad e mouse; i loghi via via più lontani dal centro devono avvicinarsi al bordo esterno senza tagliare il cuore. Provare Wheel a destra e sinistra, Small/Medium/Large e titoli senza logo.
- Provare video di proporzioni diverse dagli screenshot; durante il caricamento e le dissolvenze non deve comparire alcun rettangolo grande quanto il pannello, né una cornice provvisoria. Il contorno deve comparire assieme al media, sulle sue dimensioni effettive.
- Ripetere i test della Beta 07, anche con renderer software e Grid/List/MediaView. 85 gruppi JavaScript e 46 QML verificati staticamente; playback, focus fisico e grafica da verificare sul cabinet Windows.

---

# bartopOS 2.1 Beta 07 — collaudo

- In Wheel verificare titolo/descrizione sopra e media più grande, centrato nella parte inferiore. Provare descrizione molto lunga, disattivata, risoluzioni diverse, tutte le palette.
- Con almeno tre screenshot di proporzioni differenti e un video controllare: screenshot 1, video dopo circa 1,6 s, screenshot 2, 3 ecc. ogni 3 s, ritorno al primo. Controllare che la cornice segua ogni contenuto e che non rimangano barre dell'immagine durante il video.
- Provare media mancanti, solo logo, solo screenshot, più screenshot senza video, solo video, video corrotto e screenshot non caricato. Nessun autoplay quando il focus lascia la Wheel; nessuna ripresa del decoder in caso di errore nella stessa selezione.
- Cambiare velocemente logo durante caricamento, dissolvenza, video, ultimo screenshot; verificare uscita verso filtri, Settings e avvio gioco. Confermare che Grid, List e MediaView non cambino comportamento.
- Verificare loghi ingranditi, centro della Wheel e cuori raggiungibili via mouse. Non sono state introdotte zone automatiche di scroll.
- 83 gruppi di test JavaScript e verifica statica di 46 QML superati. Il runtime Pegasus/Windows non è disponibile nell'ambiente; verificare dissolvenze, render video e navigazione direttamente sul bartop.

---

# bartopOS 2.1 Beta 06 — collaudo

1. Settings / Platform page / Game View: scegliere Wheel e verificare posizione, tre dimensioni, sfondo, info, descrizione, azione alla selezione. Ritornare alla piattaforma; Grid e List devono restare disponibili e mantenere le loro preferenze.
2. Provare una piattaforma con molti giochi e una con pochi. Verificare che il logo selezionato resti grande e centrale, la navigazione sia verticale e non compaia alcun bordo lampeggiante. Controllare i titoli senza logo.
3. Provare screenshot senza video, screenshot con video, solo video, solo logo, nessun asset; verificare proporzioni e riduzione dello spazio della scheda. Sostare almeno 1,6 secondi prima di avviare il video. Cambiare rapidamente giochi, disabilitare video e audio, provare un video corrotto.
4. Mouse: puntare/cliccare un logo, scorrere tramite rotella, cliccare il cuore senza avviare il gioco. Tastiera/gamepad: tasto Details (Toggle favorite), su/giù, conferma e annulla; verificare guida.
5. Filtri All games/Favorites, tutti gli ordinamenti e salto alfabetico. Rimuovere l'ultimo preferito mentre il filtro Favorites è attivo: compare lo stato vuoto e il focus ritorna ai filtri.
6. Avvio diretto (default) e Show details: ritorno dal gioco, da GameView e dalle piattaforme, con stesso gioco e filtro quando disponibile. Cambiare preferenza Grid/List/Wheel e ripetere.
7. Testare Sidebar e Tabs, tutte le palette e la risoluzione 1280x1024; le proporzioni media e la posizione dei cuori vanno confermate sul bartop. Controllare anche la Preview Home della Beta 05.

Controlli automatici: 80 gruppi JavaScript e verifica statica 45 QML superati. Non eseguito il runtime Pegasus.

---

# bartopOS 2.1 Beta 05 — collaudo

- In Settings / Home page, selezionare Preview con freccia destra dopo la collection 5 e confermare, oppure fare click sul pulsante.
- Provare cinque, tre, una e zero collection abilitate. Verificare che siano rappresentate solo quelle attive nell’ordine configurato e nel formato Wide/Tall/Square/Box Art. Verificare il limite con uno o due giochi.
- Chiudere con Back, conferma o freccia della finestra: focus sul pulsante Preview; sinistra torna alla collection 5 senza cambiare spunte.
- Aprire la finestra in Sidebar e Tabs a 1280x1024 e altre risoluzioni. Controllare che tutte le righe siano visibili e non tocchino la guida, che il puntatore non possa attivare controlli sottostanti o la barra sistemi e che la Home effettiva non sia modificata.
- 76 gruppi di test JavaScript e verifica statica di 44 QML superati; collaudo grafico e runtime sul bartop necessario.

---

# bartopOS 2.1 Beta 04 — collaudo

- Settings / Home page: verificare che le frecce di Collection type e Number of games showcased siano perfettamente allineate.
- Verificare che preview e didascalia siano centrate nel pannello, più distanziate dalle opzioni, senza box e che non si sovrappongano alla guida pulsanti.
- Provare i quattro formati in Sidebar e Tabs, anche a risoluzioni ridotte.
- 74 gruppi JavaScript e controllo statico di 44 QML superati; verifica grafica da eseguire sul bartop.

---

# bartopOS 2.1 Beta 03 — collaudo

- In Settings / Platform page / Grid Thumbnail confrontare tutte e quattro le icone con quelle di Home page; verificare selezione, contrasto e leggibilità in Sidebar e Tabs.
- Ripetere i controlli Beta 02; nessuna modifica prevista alle preferenze o alla navigazione.
- 74 gruppi di test JavaScript e controllo statico di 44 QML superati; resa grafica da verificare su Pegasus.

---

# bartopOS 2.1 Beta 02 — collaudo

- Controlli automatici: 74 gruppi JavaScript e verifica statica di 44 QML superati.
- In Sidebar e Tabs verificare che On game select rimanga al primo posto e non esista più la riga Enable collection.
- Con mouse: passare sui numeri per consultare le opzioni, cliccare il numero per commutare la spunta. Con joystick/tastiera: sinistra/destra per selezionare e conferma per commutare.
- Verificare che disattivando uno slot spariscano tutte le tre opzioni e la preview, senza azzerare le preferenze. Riattivarlo, verificando che ritornino.
- Verificare che il cambio slot non modifichi le spunte, che le cinque spunte siano indipendenti e che il focus resti sul selettore quando si disattiva uno slot.
- Anteprima: nessun box esterno, titolo e miniature allineati a sinistra, provare tutti e quattro i formati e le palette.
- Tornare in Home e verificare che siano visibili soltanto le collection abilitate. Il test grafico e della navigazione fisica richiede Pegasus sul cabinet.

---

# bartopOS 2.1 Beta 01 — collaudo

Controlli eseguiti: 74 gruppi di test JavaScript (incluse nuove verifiche di migrazione, limiti indipendenti e modelli condizionali), verifica statica Python di 44 componenti QML e risorse. Pegasus con QtQuick e il compilatore/linter QML completo non sono disponibili nell'ambiente: la prova di caricamento effettivo, grafica e navigazione va effettuata sul bartop.

1. Chiudere Pegasus, fare backup del tema 2.0 e sostituire completamente la cartella bartopOS. Non cancellare il database per provare la migrazione.
2. Settings / Home: verificare On game select per primo; selezionare tutti gli slot con mouse e joystick, controllare che ogni valore rimanga indipendente.
3. Disattivare uno slot centrale, tornare in Home, verificare compattazione e assenza di focus fantasma. Riattivare e controllare che i valori siano conservati.
4. Provare due slot dello stesso tipo con conteggi diversi, ad esempio 5 e 20; verificare il limite, lo scorrimento e l'avvio del gioco selezionato.
5. Confrontare Wide, Tall, Square, Box Art e l'anteprima, incluse copertine mancanti, favoriti, titoli nascosti e scroll con mouse.
6. Verificare che Box Art non avvii video in thumbnail, come in Grid.
7. Testare Sidebar e Tabs a 1280x1024 e risoluzioni diverse; verificare che Collection type resti sulla stessa riga. Provare le sette palette e il passaggio da mouse a tastiera/gamepad.
8. Disabilitare tutti gli slot: messaggio Home e possibilità di tornare ai Settings. Riattivare almeno uno slot.
9. Verificare ritorno in Home dopo Settings e dopo avvio gioco, con voce selezionata e scrollbar.
10. Su copia di configurazione nuova: cinque slot attivi con 20 giochi e formati Wide/Wide/Tall/Square/Square, On game select = Show details.

Per rollback, ripristinare il backup del tema e, se necessario, quello della configurazione.

---

# bartopOS 2.0 — verifica finale

Il manutentore ha confermato il funzionamento di tutti i fix della Beta 21, inclusi i nuovi loghi. La 2.0 mantiene esattamente il comportamento collaudato. Per ripetere localmente i controlli automatici: `node tests/unit.js` e `python3 tests/static.py`.

Installazione completa: eseguire un backup del vecchio tema, sostituire la cartella bartopOS e mantenere le preferenze Pegasus. Grid, Blue, Sidebar, mouse Arrow e media nella modalità List sono i default per una configurazione nuova.

La cronologia di collaudo seguente è conservata come riferimento: per opzioni o comportamenti modificati, valgono sempre le indicazioni del fix più recente.

---

# bartopOS 1.1 Beta 1 — installazione e collaudo Windows

## Installazione reversibile
1. Chiudi Pegasus e fai una copia della cartella del tema originale e, prudenzialmente, della configurazione Pegasus.
2. Estrai lo ZIP. Contiene una cartella `bartopOS`, con theme.cfg, theme.qml e le sottocartelle.
3. Inserisci quella cartella in `%LOCALAPPDATA%\pegasus-frontend\themes\` (oppure `config\themes\` vicino all'eseguibile se usi la modalità portatile). Per provarla senza sovrascrivere l'originale, rinomina la cartella estratta `bartopOS-beta1`; il nome mostrato in Pegasus è ancora bartopOS, quindi sposta temporaneamente l'originale fuori da themes per evitare ambiguità.
4. Avvia Pegasus e seleziona il tema nelle impostazioni. Non occorre installare Node, Python o moduli QML aggiuntivi per utilizzare il tema, se Pegasus Qt 5 supportava già quello originale.
5. Per tornare alla 1.0: chiudi Pegasus, sposta la beta e rimetti la cartella originale. Le nuove chiavi non sono essenziali per la 1.0.
Riferimento: https://pegasus-frontend.org/docs/user-guide/installing-themes/

## Riprodurre il freeze isolando una variabile alla volta
| Test | Procedura | Atteso |
|---|---|---|
| 1 Base | General > Allow video thumbnails = No; navigare 15–30 minuti con joystick, anche velocemente | Nessun freeze; poster statici |
| 2 Video | Stessa libreria e percorso con Allow video thumbnails = Yes; alternare tap rapidi e pause di 1–3 secondi | Riproduzione al termine del delay; nuova sessione solo a focus stabile (Beta 17) |
| 3 Box Art | Impostare Grid Thumbnail = Box Art, poi ripetere | Copertine statiche |
| 4 Filtri | Alternare All games / Favorites, ordinare per title/genre/publisher/rating anche dal menu header, ricerca trattini/parentesi e zero risultati | Modelli statici barra; nessun salto fuori indice |
| 5 Alfabetico | Page Up/Down in collezioni vuote, con un titolo, con molti titoli e numeri/simboli | Salti finiti, simbolo # |
| 6 Codec | Sosta su giochi senza video, video locale valido, file mancante o corrotto (su copia della libreria di test) | Poster o messaggio di errore; nessun crash |
| 7 Scheda | Entra/esci dai dettagli, apri galleria, scorri foto/video, cambia preferiti | Nessuna riproduzione parallela non richiesta |
| 8 Emulatore | Avvia e chiudi un gioco, prova anche da scheda annidata | Ripristino selezione/schermata |
| 9 Temi | Verifica colori, scanline, audio, loghi, 1280×1024, tutte le modalità | Aspetto sostanzialmente invariato |
| 10 Durata | Naviga per almeno 30 minuti e controlla Gestione attività (RAM, GPU, CPU; annotare andamento) | Nessuna crescita anomala o freeze |

Se il freeze permane, annotare: versione esatta di Pegasus, versione di Windows, driver GPU, nome del gioco/collezione, posizione o comando, modalità Grid Thumbnail, Allow video thumbnails, e se l'app risulta “Non risponde” o si chiude.

## Modalità debug
In Settings > Advanced, imposta **Debug mode = Yes** (di default No), poi torna alla home. Il log QML emette messaggi con prefisso `[bartopOS]`: cambi schermata, direzione/indice prima di navigare, nuovo indice, gruppo alfabetico, stop/start/error video, lancio e ripristino. Cerca tali messaggi nel log di Pegasus nella cartella di configurazione indicata sopra; il nome del log varia in base alla build. Se non compaiono, controlla il modo in cui quella build cattura console.log.

Se il freeze si ripresenta, raccogli le ultime righe del log prima di riavviare e, facoltativamente, uno screenshot della Gestione attività. I log possono contenere titoli e percorsi locali delle risorse: oscura ciò che non vuoi condividere. Riporta Debug mode a No dopo il test per non generare log eccessivi.

Interpretazione: se l'ultima riga è “video stop” o “video start” e l'app non risponde, vale la pena indagare il backend multimediale; se è “grid move” senza il nuovo indice, indagare modello, delegate/rendering o effetti; non è una dimostrazione di causalità. Un timeout QML funziona soltanto se l'event loop continua a elaborare eventi.

## Test automatici inclusi (facoltativi, per sviluppatori)
Dalla cartella bartopOS:
```text
node --check utils.js
node tests/unit.js
python tests/static.py
```
Il test Node esegue helper e alcuni handler con oggetti simulati, non Qt. Python verifica risorse e grafo statico. Per il rilascio sono passati 10 gruppi Node e la verifica statica. Il test QML di sintassi parziale con parser Qt 5 disponibile è descritto nell'audit. Qt Multimedia, gioco reale e GPU Windows non sono stati eseguiti nell'ambiente di preparazione.

## Collaudo aggiuntivo Beta 2 — input fisici

Applicare la patch solo dopo avere installato la Beta 1. Chiudere Pegasus e sovrascrivere i file della patch rispettando i percorsi interni (estrarre direttamente nella cartella bartopOS). Non è necessario rimuovere file preesistenti. Conservare una copia della Beta 1.

1. In home, griglia, header, dettagli, galleria e impostazioni verificare joystick a emulazione tastiera, tastiera, gamepad 1 e gamepad 2: direzioni, conferma, annulla, filtri, dettagli, cambio collezione, Page Up/Down. Verificare anche la lista verticale se utilizzata.
2. A parità di selezione, muovere mouse, trackball e spinner; provare trascinamento, rotellina in entrambe le direzioni e click. Nessuno deve spostare la selezione, far scorrere una vista, avviare un gioco o acquisire il focus. Il cursore deve essere invisibile sopra il tema.
3. Verificare che un cambio di collezione e il menu header conservino ordinamento e preferiti e che Page Up/Down salti per lettera, senza alcun TextInput o tastiera virtuale.
4. Avviare un emulatore e testare trackball/spinner nel gioco: la patch non modifica i dispositivi o la configurazione dei giochi.
5. Se uno spinner/trackball genera eventi da tastiera/gamepad, configurarlo nel sistema o nell'encoder come dispositivo di puntamento, oppure rimuoverne le associazioni a comandi di Pegasus. QML non può distinguere in modo affidabile eventi identici provenienti da periferiche differenti.

I test statici e i test JavaScript sono ripetibili con i comandi precedenti; non sostituiscono le prove sulle periferiche reali in Windows. Nella Beta 2 il primo test delle regex verifica ancora il riuso dell'helper per genere/produttore, non una ricerca testuale.

## Beta 3 — verifiche svolte

- `python tests/static.py`: 30 QML raggiungibili, 11 viste protette, nessun errore statico; nuova architettura e selettore verificati.
- `node tests/unit.js`: 11 gruppi superati, inclusi scelta piattaforma/Grid/List, ritorno Home e salto delle raccolte vuote; simulazioni JavaScript, non test del focus Qt dal vivo.
- Tentativo di caricamento di tutti i QML mediante QQmlComponent (libreria Qt 5.15.15 locale): nessun errore di sintassi rilevato prima della risoluzione degli import. Impossibile completare istanziazione: moduli QML QtQuick, QtMultimedia, QtGraphicalEffects, QtQml.Models e plugin Pegasus non presenti nell'ambiente. Non è stato eseguito Pegasus, né testata la resa dello shader o la riproduzione Windows.
- Installazione: chiudere Pegasus, spostare la cartella Beta 2 fuori da themes come backup e sostituirla con la cartella bartopOS del nuovo ZIP. Non sovrascrivere lasciando componenti QML obsoleti.

### Collaudo prioritario nel cabinato

1. Home: focus iniziale su Home; destra/sinistra e conferma per aprire un sistema; barra compatta e sistema attivo colorato.
2. Dalla griglia: Su dalla prima riga raggiunge i controlli; Su di nuovo raggiunge la barra; Giù percorre la direzione opposta. Provare anche collezioni vuote e raccolte tutte disabilitate.
3. Cambiare sistema dalla barra e tramite tasti Pegasus precedente/successivo; controllare modello, indici, cambio rapido, preferiti e ordinamento.
4. Indietro dalla griglia: Home, barra grande. Home dal sistema: stesso comportamento. Provare dettagli, lancio emulatore e rientro.
5. In Settings > Platform page cambiare Grid/List: confermare, uscire e controllare entrambe le visualizzazioni. Restyling lista escluso da questa beta.
6. Verificare angoli copertine con tutti i tipi di thumbnail, video attivo/non attivo, temi e risoluzione 1280x1024. Su backend software la copertina rimane rettangolare.
7. Testare tastiera e gamepad; muovere mouse, spinner e trackball in modalità puntatore: nessuna azione sul tema.
8. Eseguire navigazione rapida per almeno 15-30 minuti, con video disabilitati e poi attivati. Controllare eventuali messaggi shader/QML, RAM/GPU/CPU e freeze. Conservare il log Pegasus in caso di anomalie.

## Beta 4 — verifiche e prova nel cabinato

- Controlli statici: 30 QML raggiungibili, 11 viste senza interazione di puntamento, nessun errore statico.
- Test JavaScript: 12 gruppi superati, compresi avvio one-shot, rifiuto delle conferme duplicate, annullamento prima del dispatch e rollback in caso di eccezione.
- Nessun test runtime Pegasus/Windows eseguito. Il caricamento vero di MAME non è simulato dai test.
- Provare Settings e GameView sotto la barra, Su per raggiungerla e Giù per rientrare; controllare ritorno Home/Griglia, filtri, dettagli, galleria e scelta Grid/List.
- Selezionare Play game, osservare la barra che sale e il titolo/Loading; l'avvio viene richiesto dopo 260 ms. Provare anche un gioco con più file, errore di avvio e rientro dal gioco. Non è garantito che un tema possa restare sopra la finestra fullscreen di MAME o coprire lo schermo nero generato dall'emulatore.
- Se Pegasus resta visibile dopo una richiesta di avvio fallita, il recupero automatico dell'overlay è previsto dopo 20 secondi quando l'applicazione è attiva. Inviare il log in caso di anomalie.
- Tentativo di caricamento QQmlComponent con Qt 5.15.15: tutti i 30 QML hanno raggiunto la risoluzione degli import senza errori di sintassi rilevati; impossibile completare l'istanziazione a causa dei moduli QtQuick/QtMultimedia/QtGraphicalEffects e Pegasus assenti nell'ambiente.

## Beta 5 — verifica e collaudo

- `python tests/static.py`: 31 QML raggiungibili, 11 viste protette, 24 riferimenti statici a risorse, nessun errore. Contratti aggiunti per clipping, geometria e contorno condiviso.
- `node tests/unit.js`: 12 gruppi superati, inclusa modalità di avvio diretto senza timer, oltre alla modalità Loading opzionale.
- Tentativo di caricamento QQmlComponent con Qt 5.15.15: tutti i 31 QML hanno raggiunto la risoluzione import senza errori sintattici rilevati. Impossibile completare l'istanziazione a causa dei moduli QtQuick/QtMultimedia/QtGraphicalEffects e Pegasus assenti; nessun avvio reale di Pegasus/Windows o MAME, né collaudo dello shader.
- Sul cabinato: impostare General > Animate highlight = Yes. Verificare che lampeggi solo il focus corrente, in Home, griglia, barra sistemi, icone Home e Settings; entrando nei contenuti il focus deve spostarsi, l'icona della pagina aperta deve conservare il cerchio.
- Verificare artwork molto larghi/alti, Box Art, Dynamic Wide/Tall/Square, video disattivati/attivati, raggio 12 e bordo 2 vpx. Nessuna immagine deve fuoriuscire. Se persistono angoli vivi, verificare backend grafico e log ShaderEffect; backend software può mostrare clip rettangolari.
- Show launch loading = No: avvio diretto, nessuna pausa artificiale. Con Yes: comportamento Beta 4. La schermata del tema non può garantire copertura della finestra nera di MAME dopo che Pegasus passa in background.
- Prova di durata: 15–30 minuti con e senza video, monitorando RAM/GPU/CPU e log per eventuali regressioni.

## Beta 6 — verifica e collaudo

- `python tests/static.py`: 31 QML raggiungibili, 11 viste protette, 28 import locali, 23 riferimenti a risorse; nessun errore statico. Contratti aggiunti su colore, presenza dei contorni, sistemi trasparenti e misura condivisa del layout.
- `node tests/unit.js`: 12 gruppi superati, incluso aggiornamento piattaforma senza trasferire il focus.
- Tentativo di caricamento QQmlComponent con Qt5.15.15: tutti i 31 QML raggiungono la risoluzione import senza errori sintattici rilevati. Istanziazione e runtime bloccati per assenza QtQuick/QtMultimedia/QtGraphicalEffects e plugin Pegasus.
- Sul cabinato: General > Animate highlight = Yes. Confermare più sistemi in sequenza: il contorno deve rimanere sulla barra; Giù deve entrare nella pagina. Verificare anche la selezione del medesimo sistema e l'uso rapido durante il caricamento.
- Controllare che il bordo alterni bianco e colore di accento a opacità piena, che tutte le voci navigabili abbiano un contorno e che i loghi chiusi appaiano senza riquadro.
- Aprire 1941: Counter Attack (e altri titoli con copertine molto alte o larghe). Verificare il margine fra la copertina e la riga Play/Favorite/Back nella schermata dettagli, anche dopo aver navigato fra le raccolte e ritornato alla riga azioni.
- Provare griglia, elenco, impostazioni, galleria, avvio gioco e rientro. Nessun runtime Windows/Pegasus eseguito qui.

## Beta 7 — verifica e collaudo

- `python tests/static.py`: 31 QML raggiungibili, 11 viste protette, 28 import locali, 23 riferimenti a risorse; nessun errore. Verifiche strutturali aggiunte su stati del focus, colore del tema e sincronizzazione titolo/bordo.
- `node tests/unit.js`: tutti i 12 gruppi superati.
- Tentativo di caricamento QQmlComponent Qt 5: 31 QML raggiungono la risoluzione import senza errori di sintassi rilevati; istanziazione completa impedita dai moduli QML mancanti. Nessun test runtime reale in Pegasus/Windows o verifica visiva.
- Sul cabinato, attivare Animate highlight: scorrere i sistemi senza confermare (bianco pulsante); confermare un sistema (bianco/accento), spostarsi su un altro sistema (bianco pulsante sul nuovo cursore). Ripetere con Home e Settings.
- Scendere nei contenuti: verificare filtro, ordinamento, Indietro e impostazioni (bianco pulsante); verificare il bordo delle copertine e la capsula del titolo, che devono variare colore insieme. Provare Home, grid Box Art e Dynamic e i consigliati nei dettagli.
- Disattivare Animate highlight: contorni statici e capsule del titolo accentate come prima. Controllare che la navigazione da tastiera/gamepad e l'assenza di input mouse non siano cambiate.

## Beta 8 — risultati e collaudo Windows

- `python tests/static.py`: 31 QML raggiungibili, 11 viste protette, 28 import locali, 23 riferimenti a risorse, zero errori statici. Aggiunti contratti per respiro, titolo, pulsanti, galleria e 24 nomi icone.
- `node tests/unit.js`: 13 gruppi superati, compresi codici controller 10/11 e simulazione estratta di apertura/chiusura gallery con ordine e indici media.
- Qt 5.15.15 QQmlComponent: tutti i 31 QML raggiungono la risoluzione import senza errori di sintassi rilevati; istanziazione bloccata dai moduli QtQuick/QtMultimedia/QtGraphicalEffects e Pegasus mancanti. qmllint non disponibile effettivamente (qtchooser senza binario). Nessun runtime Pegasus/Windows o collaudo video/grafico eseguito.
- Backup e installazione: chiudere Pegasus, spostare la cartella bartopOS attuale fuori dalla cartella themes e sostituirla con quella del nuovo ZIP. Non sovrascrivere: il pacchetto contiene file rinominati e non contiene più i vecchi asset.
- Con Animate highlight = Yes: selettore bianco a respiro, capsula del titolo accentata e sincronizzata. Home e Settings attivi devono conservare solo lo sfondo accentato quando il focus si sposta. Con No: bordo statico e titolo statico. Per confrontare la variante A modificare `property bool breatheTitle: true` in `false` in Global/ItemBorder.qml, chiudere e riaprire Pegasus.
- GameDetails: Play accentato solo con focus, preferito e Indietro trasparenti; icona Indietro della stessa misura della griglia. Verificare che il cambio di preferito non alteri il focus.
- Gallery con 1, 2, 8, 9 e più media: apertura dal riquadro selezionato, sinistra/destra anche ai limiti, pallini per 2–8 e contatore da 9, Su/Giù tra gallery e barra conservando l'indice, Indietro e cambio sistema/Home/Settings. Video: stop quando si lascia il focus e riavvio al rientro, nessuna ripresa temporale garantita.
- Verificare entrambi gli stili help Gamepad e Arcade e i tasti fisici (compresi i non mappati). Mouse/spinner/trackball via puntatore non devono comandare il tema.
- Prova di durata almeno 15–30 minuti con e senza video, monitorando RAM/GPU/CPU e log. In caso di problemi inviare le righe del log Pegasus; non attribuire questa release a una correzione dimostrata del freeze senza collaudo.

## Beta 9 — collaudo

- Controlli statici: 31 QML raggiungibili, 11 viste protette, 28 import locali, 24 riferimenti statici alle risorse; zero errori.
- Test JavaScript: 15 gruppi superati, inclusa verifica simulata di Back senza modifica di pagina, cronologia e collezione, e ingresso/uscita dalla freccia Settings.
- QQmlComponent Qt 5.15.15: nessun errore sintattico rilevato prima della risoluzione import; mancano i moduli QtQuick/QtMultimedia/QtGraphicalEffects e Pegasus. Non è stato eseguito Pegasus su Windows.
- Collaudo: aprire un sistema; scorrere in Grid e List; selezionare la freccia e provare Back fisico. Il gioco, i filtri e la pagina devono restare selezionati, il focus deve risalire al sistema aperto. Ripetendo Back sulla barra non si va a Home; Home rimane raggiungibile confermando la propria icona.
- Settings: testare Back fisico da categorie e valori; Su dalla prima riga di entrambe le colonne porta alla freccia visibile in alto a destra; conferma porta all'ingranaggio, senza chiudere Settings; Giù dalla freccia torna alla colonna; Sinistra alle categorie. Verificare che gli altri controlli e i valori salvati siano invariati.
- Focus: titolo bianco pulsante e testo nero, con respiro sincronizzato. Provare anche variante A e Animate highlight = No. Verificare che il primo e ultimo riquadro dei sistemi non vengano tagliati.
- Aggiornamento dalla Beta 8: chiudere Pegasus, fare backup, sovrascrivere i file del pacchetto update conservando le sottocartelle; non comporta nuove eliminazioni.

## Beta 10

- 31 QML raggiungibili, 11 viste protette, 28 import locali, 24 riferimenti statici alle risorse; 0 errori statici. 15 gruppi JavaScript superati.
- Qt 5.15.15 QQmlComponent: nessun errore di sintassi rilevato prima della risoluzione import; moduli QML mancanti, nessun runtime Pegasus eseguito.
- Simulazione geometrica con scala lineare vpx=1: a 1280 unità, scheda compatta 149,7 vpx e Home 187,1 vpx; circa 7 e 5 schede intere rispettivamente (se esistono abbastanza collezioni), 10 vpx di spazio fra schede. Ritaglio e posizionamento effettivi da verificare a runtime.
- Collaudo: navigare rapidamente Home/sistemi, anche oltre l'ultimo sistema visibile, verificare gli estremi della lista, la spaziatura e il focus. La capsula del gioco resta bianca durante tutto il respiro, anche con Animate highlight = No e variante A.

## Beta 11 — verifica e collaudo prioritario

- Installazione: chiudere Pegasus, fare backup della Beta 10. Il pacchetto completo contiene bartopOS/; il pacchetto update contiene soltanto file cambiati, da estrarre direttamente nella cartella del tema Beta 10 (con o senza i due fix). Nessuna nuova eliminazione richiesta.
- Controlli automatici: `node --check utils.js`, `node tests/unit.js` (18 gruppi superati), `python tests/static.py` (32 QML raggiungibili, 9 ListView/GridView protette, 28 import locali, 28 riferimenti letterali alle risorse, zero errori). Nuovi test: finestra di miniature per raccolte fino a 1000 elementi, wrap, commit layout e mantenimento dell'indice in simulazione.
- Qt 5.15.15 QQmlComponent: caricamento parziale dei 32 sorgenti fino alla risoluzione import; mancano QtQuick e altri moduli, incluso qrc:/qmlutils fornito da Pegasus. Non è una validazione di tipi/proprietà o un'istanza del tema. Nessun avvio reale Pegasus/Windows/MAME, test GPU, video o verifica visuale eseguiti.

### Prove nel cabinato
1. Home, Grid, List, GameView: attraversare i bordi superiore e inferiore, con pochi e molti elementi, titolo sempre visibile attivo/non attivo; verificare che la sfumatura non copra focus o testo del gioco. Controllare che la guida sia su nero; attivare Hide button help e verificare che la sfumatura di scorrimento resti.
2. General > Settings layout: passare da Sidebar a Tabs; la riga deve restare selezionata. In Sidebar usare Destra per entrare nelle opzioni; in Tabs usare Giù, e Su dalla prima opzione per tornare ai tab. Su dai tab porta alla freccia. Sinistra/destra o conferma cambiano valori. Chiudere e riaprire Pegasus per verificare la persistenza. Provare tutti i temi e i due tipi di icone.
3. MediaView: aprire immagine verticale/orizzontale, video e gioco con 1, 2, 5, 6 e molti media. Verificare bordo squadrato, proporzioni, frecce, contatore, miniature e fondo. Su raggiunge la freccia, Su ancora la barra e Giù rientra alla miniatura; conferma o Back chiudono. Verificare arresto/ripartenza video e un file non disponibile.
4. Mouse/spinner/trackball via puntatore non devono comandare nulla; provare tastiera e entrambi i gamepad. Ripetere stress della griglia per almeno 15–30 minuti con e senza video; annotare RAM/GPU/CPU e log se si ripresenta il freeze.
5. Regolazioni manuali: `GameDetails/MediaView.qml` → `property real backgroundVisibility: 0.15`; `Global/ScrollFade.qml` → `property real fadeHeight: vpx(72)`; `theme.qml` → limite `vpx(260)` di helpFade. Chiudere e riaprire Pegasus dopo le modifiche.

## Beta 11 — Fix 1

- Test statico: 33 QML raggiungibili, 9 viste protette, 28 import locali e 28 riferimenti risorse; nessun errore. Node: 19 gruppi superati; incluso il nuovo test di Home/Settings agli estremi anche con zero sistemi. `node --check utils.js` superato.
- QQmlComponent Qt 5.15.15: letti 33 QML; nessun errore diverso dagli import mancanti. Non è stato possibile istanziare il tema o eseguire il runtime Pegasus/Windows.
- Installazione: chiudere Pegasus e sovrascrivere i file della Beta 11 con l'archivio fix; nessuna eliminazione.
- Grid/Home: scorrere fino ai quattro bordi e saltare per lettera; verificare che la sfumatura Help Buttons mantenga altezza e colore, anche con titoli e video. La selezione può risalire con margine terminale; provare anche 3/8 colonne e copertine alte.
- GameView: attivare Animate highlight; osservare l'intero bordo Play, cuore e Indietro. Giù su Media senza conferma: la locandina deve restare finché è nella zona visibile, poi scorrere naturalmente con i dettagli, senza dissolvenza dovuta al focus. Aprire/chiudere MediaView, verificare video e contatore.
- Settings: verificare entrambe le categorie con testo attivo accentato e sfondo trasparente, focus bianco, opzioni in schede invariate. Provare cambio layout e riapertura.
- Barra: premere ripetutamente sinistra su Home e destra su Settings, anche con gamepad; non deve avvenire alcun salto all'estremo opposto.

## Beta 11 — Fix 2

- `python tests/static.py`: 34 QML raggiungibili, 9 viste protette, 29 import locali, 28 riferimenti risorse, zero errori. Controllo dell'ordine z e dell'indipendenza delle sfumature dal focus.
- `node tests/unit.js`: 20 gruppi superati, incluso allineamento geometrico del gradiente alla guida per vari scroll e dimensioni; `node --check utils.js` superato.
- QQmlComponent Qt 5.15.15: letti 34 sorgenti, import non disponibili; nessun errore diverso dagli import. Nessuna istanziazione completa, esecuzione reale Windows/Pegasus o verifica visiva.
- Aggiornare dal Fix 1, chiudendo Pegasus e sovrascrivendo i file dell'archivio. Nessun file da eliminare.
- Prova principale: con 4 colonne scorrere in alto e in basso, poi orizzontalmente nella stessa riga. Anche in primissima e ultimissima riga, la sfumatura deve mantenere la stessa posizione; deve risultare sopra i riquadri non selezionati e dietro quello selezionato. Il focus deve poter arrivare in basso, fermandosi soltanto davanti alla guida comandi.
- Ripetere con Box Art, diversi numeri di colonne, titoli sempre visibili o nascosti, video attivati e disattivati, filtri senza risultati e guida nascosta. Verificare anche focus dalla barra dei sistemi e salto alfabetico.

## Beta 11 — Fix 3

- Test statico: 34 QML raggiungibili, 9 viste protette, 30 import locali, 28 riferimenti risorse, zero errori. Node: 22 gruppi superati, inclusi raggiungimento dell'ultima raccolta senza wrap, salto delle raccolte inattive e allineamento geometrico delle sfumature Home durante lo scorrimento verticale/orizzontale. Syntax check utils.js superato.
- QQmlComponent Qt 5.15.15: letti 34 sorgenti, import non disponibili; nessun errore diverso dagli import. Nessuna istanziazione completa, esecuzione reale Windows/Pegasus o verifica visiva.
- Aggiornare dal Fix 2, chiudendo Pegasus e sovrascrivendo i file dell'archivio. Nessun file da eliminare.
- Home: provare tutte le raccolte fino all'ultima; ripetere Giù a fine lista, verificare che il focus resti sul gioco e che non ci sia uno scatto di contenuto dovuto al gradiente. Passare orizzontalmente da un gioco all'altro vicino ai bordi superiore/inferiore: solo gioco attivo, video, titolo e contorno devono emergere. Provare anche raccolte vuote/disabilitate, formati Tall/Wide/Square e guida nascosta.
- Verificare che su griglia continui a funzionare il Fix 2 e che nella GameView non siano mutate le raccolte consigliate.

## Beta 12 — verifica e piano di prova

### Controlli effettivamente eseguiti
- Python static.py: 34 QML raggiungibili, 10 viste a tasti protette, 32 import locali, 34 riferimenti letterali alle risorse, 12 funzioni Utils richiamate, zero errori.
- Node: sintassi utils.js valida; 26 gruppi di test superati, inclusi nuovo ordine media, None, limiti capsula, Back verso filtri e modifica provvisoria.
- Qt 5.15.15 QQmlComponent: caricamento parziale dei 34 file. 90 diagnostiche di import mancanti, nessun altro errore rilevato. Non è compilazione o verifica completa di tipi/proprietà. qmllint non disponibile (qtchooser senza binario). Non è stato eseguito Pegasus, Qt scena completa, Windows, MAME, test GPU, input hardware o un collaudo visivo.
- ZIP incrementale rispetto alla Beta 11 Fix 3 e ZIP completo verificati per integrità e corrispondenza byte dei file.

### Prove da eseguire sul cabinato
1. Grid: prima riga senza gradiente superiore con focus; dalla seconda riga sfumatura ripristinata. Ultima riga raggiungibile. Back da metà lista -> Showing; Destra -> Sorting; Giù ritorna alla selezione, Back dai filtri -> barra; freccia visibile -> barra. Provare filtri senza risultati e salto per lettera.
2. Grid Wide/Tall/Square/Box Art: 3–8 colonne, titoli lunghi, primo/ultimo riquadro, prima/ultima riga, PNG 3D trasparenti, poster, scatole quadrate e orizzontali; bordo non tagliato e titolo bianco fisso durante l'intera animazione. Con Animate highlight No, bordo statico. Provare Home e media raccomandati GameView.
3. Settings Sidebar/Tabs: Invio cambia switch/segmento, Sinistra torna alle categorie senza cambiare il valore; opzioni lunghe richiedono conferma di ingresso, frecce SVG, Back annulla e conferma salva; cambio tema con pallini a destra, nome in posizione stabile. Back dai contenuti va all'ingranaggio e Back sull'ingranaggio va a Home. Verificare guida Home e persistenza.
4. List: su/giù scorre, destra entra in Play; sinistra da Play ritorna ai titoli; destra passa al cuore e alla freccia; giù entra nei media, su torna alle azioni. Invio sul titolo o Play avvia direttamente; cuore cambia preferito, freccia torna alla lista. Back dai media/azioni torna alla lista; Back dalla lista ai filtri, poi alla barra. Provare giochi senza cover, dati, media o con molti media, filtro Favorites (rimuovere preferito), cambio piattaforma e ordinamento.
5. List e GameView: screenshot prima dei video, sfondi dopo; galleria con immagini e video verticali/orizzontali, bordi e ritorno al media. In List non parte il video automatico durante la navigazione. Background None non carica immagini di fondo; GameView conserva la propria anteprima video se abilitata. Provare Screenshot/Fanart e Randomize/Blur.
6. Controllare tastiera e due gamepad, mouse/spinner/trackball via puntatore inattivi. Stress di almeno 15–30 minuti con raccolte numerose, monitorare RAM/GPU/CPU e log per freeze o errori QML. Non considerare il freeze definitivamente risolto prima del test.

## Beta 13 — verifica e piano di prova (19 dicembre 2026)

- Static.py: 35 QML raggiungibili, 10 viste protette, 32 import locali, 34 riferimenti risorse e 12 funzioni Utils richiamate, zero errori.
- Node: 30 gruppi superati, compresi migrazione, chiavi indipendenti, modelli Settings condizionali ripetuti, combinazioni di sezioni GameView nascoste e fallback Video. Sintassi utils.js verificata.
- QQmlComponent Qt 5.15.15: letti 35 sorgenti, 88 diagnostiche di import mancanti, nessun altro errore rilevato. Non è compilazione completa o prova di tipi/proprietà, QML runtime Pegasus, Windows, GPU o MAME.
- Integrità ZIP e corrispondenza byte verificate; PreviewPlayer.qml identico alla Beta 12. Nessun file da eliminare.

### Collaudo nel cabinato

1. General: Hide titles in Home, prova Yes/No e verifica capsula selezionata e spazio verticale. In Grid prova Hide titles in Grid View indipendente, con tutte le forme. Riavvia per verificare persistenza.
2. Platform page Sidebar/Tabs: seleziona Grid/List e visita tutte le righe; non deve essere possibile focalizzare quelle nascoste. List density Compact/Normal/Large; Show media Yes/No, anche giochi senza media. In entrambe le categorie che contengono Show media, verificare valori indipendenti.
3. Game details da Home e Grid: prova tutte le quattro modalità Game View con ogni Game Background; verifica titolo bianco, logo mancante, Hide, screenshot/fanart/None/Video, audio solo con Video e scanline assenti con None. Provare video non disponibile, errore rilevabile e galleria. Il bug intermittente schermo nero rimane fuori scope.
4. Prova tutte le combinazioni Show media/Show related games, compresi giochi senza media, editore o genere. Su/Giù deve saltare le sezioni invisibili; Play e Back rimangono raggiungibili; ritorno dalla galleria e dalla barra sistemi.
5. List: Next/Previous letter in ordine titolo, anche salti rapidi; confrontare con Grid. Copertina orizzontale, verticale, quadrata, senza immagini, PNG; allineamento superiore con titolo; riga corrente priva di sfondo quando il focus va sulla barra.
6. Verifica input tastiera/gamepad, assenza comandi mouse/spinner/trackball, entrambi i temi Settings e colorazioni focus. Stress su Windows per 15–30 minuti, con particolare attenzione a freeze e log. Se ricapita audio senza video annotare titolo, percorso video e riproducibilità.

# Beta 14 — verifiche e collaudo

## Eseguiti localmente
- `python tests/static.py`: PASS, 36 QML raggiungibili su 36, 32 import locali, 37 riferimenti risorse, 13 helper utilizzati, 10 viste protette, zero errori statici.
- `node --check utils.js`: PASS.
- `node tests/unit.js`: PASS, 35 gruppi (include migrazioni, modelli condizionali, lancio unico, lookup del gioco al rientro, calcolo fade, ripristino hero).
- Sonda QQmlComponent Qt 5.15.15 per tutti i 36 QML: 89 diagnostiche di import mancanti nell'ambiente locale (moduli Qt/Pegasus), nessun altro errore riportato. Questa è una verifica parziale, non prova del caricamento dell'intero tema.
- ZIP completo e incrementale verificati con test CRC, confronto byte per byte e ricostruzione dalla Beta 13.

## Da verificare sul cabinato Windows (non eseguito qui)
1. Chiudere Pegasus, fare backup della Beta 13, estrarre l'update nella sua cartella sostituendo i file. Il completo è alternativo all'update.
2. Grid: provare Show details e Launch game, anche con Favorites e ordinamento rating; verificare Help Bar, ritorno sullo stesso gioco, Loading on/off e pressione prolungata.
3. Scorrere Grid in tutte le risoluzioni/colonne e forme dei riquadri: la prima riga interamente visibile è intatta; soltanto la riga realmente tagliata è sfumata. Verificare anche la fine della griglia.
4. List: tutte e quattro le modalità; logo mancante; copertine verticali, orizzontali, quadrate e PNG 3D; descrizioni corte/lunghe; media sì/no. Controllare che Play stia subito sotto il blocco effettivo in Details.
5. List: scegliere Screenshot, Fanart e None; verificare scanline condizionali, indipendenza da Game Details, entrambi i layout delle impostazioni.
6. GameView: scendere fino ai suggerimenti e tornare alle azioni con Details, Game Logo, Game Title, Hide; confermare il ritorno in alto anche senza media.
7. MediaView: controllare triangoli, navigazione, contatore e video; non è stata modificata la gestione del decoder.
8. Provare Blue, Amber, Outrun, Miami, Inferno, Electric e controllare contrasto degli elementi attivi; verificare salvataggio al riavvio.
9. Ripetere stress test precedente della navigazione rapida, con e senza video; annotare eventuali freeze o schermi neri. Mouse/trackball/spinner non devono comandare il tema.

## Beta 14 — Fix 1

Eseguiti tests/static.py (36 QML, zero errori), node --check utils.js e tests/unit.js (38 gruppi superati, inclusi tre nuovi test su indipendenza opzioni, routing e ripristino Home). ZIP verificato con confronto rispetto alla Beta 14. Non eseguito il tema in Pegasus Windows.

Sul cabinato: impostare Home/On game select su Launch game e Platform page/Grid/On game select su Show details, quindi invertire le impostazioni. Verificare tutte le raccolte Home, Help Bar, Loading on/off, pressione prolungata, ritorno dalla sessione e apertura dei suggerimenti Game Details. Se la raccolta cambia al rientro, il gioco potrebbe non essere presente.

# Beta 15 — verifiche e collaudo

Eseguiti localmente: `python tests/static.py` (36 QML raggiungibili, 33 import locali, 35 riferimenti a risorse, 14 helper Utils richiamati, 10 viste protette, zero errori); `node --check utils.js`; `node tests/unit.js` (43 gruppi). Nuovi test: identità ROM con percorsi Windows e multidisco; titoli con apostrofi, omonimi; ricostruzione Recommended dopo il riordino; ripristino Arcade da indice errato; salvataggio e ripristino estratti dal tema con collezione e libreria riordinate. Sonda QQmlComponent Qt 5.15.15: 36 QML, 89 diagnostiche di import mancanti nell'ambiente, nessun altro errore riportato; non è una compilazione completa. ZIP completo e incrementale verificati con CRC e confronto dei contenuti.

Collaudo da eseguire su Windows:
1. Arcade: lanciare '88 Games e 720, poi diversi giochi in posizioni di bordo riga; ripetere a 4, 5, 6, 8 colonne, sorting title e publisher, favorites. Annotare gioco atteso e quello ritrovato. Con Debug mode Yes, cercare nel log le righe `save game=`, `restore game=`, `grid restore index=`.
2. Home: avviare giochi da Recommended, Top by Publisher, Top by Genre; verificare che al rientro la raccolta sia la stessa. Da Recently Played/Most Played verificare il gioco corretto anche se la posizione cambia. Riavviare Pegasus normalmente e verificare nuova scelta casuale.
3. Loading Yes: Home, Grid, List e GameView; verificare penombra, scritta Loading... / Please wait, nero prima del MAME e assenza di flash del tema. Con Loading No l'avvio è diretto. Verificare annullamento prima del dispatch e l'eventuale recupero per avvio fallito.
4. Verificare il salto alfabetico originale, salvataggio dei favoriti, gamepad e tastiera. Nessuna prova del freeze o player video eseguita sul cabinato.

## Beta 15 — Fix 1: aggiornamento incrementale
Chiudere Pegasus e sovrascrivere i file omonimi della Beta 15 con quelli dello ZIP di aggiornamento, mantenendo la struttura delle cartelle.

| Prova | Risultato atteso |
|---|---|
| Grid: avviare Aero Fighters dall'ultima riga visibile, tornare da MAME | Stesso gioco, copertina, bordo e titolo interamente visibili |
| Ripetere Grid con 4, 6 e 8 colonne, titoli visibili e nascosti, anche Box Art | Nessun taglio del focus al rientro |
| Home: avviare Hagane dalla quinta raccolta, anche da un elemento più a destra | Stesso gioco nella stessa raccolta; carta interamente visibile |
| Ripetere con Loading attivo/disattivo, rientro sulla prima e ultima riga effettiva | Focus corretto; nessun vuoto fuori della vista |
| Scorrere normalmente dopo il rientro | Sfumature e navigazione invariate |

## Beta 16 — installazione e prove mirate

Sul cabinato con Beta 15 o Beta 15 Fix 1: chiudere Pegasus, fare una copia del tema, estrarre l'aggiornamento nella cartella del tema sovrascrivendo e mantenendo le sottocartelle (lo ZIP completo invece contiene la cartella bartopOS). Non è necessario azzerare le impostazioni.

| Prova | Risultato atteso |
|---|---|
| Arcade, Aero Fighters ultima riga visibile; LaserDisc, Us vs. Them (17 giochi, 4 colonne); Home, Hagane nella quinta raccolta; Loading Yes/No | Stesso focus e intera carta con titolo al ritorno |
| General, Advanced, cambia sette temi | Blue default, Porcelain secondo; etichette rinominate, Debug in Advanced; Yes e Play con glifi a contrasto |
| Porcelain in Home/Grid/List/Game Details/Media/Settings | Sfondo chiaro, focus scuro, capsula scura con testo bianco, help leggibile; Loading nero |
| Grid e List: focus tra i sei valori, conferma, Back e SU | Focus non altera il valore; conferma applica; Back dalla griglia va a filtro attivo, secondo Back alla barra |
| List density e List width (tutti i valori, 4:3 e 16:9) | Densità differenziata, pannello adattato; controlli e titoli leggibili |
| Game Details: seleziona dalla riga produttore e poi dall'ultima riga genere, anche stesso gioco | Sempre ritorno all'hero e focus Play, tutte le modalità Details/Logo/Title/Hide |
| Arcade → suggerimenti C64/NAOMI anche lontani; poi Back | Badge sistema visualizzato, barra auto-posizionata, Back singolo ad Arcade e gioco originale se assente |
| Arcade/Home → suggerimento C64 → Play → ritorno MAME → Back | Rimane nella nuova scheda, poi recupera l'origine |
| Home → dettagli → suggerimento di altro sistema → Back; ripetere con SU e conferma | Back torna alla raccolta Home; SU focalizza sistema suggerito; conferma apre la vista configurata |
| Preferiti e filtri attivi, suggerimento non presente | Ritorno al gioco originario, se presente; altrimenti indice valido |
| MediaView e video thumbnail | Riproduzione e navigazione invariate; verificare tempo di risposta e colori icone |

## Beta 17 — verifica sul cabinato

1. **Guida:** con Porcelain e con un tema scuro, scorrere ciascuna delle cinque raccolte Home anche in orizzontale. Provare Grid, List (20/30/40/50%), Game Details, Media e Settings Sidebar/Tabs. Nessuna striscia opaca o bordo netto sui margini. Verificare anche Hide help buttons.
2. **Rientro:** Captain Tomaday in Neo Geo; LaserDisc con 17 titoli, 4 colonne e Us vs. Them nell'ultima riga incompleta; Arcade con 4/5/6/8 colonne e Home quinta raccolta. Avviare direttamente e tramite Details, con loading sì/no. Al ritorno, prima di muovere il gamepad, bordo e titolo devono essere interi. Nessuno scatto al primo movimento laterale.
3. **Back:** Grid/List -> filtri -> sistemi -> Home -> menu nativo Pegasus; Home contenuti -> icona Home -> menu; Settings -> ingranaggio -> Home. Da suggerimenti Details verificare che Back mantenga la provenienza e la galleria si chiuda prima di uscire.
4. **Colori:** Blue bianco/nero, Porcelain Azure/bianco, Amber Champagne, Outrun Neon Cyan, Miami Mint Aqua, Inferno Warm Peach, Electric Ultraviolet (questi ultimi testo nero). Accent invariato; capsula statica.
5. **Video:** Settings > Advanced > Debug mode = Yes. Attivare video thumbnail e audio; navigare dopo un riavvio senza avviare MAME, alternando pause brevi e lunghe e cambi di raccolta. Ripetere Tiger Road, Aero Fighters e X-Men Vs. Street Fighter; provare anche Details con Background Video e Media gallery. Verificare video/audio, loop completo, stop al cambio focus e nessun freeze.
6. Se ricompare nero, trasparenza o fotogrammi intermittenti, **lasciare il focus fermo per almeno 15 secondi** se possibile. Annotare titolo, schermata e se l'audio si sente. Se il problema resta fino a fine video, annotare se il loop riparte. Copiare il log Pegasus (preferibilmente intero o almeno alcune decine di righe prima e dopo l'anomalia, senza riavviare prima di averlo salvato). Poi riportare Debug mode a No.

### Diagnostica Beta 17
Cercare `[bartopOS] video [home: ... #...]`, `grid`, `game details`, `media gallery`. Eventi:
- `create / start`, `stop / release`, `cancel loading`: ciclo di vita, sorgente e tentativo.
- `media status changed`, `playback state changed`, `audio track changed`, `video track changed`, `surface format changed`: stato Qt, tracce, dimensioni sorgente, risoluzione e codec se forniti.
- `video format ready (render not verified)` e `progress`: avanzamento e formato; campioni a circa 1, 5, 15 secondi e poi ogni 15 secondi, non ogni fotogramma.
- `end of media`, `loop requested`, `recreate after end/error`, `error`: fine, recupero, timeout o errore.
- `grid align` / `home align`: posizione della vista e margine guida al rientro.

La geometria del VideoOutput e hasVideo non certificano la consegna o il rendering di tutti i fotogrammi. Qt 5 QML non espone qui un callback per ogni frame realmente dipinto; il timeout rileva assenza di formato o arresto dell'avanzamento, non uno schermo nero con audio e formato entrambi apparentemente validi. Un solo retry per focus, con poster di riserva e stop su errore persistente. Per isolare gli effetti grafici, in questa beta il video live non usa la maschera/ombra OpenGL; il poster statico mantiene gli angoli arrotondati. La ripetizione ricrea la sessione con una breve pausa. Se si blocca il thread UI, i timer non possono intervenire.

## Beta 18 — verifica sul cabinato

- Tutti i temi scuri: bordo e capsula bianchi, testo nero; Porcelain Azure con testo bianco. Accent invariato.
- Porcelain: Model 2 leggibile sia inattivo sia con focus e piattaforma attiva; confrontare con gli altri loghi, senza cambiare la sagoma.
- Home page: Wide, Tall, Square nello stesso ordine per tutte le raccolte; verifica selezioni precedenti e default, On game select in fondo.
- Con LAV H.264 preferito da DirectShow, testare lunghe sessioni di navigazione e loop in Home/Grid/Details/Media. Angoli arrotondati nelle anteprime su OpenGL; nessuna ricreazione da timer, mantenere Debug mode attivo durante le prove. Se ricompare un'anomalia, conservare il log completo. I messaggi bartopOS ora usano console.warn; gli eventi di recupero automatico della Beta 17 non esistono più.
- General: cambiare Allow video thumbnails fra Yes e No ripetutamente in Sidebar e Tabs. Le sole due righe dipendenti compaiono/scompaiono nella stessa posizione, senza perdere il focus sulla prima voce o le preferenze audio/logo precedentemente salvate.
- General: Hide help buttons = Yes nasconde Help buttons style; No lo ripristina nella posizione originale. Verificare anche dopo aver disattivato le anteprime video, in Sidebar e Tabs.
- Home: con Hide help buttons = Yes, raggiungere l'ultima raccolta e scorrere in orizzontale; aprire Settings, riportare Hide help buttons a No e tornare alla Home. Al primo focus, anche spostandosi subito lateralmente, carta e capsula devono restare sopra la guida. Ripetere l'inverso e controllare il rientro da un gioco.

## Beta 19 — navigazione verticale Grid
- Tenere premuto Giù per attraversare molte righe, poi fino all'ultima; ripetere Su, con 3–8 colonne, titoli sì/no, Help buttons visibili/nascosti, Wide/Tall/Square/Box Art. Focus e capsula devono restare completamente nella zona utile quando la cella vi entra; nessun ulteriore movimento o suono sul limite inferiore. Verificare anche la riga finale incompleta e la navigazione singola fra righe già visibili.

### Beta 19 — mouse opzionale
1. Avviare con la configurazione precedente: Enable mouse = No; Mouse pointer assente. Mouse, trackball e spinner non cambiano focus né avviano giochi; tastiera/gamepad come Beta 18. Controllare che il cursore sia invisibile.
2. General > Enable mouse = Yes: provare Arrow, Crosshair, Arcade, Pixel in Blue e Porcelain. Mouse pointer scompare disattivando il mouse e conserva la selezione alla riattivazione. Ripetere con layout Sidebar/Tabs.
3. Home, Grid (incluse Box Art), List: hover seleziona, click conferma secondo On game select; rotellina su/giù muove fra righe. Verificare che il focus non sia coperto dagli help buttons e che l'ultima riga incompleta sia interamente visibile. Provare anche un lancio e ritorno.
4. Barra piattaforme: hover non cambia il sistema attivo, click lo apre. Triangoli laterali e rotellina fanno scorrere i sistemi. Filtri/sorting si applicano solamente al click, non al semplice hover.
5. Game Details, suggerimenti, pulsanti Play/Favorite/Back, media e galleria: verificare click, rotellina, frecce e click destro. Back nativo sull'icona Home resta riservato a tastiera/gamepad configurati in Pegasus.
6. Settings: click su valore specifico (segmenti e pallini dei temi), switch, frecce e scroll delle opzioni. Alternare gamepad e mouse; disattivare mouse mentre è visibile e accertarsi che il comando arcade resti operativo.

## Beta 20 — input misto
1. Enable mouse = No: nessuna scrollbar né Go to letter, nessun ingombro aggiuntivo sotto le raccolte, navigazione invariata. Attivarlo e verificare le quattro anteprime in General in Sidebar e Tabs.
2. Passare nel margine di ogni vista: scrollbar verticale a destra, a sinistra in List; trascinare fino ai due estremi, verificare liste corte e l'ultima riga incompleta. Nessun lancio al rilascio. Verificare anche senza help buttons e in Porcelain.
3. Provare le barre orizzontali su ciascuna raccolta Home e nelle sezioni media/suggerimenti: trascinare, rilasciare fuori dal riquadro, riprendere la navigazione con tastiera, verificare focus e assenza di sovrapposizioni.
4. Go to letter con filtraggio All games/Favorites e Title: aprire #, A-Z, selezionare una lettera presente, cliccare una lettera assente, chiudere fuori dal pannello. Verificare Grid/List, il blocco dei controlli sottostanti e i salti hardware.
5. List: confermare da tastiera e gamepad (focus Play game); cliccare con il mouse (focus titolo, nessun lancio). Muovere il puntatore sopra altri titoli senza click, poi selezionare esplicitamente un altro gioco; provare rotellina, Back e attivazione delle azioni. Controllare che Play game lanci il gioco bloccato.
6. Settings: conferma hardware su categoria trasferisce il focus alla prima opzione; click mantiene il focus. Alternare trackball, tastiera e gamepad lasciando Enable mouse = Yes.
7. Click destro senza effetto ovunque; click sulle frecce superiori Grid/List/Settings torna alla Home, conferma hardware risale nella gerarchia. In Game Details e Media verificare Back convenzionale. Il Back hardware sull'icona Home apre il menu nativo.
8. Muovere il cursore, fermarlo per 5 s: fade 300 ms. Muovere ancora: riappare immediatamente. Premere un tasto o gamepad: fade 200 ms senza cambi di focus aggiuntivi. Durante drag il cursore resta visibile; ripetere con click destro e cambio finestra.
9. Avviare gioco dalla Home/Grid o da Play game: con Show loading screen = Yes fade del puntatore in 300 ms, No sparizione immediata; al ritorno da MAME il cursore resta nascosto fino a un nuovo input del mouse. Nessun ritardo aggiuntivo.

## Beta 21 — collaudo sul cabinato
1. Con e senza Enable mouse, selezionare Go to dalla barra dopo Rating usando i tasti direzionali, Accept e Back; in Title controllare i gruppi disponibili, la dissolvenza e il focus sul primo gioco. Con Genre, Publisher o Rating verificare che la voce non appaia e che Back sia ancora raggiungibile.
2. Provare gli stessi salti con il mouse, click su lettere disabilitate, click esterno al menu e chiusura premendo nuovamente Go to.
3. Controllare le barre Floating nelle sette palette, su entrambe le direzioni di scorrimento e trascinando da entrambe le estremità. Verificare che il puntatore le faccia comparire senza cambiare selezione e che scompaiano quando si esce dalla zona. Disabilitare Enable mouse: recupero dello spazio orizzontale.
4. Scorrere Grid, Home, List, Details e Settings dal margine sinistro; in Settings Sidebar verificare i due elenchi indipendenti. Testare il gesto del menu nativo Pegasus dal bordo destro senza interferenze; Back sull'icona Home deve continuare a funzionare.
5. Con List: provare locandine di proporzioni diverse, descrizioni molto lunghe, List width 20/30/40/50%, Media Yes/No e Help buttons Yes/No. Verificare che Play game, gli altri pulsanti e i media rimangano completamente accessibili e che il pannello destro non scorra verticalmente.

## Beta 21 fix 1 — scrollbar sistemi
1. Con Enable mouse = Yes e più sistemi dei posti disponibili, passare sotto i loghi e trascinare verso entrambi gli estremi; verificare che Home e Settings rimangano fissi e non si apra alcuna collezione durante il drag.
2. Provare nella Home e nelle pagine con barra compatta, alternando puntatore, joystick, frecce laterali e rotellina; verificare l'allineamento del contenuto sottostante e l'assenza di loghi tagliati.
3. Disattivare il mouse o provare con tutti i sistemi visibili: barra e spazio aggiuntivo devono scomparire. Controllare anche il caso con un solo sistema oltre i posti disponibili.

## Beta 21 fix 2 — galleria multimediale
1. Con tre media (o comunque tutti visibili), aprire la galleria da Game Details e List: nessun contatore, nessuna scrollbar, triangoli e selezione direzionale disponibili.
2. Con più di cinque media e Enable mouse = Yes, passare sotto le miniature e trascinare verso entrambi gli estremi: il media principale non cambia durante il drag, nemmeno se quello selezionato è fuori vista. Selezionare una miniatura oppure riprendere la navigazione direzionale. Controllare che la barra dei sistemi e le scrollbar sottostanti non vengano trascinate attraverso la galleria.
3. Provare con Enable mouse = No, con e senza help buttons, e modificando l'ampiezza della finestra: nessun ingombro della scrollbar quando non serve, nessun taglio delle miniature.

## Beta 21 fix 3 — puntatori
1. Con Enable mouse = Yes, selezionare tutti i cinque stili in General; verificare le anteprime in Sidebar e Tabs, leggibilità sul segmento Accent e nei temi chiari e scuri.
2. Arcade mantiene sagoma e punta; Lightgun identifica il centro della croce; Cartoon identifica la punta dell'indice. Provare hover, click, scrollbar e dissolvenza su tastiera e all'avvio.
3. Partendo da una preferenza salvata Crosshair, verificare che sia selezionato Lightgun, senza perdere le altre impostazioni.

## Beta 21 fix 4 — collezioni vuote
1. Grid e List, sistema con giochi ma nessun preferito: selezionare Favorites e controllare il cuore vuoto e “No favorite games”; provare Giù/rotellina, Back, cambio ordinamento e ritorno ad All games via mouse e tastiera/gamepad.
2. Rendere preferito un solo gioco, filtrare Favorites, rimuoverlo dalla griglia o dal pannello List: nessun focus fantasma, il filtro resta Favorites. Da un sistema con preferiti passare a un sistema senza preferiti mantenendo il filtro attivo.
3. Se Pegasus espone una collezione realmente vuota, verificare “No games available” in entrambi i filtri. Provare Blue, Porcelain e gli altri temi, con help buttons attivi e disattivati.

## Beta 21 fix 5 — focus e video nella galleria
1. Da Game Details e List, aprire un video Media. Spostare il focus con joystick e mouse su Back e sui sistemi senza confermare: il video non deve interrompersi né ripartire.
2. Cambiare media, chiudere la galleria, confermare Home/Settings/un altro sistema e cambiare finestra: verificare il rilascio del player come prima. Controllare che le anteprime Home/Grid continuino a seguire il focus.

## Beta 21 fix 6 — default
1. Chiudere Pegasus, fare backup e rinominare esclusivamente il file della memoria del tema. Avviare e verificare General, Home page, Platform page, Game details e Advanced secondo il changelog.
2. In Platform page verificare Grid/Wide/4 colonne. Selezionare List per controllare Normal/40%, Details/Screenshot/scanline Yes/Media No. Tornare a Grid.
3. In Game details verificare Details/Screenshot; selezionare Video e controllare che Play audio on video background sia No.
4. Su una memoria già configurata, verificare che le impostazioni esplicitamente salvate restino invariate; poi ripristinare il backup se necessario.

## Beta 21 fix 7 — Media List
- Dopo il reset della memoria, selezionare List in Platform Page: Show media deve essere Yes (in sostituzione del No indicato nel collaudo Fix 6). Ridisattivandolo e riavviando, No deve essere conservato. Grid rimane il default iniziale.

## Beta 21 fix 8 — posizione Settings
1. Aprire Settings su General con video thumbnail, help buttons e mouse attivi: la prima riga Allow video thumbnails deve essere visibile per intero senza entrare nel pannello.
2. Scorrere fino al fondo, tornare alla colonna categorie e cambiare categoria; verificare la prima riga della nuova categoria con mouse e tastiera/gamepad, in Sidebar e Tabs.
3. Entrare nelle opzioni, scorrere fino al fondo, modificare una voce con righe dipendenti e verificare che lo scorrimento e il focus restino utilizzabili. Ripetere con Help buttons attivi e disattivati.
