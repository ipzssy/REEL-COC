// Phase 2 — maquettes V2 « Royaume draconique » (aucune intégration dans le jeu, aucun prix fixé).
// ?e=hud|inventaire|boutique|ameliorations|rebirth|icones|charte  &f=pc|tel
const Q = new URLSearchParams(location.search);
const ECR = Q.get("e") || "hud", FMT = Q.get("f") || "pc", TEL = FMT === "tel";
const E = document.getElementById("ecran");
E.style.setProperty("--grain", GRAIN);
E.classList.add(FMT);
const FOND = n => `../maquettes/build/fond_${n}.jpg`;
const RN = Object.fromEntries(D.raretes.map(r => [r.id, r.name]));
const RC = Object.fromEntries(D.raretes.map(r => [r.id, r.color]));
const MN = Object.fromEntries(D.mutations.map(m => [m.id, m.name]));
const MC = { Or: "#ffc93a", Diamant: "#7ae8ff", ArcEnCiel: "#ff7af2", Radioactif: "#6aff3a", Galactique: "#6a5aff", Spectral: "#a8d8ff", Astral: "#d8a8ff" };
const nf = n => n >= 1e9 ? (n / 1e9).toFixed(2).replace(".", ",") + " Md" : n >= 1e6 ? (n / 1e6).toFixed(2).replace(".", ",") + " M" : n >= 1e4 ? Math.round(n / 1e3) + " k" : Math.round(n).toLocaleString("fr-FR");
const ids = Object.keys(D.dragons);
const parRar = r => ids.filter(i => D.dragons[i].r === r);
const pick = (r, k) => parRar(r)[k % Math.max(1, parRar(r).length)];

// échantillon de collection : vraies espèces et vrais portraits du jeu ; mutations appliquées au portrait
const COLL = [
  ["Mythique", 0, 24, "Galactique"], ["Legendaire", 1, 30, "Or"], ["Epique", 0, 22, "Diamant"], ["Rare", 4, 12, "ArcEnCiel"],
  ["Divin", 0, 7, "Normal"], ["Cosmique", 1, 9, "Astral"], ["PeuCommun", 1, 8, "Radioactif"], ["Commun", 0, 5, "Normal"],
  ["Celeste", 0, 4, "Normal"], ["Transcendant", 0, 3, "Spectral"], ["Secret", 0, 2, "Normal"], ["Primordial", 0, 1, "Normal"],
].map(([r, k, niv, mut], i) => {
  const id = pick(r, k), d = D.dragons[id];
  const mm = D.mutations.find(m => m.id === mut)?.mult || 1;
  return { id, n: d.n, r, niv, mut, prod: d.prod * D.raretes.find(x => x.id === r).productionMult * (1 + (niv - 1) * 0.12) * mm, eq: i < 7, fav: i === 0 || i === 2, prot: i < 2 };
});

function portrait(id, mut, cls = "") {
  const src = D.pd[id];
  if (!mut || mut === "Normal") return `<img class="por ${cls}" src="${src}">`;
  return `<div class="mutw m-${mut} ${cls}"><img class="por" src="${src}"><div class="surc" style="-webkit-mask-image:url('${src}')"></div></div>`;
}
const badgeMut = (mut, petit) => mut && mut !== "Normal" ? `<span class="badgeMut" style="background:${MC[mut]};${petit ? "font-size:12px" : ""}">${icone("mutation", petit ? 18 : 22)}${MN[mut]}</span>` : "";
function carte(d, opt = {}) {
  return `<div class="carte r-${d.r} ${d.eq ? "equipe" : ""} ${opt.sel ? "sel" : ""}" style="${opt.style || ""}">
    <div class="fondC"></div>${cimier(d.r)}<div class="niv">${d.niv}</div>
    <div class="badges">${d.fav ? icone("favori", 30) : ""}${d.prot ? icone("cadenas", 28) : ""}</div>
    ${portrait(d.id, d.mut)}
    ${d.mut !== "Normal" ? `<div style="position:absolute;left:-6px;top:40px;z-index:2;transform:rotate(-8deg)">${badgeMut(d.mut, true)}</div>` : ""}
    <div class="nomC" style="${d.n.length > 13 ? "font-size:15px;-webkit-text-stroke-width:3px" : ""}">${d.n}</div><div class="prod">${icone("orbe", 18)}${nf(d.prod)}/s</div></div>`;
}
function panneau(o, contenu) {
  return `<div class="panneau" style="left:${o.x}px;top:${o.y}px;width:${o.w}px;height:${o.h}px">
    <div class="int ${o.matiere}" style="${o.pad != null ? "padding:" + o.pad : ""}">${contenu}</div>${coins(o.gemme || "#3ae0ff")}
    ${o.titre ? banniere(o.titre, o.bw || 520, o.teinte) : ""}${o.pointe === false ? "" : pointe(o.gemme)}
    ${o.fermer === false ? "" : `<div style="position:absolute;right:${TEL ? -14 : -30}px;top:${TEL ? -18 : -30}px;z-index:6">${icone("fermer", TEL ? 56 : 68)}</div>`}</div>`;
}
const pied = t => `<div class="pied">Maquette V2 — direction « Royaume draconique » · ${t} · portraits et fonds = vrais rendus du jeu · icônes et ornements originaux · prix non fixés · NON intégré</div>`;
const provisoire = (t, css) => `<div class="provisoire" style="${css}"><span>${t}</span></div>`;

