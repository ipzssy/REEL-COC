// Phase 2 — maquettes des trois directions artistiques (aucune intégration dans le jeu).
// ?d=1|2|3  &e=hud|inventaire|boutique|ameliorations|rebirth|charte  &f=pc|tel
const Q = new URLSearchParams(location.search);
const DIR = Q.get("d") || "1", ECR = Q.get("e") || "hud", FMT = Q.get("f") || "pc";
const NOMS = { 1: "Forge royale", 2: "Grimoire des écailles", 3: "Cristal draconique" };
const ICO = n => `../maquettes/build/icones/icon_${n}.png`;
const RC = Object.fromEntries(D.raretes.map(r => [r.id, r.color]));
const clair = c => { const n = parseInt(c.slice(1), 16); return ((n >> 16) * 299 + ((n >> 8) & 255) * 587 + (n & 255) * 114) / 1000 > 120; };
const RT = c => (clair(c) ? "#111" : "#fff");
const RN = Object.fromEntries(D.raretes.map(r => [r.id, r.name]));
const nf = n => n >= 1e9 ? (n / 1e9).toFixed(2).replace(".", ",") + " Md" : n >= 1e6 ? (n / 1e6).toFixed(2).replace(".", ",") + " M" : n >= 1e4 ? Math.round(n / 1e3) + " k" : Math.round(n).toLocaleString("fr-FR");
const E = document.getElementById("ecran");
E.className = "d" + DIR + " " + FMT;
E.style.setProperty("--m-pierre", MOTIFS.pierre);
E.style.setProperty("--m-parchemin", MOTIFS.parchemin);
E.style.setProperty("--m-cuir", MOTIFS.cuir);
E.style.setProperty("--m-ecailles", MOTIFS.ecaillesNuit);
const RUNE_C = { 1: "#ffb43c", 2: "#8a3a20", 3: "#7ef0ff" }[DIR];

// échantillon de collection : vraies espèces et vrais portraits du jeu
const ids = Object.keys(D.dragons);
const parRar = r => ids.filter(i => D.dragons[i].r === r);
const pick = (r, k) => parRar(r)[k % Math.max(1, parRar(r).length)];
const COLL = [
  ["Mythique", 0, 24, "Ombre"], ["Legendaire", 1, 30, "Dore"], ["Legendaire", 2, 18, "Normal"], ["Epique", 0, 22, "Cristal"],
  ["Epique", 3, 15, "Normal"], ["Rare", 0, 12, "Normal"], ["Rare", 4, 9, "Arc"], ["Rare", 2, 11, "Normal"],
  ["PeuCommun", 1, 8, "Normal"], ["PeuCommun", 3, 6, "Normal"], ["Commun", 0, 5, "Normal"], ["Commun", 2, 4, "Normal"],
  ["Divin", 0, 7, "Normal"], ["Cosmique", 1, 3, "Normal"], ["Epique", 5, 14, "Normal"], ["Commun", 4, 3, "Normal"],
].map(([r, k, niv, mut], i) => {
  const id = pick(r, k), d = D.dragons[id];
  return { id, n: d.n, r, niv, mut, prod: d.prod * (D.raretes.find(x => x.id === r).productionMult) * (1 + (niv - 1) * 0.12), eq: i < 7, fav: i === 0 || i === 3, prot: i < 2 };
});
const MUTN = { Normal: "", Ombre: "Ombre", Dore: "Dorée", Cristal: "Cristal", Arc: "Arc-en-ciel" };

function carte(d, opt = {}) {
  return `<div class="carte ${d.eq ? "equipe" : ""} ${opt.sel ? "sel" : ""}" style="--rc:${RC[d.r]}">
    <div class="pastilles"><span class="past" style="background:${RC[d.r]};color:#111">${d.niv}</span>
    ${d.fav ? `<span class="past" style="background:#ffd23c;color:#5a3a00">★</span>` : d.prot ? `<span class="past" style="background:#7ad0ff;color:#082a44">🔒</span>` : ""}</div>
    <img class="por" src="${D.pd[d.id]}">
    <div class="nom">${d.n}</div>
    <div class="lig"><span style="color:${RC[d.r]}">${RN[d.r]}</span><span>${nf(d.prod)}/s</span></div></div>`;
}
const titre = (t, r = 0) => `<div class="titre">${rune(r, DIR == 2 ? "#fbe3b4" : DIR == 1 ? "#ffd98a" : "#fff")}<span>${t}</span>${rune(r + 5, DIR == 2 ? "#fbe3b4" : DIR == 1 ? "#ffd98a" : "#fff")}</div>`;
const fermer = `<div class="fermer">✕</div>`;

