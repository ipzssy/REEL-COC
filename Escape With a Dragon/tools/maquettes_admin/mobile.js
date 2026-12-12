// Phase 9 V2 — Admin téléphone : interface tactile pensée pour le pouce (paysage, format du jeu). Données FICTIVES.
// Rail à gauche (pouce gauche) · action principale en bas à droite (pouce droit) · recherche et favoris en haut.
const MT = (ic, t, c, sub = "", star = false, st = "") => `<div class="m-tile" style="--tc:${c};${st}">${star ? `<span class="st">${I("star")}</span>` : ""}<div class="ic">${I(ic)}</div><div><b>${t}</b>${sub ? `<br><small>${sub}</small>` : ""}</div></div>`;
const MR = (ic, c, t, sub, right = "", on = false) => `<div class="m-row ${on ? "on" : ""}"><div class="ic" style="background:${c}22;color:${c}">${I(ic)}</div><div style="flex:1;min-width:0"><b>${t}</b>${sub ? `<small>${sub}</small>` : ""}</div>${right}</div>`;
const MC = (t, on = false, ic = "", dot = "") => `<span class="m-chip ${on ? "on" : ""}">${dot ? `<i style="background:${dot}"></i>` : ""}${ic ? I(ic) : ""}${t}</span>`;
const MB = (t, c = "", ic = "", st = "") => `<span class="m-btn ${c}" style="${st}">${ic ? I(ic) : ""}${t}</span>`;
const MTAG = (t, c) => `<span class="m-tag" style="background:${c}22;color:${c}">${t}</span>`;
const MTABS = [["accueil", "home", "Accueil"], ["spawn", "spawn", "Spawn"], ["joueurs", "users", "Joueurs", 2], ["monde", "world", "Monde"], ["modules", "grid", "Modules"]];
const MACT = { recherche: "accueil", gardien: "spawn", confirmation: "spawn", joueur: "joueurs", evenements: "modules", distribution: "modules" };
const M = {};

M.accueil = () => ["Accueil", `grid-template-columns:1.45fr 1fr;grid-template-rows:auto 1fr`,
  `<div style="grid-column:span 2"><div class="m-h">Favoris · touche longue pour réorganiser</div><div class="m-fav">
  ${MT("spawn", "Spawn rapide", "#3de0ff", "Solaris · test", true)}${MT("gift", "Distribuer", "#ff7ae6", "assistant guidé", true)}${MT("star", "Chute Céleste", "#ffd84a", "dans 42 min", true)}${MT("msg", "Annonce", "#34d399", "bannière + chat", true)}${MT("tp", "Téléporter", "#8b5cff", "biome, base…", true)}${MT("plus", "Ajouter", "#6a7ba3", "un favori")}</div></div>` +
  `<div class="m-card"><div class="m-h">Catégories</div><div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px">${[["dash", "Pilotage", "#3de0ff", "3"], ["spawn", "Contenu", "#fbbf24", "5"], ["users", "Joueurs", "#8b5cff", "3"], ["server", "Système", "#f43f5e", "5"], ["film", "Création", "#ff7ae6", "3"], ["season", "Saisons", "#8ff2ff", "Noël"]].map(([ic, t, c, n]) => `<div class="m-row" style="min-height:48px;padding:5px 8px;gap:8px"><div class="ic" style="width:32px;height:32px;background:${c}22;color:${c}">${I(ic)}</div><b style="flex:1;font-size:13.5px">${t}</b></div>`).join("")}</div></div>` +
  `<div class="m-card col" style="gap:8px"><div class="m-h" style="margin-bottom:0">En direct</div>
  <div class="row" style="gap:8px">${[["1 248", "en ligne", "#3de0ff"], ["312", "serveurs", "#8b5cff"], ["5", "alertes", "#f43f5e"]].map(([v, l, c]) => `<div style="flex:1;border-radius:13px;background:${c}14;border:1px solid ${c}44;padding:8px 10px"><b style="font-size:22px;color:#fff">${v}</b><div style="color:${c};font-weight:800;font-size:12px">${l}</div></div>`).join("")}</div>
  <div class="m-row" style="min-height:46px;padding:5px 10px"><div class="ic" style="width:32px;height:32px;background:#f43f5e22;color:#f43f5e">${I("shield")}</div><b style="flex:1;font-size:13.5px">14 requêtes refusées</b>${MTAG("VOIR", "#f43f5e")}</div></div>`];

