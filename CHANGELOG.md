# bartopOS 2.0 — 21 dicembre 2026

Prima release stabile dopo la serie 1.1 Beta 21 (Fix 1–9). Include tutte le modifiche approvate e collaudate dal manutentore sul bartop Windows. Per le funzionalità principali consultare il README.

- Unificate le versioni bianca e scura dei loghi Atari 800 e Famicom Disk System, preservando i dettagli interni. Future Pinball, Naomi / Atomiswave e SuperGrafx seguono la tinta del tema, anche con renderer software.
- Confermati i default della Fix 7, il ripristino Settings della Fix 8 e i loghi della Fix 9. Nessuna modifica alle preferenze già salvate, al player o alla navigazione dopo il collaudo.
- Versione del tema aggiornata a 2.0. La cronologia seguente conserva le note delle beta; le correzioni successive sostituiscono le indicazioni precedenti.

---

# bartopOS 1.1 Beta 1 — 17 dicembre 2026

Base: archivio originale bartopOS-master.zip, versione 1.0, fork di gameOS 1.12 di Seth Powell; adattamento fastpop72. La beta è destinata a Pegasus con Qt 5 (import fino a QtQuick 2.12). Non modifica GitHub, non richiede Node/Python per l'uso.

## Stabilità
- Nuovo componente `Global/PreviewPlayer.qml`: un player Qt Multimedia caricato al primo utilizzo e riutilizzato per la vita della schermata/evidenziatore; stop e azzeramento espliciti della sorgente, debounce, controllo focus/visibilità, annullamento dei timer. Timeout di avvio 8 secondi, fallback immagine se errore. Nessuna garanzia contro deadlock nativi.
- Miniature e galleria: poster conservato fino all'avanzamento del video, nessuna dissolvenza su timer scollegato dalla riproduzione; gestione dei video non disponibili. Ritardo griglia 600 ms, dettagli 200 ms, galleria 100 ms. L'ombra dinamica sull'anteprima viene disattivata quando il filmato sta riproducendo.
- Griglia: salto alfabetico finito, basato sui giochi effettivamente filtrati e ordinati; protezioni per indici, risultati vuoti e dimensioni delle celle. Messaggi prima e dopo navigazione.
- Showcase: navigazione verticale limitata al numero di righe; raccolte vuote ignorate.
- Header: rimosse mutazioni dei ListModel dei pulsanti che potevano causare crash di DelegateModel; cambio del riferimento fra modelli statici, come già implementato parzialmente nella versione originale.
- Corretto il ciclo di riconoscimento del Gamepad; mapping mancante senza accesso fuori array.
- Modelli: mapping corretto per i due proxy in cascata, campionamento senza ripetizioni dei consigliati; filtri letterali anche per caratteri speciali.
- Corretto il controllo delle collezioni Steam, costruzione degli URL immagini Steam senza slash duplicato, fallback di dati e immagini assenti.
- Sistemato il salvataggio/ripristino della navigazione, rimozione delle chiavi temporanee anche in caso di errore; precedenti schede salvate come indici, non serializzando oggetti QML.
- Ricerca: apertura/chiusura senza alterare la cronologia delle schermate.
- Impostazioni: lettura dei valori aggiornati all'uscita e opzione Debug mode (No predefinito). La visualizzazione legacy Vertical List usa il modello filtrato esistente anziché riferimenti non definiti.
- Ridotte elaborazioni grafiche non necessarie (animazioni disattivate quando non richieste, immagini di sfondo ridimensionate).

## Manutenzione
- Rimossi due componenti non raggiungibili: Search/Search.qml e Lists/ListTopGames.qml; rimossi nove helper legacy e blocchi di codice commentato; aggiunti quattro helper testabili.
- Duplicazioni dei delegate BoxArt e Dynamic mantenute deliberatamente: il sorgente originale avverte che l'import di utils.js in ogni delegate causava crash.
- Import non utilizzati rimossi dopo ricerca dei tipi. Conservate tutte le 270 risorse originali, licenza, copyright, palette e layout di riferimento.

## Test e limiti
- 10 gruppi di unit test Node; verifica di tutti i 28 QML e risorse/riferimenti statici. Vedi AUDIT.md e TESTING.md.
- **Beta da collaudare su Windows con Pegasus reale.** Non è stato riprodotto il freeze e non è stata effettuata la verifica visiva o multimediale dal vivo.

# bartopOS 1.1 Beta 2 — comandi arcade

Aggiornamento incrementale della Beta 1, non un tema autonomo.

- Tutte le 12 viste ListView/GridView hanno `interactive: false` e `keyNavigationEnabled: true`; la versione minima dei relativi import è QtQuick 2.7 (già soddisfatta dal requisito QtQuick 2.12 del tema).
- Una MouseArea trasparente a livello del tema intercetta click, rotellina, drag e azioni del puntatore senza richiedere il focus; nasconde il cursore dentro il tema. Nessun handler modifica la selezione o la posizione del cursore.
- Tastiera e gamepad restano sulle mappature Pegasus, senza rimappare tasti o alterare le icone Gamepad/Arcade.
- Rimossi TextInput, pulsante di ricerca e filtro sul titolo; mantenuti filtro preferiti, ordinamento, salti alfabetici Page Up/Down e i filtri per genere/produttore delle raccolte. Rinominata la proprietà `search` delle raccolte per evitare ambiguità: ora `collectionModel`.
- Rimossa la lettura dell'impostazione obsoleta MouseHover. Nessuna risorsa eliminata.
- Nessun intervento sui player video della Beta 1, sugli emulatori o sulle configurazioni dei dispositivi.
- Limite: uno spinner/trackball che invia eventi da tastiera/gamepad invece di eventi puntatore non è distinguibile dal tema. Il puntatore fisico del sistema può muoversi fuori dal tema; non è il tema a bloccare i dispositivi a livello di Windows. Test hardware e visivo ancora da effettuare.