// ------------------------------------------------------------------ HUD
function hud() {
  const tel = FMT === "tel";
  const btns = [["dragon", "Dragons"], ["lizard", "Lézards"], ["egg", "Œufs"], ["upgrade", "Améliorer"], ["index", "Grimoire"], ["rebirth", "Rebirth"], ["coin", "Boutique"], ["home", "Bases"]];
  return `<div class="fondjeu"></div>
  <div style="position:absolute;left:${tel ? 10 : 18}px;top:${tel ? 10 : 18}px;display:flex;gap:${tel ? 6 : 10}px;${tel ? "transform:scale(.72);transform-origin:0 0" : ""}">
    <div class="plaque"><img src="${ICO("coin")}">1,84 M</div>
    <div class="plaque"><img src="${ICO("orb")}">+12,4 k/s</div>
  </div>
  <div style="position:absolute;right:${tel ? 10 : 18}px;top:${tel ? 10 : 18}px;display:flex;gap:10px;${tel ? "transform:scale(.72);transform-origin:100% 0" : ""}">
    <div class="plaque"><img src="${ICO("day")}">Jour · 4:12</div>
    <div class="plaque"><img src="${ICO("rebirth")}">Stade 4</div>
  </div>
  <div class="notif" style="${tel ? "top:auto;bottom:12px;font-size:12px;padding:6px 12px" : ""}"><img src="${ICO("sparkle")}" style="width:22px">Œuf Rare éclos : Lumivore !</div>
  <div class="menuG" style="${tel ? "left:8px;top:auto;bottom:8px;transform:scale(.62);transform-origin:0 100%;grid-template-columns:repeat(4,76px)" : ""}">
    ${btns.map(([i, t]) => `<div class="ico"><img src="${ICO(i)}"><span>${t}</span></div>`).join("")}
  </div>
  <div style="position:absolute;right:${tel ? 8 : 18}px;bottom:${tel ? 8 : 18}px;display:flex;gap:10px;align-items:flex-end;${tel ? "transform:scale(.62);transform-origin:100% 100%" : ""}">
    <div class="boite" style="width:250px;padding:10px 12px">
      <div class="etq" style="margin-bottom:6px">Prochain stade · Biome 5</div>
      <div class="moyen" style="font-size:15px">Faire éclore 2 dragons du Marais</div>
      <div class="barre" style="margin-top:8px"><i style="width:50%"></i></div>
      <div class="petit" style="margin-top:5px">1 / 2 · facultatif, aucun tutoriel imposé</div>
    </div>
    <div class="ico" style="width:96px;height:96px"><img src="${ICO("mount")}" style="width:60px;height:60px"><span>Monture</span></div>
  </div>
  ${tel ? `<div style="position:absolute;left:50%;bottom:62px;transform:translateX(-50%);width:120px;height:120px;border-radius:50%;border:3px solid #fff5;background:#0002"></div>` : ""}`;
}

