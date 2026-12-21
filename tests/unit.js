/* Test in Node.js del codice JS e degli handler estratti; non è il runtime Pegasus. */
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const root = path.join(__dirname, "..");
const read = file => fs.readFileSync(path.join(root, file), "utf8");
const ctx = vm.createContext({ console, api: { keys: {} } });
vm.runInContext(read("utils.js"), ctx);
let n = 0;
function test(name, fn) {
  fn(); console.log("OK " + name); n++;
}
const call = (name, ...args) => ctx[name](...args);
test("ricerca letterale: caratteri speciali e parentesi", () => {
  for (const term of ["A+B", "[Test]", "(USA)", "?", "a.b", "\\", "a|b", "a*b", "a^b", "a$b", "a{2}", "a]b"]) {
    const pattern = new RegExp(call("escapeRegExp", term), "i");
    assert(pattern.test(term)); assert(!pattern.test("xyz"));
  }
});
test("riconoscimento controller senza mapping / solo tastiera / gamepad", () => {
  assert.equal(call("processButtonArt", "accept"), "");
  ctx.api.keys.accept = [{name: () => "Keyboard A", key: 65}];
  assert.equal(call("processButtonArt", "accept"), "");
  ctx.api.keys.accept.push({name: () => "Gamepad", key: 0x1234});
  assert.equal(call("processButtonArt", "accept"), "4");
  for (const [key, expected] of [[0x123a,"10"],[0x123b,"11"],[0x123c,""]]) {
    ctx.api.keys.accept = [{name: () => "Gamepad", key}];
    assert.equal(call("processButtonArt", "accept"), expected);
  }
  ctx.api.keys.accept = [];
  assert.equal(call("processButtonArt", "accept"), "");
});
test("salto alfabetico su lista vuota, singolo titolo, filtri e ritorno", () => {
  assert.equal(call("nextGroupIndex", [], -1, 1), -1);
  assert.equal(call("nextGroupIndex", ["A"], 0, 1), 0);
  assert.equal(call("nextGroupIndex", ["Alpha", "Atom"], 0, -1), 0);
  const a = ["2D", "Alpha", "Atom", "Beta", "Zeta"];
  assert.equal(call("nextGroupIndex", a, 1, 1), 3);
  assert.equal(call("nextGroupIndex", a, 4, 1), 0);
  assert.equal(call("nextGroupIndex", a, 3, -1), 1);
  assert.equal(call("nextGroupIndex", a, -1, 1), 0);
  assert.equal(call("nextGroupIndex", a, 99, 1), 0);
});
test("salto alfabetico: 100.000 titoli, stesso gruppo, senza ciclo infinito", () => {
  const games = Array(100000).fill("A");
  assert.equal(call("nextGroupIndex", games, 500, 1), 500);
  assert.equal(call("nextGroupIndex", games, 500, -1), 500);
  games[99999] = "Z"; assert.equal(call("nextGroupIndex", games, 500, 1), 99999);
});
test("campione raccomandati con limiti, libreria vuota e collisioni", () => {
  for (const [count, limit, expected] of [[0, 10, 0], [10, 0, 0], [10, 4, 4], [3, 10, 3], [10000, 25, 25]]) {
    const keys = Object.keys(call("sampleIndices", count, limit, () => 0));
    assert.equal(keys.length, expected);
    assert(keys.every(k => Number(k) >= 0 && Number(k) < count));
  }
});
test("fallback immagini e URL Steam", () => {
  assert.equal(call("boxArt", null), "");
  assert.equal(call("logo", null), "");
  assert.equal(call("fanArt", null), "");
  const game = {assets:{boxFront:"https://cdn.example/123/header.jpg"}};
  assert.equal(call("boxArt", game), "https://cdn.example/123/library_600x900_2x.jpg");
  assert.equal(call("logo", game), "https://cdn.example/123/logo.png");
  assert.equal(call("fanArt", game), "https://cdn.example/123/library_hero.jpg");
});
function extract(file, name) {
  const source = read(file);
  const match = new RegExp("function " + name + "\\([^)]*\\) \\{").exec(source);
  assert(match, name);
  let braces=1, end=match.index+match[0].length;
  for (;braces && end<source.length;end++) {
    if(source[end]==="{") braces++;
    if(source[end]==="}") braces--;
  }
  assert.equal(braces,0);
  return source.slice(match.index,end);
}
test("steamExists controlla tutte le collezioni e la libreria vuota", () => {
  vm.runInContext(extract("theme.qml","steamExists"),ctx);
  const models=[[], [{name:"Arcade"}], [{name:"Arcade"},{name:"Steam"}]];
  for(let i=0;i<models.length;i++){
    ctx.api.collections={count:models[i].length,get:n=>models[i][n]};
    assert.equal(call("steamExists"),i===2);
  }
});
test("modello filtrato a due proxy: mapping e indici non validi", () => {
  ctx.gamesFiltered={count:2,mapToSource:i=>[3,1][i]};
  ctx.lastplayedFavorites={mapToSource:i=>[10,12,8,7][i]};
  ctx.api.allGames={count:20,get:i=>({id:i})};
  vm.runInContext(extract("Lists/ListFavorites.qml","currentGame"),ctx);
  assert.equal(call("currentGame",0).id,7);
  assert.equal(call("currentGame",1).id,12);
  assert.equal(call("currentGame",-1),null);
  assert.equal(call("currentGame",2),null);
});
test("showcase: navigazione finita, righe vuote e ritorno alla barra", () => {
  const rows=[{enabled:false},{enabled:false},{enabled:false}];
  const c=vm.createContext({currentIndex:0,count:rows.length,mainModel:{get:i=>rows[i]}});
  vm.runInContext(extract("ShowcaseView/ShowcaseViewMenu.qml","moveEnabled"),c);
  assert.equal(vm.runInContext("moveEnabled(1)",c,{timeout:100}),false);
  assert.equal(vm.runInContext("moveEnabled(-1)",c,{timeout:100}),false);
  assert.equal(c.currentIndex,0);
  rows[2].enabled=true;
  assert.equal(vm.runInContext("moveEnabled(1)",c,{timeout:100}),true);
  assert.equal(c.currentIndex,2);
  assert.equal(vm.runInContext("moveEnabled(-1)",c,{timeout:100}),false);
  c.currentIndex=-1;
  assert.equal(vm.runInContext("moveEnabled(1)",c,{timeout:100}),true);
  assert.equal(c.currentIndex,2);
});
test("barra: conferma sistema senza trasferire il focus, Grid/List e ritorno Home", () => {
  let barFocused=0, contentFocused=0;
  const c=vm.createContext({api:{collections:{count:3}},sfxAccept:{play(){}},
    launchActive:false,collectionScreen:false,focusBarOnLoad:true,currentCollectionIndex:0,state:"showcasescreen",
    root:{state:"showcasescreen"},lastState:[],lastGame:[],settings:{PlatformView:"Grid"},
    focusMainContent(){contentFocused++},focusPlatformBar(){barFocused++}});
  for(const name of ["openPlatform","showcaseScreen"]) vm.runInContext(extract("theme.qml",name),c);
  c.openPlatform(-1); c.openPlatform(3);
  assert.equal(c.root.state,"showcasescreen");
  c.openPlatform(1);
  assert.equal(c.root.state,"softwaregridscreen");
  assert.equal(c.currentCollectionIndex,1);
  assert.equal(c.lastState[0],"showcasescreen");
  c.state=c.root.state; c.collectionScreen=true;
  c.openPlatform(2);
  assert.equal(barFocused,2);
  assert.equal(contentFocused,0);
  assert.equal(c.focusBarOnLoad,true);
  assert.equal(c.lastState.length,1);
  c.showcaseScreen();
  assert.equal(c.lastState.length,0);
  assert.equal(c.root.state,"showcasescreen");
  c.state="showcasescreen"; c.collectionScreen=false; c.settings.PlatformView="List";
  c.openPlatform(0);
  assert.equal(c.root.state,"softwarescreen");
});
test("Beta 18: formato video, loop nativo e nessun recupero automatico", () => {
    let stopped=0, played=0, delayed=0;
    const player={source:"",position:0,hasVideo:false,playbackState:1,
        stop(){stopped++},play(){played++}};
    const output={sourceRect:{width:0,height:0}};
    const loader={item:{player,output},active:true};
    const c=vm.createContext({initialized:true,wanted:true,mediaSource:"a.mp4",
        ready:false,failed:false,retiring:false,sessionNumber:0,
        lastProgress:-1,nextLogPosition:1000,loop:true,debugEnabled:false,
        GraphicsInfo:{api:1},muted:false,width:300,height:200,
        delayTimer:{stop(){},restart(){delayed++}},
        playerLoader:loader,logEvent(){},logState(){},MediaPlayer:{PlayingState:1}});
    for (const n of ["cancel","refresh","start","fail","finish","evaluate"])
        vm.runInContext(extract("Global/PreviewPlayer.qml",n),c);
    c.refresh();assert.equal(loader.active,false);assert.equal(delayed,1);
    loader.active=true;c.start();assert.equal(player.source,"a.mp4");assert.equal(played,1);
    player.position=1000;c.evaluate();assert.equal(c.ready,false);
    player.hasVideo=true;c.evaluate();assert.equal(c.ready,false);
    output.sourceRect={width:320,height:240};c.evaluate();assert.equal(c.ready,true);
    c.finish();assert.equal(c.ready,true);assert.equal(c.retiring,false);
    assert.equal(loader.active,true);assert.equal(played,1);assert.equal(delayed,1);
    player.position=250;c.evaluate();assert.equal(c.lastProgress,250);
    c.fail("codec");assert.equal(c.failed,true);assert.equal(c.ready,false);
    c.start();assert.equal(played,1);assert.equal(delayed,1);
    c.cancel();assert.equal(loader.active,false);assert.equal(player.source,"");
    c.wanted=false;c.start();assert.equal(played,1);
    c.wanted=true;c.refresh();assert.equal(c.failed,false);assert.equal(delayed,2);
    assert(stopped>=2);
});
test("loading: avvio unico, ritardo, memoria dello stato e recupero", () => {
  let launched=0, focused=0, stopped=0, recovered=0, saved=0, cleared=0;
  const fades=[];
  let c;
  const game={title:"Test",launch(){launched++}};
  c=vm.createContext({currentGame:game,settings:{ShowLaunchLoading:"Yes"},launchActive:false,launchDispatched:false,launchTarget:null,
    directLaunchGuard:{running:false,restart(){this.running=true;}},launchRecovery:{restart(){recovered++},stop(){stopped++}},
    launchOverlay:{forceActiveFocus(){focused++}},
    debugLog(){},endPointerDrag(){},hidePointer(ms){fades.push(ms);},focusMainContent(){focused++},saveCurrentState(target){assert.equal(target,game); saved++;},
    clearSavedLaunchState(){cleared++;}});
  for(const name of ["launchGame","dispatchLaunch","dismissLoading"])
    vm.runInContext(extract("theme.qml",name),c);
  c.launchGame(game); c.launchGame(game);
  assert.deepEqual(fades,[300]);
  assert.equal(launched,0); assert.equal(c.launchActive,true); assert.equal(focused,1);
  c.dispatchLaunch(); c.dispatchLaunch();
  assert.equal(launched,1); assert.equal(saved,1); assert.equal(recovered,1);
  c.dismissLoading(); assert.equal(c.launchActive,false); assert.equal(c.launchTarget,null);
  c.launchGame(game); c.dismissLoading(); c.dispatchLaunch();
  assert.equal(launched,1);
  game.launch=()=>{throw new Error("errore emulatore")};
  c.launchGame(game); c.dispatchLaunch();
  assert.equal(cleared,1); assert.equal(c.launchActive,false);
  // Modalità predefinita: avvio diretto senza overlay; il guard blocca i doppi invii.
  c.settings.ShowLaunchLoading="No";
  game.launch=()=>{launched++};
  c.launchGame(game);
  assert.equal(fades[fades.length-1],0);
  assert.equal(launched,2); assert.equal(c.launchActive,false);
  c.launchGame(game); assert.equal(launched,2);
  c.directLaunchGuard.running=false; c.launchGame(game); assert.equal(launched,3);
});
test("galleria: ordine media, contenuti mancanti e selezione valida", () => {
  let index = -1, focused = 0, calls = 0;
  const c = vm.createContext({
    Utils: ctx, game: null, gameMedia: [], galleryOpen: false, sfxAccept: {play:()=>calls++},
    sfxBack: {play:()=>calls++}, toggleVideo:()=>{},
    mediaScreen: {openAt:i=>index=i, forceActiveFocus:()=>focused++, activateContent:()=>focused++},
    content: {currentIndex:1, forceActiveFocus:()=>focused++}, gameviewHelpModel: {}, currentHelpbarModel: null
  });
  for (const name of ["mediaArray","showMedia","closeMedia","activateContent"])
    vm.runInContext(extract("GameDetails/GameView.qml",name),c);
  assert.deepEqual(Array.from(c.mediaArray()),[]);
  c.game={assets:{videoList:["v.mp4"], screenshotList:["s1.png","", "s2.png"], backgroundList:["b.jpg"]}};
  c.gameMedia=c.mediaArray();
  assert.deepEqual(Array.from(c.gameMedia),["s1.png","s2.png","v.mp4","b.jpg"]);
  c.showMedia(9); assert.equal(c.galleryOpen,false);
  c.showMedia(2); assert.equal(c.galleryOpen,true); assert.equal(index,2);
  c.activateContent(); assert.equal(focused,2); assert.equal(index,2);
  c.closeMedia(); assert.equal(c.galleryOpen,false); assert.equal(focused,3);
  c.closeMedia(); assert.equal(calls,2);
});
test("Back da collezioni e Settings: conserva pagina, collezione e cronologia", () => {
  let focused=0, sounds=0, reads=0;
  const c=vm.createContext({
    platformVisible:true, state:"softwaregridscreen", currentCollectionIndex:2,
    settings:{PlatformView:"Grid"}, lastState:["showcasescreen"], lastGame:[],
    sfxBack:{play:()=>sounds++}, focusPlatformBar:()=>focused++,
    readSettings:()=>{reads++; return {PlatformView:"List"};}
  });
  vm.runInContext(extract("theme.qml","backToPlatformBar"),c);
  for(const state of ["softwaregridscreen","softwarescreen","settingsscreen"]){
    c.state=state;
    c.backToPlatformBar();
    assert.equal(c.state,state);
    assert.equal(c.currentCollectionIndex,2);
    assert.deepEqual(Array.from(c.lastState),["showcasescreen"]);
  }
  assert.equal(focused,3); assert.equal(sounds,3); assert.equal(reads,1);
  assert.equal(c.settings.PlatformView,"List");
  c.platformVisible=false; c.backToPlatformBar();
  assert.equal(focused,3); assert.equal(sounds,3);
});
test("Settings: freccia raggiungibile da entrambe le colonne", () => {
  let header=0, categories=0, options=0;
  const c=vm.createContext({backFromOptions:false,
    backButton:{forceActiveFocus:()=>header++},
    pagelist:{forceActiveFocus:()=>categories++},
    settingsList:{count:5,forceActiveFocus:()=>options++}});
  for(const n of ["focusBackButton","returnFromBackButton"])
    vm.runInContext(extract("Settings/SettingsScreen.qml",n),c);
  c.focusBackButton(false); c.returnFromBackButton();
  assert.equal(header,1); assert.equal(categories,1);
  c.focusBackButton(true); c.returnFromBackButton();
  assert.equal(header,2); assert.equal(options,1);
  c.settingsList.count=0; c.returnFromBackButton();
  assert.equal(categories,2);
});
test("barra: numero intero di sistemi, estremi e ridimensionamento", () => {
  const c=vm.createContext({vpx:n=>n, focusGutter:4, tileSpacing:10, homeTileScale:1.25,
    platformCount:0, visibleSlots:0, firstVisibleIndex:0, cursor:-1});
  for(const name of ["slotCountForWidth","tileWidthForSlots","revealCursor"])
    vm.runInContext(extract("Global/PlatformBar.qml",name),c);
  let checks=0;
  for(const width of [0,8,9,65,100,150,300,480,760,960,1100,1500,2000]){
    for(const compact of [false,true]){
      c.visibleSlots=c.slotCountForWidth(width,compact);
      const tile=c.tileWidthForSlots(width,c.visibleSlots);
      if(c.visibleSlots>0)
        assert(c.visibleSlots*tile+(c.visibleSlots-1)*c.tileSpacing+2*c.focusGutter<=width);
      for(const count of [0,1,3,5,7,8,20,100]){
        c.platformCount=count;
        for(const initial of [0,2,20,95]){
          for(let cursor=-1;cursor<=count;cursor++){
            c.firstVisibleIndex=initial; c.cursor=cursor;
            c.revealCursor();
            if(c.visibleSlots===0 || count===0) {
              assert.equal(c.firstVisibleIndex,0);
              continue;
            }
            const shown=Math.min(c.visibleSlots,count-c.firstVisibleIndex);
            assert(c.firstVisibleIndex>=0 && c.firstVisibleIndex<=Math.max(0,count-c.visibleSlots));
            assert(shown>=1 && shown<=c.visibleSlots);
            if(cursor>=0 && cursor<count)
              assert(cursor>=c.firstVisibleIndex && cursor<c.firstVisibleIndex+shown);
            checks++;
          }
        }
      }
    }
  }
  assert(checks>10000);
  assert.equal(c.slotCountForWidth(980,false),5);
  assert.equal(c.slotCountForWidth(990,true),7);
});
test("galleria Beta 11: finestra di miniature limitata, giro agli estremi", () => {
  let sounds=0;
  const c=vm.createContext({mediaIndex:0, mediaCount:0, browsedStart:-1, sfxNav:{play:()=>sounds++}});
  for(const name of ["thumbnailStart","stepMedia"])
    vm.runInContext(extract("GameDetails/MediaView.qml",name),c);
  for(const count of [1,2,5,8,9,100,1000])
    for(let index=0;index<count;index++)
      for(let slots=1;slots<=Math.min(count,5);slots++){
        const start=c.thumbnailStart(index,count,slots);
        assert(start>=0 && start+slots<=count);
        assert(index>=start && index<start+slots);
      }
  c.stepMedia(1); assert.equal(sounds,0);
  c.mediaCount=9; c.stepMedia(-1); assert.equal(c.mediaIndex,8);
  c.stepMedia(1); assert.equal(c.mediaIndex,0); assert.equal(sounds,2);
});
test("Settings layout: preferenza salvata e indice mantenuto", () => {
  const values={};
  let updates=0, sound=0, positioned=0;
  const c=vm.createContext({settingName:"Settings layout",memoryKey:"Settings layout",savedIndex:0,settingList:["Sidebar","Tabs"],
    settings:{},
    api:{memory:{set:(k,v)=>values[k]=v}},readSettings:()=>{updates++;return {SettingsLayout:values["Settings layout"]};},
    sfxToggle:{play:()=>sound++}, settingsList:{currentIndex:10,positionViewAtIndex:(i)=>{assert.equal(i,10);positioned++;}},
    ListView:{Contain:1}});
  // In QML value è un binding; nel test lo riproduciamo con un getter nel contesto.
  vm.runInContext('Object.defineProperty(this,"value",{get:function(){return settingList[savedIndex];}})',c);
  for(const name of ["saveSetting","changeSetting"])
    vm.runInContext(extract("Settings/SettingsScreen.qml",name),c);
  c.changeSetting(1); assert.equal(values["Settings layout"],"Tabs");
  assert.equal(c.settings.SettingsLayout,"Tabs"); assert.equal(c.savedIndex,1);
  c.changeSetting(-1); assert.equal(values["Settings layout"],"Sidebar");
  assert.equal(updates,2); assert.equal(sound,2); assert.equal(positioned,2);
});
test("barra: Home e Settings sono estremi senza wrap", () => {
    let sounds=0;
    const c=vm.createContext({cursor:-1,platformCount:3,sfxNav:{play:()=>sounds++}});
    vm.runInContext(extract("Global/PlatformBar.qml","moveCursor"),c);
    c.moveCursor(-1); assert.equal(c.cursor,-1); assert.equal(sounds,0);
    for(let i=0;i<5;i++) c.moveCursor(1);
    assert.equal(c.cursor,3); assert.equal(sounds,4);
    c.moveCursor(1); assert.equal(c.cursor,3); assert.equal(sounds,4);
    for(let i=0;i<6;i++) c.moveCursor(-1);
    assert.equal(c.cursor,-1); assert.equal(sounds,8);
    c.platformCount=0; c.moveCursor(1); assert.equal(c.cursor,0);
    c.moveCursor(1); assert.equal(c.cursor,0);
    c.moveCursor(-1); assert.equal(c.cursor,-1);
});
test("griglia: gradiente inferiore allineato al footer durante scorrimento e resize", () => {
    const source=read("GridView/GridScrollFade.qml");
    const expr=source.match(/readonly property real footerInset: (.*)/)[1];
    const yExpr=source.match(/y: (fade.view \? fade.view.contentY : 0)/)[1];
    for(const pageHeight of [360,480,720,1024,1440]) {
        for(const bottomGap of [8,58,80]) {
            const viewport={y:100,height:pageHeight-100-bottomGap};
            const inset=vm.runInNewContext(expr,{height:pageHeight,viewport});
            assert.equal(inset,bottomGap);
            const h=Math.min(pageHeight,260);
            for(const contentY of [-100,0,180,12000]) {
                const y=vm.runInNewContext(yExpr,{fade:{view:{contentY}}});
                // Trasformazione da coordinate contenuto a schermo:
                // stesso inizio del gradiente della guida, anche mentre si scorre.
                assert.equal(viewport.y+y-contentY+viewport.height+inset-h,pageHeight-h);
            }
        }
    }
});
test("Home: raggiunge l'ultima raccolta disponibile e si ferma", () => {
    for(const enabled of [[true,true,true,true,true],[true,false,true,false,true],[false,true,false,true,false]]) {
        const rows=enabled.map(e=>({enabled:e}));
        const c=vm.createContext({currentIndex:-1,count:rows.length,mainModel:{get:i=>rows[i]}});
        vm.runInContext(extract("ShowcaseView/ShowcaseViewMenu.qml","moveEnabled"),c);
        const reached=[];
        while(c.moveEnabled(1)) reached.push(c.currentIndex);
        assert.deepEqual(reached,enabled.flatMap((e,i)=>e?[i]:[]));
        const last=c.currentIndex;
        for(let i=0;i<5;i++) { assert.equal(c.moveEnabled(1),false); assert.equal(c.currentIndex,last); }
    }
});
test("Home: gradiente interno allineato alla guida durante scroll verticale e orizzontale", () => {
    const source=read("Global/HorizontalCollection.qml");
    const expression=source.match(/anchors.bottomMargin: (rowFade.rowTop \+ rowFade.height -\s*rowFade.pageViewportHeight - root.verticalFadeFooterInset)/)[1];
    const xExpr=source.match(/x: (collectionList.contentX - root.x)\s*$/m)[1];
    const yExpr=source.match(/y: (collectionList.contentY - collectionList.y)\s*$/m)[1];
    const topExpr=source.match(/y: (-rowFade.rowTop)\s*$/m)[1];
    for(const pageHeight of [480,720,1024,1440]) {
        for(const inset of [8,58]) {
            for(const scroll of [0,120,400,850]) {
                for(const rowY of [0,200,700,1100]) {
                    const rowFade={rowTop:rowY-scroll,height:220,pageViewportHeight:pageHeight-inset};
                    const margin=vm.runInNewContext(expression,{rowFade,root:{verticalFadeFooterInset:inset}});
                    assert.equal(rowFade.rowTop+rowFade.height-margin,pageHeight);
                    const top=vm.runInNewContext(topExpr,{rowFade});
                    assert.equal(rowFade.rowTop+top,0);
                    for(const contentX of [0,140,3000]) {
                        const collectionList={contentX,contentY:0,y:30};
                        assert.equal(vm.runInNewContext(xExpr,{collectionList,root:{x:22}})-contentX+22,0);
                        assert.equal(vm.runInNewContext(yExpr,{collectionList})+collectionList.y-collectionList.contentY,0);
                    }
                }
            }
        }
    }
});
test("Beta 12: None e ordine media condiviso", () => {
    const game={assets:{boxFront:"",background:"fan.jpg",screenshots:["shot.jpg"],
      screenshotList:["shot.jpg"],videoList:["clip.mp4"],backgroundList:["fan.jpg"]}};
    assert.deepEqual(Array.from(call("gameMedia",game)),["shot.jpg","clip.mp4","fan.jpg"]);
    assert.equal(call("detailBackground",game,"None",true),"");
    assert.equal(call("detailBackground",game,"Screenshot",true),"shot.jpg");
    assert.equal(call("detailBackground",game,"Fanart",false),"fan.jpg");
    assert.equal(call("detailBackground",null,"Screenshot",false),"");
});
test("Beta 12: capsula titolo spostata ai bordi e centrata altrove", () => {
    for(const center of [15,100,250,460,485]) {
        const c=vm.createContext({titleViewport:{width:500},delegateItem:{},
           root:{width:100,mapToItem:()=>({x:center})},vpx:v=>v});
        vm.runInContext(extract("Global/ItemBorder.qml","titleOffset"),c);
        const offset=c.titleOffset(130,0,0,100);
        assert(center+offset-65>=3);
        assert(center+offset+65<=497);
        if(center===250) assert.equal(offset,0);
    }
});
test("Beta 12: Back dai giochi seleziona il primo filtro", () => {
    let count=0;
    const c=vm.createContext({cursor:2,showFavs:false,forceActiveFocus:()=>count++});
    vm.runInContext(extract("Global/CollectionControls.qml","focusFilters"),c);
    c.focusFilters();assert.equal(c.cursor,0);assert.equal(count,1);
    c.showFavs=true;c.focusFilters();assert.equal(c.cursor,1);assert.equal(count,2);
});
test("Beta 12: modifica lunga salva soltanto alla conferma", () => {
    let saves=0;
    const c=vm.createContext({isToggle:false,isColor:false,isSegment:false,editing:false,
      savedIndex:0,draftIndex:0,settingList:["a","b","c","d","e","f","g"],
      sfxAccept:{play:()=>{}},sfxToggle:{play:()=>{}},saveSetting:()=>saves++});
    for(const fn of ["acceptSetting","changeDraft"])
      vm.runInContext(extract("Settings/SettingsScreen.qml",fn),c);
    c.acceptSetting();c.changeDraft(-1);
    assert.equal(c.draftIndex,6);assert.equal(c.savedIndex,0);assert.equal(saves,0);
    c.acceptSetting();assert.equal(c.savedIndex,6);assert.equal(saves,1);assert.equal(c.editing,false);
});
test("Beta 13: preferenze migrate e chiavi indipendenti", () => {
    const mem={"Always show titles":"Yes","Full details view":"No","Game Logo":"Text only",
        "Video preview":"Yes","Game Background":"Fanart"};
    const c=vm.createContext({api:{memory:{has:k=>Object.prototype.hasOwnProperty.call(mem,k),get:k=>mem[k]}}});
    for(const n of ["preference","beta14ThemeColor","beta13Preference"]) vm.runInContext(extract("theme.qml",n),c);
    assert.equal(c.beta13Preference("Hide titles in Home"),"No");
    assert.equal(c.beta13Preference("Hide titles in Grid View"),"No");
    mem["Hide titles in Home"]="Yes";
    assert.equal(c.beta13Preference("Hide titles in Home"),"Yes");
    assert.equal(c.beta13Preference("Hide titles in Grid View"),"No");
    assert.equal(c.beta13Preference("Game details view"),"Game Title");
    assert.equal(c.beta13Preference("Game details background"),"Video");
    mem["Full details view"]="Yes";
    assert.equal(c.beta13Preference("Game details view"),"Details");
    assert.equal(c.beta13Preference("Game details background"),"Fanart");
    mem["List show media"]="No";
    assert.equal(c.beta13Preference("Game details show media"),"Yes");
    assert.equal(c.beta13Preference("List show media"),"No");
    assert.equal(c.beta13Preference("List density"),"Normal");
    assert.equal(c.beta13Preference("List width"),"40%");
    assert.equal(c.beta13Preference("Collection 2 - Thumbnail"),"Wide");
    assert.equal(c.beta13Preference("Collection 4 - Thumbnail"),"Square");
});
test("Beta 19: General mostra solo le opzioni dipendenti da video, guida e mouse", () => {
    const rows = ["Allow video thumbnails", "Animate highlight", "Show loading screen",
        "Hide titles in Home", "Hide help buttons", "Enable mouse", "Theme color",
        "Settings layout"].map(settingName => ({settingName}));
    const original = rows.slice();
    const settingsModel = {
        get count(){return rows.length;},
        get:i=>rows[i],
        insert:(i,row)=>rows.splice(i,0,row),
        remove:(i,n)=>rows.splice(i,n)
    };
    const settings={AllowThumbVideo:"No",AllowThumbVideoAudio:"Yes",HideLogo:"Yes",HideButtonHelp:"No",EnableMouse:"No"};
    const c=vm.createContext({settingsModel,settings});
    vm.runInContext(extract("Settings/SettingsScreen.qml","syncGeneralOptions"),c);
    for(const [enabled,hidden] of [["No","No"],["Yes","No"],["Yes","Yes"],["Yes","Yes"],
        ["No","Yes"],["No","No"],["Yes","No"],["No","No"]]) {
        settings.AllowThumbVideo=enabled;
        settings.HideButtonHelp=hidden;
        for (const mouse of ["Yes", "No", "Yes", "Yes", "No"]) {
        settings.EnableMouse = mouse;
        c.syncGeneralOptions();
        assert.deepEqual(rows.map(r=>r.settingName),[original[0].settingName,
            ...(enabled==="Yes"?["Play audio on video thumbnail","Hide logo when thumbnail video plays"]:[]),
            ...original.slice(1,5).map(r=>r.settingName),
            ...(hidden==="No"?["Help buttons style"]:[]),
            original[5].settingName,
            ...(mouse==="Yes"?["Mouse pointer"]:[]),
            ...original.slice(6).map(r=>r.settingName)]);
        assert.equal(rows[0],original[0]);
        assert.equal(rows.find(r=>r.settingName==="Hide help buttons"),original[4]);
        assert.equal(rows[rows.length-1],original[original.length-1]);
        assert.equal(settings.AllowThumbVideoAudio,"Yes");
        assert.equal(settings.HideLogo,"Yes");
        }
    }
});
test("Beta 19: hit testing rispetta priorità, clipping, galleria e guida", () => {
    const root = {};
    const item = (extra={}) => Object.assign({
        priority:10, hoverable:true, clickable:true, wheelable:false,
        visible:true, enabled:true, opacity:1, clip:false, width:100,height:100,
        parent:root,mapFromItem:(_,x,y)=>({x,y})
    },extra);
    const low=item(), high=item({priority:15}), wheel=item({priority:1,wheelable:true,clickable:false,hoverable:false});
    const clip=item({clip:true,width:10});
    const outside=item({priority:30,parent:clip});
    const gallery=item({priority:25});
    const c=vm.createContext({root, pointerTargets:[low,high,wheel,outside],pointerHoverTarget:null,pointerDragTarget:null,buttonbar:{visible:true,y:90},mainContent:{item:{}}});
    for(const n of ["pointerHit","registerPointerTarget","unregisterPointerTarget"])
        vm.runInContext(extract("theme.qml",n),c);
    assert.equal(c.pointerHit(20,20,"click"),high);
    assert.equal(c.pointerHit(20,20,"wheel"),wheel);
    assert.equal(c.pointerHit(5,20,"click"),outside);
    assert.equal(c.pointerHit(20,95,"click"),null);
    high.visible=false;
    assert.equal(c.pointerHit(20,20,"hover"),low);
    c.mainContent.item.galleryOpen=true;
    assert.equal(c.pointerHit(20,20,"click"),null);
    c.registerPointerTarget(gallery); c.registerPointerTarget(gallery);
    assert.equal(c.pointerHit(20,20,"click"),gallery);
    c.unregisterPointerTarget(gallery);
    assert.equal(c.pointerHit(20,20,"click"),null);
    c.mainContent.item.galleryOpen=false;
    const drag=item({priority:40,draggable:true});
    const modal=item({priority:100});
    c.registerPointerTarget(drag); c.registerPointerTarget(modal);
    assert.equal(c.pointerHit(20,20,"drag"),drag);
    c.mainContent.item.galleryOpen=true;
    assert.equal(c.pointerHit(20,20,"drag"),null);
    const galleryScroll=item({priority:40,draggable:true,galleryDragAllowed:true});
    c.registerPointerTarget(galleryScroll);
    assert.equal(c.pointerHit(20,20,"drag"),galleryScroll);
    assert.equal(c.pointerHit(20,20,"hover"),modal);
    galleryScroll.enabled=false;
    assert.equal(c.pointerHit(20,20,"drag"),null);
    c.unregisterPointerTarget(galleryScroll);
    c.mainContent.item.galleryOpen=false;
    c.mainContent.item.letterPickerOpen=true;
    assert.equal(c.pointerHit(20,20,"click"),modal);
    assert.equal(c.pointerHit(20,20,"drag"),null);
    c.mainContent.item.letterPickerOpen=false;
    c.mainContent.item.pointerTransition=true;
    assert.equal(c.pointerHit(5,20,"click"),null);
});
test("Beta 13: modelli condizionali senza righe duplicate", () => {
    function model(rows) {
        return {rows,get count(){return this.rows.length;},remove:(i,n)=>rows.splice(i,n),append:r=>rows.push(r)};
    }
    const gridSettingsModel=model([{settingName:"Game View"}]);
    const gameSettingsModel=model([{settingName:"Game View"},{settingName:"Background"}]);
    const c=vm.createContext({settings:{PlatformView:"Grid",GameBackground:"Video",ListBackground:"Screenshot"},gridSettingsModel,gameSettingsModel});
    for(const n of ["syncPlatformOptions","syncListBackgroundOptions","syncDetailsOptions","storageKey"])
        vm.runInContext(extract("Settings/SettingsScreen.qml",n),c);
    const names=m=>m.rows.map(r=>r.settingName);
    c.syncPlatformOptions();assert.deepEqual(names(gridSettingsModel),["Game View","Grid Thumbnail","Number of columns","Hide titles in Grid View","On game select"]);
    c.settings.PlatformView="List";c.syncPlatformOptions();c.syncPlatformOptions();
    assert.deepEqual(names(gridSettingsModel),["Game View","List density","List width","List game view","Background","Show scanlines","Show media"]);
    for(const [bg,tail] of [["Video",["Play audio on video background","Show scanlines"]],["None",[]],["Screenshot",["Show scanlines"]],["Fanart",["Show scanlines"]]]) {
        c.settings.GameBackground=bg;c.syncDetailsOptions();
        assert.deepEqual(names(gameSettingsModel),["Game View","Background",...tail,"Show media","Show related games"]);
    }
    const originalBackground=gridSettingsModel.rows[4];
    for(const bg of ["None","Fanart","Screenshot","None"]) {
        c.settings.ListBackground=bg;c.syncListBackgroundOptions();
        assert.equal(gridSettingsModel.rows[4],originalBackground);
        assert.equal(names(gridSettingsModel).includes("Show scanlines"),bg!=="None");
    }
    assert.equal(c.storageKey("Play audio on video thumbnail",gridSettingsModel),"Play video thumbnail audio");
    assert.equal(c.storageKey("Hide help buttons",gridSettingsModel),"Hide button help");
    assert.equal(c.storageKey("Show loading screen",gridSettingsModel),"Show launch loading");
    assert.equal(c.storageKey("Background",gridSettingsModel),"List background");
    assert.equal(c.storageKey("Show scanlines",gridSettingsModel),"List show scanlines");
    assert.equal(c.storageKey("Background",gameSettingsModel),"Game details background");
    assert.equal(c.storageKey("Play audio on video background",gameSettingsModel),"Video preview audio");
    assert.equal(c.storageKey("Show media",gridSettingsModel),"List show media");
    assert.equal(c.storageKey("Show media",gameSettingsModel),"Game details show media");
    assert.equal(c.storageKey("Game View",gameSettingsModel),"Game details view");
});
test("Beta 13: salta ogni combinazione di righe GameView nascoste", () => {
    for(let mask=0;mask<8;mask++){
        let bar=0;
        const c=vm.createContext({hasMedia:!!(mask&1),hasPublisher:!!(mask&2),hasGenre:!!(mask&4),
            content:{count:4,currentIndex:0},root:{restoreHero(){}},focusGamePlatformBar:()=>bar++});
        for(const n of ["sectionAvailable","moveSection"])
            vm.runInContext(extract("GameDetails/GameView.qml",n),c);
        let seen=[0];
        for(let i=0;i<4;i++){const old=c.content.currentIndex;c.moveSection(1);if(c.content.currentIndex!==old)seen.push(c.content.currentIndex);}
        assert.deepEqual(seen,[0,...[1,2,3].filter(i=>mask&(1<<(i-1)))]);
        for(let i=0;i<seen.length;i++)c.moveSection(-1);
        assert.equal(c.content.currentIndex,0);assert.equal(bar,1);
    }
});
test("Beta 13: Video usa screenshot di riserva, None non usa immagini", () => {
    const game={assets:{boxFront:"",background:"fan.jpg",screenshots:["shot.jpg"],
      screenshotList:["shot.jpg"],videoList:["clip.mp4"],backgroundList:["fan.jpg"]}};
    assert.equal(call("detailBackground",game,"Video"),"shot.jpg");
    game.assets.screenshotList=[];
    assert.equal(call("detailBackground",game,"Video"),"fan.jpg");
    assert.equal(call("detailBackground",game,"None"),"");
});
test("Beta 14: sfumatura solo sulla riga parzialmente tagliata", () => {
    for(const height of [100, 150.25, 300]) {
        for(const origin of [-50,0,180]) {
            assert.equal(call("gridClippedRowRemaining",origin,origin,height,2),0);
            assert.equal(call("gridClippedRowRemaining",origin+3*height,origin,height,2),0);
            assert.equal(call("gridClippedRowRemaining",origin-10,origin,height,2),0);
            assert.equal(call("gridClippedRowRemaining",origin+height/2,origin,height,2),height/2);
            assert.equal(call("gridClippedRowRemaining",origin+height-1,origin,height,2),0);
        }
    }
    assert.equal(call("gridClippedRowRemaining",10,0,0,2),0);
});
test("Beta 14: avvio diretto Grid e percorso dettagli predefinito", () => {
    const game={title:"A"};let launched=0,details=0;
    const c=vm.createContext({list:{currentGame:i=>i===4?game:null},gamegrid:{currentIndex:4},
        storedCollectionGameIndex:0,settings:{GridGameAction:"Show details"},
        sfxAccept:{play(){}},launchGame:g=>{assert.equal(g,game);launched++;},
        gameDetails:g=>{assert.equal(g,game);details++;}});
    vm.runInContext(extract("GridView/GridViewMenu.qml","gameActivated"),c);
    c.gameActivated();assert.equal(details,1);assert.equal(c.storedCollectionGameIndex,4);
    c.settings.GridGameAction="Launch game";c.gameActivated();assert.equal(launched,1);
    c.gamegrid.currentIndex=-1;c.gameActivated();assert.equal(launched,1);
});
test("Beta 14: palette migrate e nuove preferenze separate", () => {
    const mem={};const c=vm.createContext({api:{memory:{has:k=>k in mem,get:k=>mem[k]}}});
    for(const name of ["preference","beta14ThemeColor","beta13Preference"])
        vm.runInContext(extract("theme.qml",name),c);
    assert.equal(c.beta14ThemeColor(),"Blue");
    for(const [old,next] of [["Gray","Blue"],["Green","Miami"],["Red","Inferno"],["Yellow","Amber"],["Electric","Electric"],["unexpected","Blue"]]){
        mem["Theme color"]=old;assert.equal(c.beta14ThemeColor(),next);
    }
    assert.equal(c.beta13Preference("On game select"),"Show details");
    assert.equal(c.beta13Preference("List game view"),"Details");
    assert.equal(c.beta13Preference("List background"),"Screenshot");
    assert.equal(c.beta13Preference("List show scanlines"),"Yes");
    mem["Game details view"]="Hide";mem["Game details background"]="Video";
    assert.equal(c.beta13Preference("List game view"),"Details");
    assert.equal(c.beta13Preference("List background"),"Screenshot");
});
test("Beta 14: ritorno all'hero solo sulla riga azioni", () => {
    let positions=0,restarts=0;
    const c=vm.createContext({content:{currentIndex:0,forceLayout(){},positionViewAtBeginning(){positions++;}},
        heroRestore:{restart(){restarts++;}}});
    vm.runInContext(extract("GameDetails/GameView.qml","restoreHero"),c);
    c.restoreHero();assert.equal(positions,1);assert.equal(restarts,1);
    c.content.currentIndex=1;c.restoreHero();assert.equal(positions,1);
});
test("Beta 14: ritorno Grid localizza il gioco anche se l'indice cambia", () => {
    const target={title:"B"}, games=[{title:"C"},{title:"A"},target];let positioned=-1;
    const c=vm.createContext({restoreGridSelection:true,storedCollectionGameIndex:0,currentGame:target,
        Utils:ctx,restoreFallbackIdentity:"",restoreGameIdentity:"",debugLog(){},
        list:{currentGame:i=>games[i]},gamegrid:{count:3,currentIndex:0,forceLayout(){},positionViewAtIndex:(i,mode)=>{assert.equal(mode,1);positioned=i;}},
        root:{activeFocus:false,alignCurrentGame(){}},alignTimer:{restart(){}},vpx:n=>n,GridView:{Contain:1}});
    vm.runInContext(extract("GridView/GridViewMenu.qml","restoreLaunchedGame"),c);
    assert.equal(c.restoreLaunchedGame(),true);assert.equal(positioned,2);
    assert.equal(c.gamegrid.currentIndex,2);assert.equal(c.restoreGridSelection,false);
    assert.equal(c.restoreLaunchedGame(),false);
});
test("Beta 14 fix 1: preferenze Home e Grid indipendenti", () => {
    const mem = {};
    const showcaseSettingsModel = {}, gridSettingsModel = {}, gameSettingsModel = {};
    const c = vm.createContext({showcaseSettingsModel, gridSettingsModel, gameSettingsModel,
        api:{memory:{has:k=>k in mem,get:k=>mem[k]}}});
    for(const n of ["preference","beta14ThemeColor","beta13Preference"])
        vm.runInContext(extract("theme.qml",n),c);
    vm.runInContext(extract("Settings/SettingsScreen.qml","storageKey"),c);
    const home = c.storageKey("On game select",showcaseSettingsModel);
    const grid = c.storageKey("On game select",gridSettingsModel);
    assert.notEqual(home,grid);
    assert.equal(c.beta13Preference(home),"Show details");
    assert.equal(c.beta13Preference(grid),"Show details");
    mem[home]="Launch game";
    assert.equal(c.beta13Preference(grid),"Show details");
    mem[grid]="Launch game";mem[home]="Show details";
    assert.equal(c.beta13Preference(grid),"Launch game");
    assert.equal(c.beta13Preference(home),"Show details");
});
test("Beta 14 fix 1: raccolte Home e suggerimenti usano il percorso corretto", () => {
    const game={title:"A"};let actions=[];
    const c=vm.createContext({collectionModel:{currentGame:i=>i===2?game:null},
        collectionList:{currentIndex:2},launchOnSelect:false,
        activateSelected:()=>actions.push("save"),sfxAccept:{play:()=>actions.push("sound")},
        launchGame:g=>{assert.equal(g,game);actions.push("launch");},
        gameDetails:g=>{assert.equal(g,game);actions.push("details");}});
    vm.runInContext(extract("Global/HorizontalCollection.qml","activateGame"),c);
    c.activateGame();assert.deepEqual(actions,["save","details"]);
    actions=[];c.launchOnSelect=true;c.activateGame();
    assert.deepEqual(actions,["save","sound","launch"]);
    actions=[];c.collectionList.currentIndex=-1;c.activateGame();assert.deepEqual(actions,[]);
});
test("Beta 14 fix 1: rientro Home con ordine cambiato o gioco assente", () => {
    const game={title:"A"}, games=[{title:"B"},game,{title:"C"}];
    const row={enabled:true,savedIndex:2,currentIndex:2,
        collectionModel:{games:{count:3},currentGame:i=>games[i]}};
    const c=vm.createContext({restoreHomeSelection:true,currentGame:game,
        Utils:ctx,restoreFallbackIdentity:"",restoreGameIdentity:"",debugLog(){},
        storedHomeSecondaryIndex:2,mainList:{currentItem:row}});
    vm.runInContext(extract("ShowcaseView/ShowcaseViewMenu.qml","restoreLaunchedHomeGame"),c);
    c.restoreLaunchedHomeGame();assert.equal(row.currentIndex,1);
    assert.equal(c.storedHomeSecondaryIndex,1);assert.equal(c.restoreHomeSelection,false);
    row.savedIndex=10;c.currentGame={title:"Missing"};c.restoreHomeSelection=true;
    c.restoreLaunchedHomeGame();assert.equal(row.currentIndex,2);
});
test("Beta 15: identità ROM indipendente da indice, titolo, apostrofi e ordine multidisco", () => {
    const a={title:"'88 Games",files:{count:2,get:i=>({path:["C:\\Roms\\88games.zip","C:\\Roms\\clone.zip"][i]})}};
    const b={title:"88 Games (renamed)",files:[{path:"c:/roms/clone.zip"},{path:"c:/roms/88games.zip"}]};
    const other={title:"720",files:[{path:"C:/Roms/720.zip"}]};
    const key=call("gameIdentity",a);
    assert.equal(key,call("gameIdentity",b));
    assert.notEqual(key,call("gameIdentity",other));
    assert.equal(call("findGameIndex",2,i=>[other,b][i],key,0),1);
    assert.equal(call("findGameIndex",1,()=>other,key,0),-1);
    assert.equal(call("findGameIndex",3,i=>[other,b,b][i],key,0),-1);
});
test("Beta 15: fallback titolo con collezione, distingue omonimi", () => {
    const a={title:"Game",collections:[{name:"Arcade"}]};
    const b={title:"Game",collections:[{name:"NES"}]};
    assert.notEqual(call("gameIdentity",a),call("gameIdentity",b));
    assert.equal(call("gameIdentity",null),"");
});
test("Beta 15: raccolte casuali stabili a fronte di riordino della libreria", () => {
    let games=Array.from({length:10},(_,i)=>({title:"G"+i,publisher:"P"+i,genreList:["Genre"+i],files:[{path:"C:/ROM/"+i+".zip"}]}));
    const model={get count(){return games.length},get:i=>games[i]};
    const session=call("createHomeSession",model,3,null,()=>0.5);
    assert.equal(session.recommended.length,3);
    const keys=Array.from(session.recommended);
    games.reverse();
    const indices=call("homeSampleIndices",model,keys,session.hints);
    const restored=Object.keys(indices).map(i=>call("gameIdentity",games[i]));
    assert.deepEqual(restored.sort(),keys.sort());
    const changed=call("createHomeSession",model,5,session,()=>0.1);
    assert.equal(changed.publisher,session.publisher);
    assert.equal(changed.genre,session.genre);
    assert.equal(changed.recommended.length,5);
    assert.deepEqual(Object.keys(call("homeSampleIndices",model,[])),[]);
});
test("Beta 15: ripristino arcade non usa l'indice generale errato", () => {
    const a={title:"'88 Games",files:[{path:"C:/ROM/88games.zip"}]},b={title:"720",files:[{path:"C:/ROM/720.zip"}]};
    const games=[b,a];let positioned=-1;
    const c=vm.createContext({restoreGridSelection:true,storedCollectionGameIndex:0,currentGame:b,
        restoreFallbackIdentity:"",restoreGameIdentity:call("gameIdentity",a),Utils:ctx,debugLog(){},
        list:{currentGame:i=>games[i]},gamegrid:{count:2,currentIndex:0,forceLayout(){},positionViewAtIndex:(i,mode)=>{assert.equal(mode,1);positioned=i;}},
        root:{activeFocus:false,alignCurrentGame(){}},alignTimer:{restart(){}},vpx:n=>n,GridView:{Contain:1}});
    vm.runInContext(extract("GridView/GridViewMenu.qml","restoreLaunchedGame"),c);
    assert(c.restoreLaunchedGame());assert.equal(positioned,1);
});
test("Beta 15: salvataggio e ripristino reali estratti dal tema", () => {
    const a={title:"'88 Games",files:[{path:"C:/roms/88games.zip"}]};
    const b={title:"720",files:[{path:"C:/roms/720.zip"}]};
    const arcade={name:"Arcade"}, other={name:"NES"};
    let games=[a,b],collections=[arcade,other];
    const model = list => ({get count(){return list().length;},get:i=>list()[i],toVarArray:()=>list().slice()});
    const mem={};
    const c=vm.createContext({Utils:ctx,root:{state:"softwaregridscreen"},
        api:{allGames:model(()=>games),collections:model(()=>collections),memory:{
            set:(k,v)=>mem[k]=v,get:k=>mem[k],has:k=>k in mem,unset:k=>delete mem[k]}},
        currentCollection:arcade,currentCollectionIndex:0,currentGame:a,
        storedHomePrimaryIndex:1,storedHomeSecondaryIndex:0,storedCollectionGameIndex:0,
        showFavs:false,sortByIndex:0,sortByFilter:["title","genre","publisher","rating"],
        homeSession:{limit:15,publisher:"P",genre:"g",recommended:[call("gameIdentity",a)],hints:[0]},
        gameOriginIdentity:"",lastState:[],Qt:{AscendingOrder:0,DescendingOrder:1},debugLog(){}});
    for(const n of ["saveCurrentState","returnedFromGame"])
        vm.runInContext(extract("theme.qml",n),c);
    c.saveCurrentState(a);
    assert.equal(mem.savedGame,0);
    games=[b,a]; collections=[other,arcade];
    c.currentGame=null;c.homeSession=null;
    c.returnedFromGame();
    assert.equal(c.currentGame,a);assert.equal(c.currentCollectionIndex,1);
    assert.equal(c.restoreGridSelection,true);assert.equal(c.root.state,"softwaregridscreen");
    assert.equal(c.homeSession.publisher,"P");assert.equal(Object.keys(mem).length,0);
    // Lancio di un suggerimento: la piattaforma di origine e la sua identità
    // sopravvivono, il gioco attuale è quello realmente avviato.
    c.root.state="gameviewscreen";c.currentCollectionIndex=1;c.currentGame=b;
    c.gameOriginIdentity=call("gameIdentity",a);c.lastState=["showcasescreen","softwaregridscreen"];
    c.saveCurrentState(b);c.gameOriginIdentity="";
    c.returnedFromGame();
    assert.equal(c.currentGame,b);
    assert.equal(c.currentCollectionIndex,1);
    assert.equal(c.gameOriginIdentity,call("gameIdentity",a));
    assert.deepEqual(Array.from(c.lastState),["showcasescreen","softwaregridscreen"]);
    assert.equal(Object.keys(mem).length,0);
});

