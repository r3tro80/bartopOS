"""Verifica locale delle risorse e dei riferimenti QML; non compila o esegue Pegasus."""
from pathlib import Path
import re,sys
root=Path(__file__).resolve().parents[1]
qmls=sorted(root.rglob('*.qml'))
js=(root/'utils.js').read_text()
names=set(re.findall(r'^function\s+(\w+)',js,re.M))
errors=[]; refs=0; imports=0; utilrefs=set(); graph={}
for p in qmls:
    s=p.read_text()
    graph[p.stem]=[]
    for name in re.findall(r'\b([A-Z]\w*)\s*\{',s):
        if name in {f.stem for f in qmls} and name!=p.stem: graph[p.stem].append(name)
    for m in re.finditer(r'^import\s+"([^"]+)"',s,re.M):
        if not m[1].startswith('qrc:'):
            imports+=1
            if not (p.parent/m[1]).exists(): errors.append((p,m[1]))
    for m in re.finditer(r'["\']((?:\.\./)?assets/[^"\']+\.(?:png|svg|ttf|wav|jpg|jpeg|gif|mp4|frag))["\']',s,re.I):
        refs+=1
        if not (p.parent/m[1]).is_file(): errors.append((p,m[1]))
    for m in re.finditer(r'(?<!Pegasus)\bUtils\.(\w+)',s):
        utilrefs.add(m[1])
        if m[1] not in names: errors.append((p,'Utils.'+m[1]))
seen=set()
def walk(n,stack):
    if n in stack: errors.append(('cycle',n));return
    if n in seen:return
    seen.add(n)
    for d in graph[n]:walk(d,stack|{n})
walk('theme',set())
orphans=set(graph)-seen
if orphans:errors.append(('componenti non raggiunti',sorted(orphans)))
# Contratto arcade: nessuna interazione nativa delle viste.
# Il puntatore opzionale passa esclusivamente dal router del tema.
views=0
for p in qmls:
    s=p.read_text()
    for m in re.finditer(r'(?m)^([ \t]*)(?:ListView|GridView)\s*\{',s):
        views+=1
        tail=s[m.end():].splitlines()[:8]
        if not any(t.strip()=='interactive: false' for t in tail):
            errors.append((p,'vista interattiva'))
        if not any(t.strip()=='keyNavigationEnabled: true' for t in tail):
            errors.append((p,'navigazione tastiera non esplicita'))
    if re.search(r'\b(?:TextInput|TextField|TextEdit|searchTerm|searchActive|toggleSearch|MouseHover)\b',s):
        errors.append((p,'ricerca / impostazione mouse residua'))
    if p.name!='theme.qml' and re.search(r'\b(?:MouseArea|TapHandler|WheelHandler|DragHandler|HoverHandler|MultiPointTouchArea)\s*\{',s):
        errors.append((p,'interazione di puntamento residua'))
theme=(root/'theme.qml').read_text()
if not all(t in theme for t in ('id: pointerBlocker','cursorShape: Qt.BlankCursor','acceptedButtons: Qt.AllButtons','focus: false','onWheel: {','wheel.accepted = true','settings.EnableMouse !== "Yes"','propagateComposedEvents: false')):
    errors.append(('theme.qml','protezione puntatore incompleta'))
# La nuova architettura non deve reintrodurre Loader di pagina duplicati.
if 'PlatformBar {' not in theme or 'id: mainContent' not in theme:
    errors.append(('theme.qml','barra comune o loader contenuto assente'))
if (root/'Global/HeaderBar.qml').exists() or any(re.search(r'\bHeaderBar\s*\{',f.read_text()) for f in qmls):
    errors.append(('HeaderBar','modulo obsoleto ancora presente'))
if any(x in theme for x in ('id: showcaseLoader','id: gridviewloader','id: listviewloader')):
    errors.append(('theme.qml','loader precedente duplicato'))