# bartopOS 1.1 Beta 3 — barra comune e griglia

- Include gli aggiornamenti Beta 2 funzionanti (pulsante Indietro, compatibilità PreviewPlayer Qt 5, angoli piattaforme e selettore Game View).
- Barra piattaforme persistente con Home a sinistra e impostazioni a destra; Home colorata solo quando aperta, sistema aperto e focus di navigazione distinti.
- Selezionando una piattaforma la barra perde circa il 45% dell'altezza dei riquadri; animazione breve di 140 ms. I loghi rimangono proporzionati.
- Un solo Loader asincrono per Home, griglia e lista. I dettagli gioco, avvio e impostazioni conservano la schermata dedicata.
- Nuova riga compatta di controlli, direttamente sopra i giochi: filtro, ordinamento e Indietro. Rimosso HeaderBar.qml.
- Riquadri gioco arrotondati (raggio 6 vpx sulle immagini, 8 vpx sul bordo normale); shader su texture diretta senza creare un framebuffer per ogni copertina. Maschera soltanto per l'anteprima video in riproduzione. Backend software: immagine originale non arrotondata.
- Conservati salti alfabetici, temi, controlli tastiera/gamepad, blocco puntatore, dati e risorse originali. Modello lista verticale mantenuto per il futuro restyling; nessuna modifica alla modalità di lancio.
- Rimosse proprietà FTUE inutilizzate, non i file multimediali orfani: inventario completo risorse rinviato.

# bartopOS 1.1 Beta 4 — Loading e barra comune

- Schermata di caricamento a tutto schermo: titolo del gioco, anello animato, Loading... e Starting game; nessuna intestazione bartopOS.
- La barra sale con animazione di 220 ms; l'avvio è demandato a un timer one-shot di 260 ms, con protezione dalle conferme duplicate. Salvataggio dello stato della pagina originaria prima del comando Pegasus.
- Gestione del recupero dopo errore JavaScript o timeout di 20 secondi se Pegasus è ancora in primo piano. Il comando Indietro annulla prima del dispatch; dopo l'avvio non termina l'emulatore.
- GameView e Settings ora sotto la barra, con un solo Loader condiviso; la galleria nasconde la barra e torna a schermo intero.
- Controlli Showing all games / Showing favorites e Sorting by ... a sinistra, separatore non interattivo, Indietro a destra.
- Raggio delle copertine invariato rispetto alla Beta 3, in attesa della scelta definitiva.

# bartopOS 1.1 Beta 5 — ritaglio artwork e focus uniforme

- Radius dei riquadri di sistemi, screenshot, Box Art e anteprime video uniformato a 12 vpx; clip esplicito sul contenitore e sull'Image anche quando il contenuto è più grande del riquadro.
- Shader di ritaglio mantiene il percorso a singolo passaggio; OpacityMask di ripiego solo su OpenGL se lo shader segnala errore. Backend software: ritaglio rettangolare senza fuoriuscita, arrotondamento non garantito.
- Nuovo FocusOutline condiviso, bianco sottile (2 vpx, minimo 1 pixel) per selezione dei giochi, sistemi, Home e ingranaggio. L'animazione segue l'impostazione Animate highlight e pulsa soltanto sul focus effettivo.
- Home e impostazioni attive mantengono il contorno circolare bianco anche quando il focus passa ai contenuti. Inattive e non evidenziate restano senza contenitore.
- Rimosso il vecchio bordo dei giochi via BorderImage/OpacityMask e le due forme sempre invisibili in BoxArtGridItem; mantenuto il titolo del gioco.
- Corretto l'allineamento tra l'anteprima video e l'altezza del delegate quando è visibile il titolo.
- General > Show launch loading: No di default. Con No avvio diretto di Pegasus senza ritardo artificiale; con Yes conserva il Loading della Beta 4.
- Nessun intervento sulle configurazioni di MAME o sui launcher esterni.

# bartopOS 1.1 Beta 6 — focus cromatico e geometria dettagli

- FocusOutline interpola bianco e colore di accento del tema, con opacità piena; l'animazione usa la preferenza Animate highlight.
- Confermando un sistema, il modello sottostante si aggiorna senza trasferire il focus. Giù entra nei contenuti; il Loader non azzera il cursore se la barra ha già il focus.
- Sistemi non aperti: solo logo attenuato su fondo trasparente, nessun riquadro di sfondo o bordo; quello con focus ha il contorno, quello aperto mantiene il colore di accento.
- Esteso il contorno comune ai tre comandi della griglia, pulsanti Play/Favorite/Back dei dettagli, miniature Media, categorie/opzioni Settings ed elenco verticale.
- GameView: unica altezza hero e posizione riga azioni; margine di 24 vpx fra copertina/titolo e pulsanti; limite di larghezza della copertina; riposizionamento all'inizio tornando al menu. Corretto il focus reale dei menu e delle miniature.
- Conservati radius, loading opzionale, navigazione alfabetica, blocco puntatore, temi e asset originali.

