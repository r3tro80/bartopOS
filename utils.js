// gameOS theme
// Copyright (C) 2018-2020 Seth Powell 
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see <http://www.gnu.org/licenses/>.

// Funzioni condivise di supporto
// Normalizza il nome della piattaforma per la scelta del logo
// Compatibilità con i nomi LaunchBox
function processPlatformName(platform) {
  switch (platform) {
    case "panasonic 3do":
      return "3do";
      break;
    case "3do interactive multiplayer":
      return "3do";
      break;
    case "amstrad cpc":
      return "amstradcpc";
      break;
    case "apple ii":
      return "apple2";
      break;
    case "atari 800":
      return "atari800";
      break;
    case "atari 2600":
      return "atari2600";
      break;
    case "atari 5200":
      return "atari5200";
      break;
    case "atari 7800":
      return "atari7800";
      break;
    case "atari jaguar":
      return "atarijaguar";
      break;
    case "atari jaguar cd":
      return "atarijaguarcd";
      break;
    case "atari lynx":
      return "atarilynx";
      break;
    case "atari st":
      return "atarist";
      break;
    case "commodore 64":
      return "c64";
      break;
    case "tandy trs-80":
      return "coco";
      break;
    case "commodore amiga":
      return "amiga";
      break;
    case "sega dreamcast":
      return "dreamcast";
      break;
    case "final burn alpha":
      return "fba";
      break;
    case "sega game gear":
      return "gamegear";
      break;
    case "nintendo game boy":
      return "gb";
      break;
    case "nintendo game boy advance":
      return "gba";
      break;
    case "nintendo game boy color":
      return "gbc";
      break;
    case "nintendo gamecube":
      return "gc";
      break;
    case "sega genesis":
      return "genesis";
      break;
    case "mattel intellivision":
      return "intellivision";
      break;
    case "sammy atomiswave":
      return "atomiswave";
      break;
    case "sega master system":
      return "mastersystem";
      break;
    case "sega mega drive":
      return "megadrive";
      break;
    case "sega genesis":
      return "genesis";
      break;
    case "microsoft msx":
      return "msx";
      break;
    case "nintendo 64":
      return "n64";
      break;
    case "nintendo ds":
      return "nds";
      break;
    case "snk neo geo aes":
      return "neogeo";
      break;
    case "snk neo geo mvs":
      return "neogeo";
      break;
    case "snk neo geo cd":
      return "neogeocd";
      break;
    case "nintendo 64":
      return "segacd";
      break;
    case "nintendo entertainment system":
      return "nes";
      break;
    case "snk neo geo pocket":
      return "ngp";
      break;
    case "snk neo geo pocket color":
      return "ngpc";
      break;
    case "sega cd":
      return "segacd";
      break;
    case "nec turbografx-16":
      return "turbografx16";
      break;
    case "sony psp":
      return "psp";
      break;
    case "sony playstation":
      return "psx";
      break;
    case "sony playstation 2":
      return "ps2";
      break;
    case "sony playstation 3":
      return "ps3";
      break;
    case "sony playstation vita":
      return "vita";
      break;
    case "sega saturn":
      return "saturn";
      break;
    case "sega 32x":
      return "sega32x";
      break;
    case "super nintendo entertainment system":
      return "snes";
      break;
    case "sega cd":
      return "segacd";
      break;
    case "nintendo wii":
      return "wii";
      break;
    case "nintendo wii u":
      return "wiiu";
      break;
    case "nintendo 3ds":
      return "3ds";
      break;
    case "microsoft xbox":
      return "xbox";
      break;
    case "microsoft xbox 360":
      return "xbox360";
      break;
    case "nintendo switch":
      return "switch";
      break;
    default:
      return platform;
  }
}

function processButtonArt(button) {
  var buttonModel;
  switch (button) {
    case "accept":
      buttonModel = api.keys.accept;
      break;
    case "cancel":
      buttonModel = api.keys.cancel;
      break;
    case "filters":
      buttonModel = api.keys.filters;
      break;
    case "details":
      buttonModel = api.keys.details;
      break;
    case "nextPage":
      buttonModel = api.keys.nextPage;
      break;
    case "prevPage":
      buttonModel = api.keys.prevPage;
      break;
    case "pageUp":
      buttonModel = api.keys.pageUp;
      break;
      case "pageDown":
        buttonModel = api.keys.pageDown;
        break;
    default:
      buttonModel = api.keys.accept;
  }

  var i;
  for (i = 0; buttonModel && i < buttonModel.length; i++) {
    if (buttonModel[i].name().includes("Gamepad")) {
      // L'ultima cifra esadecimale rappresenta il pulsante; i file sono decimali.
      var buttonValue = buttonModel[i].key.toString(16);
      var buttonNumber = parseInt(buttonValue.slice(-1), 16);
      return buttonNumber >= 0 && buttonNumber <= 11 ? String(buttonNumber) : "";
    }
  }
  return "";
}