for f in ('GridView/GridViewMenu.qml','VerticalList/SoftwareListMenu.qml'):
    if 'CollectionControls {' not in (root/f).read_text():
        errors.append((f,'controlli di collezione assenti'))
if 'setting: "Grid,List"' not in (root/'Settings/SettingsScreen.qml').read_text():
    errors.append(('SettingsScreen','selettore Grid/List mancante'))
# La schermata loading non deve diventare uno stato persistito o richiamare
# direttamente l'emulatore: il dispatch resta nel tema e il timer è one-shot.
if ('id: launchOverlay' not in theme or 'onReadyToLaunch: root.dispatchLaunch()' not in theme or
        'launchTarget.launch()' not in theme or 'launchgamescreen' in theme or
        'gameviewloader' in theme or 'settingsloader' in theme):
    errors.append(('theme.qml','integrazione loading/pagine incompleta'))
if not all(x in (root/'GameDetails/LaunchGame.qml').read_text() for x in ('Loading...','Please wait','cancelRequested','LetterOverlay {','loading.readyToLaunch()')):
    errors.append(('LaunchGame.qml','overlay incompleto'))
# Contratto del bordo condiviso e del ritaglio dei media.
rounded=(root/'Global/RoundedArtwork.qml').read_text()
outline=(root/'Global/FocusOutline.qml').read_text()
bar=(root/'Global/PlatformBar.qml').read_text()
border=(root/'Global/ItemBorder.qml').read_text()
if rounded.count('clip: true') < 2 or 'property real radius: vpx(12)' not in rounded:
    errors.append(('RoundedArtwork','ritaglio immagine o raggio non coerente'))
if 'FocusOutline {' not in border or 'OpacityMask' in border or 'borderimage.gif' in border:
    errors.append(('ItemBorder','bordo pesante residuo'))
if bar.count('FocusOutline {') != 3 or 'persistent:' in bar or 'visible: focused' not in outline:
    errors.append(('PlatformBar','focus condiviso incompleto'))
if 'border.width: Math.max(1, vpx(2))' not in outline:
    errors.append(('FocusOutline','spessore non uniforme'))
if 'Show launch loading' not in theme or 'settings.ShowLaunchLoading !== "Yes"' not in theme:
    errors.append(('theme.qml','opzione loading non disponibile'))
# Beta 6: focus persistente dopo conferma e copertura dei controlli raggiungibili.
if 'color: opened ? theme.accent : "transparent"' not in bar or 'border.width: 0' not in bar:
    errors.append(('PlatformBar','riquadri inattivi ancora visibili'))
# Beta 8: un contorno geometrico, titolo sincronizzato, controlli trasparenti.
if not all(x in outline for x in ('visible: focused', 'vpx(3) * breath',
        'anchors.margins: -outline.expansion', 'border.color: theme.focusBorder',
        'duration: 900', 'running: outline.breathing')):
    errors.append(('FocusOutline','respiro del bordo incompleto'))
if any(x in outline+bar+border for x in ('persistent:', 'accented:', 'pulseColor')):
    errors.append(('FocusOutline','vecchi stati cromatici residui'))
if not all(x in border for x in ('color: theme.titleBackground', 'color: theme.titleText',
        'root.width * 1.30', 'root.titleOffset(width')) or 'titleExpansion' in border:
    errors.append(('ItemBorder','capsula fissa o limite laterale non coerente'))
button=(root/'GameDetails/Button.qml').read_text()
if not all(x in button for x in ('root.accentFill ? theme.accent : "transparent"',
        'property bool accentFill: false', 'border.width: 0')):
    errors.append(('Button','pulsanti trasparenti o Play non coerenti'))
if 'readonly property bool platformVisible: mainScreen && !launchActive' not in theme or '!galleryOpen' in theme:
    errors.append(('theme.qml','barra non persistente nella galleria'))