M.recherche = () => ["Recherche", `grid-template-columns:1fr 300px`,
  `<div class="col" style="gap:8px">${MR("spawn", "#3de0ff", "spawn.dragon Solaris", "Dragon légendaire · aperçu 3D", MTAG("ADMIN", "#8b5cff"), true)}${MR("egg", "#ffd84a", "spawn.oeuf Œuf Lumière", "Contenu garanti : Solaris", MTAG("ADMIN", "#8b5cff"))}${MR("fav", "#ff7ae6", "Séquence « Vitrine légendaire »", "4 commandes · favori", MTAG("FAVORI", "#ff7ae6"))}${MR("world", "#34d399", "monde.heure soleil couchant", "Contrôle du monde", MTAG("ORGA.", "#fbbf24"))}</div>` +
  `<div class="m-card col" style="gap:8px"><div class="m-h" style="margin:0">Récents</div>${["tp.biome 12", "event Chute Céleste", "monde.meteo neige"].map(t => MC(t, false, "hist")).join("")}<div class="hl mini" style="font-size:12.5px">Résultats filtrés selon ton rôle, vérifié par le serveur.</div></div>`,
  { search: "spawn sol", foc: true }];

const SPAWN_CATS = [["dragon", "Dragons"], ["dragon", "Lézards"], ["shield", "Gardiens"], ["egg", "Œufs"], ["star", "Orbes"], ["season", "Saisonniers"], ["crown", "Selles"]];
M.spawn = () => ["Spawn", `grid-template-columns:1fr 330px;grid-template-rows:auto 1fr`,
  `<div style="grid-column:span 2;display:flex;gap:8px;overflow:hidden">${SPAWN_CATS.map(([ic, t], i) => MC(t, i == 0, ic)).join("")}</div>` +
  `<div style="display:grid;grid-template-columns:repeat(4,1fr);grid-template-rows:1fr 1fr;gap:9px;min-height:0">${["Solaris", "CryodrakeSouverain", "Infernus", "Fulgurion", "PhenixDraconique", "Nebulor", "Zenith", "Yggdrake"].map((id, i) => { const d = D.dragons[id]; return `<div class="m-card" style="padding:7px;display:flex;flex-direction:column;gap:4px;${i == 0 ? "box-shadow:0 0 0 3px #3de0ff,0 0 26px rgba(61,224,255,.35)" : ""}"><div class="port" style="flex:1;min-height:0"><img src="${PD(id)}"></div><b style="font-size:13.5px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${d.n}</b><span style="color:${RCOL[d.r]};font-size:11.5px;font-weight:800">${RNOM[d.r]}</span></div>`; }).join("")}</div>` +
  `<div class="m-card col" style="gap:7px"><div class="row"><b style="font-size:18px;flex:1">Solaris</b>${MTAG("LÉGENDAIRE", "#fbbf24")}</div>
  <div class="row" style="gap:7px">${MUT.slice(0, 3).map(([t, c], i) => MC(t, i == 2, "", c)).join("")}</div>
  <div class="row"><span style="flex:1;font-weight:800;color:var(--t2)">Quantité</span><span class="m-step" style="width:48px;height:46px">−</span><b style="font-size:22px;width:34px;text-align:center">1</b><span class="m-step" style="width:48px;height:46px">+</span></div>
  <div class="row" style="gap:7px">${MC("Test", true, "shield")}${MC("Persistant")}<span class="muted" style="font-size:11.5px;font-weight:700;line-height:1.2">serveur ·<br>hors classements</span></div>
  <div style="margin-top:auto">${MB("Faire apparaître", "pri", "spawn", "width:100%")}</div></div>`];