// ------------------------------------------------------------------ INVENTAIRE
function inventaire() {
  const tel = FMT === "tel";
  if (tel) {
    return `<div class="fondjeu"></div><div class="voile"></div>
    <div class="cadre" style="left:10px;right:10px;top:34px;bottom:8px;padding:26px 14px 10px">
      ${titre("Mes dragons", 2)}${fermer.replace('class="fermer"', 'class="fermer" style="top:6px;right:8px;width:40px;height:40px"')}
      <div class="lig2" style="margin-bottom:8px"><div class="champ" style="flex:1;padding:7px 10px">🔍 Rechercher</div>
        <span class="puce on">Production ▾</span><span class="puce">Filtres (2)</span><span class="puce">★</span><span class="etq" style="margin-right:52px">137 / 200</span></div>
      <div style="display:grid;grid-template-columns:repeat(6,1fr);gap:8px">${COLL.slice(0, 6).map((d, i) => carte(d, { sel: i === 0 })).join("")}</div>
      <div class="lig2" style="position:absolute;bottom:10px;right:14px"><span class="bt b2" style="padding:9px 14px;font-size:14px">Fusionner les doublons</span><span class="bt" style="padding:9px 14px;font-size:14px">Équiper les meilleurs</span></div>
    </div>`;
  }
  const s = COLL[0];
  return `<div class="fondjeu"></div><div class="voile"></div>
  <div class="cadre" style="left:60px;right:60px;top:56px;bottom:40px;padding:42px 26px 22px">
    ${titre("Mes dragons", 2)}${fermer}
    <div style="display:grid;grid-template-columns:220px 1fr 330px;gap:20px;height:100%">
      <div class="col">
        <div class="champ">🔍 Rechercher un dragon</div>
        <div class="etq">Trier par</div>
        <div style="display:flex;flex-wrap:wrap;gap:6px"><span class="puce on">Production</span><span class="puce">Rareté</span><span class="puce">Niveau</span><span class="puce">Récents</span></div>
        <div class="etq">Rareté</div>
        <div style="display:flex;flex-wrap:wrap;gap:6px">${D.raretes.slice(0, 8).map((r, i) => `<span class="puce ${i == 3 || i == 4 ? "on" : ""}" style="${i == 3 || i == 4 ? "" : ""}"><i style="width:9px;height:9px;border-radius:50%;background:${r.color}"></i>${r.name}</span>`).join("")}</div>
        <div class="etq">Afficher</div>
        <div style="display:flex;flex-wrap:wrap;gap:6px"><span class="puce">★ Favoris</span><span class="puce">🔒 Protégés</span><span class="puce">Équipés</span><span class="puce">Doublons</span></div>
        <div class="boite" style="margin-top:auto"><div class="etq">Collection</div><div class="grand" style="margin:6px 0">137 <span class="petit">/ 200</span></div><div class="barre"><i style="width:68.5%"></i></div>
        <div class="petit" style="margin-top:6px">Inventaire plein : les nouveaux dragons attendent dans la réserve. Rien n'est jamais supprimé automatiquement.</div></div>
      </div>
      <div style="display:grid;grid-template-columns:repeat(5,1fr);gap:12px;align-content:start;overflow:hidden">
        ${COLL.slice(0, 15).map((d, i) => carte(d, { sel: i === 0 })).join("")}
      </div>
      <div class="col">
        <div class="boite" style="text-align:center;position:relative;--rc:${RC[s.r]}">
          <img src="${D.pd[s.id]}" style="width:190px;height:190px;object-fit:contain;filter:drop-shadow(0 0 18px ${RC[s.r]})">
          <div class="moyen" style="font-size:24px">${s.n}</div>
          <div class="lig2" style="justify-content:center;margin-top:6px"><span class="rar" style="background:${RC[s.r]}">${RN[s.r]}</span><span class="rar" style="background:#cfc7ff">Mutation ${MUTN[s.mut]}</span></div>
        </div>
        <div class="boite" style="display:grid;grid-template-columns:1fr 1fr;gap:8px 14px">
          <div><div class="etq">Niveau</div><div class="moyen">${s.niv} / 30</div></div>
          <div><div class="etq">Production</div><div class="moyen" style="color:var(--vert)">${nf(s.prod)}/s</div></div>
          <div><div class="etq">Capacité</div><div class="moyen">Vol de nuit +15 %</div></div>
          <div><div class="etq">Statut</div><div class="moyen">Équipé · ★ · 🔒</div></div>
        </div>
        <div class="lig2"><span class="bt" style="flex:1">Améliorer</span><span class="bt b2">Retirer</span></div>
        <div class="col" style="margin-top:auto;gap:10px"><span class="bt b2">Fusionner les doublons</span><span class="bt">Équiper les meilleurs</span></div>
      </div>
    </div>
  </div>`;
}