# bartopOS 1.1 Beta 7 — selettore a due stati

- Focus su voce non attiva e trasparente: pulsazione esclusivamente bianca, senza accento.
- Focus su una voce già colorata (sistema aperto, Home, Settings, azioni dei dettagli): alternanza bianco/colore accent del tema. Le icone attive senza focus mantengono il contorno bianco statico.
- Copertine dei giochi: bordo e capsula del titolo alternano bianco e accento in sincronia attraverso la medesima animazione; testo scuro quando la capsula è chiara per preservarne la leggibilità.
- Animate highlight = No conserva il bordo bianco statico e il titolo con lo sfondo accent originale. Nessuna modifica ai controlli, ai player, alla navigazione o alle palette.

# bartopOS 1.1 Beta 8 — 18 dicembre 2026

- Focus unico a respiro: bordo bianco sottile, espansione fino a 3 vpx, attenuazione lieve e ciclo di 1800 ms. Il colore di sfondo del controllo resta quello del tema e non lampeggia. Home/Settings non conservano un bordo quando non hanno focus.
- Variante B per i titoli: la capsula accentata respira insieme al bordo, senza cambio di colore o dimensioni del testo. Per la variante A basta impostare `property bool breatheTitle: false` in Global/ItemBorder.qml. Le transizioni preesistenti di selezione delle copertine non sono variate.
- GameDetails: nessun bordo o contenitore persistente dei pulsanti; soltanto Play game usa uno sfondo accentato al focus. Cuore e Indietro sono trasparenti con contorno bianco al focus. Icona Indietro SVG e misura 19 vpx uniformate.
- La barra dei sistemi rimane compatta e visibile in MediaView. Su/Giù trasferiscono il focus; sinistra/destra navigano i media; Indietro chiude la galleria anche dalla barra. Viene conservato l'indice finché la galleria è aperta. Il video viene fermato dal player al cambio focus e può ripartire quando si rientra.
- Ritaglio della riga Media; contatore oltre otto elementi, altrimenti pallini. Modello media unico e indice galleria senza doppio binding. Miniature ancora quadrate (4:3 non approvato).
- Eliminati 96 file legacy; rinominati 12 PNG in 0-gamepad.png … 11-gamepad.png; suffissi Arcade invariati. Conservate per prudenza le 20 icone controller non numerate. Corretto il nome dell'icona per i codici esadecimali A/B, che ora risolvono 10/11.
- README, documentazione e test aggiornati. Distribuzione completa: non sovrascrivere una vecchia cartella.

# bartopOS 1.1 Beta 9 — navigazione Indietro e titolo

- Back dalla griglia, dall'elenco e dalle impostazioni torna al focus della voce aperta nella barra, senza modificare pagina, modello o cronologia. Anche un ulteriore Back sulla barra mantiene quella voce; per cambiare pagina si conferma Home o un altro sistema.
- Nuova freccia Indietro in alto a destra nelle impostazioni, identica a quella Grid/List. Su dalla prima riga di ciascuna colonna raggiunge la freccia; Giù torna alla colonna di provenienza; Sinistra va alle categorie; Su va alla barra. Back fisico da ogni colonna ritorna all'ingranaggio.
- Titolo dei giochi con capsula bianca e testo nero. La fase di espansione e attenuazione del bianco è condivisa con il bordo; il testo resta opaco. La variante A rimane disponibile (breatheTitle = false).
- Incluso il fix della Beta 8: margine di 4 vpx dentro i delegate della barra, sufficiente per ospitare il respiro di 3 vpx senza taglio ai bordi.

# bartopOS 1.1 Beta 10

- Il titolo selezionato resta bianco opaco con testo nero; la capsula conserva il respiro geometrico sincronizzato con il bordo, senza attenuazioni.
- Home: schede sistemi larghe il 25% in più rispetto alla barra compatta, con altezza proporzionale. Nei sistemi, nelle impostazioni e nei dettagli rimangono le misure precedenti; distanza fra le schede invariata. Le icone Home e Settings conservano le dimensioni originali.
- Dopo il cambio di larghezza la lista riallinea il cursore senza introdurre nuovi timer.

# bartopOS 1.1 Beta 11 — 18 dicembre 2026