test("Beta 15 fix 1: margine di rientro per bordo e capsula, senza overscroll", () => {
    const view={currentItem:{y:320},height:300,contentY:120,contentHeight:800,
        originY:0,topMargin:0,bottomMargin:12};
    call("ensureRestoredBottomPadding",view,100,12);
    assert.equal(view.contentY,132);
    view.contentY=140;call("ensureRestoredBottomPadding",view,100,12);
    assert.equal(view.contentY,140);
    view.currentItem.y=700;view.contentY=500;
    call("ensureRestoredBottomPadding",view,100,12);
    assert.equal(view.contentY,512);
    view.currentItem.y=710;call("ensureRestoredBottomPadding",view,100,12);
    assert.equal(view.contentY,512);
    view.currentItem=null;call("ensureRestoredBottomPadding",view,100,12);
    assert.equal(view.contentY,512);
});
test("Beta 15 fix 1: Home contiene l'intera raccolta e il gioco al rientro", () => {
    let events=[];
    const row={enabled:true,currentIndex:4,height:200,y:540,collectionList:{
        forceLayout:()=>events.push("horizontal layout"),
        positionViewAtIndex:(i,m)=>events.push(["horizontal",i,m])}};
    const mainList={currentItem:row,currentIndex:3,height:500,contentY:220,
        contentHeight:1000,originY:0,topMargin:0,bottomMargin:12,
        cancelFlick(){},forceLayout:()=>events.push("vertical layout"),
        positionViewAtIndex:(i,m)=>{events.push(["vertical",i,m]); mainList.contentY=240;},
        forceActiveFocus:()=>events.push("focus")};
    const c=vm.createContext({mainList,Utils:ctx,vpx:n=>n,ListView:{Contain:1},debugLog(){},
        restoreLaunchedHomeGame:()=>true,homeRestore:{restart(){}}});
    for(const n of ["positionRestoredHomeGame","activateContent","finishHomeAlignment"])
        vm.runInContext(extract("ShowcaseView/ShowcaseViewMenu.qml",n),c);
    c.activateContent();
    assert.deepEqual(events,["focus","vertical layout","horizontal layout",["horizontal",4,1],["vertical",3,1]]);
    assert.equal(mainList.contentY,252);
    // Rientro da Settings senza lancio: la guida riattivata aumenta il margine.
    events=[];c.restoreLaunchedHomeGame=()=>false;mainList.bottomMargin=62;
    c.activateContent();
    assert.deepEqual(events,["focus","vertical layout","horizontal layout",["horizontal",4,1],["vertical",3,1]]);
    assert.equal(mainList.contentY,302);
    // Movimento a destra prima che termini l'animazione della barra.
    events=[];mainList.activeFocus=true;row.currentIndex=5;
    c.finishHomeAlignment();
    assert.deepEqual(events,["vertical layout",["vertical",3,1]]);
    assert.equal(mainList.contentY,302);
    assert.equal(row.currentIndex,5);
    // Non intervenire se si è nel frattempo cambiata raccolta o area.
    events=[];mainList.currentIndex=2;c.finishHomeAlignment();
    assert.deepEqual(events,[]);
    mainList.currentIndex=3;mainList.activeFocus=false;c.finishHomeAlignment();
    assert.deepEqual(events,[]);
});