function steamAppID (gameData) {
  return String(gameData.assets.boxFront).replace(/header\.jpg(?:[?#].*)?$/i, "").replace(/\/$/, "");
}

function steamBoxArt(gameData) {
  return steamAppID(gameData) + '/library_600x900_2x.jpg';
}

function steamLogo(gameData) {
  return steamAppID(gameData) + "/logo.png"
}

function steamHero(gameData) {
  return steamAppID(gameData) + "/library_hero.jpg"
}

function boxArt(data) {
  if (data != null) {
    if (data.assets.boxFront.includes("/header.jpg")) 
      return steamBoxArt(data);
    else {
      if (data.assets.boxFront != "")
        return data.assets.boxFront;
      else if (data.assets.poster != "")
        return data.assets.poster;
      else if (data.assets.banner != "")
        return data.assets.banner;
      else if (data.assets.tile != "")
        return data.assets.tile;
      else if (data.assets.cartridge != "")
        return data.assets.cartridge;
      else if (data.assets.logo != "")
        return data.assets.logo;
    }
  }
  return "";
}

// Sorgenti uniche distribuite nella collezione, senza caricare l'intero catalogo.
function boxArtProbeSources(collection) {
  var games = collection && collection.games;
  var count = games ? games.count : 0;
  var result = [];
  if (!count) return result;
  var candidates = Math.min(27, count);
  for (var i = 0; i < candidates && result.length < 9; i++) {
    // Con 27 candidati, visita prima i nove punti principali, poi gli intermedi.
    var position = candidates > 9 ? ((i % 9) * Math.floor((candidates - 1) / 8) + Math.floor(i / 9)) % candidates : i;
    var index = candidates === 1 ? 0 : Math.round(position * (count - 1) / (candidates - 1));
    var source = boxArt(games.get(index));
    if (source && result.indexOf(source) < 0) result.push(source);
  }
  return result;
}

// Mediana delle proporzioni valide, limitata al range della griglia esistente.
function boxArtCellRatio(samples) {
  var ratios = samples.filter(function(ratio) { return isFinite(ratio) && ratio > 0; });
  if (!ratios.length) return 1.5;
  ratios.sort(function(a,b) { return a - b; });
  var mid = Math.floor(ratios.length / 2);
  var median = ratios.length % 2 ? ratios[mid] : (ratios[mid - 1] + ratios[mid]) / 2;
  return Math.max(0.65, Math.min(1.65, median));
}

function logo(data) {
  if (data != null) {
    if (data.assets.boxFront.includes("/header.jpg")) 
      return steamLogo(data);
    else {
      if (data.assets.logo != "")
        return data.assets.logo;
    }
  }
  return "";
}

function fanArt(data) {
  if (!data || !data.assets) return "";
  var assets = data.assets;
  if (String(assets.boxFront || "").includes("/header.jpg")) return steamHero(data);
  return assets.background || (assets.screenshots && assets.screenshots[0]) || "";
}

// Escapa i caratteri speciali affinché la ricerca sia letterale.
function escapeRegExp(text) {
  return String(text).replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

// Raggruppa i titoli non latini o numerici sotto il simbolo #.
function titleGroup(title) {
  var letter = String(title || "").toLowerCase().charAt(0);
  return /^[a-z]$/.test(letter) ? letter : "#";
}

// Cerca una lettera diversa nel modello effettivamente visualizzato.
// Al massimo due scansioni: non usa cache obsolete né cicli senza limite.
function nextGroupIndex(titles, current, direction) {
  var count = titles.length;
  if (!count) return -1;
  if (current < 0 || current >= count) return 0;
  var group = titleGroup(titles[current]);
  for (var step = 1; step < count; step++) {
    var candidate = (current + (direction > 0 ? step : -step) + count) % count;
    if (titleGroup(titles[candidate]) !== group) {
      // Il salto seleziona il primo gioco del gruppo nell'ordine corrente.
      while (candidate > 0 && titleGroup(titles[candidate - 1]) === titleGroup(titles[candidate]))
        candidate--;
      return candidate;
    }
  }
  return current;
}

// Campionamento senza ripetizioni, limitato alla dimensione della libreria.
function sampleIndices(count, limit, random) {
  var selected = {};
  var n = Math.min(count, Math.max(0, Math.floor(limit)));
  for (var i = count - n; i < count; i++) {
    var pick = Math.floor(random() * (i + 1));
    selected[selected[pick] ? i : pick] = true;
  }
  return selected;
}

// Ordine condiviso tra GameView e List, con ordine stabile dei percorsi.
function gameMedia(game) {
  var result = [];
  if (!game || !game.assets) return result;
  [game.assets.screenshotList, game.assets.videoList, game.assets.backgroundList].forEach(function(list) {
    if (list) list.forEach(function(value) {
      if (value) result.push(value);
    });
  });
  return result;
}

// Sceglie una sola immagine di sfondo; None evita anche il caricamento.
function detailBackground(game, type) {
  if (!game || !game.assets || type === "None") return "";
  var screenshots = game.assets.screenshotList || [];
  var backgrounds = game.assets.backgroundList || [];
  if (type === "Screenshot") return screenshots[0] || "";
  if (type === "Video") return screenshots[0] || fanArt(game) || backgrounds[0] || "";
  return fanArt(game) || backgrounds[0] || "";
}

// Porzione visibile della sola riga tagliata in alto. Origine e altezza
// arrivano dalla GridView, non dall'indice selezionato.
function gridClippedRowRemaining(contentY, originY, cellHeight, tolerance) {
  if (!isFinite(contentY) || !isFinite(originY) || !isFinite(cellHeight) || cellHeight <= 0)
    return 0;
  var offset = Math.max(0, contentY - originY);
  var remainder = offset % cellHeight;
  var epsilon = Math.max(0, tolerance || 0);
  if (remainder <= epsilon || cellHeight - remainder <= epsilon)
    return 0;
  return cellHeight - remainder;
}

// Identità persistente: percorsi completi (anche per giochi multidisco).
// Nelle versioni senza API files, titolo e collezioni sono il ripiego.
function gameIdentity(game) {
  if (!game) return "";
  var paths = [];
  try {
    var files = game.files;
    var count = files ? Number(files.count !== undefined ? files.count : files.length) || 0 : 0;
    for (var i = 0; i < count; i++) {
      var file = typeof files.get === "function" ? files.get(i) : files[i];
      if (!file || !file.path) continue;
      var path = String(file.path).replace(/\\/g, "/");
      if (/^(?:[a-z]:\/|file:\/\/\/[a-z]:\/|\/\/)/i.test(path)) path = path.toLowerCase();
      if (paths.indexOf(path) < 0) paths.push(path);
    }
  } catch (error) {
    // Le API files sono sperimentali: non impedire l'avvio.
  }
  paths.sort();
  var title = String(game.title || "");
  if (paths.length) return JSON.stringify(["files", paths]);
  var collections = [];
  var model = game.collections;
  if (model) {
    var n = Number(model.count !== undefined ? model.count : model.length) || 0;
    for (var j = 0; j < n; j++) {
      var collection = typeof model.get === "function" ? model.get(j) : model[j];
      if (collection) collections.push(String(collection.name || collection.shortName || ""));
    }
  }
  return JSON.stringify(["title", title, collections.sort()]);
}

// L'indice acceleratore è accettato soltanto se corrisponde all'identità.
function findGameIndex(count, getGame, identity, hint) {
  if (!identity) return -1;
  if (hint >= 0 && hint < count && gameIdentity(getGame(hint)) === identity) return hint;
  var found = -1;
  for (var i = 0; i < count; i++) {
    if (gameIdentity(getGame(i)) !== identity) continue;
    if (found >= 0) return -1;
    found = i;
  }
  return found;
}

// Il campione è generato all'inizio della sessione e persistito al lancio.
function createHomeSession(model, limit, previous, random) {
  var n = Math.min(50, Math.max(1, Number(limit) || 15));
  var publishers = [], genres = [];
  for (var i = 0; i < model.count; i++) {
    var game = model.get(i);
    if (!game) continue;
    if (game.publisher) publishers.push(String(game.publisher));
    if (game.genreList && game.genreList.length && game.genreList[0])
      genres.push(String(game.genreList[0]).toLowerCase());
  }
  var selected = sampleIndices(model.count, n, random);
  var keys = [], hints = [];
  Object.keys(selected).forEach(function(index) {
    var key = gameIdentity(model.get(Number(index)));
    if (key) {
      keys.push(key);
      hints.push(Number(index));
    }
  });
  return {
    limit: n,
    publisher: previous ? previous.publisher : publishers[Math.floor(random() * publishers.length)] || "",
    genre: previous ? previous.genre : genres[Math.floor(random() * genres.length)] || "",
    recommended: keys,
    hints: hints
  };
}

// Una scansione per ricostruire il campione, non una ricerca per delegate.
function homeSampleIndices(model, identities, hints) {
  var wanted = Object.create(null), result = {};
  (identities || []).forEach(function(key) { if (key) wanted[key] = true; });
  var remaining = Object.keys(wanted).length;
  // Normalmente l'ordine non cambia: verifica i pochi indici salvati.
  (identities || []).forEach(function(key, position) {
    var index = hints ? hints[position] : -1;
    if (wanted[key] && index >= 0 && index < model.count &&
        gameIdentity(model.get(index)) === key) {
      result[index] = true;
      delete wanted[key];
      remaining--;
    }
  });
  // Se la libreria è stata riordinata risolvi solo gli elementi mancanti.
  for (var i = 0; i < model.count && remaining > 0; i++) {
    var key = gameIdentity(model.get(i));
    if (wanted[key]) {
      result[i] = true;
      delete wanted[key];
      remaining--;
    }
  }
  return result;
}


// Al rientro, dopo positionViewAtIndex(Contain), proteggi il bordo e
// la capsula del titolo con un piccolo margine verticale. Usa la
// geometria effettiva del delegate e rispetta i limiti della lista.
function ensureRestoredBottomPadding(view, rowHeight, padding) {
    var item = view.currentItem;
    if (!item || rowHeight <= 0 || view.height <= 0) return;
    var minimum = view.originY - (view.topMargin || 0);
    var maximum = Math.max(minimum,
        view.originY + view.contentHeight - view.height + (view.bottomMargin || 0));
    // La posizione relativa reale include gli eventuali spostamenti di Qt.
    var top = typeof item.mapToItem === "function" ?
        item.mapToItem(view, 0, 0).y + view.contentY : item.y;
    var usable = Math.max(1, view.height - padding);
    var needed = top + Math.min(rowHeight, usable) - usable;
    var target = Math.max(view.contentY, needed);
    // Se il bordo superiore è uscito, privilegia l'intera riga.
    if (top < target) target = top;
    view.contentY = Math.max(minimum, Math.min(target, maximum));
}

// Larghezza della lista: quattro proporzioni, modalità intera e fallback sicuro.
function listWidthRatio(value) {
    var widths = {"20%": 0.2, "30%": 0.3, "40%": 0.4, "50%": 0.5, "Full": 1};
    return widths.hasOwnProperty(value) ? widths[value] : 0.3;
}

// Preferisce la piattaforma di provenienza quando il gioco appartiene
// anche a quella raccolta; altrimenti usa una piattaforma del gioco.
function collectionIndexForGame(game, collections, preferred) {
    var members = game && game.collections;
    if (!members || !collections) return preferred;
    var first = -1;
    for (var c = 0; c < collections.count; c++) {
        var candidate = collections.get(c);
        for (var m = 0; m < members.count; m++) {
            var member = members.get(m);
            if (candidate === member || (candidate && member &&
                ((candidate.name && candidate.name === member.name) ||
                 (candidate.shortName && candidate.shortName === member.shortName)))) {
                if (c === preferred) return c;
                if (first < 0) first = c;
                break;
            }
        }
    }
    return first >= 0 ? first : preferred;
}


// Posizione normalizzata della scrollbar: nessuna divisione per zero.
function scrollOffset(position, grabOffset, travel, range) {
  if (!(travel > 0) || !(range > 0)) return 0;
  return Math.max(0, Math.min(1, (position - grabOffset) / travel)) * range;
}

// Primo titolo per ciascun gruppo nel modello attualmente filtrato.
function letterGroups(titles) {
  var groups = {};
  for (var i = 0; i < titles.length; i++) {
    var key = titleGroup(titles[i]).toUpperCase();
    if (!groups.hasOwnProperty(key)) groups[key] = i;
  }
  return groups;
}

// Altezza residua del pannello List dopo aver riservato pulsanti e media.
function listHeroSpace(viewport, actions, media, safety) {
  return Math.max(0, viewport - actions - media - safety);
}


// Geometria dell'arco Wheel: scala esponenziale e intervalli progressivi.
function wheelLogoScale(distance) {
  return Math.pow(0.8, Math.abs(distance));
}

function wheelArcPosition(distance) {
  var d = Math.abs(distance);
  var gaps = [0.85, 0.65, 0.48, 0.33, 0.23, 0.16, 0.12];
  var whole = Math.min(gaps.length, Math.floor(d));
  var offset = 0;
  for (var i = 0; i < whole; i++) offset += gaps[i];
  if (whole < gaps.length) offset += (d - whole) * gaps[whole];
  else offset += (d - whole) * 0.12;
  return (distance < 0 ? -1 : 1) * offset / 5.8;
}

// Arco ellittico: tangente verticale al centro, curvatura crescente ai bordi.
// La larghezza del logo impone soltanto il limite visibile, non la traiettoria.
function wheelLogoOffset(rowWidth, scale, arcPosition, reserve, centerInset, onLeft) {
  var u = Math.min(1, Math.abs(arcPosition) / 0.5);
  var curve = 1 - Math.sqrt(Math.max(0, 1 - u * u));
  var available = Math.max(0, rowWidth - reserve) * (1 - Math.max(0, Math.min(1, scale))) / 2;
  var travel = Math.min(available, Math.max(0, rowWidth) * 0.46 * curve);
  return (onLeft ? -1 : 1) * (travel - centerInset);
}

// Opacità prospettica e dissolvenza indipendente vicino al bordo.
// Si considera l'estremità reale del logo (non soltanto il suo centro).
function wheelLogoOpacity(distance, arcPosition, relativeHeight) {
  var d = Math.abs(distance);
  var levels = [1, 0.40, 0.25, 0.15, 0.09, 0.05, 0.02, 0];
  var i = Math.min(levels.length - 1, Math.floor(d));
  var perspective = i < levels.length - 1 ?
    levels[i] + (levels[i + 1] - levels[i]) * (d - i) : 0;
  var edge = Math.abs(arcPosition) + Math.max(0, relativeHeight) / 2;
  var t = Math.max(0, Math.min(1, (0.50 - edge) / 0.075));
  return perspective * t * t * (3 - 2 * t);
}

// Risorse locali della Wheel: non sostituisce un logo mancante con una copertina.
function wheelAssets(game) {
  var assets = game && game.assets ? game.assets : {};
  var screenshots = assets.screenshotList || assets.screenshots || [];
  var videos = assets.videoList || [];
  return {
    screenshot: String(screenshots[0] || assets.screenshot || ""),
    video: String(videos[0] || ""),
    logo: String(assets.logo || "")
  };
}

// Ordine della Wheel: primo screenshot, primo video, tutti gli altri screenshot.
function wheelMediaSequence(game, allowVideo) {
  var assets = game && game.assets ? game.assets : {};
  var raw = (assets.screenshotList && assets.screenshotList.length ? assets.screenshotList : assets.screenshots) || [];
  var screenshots = [];
  for (var i = 0; i < raw.length; i++) {
    var path = String(raw[i] || "");
    if (path && screenshots.indexOf(path) < 0) screenshots.push(path);
  }
  if (!screenshots.length && assets.screenshot) screenshots.push(String(assets.screenshot));
  var result = [];
  if (screenshots.length) result.push({kind:"image", source:screenshots[0]});
  if (allowVideo) {
    var videos = assets.videoList || [];
    for (var v = 0; v < videos.length; v++) {
      var video = String(videos[v] || "");
      if (video) { result.push({kind:"video", source:video}); break; }
    }
  }
  for (var j = 1; j < screenshots.length; j++)
    result.push({kind:"image", source:screenshots[j]});
  return result;
}

// Ricerca limitata a un giro: salta asset guasti e video quando manca il focus.
function nextWheelMediaIndex(items, current, failed, allowVideo) {
  if (!items || !items.length) return -1;
  for (var offset = 1; offset <= items.length; offset++) {
    var index = (current + offset + items.length) % items.length;
    if (failed.indexOf(index) < 0 && (allowVideo || items[index].kind !== "video"))
      return index;
  }
  return -1;
}

// Metadati essenziali, senza segnaposto per campi non disponibili.
function wheelMetadata(game) {
  if (!game) return "";
  var year = Number(game.releaseYear || 0);
  if (!year && game.releaseDate && typeof game.releaseDate.getFullYear === "function")
    year = game.releaseDate.getFullYear();
  var values = [];
  if (year > 0) values.push(String(year));
  if (game.publisher) values.push(String(game.publisher));
  if (game.genre) values.push(String(game.genre));
  if (game.players) values.push("Players: " + game.players);
  return values.join("  •  ");
}
