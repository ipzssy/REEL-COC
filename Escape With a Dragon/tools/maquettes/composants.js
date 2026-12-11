// Briques communes des maquettes « Grand Ciel » : icônes, boutons, cartes de collection, fenêtres. Formules et couleurs : maquettes.js.
const ic = (n, s = "") => `<img class=ic style="${s}" src="build/icones/icon_${n}.png">`;
const P = { x: "M5 5l14 14M19 5L5 19", loupe: "M10.5 4a6.5 6.5 0 1 0 0 13 6.5 6.5 0 0 0 0-13zM15.5 15.5L21 21", filtre: "M3 5h18l-7 8v6l-4 2v-8z", tri: "M7 4v16M3 16l4 4 4-4M17 20V4M13 8l4-4 4 4", cad: "M6 11h12v9H6zM8.5 11V7.5a3.5 3.5 0 0 1 7 0V11", ok: "M4 13l5 5L20 6", plus: "M12 4v16M4 12h16", fd: "M4 12h15M13 6l6 6-6 6", tour: "M20 12a8 8 0 1 1-2.5-5.8M20 3v4.5h-4.5", al: "M12 5v9M12 18.5v.2", hor: "M12 3.5a8.5 8.5 0 1 0 0 17 8.5 8.5 0 0 0 0-17zM12 8v4.5l3 2", bas: "M5 9l7 7 7-7" };
const sv = (n, s = "") => `<svg class=p viewBox="0 0 24 24" style="${s}"><path d="${P[n]}"/></svg>`;
const b = (t, c = "", i = "", s = "", k = "") => `<button class="b ${c}" style="${s}" ${k ? `data-k=${k}` : ""}>${i && (P[i] ? sv(i) : ic(i))}${t ? `<span class=lig style="gap:.4rem">${t}</span>` : ""}</button>`;
const piece = n => `<span class=lig style="gap:.25rem;display:inline-flex">${ic("coin", "width:1.5rem;height:1.5rem")}<b class=num>${n}</b></span>`;
const puce = (t, i, s = "") => `<span class=puce style="${s}">${i ? (P[i] ? sv(i, "width:1rem;height:1rem") : ic(i)) : ""}${t}</span>`;
const rg = (r, s = "") => `<span class=rg style="--r:${COUL[r]};--rt:${FONCE[r] ? "#14233f" : "#fff"};${s}">${R[r].name}</span>`;
const mut = (m, s = "") => m && m != "Normal" ? `<span class=mut style="--m1:${MUT[m][0]};--mt:${MUT[m][1]};${s}">${M[m].name}</span>` : "";

// Couleur de chaque menu : la même sur le bouton du HUD et sur le bandeau de la fenêtre.
const MENU = { sac: "#c9752c", dragons: "#ee4a2f", lezards: "#12a474", index: "#2176ff", roll: "#f58a07", fusion: "#e0337a", montures: "#0b9db4", selles: "#b0692c", compagnons: "#f0568f", rebirth: "#ea580c", ameliorations: "#3fa31c", incubateurs: "#e3a008", parametres: "#4f6484" };