M.gardien = () => ["Aperçu 3D", `grid-template-columns:1fr 300px`,
  `<div class="m-pod"><img src="${V2}gardiens/gardien06.png" style="transform:scale(1.75);transform-origin:50% 52%"><span class="m-tag" style="position:absolute;left:10px;top:10px;background:rgba(8,13,26,.85);color:#ff8a3d">GARDIEN · BIOME 6</span><div class="hint">${I("rot")}Glisse pour tourner · pince pour zoomer</div></div>` +
  `<div class="m-card col" style="gap:9px"><b style="font-size:18px">Titan de magma</b><div class="m-h" style="margin:0">Animation</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:7px">${["Repos", "Sommeil", "Réveil", "Rugissement", "Déplacement", "Poursuite"].map((t, i) => MC(t, i == 3)).join("")}</div>
  <div style="margin-top:auto" class="col">${MB("Apparition de test", "pri", "spawn", "width:100%")}<span class="mini muted" style="font-size:12px;text-align:center">Ne poursuit que ton compte · règles inchangées</span></div></div>`];

M.confirmation = () => { const b = M.spawn(); b[2] += `<div class="m-sheet-bg"><div class="m-sheet"><div class="m-grab"></div>
  <div class="row"><div class="ic" style="width:48px;height:48px;border-radius:14px;display:grid;place-items:center;background:#f43f5e22;color:#f43f5e">${I("warn", 'style="width:26px;height:26px"')}</div><div style="flex:1"><b style="font-size:19px">Action sensible</b><div class="muted" style="font-size:13.5px">Distribution persistante · tous les serveurs (≈ 1 248 joueurs)</div></div></div>
  <div class="row" style="margin:12px 0;gap:10px">${[["Paquet", "Œuf Lumière + 50 000"], ["Identifiant", "DST-…0043"], ["Annulation", "72 h"]].map(([l, v]) => `<div style="flex:1;border-radius:12px;background:var(--bg2);border:1px solid var(--l);padding:8px 10px"><div class="muted" style="font-size:11.5px;font-weight:800">${l}</div><b style="font-size:14px">${v}</b></div>`).join("")}</div>
  <div class="row" style="gap:10px">${MB("Annuler", "", "x", "flex:none;width:150px")}<div class="m-hold" style="flex:1">${I("check")}<span>Maintiens 2 s pour confirmer</span></div></div>
  <div class="mini muted" style="text-align:center;margin-top:8px;font-size:12px">Appui long au lieu d'un texte à taper · motif journalisé · rôle Administrateur vérifié par le serveur</div></div></div>`; return b; };

M.joueurs = () => ["Joueurs", `grid-template-columns:1fr 330px`,
  `<div class="col" style="gap:7px">${JOUEURS.slice(0, 5).map(([n, c, rb, bm, a, t, pos, tc, st], i) => MR("users", c, n, `Rebirth ${rb} · biome ${bm} · ${pos}`, MTAG(st.toUpperCase(), { tg: "#34d399", ta: "#fbbf24", tr: "#f43f5e", tn: "#9fb0d6" }[tc]), i == 4)).join("")}</div>` +
  `<div class="m-card col" style="gap:9px"><div class="row"><div class="av" style="width:52px;height:52px;font-size:17px;background:#8b5cff">NE</div><div style="flex:1"><b style="font-size:18px">NébuloX</b><div class="muted" style="font-size:12.5px">srv-59 · Village · 1 h 12</div></div></div>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px">${[["eye", "Observer"], ["tp", "Rejoindre"], ["home", "Ramener"], ["msg", "Message"], ["warn", "Avertir"], ["x", "Exclure"]].map(([ic, t]) => MB(t, "", ic, "height:50px;font-size:14.5px;padding:0 10px")).join("")}</div>
  ${MB("Bannir…", "dan", "ban", "width:100%")}</div>`];