- Inclusi entrambi i fix della Beta 10: frecce della barra sistemi e finestra di soli riquadri interi, senza troncature agli estremi.
- Sfumatura verticale C condivisa (72 vpx) per Home, Grid, List, Settings e GameView, attiva dove esistono altri contenuti. Il gradiente si accorcia in prossimità del focus.
- Guida comandi: unico gradiente inferiore da 260 vpx, nero pieno all'inizio della barra da 50 vpx. Riduzione automatica se necessario per lasciare visibile il focus; nascondendo la guida resta la sfumatura di scorrimento.
- Settings: layout Sidebar predefinito e Tabs selezionabile in General > Settings layout; modelli condivisi, salvataggio immediato in memoria Pegasus, contrasto maggiore, interruttori grafici, valori, campioni tema e anteprima help Arcade/Gamepad. Nessun input mouse.
- MediaView: barra sistemi persistente, nome del gioco, freccia Indietro, immagine/video a proporzioni conservate con bordo bianco squadrato, pellicola con massimo 5 elementi, contatore permanente, frecce. Sfondo GameView visibile al 15% nella zona centrale, con raccordi; variabile modificabile in MediaView.qml. Video con limiti dipinti quando Qt li rende disponibili.
- Galleria: sinistra/destra scorre con ritorno agli estremi; Su raggiunge Indietro, un altro Su porta alla barra; Giù dalla barra torna alla miniatura corrente. Nessun player per le miniature.
- Conservati GPL, asset usati, input tastiera/gamepad, debug disattivato per impostazione iniziale e navigazione alfabetica. Nessuna modifica GitHub.
- Test: 18 gruppi JavaScript, 32 QML raggiungibili, controlli statici superati. Nessun collaudo Pegasus/Windows o video reale.

## Beta 11 — Fix 1

- Sfumatura Help Buttons fissa a 260 vpx (nero pieno nei 50 vpx della guida); rimossa la dipendenza dell'altezza dalla selezione. Griglia, Home e liste possono scorrere oltre l'ultima riga per portare il focus nella zona leggibile. Nei dettagli e in galleria il medesimo gradiente è dietro i contenuti. La sfumatura verticale locale conserva la protezione del focus senza ridimensionarsi.
- GameView: locandina, titolo e informazioni seguono la posizione effettiva dell'header scorrevole; non scompaiono per il solo cambio di indice. La gestione video resta separata e invariata.
- Play game, preferito e Indietro: aggiunto spazio di 7 vpx attorno ai pulsanti per contenere completamente il bordo a respiro.
- Settings: categorie senza sfondo in entrambi i layout, testo attivo accentato, contorno di focus bianco conservato. Le schede delle opzioni non cambiano.
- Barra sistemi: navigazione limitata da Home a Settings, senza wrap e senza suono a fine corsa.

## Beta 11 — Fix 2

- GridView: sfumature superiore e inferiore indipendenti dalla selezione, anche sulla prima e ultima riga assoluta. Il gradiente superiore resta di 72 vpx; quello inferiore della guida resta di 260 vpx (nero pieno nei 50 vpx della guida).
- Nuovo GridScrollFade: livello z=5 tra le carte non selezionate (z=1) e il video/carta con focus (z=9/10). Solo la carta selezionata resta a piena visibilità, con video, bordo e titolo. Nessuna duplicazione di immagini, titolo o player.
- Margini e zona guida usano lo stesso gradiente, senza sovrapposizioni; disattivata la precedente sovrapposizione globale in GridView.
- Ripristinata la navigazione a tutta altezza, con soli 12 vpx di margine per il titolo. Le altre schermate conservano il comportamento Fix 1.

## Beta 11 — Fix 3

- Estesa alla Home la sfumatura fissa del Fix 2. Ogni raccolta ha un piano interno fra le carte inattive (z=1) e il video/carta con focus (z=9/10), allineato al gradiente comune. Il cambio di raccolta non disabilita o modifica le sfumature.
- Rimosso il margine di scorrimento anticipato del Fix 1 nelle raccolte Home; intervallo di navigazione esteso a tutta la viewport meno 12 vpx per il titolo, eliminato lo snap verticale. L'ultima raccolta raggiungibile resta selezionata premendo ancora Giù.
- GridView mantiene esattamente il livello del Fix 2. GameView e le altre schermate non cambiano.

## 1.1 Beta 12 — 18 dicembre 2026

Base: Beta 11 Fix 3.

- Grid: Back dai giochi apre Showing/Sorting, poi Back risale al sistema; Giù conserva l'indice. Gradiente superiore spento con transizione soltanto sulla prima riga assoluta mentre la griglia ha il focus. La Home conserva i gradienti del Fix 3.
- Focus: titolo bianco fisso, fino al 130% della larghezza della copertina; spostamento verso l'interno vicino ai bordi. Il respiro riguarda soltanto il contorno. Scala comune 95% inattiva, 100% attiva. Box Art segue il rettangolo dipinto e conserva il rapporto originale; proporzioni della cella campionate e limitate per evitare celle estreme.
- Settings: Back sull'ingranaggio nella barra torna a Home; guida contestuale Home. Selettori brevi a segmenti, palette con nome in posizione fissa prima dei pallini; switch e segmenti cambiano solo su conferma. Valori lunghi: conferma entra in modifica, sinistra/destra modifica il valore provvisorio, conferma salva, Back annulla. Sinistra fuori modifica torna alle categorie.
- Game Background: nuovo valore None, senza immagine o blur. Randomizzazione e selezione sfondo condivise con List. Video di GameView indipendente.
- List: elenco più leggibile con preferiti, pannello fisso boxart/informazioni, azioni Play/Preferito/Back, striscia media e galleria senza passare da GameView. Media: screenshot prima dei video, poi sfondi, in entrambe le viste. Niente giochi consigliati nella List, niente autoplay durante la navigazione.
- Conservati input solo tastiera/gamepad, barra superiore persistente, temi, risorse, licenza e impostazioni precedenti. Nessuna eliminazione di file.

