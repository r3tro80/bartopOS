# bartopOS 2.1 — audit finale

Base verificata: 2.1 Beta 14 + Update 8. Confronto byte per byte effettuato tra il pacchetto Beta 14 sovrascritto dagli aggiornamenti e il sorgente candidato. Le sole modifiche di promozione a 2.1 sono il manifest, la documentazione e l'aspettativa di versione in tests/static.py. Nessuna modifica runtime QML/JS dopo il collaudo.

- **Navigazione:** un solo EdgeAutoScroll, integrato in Home, Grid, List e Wheel. Zone relative alla viewport (15%), attesa 250 ms, clock a frame, periodo quadratico 600 ms fino alla cadenza rilevata dagli eventi verticali del controller (65 ms iniziali). Input reale, annullamento al cambio contesto e arresto ai limiti. In Home, adattatore su mainList, sotto la barra sistemi, riutilizzo di activateContent/moveEnabled/focusSelectedRow.
- **List e guida:** opzione Full validata e pannello non istanziato; allineamento e cuore in base al layout, senza nuovi indici di selezione. Modelli Help aggiornati in base al focus effettivo, conservando i modelli delle gallerie/filtri. In Game Details rimossa solo la scorciatoia ridondante; resta il pulsante cuore. Home già aperta: nativeMenuHelp contiene Menu e Settings.
- **Preferiti/palette:** badge condiviso proporzionale con tinta Focus in Home e Grid, cuori vicino al titolo in Accent. Ruoli tema condivisi senza eccezioni nuove per Porcelain.
- **Media e Box Art:** ciclo media Wheel con contenitori separati, disponibilità delle risorse e proporzioni; scanline PNG v3 condivise, sfondo indipendente dai media; geometria Box Art determinata prima di popolare il modello.
- **Preferenze:** validazione centralizzata, fallback legacy senza scritture automatiche, List Full/Title alignment e preferenze Wheel/Home inclusi nei domini. Conservare cartella bartopOS e dati Pegasus durante l'upgrade.
- **Distribuzione:** pacchetto repository con documentazione, immagini README, test e licenza; pacchetto runtime con manifest, QML/JS, risorse effettive e licenza. Nessun metadata Git né file di cache.

Verifica automatica conclusiva: 111 gruppi Node.js e controllo statico di 53 QML con zero errori rilevati. Il manutentore ha approvato il candidato dopo il collaudo sul suo bartop Windows. L'ambiente di preparazione non esegue Pegasus/Qt5: non costituisce una certificazione di compatibilità con altre configurazioni.

---

## Storico degli audit (archivio)

# bartopOS 2.1 Beta 14 — audit

Base: 2.1 Beta 13. EdgeAutoScroll.qml è un unico controller senza MouseArea né interazione nativa delle viste. Il router pointerBlocker lo aggiorna solo su movimento fisico e gli cede il puntamento delle carte nella zona attiva. Le viewport delle tre viste sono esposte tramite edgeScrollViewport; la zona inferiore include la guida ma il normale hit-test continua a escludere i contenuti coperti. Le zone sono il 15% dell'altezza utile e la velocità varia linearmente fra 25 e 100%. Dwell 250 ms, clock fisso 50 ms, periodo di avanzamento 150–600 ms: spostare il puntatore all'interno dello stesso bordo non riavvia l'attesa. Il timer esiste solo durante la sosta attiva. Gli adapter usano gli indici esistenti e non avanzano oltre gli estremi; Grid usa il metodo di allineamento precedente in modalità silenziosa e List sblocca la selezione solo quando avanza. Le barre Floating e la rotella manuale mantengono i propri handler, senza interferenza. Stati modali, cambio modello/contesto, input hardware, drag e uscita annullano il controller; il puntatore non scompare mentre è impegnato.

FavoriteHeart e ThumbnailFavorite ricevono una tinta configurabile, Accent di default. Soltanto i due delegate di GridViewMenu scelgono focusBorder, anche se non selezionati; contrasto del badge calcolato sulla tinta reale. Nessuna eccezione per tema o modifica al campionamento geometrico Box Art, alle preferenze salvate o alle altre viste.

103 gruppi test JavaScript e verifica statica di 53 QML passati. Non è stato eseguito Pegasus/Qt5: la scorrevolezza e il timing effettivi sul cabinato restano da verificare.

---

# bartopOS 2.1 Beta 13 — audit

Base: 2.1 Beta 12. GridSpacer: la precedente proporzione risultava da una singola immagine caricata asincronamente, con modello GridView già popolato; un cambio formato o piattaforma poteva quindi modificare cellHeight mentre esistevano i delegate. Il nuovo campionamento usa fino a 9 URL distinti distribuiti sulla collezione e una mediana limitata a 0,65–1,65 (ripiego 1,5), attende Ready/Error e associa il risultato alla collezione corrente. La GridView si stacca durante il campionamento, nasconde il falso stato vuoto e ricollega il modello con geometria determinata. Nessun timer aggiunto per correggere posizioni. Le immagini mantengono PreserveAspectFit; non si tratta di una masonry grid. La corrispondenza tra difetto fotografato e causa candidata non può essere confermata senza runtime reale.

Wheel: sezione superiore indipendente con media e titolo a quota 48% dell'altezza utile. Metadati e descrizione sotto, scorrimento solo quando eccedente e reset al cambio gioco. Nessuna modifica alla geometria/loghi, glow, sfondo o sequenza media. Rimossa opzione di selezione Wheel, sempre avvio diretto. Home: focusBorder del tema per titolo attivo; List: cuore Accent. ThumbnailFavorite riunisce il badge di Grid/Home e Box Art; contrasto per luminanza Accent, opacità disco 60%, diametro proporzionale al lato corto (14%, limiti scalati 20–44, con ulteriore limite per tile molto piccole). FavoriteHeart può essere solo visivo, senza intercettare il mouse.

Validazione impostazioni centralizzata, domini dei menu e fallback espliciti, legacy mantenuti senza scrittura automatica. Test: 100 gruppi JavaScript e controllo statico di 52 componenti QML (zero errori rilevati). Rendering, prestazioni e comportamento reale Pegasus/Qt5 non verificati in questo ambiente.

---

# bartopOS 2.1 Beta 12 — audit

Base: 2.1 Beta 11. Home: focusSelectedRow risolve la riga dall'ObjectModel anche prima che currentItem sia disponibile; focusCurrentGame sceglie un indice valido e trasferisce il focus al ListView orizzontale. In Home l'indice non viene più azzerato perdendo il focus, e i delegate confrontano l'indice con currentIndex; il Loader dell'outline leggero è sincrono, non quello dei media. Il titolo attivo viene elevato sopra il piano interno di fade, senza duplicarlo o togliere il gradiente alle carte inattive. Il comportamento non-Home della gestione degli indici rimane precedente. Nessun timer aggiuntivo; quello esistente riguarda l'allineamento geometrico.

WheelBackground: rimosso il caricamento/compositing PNG delle scanline dal Canvas; il Canvas conserva la proprietà della risorsa artwork e la maschera su entrambi gli assi. WheelBackdrop ora si estende alla viewport completa come il background Game Details; non termina al margine sopra Help. La sovrapposizione indipendente e i raccordi (BackgroundTopFade e HelpFade) precedono la UI. La rimozione del clipping al bordo interno è una correzione strutturale del candidato responsabile della righina, non una conferma visiva della sua causa. ScanlineOverlay.qml con un solo riferimento asset condiviso e rendering Image.Stretch al 20%; condizioni preesistenti di List/Game Details preservate, Wheel solo con artwork disponibile. La texture Wheel non è più sfumata dalla maschera dello screenshot, come in Game Details.