gallery=(root/'GameDetails/MediaView.qml').read_text()
if not all(x in gallery for x in ('requested: root.enabled && root.visible && root.isVideo',
        'Keys.onUpPressed: { noteKeyboardInput(); root.platformRequested() }', 'property int mediaIndex: -1',
        'property real backgroundVisibility: 0.15', 'root.visibleCount',
        'mediaPreview.paintedRect', 'root.mediaCount', 'radius: 0',
        'Keys.onUpPressed: { noteKeyboardInput(); backButton.forceActiveFocus() }')) or gallery.count('PreviewPlayer {') != 1:
    errors.append(('MediaView','focus, miniature o player non coerenti'))
helpbar=(root/'Global/ButtonHelpBar.qml').read_text()
if '"-arcade.png" : "-gamepad.png"' not in helpbar:
    errors.append(('ButtonHelpBar','suffissi icone non coerenti'))
for suffix in ('arcade','gamepad'):
    for n in range(12):
        if not (root/f'assets/images/controller/{n}-{suffix}.png').is_file():
            errors.append(('controller','icona mancante',n,suffix))
        if (root/f'assets/images/controller/{n}.png').exists():
            errors.append(('controller','nome legacy residuo',n))
for path in ('assets/images/keyboard','assets/video','assets/shaders'):
    if (root/path).exists():
        errors.append(('assets','cartella obsoleta',path))
for path,minimum in [
    ('Global/CollectionControls.qml',3),
    ('GameDetails/Button.qml',1),
    ('GameDetails/MediaItem.qml',1),
    ('Settings/SettingsScreen.qml',3),
    ('VerticalList/SoftwareListMenu.qml',1),
]:
    if (root/path).read_text().count('FocusOutline {') < minimum:
        errors.append((path,'contorno focus assente'))
gameview=(root/'GameDetails/GameView.qml').read_text()
if 'root.actionsTop - vpx(24) - root.heroGap' not in gameview or 'header: Item { height: root.heroHeight }' not in gameview:
    errors.append(('GameView','geometria copertina/pulsanti non condivisa'))
if not all(x in gameview for x in ('accentFill: true', 'iconSize: vpx(19)',
        'onPlatformRequested: focusPlatformBar()', 'root.galleryOpen ? 1 : 0',
        'mediaScreen.openAt(index)', 'model: root.gameMedia', 'title: "Media"\n            clip: true')):
    errors.append(('GameView','integrazione galleria o pulsanti incompleta'))
# Beta 9: ritorno alla barra senza navigazione nella cronologia.
for path in ('Global/CollectionControls.qml', 'GridView/GridViewMenu.qml',
             'VerticalList/SoftwareListMenu.qml', 'Settings/SettingsScreen.qml'):
    source=(root/path).read_text()
    if 'backToPlatformBar()' not in source or 'previousScreen()' in source:
        errors.append((path,'Back cambia ancora pagina'))
settingsscreen=(root/'Settings/SettingsScreen.qml').read_text()
if not all(x in settingsscreen for x in ('id: backButton', 'focused: backButton.activeFocus',
        'root.focusBackButton(false)', 'root.focusBackButton(true)',
        'iconSource: "../assets/images/icon_back.svg"', 'width: vpx(19)',
        'root.returnFromBackButton()')):
    errors.append(('SettingsScreen','freccia non raggiungibile'))
if 'opacity: outline.breathOpacity' not in outline or 'readonly property real breathOpacity:' not in outline:
    errors.append(('FocusOutline','opacità non condivisa'))
if not all(x in bar for x in ('focusGutter: vpx(4)', 'width: bar.tileWidth + 2 * bar.focusGutter',
        'spacing: Math.max(0, bar.tileSpacing - 2 * bar.focusGutter)')):
    errors.append(('PlatformBar','margine per il respiro assente'))