## 1.1 Beta 13 — 19 dicembre 2026

Base: Beta 12.

- General: Hide titles in Home sostituisce Always show titles, con logica invertita. Platform page: Game View sceglie Grid o List; mostra solo le opzioni pertinenti. Grid: Grid Thumbnail, Number of columns, Hide titles in Grid View. List: List density (Compact/Normal/Large), Show media.
- Game details rimane categoria autonoma (vale anche quando GameView proviene dalla Home). Game View = Details/Game Logo/Game Title/Hide; Game Background = Screenshot/Fanart/Video/None. Video Preview Audio compare solo con Video; Show scanlines solo con sfondo diverso da None. Show media e Show related games indipendenti.
- Eliminate le righe Full details view, Game Logo separato, Video preview, Randomize Background, Blur Background e i percorsi di codice non più necessari. Migrazione delle preferenze precedenti tramite chiavi nuove e fallback alle vecchie. Le impostazioni List e GameView non si sovrascrivono.
- GameView: un solo titolo con ombra dietro al testo; niente titolo o logo in Hide; sfondo di riserva per video mancante o errore gestito dal player. Raccolte correlate caricate solo se abilitate. Le sezioni non disponibili hanno altezza zero e non ricevono il focus.
- SoftwareList: densità regolabile (38/48/60 vpx), media disattivabili, copertina allineata al bordo superiore, rimosso il rettangolo residuo della riga corrente. Salto per lettera con la stessa animazione della Grid, estratta in Global/LetterOverlay.qml.
- Lo sfondo della List resta uno screenshot statico tenue, indipendente dalle preferenze GameView; nessun nuovo autoplay. PreviewPlayer.qml invariato; il bug intermittente audio con schermo nero resta sospeso in attesa di riproduzione.

# bartopOS 1.1 Beta 14 — 19 dicembre 2026

- Play game sempre in colore accent in GameView e List; il bordo bianco appare soltanto con focus. Preferiti e Indietro rimangono trasparenti.
- List: copertina ancorata in alto, proporzioni preservate; pulsanti e media seguono l'altezza dipinta e quella effettiva delle informazioni, senza riservare tutto lo spazio se i media sono disattivati.
- Platform page/List: List game view (Details, Game Logo, Game Title, Hide), Background (Screenshot, Fanart, None), Show scanlines se lo sfondo non è None, Show media. Preferenze indipendenti da Game Details. Mantenuta List density. Mancanza del logo: titolo di riserva.
- Game Details: Game Background rinominato Background; nessuna modifica alle relative scelte o al player. Torna all'inizio tornando alla riga delle azioni da media/suggerimenti, anche con Logo, Title o Hide.
- Sfumatura superiore dello sfondo condivisa tra GameView e List, dietro le informazioni. Grid: sfumatura superiore limitata al residuo di una riga davvero tagliata; non dipende dal focus. Sfumatura inferiore immutata.
- Nuovi temi Blue (default e invariato), Amber, Outrun, Miami, Inferno, Electric. Migrazione dei colori precedenti Gray→Blue, Green→Miami, Red→Inferno, Yellow→Amber. Nome e sei pallini aggiornati.
- MediaView: frecce a triangolo mediante lo stesso SVG di barra sistemi e Settings; navigazione invariata.
- Platform page/Grid: On game select, Show details (default) o Launch game; Help Bar contestuale. Percorso di lancio esistente, incluso Loading se attivo, con soppressione auto-repeat e guardia diretta di 800 ms. Ripristino del filtro, ordinamento e gioco al rientro.
- Nessuna risorsa rimossa; un nuovo componente QML condiviso. Licenza GPL e controllo esclusivo tastiera/gamepad invariati.
- Bug intermittente «audio ma video nero»: indagine sospesa su richiesta, PreviewPlayer invariato. Nessuna dichiarazione di correzione del freeze o di collaudo Pegasus eseguito.

## Beta 14 — Fix 1: avvio diretto anche in Home

- Aggiunta come prima voce di Home page l'opzione On game select (Show details / Launch game), separata dalla scelta della griglia. Default Show details.
- Tutte e cinque le raccolte Home rispettano l'impostazione; i suggerimenti dentro Game Details non vengono modificati. Help Bar aggiornata contestualmente.
- Riutilizzato il percorso di avvio e Loading esistente; salvataggio degli indici Home prima del lancio, ricerca finita del gioco nella raccolta al ritorno se questa è disponibile.

# bartopOS 1.1 Beta 15 — 20 dicembre 2026

