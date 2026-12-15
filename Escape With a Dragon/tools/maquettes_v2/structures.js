// Royaume draconique — CONCEPTS (illustrations SVG originales) des 5 structures médiévales qui habillent les panneaux
// physiques de la base. Ce ne sont NI des modèles 3D NI une preuve d'intégration dans Roblox : seulement une intention
// de silhouette, de matière et de lecture de la fonction à distance.
const K = "#2a1406";
const st = (w = 4) => `stroke='${K}' stroke-width='${w}' stroke-linejoin='round' stroke-linecap='round'`;
// pierres irrégulières (pseudo-aléatoire déterministe : aucune répétition visible d'un mur à l'autre)
function pierres(x, y, w, h, c1, c2, graine = 1, hp = 22) {
  let s = graine * 9301 + 49297, out = "";
  const r = () => ((s = (s * 9301 + 49297) % 233280) / 233280);
  for (let yy = y, rang = 0; yy < y + h - 4; yy += hp, rang++) {
    let xx = x - (rang % 2 ? 14 : 0);
    while (xx < x + w) {
      const lw = 26 + r() * 26, x0 = Math.max(x, xx), x1 = Math.min(x + w, xx + lw), hh = Math.min(hp, y + h - yy);
      if (x1 - x0 > 6) out += `<rect x='${x0 + 1.5}' y='${yy + 1.5}' width='${x1 - x0 - 3}' height='${hh - 3}' rx='5' fill='${r() > 0.5 ? c1 : c2}' stroke='${K}' stroke-width='2.2' opacity='${0.9 + r() * 0.1}'/>`;
      xx += lw;
    }
  }
  return out;
}
const sol = (cx, cy, rx, c = "#5ab04a") => `<ellipse cx='${cx}' cy='${cy + 6}' rx='${rx + 8}' ry='22' fill='#0005'/><ellipse cx='${cx}' cy='${cy}' rx='${rx}' ry='20' fill='${c}' ${st(4)}/><path d='M${cx - rx + 30} ${cy - 6} q6 -14 10 0 M${cx + rx - 50} ${cy - 4} q5 -12 9 0 M${cx - 20} ${cy + 8} q5 -10 8 0' fill='none' stroke='#2a7a2a' stroke-width='3'/>`;
const flamme = (x, y, s = 1) => `<g transform='translate(${x} ${y}) scale(${s})'><path d='M0 0 C-16 -8 -14 -30 -2 -46 C0 -32 10 -30 8 -42 C20 -26 18 -6 0 0Z' fill='#ff7a1a' ${st(3)}/><path d='M0 -4 C-8 -10 -6 -22 0 -30 C2 -20 8 -18 6 -26 C12 -16 10 -6 0 -4Z' fill='#ffe14a'/></g>`;
const ecriteau = (x, y, w, txt, c1 = "#ffd75a", c2 = "#b8640a", tc = "#3a1a04") => `<g><path d='M${x - w / 2} ${y} h${w} l10 16 l-10 16 h${-w} l-10 -16z' fill='url(#__o)' ${st(4)}/><text x='${x}' y='${y + 23}' text-anchor='middle' font-family='Fredoka' font-weight='700' font-size='17' fill='${tc}'>${txt}</text></g>`;
const teteDragon = (x, y, s = 0.5, miroir = false) => `<g transform='translate(${x} ${y}) scale(${miroir ? -s : s} ${s})'>${IC.dragon("td" + (++_uid))}</g>`;