# La barra usa soltanto un intervallo intero di schede, senza ListView parziali.
if not all(x in bar for x in ('homeTileScale: 1.25', 'slotCountForWidth(platforms.width, compact)',
        'tileWidthForSlots(platforms.width, visibleSlots)', 'onVisibleSlotsChanged: revealCursor()',
        'model: bar.visiblePlatformCount', 'bar.firstVisibleIndex + index',
        'Math.floor((width - 2 * focusGutter - (slots - 1) * tileSpacing) / slots)',
        'bar.firstVisibleIndex + bar.visiblePlatformCount < bar.platformCount',
        'height: Math.min(bar.tileHeight, Math.max(0, platforms.height - vpx(24)))')) or 'ListView {' in bar:
    errors.append(('PlatformBar','finestra di sistemi interi non coerente'))
if 'selectionOutline.breathOpacity' in border or 'color: theme.titleBackground' not in border:
    errors.append(('ItemBorder','titolo non bianco fisso'))
# Beta 11: una guida comune, sfumature condizionali e impostazioni condivise.
for f in ('GameDetails/GameView.qml', 'Settings/SettingsScreen.qml'):
    source=(root/f).read_text()
    if 'ScrollFade {' not in source or 'protectedBottom:' in source or 'id: footer' in source:
        errors.append((f,'sfumatura duplicata o protezione focus mancante'))
fade=(root/'Global/ScrollFade.qml').read_text()
if not all(x in fade for x in ('vpx(72)', '!fade.view.atYBeginning', '!fade.view.atYEnd',
    'fade.protectSelection', 'fade.itemBottom')) or 'Timer {' in fade or 'ShaderEffect {' in fade:
    errors.append(('ScrollFade','sfumatura o protezione focus non coerente'))
if not all(x in theme for x in ('id: helpFade','vpx(260)','helpFadeHeight','SettingsLayout:')):
    errors.append(('theme.qml','guida condivisa o preferenza layout mancante'))
if not all(x in settingsscreen for x in ('setting: "Sidebar,Tabs"', 'root.tabsLayout',
    'function saveSetting()', 'settings = readSettings()', 'settingName: "Settings layout"')):
    errors.append(('SettingsScreen','layout o salvataggio comune mancante'))
# Beta 11 fix 1: il gradiente non dipende più dal focus; la copertina segue l'header.
helpfade=(root/'Global/HelpFade.qml').read_text()
if not all(x in helpfade for x in ('height: helpFadeHeight', '1 - helpMargin /')) or 'protectedBottom' in theme:
    errors.append(('HelpFade','altezza dipendente dal focus'))
if any(x not in gameview for x in ('opacity: detailsOpacity', 'content.headerItem.y - content.contentY',
        'topMargin: vpx(24) + root.heroOffset', 'height: vpx(64)', 'Grid.GridScrollFade {')):
    errors.append(('GameView','copertina o margine focus non corretti'))
if 'width: container.width + 2 * focusGutter' not in button or 'anchors.centerIn: parent' not in button:
    errors.append(('Button','bordo privo di margine'))
if 'color: pageRow.selected ? theme.accent : theme.secondary' in settingsscreen or 'color: pageRow.selected ? theme.accent : theme.text' not in settingsscreen:
    errors.append(('SettingsScreen','categorie ancora con contenitore'))
if not all(x in bar for x in ('Math.max(-1, Math.min(platformCount, cursor + direction))',
    'Keys.onLeftPressed: { noteKeyboardInput(); moveCursor(-1) }', 'Keys.onRightPressed: { noteKeyboardInput(); moveCursor(1) }')):
    errors.append(('PlatformBar','limiti orizzontali mancanti'))
# Beta 11 fix 2: la griglia ha due sfumature stabili tra i piani z.
grid=(root/'GridView/GridViewMenu.qml').read_text()
gridfade=(root/'GridView/GridScrollFade.qml').read_text()
if not all(x in gridfade for x in ('parent: fade.view ? fade.view.contentItem : null',
        'x: fade.view ? fade.view.contentX : 0', 'y: fade.view ? fade.view.contentY : 0',
        'property int layerZ: 5', 'z: fade.layerZ', 'anchors.bottomMargin: -fade.footerInset', 'topFadeHeight: vpx(72)')):
    errors.append(('GridScrollFade','sfumature non fissate alla viewport'))