- Ripristino del gioco da Home e Grid tramite identità persistente: insieme ordinato dei percorsi ROM (anche multidisco), con fallback titolo/collezioni se l'API files non è disponibile. Indici utilizzati come acceleratori verificati oppure come ripiego di navigazione. Salva anche il nome della collezione e le identità della cronologia Game Details.
- Ritarda il ripristino Grid di circa 100 ms per consentire al modello di assestarsi; il timer è one-shot, non un polling. Log di titolo e indici in Debug mode per investigare l'anomalia Arcade riportata con '88 Games e 720. Non è stata riprodotta sul cabinato.
- La Home conserva produttore e genere casuali e il campione Recommended per la sessione, anche nel passaggio per altre schermate o al lancio di giochi. L'ordinamento recentemente/più giocati rimane dinamico. La nuova sessione o il cambio del numero di giochi esposti può generare un nuovo campione.
- Loading facoltativo: riuso di LetterOverlay, dissolvenza a penombra (240 ms), messaggio Loading... / Please wait (450 ms), dissolvenza a nero con scomparsa testo (300 ms), pausa di 50 ms prima del dispatch. Totale circa 1,04 s, distinto dal tempo di caricamento MAME. Barra sistemi e guida restano in posizione sotto la dissolvenza. No = avvio immediato come prima.
- Rimossi due helper JS non più usati; i due SVG dello spinner precedente rimangono nel pacchetto per consentire un aggiornamento incrementale senza cancellazioni.
- Player video, input e licenza invariati.

## Beta 15 — Fix 1: focus interamente visibile dopo l'avvio

- Grid: dopo il ripristino dell'identità già introdotto in Beta 15, riposiziona la vista con Contain anziché Visible e lascia spazio alla capsula del titolo anche con Hide titles.
- Home: dopo il focus, riposiziona sia la raccolta verticale sia la carta selezionata nella lista orizzontale. Mantiene un piccolo margine inferiore senza superare i limiti della vista.
- Le sfumature, la navigazione ordinaria, le raccolte casuali e l'identificazione ROM non vengono modificate.

# bartopOS 1.1 Beta 16 — 20 dicembre 2026

- Include integralmente Beta 15 Fix 1: Grid e Home ripristinano l'intero focus, compresa la capsula del titolo; verifica differita dopo l'assestamento della barra.
- Settimo tema Porcelain, secondo dopo Blue (default), seguito da Amber, Outrun, Miami, Inferno ed Electric. Sfondo bianco, testi grigi, accent antracite, focus antracite e capsula antracite con testo bianco. Help Bar, sfumature, MediaView e salto alfabetico reagiscono alla palette; Loading rimane nero con testo bianco.
- Icone monocromatiche coordinate con testo/accentText: Play, Home, Settings, loghi monocromatici, controller, indicatori preferiti, frecce e Help Bar. Loghi multicolore preservati. Componente di tinta condiviso; un solo set scuro di riserva per il backend software. Switch Yes usa accentText per il pallino.
- General: Play audio on video thumbnail, Hide help buttons, Show loading screen; chiavi di memoria preservate. Debug mode spostato in Advanced.
- Game Details: ritorno completo all'hero e focus Play game selezionando qualsiasi suggerimento, anche l'ultimo o lo stesso gioco, nelle quattro modalità. Rimossa la cronologia dei singoli giochi suggeriti. Back torna con una sola pressione alla schermata originaria; Grid cerca il gioco se presente e poi il gioco di partenza; Home conserva la raccolta originaria. Contesto di provenienza persistito anche lanciando un suggerimento.
- Barra sistemi: in Game Details evidenzia la piattaforma del gioco corrente e porta automaticamente in vista schede intere; SU dalla riga Play rende effettiva quella piattaforma, conferma apre Grid/List secondo preferenze.
- Software List: Compact/Normal/Large a 30/38/48 vpx, font invariati; List width 20%, 30% (default), 40%, 50%, pannello destro proporzionale.
- Controlli di collezione Grid e List: icone filtro/ordinamento, All games/Favorites e Title/Genre/Publisher/Rating affiancati; accent sui valori correnti e focus indipendente. Solo conferma modifica un valore; Back e SU dalla prima riga raggiungono il filtro attuale. Logica dei tasti rapidi esistente mantenuta.
- Nessun file originale rimosso; licenza GPL e blocco mouse invariati.

## 1.1 Beta 17 — sfumature, focus e diagnostica multimediale

- Help Fade continuo fino al fondo, 95% all'inizio dell'area guida, 100% sul bordo; contenuti estesi sotto la guida, spazio di navigazione riservato. Home a larghezza intera, fascia attiva separata dal piano globale; List senza sovrapposizione con il pannello.
- Grid/Home: dopo il ripristino dell'identità, riallineamento alla geometria effettiva del delegate e controllo differito protetto dall'indice; log della posizione.
- Palette focus indipendente: Blue bianco; Porcelain Azure; Amber Champagne; Outrun Neon Cyan; Miami Mint Aqua; Inferno Warm Peach; Electric Ultraviolet. Accent invariato.
- Distanza maggiore fra filtro, separatore e sorting; Back dalla barra piattaforme/settings a Home, Back sull'icona Home passato al menu nativo. Help dinamica Menu/Home/Back, gallerie e origine Game Details conservate.
- PreviewPlayer: MediaPlayer e VideoOutput espliciti, Loader distrutto al cambio focus, verifica traccia e formato prima di nascondere il poster, watchdog, un retry, loop esplicito, log dettagliato in Advanced > Debug mode. Maschera/ombra live temporaneamente rimosse per isolare il rendering; non è una prova della risoluzione del bug.

## 1.1 Beta 18 — 20 dicembre 2026