M.monde = () => ["Monde", `grid-template-columns:1fr 330px`,
  `<div class="col" style="gap:10px"><div style="display:grid;grid-template-columns:repeat(4,1fr);gap:9px">${[["sun", "Clair"], ["cloud", "Nuages"], ["rain", "Pluie"], ["snow", "Neige", 1], ["fog", "Brume"], ["bolt", "Orage"], ["wind", "Vent"], ["moon", "Nuit"]].map(([ic, t, on]) => `<div class="m-card" style="padding:10px;display:flex;flex-direction:column;align-items:center;gap:6px;${on ? "box-shadow:0 0 0 3px #3de0ff;background:rgba(61,224,255,.12)" : ""}"><span style="color:${on ? "#3de0ff" : "#9fb0d6"}">${I(ic, 'style="width:30px;height:30px"')}</span><b style="font-size:14px">${t}</b></div>`).join("")}</div>
  <div class="m-card"><div class="row"><b style="flex:1">Heure du serveur</b><span style="color:#3de0ff;font-weight:800">17:24 · coucher</span></div><div class="m-big-sl"><b style="width:62%"></b><i style="left:calc(62% - 16px)"></i></div></div></div>` +
  `<div class="m-card col" style="gap:9px"><div class="m-h" style="margin:0">Portée</div><div class="row" style="gap:7px">${MC("Ce serveur", true)}${MC("Tous")}</div>
  <div class="row"><b style="flex:1">Intensité neige</b><span class="muted">55 %</span></div><div class="m-big-sl" style="margin:8px 4px 14px"><b style="width:55%"></b><i style="left:calc(55% - 16px)"></i></div>
  <div style="margin-top:auto">${MB("Retour à la normale", "ok", "undo", "width:100%")}</div></div>`];

M.modules = () => ["Modules", `grid-template-columns:repeat(6,1fr);grid-template-rows:auto repeat(3,1fr)`,
  `<div style="grid-column:span 6" class="row">${MC("Tous", true)}${MC("Pilotage")}${MC("Contenu")}${MC("Joueurs")}${MC("Système")}${MC("Création")}</div>` +
  [["dash", "Tableau de bord", "#3de0ff"], ["stats", "Statistiques", "#3de0ff"], ["hist", "Historique", "#3de0ff"], ["spawn", "Spawn universel", "#fbbf24"], ["gift", "Distribution", "#fbbf24"], ["event", "Événements", "#fbbf24"],
  ["season", "Saisons", "#8ff2ff"], ["world", "Monde", "#34d399"], ["users", "Joueurs", "#8b5cff"], ["eco", "Économie", "#8b5cff"], ["server", "Serveurs", "#f43f5e"], ["save", "Sauvegardes", "#f43f5e"],
  ["key", "Permissions", "#f43f5e"], ["shield", "Sécurité", "#f43f5e"], ["term", "Console", "#9fb0d6"], ["crown", "Propriétaire", "#ff7ae6"], ["film", "Studio", "#ff7ae6"], ["dev", "Développeur", "#ff7ae6"]]
    .map(([ic, t, c], i) => `<div class="m-tile" style="--tc:${c};min-height:0;padding:9px 10px;gap:4px"><div class="ic" style="width:34px;height:34px">${I(ic)}</div><b style="font-size:13.5px">${t}</b></div>`).join("")];

M.evenements = () => ["Événements", `grid-template-columns:1fr 330px`,
  `<div class="col" style="gap:8px">${MR("star", "#ffd84a", "Chute Céleste", "Programmé 14:45 · biomes 4 à 6 · 20 min", MTAG("PROG.", "#8b5cff"), true)}${MR("egg", "#7dff8a", "Pluie d'œufs", "Nids doublés 15 min", MTAG("MODÈLE", "#9fb0d6"))}${MR("moon", "#9a5cff", "Nuit des gardiens", "Récompenses ×1,5", MTAG("MODÈLE", "#9fb0d6"))}${MR("season", "#8ff2ff", "Festival de Noël", "Thème + objectifs de flocons", MTAG("ACTIF", "#34d399"))}</div>` +
  `<div class="m-card col" style="gap:9px"><div class="m-pod" style="height:120px"><img src="${V2}chute/chute_plan3.png"></div><b style="font-size:17px">Chute Céleste</b><div class="row" style="gap:7px">${MC("Serveur")}${MC("Global", true)}</div><div class="row" style="gap:8px;margin-top:auto">${MB("Tester", "", "play", "flex:1")}${MB("Lancer", "pri", "event", "flex:1")}</div></div>`];

M.distribution = () => ["Distribuer", `grid-template-columns:1fr 330px;grid-template-rows:auto 1fr`,
  `<div style="grid-column:span 2;display:flex;gap:8px">${["Contenu", "Qui", "Nature", "Vérifier"].map((t, i) => `<div class="m-row" style="flex:1;min-height:46px;${i == 1 ? "border-color:#3de0ff;background:rgba(61,224,255,.1)" : ""}"><b style="width:28px;height:28px;border-radius:50%;display:grid;place-items:center;background:${i < 1 ? "#34d39933" : i == 1 ? "var(--grad)" : "#22304f"};color:${i == 1 ? "#061024" : "#fff"};font-size:13px">${i < 1 ? "✓" : i + 1}</b><b>${t}</b></div>`).join("")}</div>` +
  `<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:9px">${[["home", "Moi", "#3de0ff"], ["users", "Un joueur", "#8b5cff"], ["users", "Plusieurs", "#8b5cff"], ["server", "Ce serveur", "#34d399", 1], ["world", "Tous les serveurs", "#f43f5e"], ["filter", "Filtre (biome, rebirth)", "#fbbf24"]].map(([ic, t, c, on]) => MT(ic, t, c, "", false, on ? "box-shadow:0 0 0 3px #3de0ff" : "")).join("")}</div>` +
  `<div class="m-card col" style="gap:9px"><div class="m-h" style="margin:0">Paquet</div>${MR("egg", "#ffd84a", "Œuf Lumière", "garanti Solaris", "<b>×1</b>")}${MR("star", "#fbbf24", "Pièces", "monnaie du jeu", "<b>50 000</b>")}<div style="margin-top:auto">${MB("Suivant", "pri", "", "width:100%")}</div></div>`];