if any(x in gridfade for x in ('atYBeginning', 'atYEnd', 'activeFocus', 'currentIndex', 'currentItem', 'ShaderEffect')):
    errors.append(('GridScrollFade','sfumatura ancora dipendente dalla selezione o shader aggiunto'))
if not all(x in grid for x in ('GridScrollFade {','z: selected ? 9 : 0','bottomMargin: helpMargin + vpx(12)',
        'preferredHighlightEnd: Math.max(0, height - bottomMargin)')) or 'fadeClearance' in grid:
    errors.append(('GridView','ordine video o limite di scorrimento errato'))
for f in ('Global/BoxArtGridItem.qml', 'Global/DynamicGridItem.qml'):
    if 'z: selected ? 10 : 1' not in (root/f).read_text():
        errors.append((f,'delegate selezionato non sopra il gradiente'))
if 'root.state !== "softwaregridscreen"' not in theme:
    errors.append(('theme.qml','gradiente globale sopra il focus della griglia'))
# Beta 11 fix 3: anche le raccolte Home utilizzano tutta la viewport.
home=(root/'ShowcaseView/ShowcaseViewMenu.qml').read_text()
horizontal=(root/'Global/HorizontalCollection.qml').read_text()
if not all(x in home for x in ('GridScrollFade {','bottomMargin: helpMargin + vpx(12)',
        'preferredHighlightEnd: Math.max(0, height - bottomMargin)','snapMode: ListView.NoSnap','layerZ: 5')) or 'fadeClearance' in home:
    errors.append(('ShowcaseView','scorrimento anticipato ancora presente'))
if home.count('verticalFadeView: mainList') != 5 or home.count('z: verticalFadeActive ? 10 : 1') != 5:
    errors.append(('ShowcaseView','raccolte non sopra il gradiente'))
if not all(x in horizontal for x in ('property var verticalFadeView: null',
        'parent: collectionList.contentItem','z: 5','z: root.verticalFadeActive && selected ? 9 : 0',
        'root.y - root.verticalFadeView.contentY','rowFade.pageViewportHeight - root.verticalFadeFooterInset',
        'visible: !!root.verticalFadeView && root.enabled')):
    errors.append(('HorizontalCollection','livelli di focus o coordinate gradiente non coerenti'))
if 'root.state !== "showcasescreen"' not in theme:
    errors.append(('theme.qml','gradiente globale sopra il focus Home'))
# Beta 12: nuova navigazione, pannello List e controlli aggiornati.
listpage=(root/'VerticalList/SoftwareListMenu.qml').read_text()
if not all(x in listpage for x in ('GridScrollFade {','Details.MediaView {','Details.Button {',
    'Utils.gameMedia(game)','function navigateLetter(direction)','collectionControls.focusFilters()',
    'Image.PreserveAspectFit','topFadeEnabled: !(softwarelist.activeFocus',
    'if (softwarelist.activeFocus && game) selectListGame(softwarelist.currentIndex, false)')) or 'gameDetails(' in listpage:
    errors.append(('SoftwareList','pannello, navigazione o galleria incompleti'))
if 'ListPublisher {' in listpage or 'ListGenre {' in listpage or 'PreviewPlayer {' in listpage:
    errors.append(('SoftwareList','raccolte o anteprime video non richieste'))
if 'Utils.gridClippedRowRemaining(' not in grid or 'collectionControls.focusFilters()' not in grid:
    errors.append(('GridView','prima riga o percorso Back errato'))