test("Beta 16: List width e selettori espliciti, nessun cambio con semplice focus", () => {
    for (const [v,r] of [["20%",0.2],["30%",0.3],["40%",0.4],["50%",0.5],["bad",0.3]])
        assert.equal(call("listWidthRatio",v),r);
    let sound=0, sort=0, back=0, letter=0;
    const c=vm.createContext({cursor:0,showFavs:false,sortByIndex:0,orderBy:0,
        get lettersAvailable(){return this.sortByIndex===0;},toggleLetterPicker:()=>letter++,
        Qt:{AscendingOrder:0,DescendingOrder:1},sfxToggle:{play:()=>sound++},
        toggleFavs:()=>{c.showFavs=!c.showFavs;},sortChanged:()=>sort++,backToPlatformBar:()=>back++});
    vm.runInContext(extract("Global/CollectionControls.qml","acceptSelection"),c);
    c.cursor=1;assert.equal(c.showFavs,false);c.acceptSelection();
    assert.equal(c.showFavs,true);c.acceptSelection();assert.equal(sound,1);
    c.cursor=5;c.acceptSelection();assert.equal(c.sortByIndex,3);assert.equal(c.orderBy,1);
    c.cursor=2;c.acceptSelection();assert.equal(c.sortByIndex,0);assert.equal(c.orderBy,0);
    c.cursor=6;c.acceptSelection();assert.equal(letter,1);assert.equal(back,0);
    c.cursor=7;c.acceptSelection();assert.equal(back,1);assert.equal(sort,2);
    c.sortByIndex=3;c.cursor=6;c.acceptSelection();assert.equal(back,2);assert.equal(letter,1);
});
test("Beta 16: suggerimenti tra piattaforme mantengono origine e Back singolo", () => {
    const arcade={name:"Arcade"}, c64={name:"C64"}, naomi={name:"NAOMI"};
    const asModel=xs=>({count:xs.length,get:i=>xs[i]});
    const games=[{title:"A",collections:asModel([arcade])},{title:"B",collections:asModel([c64])},
                 {title:"C",collections:asModel([naomi])}];
    const collections=asModel([arcade,c64,naomi]);
    assert.equal(call("collectionIndexForGame",games[1],collections,0),1);
    assert.equal(call("collectionIndexForGame",{collections:asModel([arcade,naomi])},collections,2),2);
    let resets=0,bar=0;
    const c=vm.createContext({Utils:ctx,api:{collections},launchActive:false,
        state:"softwaregridscreen",root:{state:"softwaregridscreen"},currentCollectionIndex:0,
        currentGame:null,lastState:["showcasescreen"],gameOriginIdentity:"",mainScreen:true,
        mainContent:{item:{reset:()=>resets++}},sfxAccept:{play(){}},sfxBack:{play(){}},
        focusPlatformBar:()=>bar++,settings:{PlatformView:"Grid"},storedHomePrimaryIndex:1});
    for(const n of ["gameDetails","previousScreen","focusGamePlatformBar"])
        vm.runInContext(extract("theme.qml",n),c);
    c.gameDetails(games[0]);c.state=c.root.state;
    c.gameDetails(games[1]);c.gameDetails(games[2]);c.gameDetails(games[2]);
    assert.equal(resets,1);assert.equal(c.lastState.length,2);
    assert.equal(c.currentCollectionIndex,0);
    c.previousScreen();assert.equal(c.state,"softwaregridscreen");
    assert.equal(c.restoreGameIdentity,call("gameIdentity",games[2]));
    assert.equal(c.restoreFallbackIdentity,call("gameIdentity",games[0]));
    assert.equal(c.currentCollectionIndex,0);
    c.state="showcasescreen";c.lastState=[];c.gameDetails(games[0]);c.state=c.root.state;
    c.gameDetails(games[1]);c.previousScreen();
    assert.equal(c.state,"showcasescreen");assert.equal(c.restoreHomeSelection,true);
    assert.equal(c.restoreGameIdentity,call("gameIdentity",games[0]));
    c.gameDetails(games[0]);c.state=c.root.state;c.gameDetails(games[1]);
    c.displayedCollectionIndex=1;c.focusGamePlatformBar();
    assert.equal(c.currentCollectionIndex,1);assert.equal(bar,1);
    c.previousScreen();assert.equal(c.state,"softwaregridscreen");
    assert.equal(c.restoreFallbackIdentity,call("gameIdentity",games[1]));
});
test("Beta 16: ritorno Grid usa il gioco di origine se il suggerimento non esiste nel sistema", () => {
    const a={title:"Original"}, b={title:"Other"}, games=[b,a];
    let positioned=-1;
    const c=vm.createContext({restoreGridSelection:true,storedCollectionGameIndex:0,
        currentGame:{title:"Foreign"},restoreGameIdentity:call("gameIdentity",{title:"Foreign"}),
        restoreFallbackIdentity:call("gameIdentity",a),Utils:ctx,debugLog(){},
        list:{currentGame:i=>games[i]},gamegrid:{count:2,currentIndex:0,forceLayout(){},positionViewAtIndex:i=>positioned=i},
        root:{activeFocus:false,alignCurrentGame(){}},alignTimer:{restart(){}},vpx:n=>n,GridView:{Contain:1}});
    vm.runInContext(extract("GridView/GridViewMenu.qml","restoreLaunchedGame"),c);
    assert(c.restoreLaunchedGame());assert.equal(positioned,1);
});
test("Beta 17: selezione intera sopra Help Bar, anche ultima riga incompleta", () => {
    for (const columns of [4,5,6,8]) {
        const rows=Math.ceil(17/columns), h=190, viewport=700, reserve=62;
        const view={height:viewport,originY:0,topMargin:0,bottomMargin:reserve,
            contentHeight:rows*h,contentY:0,currentItem:{y:(rows-1)*h}};
        call("ensureRestoredBottomPadding",view,h,reserve);
        assert(view.currentItem.y-view.contentY>=0);
        assert(view.currentItem.y-view.contentY+h<=viewport-reserve);
        // Il valore mappato prevale sul vecchio y del delegate.
        view.currentItem.mapToItem=()=>({y:-10});
        view.contentY=100;call("ensureRestoredBottomPadding",view,h,reserve);
        assert.equal(view.contentY,Math.min(90,Math.max(0,rows*h-viewport+reserve)));
    }
});
test("Beta 17: allineamento Grid dopo la ricostruzione e spazio guida", () => {
    let layouts=0, cancels=0;
    const view={currentIndex:16,currentItem:{y:760},height:700,bottomMargin:62,cellHeight:190,
        contentY:0,originY:0,contentHeight:950,topMargin:0,
        cancelFlick(){cancels++},forceLayout(){layouts++}};
    const c=vm.createContext({gamegrid:view,Utils:ctx,debugLog(){},GridView:{Contain:1}});
    vm.runInContext(extract("GridView/GridViewMenu.qml","alignCurrentGame"),c);
    c.alignCurrentGame();assert.equal(view.contentY,312);
    assert.equal(cancels,1);assert.equal(layouts,1);
});
test("Beta 19: ripetizione verticale con guida e ultima riga incompleta", () => {
    for (const columns of [3,4,5,6,7,8]) {
        for (const reserve of [12,62]) {
            const count = columns * 8 + 1, cellHeight = 150;
            let index = 0, moves = 0, sounds = 0, filters = 0;
            const view = {count,cellHeight,height:580,bottomMargin:reserve,originY:0,
                topMargin:0,contentHeight:Math.ceil(count/columns)*cellHeight,contentY:0,
                immediateVerticalMove:false,
                get currentIndex(){return index;},
                set currentIndex(i){assert(i>=0 && i<count);index=i;},
                get currentItem(){return {mapToItem:()=>({y:Math.floor(index/columns)*cellHeight-view.contentY})};},
                positionViewAtIndex(i,m){assert.equal(i,index);assert(this.immediateVerticalMove);moves++;},
                cancelFlick(){},forceLayout(){}};
            const c=vm.createContext({gamegrid:view,numColumns:columns,GridView:{Contain:1},
                Utils:ctx,debugLog(){},sfxNav:{play(){sounds++}},
                collectionControls:{focusFilters(){filters++;}}});
            c.root=c;
            for (const n of ["alignCurrentGame","moveGridVertically"])
                vm.runInContext(extract("GridView/GridViewMenu.qml",n),c);
            assert(c.moveGridVertically(1,false));
            assert.equal(moves,0); // spostamento singolo nella zona già visibile
            for(let step=0;step<16;step++) {
                c.moveGridVertically(1,true);
                const y=view.currentItem.mapToItem().y;
                assert(y>=0 && y+cellHeight<=view.height-reserve);
                assert.equal(view.immediateVerticalMove,false);
            }
            assert.equal(index,count-1);
            const endSounds=sounds,endMoves=moves,endY=view.contentY;
            assert.equal(c.moveGridVertically(1,true),false);
            assert.equal(sounds,endSounds);assert.equal(moves,endMoves);assert.equal(view.contentY,endY);
            for(let step=0;step<10;step++) {
                c.moveGridVertically(-1,true);
                const y=view.currentItem.mapToItem().y;
                assert(y>=0 && y+cellHeight<=view.height-reserve);
            }
            assert.equal(index,0);assert.equal(filters,0);
            c.moveGridVertically(-1,false);assert.equal(filters,1);
            // Da una colonna che non esiste nell'ultima riga, resta nel modello.
            index=count-2;view.contentY=7*cellHeight;
            assert(c.moveGridVertically(1,true));assert.equal(index,count-1);
        }
    }
});
test("Beta 17: aiuto contestuale Menu, Home e Back", () => {
    const c=vm.createContext({activeFocus:true,homeActive:true,cursor:-1,detailsActive:false,galleryActive:false,settingsActive:false,
        platformCount:10,nativeMenuHelp:"menu",detailsPlatformHelp:"back",settingsPlatformHelp:"settings-home",
        platformHomeHelp:"home",currentHelpbarModel:null});
    vm.runInContext(extract("Global/PlatformBar.qml","refreshHelp"),c);
    c.refreshHelp();assert.equal(c.currentHelpbarModel,"menu");
    c.cursor=0;c.refreshHelp();assert.equal(c.currentHelpbarModel,"home");
    c.homeActive=false;c.refreshHelp();assert.equal(c.currentHelpbarModel,"home");
    c.detailsActive=true;c.refreshHelp();assert.equal(c.currentHelpbarModel,"back");
    c.detailsActive=false;c.settingsActive=true;c.cursor=10;c.refreshHelp();
    assert.equal(c.currentHelpbarModel,"settings-home");
});
test("Beta 20: scrollbar normalizzata e limiti", () => {
    assert.equal(call("scrollOffset", 50, 10, 80, 1200),600);
    assert.equal(call("scrollOffset", -10, 10, 80, 1200),0);
    assert.equal(call("scrollOffset", 200, 10, 80, 1200),1200);
    assert.equal(call("scrollOffset", 10, 10, 0, 1200),0);
    assert.equal(call("scrollOffset", 50, 10, 80, 0),0);
});
test("Beta 20: gruppi alfabetici nel modello corrente", () => {
    assert.deepEqual(JSON.parse(JSON.stringify(call("letterGroups", ["'88 Games","720","Alpha","Atom","Beta","Zeta"]))),
        {"#":0,A:2,B:4,Z:5});
    assert.deepEqual(JSON.parse(JSON.stringify(call("letterGroups", []))),{});
});
test("Beta 20: List seleziona e blocca; solo hardware entra nelle azioni", () => {
    let focuses=0,actions=0;
    const c=vm.createContext({gameLocked:false,softwarelist:{count:5,currentIndex:0,forceActiveFocus(){focuses++;}},focusActions(){actions++;}});
    for (const n of ["pointGame","selectListGame"])
        vm.runInContext(extract("VerticalList/SoftwareListMenu.qml",n),c);
    c.pointGame(1); assert.equal(c.softwarelist.currentIndex,1);
    c.selectListGame(2,true); assert.equal(c.gameLocked,true); assert.equal(actions,0);
    c.pointGame(3); assert.equal(c.softwarelist.currentIndex,2);
    c.selectListGame(4,true); assert.equal(c.softwarelist.currentIndex,4);
    c.selectListGame(0,false); assert.equal(actions,1); assert.equal(c.softwarelist.currentIndex,0);
    c.selectListGame(-1,false); assert.equal(actions,1);
});
test("Beta 20: dissolvenza cursore e cambio effettivo di dispositivo", () => {
    let restarts=0,stops=0,dragStops=0;
    const c=vm.createContext({settings:{EnableMouse:"Yes"},launchActive:false,pointerAlpha:0,pointerHoverTarget:null,
        pointerDragTarget:null,pointerGestureHandled:false,pointerTargets:[],
        pointerIdle:{restart(){restarts++;},stop(){stops++;}},
        pointerFade:{running:false,duration:0,start(){this.running=true;},stop(){this.running=false;}}});
    for (const n of ["showPointer","hidePointer","noteKeyboardInput","endPointerDrag"])
        vm.runInContext(extract("theme.qml",n),c);
    c.showPointer(); assert.equal(c.pointerAlpha,1); assert.equal(restarts,1);
    c.noteKeyboardInput(); assert.equal(c.pointerFade.duration,200); assert(c.pointerFade.running);
    c.showPointer(); assert.equal(c.pointerFade.running,false); assert.equal(c.pointerAlpha,1);
    c.hidePointer(300); assert.equal(c.pointerFade.duration,300);
    c.hidePointer(0); assert.equal(c.pointerAlpha,0); assert.equal(c.pointerFade.running,false);
    const drag={dragFinished(){dragStops++;}};
    c.pointerTargets=[drag]; c.pointerDragTarget=drag;
    c.showPointer(); c.noteKeyboardInput(); assert.equal(dragStops,1); assert.equal(c.pointerDragTarget,null);
    c.hidePointer(0); c.settings.EnableMouse="No"; c.showPointer(); assert.equal(c.pointerAlpha,0);
});
test("Beta 21: List statica, azioni e media sempre riservati", () => {
    for (const viewport of [320,480,640,900]) {
        for (const media of [0,76,156,232]) {
            const actualMedia = Math.min(media,Math.max(0,viewport-64-48));
            const hero = call("listHeroSpace", viewport, 64, actualMedia, 16);
            assert(hero >= 0);
            assert(hero + 64 + actualMedia + 16 <= viewport);
            assert.equal(hero, viewport - 64 - actualMedia - 16);
        }
    }
    assert.equal(call("listHeroSpace", 40, 64, 0, 16),0);
});
test("Beta 21: selettore alfabetico da tastiera, salti e chiusura", () => {
    let selected=[],dismissed=0,focused=0;
    const c=vm.createContext({groups:{},opened:false,cursor:0,alphabet:"#ABCDEFGHIJKLMNOPQRSTUVWXYZ",
        forceActiveFocus(){focused++;},dismissed(){dismissed++;},chosen(i,l){selected.push([i,l]);}});
    for (const name of ["openGroups","closePicker","selectLetter","step"])
        vm.runInContext(extract("Global/LetterPicker.qml",name),c);
    c.openGroups({"#":0,A:1,D:6,Z:20});
    assert(c.opened);assert.equal(c.cursor,0);assert.equal(focused,1);
    c.step(1);assert.equal(c.cursor,1);
    c.step(1);assert.equal(c.cursor,4);
    c.selectLetter(2);assert(c.opened);assert.equal(selected.length,0);
    c.selectLetter(4);assert(!c.opened);assert.deepEqual(selected,[[6,"D"]]);assert.equal(dismissed,1);
    c.openGroups({Z:20});c.closePicker();assert(!c.opened);assert.equal(selected.length,1);
    c.openGroups({});c.step(1);c.selectLetter(0);assert(c.opened);c.closePicker();
});
test("Beta 21: Floating usa il colore del testo e non intercetta il bordo destro", () => {
    const bar=read("Global/PointerScrollBar.qml");
    assert(bar.includes("vpx(14)"));assert(bar.includes("vpx(4)"));
    assert(bar.includes("opacity: 0.25"));assert(bar.includes("bar.dragging ? 1 : 0.85"));
    assert(!bar.includes("theme.accent"));assert(!bar.includes("theme.focusBorder"));
    for (const file of ["GridView/GridViewMenu.qml","ShowcaseView/ShowcaseViewMenu.qml",
        "GameDetails/GameView.qml","VerticalList/SoftwareListMenu.qml"]) {
        const s=read(file);
        assert(/PointerScrollBar\s*\{[^}]*x: vpx\(4\)/.test(s),file);
    }
});
test("Beta 21 fix 1: trascinamento sistemi, finestre intere e focus", () => {
    const c=vm.createContext({platformCount:100,visibleSlots:5,firstVisibleIndex:0,
        cursor:2,activeFocus:false,displayedCollectionIndex:2});
    for (const name of ["scrollWindow","revealCursor"])
        vm.runInContext(extract("Global/PlatformBar.qml",name),c);
    c.scrollWindow(20.7);assert.equal(c.firstVisibleIndex,21);assert.equal(c.cursor,2);
    c.scrollWindow(1000);assert.equal(c.firstVisibleIndex,95);
    c.scrollWindow(-10);assert.equal(c.firstVisibleIndex,0);
    c.activeFocus=true;c.scrollWindow(40);assert.equal(c.cursor,40);
    c.revealCursor();assert.equal(c.firstVisibleIndex,40);
    c.scrollWindow(3);assert.equal(c.firstVisibleIndex,3);assert.equal(c.cursor,7);
    c.cursor=-1;c.scrollWindow(20);assert.equal(c.cursor,-1);
    c.cursor=100;c.scrollWindow(45);assert.equal(c.cursor,100);
    assert.equal(c.displayedCollectionIndex,2);
    c.platformCount=6;c.scrollWindow(10);assert.equal(c.firstVisibleIndex,1);
    c.platformCount=4;c.scrollWindow(10);assert.equal(c.firstVisibleIndex,0);
    const bar=read("Global/PlatformBar.qml");
    assert(bar.includes('visibleSlots > 0 && platformCount > visibleSlots ? vpx(18) : 0'));
    assert(bar.includes("height: stripHeight + scrollSpace"));
    assert(bar.includes("anchors.bottomMargin: bar.scrollSpace"));
    assert(bar.includes("onPositionRequested: bar.scrollWindow(position)"));
});
test("Beta 21 fix 1: scrollbar discreta e compatibilità Flickable", () => {
    let moves=[],cancels=0;
    const c=vm.createContext({discrete:true,view:null,dragging:false,visible:true,
        grabOffset:0,handlePosition:0,handleLength:25,travel:475,origin:0,range:95,
        horizontal:true,Utils:{scrollOffset:(...args)=>call("scrollOffset",...args)},
        positionRequested:p=>moves.push(p)});
    for (const name of ["beginDrag","moveDrag"])
        vm.runInContext(extract("Global/PointerScrollBar.qml",name),c);
    c.beginDrag(10);assert(c.dragging);assert.equal(c.grabOffset,10);assert.equal(moves.pop(),0);
    c.moveDrag(485);assert.equal(moves.pop(),95);
    c.moveDrag(-5);assert.equal(moves.pop(),0);
    c.dragging=false;c.range=1;c.travel=100;c.handleLength=400;
    c.beginDrag(20);c.moveDrag(120);assert.equal(moves.pop(),1);
    c.discrete=false;c.dragging=false;c.view={cancelFlick(){cancels++},contentX:0,contentY:0};
    c.range=1200;c.travel=80;c.handleLength=20;c.origin=-5;
    c.beginDrag(10);c.moveDrag(50);assert.equal(c.view.contentX,595);assert.equal(cancels,1);
    c.horizontal=false;c.moveDrag(90);assert.equal(c.view.contentY,1195);
    c.dragging=false;c.visible=false;c.beginDrag(0);assert(!c.dragging);assert.equal(cancels,1);
});
test("Beta 21 fix 2: galleria, scorrimento indipendente e ritorno alla selezione", () => {
    let sounds=0, focus=0;
    const c=vm.createContext({mediaIndex:1,mediaCount:20,visibleCount:5,browsedStart:-1,
        sfxNav:{play:()=>sounds++},activateContent:()=>focus++});
    for (const name of ["thumbnailStart","scrollThumbnails","stepMedia","openAt"])
        vm.runInContext(extract("GameDetails/MediaView.qml",name),c);
    vm.runInContext('Object.defineProperty(this,"firstVisible",{get:function(){return browsedStart < 0 ? thumbnailStart(mediaIndex,mediaCount,visibleCount) : Math.max(0,Math.min(browsedStart,mediaCount-visibleCount));}})',c);
    c.scrollThumbnails(11.6);assert.equal(c.firstVisible,12);assert.equal(c.mediaIndex,1);
    c.scrollThumbnails(100);assert.equal(c.firstVisible,15);assert.equal(c.mediaIndex,1);
    assert.equal(sounds,0);assert.equal(focus,0);
    c.stepMedia(1);assert.equal(c.mediaIndex,15);assert.equal(c.browsedStart,-1);
    c.scrollThumbnails(-2);assert.equal(c.firstVisible,0);assert.equal(c.mediaIndex,15);
    c.stepMedia(-1);assert.equal(c.mediaIndex,4);assert.equal(c.browsedStart,-1);
    c.scrollThumbnails(2);c.openAt(4);assert.equal(c.browsedStart,-1);assert.equal(focus,1);
    c.scrollThumbnails(15);c.openAt(19);assert.equal(c.mediaIndex,19);assert.equal(c.firstVisible,15);
    c.stepMedia(1);assert.equal(c.mediaIndex,0);assert.equal(c.firstVisible,0);
    c.mediaCount=6;c.visibleCount=5;c.scrollThumbnails(1);assert.equal(c.firstVisible,1);
    c.browsedStart=-1;c.mediaCount=3;c.visibleCount=3;c.scrollThumbnails(1);assert.equal(c.browsedStart,-1);
    const gallery=read("GameDetails/MediaView.qml");
    assert(!gallery.includes("id: counter"));
    assert(gallery.includes('visibleCount > 0 && mediaCount > visibleCount ? vpx(18) : 0'));
    assert(gallery.includes("anchors.bottomMargin: helpMargin + vpx(12) + root.scrollSpace"));
    assert(gallery.includes("galleryDragAllowed: true"));
    assert(gallery.includes("onPositionRequested: root.scrollThumbnails(position)"));
});
test("Beta 21 fix 3: preferenze dei cinque puntatori e migrazione Crosshair", () => {
    const mem={};
    const c=vm.createContext({api:{memory:{has:k=>Object.prototype.hasOwnProperty.call(mem,k),get:k=>mem[k]}}});
    for (const name of ["preference","mousePointerPreference","beta13Preference"])
        vm.runInContext(extract("theme.qml",name),c);
    assert.equal(c.mousePointerPreference(),"Arrow");
    const styles=["Arrow","Lightgun","Arcade","Pixel","Cartoon"];
    for (const style of styles) {
        mem["Mouse pointer"]=style;
        assert.equal(c.mousePointerPreference(),style);
        assert.equal(c.beta13Preference("Mouse pointer"),style);
    }
    mem["Mouse pointer"]="Crosshair";
    assert.equal(c.mousePointerPreference(),"Lightgun");
    assert.equal(c.beta13Preference("Mouse pointer"),"Lightgun");
    assert.equal(mem["Mouse pointer"],"Crosshair");
    mem["Mouse pointer"]="Unknown";
    assert.equal(c.mousePointerPreference(),"Arrow");
    const settings=read("Settings/SettingsScreen.qml");
    assert(settings.includes('setting: "'+styles.join(",")+'"'));
    assert(settings.includes("pointerStyle: modelData"));
});
test("Beta 21 fix 3: cursori Canvas a contrasto e punti attivi", () => {
    const source=read("Global/PointerCursor.qml");
    const paint=source.slice(source.indexOf("onPaint: {")+"onPaint: {".length,source.lastIndexOf("    }"));
    const hotspotX=source.match(/readonly property real hotspotX: ([\s\S]*?)\n    readonly/)[1];
    const hotspotY=source.match(/readonly property real hotspotY: ([\s\S]*?)\n    width:/)[1];
    for (const style of ["Arrow","Lightgun","Arcade","Pixel","Cartoon"]) {
        const operations=[];
        const canvas=new Proxy({},{
            get(target,key){return key in target?target[key]:(...args)=>{operations.push([key,...args]);};},
            set(target,key,val){operations.push([key,val]);target[key]=val;return true;}
        });
        const c=vm.createContext({pointerStyle:style,width:32,height:32,getContext:()=>canvas});
        vm.runInContext("(function(){"+paint+"})()",c);
        assert(operations.some(x=>x[0]==="fillStyle" && x[1]==="#ffffff") ||
            operations.some(x=>x[0]==="strokeStyle" && x[1]==="#ffffff"));
        assert(!operations.some(x=>x[0]==="fillStyle" && x[1]==="#ff9800"));
        const x=vm.runInContext(hotspotX,c),y=vm.runInContext(hotspotY,c);
        if(style==="Lightgun"){
            assert.equal(x,16);assert.equal(y,16);
            assert(operations.some(x=>x[0]==="arc" && x[3]===10));
        }else if(style==="Cartoon"){
            assert.equal(x,12.625);assert.equal(y,1);
            assert(operations.some(x=>x[0]==="bezierCurveTo"));
        }else{assert.equal(x,0);assert.equal(y,0);}
    }
});
test("Beta 21 fix 4: messaggio vuoto comune secondo collezione e filtro", () => {
    const source=read("Global/EmptyCollection.qml");
    const expression=source.match(/readonly property bool emptyFavorites: (.*)/)[1];
    const label=source.match(/text: (.*)/)[1];
    for (const [favoritesOnly,sourceCount,expected] of [
        [true,9,"No favorite games"],[false,0,"No games available"],
        [true,0,"No games available"],[false,9,"No games available"]]) {
        const c=vm.createContext({favoritesOnly,sourceCount,emptyState:{}});
        c.emptyState.emptyFavorites=vm.runInContext(expression,c);
        assert.equal(vm.runInContext(label,c),expected);
    }
    for (const [file,view] of [["GridView/GridViewMenu.qml","gamegrid"],
        ["VerticalList/SoftwareListMenu.qml","softwarelist"]]) {
        const code=read(file);
        assert(code.includes("EmptyCollection {"));
        assert(code.includes("visible: "+view+".count === 0"));
        assert(code.includes("favoritesOnly: showFavs"));
        assert(code.includes("anchors.bottomMargin: helpMargin"));
    }
    assert(read("Lists/ListCollectionGames.qml").includes("collection.games.count : 0"));
    for (const kind of ["heart","gamepad"])
        for (const suffix of ["","-dark"])
            assert(read("assets/images/icon_empty_"+kind+suffix+".svg").includes('viewBox="0 0 48 48"'));
});
test("Beta 21 fix 4: nessun focus in elenco vuoto, ripristino senza cambiare filtro", () => {
    for (const file of ["GridView/GridViewMenu.qml","VerticalList/SoftwareListMenu.qml"]) {
        const source=read(file),token="onCountChanged: {";
        const start=source.indexOf(token)+token.length;
        let braces=1,end=start;
        for (;braces && end<source.length;end++) {
            if(source[end]==="{") braces++;
            if(source[end]==="}") braces--;
        }
        assert.equal(braces,0);
        const handler="(function(){"+source.slice(start,end-1)+"})()";
        let focused=0,restarts=0;
        const c=vm.createContext({count:0,currentIndex:2,showFavs:true,restoreGridSelection:false,
            root:{activeFocus:true,galleryOpen:true,gameLocked:true},
            collectionControls:{activeFocus:false,focusFilters(){focused++;}},
            restoreTimer:{restart(){restarts++;}},listRestore:{restart(){restarts++;}}});
        vm.runInContext(handler,c);
        assert.equal(c.currentIndex,-1);assert.equal(focused,1);assert.equal(c.showFavs,true);
        c.root.activeFocus=false;vm.runInContext(handler,c);assert.equal(focused,1);
        c.root.activeFocus=true;c.collectionControls.activeFocus=true;
        vm.runInContext(handler,c);assert.equal(focused,1);
        c.count=5;c.restoreGridSelection=true;vm.runInContext(handler,c);
        assert.equal(c.currentIndex,0);assert.equal(restarts,1);assert.equal(focused,1);
    }
    assert(read("GridView/GridViewMenu.qml").includes("if (gamegrid.count) { gamegrid.forceActiveFocus();"));
});
test("Beta 21 fix 5: video galleria indipendente dal focus, rilascio su uscita", () => {
    const gallery=read("GameDetails/MediaView.qml");
    const request=gallery.match(/requested: (.*)/)[1];
    const preview=read("Global/PreviewPlayer.qml");
    const wanted=preview.match(/readonly property bool wanted: ([\s\S]*?)\n\n/)[1];
    const c=vm.createContext({root:{enabled:true,visible:true,isVideo:true,activeFocus:true},
        mediaNavigation:{activeFocus:true},visible:true,mediaSource:"a.mp4",
        Qt:{application:{state:1},ApplicationActive:1}});
    function shouldPlay(){
        c.requested=vm.runInContext(request,c);
        return vm.runInContext(wanted,c);
    }
    assert.equal(shouldPlay(),true);
    c.mediaNavigation.activeFocus=false;assert.equal(shouldPlay(),true);
    c.root.activeFocus=false;assert.equal(shouldPlay(),true);
    c.root.activeFocus=true;c.mediaNavigation.activeFocus=true;assert.equal(shouldPlay(),true);
    c.root.isVideo=false;assert.equal(shouldPlay(),false);
    c.root.isVideo=true;c.root.enabled=false;assert.equal(shouldPlay(),false);
    c.root.enabled=true;c.root.visible=false;assert.equal(shouldPlay(),false);
    c.root.visible=true;c.visible=false;assert.equal(shouldPlay(),false);
    c.visible=true;c.Qt.application.state=0;assert.equal(shouldPlay(),false);
    c.Qt.application.state=1;c.mediaSource="";assert.equal(shouldPlay(),false);
    c.mediaSource="b.mp4";assert.equal(shouldPlay(),true);
    assert(gallery.includes('mediaSource: root.isVideo ? root.mediaModel[root.mediaIndex] : ""'));
    assert(preview.includes("onMediaSourceChanged: refresh()"));
    assert(preview.includes("onWantedChanged: refresh()"));
    assert(read("GameDetails/GameView.qml").includes("requested: root.activeFocus && videoRequested"));
    assert(read("Global/ItemHighlight.qml").includes("requested: root.selected && root.playVideo"));
});
test("Beta 21 fix 6: tutti i default concordati e preferenze salvate", () => {
    const mem = {};
    let writes = 0;
    const c = vm.createContext({api:{memory:{
        has:k=>Object.prototype.hasOwnProperty.call(mem,k),
        get:k=>mem[k], set:()=>{writes++;}
    }}});
    for (const name of ["preference","beta14ThemeColor","mousePointerPreference","beta13Preference","readSettings"])
        vm.runInContext(extract("theme.qml",name),c);
    const expected = {
        PlatformView:"Grid", GridThumbnail:"Wide", GridColumns:"4",
        GameBackground:"Screenshot", GameDetailsView:"Details",
        ListDensity:"Normal", ListWidth:"40%", ListGameView:"Details",
        ListBackground:"Screenshot", ListShowScanlines:"Yes", GridGameAction:"Show details",
        HomeGameAction:"Show details", ListShowMedia:"Yes", DetailsShowMedia:"Yes", ShowRelatedGames:"Yes",
        AllowThumbVideo:"Yes", AllowThumbVideoAudio:"No", HideLogo:"No", HideButtonHelp:"No",
        EnableMouse:"Yes", MousePointer:"Arrow", HelpButtonsStyle:"Gamepad", SettingsLayout:"Sidebar",
        ThemeColor:"Blue", HideHomeTitles:"No", HideGridTitles:"No", AnimateHighlight:"Yes",
        ShowLaunchLoading:"Yes", AllowVideoPreviewAudio:"No", ShowScanlines:"Yes", ShowcaseColumns:"20",
        ShowcaseCollection1:"Recently Played", ShowcaseCollection1_Thumbnail:"Wide",
        ShowcaseCollection2:"Favorites", ShowcaseCollection2_Thumbnail:"Wide",
        ShowcaseCollection3:"Recommended", ShowcaseCollection3_Thumbnail:"Tall",
        ShowcaseCollection4:"Top by Genre", ShowcaseCollection4_Thumbnail:"Square",
        ShowcaseCollection5:"Top by Publisher", ShowcaseCollection5_Thumbnail:"Square",
        WideRatio:"0.64", TallRatio:"0.66"
    };
    assert.deepEqual(JSON.parse(JSON.stringify(c.readSettings())), expected);
    assert.equal(c.beta13Preference("Debug mode"),"No");
    // Ogni impostazione usa lo stesso resolver del selettore nei Settings.
    const mapping = [...extract("theme.qml","readSettings").matchAll(/(\w+):\s+beta13Preference\("([^"]+)"\)/g)];
    assert.equal(mapping.length, Object.keys(expected).length);
    assert(read("Settings/SettingsScreen.qml").includes("settingList.indexOf(beta13Preference(memoryKey))"));
    for (const [,prop,key] of mapping) assert.equal(c.beta13Preference(key),expected[prop]);
    Object.assign(mem, {"Enable mouse":"No","Game View":"List","Number of columns":"8",
        "List width":"20%","List show media":"No","Animate highlight":"No",
        "Theme color":"Porcelain","Mouse pointer":"Arcade","Collection 2":"Most Played",
        "Collection 3 - Thumbnail":"Square","Game details view":"Game Logo",
        "Game details background":"Video","Debug mode":"Yes","Hide titles in Home":"Yes"});
    const saved = c.readSettings();
    for (const [,prop,key] of mapping)
        assert.equal(saved[prop], Object.prototype.hasOwnProperty.call(mem,key) ? mem[key] : expected[prop]);
    assert.equal(c.beta13Preference("Debug mode"),"Yes");
    assert.equal(writes,0);
});
test("Beta 21 fix 8: Settings riparte dall'alto senza spostare il focus", () => {
    const events = [];
    const list = {
        count: 12, currentIndex: 8, contentY: 57,
        cancelFlick: () => events.push("cancel"),
        forceLayout: () => events.push("layout"),
        positionViewAtBeginning() { this.contentY = 0; events.push("begin"); },
        forceActiveFocus: () => events.push("options")
    };
    const c = vm.createContext({settingsList:list,
        pagelist:{forceActiveFocus:()=>events.push("category")}});
    for (const n of ["resetOptionsPosition","activateContent","enterOptions"])
        vm.runInContext(extract("Settings/SettingsScreen.qml",n),c);
    c.root = {resetOptionsPosition:c.resetOptionsPosition};
    c.activateContent();
    assert.deepEqual(events,["category","cancel","layout","layout","begin"]);
    assert.equal(list.currentIndex,0);
    assert.equal(list.contentY,0);
    // Cambio categoria, anche senza entrare nel pannello.
    events.length=0; list.currentIndex=7; list.contentY=450;
    c.resetOptionsPosition();
    assert.deepEqual(events,["cancel","layout","layout","begin"]);
    assert.equal(list.currentIndex,0); assert.equal(list.contentY,0);
    // Entrare nelle opzioni da tastiera mantiene il focus sul primo elemento.
    events.length=0; list.currentIndex=3; list.contentY=171;
    c.enterOptions();
    assert.deepEqual(events,["options","cancel","layout","layout","begin"]);
    assert.equal(list.currentIndex,0); assert.equal(list.contentY,0);
    // Modello vuoto: nessun indice inesistente, nessun focus forzato.
    events.length=0; list.count=0; list.currentIndex=-1;
    c.enterOptions(); assert.deepEqual(events,[]);
    c.resetOptionsPosition();
    assert.equal(list.currentIndex,-1);
    const qml=read("Settings/SettingsScreen.qml");
    assert(qml.includes("onModelChanged: if (root.optionsInitialized) root.resetOptionsPosition()"));
    assert(qml.includes("optionsInitialized = true;\n        resetOptionsPosition();"));
    assert(qml.includes("highlightRangeMode: activeFocus ? ListView.ApplyRange : ListView.NoHighlightRange"));
});
console.log("Gruppi di test superati:",n);