// ------------------------------------------------------------------ BOUTIQUE (marché royal)
function boutique() {
  const tente = { 1: "repeating-linear-gradient(90deg,#9a2a1a 0 46px,#e8b85a 46px 92px)", 2: "repeating-linear-gradient(90deg,#2f6a4a 0 46px,#efdcb4 46px 92px)", 3: "repeating-linear-gradient(90deg,#3a2a9a 0 46px,#7ef0ff55 46px 92px)" }[DIR];
  const pack = (t, prix, contenu, img, extra = "") => `<div class="boite" style="position:relative;display:flex;flex-direction:column;gap:8px">${extra}
      <div class="moyen">${t}</div>
      <img src="${img}" style="height:120px;object-fit:contain">
      <ul class="petit" style="padding-left:18px">${contenu.map(c => `<li>${c}</li>`).join("")}</ul>
      <div class="lig2" style="margin-top:auto;justify-content:space-between"><span class="exemple">Prix : ${prix}</span><span class="bt">Voir</span></div></div>`;
  return `<div class="fondjeu"></div><div class="voile"></div>
  <div class="cadre" style="left:60px;right:60px;top:56px;bottom:40px;padding:70px 26px 22px">
    <div style="position:absolute;left:0;right:0;top:0;height:40px;background:${tente};clip-path:polygon(0 0,100% 0,100% 70%,97.5% 100%,95% 70%,92.5% 100%,90% 70%,87.5% 100%,85% 70%,82.5% 100%,80% 70%,77.5% 100%,75% 70%,72.5% 100%,70% 70%,67.5% 100%,65% 70%,62.5% 100%,60% 70%,57.5% 100%,55% 70%,52.5% 100%,50% 70%,47.5% 100%,45% 70%,42.5% 100%,40% 70%,37.5% 100%,35% 70%,32.5% 100%,30% 70%,27.5% 100%,25% 70%,22.5% 100%,20% 70%,17.5% 100%,15% 70%,12.5% 100%,10% 70%,7.5% 100%,5% 70%,2.5% 100%,0 70%);opacity:.95"></div>
    ${titre("Marché royal", 6)}${fermer}
    <div class="lig2" style="margin-bottom:14px"><span class="puce on">Packs</span><span class="puce">Apparences de base</span><span class="puce">Selles</span><span class="puce">Boosts</span><span class="puce">Pass de saison · futur</span>
      <span class="petit" style="margin-left:auto">Tous les achats sont facultatifs · tout s'obtient aussi en jouant · prix affichés avant l'achat</span></div>
    <div style="display:grid;grid-template-columns:1.25fr 1fr 1fr 1.35fr;gap:16px;height:calc(100% - 140px)">
      <div class="boite" style="position:relative;display:flex;flex-direction:column;gap:8px;border-width:3px;border-color:var(--accent)">
        <div class="etq" style="color:var(--accent)">Pack de démarrage · une seule fois</div>
        <div class="moyen" style="font-size:22px">Le nid du dresseur</div>
        <div class="lig2" style="justify-content:center"><img src="${D.ob}Oeuf_Feu.png" style="height:110px"><img src="${D.pd[COLL[5].id]}" style="height:120px"></div>
        <div class="petit"><b>Contenu exact :</b></div>
        <ul class="petit" style="padding-left:18px"><li>1 œuf Rare garanti (Feu)</li><li>1 dragon Rare : ${COLL[5].n}</li><li>Selle de cuir</li><li>15 000 pièces</li></ul>
        <div class="petit">Aucun avantage impossible à obtenir gratuitement.</div>
        <div class="lig2" style="margin-top:auto;justify-content:space-between"><span class="grand" style="font-size:24px">R$ —</span><span class="bt">Voir le détail</span></div>
        <div class="exemple">Prix à fixer après validation · aucun prix définitif dans cette maquette</div>
      </div>
      ${pack("Boost de production", "R$ — (à définir)", ["×2 production 30 min", "Se cumule avec la nuit", "Minuteur visible"], ICO("orb"))}
      ${pack("Selles", "pièces ou R$", ["Selle royale (pièces)", "Selle des cimes (R$ —)", "Même vitesse de base"], ICO("mount"))}
      <div class="boite" style="display:flex;flex-direction:column;gap:8px">
        <div class="etq">Apparence de base · aperçu 3D</div>
        <div style="flex:1;border-radius:var(--rayon);background:url(../maquettes/build/fond_base.jpg) center/cover;position:relative;min-height:220px">
          <span class="puce" style="position:absolute;left:8px;bottom:8px">⟲ Faire tourner</span></div>
        <div class="moyen">Citadelle d'obsidienne</div>
        <div class="petit">Décor seulement : aucun effet sur la production. Le vortex reste celui de ton stade de Rebirth.</div>
        <div class="lig2" style="justify-content:space-between"><span class="exemple">R$ — (à définir)</span><span class="bt b2">Essayer</span></div>
      </div>
    </div>
    <div class="boite" style="margin-top:14px;display:flex;gap:14px;align-items:center;opacity:.85">
      <span class="etq">Prochainement · fonctionnalités futures, non programmées</span>
      <span class="puce">Pass de saison</span><span class="puce">Événements</span><span class="puce">Récompenses d'arène</span><span class="puce">Activités entre amis</span>
    </div>
  </div>`;
}