if not all(x in settingsscreen for x in ('Screenshot,Fanart,Video,None','function acceptSetting()',
    'function changeDraft(direction)','pagelist.forceActiveFocus()','icon_scroll_arrow.svg',
    'settingRow.isSegment','if (editing) changeDraft(-1)')):
    errors.append(('Settings','selettori e modalità di modifica non coerenti'))
if 'settingsPlatformHelp' not in bar or 'name: "Home"; button: "cancel"' not in bar:
    errors.append(('PlatformBar','help Settings non contestuale'))
if 'Utils.gameMedia(game)' not in gameview or 'Utils.detailBackground(game' not in gameview:
    errors.append(('GameView','ordine media o None non condivisi'))
for f in ('Global/BoxArtGridItem.qml','Global/DynamicGridItem.qml'):
    if 'scale: selected ? 1 : inactiveArtworkScale' not in (root/f).read_text():
        errors.append((f,'scala non uniforme'))
# Beta 13: impostazioni condizionali e modalità indipendenti.
if not all(x in settingsscreen for x in ('function syncPlatformOptions()', 'function syncDetailsOptions()',
    'Details,Game Logo,Game Title,Hide', 'Hide titles in Grid View', 'Hide titles in Home',
    'Compact,Normal,Large', 'settings.GameBackground === "Video"', 'settings.GameBackground !== "None"',
    '"Game details show media"', '"List show media"')):
    errors.append(('Settings','modelli condizionali incompleti'))
if any(x in settingsscreen for x in ('settingName: "Randomize Background"', 'settingName: "Blur Background"',
    'settingName: "Full details view"', 'settingName: "Game Logo"', 'settingName: "Video preview"')):
    errors.append(('Settings','righe obsolete'))
if any(x in gameview+listpage for x in ('FastBlur', 'gametitleshadow', 'GameRandomBackground', 'GameBlurBackground')):
    errors.append(('GameView','codice obsoleto'))
if not all(x in gameview for x in ('settings.DetailsShowMedia === "Yes"', 'settings.ShowRelatedGames === "Yes"',
    'function sectionAvailable(index)', 'root.moveSection(1)', 'settings.GameBackground !== "None"')):
    errors.append(('GameView','visibilità e navigazione condizionali incomplete'))
if not all(x in listpage for x in ('settings.ListShowMedia === "Yes"', 'settings.ListDensity', 'alignTop: true',
    'LetterOverlay {', 'letterOverlay.showLetter(')) or 'opacity: row.selected ? 0.85' in listpage:
    errors.append(('SoftwareList','media, densità, copertina o focus'))
if 'LetterOverlay {' not in grid or 'settings.HideGridTitles' not in grid or 'settings.HideHomeTitles' not in home:
    errors.append(('Grid/Home','overlay o titoli indipendenti'))
# Beta 14: nuovi componenti e percorsi separati.
for source,required in [
    (listpage,('settings.ListGameView','settings.ListBackground','settings.ListShowScanlines',
        'BackgroundTopFade {','cover.paintedHeight','information.implicitHeight','height: hero.maxHeight')),
    (gameview,('BackgroundTopFade {','function restoreHero()','heroRestore.restart()','heroRestore.stop()')),
    (grid,('settings.GridGameAction === "Launch game"','launchGame(game)','topFadeHeight: Math.min(vpx(72), remaining)')),
    (settingsscreen,('function syncListBackgroundOptions()','Blue,Porcelain,Amber,Outrun,Miami,Inferno,Electric',
        'Show details,Launch game','Screenshot,Fanart,None','List game view')),
    (helpbar,('settings.GridGameAction === "Launch game"',)),
    (gallery,('icon_scroll_arrow.svg','rotation: 180','rotation: 0')),
]:
    if not all(x in source for x in required):
        errors.append(('Beta 14','integrazione incompleta',required))
# Beta 14 fix 1: solo le cinque raccolte Home ereditano l'avvio diretto.
if home.count('launchOnSelect: settings.HomeGameAction === "Launch game"') != 5:
    errors.append(('ShowcaseView','avvio diretto non distribuito alle cinque raccolte'))