const STRUCTURES = [
  {
    nom: "La forge", fonction: "Améliorations (Force, Vitesse, Lézards actifs, Emplacements, Couveuses, Vente des orbes)",
    lecture: "Cheminée qui fume + enclume + braise : « ici on renforce ». Le panneau d'améliorations actuel devient la plaque de fonte encastrée dans le mur.",
    ciel: ["#ffcf8a", "#ff8a4a"], svg: p => `<defs>${lin(p + "m", [[0, "#b8b0a8"], [1, "#6a625a"]])}${rad(p + "f", [[0, "#fff6a0"], [0.35, "#ff9a1a"], [1, "#8a1a00"]], 0.5, 0.6, 0.7)}${lin(p + "t", [[0, "#c0503a"], [1, "#6a1a10"]])}</defs>
      ${sol(160, 300, 150)}
      <path d='M196 40 h40 v120 h-40z' fill='url(#${p}m)' ${st()}/>${pierres(196, 40, 40, 120, "#a8a098", "#8a8278", 3, 18)}
      <path d='M190 34 h52 v14 h-52z' fill='#5a524a' ${st()}/>
      <circle cx='210' cy='20' r='13' fill='#ddd' opacity='.85'/><circle cx='226' cy='4' r='10' fill='#eee' opacity='.7'/><circle cx='238' cy='-10' r='7' fill='#fff' opacity='.55'/>
      ${eclat(198, 12, 5, "#ffd84a")}${eclat(246, 22, 4, "#ffb21a")}
      <path d='M40 150 L160 76 L280 150 Z' fill='url(#${p}t)' ${st(5)}/><path d='M60 140 L160 86 L260 140' fill='none' stroke='#ff8a6a' stroke-width='3' opacity='.6'/>
      <path d='M56 148 h208 v148 h-208z' fill='url(#${p}m)' ${st(5)}/>${pierres(56, 148, 208, 148, "#b0a89e", "#958d84", 7)}
      <path d='M118 296 v-62 a42 42 0 0 1 84 0 v62z' fill='url(#${p}f)' ${st(5)}/>
      ${flamme(160, 290, 1.3)}${flamme(140, 292, 0.8)}${flamme(182, 292, 0.85)}
      <path d='M66 168 h52 v62 h-52z' fill='#3a3a42' ${st(4)}/><path d='M72 178 h40 M72 194 h40 M72 210 h40' stroke='#ffc93a' stroke-width='5' stroke-linecap='round'/>
      <circle cx='70' cy='172' r='3' fill='#ccc'/><circle cx='114' cy='172' r='3' fill='#ccc'/>
      <g transform='translate(210 236)'><path d='M0 18 h70 l-12 14 h-46z' fill='#4a4a52' ${st(4)}/><path d='M-6 4 h82 q-4 14 -20 14 h-48 q-14 0 -14 -14z' fill='#6a6a74' ${st(4)}/><path d='M14 32 h42 v22 h-42z' fill='#3a3a42' ${st(4)}/></g>
      <g transform='translate(262 196) rotate(30)'><rect x='-4' y='0' width='8' height='46' rx='3' fill='#8a5a2a' ${st(3)}/><rect x='-16' y='-10' width='32' height='16' rx='3' fill='#7a7a84' ${st(3)}/></g>
      ${teteDragon(126, 112, 0.42, true)}${teteDragon(194, 112, 0.42)}
      ${ecriteau(160, 112, 90, "FORGE")}`,
  },
  {
    nom: "Autel des stades", fonction: "Rebirth : condition du biome, récompenses, aperçu du vortex suivant",
    lecture: "Cercle de pierre à 12 alvéoles qui s'allument stade après stade + vortex flottant aux couleurs du prochain stade : la progression se voit de loin.",
    ciel: ["#6a4ad8", "#2a1660"], svg: p => `<defs>${lin(p + "m", [[0, "#d8d0e8"], [1, "#7a6a98"]])}${rad(p + "v", [[0, "#fff"], [0.3, "#ffb84a"], [0.7, "#ff3a2a"], [1, "#5a0a3a"]], 0.5, 0.5, 0.55)}${lin(p + "c", [[0, "#e0b8ff"], [1, "#7a2ad8"]])}</defs>
      ${sol(160, 304, 150, "#5a8a4a")}
      <ellipse cx='160' cy='292' rx='136' ry='26' fill='#7a6a98' ${st(4)}/><ellipse cx='160' cy='276' rx='118' ry='22' fill='url(#${p}m)' ${st(4)}/><ellipse cx='160' cy='262' rx='96' ry='18' fill='#e8e0f4' ${st(4)}/>
      ${Array.from({ length: 12 }, (_, i) => { const a = (i / 12) * Math.PI * 2, x = 160 + Math.cos(a) * 106, y = 278 + Math.sin(a) * 20; const on = i < 5; return `<circle cx='${x.toFixed(1)}' cy='${y.toFixed(1)}' r='6' fill='${on ? STADES[i][1] : "#4a4058"}' ${st(2.5)}/>${on ? `<circle cx='${x.toFixed(1)}' cy='${y.toFixed(1)}' r='11' fill='${STADES[i][1]}' opacity='.35'/>` : ""}`; }).join("")}
      ${[[60, 150], [260, 150], [100, 120], [220, 120]].map(([x, h], i) => `<g><rect x='${x - 14}' y='${262 - h}' width='28' height='${h}' fill='url(#${p}m)' ${st(4)}/><path d='M${x - 18} ${262 - h} h36 v-10 h-36z' fill='#b8a8d0' ${st(3)}/>
        <path d='M${x} ${262 - h - 44} l12 22 l-12 20 l-12 -20z' fill='url(#${p}c)' ${st(3)}/><circle cx='${x}' cy='${262 - h - 24}' r='20' fill='#c08aff' opacity='.3'/>${eclat(x + 14, 262 - h - 46, 5, "#fff")}</g>`).join("")}
      <circle cx='160' cy='170' r='64' fill='#ff7a3a' opacity='.18'/>
      <circle cx='160' cy='170' r='48' fill='url(#${p}v)' ${st(4)}/>
      <path d='M160 170 m-34 -6 a34 34 0 0 1 56 -16 M160 170 m34 6 a34 34 0 0 1 -56 16 M160 170 m-6 34 a34 34 0 0 1 -16 -56 M160 170 m6 -34 a34 34 0 0 1 16 56' fill='none' stroke='#fff6c0' stroke-width='4' stroke-linecap='round' opacity='.85'/>
      <ellipse cx='160' cy='170' rx='76' ry='16' fill='none' stroke='#ffd75a' stroke-width='4' transform='rotate(-14 160 170)'/>
      <path d='M136 252 l24 -20 l24 20' fill='none' stroke='#c08aff' stroke-width='4' opacity='.8'/>
      ${eclat(96, 160, 7)}${eclat(226, 140, 6)}${eclat(214, 218, 5, "#ffd75a")}
      ${ecriteau(160, 24, 196, "AUTEL DES STADES", "#e8c8ff", "#7a2ad8", "#2a0a4a")}`,
  },
  {
    nom: "Atelier des lézards", fonction: "Lézards actifs, transport des orbes vers la VENTE",
    lecture: "Maison à colombages + chariot d'orbes sur rails + enseigne en tête de lézard : « ici travaillent les lézards ». Les rails mènent vers le comptoir de vente.",
    ciel: ["#bff0ff", "#6ac8ff"], svg: p => `<defs>${lin(p + "b", [[0, "#ffe6b8"], [1, "#e0b880"]])}${lin(p + "t", [[0, "#6ad85a"], [1, "#2a8a3a"]])}${rad(p + "o", [[0, "#fff"], [0.4, "#5ae0ff"], [1, "#1a5ab0"]])}</defs>
      ${sol(160, 302, 150)}
      <path d='M30 302 C90 280 230 280 300 296' fill='none' stroke='#7a5a3a' stroke-width='5'/><path d='M30 314 C90 292 230 292 300 308' fill='none' stroke='#7a5a3a' stroke-width='5'/>
      ${[50, 90, 130, 170, 210, 250, 290].map(x => `<path d='M${x - 6} ${292 + (x > 160 ? -4 : 0) - (x < 100 ? -6 : 0)} l6 24' stroke='#5a3a1a' stroke-width='5'/>`).join("")}
      <path d='M56 140 h170 v136 h-170z' fill='url(#${p}b)' ${st(5)}/>
      <path d='M56 140 h170 M56 206 h170 M100 140 v136 M182 140 v136 M56 140 l44 66 M226 140 l-44 66' stroke='#6a3a14' stroke-width='9'/>
      <path d='M40 146 L141 66 L242 146 Z' fill='url(#${p}t)' ${st(5)}/>${[0, 1, 2, 3].map(k => `<path d='M${66 + k * 8} ${136 - k * 18} L${216 - k * 8} ${136 - k * 18}' stroke='#1a6a2a' stroke-width='3' opacity='.6'/>`).join("")}
      <path d='M120 276 v-50 a21 21 0 0 1 42 0 v50z' fill='#7a4a1a' ${st(4)}/><circle cx='154' cy='252' r='3' fill='#ffc93a'/>
      <rect x='192' y='222' width='26' height='26' rx='4' fill='#9ae8ff' ${st(3)}/><path d='M205 222 v26 M192 235 h26' stroke='${K}' stroke-width='2.5'/>
      <g transform='translate(232 238)'><path d='M0 0 h58 l-6 30 h-46z' fill='#9a6a3a' ${st(4)}/><circle cx='12' cy='34' r='8' fill='#5a3a1a' ${st(3)}/><circle cx='46' cy='34' r='8' fill='#5a3a1a' ${st(3)}/>
        <circle cx='16' cy='-6' r='11' fill='url(#${p}o)' ${st(3)}/><circle cx='36' cy='-8' r='12' fill='url(#${p}o)' ${st(3)}/><circle cx='26' cy='-22' r='10' fill='url(#${p}o)' ${st(3)}/></g>
      <g transform='translate(176 250) scale(.42)'>${IC.lezard("lz" + (++_uid))}</g>
      <g transform='translate(18 238) scale(.38)'>${IC.lezard("lz" + (++_uid))}</g>
      <path d='M18 262 h40 v26 h-40z M24 238 h30 v24 h-30z' fill='#b07a3a' ${st(3)}/>
      <path d='M226 120 h48' stroke='#6a3a14' stroke-width='7' stroke-linecap='round'/><path d='M244 120 v10 M268 120 v10' stroke='${K}' stroke-width='3'/>
      <g transform='translate(232 128)'><rect x='0' y='0' width='48' height='40' rx='8' fill='#ffd75a' ${st(3)}/><g transform='translate(4 2) scale(.3)'>${IC.lezard("lz" + (++_uid))}</g></g>
      ${ecriteau(141, 96, 120, "ATELIER")}`,
  },
  {
    nom: "Sanctuaire des œufs", fonction: "Couveuses : éclosion, temps restants, œufs du biome",
    lecture: "Pavillon à coupole dorée + nids lumineux où l'on voit les œufs couver : l'incubation se comprend sans texte. Une lueur par couveuse occupée.",
    ciel: ["#ffe0f4", "#ff9ad8"], svg: p => `<defs>${lin(p + "m", [[0, "#ffffff"], [1, "#c8c0d8"]])}${lin(p + "d", OR)}${rad(p + "l", [[0, "#fff6c0", 0.9], [1, "#ffb84a", 0]], 0.5, 0.5, 0.5)}</defs>
      ${sol(160, 302, 150)}
      <path d='M44 278 h232 v18 h-232z' fill='url(#${p}m)' ${st(4)}/><path d='M56 262 h208 v16 h-208z' fill='#e8e0f0' ${st(4)}/>
      ${[70, 116, 204, 250].map(x => `<rect x='${x - 10}' y='138' width='20' height='124' fill='url(#${p}m)' ${st(4)}/><path d='M${x - 14} 262 h28 v-8 h-28z M${x - 14} 138 h28 v8 h-28z' fill='#d8d0e8' ${st(3)}/><path d='M${x - 4} 150 v100' stroke='#a8a0b8' stroke-width='3'/>`).join("")}
      <path d='M48 138 h224 v-16 h-224z' fill='url(#${p}d)' ${st(4)}/>
      <path d='M64 122 C64 50 256 50 256 122 Z' fill='url(#${p}d)' ${st(5)}/>${[90, 125, 160, 195, 230].map(x => `<path d='M${x} 122 C${x} 92 ${160 + (x - 160) * 0.4} 66 160 60' fill='none' stroke='#b06a08' stroke-width='3'/>`).join("")}
      <path d='M160 58 v-22' stroke='${K}' stroke-width='4'/><g transform='translate(160 30)'><path d='M0 -14 C10 -14 14 2 12 8 C10 14 -10 14 -12 8 C-14 2 -10 -14 0 -14Z' fill='#c08aff' ${st(3)}/><path d='M-10 0 l5 -4 l5 4 l5 -4 l5 4' fill='none' stroke='#fff' stroke-width='2.5'/></g>
      ${[[110, "#7ad85a"], [160, "#5ab0ff"], [210, "#ff7af2"]].map(([x, c]) => `<circle cx='${x}' cy='236' r='34' fill='url(#${p}l)'/>
        <path d='M${x - 26} 248 q26 22 52 0 q-4 -10 -26 -12 q-22 2 -26 12z' fill='#a87a3a' ${st(3)}/><path d='M${x - 22} 246 l6 -6 M${x + 18} 246 l-4 -7 M${x - 4} 250 l2 -8' stroke='#6a4a1a' stroke-width='2.5'/>
        <path d='M${x} 206 C${x + 15} 206 ${x + 20} 226 ${x + 18} 236 C${x + 16} 246 ${x - 16} 246 ${x - 18} 236 C${x - 20} 226 ${x - 15} 206 ${x} 206Z' fill='${c}' ${st(3)}/>
        <path d='M${x - 14} 228 l6 -5 l6 5 l6 -5 l6 5 l6 -5' fill='none' stroke='#fff' stroke-width='2.5' opacity='.8'/>${reflet(x - 7, 216, 4, 7, -20, 0.6)}`).join("")}
      ${eclat(134, 196, 6, "#fff6a0")}${eclat(190, 190, 5, "#fff6a0")}
      <path d='M44 278 c-10 -20 6 -40 0 -60 M276 278 c10 -20 -6 -40 0 -60' fill='none' stroke='#3a9a3a' stroke-width='5'/>${[[40, 252], [48, 232], [280, 250], [272, 230]].map(([x, y]) => `<ellipse cx='${x}' cy='${y}' rx='7' ry='4' fill='#5ad84a' ${st(2)}/>`).join("")}
      ${ecriteau(160, 140, 130, "SANCTUAIRE", "#fff3c0", "#d8a840")}`,
  },
  {
    nom: "Aire d'entraînement", fonction: "Entraînement des dragons (fonction à préciser : aucune mécanique de ce nom n'existe encore dans le jeu)",
    lecture: "Arène à palissade + anneaux de vol enflammés + cibles + mât à tête de dragon : on y lit « s'entraîner à voler ». Concept seulement, à valider avant toute mécanique.",
    ciel: ["#c8f0ff", "#ffd88a"], svg: p => `<defs>${lin(p + "b", [[0, "#c8904a"], [1, "#7a4a1a"]])}${lin(p + "o", OR)}</defs>
      ${sol(160, 300, 152, "#c8a86a")}
      <ellipse cx='160' cy='296' rx='120' ry='16' fill='none' stroke='#fff' stroke-width='3' stroke-dasharray='10 8' opacity='.7'/>
      ${Array.from({ length: 15 }, (_, i) => { const x = 14 + i * 21, h = 70 + (i % 3) * 8; return `<path d='M${x} 250 v${-h + 50} l9 -12 l9 12 v${h - 50}z' fill='url(#${p}b)' ${st(3)}/>`; }).join("")}
      <path d='M8 236 h310' stroke='#5a3a14' stroke-width='6'/>
      <path d='M8 250 h310 v14 h-310z' fill='#8a5a2a' ${st(3)}/>
      ${[[96, 150, 34, -10], [190, 110, 30, 8], [262, 170, 24, -4]].map(([x, y, r, rot]) => `<g transform='rotate(${rot} ${x} ${y})'><ellipse cx='${x}' cy='${y}' rx='${r * 0.55}' ry='${r}' fill='none' stroke='${K}' stroke-width='14'/><ellipse cx='${x}' cy='${y}' rx='${r * 0.55}' ry='${r}' fill='none' stroke='url(#${p}o)' stroke-width='8'/>
        ${flamme(x, y - r + 4, 0.45)}${flamme(x - r * 0.5, y + 6, 0.35)}${flamme(x + r * 0.5, y + 8, 0.35)}</g>`).join("")}
      <path d='M96 184 v66 M190 140 v110 M262 194 v56' stroke='#6a4a2a' stroke-width='6' opacity='.85'/>
      <g transform='translate(56 260)'><circle r='22' fill='#fff' ${st(3)}/><circle r='15' fill='#e83a3a'/><circle r='8' fill='#fff'/><circle r='3' fill='#e83a3a'/><path d='M-8 22 l-6 18 M8 22 l6 18' stroke='#6a4a2a' stroke-width='5'/></g>
      <path d='M266 290 v-190' stroke='#6a4a2a' stroke-width='7'/>${teteDragon(238, 66, 0.45)}
      <path d='M270 112 h-58 l14 16 l-14 16 h58z' fill='#e83a3a' ${st(3)}/><path d='M230 128 h30' stroke='#ffd75a' stroke-width='4'/>
      <path d='M30 210 q30 -40 80 -30 q-20 6 -26 16 q30 -8 50 6' fill='none' stroke='#fff' stroke-width='4' stroke-dasharray='2 9' opacity='.9'/>
      ${ecriteau(140, 34, 150, "ENTRAÎNEMENT", "#ffd75a", "#b8640a")}`,
  },
];