function rendreMobile() {
  const [titre, grid, html, opt = {}] = (M[E] || M.accueil)();
  const act = MACT[E] || E;
  document.body.className = "mob";
  document.body.innerHTML = `<div class="m-app"><nav class="m-rail"><div class="m-logo">${I("crown")}</div>${MTABS.map(([id, ic, t, n]) => `<div class="m-tab ${id == act ? "on" : ""}">${I(ic)}${t}${n ? `<i>${n}</i>` : ""}</div>`).join("")}</nav>
  <main class="m-main"><header class="m-top">${["accueil", "spawn", "joueurs", "monde", "modules"].includes(E) ? "" : `<span class="m-back">‹</span>`}<h1>${titre}</h1>
  <div class="m-search ${opt.foc ? "foc" : ""}">${I("search")}<span>${opt.search ? opt.search + `<span style="border-left:2px solid #3de0ff;margin-left:1px"></span>` : "Rechercher une commande, un joueur…"}</span></div>
  <span class="m-ib">${I("star")}</span><span class="m-ib">${I("bell")}<i>5</i></span><span class="m-env"><span class="dot"></span>TEST</span></header>
  <section class="m-body" style="${grid}">${html}</section></main></div><div class="watermark">MAQUETTE · DONNÉES FICTIVES</div>`;
  document.body.dataset.pret = 1;
}