// Les 14 éléments : couleur + symbole original.
const EL = {
  Feu: ["#ff5a1f", "M12 2c1 4 6 6 6 12a6 6 0 0 1-12 0c0-3 2-4 2.5-7C10 8 11.5 9 12 11c1-3 .5-6 0-9z"],
  Nature: ["#35a82c", "M4 20C4 9 10 4 20 4c0 10-5 16-13 14zM7 18l8-8"],
  Cosmos: ["#4a3bea", "M12 2l2.8 6.8L22 9.500l-5.500 4.700L18.200 22 12 17.800 5.800 22l1.700-7.800L2 9.500l7.200-.7z"],
  Glace: ["#3cc4f0", "M12 2l3 5 6 .2-3 4.800 3 4.800-6 .2-3 5-3-5-6-.2 3-4.800-3-4.800 6-.2z"],
  Lumiere: ["#f7b500", "M12 7a5 5 0 1 0 0 10 5 5 0 0 0 0-10zM11 1h2v4h-2zM11 19h2v4h-2zM1 11h4v2H1zM19 11h4v2h-4z"],
  Terre: ["#9a6332", "M2 20L9 6l4 6 3-4 6 12z"],
  Foudre: ["#f2c200", "M13 2L5 13h5l-2 9 10-13h-6z"],
  Neant: ["#3a3f55", "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zm0 5a4 4 0 1 1 0 8 4 4 0 0 1 0-8z"],
  Poison: ["#7ab51d", "M12 2c4 6 6 9 6 12a6 6 0 0 1-12 0c0-3 2-6 6-12zM10 12.500a1.500 1.500 0 1 0 .01 0z"],
  Cristal: ["#ec5fb8", "M7 3h10l5 7-10 12L2 10zM2 10h20M9 10l3 12 3-12"],
  Tenebres: ["#5b2a86", "M16 3a9.500 9.500 0 1 0 5 13A8 8 0 0 1 16 3z"],
  Vent: ["#22b8a6", "M2 9c5-7 12-7 12-3 0 2-3 2-3 0 2 6 11 3 11-1 1 9-9 13-20 9zM5 18c5 3 11 2 14-2 0 5-8 8-14 2z"],
  Eau: ["#1f7fe8", "M12 2c5 6 7 9 7 12.500a7 7 0 0 1-14 0C5 11 7 8 12 2z"],
  Metal: ["#7c8ba1", "M8 3h8l5 9-5 9H8l-5-9zM12 8.500a3.500 3.500 0 1 0 0 7 3.500 3.500 0 0 0 0-7z"],
};
const gem = (e, s = "") => `<span class=gem style="--e:${EL[e][0]};${s}"><svg viewBox="0 0 24 24"><path d="${EL[e][1]}"/></svg></span>`;