Palette: Porcelain focus corallo; mediaBorder segue focusColor; favorevoli Accent, non preferiti text al 40% senza eccezione light; contorni ordinari e fallback title usano token tema. Test automatici: 95 gruppi JavaScript e verifica statica 50 QML; runtime Pegasus/Qt5 non disponibile per conferma visuale.

---

# bartopOS 2.1 Beta 11 — audit

Base: 2.1 Beta 10 locale. WheelBackground.qml usa il PNG esistente scanlines_v3.png con caricamento asincrono posseduto dal Canvas, allineamento al viewport, composizione separata dell'immagine (15%) e delle scanline (20%) prima della maschera comune sui quattro lati. Nessuna generazione procedurale, eccezione specifica per temi, modifica alle altre viste o correzione cosmetica della righina. WheelViewMenu.qml: tinta condivisa theme.focusBorder vincolata dinamicamente per il contorno alfa e l'ovale, Canvas attivo soltanto quando necessario, animazione precedente preservata. theme.qml: solo valore focusColors di Porcelain; utils.js: nuova scala di opacità, invariati arco e fade. Eliminato l'asset ovale bianco non più utilizzato. 93 gruppi JavaScript e verifica statica di 49 QML superati; rendering effettivo Pegasus/Qt5 non verificato.

---

# bartopOS 2.1 Beta 10 — audit

Base: 2.1 Beta 09 locale e variante Logo glow collaudata visivamente dal manutentore. WheelBackground.qml: sostituita l'assunzione che Image.Ready di un QML Image invisibile implichi la disponibilità per Canvas.drawImage. Il Canvas usa loadImage/unloadImage, imageLoaded e isImageLoaded dell'URL corrente, con Image usato solo per geometria intrinseca. Nessun timer, retry o nuovo player. Il sintomo riportato (prima visita senza sfondo, seconda con sfondo) è coerente con una mancata sincronizzazione di caricamento/cache; la conferma sul backend Pegasus non è disponibile. Scanline composte prima della maschera alfa. WheelViewMenu.qml, utils.js: arco ellittico indipendente, opacità riferita anche alla selezione effettiva, glow selezionabile solo sul logo con focus. FavoriteTitle/FavoriteHeart: eliminato TextMetrics, larghezza completa, cuore accent o 40% vuoto.

SettingsScreen.qml: sincronizzazione per nome delle righe condizionali, evitando ricostruzioni indiscriminate; ordine Home/Grid/Wheel approvato. theme.qml: nuove preferenze per vista con fallback a chiavi legacy; tolti resolver runtime globali obsoleti. ItemHighlight/DynamicGridItem/HorizontalCollection/ShowcaseView: sorgente esplicita Home vs Grid per video/audio/logo; Game Details correlate usano Grid. WheelMediaSequence: video indipendente dalle miniature; Loader disattivo rilascia decoder e timer. 91 gruppi JavaScript e controllo statico di 49 QML; runtime Pegasus da verificare.

---

# bartopOS 2.1 Beta 09 — audit

Base: 2.1 Beta 08 locale. WheelView/WheelViewMenu.qml: ListView virtualizzata con passo logico uniforme e posizioni visive calcolate dalla posizione animata, senza duplicare il modello. Logo centrale e arco speculare, hit-test geometrico sui loghi; sovrapposizioni ordinate per distanza. utils.js: scala, arco e opacità. SVG alone monotono. WheelView/WheelBackground.qml: Canvas composizione alfa, una sola immagine asincrona, niente shader, opacità centrale 15%. Global/FavoriteTitle.qml e FavoriteHeart.qml condivisi da Wheel, List e GameInfo; GameView conserva i pulsanti esistenti. Tinta del cuore = theme.focusBorder, non theme.accent. Nei layout solo logo il cuore affianca il logo. Nessun cambiamento a Grid, Home, player, chiavi preferenze o scroll via posizione mouse. 87 gruppi JavaScript e verifica statica di 49 QML; runtime Pegasus/Qt5 non disponibile.

---

# bartopOS 2.1 Beta 08 — audit

Base: 2.1 Beta 07 locale. Modifiche in WheelView/WheelViewMenu.qml (alone e arco), utils.js (offset speculare), assets/images/wheel_focus_glow.svg (sfumatura senza shader), WheelView/WheelMediaSequence.qml (dissolvenza senza rettangolo opaco), Global/PreviewPlayer.qml (calcolo fit dalle proporzioni sorgente, opt-in solo Wheel). Un solo decoder; nessun cambio al player delle altre viste, al routing dei tasti/filtri o alle preferenze. 85 gruppi JavaScript e controllo statico di 46 QML; runtime Pegasus da verificare.

---

# bartopOS 2.1 Beta 07 — audit

Base: 2.1 Beta 06 locale. Modifiche funzionali in WheelView/WheelViewMenu.qml (layout e scala), nuovo WheelView/WheelMediaSequence.qml (timer, slideshow e cornici), utils.js (ordine media e ricerca limitata dei successivi), Global/PreviewPlayer.qml (segnale di fine riproduzione non-loop). Il decoder resta unico, senza nuovi player per screenshot; il ciclo nativo delle altre viste resta invariato. Dissolvenza sequenziale attraverso lo sfondo, non crossfade sovrapposto, per evitare residui di media con proporzioni diverse. Timer annullati al cambio gioco o alla perdita del focus, inclusa applicazione non attiva. 83 gruppi JavaScript e controllo statico di 46 QML superati; non eseguito il runtime Pegasus.

---

# bartopOS 2.1 Beta 06 — audit

Base: 2.1 Beta 05 approvata. Nuova vista WheelView/WheelViewMenu.qml, lifecycle e routing in theme.qml, impostazioni condizionali indipendenti in Settings/SettingsScreen.qml, helper risorse/metadati in utils.js. PreviewPlayer aggiunge la proprietà posterFillMode, con default identico a Grid/List; nessun nuovo decoder per delegate. Rimossa la condizione diventata obsoleta dell'anteprima Home fissa nel gradiente globale.

Validazione: 80 gruppi di test JavaScript e verifica statica di 45 QML; nessun errore. Restano da collaudare compatibilità runtime, grafica, scorrimento e video sul bartop Windows. Non è stato eseguito Pegasus nell'ambiente.

---

# bartopOS 2.1 Beta 05 — audit

Base: 2.1 Beta 04 locale. Modifiche funzionali in Settings/SettingsScreen.qml, Settings/HomeCollectionPreview.qml e isolamento modale nel router puntatore theme.qml. Nessuna modifica alle preferenze o ai modelli reali della Home; il pulsante Preview non scrive nella memoria. Componenti dimostrativi caricati solo quando la finestra è aperta. 76 gruppi JavaScript e verifica statica di 44 QML superati; runtime Pegasus da collaudare.

---

# bartopOS 2.1 Beta 04 — audit

Base: 2.1 Beta 03 locale. Modifiche funzionali limitate al layout di Settings/SettingsScreen.qml e Settings/HomeCollectionPreview.qml. Riservato lo stesso margine sopra la preview nel calcolo di altezza della lista; altezza delle thumbnail vincolata allo spazio residuo. Preferenze e navigazione invariate. 74 gruppi JavaScript e controllo statico di 44 QML superati; runtime Pegasus da collaudare.

---

# bartopOS 2.1 Beta 03 — audit

Base: 2.1 Beta 02 locale. Modifica funzionale limitata a Settings/SettingsScreen.qml: esteso il predicato di visibilità delle sagome thumbnail alla Grid. Nessuna modifica alle preferenze, modelli o navigazione. 74 gruppi JavaScript e verifica statica di 44 QML superati; runtime Pegasus da collaudare.

---

# bartopOS 2.1 Beta 02 — audit

Base: 2.1 Beta 01 locale. Modifiche funzionali limitate a Settings/SettingsScreen.qml e Settings/HomeCollectionPreview.qml. Nessuna modifica alle chiavi di configurazione o alla Home effettiva. Aggiornati versione, documentazione e test.