if 'launchOnSelect:' in gameview or 'property bool launchOnSelect: false' not in horizontal:
    errors.append(('HorizontalCollection','suggerimenti GameDetails alterati'))
# Beta 15: identità, campione persistente e transizione a nero.
launch=(root/'GameDetails/LaunchGame.qml').read_text()
letter=(root/'Global/LetterOverlay.qml').read_text()
if not all(x in theme for x in ('savedGameIdentity','savedCollectionName','savedGameOriginIdentity',
        'savedHomeSession','Utils.findGameIndex','homeSessionIndices','onReadyToLaunch: root.dispatchLaunch()')):
    errors.append(('Beta 15','persistenza o dispatch incompleto'))
if 'launchDelay' in theme or 'RotationAnimator' in launch or 'game.launch()' in launch:
    errors.append(('Beta 15','vecchio overlay o dispatch duplicato'))
if not all(x in launch for x in ('LetterOverlay {','color: "black"','to: 1; duration: 300',
        'loading.readyToLaunch()','duration: 50','transition.stop()')):
    errors.append(('Beta 15','transizione non coerente'))
if 'function showLetter(letter)' not in letter or 'navigationLetterOpacityAnimator.start()' not in letter:
    errors.append(('Beta 15','salto alfabetico alterato'))
if not all(x in grid for x in ('restoreGameIdentity','Utils.findGameIndex','id: restoreTimer','repeat: false')):
    errors.append(('Beta 15','ripristino Grid incompleto'))
if not all(x in home for x in ('homeSession.publisher','homeSession.genre','randomIndices: homeSessionIndices',
        'Utils.findGameIndex')):
    errors.append(('Beta 15','ripristino Home incompleto'))
# Beta 16: palette chiara, opzioni e tintura condivisa.
controls=(root/'Global/CollectionControls.qml').read_text()
if not all(t in controls for t in ('["All games", "Favorites"]','["Title", "Genre", "Publisher", "Rating"]',
        'cursor = showFavs ? 1 : 0','function acceptSelection()', 'icon_filter.svg','icon_sort.svg')):
    errors.append(('Beta 16','controlli condivisi incompleti'))
if not all(t in theme for t in ('Porcelain:', 'focusBorder:', 'titleBackground:', 'titleText:', 'footer:', 'displayedCollectionIndex:',
        'gameOriginIdentity','function focusGamePlatformBar()')) or 'lastGame.push' in theme or 'function popLastGame' in theme:
    errors.append(('Beta 16','palette o navigazione incompleta'))
if not all(t in settingsscreen for t in ('Play audio on video thumbnail','Hide help buttons','Show loading screen',
        'setting: "20%,30%,40%,50%"','theme.accentText : theme.toggleOffText')):
    errors.append(('Beta 16','preferenze incomplete'))
if 'settingName: "Debug mode"' in settingsscreen.split('id: advancedSettingsModel')[0]:
    errors.append(('Beta 16','Debug mode ancora in General'))
for p in (root/'assets/images/logospng').glob('*.png'):
    if p.stem.endswith('-dark'): continue
    if not p.with_name(p.stem+'-dark.png').is_file(): errors.append(('Beta 16','fallback logo assente',p.name))
for i in range(12):
    for suffix in ('arcade','gamepad'):
        if not (root/f'assets/images/controller/{i}-{suffix}-dark.png').is_file():
            errors.append(('Beta 16','fallback controller mancante',i,suffix))
# Beta 17: gradiente continuo, piano attivo e margine di guida separato.
if not all(t in helpfade for t in ('0.95','Qt.rgba(fade.footerColor.r','position: 1; color: fade.footerColor')):
    errors.append(('Beta 17','gradiente guida non continuo'))