- Ripristinati focus e capsula bianchi, testo nero, per tutti i temi scuri. Porcelain mantiene Azure e testo bianco. Le palette del focus restano indipendenti dall'Accent.
- Anteprime video Home, Grid e suggerimenti: ripristinata la maschera a quattro angoli di raggio 12 vpx, predisposta prima dell'avvio sul backend OpenGL.
- Model 2: applicata la tinta condivisa degli altri loghi monocromatici e creata la variante scura software con identico canale alpha.
- Home page: On game select come ultima voce; tutte e cinque le miniature presentano Wide, Tall, Square, nell'ordine indicato. Valori memorizzati preservati, default Tall per 2 e 4.
- Player: eliminati watchdog, retry e ricreazione automatica; loop nativo Qt, log warn in Debug mode. Nessun cambiamento ai codec di Windows o a Pegasus.
- General: Play audio on video thumbnail e Hide logo when thumbnail video plays disponibili soltanto con Allow video thumbnails = Yes; valori salvati invariati.
- General: Help buttons style disponibile soltanto con Hide help buttons = No, senza alterare lo stile salvato.
- Game Details: Video Preview Audio rinominato Play audio on video background, chiave salvata invariata.
- Home: riallinea l'intera raccolta al margine Help buttons ad ogni attivazione, anche tornando da Settings senza lancio. Riusa la verifica di layout one-shot; se si naviga subito a destra/sinistra, corregge soltanto lo spazio verticale.

## 1.1 Beta 19 — 20 dicembre 2026

- Grid: navigazione verticale limitata alle righe reali; nell'ultima riga incompleta si raggiunge l'ultimo titolo disponibile. Durante la ripetizione del tasto e quando la prossima riga uscirebbe dallo spazio utile, selezione e scorrimento vengono sincronizzati senza attendere l'animazione. Il margine Help buttons e la capsula del titolo restano riservati. Nessun nuovo timer.
- General: Enable mouse, disattivato di default; Mouse pointer visibile soltanto quando attivo, con Arrow, Crosshair, Arcade e Pixel (E1). Salvataggio persistente senza cambiare le preferenze esistenti.
- Puntatore a contrasto, con sprite pixel art nitido. Hover seleziona il focus; click sinistro conferma e click destro torna indietro nelle viste del tema. Rotellina per righe, voci, piattaforme e galleria. I selettori brevi e quelli dei colori sono cliccabili direttamente; i filtri vengono applicati soltanto alla conferma.
- Un solo router del puntatore, rispettando clipping, transizioni, galleria e area della guida. Tutte le viste mantengono disattivate le interazioni native di Flickable; con il mouse disattivato il cursore è nascosto e gli eventi ignorati, come prima.
- Il menu nativo Pegasus sull'icona Home continua a richiedere il comando Back di Pegasus; non viene simulato un evento di tastiera dal tema. Nessuna modifica al player video rispetto a Beta 18.

# bartopOS 1.1 Beta 20 — 21 dicembre 2026

- General: anteprima dei quattro puntatori direttamente accanto ai nomi.
- Scrollbar sottili, a comparsa al passaggio del mouse, trascinabili: verticali su Grid, Home, Game Details, Settings e a sinistra dei titoli in List; orizzontali nelle raccolte Home, nei suggerimenti e nei media. Colore del testo non selezionato, senza accent. Le riserve orizzontali scompaiono disabilitando il mouse.
- Grid e List: Go to letter dopo i filtri con ordinamento Title, solo con mouse abilitato. Le lettere disponibili seguono il modello filtrato; selezione con la transizione alfabetica esistente.
- List: conferma del titolo da tastiera/gamepad blocca il gioco e porta a Play game; click del mouse blocca il gioco lasciando il focus sul titolo. I titoli successivi non cambiano per un semplice passaggio del puntatore; selezione esplicita, rotellina o navigazione verticale permettono di continuare.
- Settings: conferma di categoria da tastiera/gamepad porta alla prima opzione; click seleziona la categoria lasciandovi il focus. Distinzione basata sull'evento, non sul valore Enable mouse.
- Back: frecce mantenute in Grid, List e Settings. Click torna a Home; conferma da tastiera/gamepad mantiene la navigazione gerarchica. In Game Details e nella galleria rimangono i percorsi esistenti.
- Click destro disattivato. Click su Home torna alla Home, oppure seleziona la relativa icona se già attiva. Apertura del menu nativo Pegasus riservata al comando Back di Pegasus: non esiste un comando pubblico QML per aprirlo, senza modifiche al frontend.
- Puntatore: visualizzazione immediata al movimento/click sinistro/rotellina, dissolvenza di 300 ms dopo cinque secondi di inattività, 200 ms passando a tastiera/gamepad, nessuna scomparsa durante un trascinamento; all'avvio, dissolvenza 300 ms con loading screen, immediata senza loading screen. Nessun ritardo aggiunto al lancio. 
- Player video e logica multimediale invariati; nessun watchdog o riavvio automatico.
- 58 gruppi di test JavaScript e controllo statico di 41 QML. Collaudo visivo e input da effettuare in Pegasus Windows.

# bartopOS 1.1 Beta 21