74 gruppi JavaScript superati, controllo statico di 44 QML senza errori. Il runtime Pegasus non è stato eseguito: collaudare navigazione e resa sul bartop.

---

# bartopOS 2.1 Beta 01 — audit

Base: copia locale della release 2.0. Il clone GitHub non è disponibile nell'ambiente per errore di certificato; la pagina pubblica mostra la 2.0 ma non consente di verificare l'hash del commit.

Modifiche funzionali: theme.qml, Settings/SettingsScreen.qml, Settings/HomeCollectionPreview.qml, ShowcaseView/ShowcaseViewMenu.qml, Lists/HomeCollectionModel.qml, Global/HorizontalCollection.qml, Global/HelpFade.qml. La Grid continua a usare il proprio BoxArtGridItem, riutilizzato senza modificarne l'implementazione.

Validazione: test JavaScript e verifica statica superati; non è stata eseguita una sessione reale Pegasus/QtQuick. Non dichiarare verificati focus fisico, rendering o compatibilità runtime prima del test del manutentore.

---

# bartopOS 2.0 — nota finale

Base finale: Beta 21 Fix 8 con la patch loghi Fix 9, confermata dal manutentore su Windows. La release non introduce ulteriori cambiamenti funzionali. I cinque loghi corretti sono inclusi nella distribuzione completa, con variante scura e tinta dinamica per tutti i sistemi. I test statici e JavaScript sono rieseguiti sulla versione finale.

Le note seguenti sono storiche: eventuali difetti o limitazioni citati per beta precedenti vanno letti insieme alle successive correzioni. Non attestano un nuovo collaudo indipendente del runtime.

---

# bartopOS 1.1 Beta 1 — audit tecnico

Data: 17 dicembre 2026. Segnalazione: freeze totale durante la navigazione della griglia, Windows, Intel Core i5 decima generazione. Versione precisa Pegasus, GPU, codec, log e modalità di griglia non forniti. Nessuna causa runtime accertata.

## Risultati principali
| Riscontro | Valutazione | Intervento |
|---|---|---|
| HeaderBar mutava ListModel dei pulsanti, nonostante un commento nell'altro handler della griglia segnalasse crash DelegateModel | Sospetto concreto, soprattutto cambiando ordinamento | Modelli statici, semplice cambio riferimento |
| ItemHighlight annullava sourceComponent a ogni selezione e ricreava Video dopo 600 ms | Sospetto prioritario durante normale navigazione | PreviewPlayer persistente per indicatore, controllo focus, delay e stop |
| Due cicli annidati per salto alfabetico con cache separata dal modello | Possibile stallo/indice errato | Scansione finita del modello corrente, gruppi alfabetici |
| Showcase do/while su elementi non abilitati | Possibile ciclo infinito | Limite count, salto raccolte vuote |
| ButtonHelpBar e utils: condizione for(i=0;buttonModel.length;i++) | Bug confermato; possibile eccezione, non prova del freeze | Limite corretto, fallback senza icona |
| GridSpacer divideva per paintedWidth anche quando zero | NaN/Infinity nella geometria della griglia | Protezioni e proporzione di fallback |
| Timer fade indipendenti dal player, bgBlur inesistente | Possibile schermo nero o eccezione | Stato reale di avanzamento e fallback |
| Modelli a doppio proxy mappavano un solo livello | Selezione potenzialmente errata | Mapping in cascata e limiti |
| ListRecommended dipendeva dal cambio di un riferimento stabile e campionava con ripetizioni | Raccomandati vuoti o meno del previsto | Campionamento finito senza sostituzione |
| Memoria lastGame serializzava oggetti del runtime, savedCollection duplicata | Stato fragile | Indici semplici, validazione, pulizia in finally |

## Inventario dei singoli file originali
| File | Esito |
|---|---|
| theme.qml | Stato, ripristino, guardie, debug, lancio, refresh preferenze; licenza conservata |
| utils.js | Funzioni, dipendenze indirette, controller, gruppi, sample, regex, Steam |
| GameDetails/Button.qml | Comandi, dimensioni, segnali; pulizia commenti |
| GameDetails/GameView.qml | Ciclo video, timer, dati mancanti, galleria, sfondo, focus |
| GameDetails/LaunchGame.qml | Risorse e sfondo; limitazione sourceSize |
| GameDetails/MediaItem.qml | Riconoscimento video, fallback e risorse |
| GameDetails/MediaView.qml | Player condiviso, guardie indice, errori, focus |
| Global/BoxArtGridItem.qml | Funzioni di copertina, fallback, delegate; duplicazione intenzionale |
| Global/ButtonHelpBar.qml | Mapping controller sicuro; helper comune |
| Global/DynamicGridItem.qml | Poster legato alla riproduzione, guardie media/collezione, duplicate mantenute |
| Global/GameInfo.qml | Rating quando il gioco manca, API AutoScroll mantenuta |
| Global/HeaderBar.qml | Ricerca, modelli statici, fallback collezione |
| Global/HorizontalCollection.qml | Focus effettivo, modello e dimensioni highlight |
| Global/ItemBorder.qml | Animazioni soltanto attive se richieste |
| Global/ItemHighlight.qml | Player riusato tramite PreviewPlayer, ombra non ricalcolata sul video |
| GridView/GridSpacer.qml | Accessi limitati ai giochi disponibili |
| GridView/GridViewMenu.qml | Modello filtrato, limiti, guardie, debug, sort |
| Lists/ListAllGames.qml | Limite indipendente dal proxy, guardie |
| Lists/ListCollectionGames.qml | Modello nullo, mapping, ricerca letterale |
| Lists/ListFavorites.qml | Mapping doppio proxy |
| Lists/ListGenre.qml | Mapping doppio proxy e filtro letterale |
| Lists/ListLastPlayed.qml | Mapping doppio proxy |
| Lists/ListMostPlayed.qml | Mapping doppio proxy |
| Lists/ListPublisher.qml | Mapping doppio proxy e filtro letterale |
| Lists/ListRecommended.qml | Campionamento e mapping |
| Lists/ListTopGames.qml | Orfano, rimosso; shuffle invocava move con argomenti non coerenti |
| Search/Search.qml | Orfano, rimosso; ricerca effettiva in HeaderBar/ListCollectionGames |
| Settings/SettingsScreen.qml | Debug e guardie indici |
| ShowcaseView/ShowcaseViewMenu.qml | Navigazione finita, righe vuote e metadati |
| VerticalList/SoftwareListMenu.qml | Riferimenti a modello e ordinamento legacy corretti |
| Global/PreviewPlayer.qml | Nuovo: debounce, player unico per highlight/schermata, errori, timeout |

## Dipendenze
- Prima: 29 QML. Dopo: 28 (2 rimossi, 1 nuovo); 1 helper JS con 15 funzioni rispetto alle 20 originarie.
- Moduli runtime rimasti: QtQuick (2.0–2.12), QtGraphicalEffects (1.0, 1.10), QtMultimedia 5.9, QtQml.Models (2.1, 2.10), SortFilterProxyModel 0.2, risorsa Pegasus `qrc:/qmlutils`. QtQuick.Layouts non risulta utilizzato nei componenti mantenuti. Nessuna libreria aggiunta.
- Dipendenze contestuali QML (api, settings, theme, debugLog, vpx, font, audio e modelli) richiedono l'ambiente Pegasus; non sono componenti QML standalone.
- Tutti i 28 componenti raggiunti staticamente da theme.qml; 28 import locali risolti; 26 riferimenti letterali a risorse esistenti; 11 funzioni Utils richiamate direttamente. Le restanti quattro sono chiamate da helper interni.
- 270 asset identici byte per byte. Tutti i nomi espliciti restituiti da processPlatformName hanno un PNG; per il percorso SVG mancano 49 corrispondenze, come nell'originale: è previsto il fallback al PNG/testo. Nomi dinamici arbitrari richiedono comunque verifica a runtime. Nessuna risorsa rimossa.
- I sei helper duplicati nei delegate giochi hanno un motivo storico documentato dal sorgente originale (crash con import utils in ciascun delegate); non centralizzati. Il mapping pulsanti è centralizzato fuori dai delegate dei giochi.
- Font, suoni, risorse grafiche e attribuzioni conservati; non modificati binari né repository remoto.