// =================================================================== HUD
function hud() {
  if (TEL) {
    return `<div class="fond" style="background-image:url(${FOND("hud")})"></div>
    <div style="position:absolute;left:28px;top:10px;display:flex;gap:22px;transform:scale(.72);transform-origin:0 0">
      <div class="plaque">${icone("piece", 64)}1,84 M<span class="plus">+</span></div><div class="plaque">${icone("orbe", 60)}+12,4 k/s</div></div>
    <div style="position:absolute;right:10px;top:8px;display:flex;gap:10px;align-items:center">
      <div style="transform:scale(.72);transform-origin:100% 0;display:flex;gap:16px"><div class="plaque">${icone("jour", 58)}4:12</div></div>${icone("reglages", 46)}</div>
    <div style="position:absolute;left:50%;top:56px;transform:translateX(-50%);display:flex;align-items:center;gap:8px;padding:6px 14px 6px 8px;border-radius:20px;border:3px solid var(--contour);background:linear-gradient(#fff6dc,#e8c88a)">
      ${icone("quete", 30)}<span class="sombre" style="font-size:14px">Volcan : 2 dragons du biome</span><span class="t t-vert" style="font-size:16px;-webkit-text-stroke-width:3px">1/2</span></div>
    <div style="position:absolute;left:8px;top:62px;display:grid;grid-template-columns:repeat(2,64px);gap:8px 6px">
      ${ecusson("dragon", "Dragons", "#ff8a6a", "#a8141e", { taille: 62 })}${ecusson("oeuf", "Œufs", "#c9a2ff", "#5a2ab0", { taille: 62, pastille: 2 })}
      ${ecusson("ameliorer", "Forge", "#9ab4d0", "#2a3a5a", { taille: 62 })}${ecusson("rebirth", "Rebirth", "#e6a6ff", "#4a1496", { taille: 62 })}
      ${ecusson("boutique", "Marché", "#ffe98a", "#c06a08", { taille: 62 })}${ecusson("grimoire", "Plus", "#c98a5a", "#5a2a10", { taille: 62 })}</div>
    <div style="position:absolute;left:150px;bottom:24px;width:120px;height:120px;border-radius:50%;border:4px solid #fff8;background:radial-gradient(#0003,#0006)"><div style="position:absolute;left:34px;top:34px;width:52px;height:52px;border-radius:50%;background:#fffa;border:3px solid var(--contour)"></div></div>
    <div style="position:absolute;right:20px;bottom:22px;width:96px;height:96px;border-radius:50%;border:4px solid #fff8;background:#0005;display:grid;place-items:center" class="t">Saut</div>
    <div style="position:absolute;right:130px;bottom:58px">${ecusson("monture", "Monture", "#e8b070", "#7a3a12", { taille: 74 })}</div>
    <div style="position:absolute;left:50%;bottom:22px;transform:translateX(-50%) scale(.8)"><div class="plaque" style="padding-left:62px">${icone("sac", 60)}10 / 15</div></div>
    ${pied("HUD · téléphone 844×390 · cibles tactiles ≥ 52 px")}`;
  }
  const menu = [["dragon", "Dragons", "#ff8a6a", "#a8141e"], ["lezard", "Lézards", "#b8f56a", "#2a7a1a"], ["oeuf", "Œufs", "#c9a2ff", "#5a2ab0", 2], ["ameliorer", "Forge", "#9ab4d0", "#2a3a5a"],
    ["grimoire", "Grimoire", "#c98a5a", "#5a2a10"], ["rebirth", "Rebirth", "#e6a6ff", "#4a1496"], ["boutique", "Marché", "#ffe98a", "#c06a08"], ["bases", "Bases", "#8ad0ff", "#1f4fb0"]];
  return `<div class="fond" style="background-image:url(${FOND("hud")})"></div>
  <div style="position:absolute;left:34px;top:18px;display:flex;gap:30px">
    <div class="plaque">${icone("piece", 66)}1,84 M<span class="plus">+</span></div><div class="plaque">${icone("orbe", 62)}+12,4 k/s</div></div>
  <div style="position:absolute;right:20px;top:18px;display:flex;gap:30px;align-items:center">
    <div class="plaque">${icone("jour", 62)}Jour · 4:12</div>
    <div class="plaque" style="padding-left:62px">${medaillon(3, 70)}Stade 4</div>${icone("reglages", 58)}</div>
  <div style="position:absolute;left:50%;top:92px;transform:translateX(-50%);display:flex;align-items:center;gap:10px;padding:8px 22px 8px 12px;border-radius:22px;border:4px solid var(--contour);
    background:linear-gradient(#8a4ae0,#4a1496);box-shadow:inset 0 3px 0 #fff5,0 6px 0 #1a0838">${icone("oeuf", 44)}<span class="t" style="font-size:24px">Œuf Rare éclos : <span class="t-or">Lumivore</span> !</span>${icone("etoile", 30)}</div>
  <div style="position:absolute;left:18px;top:150px;display:grid;grid-template-columns:repeat(2,100px);gap:14px 10px">
    ${menu.map(([i, t, a, b, p]) => ecusson(i, t, a, b, { pastille: p })).join("")}</div>
  <div style="position:absolute;right:24px;bottom:44px;display:flex;gap:22px;align-items:flex-end">
    <div style="position:relative;width:330px;padding:18px 20px 16px;border-radius:12px;border:4px solid var(--contour);background:linear-gradient(#fff6dc,#ecd29c);box-shadow:inset 0 0 0 3px #c9a05a,0 8px 0 #5a3a12,0 12px 18px #0008">
      <div style="position:absolute;left:-14px;right:-14px;top:-14px;height:24px;border-radius:12px;border:4px solid var(--contour);background:linear-gradient(#e8c07a,#a87a3a)"></div>
      <div style="display:flex;gap:10px;align-items:center;margin-top:6px">${medaillon(4, 52)}<div><div class="sombre" style="font-size:14px;opacity:.75">PROCHAIN STADE · BIOME 6</div><div class="sombre" style="font-size:20px">Faire éclore 2 dragons du Volcan</div></div></div>
      <div class="barre" style="margin-top:10px"><i style="width:50%"></i></div>
      <div style="display:flex;justify-content:space-between;margin-top:6px"><span class="sombre petit">facultatif · à ton rythme</span><span class="t t-vert" style="font-size:20px;-webkit-text-stroke-width:4px">1 / 2</span></div></div>
    ${ecusson("monture", "Monture", "#e8b070", "#7a3a12", { taille: 120 })}</div>
  <div style="position:absolute;left:50%;bottom:40px;transform:translateX(-50%)"><div class="plaque" style="padding-left:66px">${icone("sac", 70)}Sac 10 / 15</div></div>
  ${pied("HUD · PC 1600×900")}`;
}