// ------------------------------------------------------------------ AMÉLIORATIONS (forge)
function ameliorations() {
  const U = [
    ["strength", "Force", "Porter des œufs plus lourds", "14", "16", "4 820", true],
    ["speed", "Vitesse", "Distancer les gardiens", "21,6", "22,2", "12 300", true],
    ["lizard", "Lézards actifs", "Plus de lézards au travail", "4", "5", "38 000", false],
    ["dragon", "Emplacements", "Une dalle de plus pour un dragon", "12", "13", "95 000", false],
    ["egg", "Couveuses", "Faire éclore plus d'œufs à la fois", "3", "4", "Rebirth 6", false],
    ["orb", "Vente des orbes", "Chaque orbe vaut plus", "+40 %", "+45 %", "61 500", true],
  ];
  const lueur = { 1: "radial-gradient(ellipse at 50% 110%,#ff6a2a55,transparent 60%)", 2: "none", 3: "radial-gradient(ellipse at 50% 110%,#7ef0ff33,transparent 60%)" }[DIR];
  return `<div class="fondjeu"></div><div class="voile"></div>
  <div class="cadre" style="left:140px;right:140px;top:56px;bottom:40px;padding:44px 26px 22px">
    <div style="position:absolute;inset:0;background:${lueur};pointer-events:none"></div>
    ${titre("La forge", 4)}${fermer}
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px">
      ${U.map(([ic, t, d, a, n, p, ok]) => `<div class="boite" style="display:grid;grid-template-columns:78px 1fr auto;gap:14px;align-items:center">
        <div class="ico" style="width:72px;height:72px"><img src="${ICO(ic)}"></div>
        <div><div class="moyen">${t}</div><div class="petit">${d}</div>
          <div class="lig2" style="margin-top:6px;font:800 20px/1 var(--f-chiffre)"><span>${a}</span><span style="color:var(--accent)">➜</span><span style="color:var(--vert)">${n}</span></div></div>
        <div class="col" style="align-items:flex-end"><span class="bt ${ok ? "" : "off"}"><img src="${ICO("coin")}" style="width:20px">${p}</span></div></div>`).join("")}
    </div>
    <div class="boite" style="margin-top:14px;display:flex;gap:14px;align-items:center">
      <img src="${ICO("wild")}" style="width:44px">
      <div><div class="moyen" style="font-size:16px">Œuf Moyen « Accessible » (nids 2 et 3) : jusqu'au biome 4. Biome 5 : il faut 23,4 de vitesse (tu as 21,6).</div>
      <div class="petit">Même règle que le mot affiché sur l'œuf avant le vol. Estimation à pied, sans monture.</div></div>
    </div>
    <div class="etq" style="margin:16px 0 8px">Panneaux physiques dans le village et les bases (même contenu, sans ouvrir de menu)</div>
    <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:16px">
      ${[["strength", "FORCE", "14", "16", "4 820"], ["speed", "VITESSE", "21,6", "22,2", "12 300"], ["lizard", "LÉZARDS", "4", "5", "38 000"], ["egg", "COUVEUSES", "3", "4", "Rebirth 6"]].map(([ic, t, a, n, p]) => panneau(ic, t, a, n, p)).join("")}
    </div>
  </div>`;
}

function panneau(ic, t, a, n, p) {
  const st = { 1: ["linear-gradient(#5a4f46,#2a2522)", "4px solid #c9973f", "#ffe2a0", "#3a2410"], 2: ["linear-gradient(#a86e40,#6a3f24)", "4px solid #3d2212", "#fbe3b4", "#3d2212"], 3: ["linear-gradient(160deg,#2a3a8a,#141a40)", "3px solid #8fd8ff", "#fff", "#5a3aa8"] }[DIR];
  return `<div style="display:flex;flex-direction:column;align-items:center">
    <div style="width:100%;padding:12px 12px 10px;background:${st[0]};border:${st[1]};border-radius:var(--rayon);box-shadow:0 8px 0 ${st[3]},0 12px 18px #0009;color:${st[2]};text-align:center;position:relative">
      <div style="font:800 15px/1 var(--f-titre);letter-spacing:.12em">${t}</div>
      <div class="lig2" style="justify-content:center;margin:8px 0"><img src="${ICO(ic)}" style="width:44px;height:44px"><span style="font:800 24px/1 var(--f-chiffre)">${a}<span style="color:var(--accent)"> ➜ </span><span style="color:var(--vert)">${n}</span></span></div>
      <div style="font:700 15px/1 var(--f-chiffre)"><img src="${ICO("coin")}" style="width:18px;vertical-align:-3px"> ${p}</div>
      <div style="font:600 11px/1 var(--f-texte);opacity:.8;margin-top:6px">[E] / toucher · améliorer</div>
    </div>
    <div style="width:14px;height:34px;background:${st[3]};box-shadow:inset 0 0 0 2px #0004"></div></div>`;
}