// Rang de carte : 1-4 écailles, 5-6 rayons, 7-10 irisé, 11-12 sombre. Une mutation change le métal du cadre.
const rang = r => { const o = R[r].order; return o > 10 ? "t5" : o > 6 ? "t4" : o > 4 ? "t3" : "t1"; };
const CADM = { Or: "linear-gradient(135deg,#fff3b0,#ffc21a 35%,#d98a00 60%,#ffe27a)", Diamant: "linear-gradient(135deg,#fff,#8fe9ff 35%,#3bb8ea 60%,#e6fbff)", ArcEnCiel: "linear-gradient(135deg,#ff5a5a,#ffb300,#57d02c,#2aa4ff,#c45cf2)", Radioactif: "linear-gradient(135deg,#eaff9c,#9cf01e 40%,#4c9a00)", Galactique: "linear-gradient(135deg,#8f7bff,#2b1d9e 50%,#ff7de0)", Spectral: "linear-gradient(135deg,#fff,#c9d6ff 50%,#8fa4e8)", Astral: "linear-gradient(135deg,#fff,#fff1b8 40%,#e6b94a)" };
const cadre = (r, m) => CADM[m] || (R[r].order > 10 ? `linear-gradient(135deg,${COUL[r]},#14233f 45%,#ff8a3d)` : R[r].order > 6 ? `linear-gradient(135deg,#fff,${COUL[r]} 25%,#9ff3ff 45%,#ffd0f3 60%,${COUL[r]} 80%,#fff)` : `linear-gradient(150deg,color-mix(in srgb,${COUL[r]} 45%,#fff),${COUL[r]} 45%,color-mix(in srgb,${COUL[r]} 70%,#14233f))`);
const styleC = (r, m) => `--r:${COUL[r]};--cadre:${cadre(r, m)}`;
const por = (id, l) => `<img class=por src="${l ? D.pl[id] : D.pd[id]}">`;
const brille = (r, m) => R[r].order > 6 || (m && m != "Normal") ? "<div class=reflet></div>" : "";
function carte(id, o = {}) {
  const x = o.l ? lz(id) : dr(id), long = !o.noir && x.n.length;
  const bas = o.bas ?? (o.l ? `${ic("speed")}${vir(x.v)} ${ic("orb")}×${x.cap}` : `${ic("coin")}${fmt(prod(id, o).min)}/min`);
  return `<div class="carte ${o.noir ? "noir" : rang(x.r)} ${o.l ? "lz" : ""} ${o.sel ? "sel" : ""} ${o.gris ? "gris" : ""} ${o.cl || ""}" style="${styleC(x.r, o.m)};${o.st || ""}">${o.l || o.noir ? "" : gem(x.e0)}
<div class=art>${por(id, o.l)}${o.noir ? "" : brille(x.r, o.m)}</div><div class=hg>${o.noir ? "" : mut(o.m)}</div>
<div class=hd>${o.n ? `<span class=niv>Niv. ${o.n}</span>` : ""}${o.cad ? `<span class=niv style="padding:.2rem .3rem">${ic("lock", "width:1rem;height:1rem;filter:none")}</span>` : ""}${o.hd || ""}</div>
<div class=plaq2>${o.sansR ? "" : rg(x.r)}<div class="t ${long > 12 ? "lg" : ""}" ${long > 16 ? 'style="font-size:.7rem;padding:.18rem 0"' : ""}>${o.noir ? "???" : x.n}</div>${bas ? `<div class=v>${o.noir ? "À découvrir" : bas}</div>` : ""}</div></div>`;
}
// Fond illustré d'une carte, réutilisé en grand (fiche de droite).
const vueC = (id, o, h) => { const x = o.l ? lz(id) : dr(id); return `<div class="carte ${rang(x.r)}" style="display:contents;${styleC(x.r, o.m)}"><div class="art vue ${h < 11 ? "large" : ""}" style="height:${h}rem;flex:none">${por(id, o.l)}<div style="position:absolute;left:.6rem;top:.6rem;gap:.35rem" class=lig>${o.l ? "" : gem(x.e0, "position:static")}${rg(x.r)}${mut(o.m)}</div><div style="position:absolute;right:.6rem;bottom:.6rem">${puce("Voir en 3D", "tour")}</div></div></div>`; };
// Grande carte : ouverte en touchant une petite carte, et montrée à l'éclosion.
function grande(id, o = {}) {
  const x = o.l ? lz(id) : dr(id), p = o.l ? null : prod(id, o), lg = (i, t, v) => `<div class=lig style="font-size:1.05rem">${ic(i, "width:1.6rem;height:1.6rem")}${t}<b class="num fin">${v}</b></div>`;
  return `<div class=gc style="${styleC(x.r, o.m)};${o.st || ""}">${o.l ? "" : gem(x.e0)}<div class="carte ${rang(x.r)} ${o.l ? "lz" : ""}" style="display:contents;${styleC(x.r, o.m)}"><div class=art>${por(id, o.l)}${brille(x.r, o.m)}<div class=lig style="position:absolute;right:.6rem;top:.6rem">${mut(o.m)}${o.n ? `<span class=niv style="font-size:1rem">Niv. ${o.n}</span>` : ""}</div></div></div>
<div class=bas>${rg(x.r)}<h2 style="font-size:${x.n.length > 16 ? 1.35 : 1.6}rem">${x.n}</h2><div class=s style="margin-bottom:.4rem">${o.l ? "Lézard transporteur" : `${x.el} · ${x.arch}${o.t ? ` · ${TN[o.t]}` : ""}`}</div>${o.l ? lg("speed", "Vitesse", vir(x.v)) + lg("orb", "Orbes portées", "×" + x.cap) : lg("coin", "Production", fmt(p.min) + "/min") + lg("orb", "Valeur d'une orbe", fmt(p.orbe)) + lg("strength", "Puissance", p.pui)}
<div class=lig style="margin-top:.4rem;font-size:.9rem;color:var(--sourd)">${o.l ? "Lézards" : x.biome}<span class=fin>N° ${String(x.no).padStart(2, "0")} / ${o.l ? 60 : 93}</span></div></div></div>`;
}

