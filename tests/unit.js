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
  const c=vm.createContext({currentIndex:0,count:rows.length,mainModel:{count:rows.length,get:i=>rows[i]}});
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
  c.state="showcasescreen";c.collectionScreen=false;c.settings.PlatformView="Wheel";
  c.openPlatform(0);assert.equal(c.root.state,"softwarewheelscreen");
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
    content: {currentIndex:1, forceActiveFocus:()=>focused++}, refreshHelp:()=>{}, currentHelpbarModel: null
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
  const c=vm.createContext({isSlotSelector:false,settingName:"Settings layout",memoryKey:"Settings layout",savedIndex:0,settingList:["Sidebar","Tabs"],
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
        const c=vm.createContext({currentIndex:-1,count:rows.length,mainModel:{count:rows.length,get:i=>rows[i]}});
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
    const c=vm.createContext({isSlotSelector:false,isToggle:false,isColor:false,isSegment:false,editing:false,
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
    assert.equal(c.beta13Preference("List title alignment"),"Left");
    for (const alignment of ["Left","Center","Right"]) {
        mem["List title alignment"]=alignment;
        assert.equal(c.beta13Preference("List title alignment"),alignment);
    }
    mem["List title alignment"]="Justified";
    assert.equal(c.beta13Preference("List title alignment"),"Left");
    delete mem["List title alignment"];
    assert.equal(c.beta13Preference("List width"),"40%");
    mem["List width"]="Full";assert.equal(c.beta13Preference("List width"),"Full");
    mem["List width"]="100%";assert.equal(c.beta13Preference("List width"),"40%");
    delete mem["List width"];
    assert.equal(c.beta13Preference("Collection 2 - Thumbnail"),"Wide");
    assert.equal(c.beta13Preference("Collection 4 - Thumbnail"),"Square");
});
test("Beta 10: General contiene solo preferenze globali e dipendenze", () => {
    const rows = ["Animate highlight","Show loading screen","Hide help buttons",
        "Enable mouse","Theme color","Settings layout"].map(settingName=>({settingName}));
    const original=rows.slice();
    const settingsModel={get count(){return rows.length},get:i=>rows[i],
        insert:(i,row)=>rows.splice(i,0,row),remove:(i,n)=>rows.splice(i,n)};
    const settings={HideButtonHelp:"No",EnableMouse:"No"};
    const c=vm.createContext({settingsModel,settings});
    vm.runInContext(extract("Settings/SettingsScreen.qml","syncGeneralOptions"),c);
    for(const hidden of ["No","Yes","Yes","No"]){
        settings.HideButtonHelp=hidden;
        for(const mouse of ["Yes","No","Yes","Yes","No"]){
            settings.EnableMouse=mouse;
            c.syncGeneralOptions();
            assert.deepEqual(rows.map(r=>r.settingName),["Animate highlight","Show loading screen","Hide help buttons",
                ...(hidden==="No"?["Help buttons style"]:[]),"Enable mouse",
                ...(mouse==="Yes"?["Mouse pointer"]:[]),"Theme color","Settings layout"]);
            assert.equal(rows.find(r=>r.settingName==="Hide help buttons"),original[2]);
            assert.equal(rows[rows.length-1],original[5]);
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
    c.mainContent.item.homePreviewOpen=true;
    assert.equal(c.pointerHit(20,20,"click"),modal);
    assert.equal(c.pointerHit(20,20,"drag"),null);
    modal.enabled=false;
    assert.equal(c.pointerHit(20,20,"click"),null);
    modal.enabled=true;
    c.mainContent.item.homePreviewOpen=false;
    c.mainContent.item.pointerTransition=true;
    assert.equal(c.pointerHit(5,20,"click"),null);
});
test("Beta 13: modelli condizionali senza righe duplicate", () => {
    function model(rows) {
        return {rows,get count(){return this.rows.length;},get:i=>rows[i],insert:(i,r)=>rows.splice(i,0,r),remove:(i,n)=>rows.splice(i,n),append:r=>rows.push(r)};
    }
    const gridSettingsModel=model([{settingName:"Game View"}]);
    const gameSettingsModel=model([{settingName:"Game View"},{settingName:"Background"}]);
    const c=vm.createContext({settings:{PlatformView:"Grid",GameBackground:"Video",ListBackground:"Screenshot"},gridSettingsModel,gameSettingsModel,showcaseSettingsModel:{}});
    for(const n of ["syncOptionRows","thumbnailOptions","syncPlatformOptions","syncDetailsOptions","storageKey"])
        vm.runInContext(extract("Settings/SettingsScreen.qml",n),c);
    const names=m=>m.rows.map(r=>r.settingName);
    c.syncPlatformOptions();assert.deepEqual(names(gridSettingsModel),["Game View","On game select","Grid Thumbnail","Number of columns","Allow video thumbnails","Hide titles in Grid View"]);
    c.settings.PlatformView="List";c.syncPlatformOptions();c.syncPlatformOptions();
    assert.deepEqual(names(gridSettingsModel),["Game View","List density","Title alignment","List width","List game view","Background","Show scanlines","Show media"]);
    for(const [bg,tail] of [["Video",["Play audio on video background","Show scanlines"]],["None",[]],["Screenshot",["Show scanlines"]],["Fanart",["Show scanlines"]]]) {
        c.settings.GameBackground=bg;c.syncDetailsOptions();
        assert.deepEqual(names(gameSettingsModel),["Game View","Background",...tail,"Show media","Show related games"]);
    }
    const alignmentRow=gridSettingsModel.rows[2];
    const listWidthRow=gridSettingsModel.rows[3];
    c.settings.ListWidth="Full";c.syncPlatformOptions();c.syncPlatformOptions();
    assert.deepEqual(names(gridSettingsModel),["Game View","List density","Title alignment","List width"]);
    assert.equal(gridSettingsModel.rows[2],alignmentRow);
    assert.equal(gridSettingsModel.rows[3],listWidthRow);
    c.settings.ListWidth="50%";c.syncPlatformOptions();
    assert.deepEqual(names(gridSettingsModel),["Game View","List density","Title alignment","List width","List game view","Background","Show scanlines","Show media"]);
    const originalBackground=gridSettingsModel.rows[5];
    for(const bg of ["None","Fanart","Screenshot","None"]) {
        c.settings.ListBackground=bg;c.syncPlatformOptions();
        assert.equal(gridSettingsModel.rows[5],originalBackground);
        assert.equal(names(gridSettingsModel).includes("Show scanlines"),bg!=="None");
    }
    c.settings.PlatformView="Grid";
    assert.equal(c.storageKey("Play audio on video thumbnail",gridSettingsModel),"Grid play video thumbnail audio");
    c.settings.GridAllowThumbVideo="Yes";c.syncPlatformOptions();
    assert.deepEqual(names(gridSettingsModel),["Game View","On game select","Grid Thumbnail","Number of columns",
        "Allow video thumbnails","Play audio on video thumbnail","Hide logo when thumbnail video plays","Hide titles in Grid View"]);
    c.settings.PlatformView="List";c.syncPlatformOptions();
    assert.equal(c.storageKey("Hide help buttons",gridSettingsModel),"Hide button help");
    assert.equal(c.storageKey("Show loading screen",gridSettingsModel),"Show launch loading");
    assert.equal(c.storageKey("Background",gridSettingsModel),"List background");
    assert.equal(c.storageKey("Show scanlines",gridSettingsModel),"List show scanlines");
    assert.equal(c.storageKey("Title alignment",gridSettingsModel),"List title alignment");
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
    const c = vm.createContext({showcaseSettingsModel, gridSettingsModel, gameSettingsModel, settings:{PlatformView:"Grid"},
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
    c.root.state="softwarewheelscreen";c.saveCurrentState(a);c.returnedFromGame();
    assert.equal(c.root.state,"softwarewheelscreen");assert.equal(c.restoreGridSelection,true);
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
        mainModel:{count:5,get:()=>row},restoreLaunchedHomeGame:()=>true,focusSelectedRow:()=>{events.push("focus");return true;},homeRestore:{restart(){}}});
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
    for (const [v,r] of [["20%",0.2],["30%",0.3],["40%",0.4],["50%",0.5],["Full",1],["bad",0.3]])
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
    const bar=read("Global/PlatformBar.qml");
    const model=id=>Array.from(bar.match(new RegExp("id: "+id+"([\\s\\S]*?)\\n    }"))[1]
        .matchAll(/name: "([^"]+)"; button: "([^"]+)"/g),m=>[m[1],m[2]]);
    assert.deepEqual(model("nativeMenuHelp"),[["Menu","cancel"],["Settings","filters"]]);
    assert(model("platformHomeHelp").some(([name,button])=>name==="Select"&&button==="accept"));
    c.cursor=0;c.refreshHelp();assert.equal(c.currentHelpbarModel,"home");
    c.cursor=-1;c.homeActive=false;c.refreshHelp();assert.equal(c.currentHelpbarModel,"home");
    c.cursor=0;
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
    const c=vm.createContext({fullList:false,gameLocked:false,softwarelist:{count:5,currentIndex:0,forceActiveFocus(){focuses++;}},focusActions(){actions++;}});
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
        edgeScroller:{engaged:false,cancel(){this.engaged=false;}},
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
    c.hidePointer(0);
    c.edgeScroller.engaged=true;
    const beforeEdge=restarts;
    c.showPointer();assert.equal(restarts,beforeEdge);
    c.noteKeyboardInput();assert.equal(c.edgeScroller.engaged,false);assert.equal(c.pointerFade.duration,200);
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
        assert(code.includes((view==="gamegrid"?"visible: root.gridLayoutReady && ":"visible: ")+view+".count === 0"));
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
            root:{activeFocus:true,galleryOpen:true,gameLocked:true,gridLayoutReady:true},awaitingBoxModel:false,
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
        ListDensity:"Normal", ListTitleAlignment:"Left", ListWidth:"40%", ListGameView:"Details",
        ListBackground:"Screenshot", ListShowScanlines:"Yes", GridGameAction:"Show details",
        WheelPosition:"Right", WheelSize:"Medium", WheelBackground:"None",
        WheelHighlightType:"Oval glow", WheelShowScanlines:"No", WheelShowMedia:"Yes", WheelVideoPreviewAudio:"No", WheelShowDescription:"Yes",
        HomeGameAction:"Show details", ListShowMedia:"Yes", DetailsShowMedia:"Yes", ShowRelatedGames:"Yes",
        HomeAllowThumbVideo:"Yes", HomeThumbVideoAudio:"No", HomeHideLogo:"No", GridAllowThumbVideo:"Yes", GridThumbVideoAudio:"No", GridHideLogo:"No", HideButtonHelp:"No",
        EnableMouse:"Yes", MousePointer:"Arrow", HelpButtonsStyle:"Gamepad", SettingsLayout:"Sidebar",
        ThemeColor:"Blue", HideHomeTitles:"No", HideGridTitles:"No", AnimateHighlight:"Yes",
        ShowLaunchLoading:"Yes", AllowVideoPreviewAudio:"No", ShowScanlines:"Yes",
        ShowcaseCollection1_Enabled:"Yes", ShowcaseCollection1_Count:"20", ShowcaseCollection1:"Recently Played", ShowcaseCollection1_Thumbnail:"Wide",
        ShowcaseCollection2_Enabled:"Yes", ShowcaseCollection2_Count:"20", ShowcaseCollection2:"Favorites", ShowcaseCollection2_Thumbnail:"Wide",
        ShowcaseCollection3_Enabled:"Yes", ShowcaseCollection3_Count:"20", ShowcaseCollection3:"Recommended", ShowcaseCollection3_Thumbnail:"Tall",
        ShowcaseCollection4_Enabled:"Yes", ShowcaseCollection4_Count:"20", ShowcaseCollection4:"Top by Genre", ShowcaseCollection4_Thumbnail:"Square",
        ShowcaseCollection5_Enabled:"Yes", ShowcaseCollection5_Count:"20", ShowcaseCollection5:"Top by Publisher", ShowcaseCollection5_Thumbnail:"Square",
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
        "List width":"20%","List title alignment":"Right","List show media":"No","Animate highlight":"No",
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
test("2.1: migrazione dei limiti e di None, preferenze indipendenti", () => {
    const mem={"Number of games showcased":"37","Collection 2":"None",
        "Collection 3 - Count":"7","Collection 4 - Thumbnail":"Box Art"};
    const c=vm.createContext({api:{memory:{has:k=>Object.hasOwn(mem,k),get:k=>mem[k]}}});
    for (const name of ["preference","beta14ThemeColor","mousePointerPreference","beta13Preference","readSettings"])
        vm.runInContext(extract("theme.qml",name),c);
    const settings=c.readSettings();
    assert.equal(settings.ShowcaseCollection1_Count,"37");
    assert.equal(settings.ShowcaseCollection2_Count,"37");
    assert.equal(settings.ShowcaseCollection2_Enabled,"No");
    assert.equal(settings.ShowcaseCollection2,"Favorites");
    assert.equal(settings.ShowcaseCollection3_Count,"7");
    assert.equal(settings.ShowcaseCollection4_Thumbnail,"Box Art");
    mem["Collection 2 - Enabled"]="Yes";
    mem["Collection 2 - Count"]="100";
    assert.equal(c.readSettings().ShowcaseCollection2_Enabled,"Yes");
    assert.equal(c.readSettings().ShowcaseCollection2_Count,"50");
    assert.equal(c.readSettings().ShowcaseCollection1_Count,"37");
});
test("2.1 beta02: spunte indipendenti, selezione e righe condizionali", () => {
    const rows=[{settingName:"On game select"},{settingName:"Collections"}];
    const model={get count(){return rows.length},get:i=>rows[i],insert:(i,r)=>rows.splice(i,0,r),append:r=>rows.push(r),remove:(i,n)=>rows.splice(i,n)};
    const mem={"Collection 3 - Enabled":"Yes","Collection 5 - Enabled":"No",
        "Collection 3 - Count":"7","Collection 3 - Thumbnail":"Tall"};
    const readSettings=()=>Object.fromEntries([1,2,3,4,5].map(i=>["ShowcaseCollection"+i+"_Enabled",
        mem["Collection "+i+" - Enabled"] || "Yes"]));
    const c=vm.createContext({showcaseSettingsModel:model,homeSlot:3,
        settings:readSettings(),readSettings,api:{memory:{set:(k,v)=>mem[k]=v}},
        settingsList:{model,currentIndex:4},gridSettingsModel:{},gameSettingsModel:{}});
    vm.runInContext('Object.defineProperty(this,"homeSlotEnabled",{get:()=>settings["ShowcaseCollection"+homeSlot+"_Enabled"]==="Yes"}); Object.defineProperty(this,"homeSlotPrefix",{get:()=>"Collection "+homeSlot});',c);
    for(const name of ["storageKey","syncOptionRows","thumbnailOptions","syncHomeOptions","selectHomeSlot","toggleHomeSlot"])
        vm.runInContext(extract("Settings/SettingsScreen.qml",name),c);
    c.syncHomeOptions();c.syncHomeOptions();
    assert.equal(rows.length,7);
    assert.deepEqual(rows.slice(2).map(r=>r.settingName),["Collection type","Number of games showcased","Thumbnail format","Allow video thumbnails","Hide titles in Home"]);
    assert.equal(c.storageKey("Collection type",model),"Collection 3");
    assert.equal(c.storageKey("Number of games showcased",model),"Collection 3 - Count");
    assert.equal(c.storageKey("Thumbnail format",model),"Collection 3 - Thumbnail");
    c.selectHomeSlot(5);
    assert.equal(rows.length,4);
    assert.equal(c.settingsList.currentIndex,1);
    assert.equal(mem["Collection 5 - Enabled"],"No");
    c.toggleHomeSlot(5);
    assert.equal(rows.length,7);
    assert.equal(mem["Collection 5 - Enabled"],"Yes");
    assert.equal(mem["Collection 3 - Enabled"],"Yes");
    c.toggleHomeSlot(3);
    assert.equal(rows.length,4);
    assert.equal(mem["Collection 3 - Enabled"],"No");
    assert.equal(mem["Collection 5 - Enabled"],"Yes");
    c.toggleHomeSlot(3);
    assert.equal(rows.length,7);
    assert.equal(mem["Collection 3 - Count"],"7");
    assert.equal(mem["Collection 3 - Thumbnail"],"Tall");
    c.settings.HomeAllowThumbVideo="Yes";c.syncHomeOptions();
    assert.deepEqual(rows.map(r=>r.settingName),["On game select","Collections","Collection type","Number of games showcased","Thumbnail format",
        "Allow video thumbnails","Play audio on video thumbnail","Hide logo when thumbnail video plays","Hide titles in Home"]);
    assert.equal(c.storageKey("Play audio on video thumbnail",model),"Home play video thumbnail audio");
    c.selectHomeSlot(0);assert.equal(c.homeSlot,1);
    c.selectHomeSlot(6);assert.equal(c.homeSlot,5);
});
test("2.1: proxy per slot limita e mappa correttamente il gioco", () => {
    const sourceList={currentGame:i=>({title:"Game "+i})};
    const c=vm.createContext({sourceList,limited:{count:2,mapToSource:i=>i+4}});
    vm.runInContext(extract("Lists/HomeCollectionModel.qml","currentGame"),c);
    assert.equal(c.currentGame(0).title,"Game 4");
    assert.equal(c.currentGame(1).title,"Game 5");
    assert.equal(c.currentGame(2),null);
    assert.equal(c.currentGame(-1),null);
});
test("2.1 beta05: anteprima di tutti gli slot abilitati nell'ordine configurato", () => {
    const c=vm.createContext({});
    for(const n of ["enabledCollections","visibleTileCount"])
        vm.runInContext(extract("Settings/HomeCollectionPreview.qml",n),c);
    const pref={};
    for(let i=1;i<=5;i++){
        const key="ShowcaseCollection"+i;
        pref[key]="Collection "+i;
        pref[key+"_Enabled"]=i===2?"No":"Yes";
        pref[key+"_Count"]=i===1?"1":"20";
        pref[key+"_Thumbnail"]=i===3?"Tall":"Wide";
    }
    const items=c.enabledCollections(pref);
    assert.deepEqual(Array.from(items,x=>x.title),["Collection 1","Collection 3","Collection 4","Collection 5"]);
    assert.equal(items[0].count,1);
    assert.equal(items[1].format,"Tall");
    assert.equal(c.visibleTileCount(1,540,80,4),1);
    assert.equal(c.visibleTileCount(20,540,80,4),6);
    assert.equal(c.visibleTileCount(20,540,35,4),13);
    assert.equal(c.visibleTileCount(20,0,35,4),0);
    assert.equal(c.visibleTileCount(20,540,0,4),0);
    for(let i=1;i<=5;i++) pref["ShowcaseCollection"+i+"_Enabled"]="No";
    assert.equal(c.enabledCollections(pref).length,0);
});
test("2.1 beta05: Preview apre e richiude senza scrivere preferenze", () => {
    const events=[];
    const c=vm.createContext({homePreviewSelected:false,
        homePreview:{openPreview:()=>events.push("open")},
        sfxAccept:{play:()=>events.push("accept")},
        settingsList:{currentIndex:0,forceActiveFocus:()=>events.push("focus")},
        settingsHelpModel:"settings",currentHelpbarModel:"preview"});
    for(const n of ["openHomePreview","restoreHomePreviewFocus"])
        vm.runInContext(extract("Settings/SettingsScreen.qml",n),c);
    c.openHomePreview();assert.equal(c.homePreviewSelected,true);
    c.restoreHomePreviewFocus();assert.equal(c.settingsList.currentIndex,1);
    assert.equal(c.currentHelpbarModel,"settings");
    assert.deepEqual(events,["open","accept","focus"]);
});
test("2.1 beta06: Wheel usa chiavi indipendenti e mantiene Grid/List", () => {
    const rows=[{settingName:"Game View"}];
    const model={get count(){return rows.length},get:i=>rows[i],insert:(i,r)=>rows.splice(i,0,r),append:r=>rows.push(r),remove:(i,n)=>rows.splice(i,n)};
    const c=vm.createContext({settings:{PlatformView:"Wheel",WheelBackground:"None",WheelShowMedia:"Yes"},gridSettingsModel:model,gameSettingsModel:{},showcaseSettingsModel:{}});
    for(const n of ["storageKey","syncOptionRows","thumbnailOptions","syncPlatformOptions"])
        vm.runInContext(extract("Settings/SettingsScreen.qml",n),c);
    c.syncPlatformOptions();c.syncPlatformOptions();
    assert.deepEqual(rows.map(x=>x.settingName),["Game View","Wheel position","Wheel size","Highlight type","Background","Show description","Show media","Play audio on video previews"]);
    assert.equal(c.storageKey("Background",model),"Wheel background");
    assert.equal(c.storageKey("Show description",model),"Wheel show description");
    c.settings.WheelBackground="Screenshot"; c.settings.WheelShowMedia="No";c.syncPlatformOptions();
    assert.deepEqual(rows.map(x=>x.settingName),["Game View","Wheel position","Wheel size","Highlight type","Background","Show scanlines","Show description","Show media"]);
    assert.equal(c.storageKey("Show scanlines",model),"Wheel show scanlines");
    assert.equal(c.storageKey("Show media",model),"Wheel show media");
    assert.equal(c.storageKey("Play audio on video previews",model),"Wheel video preview audio");
    c.settings.PlatformView="Grid";c.syncPlatformOptions();
    assert.equal(c.storageKey("On game select",model),"On game select");
    assert.equal(rows[1].settingName,"On game select");
    c.settings.PlatformView="List";c.syncPlatformOptions();
    assert.equal(c.storageKey("Background",model),"List background");
    assert.equal(rows[1].settingName,"List density");
});
test("2.1 beta06: media e metadati Wheel, senza copertine inventate", () => {
    const plain=x=>JSON.parse(JSON.stringify(x));
    assert.deepEqual(plain(call("wheelAssets",null)),{logo:"",video:"",screenshot:""});
    assert.deepEqual(plain(call("wheelAssets",{assets:{boxFront:"box.jpg"}})),{logo:"",video:"",screenshot:""});
    assert.deepEqual(plain(call("wheelAssets",{assets:{logo:"logo.png"}})),{logo:"logo.png",video:"",screenshot:""});
    assert.deepEqual(plain(call("wheelAssets",{assets:{logo:"logo.png",screenshotList:["shot.png"],videoList:["video.mp4"]}})),{logo:"logo.png",video:"video.mp4",screenshot:"shot.png"});
    assert.equal(call("wheelMetadata",{}),"");
    assert.equal(call("wheelMetadata",{releaseYear:1996,publisher:"SNK",genre:"Action",players:2}),"1996  •  SNK  •  Action  •  Players: 2");
});
test("2.1 beta06: conferma e preferiti agiscono sul gioco del modello filtrato", () => {
    const a={title:"A",favorite:false},b={title:"B",favorite:true};
    const items=[a,b],events=[];
    const c=vm.createContext({games:{currentGame:i=>items[i]||null},settings:{WheelGameAction:"Launch game"},
        storedCollectionGameIndex:0,currentGame:null,sfxAccept:{play:()=>{}},sfxToggle:{play:()=>{}},
        launchGame:g=>events.push(["launch",g]),gameDetails:g=>events.push(["details",g])});
    for(const n of ["activateGame","toggleFavorite"])
        vm.runInContext(extract("WheelView/WheelViewMenu.qml",n),c);
    c.activateGame(-1);c.toggleFavorite(9);assert.equal(events.length,0);
    c.activateGame(1);assert.equal(c.storedCollectionGameIndex,1);assert.equal(c.currentGame,b);
    assert.deepEqual(events[0],["launch",b]);
    c.toggleFavorite(1);assert.equal(b.favorite,false);assert.equal(a.favorite,false);
    c.settings.WheelGameAction="Show details";c.activateGame(0);assert.deepEqual(events[1],["launch",a]);
});
test("2.1 beta06: ripristino Wheel per identita e indice valido", () => {
    const a={title:"A",files:[{path:"a"}]},b={title:"B",files:[{path:"b"}]};
    let pos=-1;
    const c=vm.createContext({Utils:ctx,games:{currentGame:i=>[b,a][i]},wheel:{count:2,currentIndex:0,forceLayout(){},positionViewAtIndex:i=>pos=i},
        restoreGridSelection:true,restoreGameIdentity:call("gameIdentity",a),restoreFallbackIdentity:"",
        storedCollectionGameIndex:0,ListView:{Center:0}});
    vm.runInContext(extract("WheelView/WheelViewMenu.qml","restoreWheelSelection"),c);
    c.restoreWheelSelection();assert.equal(c.wheel.currentIndex,1);assert.equal(pos,1);assert.equal(c.restoreGridSelection,false);
});
test("2.1 beta07: sequenza completa screenshot, video, screenshot senza duplicati", () => {
    const plain=x=>JSON.parse(JSON.stringify(x));
    const game={assets:{screenshotList:["a.png","b.png","a.png","","c.png","d.png"],videoList:["","v.mp4","v2.mp4"],logo:"logo.png"}};
    const items=call("wheelMediaSequence",game,true);
    assert.deepEqual(plain(items),[
        {kind:"image",source:"a.png"},{kind:"video",source:"v.mp4"},
        {kind:"image",source:"b.png"},{kind:"image",source:"c.png"},{kind:"image",source:"d.png"}]);
    assert.deepEqual(plain(call("wheelMediaSequence",game,false)).map(x=>x.source),["a.png","b.png","c.png","d.png"]);
    assert.equal(call("nextWheelMediaIndex",items,4,[],true),0);
    assert.equal(call("nextWheelMediaIndex",items,0,[],false),2);
    assert.equal(call("nextWheelMediaIndex",items,0,[1,2],true),3);
    assert.equal(call("nextWheelMediaIndex",items,0,[1,2,3,4],true),0);
    assert.equal(call("nextWheelMediaIndex",items,0,[0,1,2,3,4],true),-1);
    assert.deepEqual(plain(call("wheelMediaSequence",{assets:{videoList:["v.mp4"]}},true)),[{kind:"video",source:"v.mp4"}]);
    assert.deepEqual(plain(call("wheelMediaSequence",{assets:{logo:"logo.png"}},true)),[]);
    assert.deepEqual(plain(call("wheelMediaSequence",{assets:{screenshotList:[],screenshots:["alt.png"]}},true)),[{kind:"image",source:"alt.png"}]);
    assert.equal(call("nextWheelMediaIndex",[],0,[],true),-1);
});
test("2.1 beta07: cambio media rimuove il poster, fine video e fallback", () => {
    const events=[];
    const timer=name=>({stop:()=>events.push(name+":stop"),restart:()=>events.push(name+":restart")});
    const c=vm.createContext({Utils:ctx,entries:[{kind:"image",source:"a.png"},{kind:"video",source:"v.mp4"},{kind:"image",source:"b.png"}],
        fallbackLogo:"logo.png",fallbackFailed:false,failedIndices:[],currentIndex:-1,pendingIndex:-1,
        currentKind:"",currentSource:"",hasMedia:false,switching:false,initialized:true,running:true,videoRequested:false,
        Image:{Ready:1,Error:2},still:{status:1},mediaFade:0,slideTimer:timer("slide"),settleTimer:timer("settle"),
        failureTimer:timer("failure"),resetTimer:timer("reset"),
        fadeIn:{...timer("fadeIn"),running:false},fadeOut:{...timer("fadeOut"),running:false}});
    for(const n of ["queueReset","resetSequence","showEntry","settleImage","reveal","scheduleSlide","advance","skipFailed"])
        vm.runInContext(extract("WheelView/WheelMediaSequence.qml",n),c);
    c.resetSequence();assert.equal(c.currentSource,"a.png");assert.equal(c.videoRequested,false);assert.equal(c.mediaFade,1);
    c.mediaFade=0;c.scheduleSlide();assert.equal(c.slideTimer.interval,1600);
    c.advance();assert.equal(c.pendingIndex,1);c.showEntry(c.pendingIndex);
    assert.equal(c.currentKind,"video");assert.equal(c.currentSource,"v.mp4");assert.equal(c.videoRequested,true);assert.equal(c.mediaFade,1);
    c.mediaFade=0;c.advance();c.showEntry(c.pendingIndex);
    assert.equal(c.currentSource,"b.png");assert.equal(c.videoRequested,false);
    c.scheduleSlide();assert.equal(c.slideTimer.interval,3000);
    c.mediaFade=0;c.advance();c.showEntry(c.pendingIndex);assert.equal(c.currentSource,"a.png");
    c.showEntry(1);c.skipFailed();assert.equal(c.currentSource,"b.png");assert.equal(c.videoRequested,false);
    c.showEntry(2);c.skipFailed();assert.equal(c.currentSource,"a.png");
    c.skipFailed();assert.equal(c.currentSource,"logo.png");assert.equal(c.currentIndex,-1);
    c.skipFailed();assert.equal(c.hasMedia,false);assert.equal(c.currentSource,"");
    c.running=false;c.queueReset();assert.equal(c.videoRequested,false);assert.equal(c.currentSource,"");
    c.resetSequence();assert.equal(c.currentSource,"a.png");
});
test("2.1 beta07: segnale di fine video soltanto per contenuto non in loop", () => {
    let count=0;
    const c=vm.createContext({wanted:true,retiring:false,loop:true,logEvent(){},logState(){},lastProgress:10,nextLogPosition:1000,playbackFinished:()=>count++});
    vm.runInContext(extract("Global/PreviewPlayer.qml","finish"),c);
    c.finish();assert.equal(count,0);
    c.loop=false;c.finish();assert.equal(count,1);
    c.wanted=false;c.finish();assert.equal(count,1);
    c.wanted=true;c.retiring=true;c.finish();assert.equal(count,1);
});
test("2.1 beta09: arco Wheel esponenziale, speculare e senza ritaglio", () => {
    for (const width of [250,400,600]) {
        let previous = -Infinity;
        for (let d=0; d<=6; d++) {
            const scale=call("wheelLogoScale",d);
            assert.ok(Math.abs(scale-Math.pow(.8,d))<1e-10);
            assert.equal(scale,call("wheelLogoScale",-d));
            const position=call("wheelLogoOffset",width,scale,call("wheelArcPosition",d),24,5,false);
            assert.equal(call("wheelLogoOffset",width,scale,call("wheelArcPosition",-d),24,5,true),-position);
            assert.ok(position>previous);
            previous=position;
            const logoWidth=(width-24)*scale;
            assert.ok(width/2+position+logoWidth/2<=width);
        }
    }
});
test("2.1 beta09: intervalli verticali progressivi, fino a 13 loghi", () => {
    const expected=[.85,.65,.48,.33,.23,.16];
    let last=0;
    for(let d=1;d<=6;d++){
        const position=call("wheelArcPosition",d);
        assert.ok(Math.abs((position-last)*5.8-expected[d-1])<1e-9);
        assert.equal(call("wheelArcPosition",-d),-position);
        const mid=call("wheelArcPosition",d-.5);
        assert.ok(mid>last&&mid<position);
        last=position;
    }
    assert.ok(last<.5);
    assert.ok(call("wheelArcPosition",8)>.5);
});
test("2.1 beta09: opacità prospettica e dissolvenza su entrambi i bordi", () => {
    for(const central of [.145,.173,.20]){
        let previous=2;
        for(let d=0;d<7;d+=.05){
            const pos=call("wheelArcPosition",d),h=central*call("wheelLogoScale",d);
            const opacity=call("wheelLogoOpacity",d,pos,h);
            assert.ok(opacity<=previous+1e-9);
            assert.equal(opacity,call("wheelLogoOpacity",-d,-pos,h));
            if(d===0) assert.equal(opacity,1);
            if(Math.abs(pos)+h/2>=.5) assert.equal(opacity,0);
            previous=opacity;
        }
        const outer=call("wheelLogoOpacity",6,call("wheelArcPosition",6),central*call("wheelLogoScale",6));
        assert.ok(outer<.04);
    }
});
test("2.1 beta08: cornice Wheel solo sul reale formato video, MediaView invariato", () => {
    const rect=(x,y,width,height)=>({x,y,width,height});
    const output={contentRect:rect(0,0,600,400),sourceRect:rect(0,0,0,0)};
    const c=vm.createContext({Qt:{rect},playerLoader:{item:{output}},ready:false,fitBoundsFromSource:true,width:600,height:400});
    vm.runInContext(extract("Global/PreviewPlayer.qml","videoBounds"),c);
    assert.deepEqual(c.videoBounds(),rect(0,0,0,0));
    c.ready=true;assert.deepEqual(c.videoBounds(),rect(0,0,0,0));
    output.sourceRect=rect(0,0,320,240);
    const fitted=c.videoBounds();
    assert.ok(Math.abs(fitted.x-100/3)<1e-8);
    assert.ok(Math.abs(fitted.width-1600/3)<1e-8);
    assert.equal(fitted.height,400);
    output.sourceRect=rect(0,0,1920,1080);
    assert.deepEqual(c.videoBounds(),rect(0,31.25,600,337.5));
    c.fitBoundsFromSource=false;
    assert.deepEqual(c.videoBounds(),output.contentRect);
});
test("2.1 beta10: migrazione video indipendente per Home, Grid e Wheel", () => {
    const mem={"Allow video thumbnails":"No","Play video thumbnail audio":"Yes","Hide logo when thumbnail video plays":"Yes","Wheel show game info":"No"};
    const c=vm.createContext({api:{memory:{has:k=>Object.prototype.hasOwnProperty.call(mem,k),get:k=>mem[k]}}});
    for(const name of ["preference","beta14ThemeColor","mousePointerPreference","beta13Preference","readSettings"])
        vm.runInContext(extract("theme.qml",name),c);
    const first=c.readSettings();
    assert.equal(first.HomeAllowThumbVideo,"No");assert.equal(first.GridAllowThumbVideo,"No");
    assert.equal(first.HomeThumbVideoAudio,"Yes");assert.equal(first.GridThumbVideoAudio,"Yes");
    assert.equal(first.WheelVideoPreviewAudio,"Yes");assert.equal(first.HomeHideLogo,"Yes");
    assert.equal(first.GridHideLogo,"Yes");assert.equal(first.WheelShowMedia,"Yes");
    assert.equal(first.WheelShowDescription,"Yes");assert.equal(first.WheelShowInfo,undefined);
    mem["Home allow video thumbnails"]="Yes";mem["Grid play video thumbnail audio"]="No";
    mem["Wheel video preview audio"]="No";mem["Wheel show description"]="No";
    const next=c.readSettings();
    assert.equal(next.HomeAllowThumbVideo,"Yes");assert.equal(next.GridAllowThumbVideo,"No");
    assert.equal(next.HomeThumbVideoAudio,"Yes");assert.equal(next.GridThumbVideoAudio,"No");
    assert.equal(next.WheelVideoPreviewAudio,"No");assert.equal(next.WheelShowDescription,"No");
});
test("2.1 beta10: background Canvas carica, libera e non ricarica lo stesso URL", () => {
    const events=[];
    const c=vm.createContext({available:false,source:"a.png",loadedUrl:"",showScanlines:false,scanlinesRequested:false,scanlineUrl:"scanlines.png",
        loadImage:u=>events.push(["load",u]),unloadImage:u=>events.push(["unload",u]),requestPaint:()=>events.push(["paint"])});
    vm.runInContext(extract("WheelView/WheelBackground.qml","syncSource"),c);
    c.syncSource();assert.deepEqual(events,[]);
    c.available=true;c.syncSource();assert.deepEqual(events,[["load","a.png"],["paint"]]);
    c.source="b.png";c.syncSource();assert.equal(c.loadedUrl,"b.png");
    assert.deepEqual(events.slice(-3),[["unload","a.png"],["load","b.png"],["paint"]]);
    c.syncSource();assert.deepEqual(events.slice(-1),[["paint"]]);
    c.source="";c.syncSource();assert.equal(c.loadedUrl,"");
    assert.deepEqual(events.slice(-2),[["unload","b.png"],["paint"]]);
});
test("2.1 beta10: opacità del focus distinta, arco verticale al centro", () => {
    assert.equal(call("wheelLogoOpacity",0,0,.17),1);
    assert.equal(call("wheelLogoOpacity",1,call("wheelArcPosition",1),.17*.8),.4);
    assert.equal(call("wheelLogoOpacity",2,call("wheelArcPosition",2),.17*.64),.25);
    const offset=d=>call("wheelLogoOffset",400,call("wheelLogoScale",d),call("wheelArcPosition",d),24,5,false);
    assert.ok(offset(.1)-offset(0)<(offset(1)-offset(0))*.05);
    assert.ok(offset(5)-offset(4)>offset(1)-offset(0));
});
test("2.1 beta10: background disegna soltanto immagine corrente pronta e maschera entrambi gli assi", () => {
    const draw=[],ready=new Set();
    const ctx={reset(){},clearRect(){draw.push("clear");},drawImage:(...a)=>draw.push(a),
        createLinearGradient:(...a)=>({addColorStop(){}}),fillRect(){draw.push(this.globalCompositeOperation);}};
    const dimensions={source:"a.png",status:1,sourceSize:{width:400,height:200}};
    const c=vm.createContext({width:600,height:400,loadedUrl:"a.png",source:"a.png",dimensions,
        Image:{Ready:1},showScanlines:false,feather:.18,imageOpacity:.15,scanlineOpacity:.2,isImageLoaded:u=>ready.has(u)});
    vm.runInContext(extract("WheelView/WheelBackground.qml","paintFrame"),c);
    c.paintFrame(ctx);assert.deepEqual(draw,["clear"]);
    ready.add("a.png");draw.length=0;c.paintFrame(ctx);
    assert.deepEqual(draw,["clear",["a.png",-100,0,800,400],"destination-in","destination-in"]);
    c.source="b.png";draw.length=0;c.paintFrame(ctx);assert.deepEqual(draw,["clear"]);
    c.loadedUrl="b.png";ready.add("b.png");draw.length=0;c.paintFrame(ctx);
    assert.deepEqual(draw,["clear"]);
    dimensions.source="b.png";draw.length=0;c.paintFrame(ctx);
    assert.equal(draw[1][0],"b.png");
    c.source="";draw.length=0;c.paintFrame(ctx);assert.deepEqual(draw,["clear"]);
});
test("2.1 beta12: sfondo Wheel disegna soltanto artwork e maschera", () => {
    const drawn=[],ready=new Set(["a.png"]);
    const ctx={reset(){},clearRect(){},drawImage(...a){drawn.push([this.globalAlpha,...a]);},
        createLinearGradient:()=>({addColorStop(){}}),fillRect(){drawn.push([this.globalAlpha,this.globalCompositeOperation]);}};
    const c=vm.createContext({width:600,height:400,loadedUrl:"a.png",source:"a.png",dimensions:{source:"a.png",status:1,sourceSize:{width:400,height:200}},
        Image:{Ready:1},feather:.18,imageOpacity:.15,isImageLoaded:u=>ready.has(u)});
    vm.runInContext(extract("WheelView/WheelBackground.qml","paintFrame"),c);
    c.paintFrame(ctx);
    assert.deepEqual(drawn,[[.15,"a.png",-100,0,800,400],[1,"destination-in"],[1,"destination-in"]]);
    c.source="";drawn.length=0;c.paintFrame(ctx);assert.equal(drawn.length,0);
});
test("2.1 beta12: ingresso Home seleziona e mette a fuoco il gioco, non la riga", () => {
    let events=[];
    const collectionList={count:5,currentIndex:-1,savedIndex:0,forceActiveFocus(){events.push(this.currentIndex);}};
    const c=vm.createContext({root:{enabled:true},collectionList});
    vm.runInContext(extract("Global/HorizontalCollection.qml","focusCurrentGame"),c);
    assert.equal(c.focusCurrentGame(),true);assert.deepEqual(events,[0]);
    collectionList.currentIndex=3;assert.equal(c.focusCurrentGame(),true);assert.deepEqual(events,[0,3]);
    collectionList.currentIndex=-1;collectionList.savedIndex=9;assert.equal(c.focusCurrentGame(),true);assert.deepEqual(events,[0,3,4]);
    c.root.enabled=false;assert.equal(c.focusCurrentGame(),false);
    c.root.enabled=true;collectionList.count=0;assert.equal(c.focusCurrentGame(),false);
    assert.deepEqual(events,[0,3,4]);
});
test("2.1 beta12: ingresso Home salta le righe non disponibili e passa focus alla riga valida", () => {
    const events=[];
    const rows=[{enabled:false},{enabled:true,focusCurrentGame(){events.push("row1");return true;}},{enabled:true,focusCurrentGame(){events.push("row2");return true;}}];
    const mainList={currentIndex:0,currentItem:rows[0],moveEnabled(){this.currentIndex=1;this.currentItem=rows[1];return true;}};
    const c=vm.createContext({mainList,mainModel:{count:rows.length,get:i=>rows[i]},restoreLaunchedHomeGame(){},focusPlatformBar(){events.push("bar");},
        positionRestoredHomeGame(){events.push("align");},homeRestore:{restart(){events.push("align scheduled");}}});
    for (const n of ["focusSelectedRow","activateContent"]) vm.runInContext(extract("ShowcaseView/ShowcaseViewMenu.qml",n),c);
    c.activateContent();assert.deepEqual(events,["row1","align","align scheduled"]);
    mainList.currentIndex=2;mainList.currentItem=null;
    assert.equal(c.focusSelectedRow(),true);assert.equal(events.at(-1),"row2");
    c.activateContent();assert.equal(events.at(-2),"row2");
    rows[2].enabled=false;assert.equal(c.focusSelectedRow(),false);
    mainList.currentItem=rows[2];mainList.moveEnabled=()=>false;c.activateContent();assert.equal(events.at(-1),"bar");
});
test("2.1 beta11: livelli prospettici approvati, separati dal fade", () => {
    for(const [distance,opacity] of [[0,1],[1,.4],[2,.25],[3,.15],[4,.09],[5,.05],[6,.02],[7,0]]){
        assert.ok(Math.abs(call("wheelLogoOpacity",distance,0,0)-opacity)<1e-10);
        assert.ok(Math.abs(call("wheelLogoOpacity",-distance,0,0)-opacity)<1e-10);
    }
});
test("2.1 beta13: tutte le chiavi attive respingono valori deprecati o invalidi", () => {
    const mem={}; let writes=0;
    const c=vm.createContext({api:{memory:{has:k=>Object.hasOwn(mem,k),get:k=>mem[k],set(){writes++;}}}});
    for(const name of ["preference","beta14ThemeColor","mousePointerPreference","beta13Preference","readSettings"])
        vm.runInContext(extract("theme.qml",name),c);
    const keys=[...extract("theme.qml","readSettings").matchAll(/beta13Preference\("([^"]+)"\)/g)].map(m=>m[1]).concat("Debug mode");
    assert.equal(keys.length,65);
    const defaults=Object.fromEntries(keys.map(k=>[k,c.beta13Preference(k)]));
    for(const k of keys) {
        for(const invalid of ["obsolete-value",null,undefined,""]) {
            mem[k]=invalid;
            assert.equal(c.beta13Preference(k),defaults[k],k+" invalid "+invalid);
            delete mem[k];
        }
    }
    Object.assign(mem,{"Number of games showcased":"31","Collection 1":"None","Allow video thumbnails":"No",
        "Play video thumbnail audio":"Yes","Hide logo when thumbnail video plays":"Yes","Wheel on game select":"Show details",
        "Number of columns":"99","Game View":"invalid","Tall - Ratio":"0.70","Wide - Ratio":"0.7"});
    const v=c.readSettings();
    assert.equal(v.GridColumns,"4");assert.equal(v.PlatformView,"Grid");
    assert.equal(v.ShowcaseCollection1_Enabled,"No");assert.equal(v.ShowcaseCollection1_Count,"31");
    assert.equal(v.HomeAllowThumbVideo,"No");assert.equal(v.GridAllowThumbVideo,"No");
    assert.equal(v.WheelVideoPreviewAudio,"Yes");assert.equal(v.WheelGameAction,undefined);
    assert.equal(v.TallRatio,"0.7");assert.equal(v.WideRatio,"0.70");
    assert.equal(c.beta13Preference("Wheel on game select"),undefined);
    assert.equal(writes,0);
});
test("2.1 beta13: campioni Box Art unici e ratio mediano stabile", () => {
    const rows=Array.from({length:100},(_,i)=>({assets:{boxFront:"file"+i+".png"}}));
    const collection={games:{count:rows.length,get:i=>rows[i]}};
    const sampled=Array.from(call("boxArtProbeSources",collection));
    assert.equal(sampled.length,9);assert.equal(new Set(sampled).size,9);
    assert.equal(sampled[0],"file0.png");assert.ok(sampled.some(s=>Number(s.match(/\d+/)[0])>80));
    assert.deepEqual(Array.from(call("boxArtProbeSources",null)),[]);
    assert.equal(call("boxArtCellRatio",[0.72,0.70,0.68,1.5,1.6]),0.72);
    assert.equal(call("boxArtCellRatio",[1.4,1.5,1.6,0.68,0.7]),1.4);
    assert.equal(call("boxArtCellRatio",[NaN,0,-1]),1.5);
    assert.equal(call("boxArtCellRatio",[3]),1.65);assert.equal(call("boxArtCellRatio",[0.3]),0.65);
});
test("2.1 beta13: geometria pubblicata soltanto dopo esito di tutti i campioni", () => {
    const collection={name:"SNES"},next={name:"Vector"};
    const Image={Ready:1,Loading:2,Error:3,Null:0};
    const probes=[{status:Image.Ready,paintedWidth:100,paintedHeight:65},
        {status:Image.Loading,paintedWidth:100,paintedHeight:100}];
    const c=vm.createContext({initialized:true,building:false,ready:false,samplingEnabled:true,probes,
        Image,Utils:ctx,collection,committedCollection:null,ratio:1.5});
    vm.runInContext(extract("GridView/GridSpacer.qml","finishIfReady"),c);
    c.finishIfReady();assert.equal(c.ready,false);assert.equal(c.ratio,1.5);
    probes[1].status=Image.Error;c.finishIfReady();
    assert.equal(c.ready,true);assert.equal(c.ratio,.65);assert.equal(c.committedCollection,collection);
    probes[0].paintedHeight=150;c.finishIfReady();assert.equal(c.ratio,.65);
    c.collection=next;c.committedCollection=null;c.ready=false;c.probes=[{status:Image.Ready,paintedWidth:60,paintedHeight:90}];
    c.finishIfReady();assert.equal(c.ready,true);assert.equal(c.ratio,1.5);assert.equal(c.committedCollection,next);
});
test("2.1 beta13: indicatore proporzionale e contrasto automatico", () => {
    const c=vm.createContext({vpx:n=>n});
    for(const name of ["accentLuminance","badgeDiameter"])
        vm.runInContext(extract("Global/ThumbnailFavorite.qml",name),c);
    assert.equal(c.badgeDiameter(120,180),20);
    assert.ok(Math.abs(c.badgeDiameter(200,300)-28)<.001);
    assert.equal(c.badgeDiameter(320,480),44);
    assert.equal(c.badgeDiameter(0,100),0);
    assert.ok(c.accentLuminance({r:0.19,g:0.20,b:0.23})<.179);
    assert.ok(c.accentLuminance({r:0.898,g:0.51,b:0})>.179);
});
test("2.1 beta13: descrizione riparte solo se il testo eccede la finestra", () => {
    let events=[];
    const c=vm.createContext({scrollCycle:{stop(){events.push("stop");},start(){events.push("start");}},
        running:true,height:200,distance:0,offset:50});
    vm.runInContext(extract("WheelView/WheelDescription.qml","resetScroll"),c);
    c.resetScroll();assert.equal(c.offset,0);assert.deepEqual(events,["stop"]);
    events=[];c.distance=90;c.resetScroll();assert.deepEqual(events,["stop","start"]);
    events=[];c.running=false;c.offset=20;c.resetScroll();assert.equal(c.offset,0);assert.deepEqual(events,["stop"]);
});
test("2.1 beta14: bordi proporzionali, velocità e area della guida", () => {
    const c=vm.createContext({});
    vm.runInContext(extract("Global/EdgeAutoScroll.qml","zoneAt"),c);
    const zone=(x,y)=>c.zoneAt(x,y,100,200,600,900,1000);
    assert.equal(zone(100,199).direction,0);
    assert.equal(zone(99,200).direction,0);
    assert.equal(zone(700,900).direction,0);
    assert.equal(zone(300,200).direction,-1);
    assert.equal(zone(300,200).speed,1);
    assert.equal(zone(300,304).direction,-1);
    assert.ok(zone(300,304).speed < .26);
    assert.equal(zone(300,305).direction,0);
    assert.equal(zone(300,500).direction,0);
    assert.equal(zone(300,795).direction,1);
    assert.equal(zone(300,795).speed,.25);
    assert.ok(Math.abs(zone(300,847.5).speed-.625)<1e-8);
    assert.equal(zone(300,900).speed,1);
    assert.equal(zone(300,999).speed,1);
    assert.equal(zone(300,1000).direction,0);
});
test("2.1 beta14: sosta, ripetizione continua, cambio lato e arresto", () => {
    let moves=[], dwellStarts=0, repeatStops=0, exhausted=false;
    const c=vm.createContext({direction:0,speed:0,stepElapsed:0,lastTickTime:0,navigationRepeatPeriod:150,permitted:true,helpTop:900,
        coordinateRoot:{height:1000},
        owner:{edgeScrollViewport:{width:300,height:700,mapToItem:()=>({x:300,y:200})},
            edgeScrollStep(d){moves.push(d);return !exhausted;}},
        dwell:{stop(){},start(){dwellStarts++;}},repeatStep:{stop(){repeatStops++;}}});
    for(const name of ["zoneAt","cancel","updatePosition","advance","periodForSpeed","repeatTick"])
        vm.runInContext(extract("Global/EdgeAutoScroll.qml",name),c);
    assert.equal(c.updatePosition(400,801),true);
    assert.equal(c.direction,1);assert.equal(dwellStarts,1);assert.equal(moves.length,0);
    c.updatePosition(400,950);assert.equal(dwellStarts,1);assert.equal(c.speed,1);
    assert.equal(c.advance(),true);assert.deepEqual(moves,[1]);
    c.repeatTick(50);c.repeatTick(50);assert.equal(moves.length,1);
    c.repeatTick(50);assert.deepEqual(moves,[1,1]);
    c.updatePosition(400,795);assert.equal(c.speed,.25);assert.equal(dwellStarts,1);
    for(let i=0;i<11;i++)c.repeatTick(50);
    assert.equal(moves.length,2);
    c.repeatTick(50);assert.equal(moves.length,3);
    c.updatePosition(400,200);assert.equal(dwellStarts,2);assert.equal(c.direction,-1);
    c.advance();assert.equal(moves.at(-1),-1);
    c.updatePosition(400,500);assert.equal(c.direction,0);
    c.repeatTick(50);assert.equal(moves.length,4);
    c.updatePosition(400,950);exhausted=true;c.advance();assert.equal(c.direction,0);
    exhausted=false;c.updatePosition(400,950);c.permitted=false;c.repeatTick(50);
    assert.equal(c.direction,0);assert.equal(c.speed,0);assert.ok(repeatStops>0);
    assert.equal(c.updatePosition(400,950),false);
});
test("2.1 beta14: adattatori rispettano i limiti e il focus", () => {
    const grid=vm.createContext({edgeScrollAllowed:true,gamegrid:{forceActiveFocus(){this.focused=true;}},
        moveGridVertically(d,r,s){assert.equal(d,1);assert.equal(r,true);assert.equal(s,true);return true;}});
    vm.runInContext(extract("GridView/GridViewMenu.qml","edgeScrollStep"),grid);
    assert.equal(grid.edgeScrollStep(1),true);assert.equal(grid.gamegrid.focused,true);
    grid.edgeScrollAllowed=false;assert.equal(grid.edgeScrollStep(1),false);
    const list=vm.createContext({edgeScrollAllowed:true,gameLocked:true,
        softwarelist:{count:3,currentIndex:1,forceActiveFocus(){this.focused=true;}}});
    vm.runInContext(extract("VerticalList/SoftwareListMenu.qml","edgeScrollStep"),list);
    assert.equal(list.edgeScrollStep(1),true);assert.equal(list.softwarelist.currentIndex,2);
    assert.equal(list.gameLocked,false);assert.equal(list.softwarelist.focused,true);
    assert.equal(list.edgeScrollStep(1),false);assert.equal(list.edgeScrollStep(-1),true);
    const wheel=vm.createContext({edgeScrollAllowed:true,wheel:{count:3,currentIndex:0},
        pointGame(i){wheel.wheel.currentIndex=i;}});
    vm.runInContext(extract("WheelView/WheelViewMenu.qml","edgeScrollStep"),wheel);
    assert.equal(wheel.edgeScrollStep(-1),false);assert.equal(wheel.edgeScrollStep(1),true);
    assert.equal(wheel.wheel.currentIndex,1);wheel.edgeScrollAllowed=false;
    assert.equal(wheel.edgeScrollStep(1),false);
});
test("2.1 beta15: cadenza verticale misurata e curva fino al bordo", () => {
    const c=vm.createContext({navigationRepeatPeriod:65,lastRepeatTime:0,lastRepeatDirection:0,repeatSamples:[]});
    for(const n of ["observeNavigationRepeat","periodForSpeed"])
        vm.runInContext(extract("Global/EdgeAutoScroll.qml",n),c);
    assert.ok(Math.abs(c.periodForSpeed(.25,65)-600)<1e-8);
    assert.ok(Math.abs(c.periodForSpeed(1,65)-65)<1e-8);
    assert.ok(c.periodForSpeed(.625,65)>65);
    c.observeNavigationRepeat(1,false,1000);
    for(const t of [1400,1450,1500,1550,1600])c.observeNavigationRepeat(1,true,t);
    assert.equal(c.navigationRepeatPeriod,50);
    c.observeNavigationRepeat(-1,false,2000);
    for(const t of [2500,2580,2660,2740,2820])c.observeNavigationRepeat(-1,true,t);
    assert.equal(c.navigationRepeatPeriod,80);
    c.observeNavigationRepeat(-1,true,5000);
    assert.equal(c.navigationRepeatPeriod,80);
    assert.ok(Math.abs(c.periodForSpeed(1,c.navigationRepeatPeriod)-80)<1e-8);
    assert.ok(c.periodForSpeed(.925,80)<100);
});
test("List Full: avvio diretto del gioco esatto senza azioni laterali", () => {
    const games=[{title:"A"},{title:"B"},{title:"C"}];
    const launched=[],sounds=[];
    const c=vm.createContext({fullList:true,gameLocked:false,storedCollectionGameIndex:-1,currentGame:null,
        game:games[0],softwarelist:{count:3,currentIndex:0,forceActiveFocus(){this.focused=true;}},
        verticalGames:{currentGame:i=>games[i]},sfxAccept:{play(){sounds.push("accept");}},
        launchGame(g){launched.push(g);},focusActions(){throw new Error("panel not available");}});
    vm.runInContext(extract("VerticalList/SoftwareListMenu.qml","selectListGame"),c);
    vm.runInContext(extract("VerticalList/SoftwareListMenu.qml","pointGame"),c);
    c.pointGame(1);assert.equal(c.softwarelist.currentIndex,1);assert.equal(launched.length,0);
    c.selectListGame(1,false);assert.equal(launched[0],games[1]);assert.equal(c.storedCollectionGameIndex,1);
    c.selectListGame(2,true);assert.equal(launched[1],games[2]);assert.equal(c.currentGame,games[2]);
    assert.equal(c.gameLocked,false);assert.deepEqual(sounds,["accept","accept"]);
    c.selectListGame(-1,true);c.selectListGame(3,false);assert.equal(launched.length,2);
});
test("List Full: guida coerente e azioni non raggiungibili", () => {
    const help=(i)=>({count:i+1,name:"Select",get(){return {name:this.name};},setProperty(index,k,v){assert.equal(index,i);assert.equal(k,"name");this.name=v;}});
    let launches=0;
    const c=vm.createContext({fullList:true,root:{activeFocus:true},galleryOpen:false,letterPickerOpen:false,
        softwarelist:{activeFocus:true},letterHelp:help(3),listHelp:help(3),panelHelp:help(1),
        sortByIndex:0,currentHelpbarModel:null,game:{},panelActions:null,panelMedia:null,
        gameMedia:[],launchGame(){launches++;}});
    for (const n of ["refreshHelp","focusActions","activateAction","pointAction","showMedia"])
        vm.runInContext(extract("VerticalList/SoftwareListMenu.qml",n),c);
    c.refreshHelp();assert.equal(c.letterHelp.name,"Launch");assert.equal(c.listHelp.name,"Launch");
    assert.equal(c.currentHelpbarModel,c.letterHelp);
    c.sortByIndex=1;c.refreshHelp();assert.equal(c.currentHelpbarModel,c.listHelp);
    c.focusActions();c.activateAction();c.pointAction(0);c.showMedia(0);assert.equal(launches,0);
    c.fullList=false;c.refreshHelp();assert.equal(c.letterHelp.name,"Select");assert.equal(c.listHelp.name,"Select");
    c.softwarelist.activeFocus=false;c.panelActions={activeFocus:true};
    for (const [index,label] of [[0,"Launch"],[1,"Toggle favorite"],[2,"Back"]]) {
        c.actionIndex=index;c.refreshHelp();
        assert.equal(c.panelHelp.name,label);assert.equal(c.currentHelpbarModel,c.panelHelp);
    }
    c.panelActions.activeFocus=false;c.panelMedia={activeFocus:true};c.refreshHelp();assert.equal(c.panelHelp.name,"Select");
    c.panelMedia.activeFocus=false;c.currentHelpbarModel="filterHelp";c.refreshHelp();assert.equal(c.currentHelpbarModel,"filterHelp");
    c.letterPickerOpen=true;c.softwarelist.activeFocus=true;c.currentHelpbarModel="alphabet";c.refreshHelp();
    assert.equal(c.currentHelpbarModel,"alphabet");
});
test("Help: Home e Grid risolvono Launch indipendentemente", () => {
    const help=(i)=>({count:i+1,name:"View details",get(){return {name:this.name};},setProperty(index,k,v){assert.equal(index,i);assert.equal(k,"name");this.name=v;}});
    const h=vm.createContext({acceptHelpLabel:"Launch",gridviewHelpModel:help(2),currentHelpbarModel:null});
    vm.runInContext(extract("ShowcaseView/ShowcaseViewMenu.qml","refreshHomeHelp"),h);
    h.refreshHomeHelp();assert.equal(h.gridviewHelpModel.name,"Launch");assert.equal(h.currentHelpbarModel,h.gridviewHelpModel);
    const g=vm.createContext({acceptHelpLabel:"View details",gridviewHelpModel:help(3),titlegridviewHelpModel:help(3),sortByIndex:0,currentHelpbarModel:null});
    vm.runInContext(extract("GridView/GridViewMenu.qml","refreshGridHelp"),g);
    g.refreshGridHelp();assert.equal(g.currentHelpbarModel,g.titlegridviewHelpModel);assert.equal(g.gridviewHelpModel.name,"View details");
    g.acceptHelpLabel="Launch";g.sortByIndex=1;g.refreshGridHelp();assert.equal(g.currentHelpbarModel,g.gridviewHelpModel);
    assert.equal(g.gridviewHelpModel.name,"Launch");assert.equal(g.titlegridviewHelpModel.name,"Launch");
    h.acceptHelpLabel="View details";h.refreshHomeHelp();assert.equal(h.gridviewHelpModel.name,"View details");assert.equal(g.gridviewHelpModel.name,"Launch");
});
test("List: allineamento indipendente da larghezza e preferiti", () => {
    const source=read("VerticalList/SoftwareListMenu.qml");
    const expression=source.match(/readonly property int titleAlignment: ([^\n]+\n[^\n]+)/)[1];
    const c=vm.createContext({settings:{},Text:{AlignLeft:1,AlignHCenter:4,AlignRight:2}});
    for (const width of ["20%","30%","40%","50%","Full"]) {
        c.settings.ListWidth=width;
        for (const [value,result] of [["Left",1],["Center",4],["Right",2],["Invalid",1]]) {
            c.settings.ListTitleAlignment=value;
            assert.equal(vm.runInContext(expression,c),result);
        }
    }
    assert(source.includes("horizontalAlignment: root.titleAlignment"));
    assert(source.includes("x: row.sidePadding + (row.leftAligned ? row.heartLane : 0)"));
    assert(source.includes("width: Math.max(0, row.width - 2 * row.sidePadding - row.reservedHeartWidth)"));
});
test("List: colonne fisse Left/Right, cuore inline e gruppo centrato", () => {
    const source=read("VerticalList/SoftwareListMenu.qml");
    const reserved=source.match(/readonly property real reservedHeartWidth: ([^\n]+)/)[1];
    const labelX=source.match(/x: row.sidePadding \+ \(row.leftAligned[^\n]+/)[0].slice(3);
    const labelWidth=source.match(/width: Math.max\(0, row.width - 2 \* row.sidePadding - row.reservedHeartWidth\)/)[0].slice(7);
    const heartX=source.match(/x: row.leftAligned \? row.sidePadding :[\s\S]*?row.width - row.sidePadding - width/)[0].slice(3);
    for(const width of [180,240,600,1200]) for(const alignment of ["Left","Right","Center"]) {
        for(const contentWidth of [15,100,1000]) for(const isFavorite of [false,true]) {
            const row={width,sidePadding:15,heartSize:17,heartGap:5,heartLane:22,
                leftAligned:alignment==="Left",centered:alignment==="Center",isFavorite};
            const c=vm.createContext({...row,row,width:row.heartSize});
            row.reservedHeartWidth=vm.runInContext(reserved,c);
            const rowTitle={x:vm.runInContext(labelX,c),width:vm.runInContext(labelWidth,c),contentWidth};
            c.rowTitle=rowTitle;
            const x=vm.runInContext(heartX,c);
            const painted=Math.min(rowTitle.width,contentWidth);
            const start=alignment==="Left"?rowTitle.x:alignment==="Right"?rowTitle.x+rowTitle.width-painted:rowTitle.x+(rowTitle.width-painted)/2;
            if(alignment==="Left") {
                assert.equal(x,15);assert.equal(start,37);assert.equal(start-(x+17),5);
            } else if(alignment==="Right") {
                assert.equal(x,width-15-17);assert.equal(start+painted,x-5);
            } else {
                if(isFavorite) {
                    assert.equal(x,start+painted+5);
                    assert.ok(Math.abs((start+x+17)/2-width/2)<1e-8);
                } else {
                    assert.equal(row.reservedHeartWidth,0);
                    assert.ok(Math.abs(start+painted/2-width/2)<1e-8);
                }
            }
            assert.ok(start>=15);assert.ok(start+painted<=width-15);
            if(isFavorite) assert.ok(x>=15&&x+17<=width-15);
        }
    }
});
test("Game Details: guida contestuale, galleria indipendente e nessuna scorciatoia preferiti", () => {
    const source=read("GameDetails/GameView.qml");
    const expression=source.match(/readonly property string acceptHelpLabel: ([\s\S]*?)\n\n/)[1];
    const help={count:2,name:"Launch",get(){return {name:this.name};},
        setProperty(i,k,v){assert.equal(i,1);assert.equal(k,"name");this.name=v;}};
    const c=vm.createContext({root:{activeFocus:true},content:{activeFocus:true,currentIndex:0},
        menu:{activeFocus:true,currentIndex:0},galleryOpen:false,gameviewHelpModel:help,
        currentHelpbarModel:null,acceptHelpLabel:""});
    vm.runInContext(extract("GameDetails/GameView.qml","refreshHelp"),c);
    function check(section,action,label) {
        c.content.currentIndex=section;c.menu.currentIndex=action;
        c.acceptHelpLabel=vm.runInContext(expression,c);
        assert.equal(c.acceptHelpLabel,label);
        c.refreshHelp();assert.equal(help.name,label);assert.equal(c.currentHelpbarModel,help);
    }
    check(0,0,"Launch");check(0,1,"Toggle favorite");check(0,2,"Back");
    check(1,0,"Select");check(2,0,"View details");check(3,0,"View details");
    c.galleryOpen=true;c.currentHelpbarModel="gallery";c.acceptHelpLabel="Launch";c.refreshHelp();
    assert.equal(c.currentHelpbarModel,"gallery");assert.equal(help.name,"View details");
    c.galleryOpen=false;c.refreshHelp();assert.equal(help.name,"Launch");
    c.root.activeFocus=false;c.currentHelpbarModel="platform";c.refreshHelp();
    assert.equal(c.currentHelpbarModel,"platform");
    c.root.activeFocus=true;c.content.activeFocus=false;
    assert.equal(vm.runInContext(expression,c),"");
    assert(!source.includes("api.keys.isFilters"));
    assert(!source.includes('button: "filters"'));
    assert(source.includes("game.favorite = !game.favorite"));
    assert(source.includes("onAcceptHelpLabelChanged: refreshHelp()"));
    assert(source.includes("refreshHelp();\n    }\n\n    onGameChanged:"));
});
test("Home: sosta del mouse sui bordi reali, navigazione e raccolte disabilitate", () => {
    const rows=[false,true,false,true,true].map(enabled=>({enabled}));
    const mainList={activeFocus:false,currentIndex:1,count:rows.length};
    let entered=0,focused=[];
    const c=vm.createContext({mainList,root:{},edgeScrollAllowed:true,restoreHomeSelection:false,
        mainModel:{get:i=>rows[i]},
        activateContent(){entered++;mainList.activeFocus=true;c.restoreHomeSelection=false;},
        focusSelectedRow(){focused.push(mainList.currentIndex);return rows[mainList.currentIndex].enabled;}});
    for(const n of ["moveEnabled","edgeScrollStep"])
        vm.runInContext(extract("ShowcaseView/ShowcaseViewMenu.qml",n),c);
    mainList.moveEnabled=direction=>{
        c.currentIndex=mainList.currentIndex;c.count=mainList.count;
        const moved=c.moveEnabled(direction);mainList.currentIndex=c.currentIndex;return moved;
    };
    assert.equal(c.edgeScrollStep(1),true);assert.equal(entered,1);assert.equal(mainList.currentIndex,1);
    assert.equal(c.edgeScrollStep(1),true);assert.equal(mainList.currentIndex,3);
    assert.equal(c.edgeScrollStep(1),true);assert.equal(mainList.currentIndex,4);
    assert.equal(c.edgeScrollStep(1),false);
    assert.equal(c.edgeScrollStep(-1),true);assert.equal(mainList.currentIndex,3);
    assert.equal(c.edgeScrollStep(-1),true);assert.equal(mainList.currentIndex,1);
    assert.equal(c.edgeScrollStep(-1),false);
    assert.deepEqual(focused,[3,4,3,1]);
    c.restoreHomeSelection=true;
    assert.equal(c.edgeScrollStep(1),true);assert.equal(entered,2);
    c.edgeScrollAllowed=false;
    assert.equal(c.edgeScrollStep(1),false);assert.equal(c.edgeScrollStep(-1),false);

    let top=200;
    const z=vm.createContext({permitted:true,direction:0,speed:0,helpTop:900,
        coordinateRoot:{height:1000},
        owner:{edgeScrollViewport:{width:1000,height:800,mapToItem:()=>({x:0,y:top})}},
        cancel(){z.direction=0;z.speed=0;},dwell:{start(){}}});
    for(const n of ["zoneAt","updatePosition"])
        vm.runInContext(extract("Global/EdgeAutoScroll.qml",n),z);
    for(top of [90,150,240,320]) {
        z.owner.edgeScrollViewport.height=1000-top;
        assert.equal(z.updatePosition(600,top-1),false);
        assert.equal(z.updatePosition(600,top),true);assert.equal(z.direction,-1);assert.equal(z.speed,1);
        assert.equal(z.updatePosition(600,top+20),true);assert.equal(z.direction,-1);
        assert.equal(z.updatePosition(600,(top+900)/2),false);
        assert.equal(z.updatePosition(600,950),true);assert.equal(z.direction,1);assert.equal(z.speed,1);
    }
});
console.log("Gruppi di test superati:",n);