## Verifiche svolte
1. Confronto con ZIP originale e analisi di tutti i file QML/JS, ricerca di cicli, timer, player, chiamate, modelli e percorsi.
2. Node: sintassi utils.js e 10 gruppi di test (compresi 100.000 titoli, empty model, regex, controller assente, mapping proxy e player simulato): PASS.
3. Python tests/static.py: import locali, grafo componenti, chiamate Utils, asset: PASS.
4. Parser privato Qt 5.15.2 disponibile nell'ambiente: 13/28 file non modificati ai fini del test accettati direttamente; il parser privato non abilita return nei binding/handler come dimostrato anche su un esempio minimo e sul sorgente originario. Su copie diagnostiche con i token return sostituiti per escludere quella limitazione, 28/28 accettati. Non equivalente a compilazione QML completa; non sono stati alterati i return nei file distribuiti.
5. Confronto SHA-256 di tutti gli asset e verifica dell'archivio finale. Nessun errore statico rilevato nei controlli descritti.

## Rischi residui e decisioni
- Il backend Qt Multimedia/driver Intel può bloccarsi dentro play(), stop(), assegnazione source o rendering. Un timeout QML non può interrompere un thread nativo già bloccato. La beta riduce il churn ma non dimostra l'eliminazione del freeze.
- Gli indici del gioco salvato non sono identificatori stabili se la libreria cambia ordine tra avvio e ritorno; vengono verificati i limiti, non l'identità assoluta.
- Non è stato eseguito Pegasus né il backend Windows, verifica visiva del layout o test input joystick reale; non si garantisce l'assenza di warning di risoluzione di proprietà QML a runtime.
- Mantenuta compatibilità mirata a Qt 5, senza migrazione Qt 6. La versione installata di Pegasus resta da confermare.
- Piccole differenze intenzionali: fade sincronizzato con video, ombra durante il video disattivata, righe vuote nascoste, fallback semplice in galleria; ricerca con significato letterale anziché regex.
- Documentazione API consultata: https://pegasus-frontend.org/docs/themes/api/ e https://www.typeerror.org/docs/qt~5.15/qml-qtmultimedia-video

## Addendum Beta 2 — input arcade