const jauge = (p, c = "") => `<div class=jauge style="${c ? `--c:${c}` : ""}"><i style="width:${p}%"></i></div>`;
const stat = (i, n, v, p, c) => `<div class=stat>${ic(i)}<span>${n}</span><b>${v}</b>${p != null ? jauge(p, c) : ""}</div>`;
const ciel = (fl = 1, i = "build/fond_base") => `<div class="ciel ${fl ? "flou" : ""}" style="background-image:url(${i}.jpg)"></div>`;
const tg = l => `<span class="tg ${l.length > 1 ? "lb" : ""}" style="--t:${{ A: "#3fae1a", B: "#e0303f", X: "#1f7fe8", Y: "#e09a00" }[l] || "#4f6484"}">${l}</span>`;
const aide = (...a) => CON ? `<div class=aide>${a.map(([k, t]) => `<span>${k.split("+").map(tg).join("")}${t}</span>`).join("")}</div>` : "";
const bourse = n => puce(`<b class=num style="font-size:1.2rem">${n}</b>`, "coin", "padding:.3rem .9rem .3rem .5rem");
function fen(titre, icone, onglets, corps, o = {}) {
  const w = o.w || (TEL ? "77rem" : TAB ? "75.5rem" : "86rem"), h = o.h || (TEL ? "35rem" : TAB ? "51rem" : CON ? "45rem" : "51.5rem");
  return `${ciel(1)}<div class=fen style="--m:${MENU[o.c]};--fw:${w};--fh:${h};${TEL ? "" : `margin-top:${CON ? -1.2 : .6}rem`}"><div class=tete>${ic(icone)}<h1 class=cont>${titre}</h1>
<div class=ong>${CON && onglets.length ? tg("LB") : ""}${onglets.map((t, i) => `<span class="${i == (o.a || 0) ? "a" : ""}">${t}${i == o.past ? "<b class=past>1</b>" : ""}</span>`).join("")}${CON && onglets.length ? tg("RB") : ""}</div>
<span class=fin></span>${o.droite ?? bourse(o.argent || "184 K")}${CON ? tg("B") : b("", "r ferm", "x")}</div><div class=frange></div><div class=corps0>${corps}</div></div>${aide(["A", "Choisir"], ["X", "Filtrer"], ["Y", "Action rapide"], ["LB+RB", "Changer d'onglet"], ["B", "Fermer"])}`;
}
const outils = ph => `<div class=outils><div class=rech>${sv("loupe")}${ph}</div><div class=filt>${sv("filtre")}Rareté${sv("bas", "width:.9rem;height:.9rem")}</div><div class=filt>${sv("tri")}Production</div></div>`;
const grille = (n, l) => `<div class=puits style="position:relative;flex:1;min-height:0;display:flex"><div class=gr style="--n:${n}">${l}</div><div class=def><i></i></div></div>`;
const FL = `<svg viewBox="0 0 24 24" style="fill:#ffb300;stroke:var(--encre);stroke-width:1.1;stroke-linejoin:round;width:100%;height:100%;display:block"><path d="M3 8.500h10V4l9 8-9 8v-4.500H3z"/></svg>`;
const PRODUIT = `<span class=prd>${ic("home")}</span>`;
const rayons = (a, z, n = 10) => `radial-gradient(45% 55% at 50% 50%,#fff,#fff0),repeating-conic-gradient(from 5deg at 50% 50%,${a} 0 ${n}deg,${z} ${n}deg ${2 * n}deg)`;

// Exemple de collection (espèces, raretés et prix réels ; possession fictive)
const ONGD = ["Collection", "Fusion", "Montures", "Selles", "Compagnons"];
const MIENS = [["CryodrakeSouverain", { m: "Or", n: 6, t: "Grand", s: 2 }], ["Solaris", { n: 4, t: "Moyen" }], ["Infernus", { n: 3, t: "Petit" }], ["PrismeVivant", { m: "Diamant", n: 7, t: "Moyen" }], ["Blizzardion", { n: 5, t: "Grand", m: "Or" }], ["Pyroclaste", { n: 4, t: "Moyen" }], ["GardienSylvestre", { n: 6, t: "Petit" }], ["Voltrave", { n: 9, t: "Gros", m: "Or" }], ["Quartzelle", { n: 5, t: "Moyen" }], ["Magmaroc", { n: 7, t: "Grand" }], ["Braisillon", { n: 12, t: "Grand", m: "ArcEnCiel" }], ["Sylvecroc", { n: 8, t: "Moyen" }], ["Grelon", { n: 6, t: "Petit" }], ["PousseEcaille", { n: 9, t: "Gros" }], ["Brindeflamme", { n: 15, t: "Moyen" }], ["Mottard", { n: 4, t: "Moyen" }], ["Clapotin", { n: 4, t: "Petit" }]];
const TOTAL = MIENS.slice(0, 12).reduce((a, [i, o]) => a + prod(i, o).min, 0), ORBES = MIENS.slice(0, 12).reduce((a, [i, o]) => a + 60 / prod(i, o).trajet, 0);
const S = {};