// ------------------------------------------------------------------ REBIRTH
function rebirth() {
  const st = 4, R = 200, cx = 260, cy = 270;
  const noeuds = Array.from({ length: 12 }, (_, i) => {
    const a = -Math.PI / 2 + i * Math.PI * 2 / 12, x = cx + R * Math.cos(a), y = cy + R * Math.sin(a);
    const fait = i < st, cour = i === st;
    return `<div style="position:absolute;left:${x - 26}px;top:${y - 26}px;width:52px;height:52px;border-radius:50%;display:grid;place-items:center;font-size:26px;
      background:${fait ? "radial-gradient(circle,#fff6,transparent 70%)," + (DIR == 2 ? "#b0402a" : "#2a3a8a") : DIR == 2 ? "#e6d2a8" : "#1118"};border:3px solid ${cour ? "var(--accent)" : fait ? RUNE_C : "#8886"};
      box-shadow:${cour ? "0 0 22px var(--accent)" : fait && DIR != 2 ? "0 0 12px " + RUNE_C : "none"}">${rune(i, fait || cour ? (DIR == 2 ? (fait ? "#fff3dc" : "#8a3a20") : RUNE_C) : "#8888")}
      <span style="position:absolute;top:56px;font:700 11px/1 var(--f-chiffre);color:var(--texte-doux);white-space:nowrap">${i + 1}</span></div>`;
  }).join("");
  const cosmos = { 1: "radial-gradient(circle at 50% 50%,#ff9a3c44,transparent 55%)", 2: "radial-gradient(circle at 50% 50%,#b0402a22,transparent 60%)", 3: "radial-gradient(circle at 50% 50%,#b98cff55,transparent 55%),radial-gradient(circle at 30% 30%,#7ef0ff33,transparent 40%)" }[DIR];
  return `<div class="fondjeu"></div><div class="voile"></div>
  <div class="cadre" style="left:60px;right:60px;top:56px;bottom:40px;padding:44px 26px 22px">
    ${titre("Rebirth · stade 4 → 5", 8)}${fermer}
    <div style="display:grid;grid-template-columns:540px 1fr;gap:20px;height:100%">
      <div style="position:relative;background:${cosmos};border-radius:50%">
        <svg style="position:absolute;left:0;top:0" width="540" height="560"><circle cx="${cx}" cy="${cy}" r="${R}" fill="none" stroke="${RUNE_C}" stroke-opacity=".45" stroke-width="2" stroke-dasharray="4 8"/>
        <circle cx="${cx}" cy="${cy}" r="${R - 70}" fill="none" stroke="${RUNE_C}" stroke-opacity=".25" stroke-width="1"/></svg>
        ${noeuds}
        <div style="position:absolute;left:${cx - 90}px;top:${cy - 90}px;width:180px;height:180px;border-radius:50%;display:grid;place-items:center;text-align:center;
          background:radial-gradient(circle,${DIR == 2 ? "#fff6e0" : "#ffffff22"},transparent 70%)"><div><div class="etq">Biome à conquérir</div><div class="moyen" style="font-size:22px">Marais<br>des brumes</div><div class="petit">biome 5</div></div></div>
      </div>
      <div class="col">
        <div class="boite"><div class="etq">Condition</div><div class="moyen" style="margin:6px 0">Faire éclore 2 dragons d'œufs du biome 5</div>
          <div class="barre"><i style="width:50%"></i></div><div class="petit" style="margin-top:6px">1 / 2 · toutes les tailles d'œufs comptent · simulation V6, prix non fixés</div></div>
        <div class="boite"><div class="etq">Ce que tu gagnes</div>
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:6px 14px;margin-top:8px" class="petit">
            <div>✦ Vortex et base du stade 5</div><div>✦ Lézard actif +1</div><div>✦ Décoration exclusive « Lanternes des brumes »</div><div>✦ Production ×3 → ×3,5 (provisoire)</div></div></div>
        <div class="boite"><div class="etq">Ce qui repart à zéro</div><div class="petit" style="margin-top:6px">Pièces et améliorations de la forge. <b>Gardés :</b> tous tes dragons, lézards, montures, selles, favoris et la collection.</div></div>
        <div class="boite" style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
          <div><div class="etq">Aujourd'hui</div><div style="height:120px;border-radius:var(--rayon);background:url(../maquettes/build/fond_base.jpg) center/cover;margin-top:6px"></div></div>
          <div><div class="etq">Après la transformation</div><div style="height:120px;border-radius:var(--rayon);background:url(../maquettes/build/fond_base.jpg) center/cover;margin-top:6px;filter:hue-rotate(${DIR == 2 ? 70 : 200}deg) saturate(1.3) brightness(.9)"></div></div>
        </div>
        <div class="lig2" style="margin-top:auto;justify-content:flex-end"><span class="petit">Confirmation demandée avant le Rebirth</span><span class="bt off" style="font-size:18px;padding:14px 26px">Renaître (1 dragon manquant)</span></div>
      </div>
    </div>
  </div>`;
}