// =================================================================== INVENTAIRE (Antre des dragons)
function inventaire() {
  const sel = COLL[0], d = D.dragons[sel.id];
  const detail = (t) => `<div style="position:relative;height:100%;border-radius:18px;border:4px solid var(--contour);padding:${t ? 10 : 16}px;background:radial-gradient(ellipse at 50% 30%,#6a5aff55,#0000 60%),linear-gradient(#1c2a44,#101828);box-shadow:inset 0 3px 0 #fff3">
    <div class="grandpor" style="${t ? "width:96px;height:96px" : ""}">${portrait(sel.id, sel.mut, "")}</div>
    <div class="t" style="font-size:${t ? 20 : 32}px;text-align:center;margin-top:${t ? -4 : 0}px">${sel.n}</div>
    <div style="display:flex;justify-content:center;gap:8px;margin:${t ? 2 : 6}px 0 ${t ? 4 : 12}px;${t ? "transform:scale(.85)" : ""}"><span class="badgeMut" style="background:${RC[sel.r]}">${RN[sel.r]}</span>${badgeMut(sel.mut)}</div>
    ${t ? "" : `<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px">
      ${[["orbe", "Production", nf(sel.prod) + "/s"], ["vitesse", "Vol", d.speed], ["force", "Puissance", d.power], ["etoile", "Niveau", sel.niv + " / 30"]].map(([i, l, v]) => `<div style="display:flex;gap:8px;align-items:center;padding:6px 8px;border-radius:12px;background:#0006;border:2px solid #fff2">${icone(i, 34)}<div><div class="doux petit" style="opacity:.8">${l}</div><div class="t" style="font-size:21px;-webkit-text-stroke-width:4px">${v}</div></div></div>`).join("")}</div>`}
    <div style="display:flex;flex-direction:column;gap:${t ? 8 : 16}px;margin-top:${t ? 2 : 18}px">
      <span class="btn or" style="${t ? "min-height:46px;font-size:18px;padding:4px 10px 8px" : ""}">${icone("ameliorer", t ? 26 : 34)}Niv. ${sel.niv + 1} · ${icone("piece", t ? 24 : 30)} 2,4 M</span>
      <div style="display:flex;gap:10px"><span class="btn vert" style="flex:1;${t ? "min-height:46px;font-size:17px;padding:4px 8px 8px" : ""}">Retirer</span><span class="btn violet" style="flex:1;${t ? "min-height:46px;font-size:17px;padding:4px 8px 8px" : ""}">${icone("fusion", t ? 24 : 30)}Fusion</span></div></div></div>`;
  if (TEL) {
    return `<div class="fond" style="background-image:url(${FOND("base")})"></div><div class="voile"></div>
    ${panneau({ x: 20, y: 30, w: 790, h: 344, matiere: "antre", titre: "Antre des dragons", bw: 360, gemme: "#3ae0ff", pad: "10px", pointe: false }, `
      <div style="display:grid;grid-template-columns:1fr 250px;gap:10px;height:100%">
        <div><div style="display:flex;gap:6px;margin:8px 0 6px;transform:scale(.72);transform-origin:0 0">${["Tous", "Posés", "Favoris", "Rareté ▾"].map((o, i) => `<span class="onglet ${i ? "" : "actif"}">${o}</span>`).join("")}</div>
          <div style="display:grid;grid-template-columns:repeat(4,82px);gap:16px 22px;margin-top:4px;padding-left:12px">${COLL.slice(0, 8).map((c, i) => `<div style="width:82px;height:106px"><div style="transform:scale(.5);transform-origin:0 0">${carte(c, { sel: i === 0 })}</div></div>`).join("")}</div></div>
        ${detail(true)}</div>`)}
    ${pied("Inventaire · téléphone · cartes 80 px (2 rangées visibles, défilement), boutons ≥ 48 px")}`;
  }
  return `<div class="fond" style="background-image:url(${FOND("base")})"></div><div class="voile"></div>
  ${panneau({ x: 50, y: 64, w: 1500, h: 790, matiere: "antre", titre: "Antre des dragons", bw: 560, gemme: "#3ae0ff" }, `
    <div style="display:grid;grid-template-columns:1fr 380px;gap:22px;height:100%">
      <div style="display:flex;flex-direction:column">
        <div style="display:flex;gap:10px;align-items:flex-end;margin-top:26px">${["Tous (93)", "Posés", "Favoris", "Mutés", "Rareté ▾"].map((o, i) => `<span class="onglet ${i ? "" : "actif"}">${o}</span>`).join("")}
          <span style="margin-left:auto;display:flex;align-items:center;gap:8px;padding:6px 14px;border-radius:14px;background:#0006;border:3px solid #fff3">${icone("grimoire", 34)}<span class="doux">Rechercher…</span></span></div>
        <div style="display:grid;grid-template-columns:repeat(6,158px);gap:46px 14px;margin-top:40px;padding-left:10px">${COLL.map((c, i) => carte(c, { sel: i === 0 })).join("")}</div>
        <div style="margin-top:auto;display:grid;grid-template-columns:1fr 1fr 1fr;gap:16px">
          ${[["dragon", "Dragons posés", "7 / 21", 33], ["grimoire", "Collection", "38 / 93", 41], ["mutation", "Mutations vues", "5 / 7", 71]].map(([i, l, v, p]) => `<div style="display:flex;gap:10px;align-items:center;padding:8px 12px;border-radius:14px;background:#0007;border:3px solid #fff2">${icone(i, 46)}<div style="flex:1"><div style="display:flex;justify-content:space-between"><span class="doux">${l}</span><span class="t" style="font-size:20px;-webkit-text-stroke-width:4px">${v}</span></div><div class="barre" style="height:16px;margin-top:5px"><i style="width:${p}%"></i></div></div></div>`).join("")}</div></div>
      ${detail(false)}</div>`)}
  ${pied("Inventaire · PC 1600×900")}`;
}