Analizzati tutti i QML della Beta 1: presenti 12 ListView/GridView, ora con navigazione da tastiera esplicitamente abilitata e interazione manuale disabilitata. Verificata la rimozione dell'unico TextInput, del filtro testuale, delle relative variabili e dell'impostazione mouse. La nuova MouseArea non imposta indici né chiama forceActiveFocus: consuma eventi di puntamento senza acquisire focus. Conservati gli handler Keys e la logica api.keys (escluso l'handler della ricerca rimossa). I filtri per genere/produttore non costituiscono campi di ricerca.

Documentazione Qt 5: https://www.qthub.com/static/doc/qt5/qtquick/qml-qtquick-listview.html e https://qthub.com/static/doc/qt5/qtquick/qml-qtquick-mousearea.html. Con interactive false, la navigazione da tastiera deve essere abilitata esplicitamente (keyNavigationEnabled, introdotto in Qt 5.7).

La protezione riguarda la superficie QML del tema, non l'interfaccia nativa di Pegasus, Windows o emulatore. Gli eventi di gamepad e tastiera restano gestiti da Pegasus. Non è stato eseguito il tema in Pegasus reale su Windows né verificata la cattura effettiva di tutti gli eventi delle periferiche.

Verifiche Beta 2 effettuate: 10 gruppi di test JavaScript superati, controllo statico di 28 componenti raggiungibili, 27 import locali, 25 riferimenti a risorse, 12 viste protette: nessun errore. Parser privato Qt 5.15.2: 13/28 risultati positivi sui sorgenti identici al file distribuito, 28/28 sulle copie diagnostiche normalizzate (stesso risultato della Beta 1, con la limitazione del parser relativa a return nei binding). Non è una compilazione completa. Le risorse sono immutate rispetto alla Beta 1.

## Incremento Beta 3

| Modulo | Verifica / modifica |
|---|---|
| theme.qml | Un solo Loader per le tre pagine principali; transizione, ritorno e cambio sistema; ripristino indici |
| Global/PlatformBar.qml | Home, collezioni Pegasus senza copie del modello, impostazioni, focus esplicito |
| Global/CollectionControls.qml | Riga compatta condivisa da Grid e List; ordinamento, preferiti, Indietro |
| ShowcaseView/ShowcaseViewMenu.qml | Sole raccolte; navigazione limitata, salto righe disabilitate; FTUE rimossa |
| GridView/GridViewMenu.qml | Adattamento al contenitore; focus barra/comandi/giochi; riduzione margini fuori vista |
| VerticalList/SoftwareListMenu.qml | Adattamento al contenitore; mantenuta struttura della lista |
| Global/RoundedArtwork.qml | Immagini arrotondate con shader QtQuick 2.8 su OpenGL; fallback statico |
| Global/BoxArtGridItem.qml, DynamicGridItem.qml, ItemHighlight.qml | Arrotondamento copertine, bordo e video attivo |
| Settings/SettingsScreen.qml | Selettore Game View già introdotto nel precedente aggiornamento |
| Global/HeaderBar.qml | Eliminato: nessun riferimento residuo |

Non sono stati aggiunti moduli esterni rispetto alla Beta 2. La dipendenza QtGraphicalEffects era già presente. Il file introduttivo ftue.mp4 e le risorse dinamiche restano nel pacchetto in attesa del censimento completo. Il controllo statico non può garantire il comportamento di Qt Multimedia o della GPU Windows.

## Incremento Beta 4

- Riutilizzato LaunchGame.qml come overlay leggero (due piccoli SVG, testo, una RotationAnimator attiva solo se visibile); rimosso stato/Loader di avvio precedente, senza cambiare la funzione Pegasus game.launch().
- Timer di avvio e recupero non ripetitivi; nessun avvio ripetuto mentre l'overlay è attivo. I player si fermano quando perdono activeFocus. Il salvataggio avviene sulla pagina originaria, non sull'overlay.
- Un Loader per cinque pagine principali; adeguato GameView allo spazio verticale e reso raggiungibile il focus della barra dalla prima voce nelle impostazioni e nei dettagli. Eliminata intestazione piattaforma duplicata in GameView.
- In caso di timeout di avvio non si cancella preventivamente lo snapshot del ritorno: Pegasus potrebbe essere ancora nel selettore file o avviare un processo lento. Nessun tentativo di terminare l'emulatore.
- Riferimento API Pegasus: https://pegasus-frontend.org/docs/themes/api/ (la pagina documenta il ricaricamento del tema al ritorno dal gioco).

## Incremento Beta 5

| Modulo | Intervento |
|---|---|
| Global/FocusOutline.qml | Contorno nativo Rectangle condiviso, nessun framebuffer per il bordo; pulsazione solo quando il focus è attivo |
| Global/ItemBorder.qml | Eliminate maschera GIF e animazione del vecchio bordo spesso; titolo mantenuto |
| Global/PlatformBar.qml | Focus su sistemi e pulsanti Home/Settings; cerchio persistente sulla pagina attiva |
| Global/RoundedArtwork.qml | Clip del sorgente e della viewport; raggio 12 vpx, maschera geometrica di fallback solo su OpenGL in caso di errore shader |
| Global/DynamicGridItem.qml / BoxArtGridItem.qml | Bordo allineato al rettangolo artwork tramite margini del contenitore fratello (ancore QML valide) |
| Global/ItemHighlight.qml / GridViewMenu.qml | Clip anteprima, raggio coerente e altezza al netto dei titoli |
| theme.qml / SettingsScreen.qml | Avvio diretto predefinito; schermata Loading facoltativa |

Dopo la sostituzione del bordo, assets/images/borderimage.gif non ha richiami QML o JS nel tema. La risorsa resta nel pacchetto in attesa dell'inventario complessivo. La modifica riduce gli effetti grafici del focus; non dimostra l'andamento della memoria o l'assenza di freeze sul cabinato. Il percorso software garantisce un clip rettangolare ma non una maschera arrotondata GPU.

## Incremento Beta 6

| Modulo | Intervento |
|---|---|
| Global/FocusOutline.qml | Interpolazione colore con proprietà color tipizzata; alfa costante |
| theme.qml / PlatformBar.qml | Conferma piattaforma senza trasferimento focus; tastiera/gamepad mantengono il cursore; sfondo dei sistemi inattivi trasparente |
| Global/CollectionControls.qml | Focus su filtro, ordinamento e Indietro, separatore non interattivo |
| GameDetails/Button.qml / MediaItem.qml | Riutilizzo del contorno, rimosso vecchio bordo immagine delle miniature; feedback legato al focus |
| GameDetails/GameView.qml | Misura condivisa per copertina e lista delle azioni, margine fisso; focus del menu e delle raccolte esplicito |
| Settings/SettingsScreen.qml / VerticalList/SoftwareListMenu.qml | Contorno per categorie, opzioni e righe dell'elenco; stato corrente distinto dal focus |

I puntini della galleria e i separatori non ricevono il focus, perché non sono controlli selezionabili. Nessuna risorsa cancellata e nessun nuovo effetto grafico dedicato al focus. La verifica nella risoluzione effettiva del cabinato rimane necessaria.

## Incremento Beta 7

| Modulo | Intervento |
|---|---|
| Global/FocusOutline.qml | Proprietà accented distinta dal focus; pulsazione bianca per controlli trasparenti, cromatica per quelli colorati; unico colore animato esposto al titolo; ripristino della fase allo stop |
| Global/PlatformBar.qml | Accento del lampeggio legato allo stato effettivamente aperto di Home, Settings e sistemi |
| Global/ItemBorder.qml | Titolo sincronizzato alla fase del bordo, contrasto del testo adattato al colore della capsula |
| GameDetails/Button.qml | Accento cromatico quando lo sfondo del pulsante è già accentato |

Non sono stati aggiunti timer, player, maschere, risorse o dipendenze. I controlli filtro, ordinamento, Indietro, righe e miniature trasparenti utilizzano il comportamento bianco predefinito. Il contrasto del testo è una scelta grafica da verificare a schermo sui temi disponibili. La resa e il consumo effettivo su Windows necessitano del collaudo nel cabinato.

## Incremento Beta 8

| Modulo | Intervento |
|---|---|
| Global/FocusOutline.qml, ItemBorder.qml | Un solo valore animato per controllo, geometria del bordo e capsula; rimosse proprietà persistent, accented e pulseColor; nessun nuovo shader o timer |
| Global/PlatformBar.qml, theme.qml | Bordo solo su focus; barra sopra la galleria, Indietro gestisce chiusura |
| GameDetails/Button.qml, GameView.qml, CollectionControls.qml | Play unico pulsante accentato, icone senza bordo permanente; stesso SVG Indietro con misura 19 vpx |
| GameDetails/MediaView.qml, GameView.qml, MediaItem.qml | Stato galleria esplicito, modello condiviso, unico indice ListView, video condizionato a enabled/focus/visibilità, ritaglio riga e contatore oltre 8 |
| Global/ButtonHelpBar.qml, utils.js | Risoluzione dei suffissi espliciti e conversione ultima cifra esadecimale in codice decimale |

Pulizia: rimossi tutti gli 80 file in assets/images/keyboard, ftue.mp4 e crt.frag con le relative cartelle, desktop.ini, e 13 immagini: background-gradient.png, background.jpg, borderimage.gif, faviemptycon.svg, ftueBG01.jpeg, gameOS-logo.png, simpleOS-logo.png, icon_details.svg, scanlines-vert.png, scanlines.png, scanlines_v2.png, screenshot.png, searchicon.svg. I file QML HeaderBar, ListTopGames e Search erano già assenti nella Beta 7. Le 20 risorse controller non numerate restano fino al collaudo; non vengono caricate dal codice corrente. Tutti i 112 PNG dei loghi piattaforma sono conservati, così come licenza, font e suoni. Nessuna modifica al repository GitHub.

La revisione ha attraversato tutti i riferimenti locali e le risorse dinamiche (loghi e icone controller); non equivale a un collaudo Qt o a una riproduzione del freeze. Il ritaglio riguarda la sola riga Media per non alterare gli altri caroselli. Il raggio, la palette, le dimensioni delle miniature e il player esistente restano invariati. La galleria non promette di riprendere il video dal timestamp precedente: il player arresta/riapre la sorgente.

## Incremento Beta 9

- `theme.qml`: nuova funzione backToPlatformBar(), distinta dalla cronologia previousScreen() ancora usata nei dettagli. Applica le impostazioni salvate e conserva la pagina aperta. Non altera lastState o lastGame.
- `GridView/GridViewMenu.qml`, `VerticalList/SoftwareListMenu.qml`, `Global/CollectionControls.qml`: Back da contenuti e filtri sempre diretto alla barra.
- `Settings/SettingsScreen.qml`: controllo Indietro QML con focus tastiera/gamepad, nessun MouseArea. Navigazione fra intestazione e due colonne. Mantiene i comandi sinistra/destra per i valori; per raggiungere le categorie dalle opzioni si usa Su fino alla freccia, poi Sinistra.
- `Global/ItemBorder.qml`, `Global/FocusOutline.qml`: proprietà breathOpacity condivisa con il bianco della capsula; testo nero e opaco, nessun nuovo timer o shader.
- `Global/PlatformBar.qml`: precedente fix di ritaglio incluso. Larghezza e passo delle schede conservati nella simulazione geometrica a scala lineare.

## Incremento Beta 10

- Global/ItemBorder.qml: eliminata la dipendenza del colore della capsula da breathOpacity, mantenuta la proprietà breatheTitle e la fase geometrica.
- Global/PlatformBar.qml: compactTileWidth mantiene la formula Beta 9; homeTileScale = 1.25 e tileWidth applica il fattore solo in Home. Il passo fra rettangoli conserva 10 vpx di spazio; il margine anti-ritaglio di 4 vpx resta. Qt.callLater e forceLayout riallineano la lista una volta dopo il cambio di dimensione.
- Nessun nuovo player, timer, shader, asset o dipendenza.

## Incremento Beta 11

| Moduli | Intervento |
|---|---|
| Global/ScrollFade.qml, theme.qml | Due rettangoli a gradiente per viewport, un footer condiviso. Nessun nuovo shader, timer o effetto di sfocatura; nessun input. |
| ShowcaseViewMenu, GridViewMenu, SoftwareListMenu, SettingsScreen, GameView | Limiti legati all'area effettiva di scorrimento e altezza guida, protezione del currentItem. |
| SettingsScreen | Un solo set di ListModel per entrambi i layout, orientamento e geometria dipendenti dalla preferenza; commit dei valori comune, nessun secondo pannello duplicato. |
| MediaView, GameView, PreviewPlayer | Finestra limitata a 5 miniature, senza player aggiuntivi; riuso di PreviewPlayer, arresto al cambio media o perdita focus. Immagini asincrone dimensionate; niente blur nuovo. |
| PlatformBar, icon_scroll_arrow.svg | Fix Beta 10 inclusi: frecce di continuazione, intervallo di sistemi interi. |

La sfumatura inferiore si riduce quando la selezione è vicina al bordo: il contrasto ha precedenza sull'altezza nominale. GameView usa sempre i suoi asset ed effetti preesistenti. Il bordo video è disegnato solo quando il backend espone un rettangolo utile o metadati di risoluzione; un backend che non fornisce tali informazioni può mostrare il video senza bordo invece di disegnare una cornice imprecisa. Non è stato aggiunto alcun player per generare poster dei filmati: resta l'icona media. Per la galleria il 15% è una scelta grafica iniziale, non una misurazione di luminanza. Nessuna nuova dipendenza esterna, nessuna eliminazione di risorse rispetto alla Beta 10 con fix. Il test statico delle dipendenze segue i componenti raggiungibili e i riferimenti letterali; non prova l'assenza di deadlock nativi.

## Beta 11 — Fix 1

Il cambiamento della sfumatura inferiore era causato da `protectedBottom`: collegava l'altezza globale al currentItem. Rimosso il contratto da tutti i consumatori. Global/HelpFade.qml centralizza il gradiente di altezza fissa anche in GameView e MediaView; nessuno shader o timer nuovo. Le viste verticali con gradiente sovrapposto usano il margine di scorrimento terminale e l'intervallo highlight per favorire il focus visibile; su viewport molto piccole o celle particolarmente alte il margine è limitato allo spazio disponibile. GameView preserva lo scorrimento normale, usando il gradiente dietro le miniature. Il blocco informativo si muove con l'header effettivo, mantenendo la geometria della locandina e separando l'opacità dal focus. Il margine interno dei pulsanti è maggiore dell'espansione massima. La rimozione dello sfondo delle categorie non cambia il modello Settings. La funzione moveCursor usa limiti inclusivi -1/platformCount, senza wrap. Nessuna risorsa eliminata, nessuna dipendenza esterna aggiunta.

## Beta 11 — Fix 2

GridScrollFade è un componente specifico per la struttura dei delegate di GridView. L'overlay viene inserito nel contentItem della vista, compensando contentX/contentY affinché non scorra insieme alle carte. Le sfumature non leggono currentItem, currentIndex, activeFocus, atYBeginning o atYEnd. Lo stacking usa gli z già esistenti dei delegate (1/10) e z=9 per il player condiviso con focus, rispetto a z=5 delle sfumature. Gli HelpFade esterni occupano soltanto i margini e la fascia sottostante, allineati allo stesso gradiente. Il gradiente globale rimane attivo per le altre viste previste, non sopra GridView. Rimosso il margine terminale di 200 vpx circa introdotto nel Fix 1, sostituito da 12 vpx. Nessun nuovo shader, timer, player o libreria esterna. Il comportamento è verificato staticamente e con una simulazione geometrica; la resa reale e la combinazione con il backend video di Windows richiedono collaudo Pegasus.

## Beta 11 — Fix 3

La Home manteneva ancora fadeClearance e SnapOneItem sulla ListView verticale. La rimozione riduce lo scorrimento anticipato della raccolta, mantenendo ApplyRange sull'intera viewport salvo 12 vpx. GridScrollFade offre ora layerZ (5 predefinito per GridView; 0 per Home). In Home le cinque HorizontalCollection dispongono di un gradiente interno solidale con la viewport verticale, anche durante lo scorrimento orizzontale. Il piano interno resta presente anche se la raccolta perde il focus; sono i delegate e il player selezionati a passare sopra. L'underlay comune può scurire anche le zone trasparenti fra le copertine ma non varia col focus. Le raccolte di GameView non attivano il nuovo livello. Nessun nuovo timer, shader, player, clone di artwork o dipendenza esterna. Il comportamento reale di ListView e la resa visiva vanno comunque provati su Pegasus Windows.

## Beta 12 — revisione incrementale

La Beta 12 parte dalla Beta 11 Fix 3, non dalla master originale. Il repository remoto non è stato modificato.

- Grid/Box Art: margine interno per il bordo, scala 0,95/1, contorno proporzionato all'area dipinta. Capsula indipendente dal respiro, larghezza limitata anche alla viewport, compensazione orizzontale. In un PNG trasparente il perimetro segue il rettangolo dell'intera immagine (scelta A, senza analisi del canale alpha). Cella Box Art di proporzioni comuni ricavate da un campione di massimo 5 giochi, rapporto altezza/larghezza limitato a 0,65–1,65.
- Settings: separazione modifica/navigazione, modifica provvisoria solo in opzioni lunghe (>6), scrittura api.memory una volta alla conferma; Back annulla. Le opzioni con 2–6 valori sono segmenti salvo switch e palette. Prevengono la modifica involontaria durante la navigazione laterale.
- List: un solo pannello dettagli per gioco, una sola galleria (lo stesso componente MediaView), ListView per i media con delegate virtualizzati. Nessun player nella lista o nelle miniature, il player resta nella galleria e si attiva soltanto a galleria visibile e con focus. Le immagini sono asincrone e limitate tramite sourceSize quando appropriato. La descrizione è delimitata all'area disponibile e non scorre automaticamente; ciò evita movimento continuo delle informazioni, ma descrizioni molto lunghe possono essere troncate. Il pannello non ha le proposte di giochi correlati. La List mantiene un look uniforme con metadati su due righe, slot copertina fisso.
- Game Background None: sorgente vuota e Loader blur inattivo. Funzioni comuni in utils.js per media e sfondo; rimosso GridSpacer inutilizzato da GameView e proprietà games inutilizzata da GridSpacer. Corretto default legacy Dynamic Wide in Wide.
- Rimangono unicamente i cicli di animazione già previsti (contorni/spinner); nessun nuovo timer ripetuto e nessuna nuova dipendenza esterna. Il salto alfabetico usa un ciclo limitato alla dimensione del modello, su comando e senza autorepeat.
- Rischio freeze: non può essere escluso dal solo audit e dai test JS. Verificare su Windows/Pegasus con il backend grafico effettivo, particolare attenzione a clip, delegati e shader già presenti in RoundedArtwork. I nuovi pannelli non introducono shader personalizzati; FastBlur è un effetto già presente e resta opzionale.

## Beta 13 — revisione incrementale

- Nuove chiavi memorizzate: Hide titles in Home, Hide titles in Grid View, Game details view, Game details background, List density, List show media, Game details show media, Show related games. Le vecchie chiavi vengono lette come fallback, senza riscriverle o cancellarle. In assenza di nuova preferenza titolo, si inverte Always show titles. Per lo sfondo precedente Video preview = Yes prevale se l'utente non usava Full details view (il vecchio codice sospendeva il video in Details). Le preferenze audio/scanline rimangono salvate. La nuova impostazione viene persistita alla conferma.
- I modelli Settings dinamici contengono solo opzioni pertinenti; le righe controller non vengono ricreate quando cambiano le opzioni subordinate. Le chiavi sono differenziate per modello anche se due righe hanno lo stesso nome visibile.
- GameView: display e sfondo sono indipendenti, anche Details può visualizzare Video dietro il pannello informativo. Nessuna scanline in None. I modelli delle raccolte sono in Loader condizionali; quando non ci sono dati o la sezione è disabilitata il modello è vuoto e la riga ha altezza zero. Navigazione verticale limitata alle righe disponibili. Show media nella List e nei dettagli è separato.
- Rimosso il blur dalle due viste e la randomizzazione dalla funzione di sfondo. Fallback video: screenshot, poi fanart; il player esistente gestisce la propria condizione di errore. Non è stato modificato il suo funzionamento interno o introdotto un watchdog, come richiesto.
- LetterOverlay condiviso con un'animazione non ripetuta di pari durata (500 ms di attesa + 500 ms dissolvenza); riavvio controllato su ulteriore salto. Nessuna nuova dipendenza esterna. RoundedArtwork: allineamento superiore opt-in, applicato anche ai percorsi di rendering alternativi.
- Non è stato possibile verificare effetti grafici, ombre, modelli Pegasus o comportamento reale di focus dell'ObjectModel nell'ambiente privo dei plugin QML. Il problema storico dei video intermittenti non è risolto né indagato in questa release.

# Beta 14 — audit incrementale

Base: Beta 13 funzionante segnalata dall'utente, non il repository remoto.
- `theme.qml`: chiavi nuove indipendenti; migrazione palette; ritorno dalla sessione con ordinamento, preferiti, indice e identificazione del gioco; guardia temporanea per invio diretto. I dati temporanei vengono puliti anche nel percorso d'errore.
- `Settings/SettingsScreen.qml`: aggiornamento soltanto della coda del modello quando cambia Background List; non ricrea il delegate modificato; nessun selettore nascosto navigabile. Il nome List game view evita l'ambiguità con Game View (Grid/List).
- `VerticalList/SoftwareListMenu.qml`: dimensionamento del contenitore indipendente dall'altezza dipinta, senza dipendenza circolare tra altezza hero e cover; descrizione limitata allo spazio utile; modi sintetici con logo statico o titolo; nessuna anteprima video automatica aggiunta. Il pannello può variare in altezza quando arrivano le immagini asincrone.
- `GameDetails/Button.qml`: sostituita proprietà fillOnFocus con accentFill; due sole istanze Play. Nei nuovi colori chiari il testo accent è scuro per leggibilità; le icone restano bianche. Blue mantiene il testo originale.
- `GameDetails/GameView.qml`: ripristino immediato e singolo tentativo successivo a 120 ms, annullato lasciando le azioni; nessun polling. La fluidità reale dello scroll richiede collaudo.
- `Global/BackgroundTopFade.qml`: rettangolo con gradient nativo, senza nuove texture o shader; colore superiore coerente con la barra. La giunzione verticale della List non riceve un nuovo contorno. Il gradiente superiore non oscura i contenuti in primo piano.
- `GridView/GridScrollFade.qml`, `GridView/GridViewMenu.qml`, `utils.js`: utilizzo di contentY, originY, cellHeight; tolleranza 2 pixel scalati e altezza massimo 72 pixel scalati. Il gradiente non invade la riga successiva; niente animazione residua del gradiente superiore in Grid. Il ritorno individua il gioco con una scansione finita del solo modello corrente (una volta); fallback all'indice valido se assente.
- `Global/ButtonHelpBar.qml`: testo contestuale senza mutare i ListModel dei pulsanti.
- `GameDetails/MediaView.qml`: riuso degli SVG; permane la navigazione a giro della galleria.
- Dipendenze: 36 QML raggiungibili, 32 import locali, 37 riferimenti statici a risorse, 13 funzioni Utils usate; nessuna nuova dipendenza esterna. 10 viste rilevate con input protetto. Node usato esclusivamente nei test. Licenza e risorse originali rimanenti byte-identiche rispetto a Beta 13.
- Non è possibile garantire assenza di deadlock nativi, correttezza delle texture video o comportamento del backend Windows senza Pegasus reale. I rischi video già noti restano aperti.

## Beta 14 — Fix 1

La preferenza Home on game select è indipendente dalla chiave On game select già usata dalla griglia. HorizontalCollection ha una proprietà launchOnSelect disattivata per default; soltanto le cinque istanze di ShowcaseViewMenu la collegano alle impostazioni Home. I suggerimenti GameView mantengono l'apertura dei dettagli e la galleria usa il proprio delegate. Nessun nuovo player, timer, import o asset; percorso launchGame già protetto e salvataggio riga/colonna prima dell'avvio. Al rientro una scansione finita della raccolta corrente cerca l'identità del gioco eventualmente riordinato; se assente viene mantenuto l'indice valido più vicino. Le raccolte casuali possono essere diverse al rientro.

# Beta 15 — audit incrementale

- Base verificata: Beta 14 Fix 1. L'uso di `game.files` e del percorso `path` è documentato nella API Pegasus (https://pegasus-frontend.org/docs/themes/api/); si tratta di un'API sperimentale, perciò la lettura è protetta con fallback. La chiave non dipende dal titolo quando esistono percorsi ROM; normalizza separatori e case Windows, ordina e deduplica i percorsi. In assenza di file usa titolo e collezioni; in caso di identità ambigue o mancanti non promette il recupero del gioco esatto. L'indice globale non viene accettato come identità se esiste una chiave diversa. La posizione di griglia resta un fallback valido.
- `theme.qml`: salvataggio identità, collezione, cronologia e campione Home; pulizia delle chiavi temporanee nei percorsi di ritorno/errore. Debug registra titolo/indice in salvataggio e ripristino, senza percorsi ROM nei messaggi. Non cambia la configurazione dei giochi. La ricerca globale avviene solo al rientro e la griglia ricerca una volta nel modello filtrato; non ci sono cicli senza limite.
- `ShowcaseView/ShowcaseViewMenu.qml`, `ListRecommended.qml`, `utils.js`: campione e scelta casuale posseduti dal tema, non dal Loader. La ricostruzione Recommended verifica gli indici salvati e scansiona il modello solo se necessario, evitando scansioni per delegate. Se ROM o raccolte diventano indisponibili, il campione può ridursi. Favorites, Recently Played e Most Played non congelati.
- `GridView/GridViewMenu.qml`: differimento singolo di 100 ms dopo caricamento/focus o aggiornamento count; protegge l'indice finché il ripristino è in sospeso. Non è una prova che i modelli su Windows siano sempre assestati entro tale intervallo.
- `LaunchGame.qml` e `Global/LetterOverlay.qml`: riuso del rettangolo e dello stile del salto alfabetico (comportamento originale immutato), rimozione dell'animazione infinita dello spinner. Sequenza finita con unico dispatch dopo il nero. Guardie di avvio e recupero preesistenti conservate. Non controlla le finestre MAME, che possono introdurre transizioni proprie. Se il backend non disegna l'ultimo frame, l'effetto visibile può differire.
- Due SVG launch_arc.svg e launch_ring.svg non più referenziati, conservati per aggiornamento senza eliminazioni. Nessun nuovo asset o modulo esterno. Licenza e risorse byte-identiche rispetto alla Beta 14 Fix 1.
- La causa del salto adiacente in Arcade resta ipotesi: non è stata osservata durante un runtime Pegasus Windows. La modalità List mantiene il suo ripristino basato sull'indice; la modifica richiesta riguarda Home/Grid e identità globale.

## Beta 15 — Fix 1
- Causa del taglio in Grid: ripristino con Visible, che accetta una cella parzialmente visibile. Home non richiamava un posizionamento completo dopo la selezione.
- Contain applicato dopo layout/focus; margine aggiuntivo limitato alle coordinate effettive della riga e ai limiti della vista. Nessun nuovo timer o polling.
- Verificati 45 gruppi di test JS/handler e analisi statica di 36 QML. Non è stato eseguito Pegasus con MAME sul cabinato.

## Beta 16
- Base: Beta 15 Fix 1. Nuova preferenza List width, alias di salvataggio per le tre etichette General, migrazione palette compatibile con le precedenti.
- Separati contesto di provenienza e sistema visualizzato; la cronologia conserva schermate, non catene di suggerimenti. Vecchie chiavi temporanee della cronologia eliminate solo al recupero; nessun azzeramento delle preferenze.
- Tinta dei glifi tramite alpha nel backend OpenGL; fallback condiviso bianco/scuro nel renderer software, che può avere una tonalità leggermente diversa dal testo. Quattro loghi con pixel multicolore non sono ricolorati. Risorse originali mantenute. La barra usa indici di schede interi anche nell'animazione.
- 48 gruppi di test Node.js e verifica statica di 37 QML e risorse; Qt 5.15.15 carica i sorgenti fino alla risoluzione degli import (93 diagnostiche di moduli mancanti, nessun altro errore riportato). Non costituisce una compilazione completa o un collaudo grafico Pegasus/MAME Windows. Prestazioni ColorOverlay e transizioni vanno verificate sul dispositivo.

## Beta 17 — audit
- Base immutata Beta 16; 51 gruppi JS simulati e controllo statico di 37 QML, 10 viste protette, 34 import locali, 38 riferimenti a risorse, 17 funzioni Utils riferite.
- Parser Qt 5.15.15 parziale: import QML di runtime non disponibili, nessun altro errore riportato dal controllo del componente. Non certifica la risoluzione dei tipi/segnali/backend su Pegasus Windows.
- Nessun nuovo modulo richiesto oltre QtQuick/QtMultimedia già usati. MediaPlayer.error e VideoOutput.sourceRect sono API Qt 5; contentRect letta dinamicamente con fallback. Watchdog one-shot, release differito dai callback, retry limitato e ciclo esplicito solo su EndOfMedia. Nessun polling permanente.
- Il log non prova che i pixel del video siano realmente presentati. Il fix video e il riallineamento al rientro richiedono test sul cabinato reale; i test automatici simulano gli stati e la geometria.

## Beta 18 — audit di rilascio
- Rimozione del recupero automatico video: unico timer locale per il debounce della selezione, loop nativo e segnalazione degli errori del backend senza retry. Il log viene emesso solo con Debug mode attivo.
- La maschera OpenGL viene predisposta prima del ritardo di avvio e non è legata a ready; nessuna maschera attiva sul backend software. Nessun nuovo modulo Qt.
- Verificati 52 gruppi di test JS e 37 componenti QML tramite controlli statici; nessun test di riproduzione su Pegasus Windows.
- Test delle quattro combinazioni di opzioni condizionali General, ordine delle miniature, alias delle preferenze e nuovo riallineamento Home dopo la riattivazione della guida, anche con movimento laterale.

## Beta 19 — input e scorrimento
- 54 gruppi di test JavaScript e verifica statica di 39 componenti QML, 10 viste protette. Verificati insieme i modelli condizionali General, la priorità e il ritaglio dei bersagli, il blocco durante le transizioni, la galleria e la guida.
- Un unico MouseArea a livello di tema, non acquisisce focus; i bersagli QML registrati solo quando richiesti, nessun polling. Quattro cursori Canvas, nessuna dipendenza esterna aggiunta.
- Il click destro riutilizza i percorsi Back del tema. Il menu nativo Pegasus non è esposto dal codice del tema: usare il tasto Back configurato in Pegasus.
- Nessuna modifica alla gestione multimediale o al backend. Nessun watchdog e nessun retry video.
- Non è stato possibile effettuare un collaudo QML completo: gli strumenti e moduli QtQuick di runtime necessari non sono installati in questo ambiente. Da convalidare su Pegasus Windows con test reali di mouse e gamepad.

## Beta 20 — input ibrido e scrollbar
- Un solo gestore centrale degli eventi; cattura del trascinamento con priorità, rilascio, annullamento e disattivazione; timer one-shot esclusivamente per l'inattività del puntatore. Nessun nuovo modulo Qt.
- Le scrollbar calcolano l'offset entro i limiti della Flickable senza cambiare direttamente l'indice selezionato; i pannelli modali bloccano i bersagli sottostanti.
- Il salto lettera risolve gli indici a partire dal modello attuale; nessuna cache persistente.
- 58 gruppi Node.js e verifica statica di 41 QML, 10 viste protette. Nessuna verifica runtime completa: i moduli QtQuick necessari non sono installati in questo ambiente.
- Nessuna modifica al player video. Menu nativo Pegasus non comandabile attraverso l'API QML pubblica; il click sull'icona Home già attiva porta il focus alla stessa, il Back hardware rimane disponibile.

## Beta 21 — ergonomia mouse e tastiera
- Go to è presente soltanto con ordinamento Title; la navigazione della barra salta automaticamente questa voce quando assente. Mouse e comandi hardware condividono la funzione di apertura del pannello e gli stessi gruppi alfabetici.
- La grafica Floating è separata dal bersaglio del mouse. Le barre verticali non occupano il bordo destro; nessuna modifica al gesto nativo del frontend.
- List: le dimensioni della parte alta dipendono dallo spazio residuo della viewport, non da una frazione fissa; controlli e media riservati prima del testo. Nessuna Flickable aggiunta nel pannello destro.
- 61 gruppi di test JavaScript e verifica statica di 41 componenti QML. Il comportamento visivo e il gesto nativo richiedono prova sul cabinet Windows; il runtime Pegasus/QtQuick non è disponibile per collaudo completo in questo ambiente.

## Beta 21 fix 1 — scrollbar sistemi
- Riutilizzato PointerScrollBar con intervallo discreto opzionale; il comportamento Flickable resta quello precedente. Nessun nuovo timer o dipendenza.
- 63 gruppi di test JavaScript e verifica statica di 41 QML; prova visiva e input reali da effettuare in Pegasus Windows.

## Beta 21 fix 2 — galleria multimediale
- Eliminato il contatore; riutilizzata la scrollbar discreta Floating con un'autorizzazione specifica al trascinamento nella galleria. La selezione del media resta indipendente dal browsing della finestra; nessuna modifica al player o al backend multimediale.
- 64 gruppi di test JavaScript e verifica statica di 41 QML. Collaudo visivo e input reali ancora da effettuare in Pegasus Windows.

## Beta 21 fix 3 — puntatori
- Canvas originale, senza immagini esterne; Arcade non dipende più dal colore del tema. Lightgun e Cartoon condividono il disegno fra puntatore e anteprima, con hotspot distinti. Selettore e migrazione delle preferenze verificati.
- 66 gruppi di test JavaScript (incluse operazioni Canvas simulate) e controllo statico di 41 QML. Collaudo grafico e input reale su Pegasus Windows da effettuare.

## Beta 21 fix 4 — stati vuoti
- Componente EmptyCollection condiviso, senza input o player aggiuntivi; distinzione tramite conteggio del modello sorgente e filtro. Icone SVG monocromatiche chiare/scure per entrambi i renderer.
- 68 gruppi di test JavaScript e controllo statico di 42 QML. Collaudo visivo e reale in Pegasus Windows da effettuare.

## Beta 21 fix 5 — video galleria
- Modificata soltanto la condizione requested della galleria; mantenuti enabled, visible, isVideo e le protezioni di PreviewPlayer, inclusa Qt.ApplicationActive. Nessun nuovo timer, retry o watchdog.
- 69 gruppi di test JavaScript e controllo statico di 42 QML. Collaudo multimedia reale su Pegasus Windows da effettuare.

## Beta 21 fix 6 — valori iniziali
- Un solo resolver per runtime e Settings; mantenute le chiavi di memoria e le migrazioni palette, puntatori, titolo e dettagli. Nuovi default applicati alle preferenze mancanti, non ai valori esplicitamente salvati.
- Unico QML modificato: theme.qml. 70 gruppi di test JavaScript e verifica statica di 42 QML senza errori. qmllint non disponibile (eseguibile Qt 5 mancante); collaudo Pegasus reale da effettuare.

## Beta 21 fix 7 — Media List
- Modificato solo il valore predefinito List show media nel resolver condiviso. Test aggiornato per verificare sia il nuovo default sia la conservazione di No salvato.

## Beta 21 fix 8 — posizione Settings
- Reset deterministico del ListView mediante forceLayout, currentIndex e positionViewAtBeginning, senza timer o cambiamenti al modello delle preferenze. Highlight non attivo escluso dallo scorrimento automatico.
- 71 gruppi di test JavaScript e verifica statica di 42 QML senza errori. Resta il collaudo visivo su Pegasus.