function structures() {
  return `<div style="position:absolute;inset:0;background:radial-gradient(ellipse at 50% 0%,#5a3a6a,#1a0e22 75%)"></div>
  <div class="t" style="position:absolute;left:0;right:0;top:16px;text-align:center;font-size:40px">Structures médiévales des panneaux physiques — concepts</div>
  <div class="doux" style="position:absolute;left:0;right:0;top:70px;text-align:center;font-size:17px">Illustrations SVG originales · intention de silhouette et de matière · <b>ce ne sont pas des modèles 3D ni une intégration dans Roblox</b></div>
  <div style="position:absolute;left:30px;right:30px;top:110px;display:grid;grid-template-columns:repeat(5,1fr);gap:16px">
  ${STRUCTURES.map((s, i) => { const p = "st" + i; return `<div style="background:#0006;border:3px solid #ffd75a55;border-radius:22px;padding:10px 10px 14px">
    <div style="border-radius:16px;overflow:hidden;background:linear-gradient(${s.ciel[0]},${s.ciel[1]})">
      <svg viewBox="0 -20 320 350" width="100%" height="470" style="display:block"><defs>${lin("__o", ORF)}</defs>${s.svg(p)}</svg></div>
    <div class="t" style="font-size:24px;margin:10px 4px 4px;color:#ffe98a">${s.nom}</div>
    <div style="font-size:14px;font-weight:800;color:#bff0ff;margin:0 4px 6px">${s.fonction}</div>
    <div class="doux" style="font-size:14px;line-height:1.35;margin:0 4px">${s.lecture}</div></div>`; }).join("")}
  </div>
  <div class="plaque" style="position:absolute;left:30px;right:30px;bottom:70px;justify-content:flex-start;gap:14px;font-size:15px;padding:12px 22px;line-height:1.3">${icone("bouclier", 40)}<span>Règle conservée (LIRE_AVANT) : ces structures <b>entourent</b> les panneaux physiques existants ; aucun bâtiment à traverser pour ouvrir un menu. Chaque structure garde sa couleur de menu (forge = or, autel = violet, atelier = vert, sanctuaire = rose, entraînement = rouge).</span></div>
  ${pied("Structures physiques · concepts 2D originaux · à modéliser dans Blender puis à valider avant toute intégration")}`;
}