// =================================================================== BOUTIQUE (Marché royal)
function auvent(w) {
  const n = Math.round(w / 64), id = "av" + (++_uid);
  let s = ""; for (let i = 0; i < n; i++) s += `<path d="M${i * 64} 0 H${i * 64 + 64} V44 Q${i * 64 + 32} 70 ${i * 64} 44 Z" fill="${i % 2 ? "#fff4dc" : "#d8283a"}" stroke="${CONTOUR}" stroke-width="4" stroke-linejoin="round"/>`;
  return `<svg width="${w}" height="78" viewBox="0 -4 ${n * 64} 78" preserveAspectRatio="none" style="position:absolute;left:0;top:0;z-index:2">${s}<rect x="0" y="-4" width="${n * 64}" height="14" fill="#8a4a1e" stroke="${CONTOUR}" stroke-width="4"/></svg>`;
}
function lanterne(x, y) { return `<svg style="position:absolute;left:${x}px;top:${y}px;z-index:3" width="36" height="64" viewBox="0 0 36 64"><path d="M18 0 V10" stroke="${CONTOUR}" stroke-width="3"/><ellipse cx="18" cy="38" rx="20" ry="20" fill="#ffd23c" opacity=".35"/><path d="M8 14 H28 L30 22 V48 L26 54 H10 L6 48 V22 Z" fill="#ffe98a" stroke="${CONTOUR}" stroke-width="3" stroke-linejoin="round"/><path d="M6 22 H30 M6 48 H30" stroke="#8a4a1e" stroke-width="4"/></svg>`; }
const PRODUITS = [
  { cat: "Pack · une fois par compte", nom: "Nid du dresseur", ill: () => `<div style="position:relative;width:256px;height:190px">${icone("oeuf", 110, "position:absolute;left:18px;top:30px")}<img src="${D.pd[pick("Rare", 2)]}" style="position:absolute;right:6px;top:6px;width:140px;filter:drop-shadow(0 4px 2px #0008)">${icone("monture", 76, "position:absolute;left:96px;bottom:2px")}</div>`,
    contenu: ["1 œuf Rare du biome 2", "1 selle de cuir", "15 000 pièces"], cond: "Une seule fois par compte. Tout son contenu s'obtient aussi en jouant.", fond: "#ffb84a" },
  { cat: "Dragon", nom: "Chêne-Ancien", ill: () => `<img src="${D.pd[pick("Rare", 1)]}" style="width:190px;filter:drop-shadow(0 6px 3px #0008)">`, rar: "Rare",
    contenu: ["Dragon Rare (Bois)", "Production identique à celle d'un dragon trouvé dans un œuf"], cond: "Aussi obtenable dans les œufs du biome 2.", fond: "#7ad06a" },
  { cat: "Selle · apparence", nom: "Selle des cimes", ill: () => `<div style="position:relative">${icone("selleCimes", 160)}<svg width="40" height="40" viewBox="-20 -20 40 40" style="position:absolute;right:-6px;top:4px">${eclat(0, 0, 14, "#fff")}</svg></div>`,
    contenu: ["Apparence de selle", "Même vitesse que la selle de base"], cond: "Apparence seulement : aucun effet sur la vitesse.", fond: "#7ac8ff" },
  { cat: "Apparence de base", nom: "Citadelle d'obsidienne", ill: () => `<div style="position:relative">${icone("citadelle", 165)}</div>`,
    contenu: ["Murs, sol et bannières de la base", "Le vortex reste celui de ton stade"], cond: "Décor seulement : aucun effet sur la production.", fond: "#b07aff" },
  { cat: "Objet", nom: "Élixir de récolte", ill: () => `<div style="position:relative">${icone("potion", 140)}${icone("eclair", 56, "position:absolute;right:-20px;top:0")}</div>`,
    contenu: ["Production ×2 pendant 30 min", "Minuteur visible, se cumule avec la nuit"], cond: "Effet temporaire. Les mêmes élixirs se gagnent en jouant.", fond: "#ff8a6a" },
];
function produit(p, w, h, tel) {
  return `<div style="position:relative;width:${w}px;height:${h}px;border-radius:20px;border:4px solid var(--contour);background:linear-gradient(#a8743e,#6e4724);padding:8px;box-shadow:inset 0 3px 0 #fff6,0 8px 0 #3a2210,0 12px 16px #0007">
    <div style="position:absolute;left:30px;top:-18px;width:8px;height:22px;background:#3a2210;border-radius:3px"></div><div style="position:absolute;right:30px;top:-18px;width:8px;height:22px;background:#3a2210;border-radius:3px"></div>
    <div style="height:100%;border-radius:14px;background:linear-gradient(#fff6dc,#f0d8a8);border:3px solid var(--contour);display:flex;flex-direction:column;overflow:hidden">
      <div style="height:${tel ? 104 : 196}px;flex:none;display:grid;place-items:center;overflow:hidden;background:radial-gradient(ellipse at 50% 60%,${p.fond},#0000 70%),radial-gradient(ellipse at 50% 120%,#0004,#0000 60%);border-bottom:3px solid #c9a05a"><div style="zoom:${tel ? 0.55 : 1}">${p.ill()}</div></div>
      <div style="padding:${tel ? "4px 8px" : "8px 12px"};flex:1;display:flex;flex-direction:column">
        <div class="sombre" style="font-size:${tel ? 10 : 13}px;opacity:.7;text-transform:uppercase;letter-spacing:.5px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${p.cat}</div>
        <div class="t" style="font-size:${tel ? 17 : 25}px;margin:2px 0 ${tel ? 2 : 6}px;color:#ffe98a;${tel ? "-webkit-text-stroke-width:4px;line-height:1.05" : ""}">${p.nom}</div>
        ${tel ? "" : `<div class="sombre" style="font-size:15px;line-height:1.35">${p.contenu.map(c => `<div style="display:flex;gap:6px">${icone("etoile", 16)}<span>${c}</span></div>`).join("")}</div>
        <div class="sombre" style="font-size:13px;margin-top:6px;padding:5px 8px;border-radius:8px;background:#c9a05a44;font-weight:700">${p.cond}</div>`}
        ${tel ? `<div style="margin-top:auto"><div style="display:flex;align-items:baseline;gap:6px"><span class="t" style="font-size:20px;color:#8dff6a;-webkit-text-stroke-width:4px">R$ —</span><span class="sombre" style="font-size:11px">prix non fixé</span></div>
          <span class="btn vert" style="width:100%;min-height:44px;font-size:18px;padding:4px 10px 8px;margin-top:4px">Détails</span></div>`
        : `<div style="margin-top:auto;display:flex;align-items:center;justify-content:space-between;gap:6px">
          <div><div class="t" style="font-size:30px;color:#8dff6a">R$ —</div><div class="sombre" style="font-size:12px">prix non fixé</div></div>
          <span class="btn vert" style="font-size:21px">Détails</span></div>`}</div></div></div>`;
}
function boutique() {
  if (TEL) {
    return `<div class="fond" style="background-image:url(${FOND("hud")})"></div><div class="voile"></div>
    ${panneau({ x: 20, y: 30, w: 790, h: 344, matiere: "marche", titre: "Marché royal", bw: 330, gemme: "#ffd23c", teinte: ["#ffd86a", "#c86a0a", "#6a3000"], pad: "0", pointe: false }, `${auvent(796)}
      <div style="display:grid;grid-template-columns:120px 1fr;gap:10px;height:100%;padding:72px 10px 10px">
        <div style="display:flex;flex-direction:column;gap:8px">${["Tout", "Dragons", "Selles", "Bases", "Objets"].map((o, i) => `<span class="onglet ${i ? "" : "actif"}" style="height:40px;font-size:17px;border-radius:12px;justify-content:center">${o}</span>`).join("")}</div>
        <div style="display:flex;gap:14px">${PRODUITS.slice(0, 3).map(p => produit(p, 184, 262, true)).join("")}</div></div>`)}
    ${pied("Marché royal · téléphone")}`;
  }
  return `<div class="fond" style="background-image:url(${FOND("hud")})"></div><div class="voile"></div>
  ${panneau({ x: 40, y: 64, w: 1520, h: 790, matiere: "marche", titre: "Marché royal", bw: 520, gemme: "#ffd23c", teinte: ["#ffd86a", "#c86a0a", "#6a3000"], pad: "0" }, `${auvent(1492)}${lanterne(24, 64)}${lanterne(1430, 64)}
    <div style="padding:84px 24px 18px;height:100%;display:flex;flex-direction:column">
      <div style="display:flex;gap:10px;align-items:flex-end;padding-left:56px">${["À la une", "Dragons", "Selles", "Apparences de base", "Objets"].map((o, i) => `<span class="onglet ${i ? "" : "actif"}">${o}</span>`).join("")}</div>
      <div style="display:flex;gap:22px;margin-top:30px">${PRODUITS.map(p => produit(p, 274, 520)).join("")}</div>
      <div style="margin-top:auto;display:flex;align-items:center;gap:14px;padding:10px 16px;border-radius:14px;border:3px solid var(--contour);background:linear-gradient(#fff6dc,#e8c88a)">
        ${icone("bouclier", 44)}<div class="sombre" style="font-size:17px">Tous les achats sont facultatifs · chaque objet s'obtient aussi en jouant · prix, contenu et conditions affichés avant l'achat · aucun compte à rebours, aucune offre limitée</div></div></div>`)}
  ${pied("Marché royal · PC")}`;
}