- Grid e List: selettore alfabetico compatto "Go to", immediatamente dopo Rating, con separatore e distanza identici a quelli tra filtro e ordinamento. Attivo solo con Title e indipendente da Enable mouse. Accessibile anche via tastiera e gamepad; conferma chiude il pannello e porta al primo gioco del gruppo, con dissolvenza. Back o click fuori dal pannello annullano.
- Scrollbar verticali a sinistra in Grid, Home, Game Details e Settings (in Sidebar, a sinistra di ogni elenco). List conserva quella a sinistra dei titoli. Il bordo destro rimane libero per il gesto nativo di Pegasus.
- Stile Floating per tutte le scrollbar: pista 4 vpx al 25%, impugnatura 14 vpx all'85%, 100% durante il trascinamento. Colore theme.text, nessuna dipendenza da Accent o Focus; comparsa/scomparsa in dissolvenza. Riserva orizzontale 18 vpx, nulla quando il mouse è disattivato.
- List: pannello destro fisso, altezza di locandina e descrizione calcolata solo dopo aver riservato pulsanti e media, con proporzioni della locandina conservate e testo lungo ritagliato. Nessuno scorrimento verticale a destra.
- Menu nativo Pegasus: Back sull'icona Home, oppure gesto nativo da destra con il mouse. Il click Home già attiva non prova ad aprire il menu. Nessuna modifica al frontend.
- Player video invariato. Nessun watchdog o riavvio automatico introdotto.

## 1.1 Beta 21 fix 1

- Aggiunta esclusivamente la scrollbar orizzontale sotto i loghi dei sistemi, nello stile Floating esistente. Compare al passaggio del mouse o durante il trascinamento; riserva 18 vpx soltanto con Enable mouse = Yes e quando non entrano tutti i sistemi.
- Home, Settings e frecce mantengono le posizioni; il trascinamento scorre per loghi interi senza aprire un sistema. Il contenuto sottostante si adatta all'altezza della barra. Playlist, loghi, player e impostazioni invariati.

## 1.1 Beta 21 fix 2

- Galleria multimediale a schermo intero: eliminato il contatore numerico, più spazio al media principale.
- Sotto le miniature, scrollbar Floating solo con Enable mouse = Yes e quando il numero dei media supera quelli visibili. Il trascinamento esplora le miniature senza cambiare il media in riproduzione; click o navigazione direzionale confermano la selezione. I triangolini rimangono disponibili. Nessuna modifica alle altre scrollbar né alle playlist.

## 1.1 Beta 21 fix 3

- Puntatori: Arcade conserva la forma e diventa bianco con contorno scuro, indipendente dal colore Accent.
- Crosshair sostituito da Lightgun (mirino A, anello e quattro tacche), con migrazione automatica della preferenza. Aggiunto Cartoon, guanto retrò bianco con indice attivo.
- General: cinque anteprime affiancate, più spazio nella sola riga Mouse pointer. Arrow e Pixel invariati.

## 1.1 Beta 21 fix 4

- Grid e List: stato vuoto condiviso, con cuore vuoto e “No favorite games” quando il filtro Favorites non restituisce titoli; icona gamepad e “No games available” per collezioni realmente vuote. Colore attenuato del tema, centrato sotto i filtri.
- Nessun cambio automatico del filtro: se l'ultimo preferito viene rimosso o il modello diventa vuoto, il focus torna al filtro applicato solo se ci si trova nell'area dei contenuti. La rotellina non acquisisce il focus di una griglia vuota.

## 1.1 Beta 21 fix 5

- Il video selezionato nella galleria Media continua durante lo spostamento del focus su Back o sulla barra dei sistemi. Si ferma al cambio media, alla chiusura della galleria o alla disattivazione dell'applicazione. Le anteprime video e il backend condiviso restano invariati.

## 1.1 Beta 21 fix 6

- Default 2.0 concordati: mouse attivo (Arrow), highlight animato, loading attivo e titoli visibili in Home e Grid. Blue, Sidebar, Gamepad e video thumbnail senza audio invariati.
- Home: 20 giochi per collezione; Recently Played/Wide, Favorites/Wide, Recommended/Tall, Top by Genre/Square, Top by Publisher/Square. Selezione apre i dettagli.
- Platform: Grid/Wide/4 colonne e Show details; List (quando selezionata) Normal/40%, Details, Screenshot, scanline attive, Media disattivati.
- Game Details: Details, Screenshot, scanline, Media e suggerimenti attivi; audio sfondo video disattivato. Advanced invariato.
- Tema e selettori Settings condividono il resolver dei valori; nessuna scrittura o sovrascrittura delle preferenze memorizzate durante la lettura. Migrazioni legacy solo in presenza delle relative chiavi.

## 1.1 Beta 21 fix 7

- Platform Page / List: Show media = Yes per le nuove configurazioni. Tutti gli altri default della Fix 6 invariati, inclusa la visualizzazione iniziale Grid. Le preferenze esplicitamente salvate restano prioritarie.

## 1.1 Beta 21 fix 8

- Settings: ripristino esplicito della prima opzione dopo l'inizializzazione delle righe dinamiche, all'ingresso nei contenuti Settings e al cambio di categoria (Sidebar e Tabs).
- Scorrimento automatico dell'highlight soltanto quando il pannello delle opzioni ha il focus. La categoria mantiene il focus fino all'ingresso nelle opzioni; scrollbar e navigazione interna restano disponibili.
- Nessun cambiamento ai default della Fix 7.