// ------------------------------------------------------------------ CHARTE (palette, typo, icônes, boutons)
function charte() {
  const pal = { 1: [["Pierre", "#3a3836"], ["Charbon", "#1c1917"], ["Bronze", "#6e4a1c"], ["Or forgé", "#c9973f"], ["Braise", "#ffb43c"], ["Feu", "#ff6a2a"], ["Parchemin", "#f4e9d4"], ["Mousse", "#8fd46b"]],
    2: [["Parchemin", "#efdcb4"], ["Vélin", "#f6e8c8"], ["Cuir", "#6a3f24"], ["Encre", "#3a2414"], ["Cuivre", "#b0784a"], ["Sceau", "#b0402a"], ["Émeraude", "#2f7a4f"], ["Sépia", "#7a5a40"]],
    3: [["Nuit", "#0b0f24"], ["Saphir", "#2a3a8a"], ["Améthyste", "#5a3aa8"], ["Givre", "#8fd8ff"], ["Lueur", "#7ef0ff"], ["Or clair", "#ffd66b"], ["Nacre", "#eef3ff"], ["Jade", "#7ef0a8"]] }[DIR];
  const typo = { 1: ["Titres : Constantia (Roblox : Garamond / Merriweather)", "Texte : Segoe UI (Roblox : Builder Sans)", "Chiffres : Bahnschrift (Roblox : Builder Sans Bold)"],
    2: ["Titres : Palatino italique (Roblox : Garamond / Fantasy)", "Texte : Palatino (Roblox : Merriweather)", "Chiffres : Georgia (Roblox : Merriweather Bold)"],
    3: ["Titres : Bahnschrift capitales (Roblox : Michroma / Builder Sans ExtraBold)", "Texte : Segoe UI (Roblox : Builder Sans)", "Chiffres : Bahnschrift (Roblox : Builder Sans Bold)"] }[DIR];
  const ics = ["dragon", "lizard", "egg", "upgrade", "index", "rebirth", "coin", "orb", "mount", "fusion", "home", "settings"];
  return `<div class="fondjeu" style="filter:brightness(.35)"></div>
  <div class="cadre" style="left:40px;right:40px;top:50px;bottom:24px;padding:44px 26px 20px">
    ${titre("Charte · " + NOMS[DIR], 1)}
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:16px">
      <div class="boite"><div class="etq">Palette</div><div style="display:grid;grid-template-columns:repeat(8,1fr);gap:8px;margin-top:8px">
        ${pal.map(([n, c]) => `<div style="text-align:center"><div style="height:56px;border-radius:var(--rayon);background:${c};border:2px solid #0005"></div><div class="petit" style="font-size:11px;margin-top:4px">${n}<br>${c}</div></div>`).join("")}</div>
        <div class="etq" style="margin-top:12px">Raretés (inchangées : lisibilité et daltonisme)</div>
        <div style="display:flex;flex-wrap:wrap;gap:6px;margin-top:6px">${D.raretes.map(r => `<span class="rar" style="background:${r.color};color:${RT(r.color)};${clair(r.color) ? "" : "box-shadow:0 0 0 1px #fff8"}">${r.name}</span>`).join("")}</div></div>
      <div class="boite"><div class="etq">Typographie</div>
        <div style="font:700 34px/1.1 var(--f-titre);margin:8px 0">Escape With a Dragon</div>
        <div style="font:500 16px/1.4 var(--f-texte)">Un œuf Moyen du biome 4 est accessible : prends-le avant la nuit.</div>
        <div style="font:800 28px/1.2 var(--f-chiffre);color:var(--accent)">1 840 000 · 12,4 k/s</div>
        <div class="petit" style="margin-top:6px">${typo.join("<br>")}</div></div>
      <div class="boite"><div class="etq">Icônes (cadre propre à la direction)</div>
        <div style="display:grid;grid-template-columns:repeat(6,1fr);gap:14px 8px;margin-top:10px;justify-items:center">
        ${ics.map(i => `<div class="ico" style="width:64px;height:64px"><img src="${ICO(i)}" style="width:38px;height:38px"></div>`).join("")}</div>
        <div class="lig2" style="margin-top:12px">${Array.from({ length: 12 }, (_, i) => `<span style="font-size:26px">${rune(i, RUNE_C)}</span>`).join("")}</div>
        <div class="petit">Runes originales (traits simples, aucun alphabet réel).</div></div>
      <div class="boite"><div class="etq">Boutons et états</div>
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:18px 12px;margin-top:12px;justify-items:start">
          <div><span class="bt">Améliorer</span><div class="petit" style="margin-top:8px">normal</div></div>
          <div><span class="bt survol">Améliorer</span><div class="petit" style="margin-top:8px">survol PC</div></div>
          <div><span class="bt presse">Améliorer</span><div class="petit" style="margin-top:8px">clic / toucher</div></div>
          <div><span class="bt manette">Améliorer</span><div class="petit" style="margin-top:8px">sélection manette</div></div>
          <div><span class="bt off">Améliorer</span><div class="petit" style="margin-top:8px">indisponible</div></div>
          <div><span class="bt ok">✓ Acheté</span><div class="petit" style="margin-top:8px">confirmation</div></div>
          <div><span class="bt b2">Annuler</span><div class="petit" style="margin-top:8px">secondaire</div></div>
          <div class="fermer" style="position:static">✕</div>
          <div><span class="puce on">Filtre actif</span> <span class="puce">Filtre</span></div>
        </div></div>
      <div class="boite" style="grid-column:1/3"><div class="etq">Animations courtes et sons d'interface</div>
        <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:6px 18px;margin-top:8px" class="petit">
          ${[["Clic / toucher", "80 ms, léger écrasement"], ["Survol PC", "120 ms, lueur"], ["Sélection manette", "contour net, sans délai"], ["Ouverture / fermeture", "180 / 140 ms, jamais bloquant"],
             ["Achat confirmé", "0,4 s, sceau + son"], ["Amélioration réussie", "0,6 s, étincelles"], ["Équiper un dragon", "0,3 s, pastille « Équipé »"], ["Fusion", "1,2 s, passable"],
             ["Éclosion", "2,5 s, passable d'un toucher"], ["Rebirth", "4 s, passable, avant/après"], ["Sons", SONS], ["Option « réduire les animations »", "coupe les effets lumineux et raccourcit tout à 0,1 s"]]
            .map(([a, b]) => `<div><b style="color:var(--texte)">${a}</b> · ${b}</div>`).join("")}
        </div></div>
    </div>
  </div>`;
}
const SONS = { 1: "enclume, métal, braise", 2: "page, plume, sceau de cire", 3: "carillon de cristal, souffle" }[DIR];

const ECRANS = { hud, inventaire, boutique, ameliorations, rebirth, charte };
E.innerHTML = ECRANS[ECR]() + `<div class="legende">Maquette phase 2 — direction ${DIR} « ${NOMS[DIR]} » · ${ECR} · ${FMT === "tel" ? "téléphone" : "PC"} · portraits et fond = vrais rendus du jeu ; prix non définitifs ; non intégré</div>`;
Promise.all([...document.images].map(i => i.decode().catch(() => 0))).then(() => (document.body.dataset.pret = "1"));