if not all(t in horizontal for t in ('x: collectionList.contentX - root.x',
        'root.verticalFadeView.width','root.enabled && root.verticalFadeActive')):
    errors.append(('Beta 17','gradiente Home non a piena larghezza'))
if not all(t in gridfade for t in ('holeTop','holeBottom','rightPanelStart','rightPanelEnd','visible: fade.visible')):
    errors.append(('Beta 17','fasce del gradiente sovrapposte'))
if not all(t in grid for t in ('function alignCurrentGame()', 'alignTimer.restart()', 'gamegrid.bottomMargin',
        'gamegrid.currentIndex === index')) or 'mainList.bottomMargin' not in home:
    errors.append(('Beta 17','allineamento al rientro incompleto'))
# Beta 18: separazione Accent/focus mantenuta, solo Porcelain è azzurro.
focus_colors = re.search(r'var focusColors = \{([^}]+)\}', theme).group(1)
expected = {k: '#FFFFFF' for k in ('Blue','Amber','Outrun','Miami','Inferno','Electric')}
expected['Porcelain'] = '#0078D4'
if dict(re.findall(r'(\w+): "(#[0-9A-F]+)"',focus_colors)) != expected or not all(t in theme for t in ('focusBorder: focusColor','titleBackground: focusColor','titleText: light ? "#FFFFFF" : "#000000"')):
    errors.append(('Beta 18','palette focus errata'))
home_settings = settingsscreen.split('id: showcaseSettingsModel')[1].split('property var showcasePage')[0]
rows = re.findall(r'settingName: "([^"]+)"\s+setting: "([^"]+)"', home_settings)
if rows[-1][0] != 'On game select' or [v for k,v in rows if k.endswith(' - Thumbnail')] != ['Wide,Tall,Square']*5:
    errors.append(('Beta 18','ordine opzioni Home errato'))
if '"supergrafx", "model2"' in bar or 'console.warn("[bartopOS] "' not in theme:
    errors.append(('Beta 18','tinta Model 2 o diagnostica incompleta'))
if not all(t in bar for t in ('homeActive && cursor === -1','event.accepted = event.isAutoRepeat','name: "Menu"; button: "cancel"')):
    errors.append(('Beta 17','menu nativo o guida contestuale mancanti'))
preview=(root/'Global/PreviewPlayer.qml').read_text()
if not all(t in preview for t in ('MediaPlayer {','VideoOutput {','playerLoader.active = false','player.hasVideo',
        'output.sourceRect','loops: preview.loop ? MediaPlayer.Infinite : 1','MediaPlayer.EndOfMedia','nextLogPosition',
        'Qt.ApplicationActive','onError: preview.fail')) or 'visible: preview.ready' in preview:
    errors.append(('Beta 17','gestione video o diagnostica incompleta'))
if any(t in preview for t in ('watchdog','retryCount','retireTimer','recoveryDelay','recreate after end/error')):
    errors.append(('Beta 18','recupero video automatico residuo'))
highlight=(root/'Global/ItemHighlight.qml').read_text()
if not all(t in highlight for t in ('OpacityMask','radius: vpx(12)','layer.enabled: root.selected && root.playVideo')) or 'layer.enabled: preview.ready' in highlight:
    errors.append(('Beta 18','maschera video non predisposta prima dell’avvio'))
# Release 2.0: nessuna esclusione dalla tinta dei loghi di piattaforma.
if 'tintEnabled: true' not in bar or 'indexOf(platformFilename)' in bar:
    errors.append(('2.0','tinta piattaforme non uniforme'))
if not re.search(r'(?m)^version: 2\.0$', (root/'theme.cfg').read_text()):
    errors.append(('2.0','versione tema errata'))
print('Viste protette:',views)
print('QML:',len(qmls),'componenti raggiunti:',len(seen),'import locali:',imports,'riferimenti risorse:',refs,'funzioni Utils richiamate:',len(utilrefs))
print('Errori:',errors)
sys.exit(bool(errors))