// =================================================================== AMÉLIORATIONS (La forge)
const AMEL = [
  ["force", "Force", "Porter des œufs plus lourds", 7, 50, "14", "16", "4 820", "ok"],
  ["vitesse", "Vitesse", "Distancer les gardiens", 9, 30, "21,6", "22,2", "12 300", "ok"],
  ["lezard", "Lézards actifs", "Plus de lézards au travail", 3, 9, "4", "5", "38 000", "cher"],
  ["dragon", "Emplacements", "Une dalle de plus pour un dragon", 12, 21, "12", "13", "95 000", "cher"],
  ["incubateur", "Couveuses", "Faire éclore plus d'œufs à la fois", 3, 6, "3", "4", "Rebirth 6", "verrou"],
  ["orbe", "Vente des orbes", "Chaque orbe vaut plus", 8, 40, "+40 %", "+45 %", "61 500", "ok"],
];
function plaqueForge([ic, t, d, niv, max, a, n, p, etat], tel) {
  const pips = Array.from({ length: 10 }, (_, i) => `<i style="flex:1;height:10px;border-radius:3px;border:2px solid var(--contour);background:${i < Math.round(niv / max * 10) ? "linear-gradient(#ffe98a,#e08a0a)" : "#1a1416"}"></i>`).join("");
  const rivet = (css) => `<span style="position:absolute;${css};width:12px;height:12px;border-radius:50%;background:radial-gradient(circle at 35% 35%,#fff,#9aa6b4 40%,#3a4048);border:2px solid var(--contour)"></span>`;
  return `<div style="position:relative;display:grid;grid-template-columns:${tel ? "56px 1fr" : "96px 1fr auto"};gap:${tel ? "4px 10px" : "16px"};align-items:center;padding:${tel ? "8px 12px 10px" : "14px 18px"};border-radius:16px;border:4px solid var(--contour);
    background:linear-gradient(#6a6e7a,#3e414c 60%,#2c2e36);box-shadow:inset 0 3px 0 #fff4,inset 0 -4px 0 #0006,0 6px 0 #0a0a0e,0 10px 14px #0008;${etat === "verrou" ? "filter:saturate(.4) brightness(.85)" : ""}">
    ${rivet("left:6px;top:6px")}${rivet("right:6px;top:6px")}${rivet("left:6px;bottom:6px")}${rivet("right:6px;bottom:6px")}
    <div style="width:${tel ? 56 : 96}px;height:${tel ? 56 : 96}px;border-radius:50%;display:grid;place-items:center;background:radial-gradient(#ff9a3a66,#0000 70%),#1a1416;border:4px solid var(--contour);box-shadow:inset 0 0 0 3px #ffcf4a">${icone(ic, tel ? 40 : 70)}</div>
    <div><div style="display:flex;align-items:baseline;gap:10px"><span class="t" style="font-size:${tel ? 19 : 28}px">${t}</span><span class="doux petit">niv. ${niv} / ${max}</span></div>
      ${tel ? "" : `<div class="doux" style="font-size:16px;opacity:.9;margin:2px 0 6px">${d}</div>`}
      <div style="display:flex;gap:3px;max-width:240px;margin:${tel ? 4 : 0}px 0">${pips}</div>
      <div style="display:flex;align-items:center;gap:10px;margin-top:${tel ? 2 : 6}px"><span class="t" style="font-size:${tel ? 19 : 27}px">${a}</span>
        <svg width="34" height="22" viewBox="0 0 34 22"><path d="M2 11 H24 M18 3 L30 11 L18 19" fill="none" stroke="${CONTOUR}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M2 11 H24 M18 3 L30 11 L18 19" fill="none" stroke="#ffd23c" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></svg>
        <span class="t t-vert" style="font-size:${tel ? 20 : 30}px">${n}</span></div></div>
    ${etat === "verrou" ? `<span class="btn off" style="${tel ? "grid-column:1 / -1;min-height:44px;font-size:17px" : ""}">${icone("cadenas", tel ? 26 : 32)}${p}</span>`
      : `<span class="btn ${etat === "ok" ? "or" : "off"}" style="${tel ? "grid-column:1 / -1;min-height:44px;font-size:18px;padding:3px 12px 7px" : "font-size:25px"}">${icone("piece", tel ? 26 : 36)}${p}</span>`}</div>`;
}
function ameliorations() {
  if (TEL) {
    return `<div class="fond" style="background-image:url(${FOND("base")})"></div><div class="voile"></div>
    ${panneau({ x: 20, y: 30, w: 790, h: 344, matiere: "forge", titre: "La forge", bw: 300, gemme: "#ff7a2a", teinte: ["#9aa6b4", "#4a5060", "#1a1c24"], pad: "22px 14px 8px", pointe: false }, `
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px 14px">${AMEL.slice(0, 4).map(u => plaqueForge(u, true)).join("")}</div>
      <div class="doux" style="text-align:center;margin-top:4px;font-size:12px">▼ faire glisser : Couveuses, Vente des orbes</div>`)}
    ${pied("La forge · téléphone")}`;
  }
  return `<div class="fond" style="background-image:url(${FOND("base")})"></div><div class="voile"></div>
  ${panneau({ x: 70, y: 64, w: 1460, h: 790, matiere: "forge", titre: "La forge", bw: 460, gemme: "#ff7a2a", teinte: ["#9aa6b4", "#4a5060", "#1a1c24"], pad: "44px 26px 22px" }, `
    <div style="display:flex;justify-content:flex-end;gap:10px;align-items:center;margin:-6px 0 16px"><span class="doux" style="margin-right:6px">Acheter :</span>${["×1", "×5", "×10", "Max"].map((o, i) => `<span class="onglet ${i ? "" : "actif"}" style="height:44px;border-radius:14px">${o}</span>`).join("")}</div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:24px 26px">${AMEL.map(u => plaqueForge(u, false)).join("")}</div>
    <div style="margin-top:22px;display:grid;grid-template-columns:auto 1fr;gap:16px;align-items:center;padding:14px 18px;border-radius:16px;border:4px solid var(--contour);background:linear-gradient(#fff6dc,#e8c88a)">
      ${icone("sauvage", 62)}<div><div class="sombre" style="font-size:19px">Œuf Moyen « Accessible » jusqu'au biome 4 · biome 5 : il faut 23,4 de vitesse (tu as 21,6)</div>
      <div class="sombre" style="font-size:15px;opacity:.8">Même règle que le mot affiché sur l'œuf avant le vol · estimation à pied, sans monture</div></div></div>`)}
  ${pied("La forge · PC")}`;
}

// =================================================================== REBIRTH (Autel des stades)
function vortexApercu(i, t) {
  const [, c1, c2] = STADES[i], id = "vx" + (++_uid);
  return `<svg width="${t}" height="${t}" viewBox="-60 -60 120 120"><defs>${rad(id, [[0, "#fff"], [0.2, c1], [0.7, c2], [1, c2, 0]], 0.5, 0.5, 0.5)}</defs>
    <circle r="58" fill="url(#${id})"/>${[0, 60, 120, 180, 240, 300].map(a => `<path d="M0 0 C0 -24 26 -34 44 -18" fill="none" stroke="#fff" stroke-width="4" opacity=".55" stroke-linecap="round" transform="rotate(${a})"/>`).join("")}<circle r="9" fill="#fff"/></svg>`;
}
function roue(st, R, t) {
  const cx = R + t / 2 + 20, cy = R + t / 2 + 20;
  const pts = STADES.map((_, i) => { const a = -Math.PI / 2 + i * Math.PI * 2 / 12; return [cx + R * Math.cos(a), cy + R * Math.sin(a)]; });
  return `<div style="position:relative;width:${cx * 2}px;height:${cy * 2}px">
    <svg style="position:absolute;inset:0" width="${cx * 2}" height="${cy * 2}"><circle cx="${cx}" cy="${cy}" r="${R}" fill="none" stroke="${CONTOUR}" stroke-width="14"/><circle cx="${cx}" cy="${cy}" r="${R}" fill="none" stroke="#5a4a7a" stroke-width="8"/>
      <path d="M${cx} ${cy - R} A${R} ${R} 0 0 1 ${pts[st][0]} ${pts[st][1]}" fill="none" stroke="#ffd23c" stroke-width="8" stroke-linecap="round"/>
      <circle cx="${cx}" cy="${cy}" r="${R - t * 0.9}" fill="#0005" stroke="#ffcf4a55" stroke-width="2" stroke-dasharray="3 7"/></svg>
    ${pts.map(([x, y], i) => `<div style="position:absolute;left:${x - t / 2}px;top:${y - t / 2}px;width:${t}px;height:${t}px;${i === st ? "filter:drop-shadow(0 0 14px #ffd23c) drop-shadow(0 0 6px #fff);transform:scale(1.25)" : ""}">${medaillon(i, t, i <= st ? "fait" : "verrou")}
      ${t > 50 ? `<div style="position:absolute;left:50%;top:${t - 4}px;transform:translateX(-50%);text-align:center;white-space:nowrap"><div class="t" style="font-size:15px;-webkit-text-stroke-width:3px;${i > st ? "color:#c8c8d8" : ""}">${i + 1}. ${BIOME_STADE(i)}</div></div>` : ""}</div>`).join("")}
    <div style="position:absolute;left:${cx - R * 0.55}px;top:${cy - R * 0.55}px;width:${R * 1.1}px;height:${R * 1.1}px;display:grid;place-items:center;text-align:center">
      <div><div class="doux" style="font-size:${t > 50 ? 15 : 11}px">STADE ${st} → ${st + 1}</div><div style="display:flex;align-items:center;justify-content:center;gap:4px">${vortexApercu(st - 1, t > 50 ? 110 : 46)}<span class="t t-or" style="font-size:${t > 50 ? 34 : 22}px">➜</span>${vortexApercu(st, t > 50 ? 130 : 54)}</div>
      <div class="t" style="font-size:${t > 50 ? 22 : 13}px;-webkit-text-stroke-width:${t > 50 ? 4 : 3}px">${STADES[st - 1][0]} → <span class="t-or">${STADES[st][0]}</span></div></div></div></div>`;
}
function rebirth() {
  const st = 4;
  const recomp = [["vortex", "Vortex « Écarlate »", "change toute ta base"], ["lezard", "Lézard actif +1", "4 → 5"], ["incubateur", "Couveuse +1", "au stade 4 et 8"], ["etoile", "Production ×3 → ×3,5", "valeur provisoire"]];
  if (TEL) {
    return `<div class="fond" style="background-image:url(${FOND("base")})"></div><div class="voile"></div>
    ${panneau({ x: 20, y: 30, w: 790, h: 344, matiere: "autel", titre: "Autel des stades", bw: 360, gemme: "#b07aff", teinte: ["#c08aff", "#5a1ab0", "#240a50"], pad: "8px", pointe: false }, `
      <div style="display:grid;grid-template-columns:310px 1fr;gap:10px;height:100%">
        <div style="margin-top:4px">${roue(st, 104, 36)}</div>
        <div style="display:flex;flex-direction:column;gap:8px;padding-top:26px">
          <div style="padding:8px 10px;border-radius:12px;background:#0007;border:3px solid #fff2"><div class="doux petit">CONDITION · biome 6 · Volcan</div><div class="t" style="font-size:17px;-webkit-text-stroke-width:4px">Faire éclore 2 dragons du Volcan</div><div class="barre" style="height:16px;margin-top:4px"><i style="width:50%"></i></div></div>
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:6px">${recomp.map(([i, a]) => `<div style="display:flex;gap:6px;align-items:center;padding:4px 6px;border-radius:10px;background:#ffffff14">${icone(i, 30)}<span class="doux" style="font-size:13px">${a}</span></div>`).join("")}</div>
          <span class="btn off" style="min-height:52px;font-size:21px;margin-top:auto">${icone("cadenas", 28)}Renaître (1 / 2)</span></div></div>`)}
    ${provisoire("APERÇU PROVISOIRE", "left:34px;top:52px;transform:rotate(-4deg) scale(.7);transform-origin:0 0")}${pied("Autel des stades · téléphone")}`;
  }
  return `<div class="fond" style="background-image:url(${FOND("base")})"></div><div class="voile"></div>
  ${panneau({ x: 40, y: 64, w: 1520, h: 790, matiere: "autel", titre: "Autel des stades", bw: 560, gemme: "#b07aff", teinte: ["#c08aff", "#5a1ab0", "#240a50"], pad: "30px 24px 18px" }, `
    <div style="display:grid;grid-template-columns:680px 1fr;gap:22px;height:100%">
      <div style="position:relative">${roue(st, 268, 74)}${provisoire("APERÇU PROVISOIRE · vortex et décors", "left:20px;top:8px")}</div>
      <div style="display:flex;flex-direction:column;gap:14px;padding-top:20px">
        <div style="padding:14px 16px;border-radius:16px;border:4px solid var(--contour);background:linear-gradient(#fff6dc,#e8c88a)">
          <div style="display:flex;gap:12px;align-items:center">${medaillon(4, 60)}<div><div class="sombre" style="font-size:14px;opacity:.75">CONDITION · BIOME 6 · VOLCAN</div><div class="sombre" style="font-size:22px">Faire éclore 2 dragons d'œufs du Volcan</div></div></div>
          <div class="barre" style="margin-top:10px"><i style="width:50%"></i></div>
          <div style="display:flex;justify-content:space-between;margin-top:4px"><span class="sombre petit">toutes les tailles d'œufs comptent</span><span class="t t-vert" style="font-size:22px">1 / 2</span></div></div>
        <div><div class="t" style="font-size:24px;margin-bottom:8px">Ce que tu gagnes</div>
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">${recomp.map(([i, a, b]) => `<div style="display:flex;gap:10px;align-items:center;padding:10px 12px;border-radius:14px;border:3px solid #ffcf4a88;background:linear-gradient(#ffffff1c,#ffffff08)">${icone(i, 50)}<div><div class="t" style="font-size:19px;-webkit-text-stroke-width:4px">${a}</div><div class="doux petit">${b}</div></div></div>`).join("")}</div></div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
          <div style="padding:10px 12px;border-radius:14px;background:#2fbf4a33;border:3px solid #6aff6a66"><div class="t t-vert" style="font-size:19px">Tu gardes</div><div class="doux petit">tous tes dragons, lézards, montures, selles, favoris et ta collection</div></div>
          <div style="padding:10px 12px;border-radius:14px;background:#ff4a3a33;border:3px solid #ff8a6a66"><div class="t" style="font-size:19px;color:#ffb0a0">Repart à zéro</div><div class="doux petit">tes pièces et les niveaux de la forge</div></div></div>
        <div style="margin-top:auto;display:flex;align-items:center;gap:16px"><span class="btn violet sel" style="flex:1;min-height:72px;font-size:32px">${icone("rebirth", 50)}Renaître</span>
          <span class="doux petit" style="width:210px">Une confirmation récapitule tout avant de valider.</span></div></div></div>`)}
  ${pied("Autel des stades · PC · bouton montré disponible (condition remplie) pour l'état visuel")}`;
}

// =================================================================== PLANCHE D'ICÔNES
function icones() {
  const n = Object.keys(IC);
  return `<div style="position:absolute;inset:0;background:radial-gradient(ellipse at 50% 0%,#5a3a8a,#1a1030 70%)"></div>
  <div style="position:absolute;left:0;right:0;top:20px;text-align:center" class="t"><span style="font-size:44px">Icônes originales — Royaume draconique</span></div>
  <div style="position:absolute;left:40px;right:40px;top:96px;display:grid;grid-template-columns:repeat(9,1fr);gap:12px 10px">
    ${n.filter(k => !/selleCimes|citadelle/.test(k)).map(k => `<div style="display:flex;flex-direction:column;align-items:center;gap:4px;padding:10px 4px 8px;border-radius:18px;background:linear-gradient(#ffffff18,#ffffff06);border:2px solid #ffffff22">${icone(k, 96)}<span class="t" style="font-size:17px;-webkit-text-stroke-width:4px;text-align:center">${NOMS_ICONES[k]}</span></div>`).join("")}</div>
  <div style="position:absolute;left:40px;right:40px;top:800px;display:flex;justify-content:space-between;align-items:flex-start">
    ${STADES.map((s, i) => `<div style="text-align:center;width:118px">${medaillon(i, 82)}<div class="t" style="font-size:15px;-webkit-text-stroke-width:3px">${i + 1}. ${s[0]}</div><div class="doux" style="font-size:13px">${i < 11 ? "biome " + (i + 2) + " · " : ""}${BIOME_STADE(i)}</div></div>`).join("")}</div>
  <div style="position:absolute;left:0;right:0;top:764px;text-align:center" class="doux">Emblèmes des 12 stades : couleurs réelles du vortex du stade · glyphe = biome exigé (règle simulée : la Renaissance n exige le biome n+1) · 12e = 1re étoile de maîtrise</div>
  ${pied("Planche d'icônes · 36 icônes + 12 emblèmes · tailles réelles en jeu : 36 à 96 px")}`;
}

// =================================================================== CHARTE : boutons, raretés, mutations
function charte() {
  const etats = [["", "Normal"], ["survol", "Survol"], ["appuye", "Appuyé"], ["off", "Indisponible"], ["sel", "Sélectionné"]];
  const coul = [["or", "Acheter"], ["vert", "Valider"], ["bleu", "Info"], ["violet", "Renaître"], ["rouge", "Vendre"]];
  const rar = D.raretes.map(r => r.id);
  const base = pick("Epique", 2), muts = ["Normal", "Or", "Diamant", "ArcEnCiel", "Radioactif", "Galactique", "Spectral", "Astral"];
  return `<div style="position:absolute;inset:0;background:radial-gradient(ellipse at 50% 0%,#4a3a2a,#140c08 75%)"></div>
  <div style="position:absolute;left:30px;top:14px" class="t"><span style="font-size:32px">Boutons en relief : 5 familles × 5 états</span></div>
  <div style="position:absolute;left:30px;top:64px;display:grid;grid-template-columns:repeat(5,200px);gap:8px 24px">
    ${etats.map(([e, l]) => `<div class="doux" style="text-align:center">${l}</div>`).join("")}
    ${coul.map(([c, t]) => etats.map(([e]) => `<div style="text-align:center"><span class="btn ${c} ${e}">${t}</span></div>`).join("")).join("")}</div>
  <div style="position:absolute;left:1110px;top:14px;width:460px" class="t"><span style="font-size:32px">Mutations sur le portrait</span></div>
  <div style="position:absolute;left:1110px;top:64px;display:grid;grid-template-columns:repeat(4,110px);gap:8px">
    ${muts.map(m => `<div style="position:relative;height:148px;border-radius:14px;background:radial-gradient(#ffffff22,#0000 70%),#0006;border:2px solid #fff2"><div class="grandpor" style="width:104px;height:104px;margin-top:6px">${portrait(base, m, "")}</div>
      <div style="position:absolute;left:0;right:0;bottom:6px;text-align:center">${m === "Normal" ? `<span class="badgeMut" style="background:#888">Normal</span>` : badgeMut(m, true)}</div></div>`).join("")}</div>
  <div style="position:absolute;left:30px;top:440px" class="t"><span style="font-size:32px">12 cadres de rareté : matière, cimier et fond propres</span></div>
  <div style="position:absolute;left:40px;top:492px;display:grid;grid-template-columns:repeat(12,118px);gap:10px">
    ${rar.map((r, i) => { const c = COLL.find(x => x.r === r) || COLL[0]; return `<div style="width:118px;height:220px"><div style="transform:scale(.78);transform-origin:0 0"><div style="margin-top:28px">${carte({ ...c, eq: false, fav: false, prot: false })}</div></div><div class="t" style="font-size:16px;text-align:center;margin-top:-6px;-webkit-text-stroke-width:3px;color:${r === "Secret" ? "#b9b9c9" : RC[r]}">${RN[r]}</div></div>`; }).join("")}</div>
  <div style="position:absolute;left:30px;top:770px;display:flex;gap:40px;align-items:center">
    <div class="plaque">${icone("piece", 64)}1,84 M<span class="plus">+</span></div>
    <span class="onglet actif">Onglet actif</span><span class="onglet">Onglet</span>
    <div style="width:260px"><div class="barre"><i style="width:62%"></i></div></div>
    <span class="t" style="font-size:30px">Titre Fredoka</span><span class="doux" style="font-size:18px">Texte courant Builder Sans 17–19 px</span></div>
  ${pied("Charte · boutons, cadres de rareté, mutations, plaques, onglets, typographie")}`;
}

E.innerHTML = { hud, inventaire, boutique, ameliorations, rebirth, icones, charte, structures, ...(window.ECRANS_SUP || {}) }[ECR](); // + écrans complémentaires (complementaires.js)
Promise.all([...document.images].map(i => i.complete ? 0 : new Promise(r => { i.onload = i.onerror = r; }))).then(() => document.fonts.ready).then(() => { document.body.dataset.pret = 1; });
