// Maquettes COMPLÉMENTAIRES « Royaume draconique » (17 écrans, PC + téléphone).
// Rien n'est intégré dans le jeu. Tous les prix sont PROVISOIRES. Fonctionnalités futures marquées sur l'écran.
// Chargé AVANT v2.js : les fonctions de la charte (panneau, carte, portrait, icone, banniere…) sont appelées au rendu.
// Les écrans sont exposés dans window.ECRANS_SUP ; v2.js les ajoute à sa liste. Aucun style existant n'est modifié :
// la feuille ci-dessous n'est injectée que pour un écran complémentaire.
(() => {
  const ECRAN = new URLSearchParams(location.search).get("e");
  const SUP = {};

  // =================================================================== matières, composants (nouvelles classes)
  const CSS = `
.int.bois{background:radial-gradient(ellipse at 50% -10%,#b4ff7a66 0,#0000 50%),radial-gradient(ellipse at 50% 115%,#2a6a1a99 0,#0000 60%),linear-gradient(#8a5a2e,#6a4220 55%,#4a2c14)}
.int.roll{background:radial-gradient(ellipse at 50% 42%,#5affe85c 0,#0000 42%),radial-gradient(ellipse at 50% -10%,#ffd86a33 0,#0000 40%),linear-gradient(#5a3e24,#3a2616 60%,#24160c)}
.int.cristal{background:radial-gradient(ellipse at 18% 0%,#ffb0f088 0,#0000 45%),radial-gradient(ellipse at 85% 100%,#7ab4ff66 0,#0000 50%),linear-gradient(#5a2a7a,#3a1a5a 60%,#22103a)}
.int.eclosion{background:radial-gradient(circle at 50% 40%,#fff6c8 0,#ffcf4a77 16%,#0000 42%),repeating-conic-gradient(from 0deg at 50% 40%,#ffd86a26 0 7deg,#0000 7deg 19deg),linear-gradient(#6a2a8a,#2a0e4a)}
.int.alchimie{background:radial-gradient(circle at 50% 34%,#3affc84d 0,#0000 38%),linear-gradient(#1e4a4a,#0f2a30 60%,#081a1e)}
.int.fioles{background:radial-gradient(ellipse at 25% 10%,#d8a8ff55 0,#0000 45%),radial-gradient(ellipse at 85% 95%,#6affb02e 0,#0000 45%),linear-gradient(#3a2458,#22143a 60%,#140a24)}
.int.cuir{background:radial-gradient(ellipse at 50% 0%,#c98a5a44 0,#0000 55%),linear-gradient(#6a3a1c,#4a2410 60%,#2e1608)}
.int.index{background:radial-gradient(ellipse at 50% 0%,#4a7aff44 0,#0000 55%),linear-gradient(#1e2a5a,#141c40 60%,#0c1028)}
.int.royal{background:radial-gradient(ellipse at 50% 0%,#5a8aff55 0,#0000 55%),radial-gradient(ellipse at 50% 110%,#ffd23c22 0,#0000 50%),linear-gradient(#1f3a8a,#162a66 55%,#0e1a44)}
.int.arene{background:radial-gradient(ellipse at 50% 112%,#ffcf4a44 0,#0000 55%),linear-gradient(#8a1a1e,#5a0e14 60%,#3a080c)}
.int.ardoise{background:radial-gradient(ellipse at 30% 0%,#ffffff22 0,#0000 50%),linear-gradient(#4a5262,#323844 60%,#22262e)}
.int.fete{background:radial-gradient(ellipse at 12% 8%,#ff9a3a44 0,#0000 35%),radial-gradient(ellipse at 88% 12%,#ffd23c33 0,#0000 35%),linear-gradient(#2a1a5a,#1a0e3a 60%,#100826)}
.int.taverne{background:radial-gradient(ellipse at 50% 0%,#ffb04a66 0,#0000 55%),linear-gradient(#8a4a1e,#6a3414 60%,#4a220c)}
.int.saison{background:radial-gradient(ellipse at 50% 30%,#fffbe8 0,#f4dca8 55%,#dcb070 100%);color:var(--texte-sombre)}
.int.secrets{background:radial-gradient(ellipse at 72% 25%,#3affe82a 0,#0000 40%),radial-gradient(ellipse at 18% 85%,#8a3aff33 0,#0000 45%),linear-gradient(#141a26,#0a0e16)}
.int.laiton{background:radial-gradient(ellipse at 50% 0%,#ffd86a22 0,#0000 55%),linear-gradient(#3a4458,#2a3242 60%,#1c222e)}
.boite{position:relative;border-radius:16px;border:3px solid #fff2;background:#0007;padding:10px 12px}
.boite.clair{border:4px solid var(--contour);background:linear-gradient(#fff6dc,#e8c88a);color:var(--texte-sombre);box-shadow:inset 0 3px 0 #fff8,0 5px 0 #5a3a12}
.boite.bois{border:4px solid var(--contour);background:linear-gradient(#a8743e,#7a4e26);box-shadow:inset 0 3px 0 #fff4,0 5px 0 #2a1406}
.boite.or{border:3px solid #ffcf4a99;background:linear-gradient(#ffffff1c,#ffffff08)}
.carte.mini{width:100px;height:114px;padding:4px;border-radius:14px;border-width:3px}
.carte.mini .fondC{inset:4px;border-radius:10px}
.carte.mini .por,.carte.mini .mutw{top:8px;width:70px;height:70px}
.carte.mini .nomC{bottom:22px;font-size:13px;-webkit-text-stroke-width:3px}
.carte.mini .prod{left:5px;right:5px;bottom:4px;height:18px;font-size:11px}
.carte.mini .cimier{transform:translateX(-50%) scale(.62);top:-21px}
.carte.mini .niv{width:28px;height:28px;font-size:14px;left:-7px;top:-7px}
.carte.mini.equipe::after{font-size:11px;top:44px;right:-8px}
.carte.travail::after{content:"AU TRAVAIL";position:absolute;right:-12px;top:74px;transform:rotate(8deg);z-index:4;font:400 13px/1 var(--f-titre);padding:3px 8px;border-radius:8px;background:#2fbf4a;border:2px solid var(--contour);color:#fff}
.carte.mini.travail::after{content:"ACTIF";font-size:11px;top:44px;right:-8px}
.interr{position:relative;display:inline-block;width:76px;height:38px;border-radius:19px;border:3px solid var(--contour);background:linear-gradient(#6e6a62,#9a958c);box-shadow:inset 0 3px 4px #0008;flex:none}
.interr::after{content:"";position:absolute;top:2px;left:2px;width:28px;height:28px;border-radius:50%;background:radial-gradient(circle at 35% 30%,#fff,#d8d0c0 60%,#8a8070);border:3px solid var(--contour)}
.interr.on{background:linear-gradient(#239a26,#4fd23a)}.interr.on::after{left:34px}
.curseur{position:relative;height:22px;border-radius:11px;background:#1a0c06;border:3px solid var(--contour);box-shadow:inset 0 3px 4px #000a}
.curseur i{position:absolute;left:0;top:0;bottom:0;border-radius:9px;background:linear-gradient(#ffe98a,#e08a0a);box-shadow:inset 0 3px 0 #fff8}
.curseur b{position:absolute;top:50%;width:34px;height:34px;margin-left:-17px;transform:translateY(-50%);border-radius:50%;background:radial-gradient(circle at 35% 30%,#fff,#ffd23c 50%,#b86400);border:3px solid var(--contour)}
.seg{display:inline-flex;border:3px solid var(--contour);border-radius:14px;overflow:hidden;box-shadow:0 4px 0 #0008}
.seg span{padding:8px 14px 10px;font:400 18px/1 var(--f-titre);color:#fff;-webkit-text-stroke:3px var(--contour);paint-order:stroke fill;background:linear-gradient(#8a6a4a,#5a3e26);border-left:3px solid var(--contour);white-space:nowrap}
.seg span:first-child{border-left:0}.seg span.a{background:linear-gradient(#ffe98a,#e08a0a)}
.tel .seg span{padding:6px 9px 8px;font-size:14px}
.voile2{position:absolute;inset:0;background:radial-gradient(ellipse at 50% 45%,#0000 0,#0006 80%)}
.pastilleS{display:inline-flex;align-items:center;gap:4px;padding:3px 9px;border-radius:10px;border:2px solid var(--contour);font:400 14px/1 var(--f-titre);color:#fff;-webkit-text-stroke:3px var(--contour);paint-order:stroke fill;white-space:nowrap}
.tel .pastilleS{font-size:12px;padding:2px 7px}
.silh{filter:brightness(0) drop-shadow(0 0 1.5px #9ac8ff) drop-shadow(0 0 1px #9ac8ff)!important;opacity:.85}
`;
  const cssCarteFuture = "";

  // =================================================================== icônes complémentaires (originales, même style)
  const SS = `stroke='#2a1406' stroke-width='6' stroke-linejoin='round' stroke-linecap='round' paint-order='stroke'`;
  const S4b = `stroke='#2a1406' stroke-width='4' stroke-linejoin='round' stroke-linecap='round' paint-order='stroke'`;
  const KC = "#2a1406";
  const etoile5 = (x, y, r, c, sw = 4) => {
    let d = ""; for (let i = 0; i < 10; i++) { const a = -Math.PI / 2 + i * Math.PI / 5, rr = i % 2 ? r * 0.45 : r; d += (i ? "L" : "M") + (x + rr * Math.cos(a)).toFixed(1) + " " + (y + rr * Math.sin(a)).toFixed(1); }
    return `<path d='${d}Z' fill='${c}' stroke='${KC}' stroke-width='${sw}' stroke-linejoin='round'/>`;
  };
  const ICS = {
    trophee: p => `<defs>${lin(p, OR)}</defs>
      <path d='M36 30 H18 C14 56 30 66 44 64 M92 30 H110 C114 56 98 66 84 64' fill='none' stroke='${KC}' stroke-width='14' stroke-linecap='round'/>
      <path d='M36 30 H18 C14 56 30 66 44 64 M92 30 H110 C114 56 98 66 84 64' fill='none' stroke='#ffc93a' stroke-width='7' stroke-linecap='round'/>
      <path d='M32 16 H96 V46 C96 70 82 82 64 84 C46 82 32 70 32 46 Z' fill='url(#${p})' ${SS}/>
      <path d='M56 84 H72 V98 H56 Z' fill='#e08a0a' ${S4b}/><path d='M36 98 H92 L98 116 H30 Z' fill='#8a4a1e' ${SS}/><rect x='46' y='103' width='36' height='7' rx='2' fill='#ffd23c'/>
      ${etoile5(64, 48, 17, "#fff6c8")}${reflet(42, 38, 4, 12, -10, 0.55)}`,
    epees: p => {
      const lame = r => `<g transform='rotate(${r} 64 64)'><path d='M60 6 L68 6 L69 76 L64 84 L59 76 Z' fill='url(#${p}a)' ${S4b}/><path d='M64 12 V74' stroke='#fff' stroke-width='2' opacity='.7'/>
        <rect x='46' y='78' width='36' height='10' rx='4' fill='url(#${p}o)' ${S4b}/><rect x='59' y='88' width='10' height='22' rx='3' fill='#7a3a12' ${S4b}/><circle cx='64' cy='115' r='7' fill='url(#${p}o)' ${S4b}/></g>`;
      return `<defs>${lin(p + "a", [[0, "#ffffff"], [1, "#8aa2c0"]], 0, 0, 1, 0)}${lin(p + "o", ORF)}</defs>${lame(-38)}${lame(38)}`;
    },
    podium: p => `<defs>${lin(p, OR)}${lin(p + "s", [[0, "#ffffff"], [1, "#9aa6b4"]])}${lin(p + "b", [[0, "#ffc08a"], [1, "#a8581e"]])}</defs>
      <rect x='44' y='46' width='40' height='72' rx='4' fill='url(#${p})' ${SS}/><rect x='8' y='68' width='38' height='50' rx='4' fill='url(#${p}s)' ${SS}/><rect x='82' y='82' width='38' height='36' rx='4' fill='url(#${p}b)' ${SS}/>
      <path d='M64 62 V96 M58 68 L64 62' stroke='${KC}' stroke-width='5' fill='none' stroke-linecap='round'/>${etoile5(64, 24, 18, "#ffd23c")}`,
    calendrier: p => `<defs>${lin(p, [[0, "#fffbe8"], [1, "#e8c88a"]])}${lin(p + "r", [[0, "#ff7a6a"], [1, "#b4141e"]])}</defs>
      <rect x='14' y='22' width='100' height='94' rx='12' fill='url(#${p})' ${SS}/><path d='M14 34 C14 27 19 22 26 22 H102 C109 22 114 27 114 34 V50 H14 Z' fill='url(#${p}r)' ${SS}/>
      <rect x='32' y='10' width='11' height='24' rx='5' fill='#9aa6b4' ${S4b}/><rect x='85' y='10' width='11' height='24' rx='5' fill='#9aa6b4' ${S4b}/>
      ${[0, 1, 2].map(r => [0, 1, 2, 3].map(c => `<rect x='${26 + c * 21}' y='${60 + r * 17}' width='14' height='11' rx='3' fill='#c9a05a' opacity='.65'/>`).join("")).join("")}
      ${etoile5(86, 86, 17, "#ffd23c")}`,
    note: p => `<defs>${lin(p, [[0, "#9ae8ff"], [1, "#1c62c8"]])}</defs>
      <path d='M44 92 V26 L104 14 V80' fill='none' stroke='${KC}' stroke-width='14' stroke-linejoin='round'/><path d='M44 92 V26 L104 14 V80' fill='none' stroke='#3aa8f0' stroke-width='7' stroke-linejoin='round'/>
      <path d='M46 40 L102 29' stroke='${KC}' stroke-width='10'/>
      <ellipse cx='32' cy='94' rx='19' ry='14' fill='url(#${p})' ${SS}/><ellipse cx='92' cy='82' rx='19' ry='14' fill='url(#${p})' ${SS}/>${reflet(26, 89, 6, 3)}${reflet(86, 77, 6, 3)}`,
    cor: p => `<defs>${lin(p, OR)}</defs>
      <path d='M10 62 C28 46 56 40 84 36 L106 16 C122 34 122 76 106 96 L84 76 C58 72 32 74 16 80 Z' fill='url(#${p})' ${SS}/>
      <path d='M50 42 C52 54 52 64 50 76 M70 38 C72 52 72 64 70 76' fill='none' stroke='#8a4a00' stroke-width='6'/>
      <ellipse cx='108' cy='56' rx='8' ry='36' fill='#8a4a00' ${S4b}/><circle cx='12' cy='70' r='8' fill='#ffe98a' ${S4b}/>${reflet(40, 52, 10, 3, -10, 0.6)}`,
    clochette: p => `<defs>${lin(p, OR)}</defs><path d='M64 16 C40 16 30 36 30 60 V80 L18 96 H110 L98 80 V60 C98 36 88 16 64 16 Z' fill='url(#${p})' ${SS}/>
      <circle cx='64' cy='106' r='10' fill='#c06a08' ${S4b}/><rect x='57' y='4' width='14' height='16' rx='6' fill='#c06a08' ${S4b}/>${reflet(46, 48, 6, 16, -10, 0.5)}`,
    bulle: p => `<defs>${lin(p, [[0, "#fffbe8"], [1, "#e8c88a"]])}</defs><path d='M20 14 H108 C116 14 120 18 120 26 V78 C120 86 116 90 108 90 H60 L32 116 L38 90 H20 C12 90 8 86 8 78 V26 C8 18 12 14 20 14 Z' fill='url(#${p})' ${SS}/>
      <rect x='57' y='26' width='14' height='38' rx='7' fill='#e08a0a' ${S4b}/><circle cx='64' cy='76' r='7' fill='#e08a0a' ${S4b}/>`,
    coffre: p => `<defs>${lin(p, [[0, "#c98a5a"], [1, "#6e3a16"]])}${lin(p + "o", OR)}</defs><path d='M14 56 H114 V110 C114 114 110 116 106 116 H22 C18 116 14 114 14 110 Z' fill='url(#${p})' ${SS}/>
      <path d='M14 56 C14 28 34 18 64 18 C94 18 114 28 114 56 Z' fill='url(#${p})' ${SS}/><path d='M36 22 V116 M92 22 V116' stroke='${KC}' stroke-width='14'/><path d='M36 22 V116 M92 22 V116' stroke='#ffc93a' stroke-width='7'/>
      <rect x='52' y='46' width='24' height='26' rx='5' fill='url(#${p}o)' ${S4b}/><circle cx='64' cy='58' r='4' fill='${KC}'/>`,
    loupe: p => `<defs>${rad(p, [[0, "#ffffff"], [0.5, "#bff0ff"], [1, "#5ab0e0"]])}</defs><path d='M80 80 L112 112' stroke='${KC}' stroke-width='24' stroke-linecap='round'/><path d='M80 80 L111 111' stroke='#8a4a1e' stroke-width='13' stroke-linecap='round'/>
      <circle cx='52' cy='52' r='38' fill='#ffc93a' ${SS}/><circle cx='52' cy='52' r='27' fill='url(#${p})' ${S4b}/>${reflet(42, 40, 10, 5)}`,
    sablier: p => `<defs>${lin(p, ORF)}</defs><path d='M34 22 H94 C94 48 72 56 72 64 C72 72 94 80 94 106 H34 C34 80 56 72 56 64 C56 56 34 48 34 22 Z' fill='#d8f4ff' ${SS}/>
      <path d='M44 34 H84 C80 46 68 52 64 60 C60 52 48 46 44 34 Z' fill='#ffc93a'/><path d='M40 104 C46 88 58 82 64 80 C70 82 82 88 88 104 Z' fill='#ffc93a'/><path d='M64 62 V100' stroke='#ffc93a' stroke-width='3'/>
      <rect x='20' y='8' width='88' height='15' rx='6' fill='url(#${p})' ${S4b}/><rect x='20' y='105' width='88' height='15' rx='6' fill='url(#${p})' ${S4b}/>`,
    escargot: p => `<defs>${rad(p, [[0, "#ffe0b0"], [0.6, "#e8a85a"], [1, "#8a4a1a"]])}</defs>
      <path d='M6 106 C6 96 16 92 30 92 H96 L104 72 C106 64 116 64 118 72 L116 98 C114 106 108 110 98 110 H12 C8 110 6 108 6 106 Z' fill='#b8f56a' ${SS}/>
      <path d='M106 70 L100 46 M114 70 L118 46' stroke='${KC}' stroke-width='5' stroke-linecap='round'/><circle cx='100' cy='44' r='6' fill='#fff' ${S4b}/><circle cx='118' cy='44' r='6' fill='#fff' ${S4b}/>
      <circle cx='54' cy='62' r='36' fill='url(#${p})' ${SS}/><path d='M54 62 m-6 0 a6 6 0 1 1 12 0 a13 13 0 1 1 -25 0 a21 21 0 1 1 40 0' fill='none' stroke='${KC}' stroke-width='4' stroke-linecap='round'/>`,
    fanion: p => `<defs>${lin(p, [[0, "#ff8a7a"], [1, "#b4141e"]])}</defs><rect x='20' y='10' width='10' height='110' rx='4' fill='#8a4a1e' ${S4b}/><circle cx='25' cy='10' r='8' fill='#ffc93a' ${S4b}/>
      <path d='M30 20 H112 L96 44 L112 68 H30 Z' fill='url(#${p})' ${SS}/><path d='M56 32 L66 44 L56 56 L46 44 Z' fill='#ffd23c' ${S4b}/>`,
    blason: p => `<defs>${lin(p, [[0, "#ff7a6a"], [1, "#8a0e16"]])}${lin(p + "o", OR)}</defs><path d='M64 6 C80 14 98 16 114 16 V60 C114 90 92 110 64 122 C36 110 14 90 14 60 V16 C30 16 48 14 64 6 Z' fill='url(#${p}o)' ${SS}/>
      <path d='M64 18 C78 24 92 26 104 26 V60 C104 84 86 100 64 110 C42 100 24 84 24 60 V26 C36 26 50 24 64 18 Z' fill='url(#${p})'/>
      <path d='M24 66 L64 42 L104 66 V80 L64 56 L24 80 Z' fill='#ffd23c' ${S4b}/><path d='M64 70 L71 82 L64 94 L57 82 Z' fill='#fff6c8' ${S4b}/>`,
    lune: p => `<defs>${rad(p, [[0, "#ffffff"], [0.6, "#e8e0ff"], [1, "#a898e0"]])}</defs><path d='M80 12 C50 16 28 40 28 68 C28 98 52 118 82 116 C64 106 52 88 52 66 C52 42 64 22 80 12 Z' fill='url(#${p})' ${SS}/>${eclat(98, 34, 12, "#ffd84a")}${eclat(106, 78, 8, "#fff")}`,
  };
  function ic(nom, t = 64, style = "") {
    const f = ICS[nom];
    if (!f) return icone(nom, t, style);
    _uid++;
    return `<svg class="icone" viewBox="0 0 128 128" width="${t}" height="${t}" style="${style}">${f("x" + _uid + "_")}</svg>`;
  }

  // =================================================================== composants
  const PCF = { x: 40, y: 64, w: 1520, h: 790 }, TLF = { x: 20, y: 30, w: 790, h: 344, pointe: false };
  const largeurTitre = t => Math.max(330, Math.round(t.length * 18.5 + 150));
  const cadre = (o, contenu) => panneau({ ...(TEL ? TLF : PCF), ...o, bw: TEL ? (o.bwt || largeurTitre(o.titre)) : (o.bw || Math.max(460, largeurTitre(o.titre))), pad: TEL ? (o.padt || "22px 12px 8px") : (o.futur ? "84px 22px 18px" : o.pad || "50px 22px 18px") }, contenu);
  const fondEcran = (n = "base") => `<div class="fond" style="background-image:url(${FOND(n)})"></div><div class="voile"></div>`;
  const piedC = t => `<div class="pied">${TEL ? `Maquette complémentaire · ${t} · prix provisoires · NON intégré` : `Maquette complémentaire — direction « Royaume draconique » · ${t} · portraits = vrais rendus du jeu · icônes et ornements originaux · prix provisoires · NON intégré`}</div>`;
  const futur = (css = "") => provisoire("MAQUETTE — FONCTIONNALITÉ FUTURE", TEL ? `left:26px;top:60px;transform:rotate(-2deg) scale(.62);transform-origin:0 0;${css}` : `left:70px;top:96px;${css}`);
  const B = (cls, txt, css = "") => `<span class="btn ${cls}" style="${css}">${txt}</span>`;
  const Bt = (cls, txt, css = "") => B(cls, txt, `min-height:44px;font-size:17px;padding:4px 12px 8px;${css}`);
  const barre = (p, css = "", coul = "") => `<div class="barre" style="${css}"><i style="width:${p}%;${coul ? "background:" + coul : ""}"></i></div>`;
  const T = (txt, px, css = "") => `<span class="t" style="font-size:${px}px;${px < 20 ? "-webkit-text-stroke-width:" + (px < 15 ? 3 : 4) + "px;" : ""}${css}">${txt}</span>`;
  const onglets = (l, a = 0, css = "") => l.map((o, i) => `<span class="onglet ${i === a ? "actif" : ""}" style="${css}">${o}</span>`).join("");
  const ongletsT = (l, a = 0) => onglets(l, a, "height:36px;font-size:15px;padding:0 10px 3px;border-radius:12px 12px 5px 5px;border-width:3px");
  const seg = (l, a) => `<span class="seg">${l.map((o, i) => `<span class="${i === a ? "a" : ""}">${o}</span>`).join("")}</span>`;
  const prov = (t = "provisoire") => `<span class="pastilleS" style="background:#8a4a1e">${t}</span>`;
  const fr = n => String(n).replace(".", ",");
  const ids = Object.keys(D.dragons);
  const parR = r => ids.filter(i => D.dragons[i].r === r);
  const MUTS = ["Or", "Diamant", "ArcEnCiel", "Radioactif", "Galactique", "Spectral", "Astral"];
  const mutDe = id => D.mutations.find(m => m.id === id);
  const OEUF = f => `${D.ob}Oeuf_${f}.png`;

  function carteX(d, o = {}) {
    const n = d.n, mini = !!o.mini;
    const long = mini ? (n.length > 12 ? "font-size:11px" : n.length > 10 ? "font-size:12px" : "") : (n.length > 13 ? "font-size:15px;-webkit-text-stroke-width:3px" : "");
    return `<div class="carte r-${d.r} ${mini ? "mini" : ""} ${d.eq ? "equipe" : ""} ${o.sel ? "sel" : ""}" style="${o.style || ""}">
      <div class="fondC"></div>${cimier(d.r)}${d.niv ? `<div class="niv">${d.niv}</div>` : ""}
      ${o.silh ? `<img class="por silh" src="${D.pd[d.id]}">` : portrait(d.id, d.mut)}
      ${d.mut && d.mut !== "Normal" && !o.silh ? `<div style="position:absolute;left:-6px;top:${mini ? 22 : 40}px;z-index:2;transform:rotate(-8deg)">${badgeMut(d.mut, mini)}</div>` : ""}
      <div class="nomC" style="${long}">${o.silh ? "???" : n}</div><div class="prod">${o.bas || `${icone("orbe", mini ? 14 : 18)}${nf(d.prod)}/s`}</div></div>`;
  }
  function carteL(id, o = {}) {
    const L = D.lezards[id], mini = !!o.mini, n = L.n;
    const long = mini ? (n.length > 12 ? "font-size:11px" : n.length > 10 ? "font-size:12px" : "") : (n.length > 13 ? "font-size:15px;-webkit-text-stroke-width:3px" : "");
    return `<div class="carte r-${L.r} ${mini ? "mini" : ""} ${o.travail ? "travail" : ""} ${o.sel ? "sel" : ""}" style="${o.style || ""}">
      <div class="fondC"></div>${cimier(L.r)}${o.niv ? `<div class="niv">${o.niv}</div>` : ""}
      <img class="por" src="${D.pl[id]}" style="${mini ? "" : "top:24px"}">
      <div class="nomC" style="${long}">${n}</div><div class="prod">${icone("vitesse", mini ? 14 : 18)}${fr(L.v)} · ${icone("sac", mini ? 14 : 18)}${L.cap}</div></div>`;
  }
  const ligneStat = (i, l, v, t) => `<div style="display:flex;gap:${t ? 6 : 8}px;align-items:center;padding:${t ? "4px 6px" : "6px 8px"};border-radius:12px;background:#0006;border:2px solid #fff2">${ic(i, t ? 26 : 34)}<div style="min-width:0"><div class="doux" style="font-size:${t ? 11 : 14}px;opacity:.85;white-space:nowrap">${l}</div>${T(v, t ? 15 : 21)}</div></div>`;

  // =================================================================== 1. LÉZARDS — Atelier des lézards (bois + végétation)
  const LZ = ["RoiVaran", "GeckoGalactique", "BasilicTonnerre", "CameleonArc", "LezardDoreSacre", "VaranNebuleuse", "CameleonRieur", "Lezardeau", "BasilicCeleste", "CameleonInfini", "Lezard", "ScinqueBleu"];
  const lierre = (css, flip) => `<svg style="position:absolute;${css};z-index:2;pointer-events:none;${flip ? "transform:scaleX(-1)" : ""}" width="170" height="70" viewBox="0 0 170 70"><path d="M0 8 C40 4 60 30 100 22 C130 16 150 30 170 26" fill="none" stroke="#2a1406" stroke-width="8" stroke-linecap="round"/><path d="M0 8 C40 4 60 30 100 22 C130 16 150 30 170 26" fill="none" stroke="#4a8a2a" stroke-width="4" stroke-linecap="round"/>
    ${[[20, 8, -30], [52, 18, 20], [84, 24, -10], [118, 18, 30], [150, 26, -20], [36, 12, 150], [100, 22, 170]].map(([x, y, r]) => `<path d="M${x} ${y} c6 -14 20 -14 22 -2 c-8 8 -16 8 -22 2z" fill="#7ad04a" stroke="#2a1406" stroke-width="3" transform="rotate(${r} ${x} ${y})"/>`).join("")}</svg>`;
  SUP.lezards = () => {
    const sel = "RoiVaran", L = D.lezards[sel];
    if (TEL) {
      const tel = ["RoiVaran", "GeckoQuasar", "Lezardeau", "Moussu", "GeckoCristal", "CameleonArc", "ScinqueBleu", "Lezard"];
      return `${fondEcran("base")}${cadre({ matiere: "bois", titre: "Atelier des lézards", gemme: "#7aff4a", teinte: ["#b4ff7a", "#2a8a1a", "#0f4a0a"], padt: "20px 12px 4px" }, `
        <div style="display:grid;grid-template-columns:1fr 252px;gap:10px;height:100%">
          <div><div style="display:flex;gap:6px;align-items:flex-end">${ongletsT(["Tous (14)", "Actifs", "Repos"])}<span class="t" style="font-size:15px;-webkit-text-stroke-width:3px;margin-left:auto">${icone("lezard", 22)} 4 / 5 actifs</span></div>
            <div style="display:grid;grid-template-columns:repeat(4,100px);gap:14px 16px;margin-top:14px;padding-left:8px">${tel.map((id, i) => carteL(id, { mini: true, travail: i < 4, sel: i === 0 })).join("")}</div></div>
          <div class="boite bois" style="padding:8px 10px;display:flex;flex-direction:column;gap:6px">
            <div style="display:flex;gap:8px;align-items:center"><img src="${D.pl[sel]}" style="width:92px;height:80px;object-fit:contain;filter:drop-shadow(0 4px 2px #0008)"><div>${T(L.n, 20)}<div style="margin-top:4px"><span class="badgeMut" style="background:${RC[L.r]}">${RN[L.r]}</span></div><div class="doux" style="font-size:12px;margin-top:4px">niv. 6 · au travail</div></div></div>
            <div class="doux" style="font-size:12px">« ${L.desc} »</div>
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:6px">${ligneStat("vitesse", "Vitesse", fr(L.v), 1)}${ligneStat("sac", "Capacité", L.cap + " orbes", 1)}</div>
            <div style="display:flex;gap:8px;margin-top:auto">${Bt("bleu", "Au repos", "flex:1")}${Bt("or", icone("ameliorer", 24) + "Forge", "flex:1")}</div></div></div>`)}
      ${piedC("Lézards · téléphone · cartes 100 px, défilement vertical, boutons ≥ 44 px")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "bois", titre: "Atelier des lézards", gemme: "#7aff4a", teinte: ["#b4ff7a", "#2a8a1a", "#0f4a0a"], pad: "30px 22px 18px" }, `${lierre("left:-8px;top:-6px")}${lierre("right:-8px;top:-6px", true)}
      <div style="display:grid;grid-template-columns:1fr 380px;gap:22px;height:100%">
        <div style="display:flex;flex-direction:column">
          <div style="display:flex;gap:10px;align-items:flex-end;margin-top:30px">${onglets(["Tous (14)", "Au travail", "Au repos", "Rareté ▾"])}
            <span style="margin-left:auto" class="boite"><span class="doux">Tri :</span> ${T("vitesse ▾", 19)}</span></div>
          <div style="display:grid;grid-template-columns:repeat(6,158px);gap:46px 14px;margin-top:40px;padding-left:10px">${LZ.map((id, i) => carteL(id, { travail: i < 4, sel: i === 0, niv: [6, 4, 5, 3, 2, 2, 3, 1, 1, 1, 1, 2][i] })).join("")}</div>
          <div style="margin-top:auto;display:grid;grid-template-columns:1fr 1fr 1fr;gap:16px">
            ${[["lezard", "Lézards au travail", "4 / 5", 80], ["orbe", "Orbes vers la vente", "38/min", 62], ["grimoire", "Lézards découverts", "22 / 60", 37]].map(([i, l, v, p]) => `<div class="boite" style="display:flex;gap:10px;align-items:center">${icone(i, 46)}<div style="flex:1"><div style="display:flex;justify-content:space-between;gap:8px"><span class="doux">${l}</span>${T(v, 20)}</div>${barre(p, "height:16px;margin-top:5px")}</div></div>`).join("")}</div></div>
        <div class="boite bois" style="padding:16px;display:flex;flex-direction:column">
          <div style="position:relative;height:236px;display:grid;place-items:center;border-radius:14px;background:radial-gradient(ellipse at 50% 60%,#ffd86a88,#0000 65%),#3a2210;border:3px solid var(--contour)"><img src="${D.pl[sel]}" style="width:270px;filter:drop-shadow(0 6px 3px #0009)"></div>
          <div style="text-align:center;margin-top:8px">${T(L.n, 32)}</div>
          <div style="display:flex;justify-content:center;gap:8px;margin:6px 0 10px"><span class="badgeMut" style="background:${RC[L.r]}">${RN[L.r]}</span><span class="badgeMut" style="background:#2fbf4a">Au travail</span></div>
          <div class="doux" style="font-size:15px;text-align:center;margin-bottom:10px">« ${L.desc || "Porte les orbes jusqu'à la vente"} »</div>
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px">${ligneStat("vitesse", "Vitesse", fr(L.v))}${ligneStat("sac", "Capacité", L.cap + " orbes")}${ligneStat("etoile", "Niveau", "6 / 20")}${ligneStat("orbe", "Récolte", "12 / min")}</div>
          <div style="display:flex;flex-direction:column;gap:14px;margin-top:auto">
            <div style="display:flex;gap:10px">${B("vert sel", "Au travail", "flex:1;font-size:21px")}${B("bleu", "Au repos", "flex:1;font-size:21px")}</div>
            ${B("or", icone("ameliorer", 32) + "Vitesse : la forge", "font-size:21px")}</div></div></div>`)}
    ${piedC("Lézards · PC 1600×900 · vrais portraits des lézards du jeu · cadres de rareté de la charte")}`;
  };

  // =================================================================== 2. ROLL — Roll des lézards (bois sombre + magie turquoise)
  const PROBA = [["Commun", "51,9 %"], ["PeuCommun", "26 %"], ["Rare", "12 %"], ["Epique", "6 %"], ["Legendaire", "2,5 %"], ["Mythique", "1 %"], ["Divin", "0,4 %"], ["Cosmique", "0,15 %"], ["Celeste", "0,04 %"], ["Transcendant", "0,01 %"], ["Secret", "≈ 0,001 %"]];
  const socle = (w, c = "#5affe8") => `<svg width="${w}" height="${w * 0.32}" viewBox="0 0 300 96" style="position:absolute;left:50%;bottom:0;transform:translateX(-50%)"><ellipse cx="150" cy="60" rx="146" ry="34" fill="#0006"/><path d="M14 44 H286 V62 C286 80 220 92 150 92 C80 92 14 80 14 62 Z" fill="#6a4424" stroke="${KC}" stroke-width="5"/><ellipse cx="150" cy="44" rx="136" ry="28" fill="#a8743e" stroke="${KC}" stroke-width="5"/><ellipse cx="150" cy="44" rx="96" ry="18" fill="none" stroke="${c}" stroke-width="5" opacity=".8"/>${[40, 100, 200, 260].map(x => `<circle cx="${x}" cy="${x < 150 ? 50 : 50}" r="5" fill="${c}"/>`).join("")}</svg>`;
  SUP.roll = () => {
    const id = "CameleonPrisme", L = D.lezards[id];
    const slots = (t) => [["ok", "Proposé"], ["ok", "Prêt"], ["v", "Forge niv. 2"], ["v", "Forge niv. 4"], ["v", "Forge niv. 6"]].map(([e, l], i) => t
      ? `<div style="text-align:center"><div style="width:40px;height:40px;margin:0 auto;border-radius:50%;display:grid;place-items:center;background:radial-gradient(#5affe855,#0000 70%),#1a1416;border:3px solid ${i === 0 ? "#5affe8" : "var(--contour)"};${e === "v" ? "opacity:.7" : ""}">${e === "ok" ? ic("de", 28) : ic("cadenas", 24)}</div><div class="doux" style="font-size:11px">${i + 1}</div></div>`
      : `<div style="display:flex;align-items:center;gap:10px;padding:7px 10px;border-radius:12px;border:3px solid ${i === 0 ? "#5affe8" : "#fff2"};background:${e === "ok" ? "#0008" : "#0005"};${e === "v" ? "opacity:.75" : ""}">
      <div style="width:50px;height:50px;border-radius:50%;display:grid;place-items:center;background:radial-gradient(#5affe855,#0000 70%),#1a1416;border:3px solid var(--contour);flex:none">${e === "ok" ? ic("de", 36) : ic("cadenas", 30)}</div>
      <div>${T("Station " + (i + 1), 19)}<div class="doux" style="font-size:14px">${l}</div></div></div>`).join("");
    const table = (t) => `<div style="display:grid;grid-template-columns:1fr auto;gap:${t ? "1px 8px" : "13px 10px"};align-items:center">${PROBA.map(([r, p]) => `<span class="t" style="font-size:${t ? 12 : 20}px;-webkit-text-stroke-width:${t ? 3 : 4}px;color:${r === "Secret" ? "#c8c8d8" : RC[r]}">${RN[r]}</span><span class="t" style="font-size:${t ? 12 : 20}px;-webkit-text-stroke-width:${t ? 3 : 4}px;text-align:right">${p}</span>`).join("")}</div>`;
    const derniers = ["GeckoNocturne", "Moussu", "VaranDesRives"];
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "roll", titre: "Roll des lézards", gemme: "#5affe8", teinte: ["#9affee", "#1a8a8a", "#0a3a40"] }, `
        <div style="display:grid;grid-template-columns:226px 1fr 196px;gap:10px;height:100%">
          <div style="position:relative">${socle(226).replace("bottom:0", "top:150px")}<div style="position:absolute;left:50%;top:2px;transform:translateX(-50%)">${carteL(id, { style: "transform:scale(.84);transform-origin:50% 0" })}</div></div>
          <div style="display:flex;flex-direction:column;gap:6px;padding-top:4px">
            <div>${T(L.n, 20)} <span class="badgeMut" style="background:${RC[L.r]}">${RN[L.r]}</span></div>
            <div class="doux" style="font-size:12px">« ${L.desc} »</div>
            <div style="display:grid;grid-template-columns:1fr 1fr;gap:6px">${ligneStat("vitesse", "Vitesse", fr(L.v), 1)}${ligneStat("sac", "Capacité", L.cap + " orbes", 1)}</div>
            <div style="display:flex;justify-content:space-between;padding:0 6px">${slots(true)}</div>
            <div style="display:flex;gap:8px;margin-top:auto">${Bt("vert", "Garder", "flex:1")}${Bt("bleu", ic("de", 24) + "Relancer", "flex:1")}</div>
            <div class="doux" style="font-size:12px;text-align:center;margin-top:6px">Roll <b style="color:#8dff6a">gratuit</b> · recharge 12 s</div></div>
          <div class="boite" style="padding:6px 8px">${T("Probabilités", 14)}<div class="doux" style="font-size:11px;margin-bottom:2px">provisoires · Chance niv. 3</div>${table(true)}</div></div>`)}
      ${piedC("Roll · téléphone · probabilités toujours affichées")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "roll", titre: "Roll des lézards", gemme: "#5affe8", teinte: ["#9affee", "#1a8a8a", "#0a3a40"] }, `
      <div style="display:grid;grid-template-columns:300px 1fr 360px;gap:22px;height:100%">
        <div style="display:flex;flex-direction:column;gap:9px">${T("Stations de Roll", 24)}${slots(false)}<div class="doux" style="font-size:14px">Stations 3 à 5 : forge, avec des pièces.</div>
          <div class="boite or" style="margin-top:auto">${T("Derniers lézards gardés", 18)}${derniers.map(k => `<div style="display:flex;align-items:center;gap:8px;margin-top:4px"><img src="${D.pl[k]}" style="width:54px;height:40px;object-fit:contain">${T(D.lezards[k].n, 16)}<span class="pastilleS" style="background:${RC[D.lezards[k].r]};margin-left:auto">${RN[D.lezards[k].r]}</span></div>`).join("")}</div></div>
        <div style="position:relative;display:flex;flex-direction:column;align-items:center">
          <div style="position:relative;width:560px;height:420px">${socle(520)}
            <svg width="560" height="330" viewBox="0 0 560 330" style="position:absolute;left:0;top:0">${[[60, 70, 14], [500, 100, 11], [100, 230, 9], [470, 240, 13], [130, 20, 8], [430, 30, 9]].map(([x, y, s]) => eclat(x, y, s, "#bffff4")).join("")}</svg>
            <div style="position:absolute;left:50%;top:34px;transform:translateX(-50%) scale(1.62);transform-origin:50% 0">${carteL(id, {})}</div></div>
          <div style="display:flex;align-items:center;gap:12px;margin-top:2px">${T(L.n, 38)}<span class="badgeMut" style="background:${RC[L.r]};font-size:18px">${RN[L.r]}</span></div>
          <div class="doux" style="font-size:17px;margin:4px 0 10px">« ${L.desc} »</div>
          <div style="display:grid;grid-template-columns:repeat(3,200px);gap:10px">${ligneStat("vitesse", "Vitesse", fr(L.v))}${ligneStat("sac", "Capacité", L.cap + " orbes")}${ligneStat("lezard", "Tu en as", "0 (nouveau)")}</div>
          <div style="display:flex;gap:18px;margin-top:auto;width:100%">${B("vert", "Garder ce lézard", "flex:1;min-height:66px;font-size:27px")}${B("bleu", ic("de", 40) + "Relancer", "flex:1;min-height:66px;font-size:27px")}</div>
          <div class="doux" style="margin-top:12px">Le Roll est <b style="color:#8dff6a">gratuit</b> (ni pièces ni Robux) · recharge de 12 s par station</div></div>
        <div class="boite or" style="display:flex;flex-direction:column;gap:10px">
          <div style="display:flex;align-items:center;gap:8px">${icone("chance", 46)}<div>${T("Probabilités", 24)}<div class="doux petit">par tirage · valeurs provisoires</div></div></div>
          ${table(false)}
          <div class="boite" style="margin-top:auto;display:flex;gap:10px;align-items:center">${icone("chance", 40)}<div><div class="doux petit">Chance de Roll niv. 3 / 10</div>${T("+6 % de rareté", 19)}</div></div></div></div>`)}
    ${piedC("Roll · PC · probabilités affichées, Roll gratuit")}`;
  };

  // =================================================================== 3. INCUBATEURS — Sanctuaire des œufs (cristaux roses)
  const couveuse = (w, oeuf, etat) => {
    const h = w * 0.9, id = "cv" + (++_uid);
    return `<div style="position:relative;width:${w}px;height:${h}px">
      <svg width="${w}" height="${h}" viewBox="0 0 200 180" style="position:absolute;inset:0"><defs>${lin(id, ORF)}${rad(id + "v", [[0, "#ffffff"], [0.5, etat === "pret" ? "#ffe98a" : "#ffb0f0"], [1, "#7a3ab0"]], 0.5, 0.6, 0.6)}</defs>
        <ellipse cx="100" cy="150" rx="92" ry="22" fill="#0006"/>
        ${[[22, 150, -20], [178, 150, 20], [40, 160, -8], [160, 160, 8]].map(([x, y, r]) => `<path d="M${x} ${y} l-8 -30 l8 -14 l8 14 z" fill="#ff9ad8" stroke="${KC}" stroke-width="3" transform="rotate(${r} ${x} ${y})"/>`).join("")}
        <path d="M30 136 H170 L160 162 H40 Z" fill="url(#${id})" stroke="${KC}" stroke-width="5" stroke-linejoin="round"/>
        <ellipse cx="100" cy="136" rx="70" ry="14" fill="#8a4a1e" stroke="${KC}" stroke-width="4"/>
        ${etat !== "vide" && etat !== "verrou" ? `<ellipse cx="100" cy="96" rx="58" ry="56" fill="url(#${id}v)" opacity=".55"/>` : ""}
        <path d="M40 136 C40 60 66 30 100 30 C134 30 160 60 160 136" fill="#e8f6ff" fill-opacity="${etat === "verrou" ? 0.15 : 0.22}" stroke="${KC}" stroke-width="5"/>
        <path d="M58 120 C56 80 70 54 92 44" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round" opacity=".7"/>
        <circle cx="100" cy="26" r="10" fill="#ff9ad8" stroke="${KC}" stroke-width="4"/></svg>
      ${oeuf ? `<img src="${OEUF(oeuf)}" style="position:absolute;left:${w * 0.27}px;top:${h * 0.2}px;width:${w * 0.46}px;filter:drop-shadow(0 4px 3px #0008)${etat === "pret" ? " drop-shadow(0 0 12px #ffe98a)" : ""}">` : ""}
      ${etat === "verrou" ? `<div style="position:absolute;left:50%;top:44%;transform:translate(-50%,-50%)">${icone("cadenas", w * 0.3)}</div>` : ""}
      ${etat === "vide" ? `<div style="position:absolute;left:50%;top:46%;transform:translate(-50%,-50%);font:400 ${w * 0.3}px/1 var(--f-titre);color:#fff8;-webkit-text-stroke:4px #2a140688">+</div>` : ""}</div>`;
  };
  const COUV = [
    ["Feu", "pret", "Œuf de Feu · Gros", "Volcan", 100, "Prêt !"],
    ["Glace", "en", "Œuf de Glace · Moyen", "Glaces", 62, "reste 3 min 40 s"],
    ["Cristal", "en", "Œuf de Cristal · Petit", "Cristaux", 18, "reste 9 min 05 s"],
    [null, "verrou", "4e couveuse", "4e Renaissance", 0, "se débloque en jouant"],
  ];
  SUP.incubateurs = () => {
    const carteC = ([o, e, n, b, p, r], t) => {
      const w = t ? 150 : 300;
      return `<div class="boite" style="display:flex;flex-direction:column;align-items:center;gap:${t ? 3 : 8}px;padding:${t ? "4px 6px 6px" : "12px"};${e === "pret" ? "border-color:#ffe98a;box-shadow:0 0 22px #ffd23c88" : ""}">
        ${couveuse(t ? 140 : 290, o, e)}
        <div style="text-align:center">${T(n, t ? 13 : 21)}<div class="doux" style="font-size:${t ? 11 : 15}px">${e === "verrou" ? b : "biome · " + b}</div></div>
        ${e === "verrou" ? "" : barre(p, `width:100%;height:${t ? 14 : 18}px`, e === "pret" ? "linear-gradient(#ffe98a,#e08a0a)" : "linear-gradient(#ffb0f0,#b04ae0)")}
        <div class="t ${e === "pret" ? "t-or" : ""}" style="font-size:${t ? 13 : 18}px;-webkit-text-stroke-width:3px">${r}</div>
        ${e === "pret" ? (t ? Bt("or", "Faire éclore", "width:100%") : B("or sel", ic("sablier", 34) + "Faire éclore", "width:100%")) : e === "en" ? (t ? Bt("violet", "Détails", "width:100%") : B("violet", "Détails", "width:100%")) : (t ? Bt("off", "Verrouillée", "width:100%") : B("off", ic("cadenas", 30) + "Verrouillée", "width:100%"))}</div>`;
    };
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "cristal", titre: "Sanctuaire des œufs", gemme: "#ff7ad8", teinte: ["#ffb0f0", "#b02a9a", "#4a0a40"] }, `
        <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:10px">${COUV.map(c => carteC(c, true)).join("")}</div>
        <div class="doux" style="text-align:center;font-size:12px;margin-top:4px">${icone("nuit", 18)} la nuit : incubation ×2 · continue hors connexion · ▼ 5 œufs dans ton sac</div>`)}
      ${piedC("Incubateurs · téléphone")}`;
    }
    const sac = ["Nature", "Electricite", "Lumiere", "Tenebres", "Cosmique"];
    return `${fondEcran("base")}${cadre({ matiere: "cristal", titre: "Sanctuaire des œufs", gemme: "#ff7ad8", teinte: ["#ffb0f0", "#b02a9a", "#4a0a40"], pad: "44px 22px 18px" }, `
      <div style="display:flex;gap:14px;align-items:center;justify-content:center;margin-bottom:12px">
        <div class="boite" style="display:flex;gap:8px;align-items:center">${icone("nuit", 38)}<span class="doux">C'est la nuit :</span>${T("incubation ×2", 20, "color:#d8b4ff")}</div>
        <div class="boite" style="display:flex;gap:8px;align-items:center">${icone("incubateur", 38)}<span class="doux">Couveuses :</span>${T("3 / 3 utilisées", 20)}</div>
        <div class="boite" style="display:flex;gap:8px;align-items:center">${ic("sablier", 34)}<span class="doux">L'incubation continue hors connexion</span></div></div>
      <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:18px">${COUV.map(c => carteC(c, false)).join("")}</div>
      <div class="boite or" style="margin-top:14px;display:flex;align-items:center;gap:16px;padding:8px 16px">
        <div>${T("Dans ton sac", 21)}<div class="doux petit">glisse un œuf sur une couveuse libre</div></div>
        ${sac.map(f => `<div style="position:relative;width:104px;height:104px;border-radius:14px;background:radial-gradient(#ffb0f055,#0000 70%),#0006;border:3px solid #fff3;display:flex;flex-direction:column;align-items:center;justify-content:center"><img src="${OEUF(f)}" style="width:70px;filter:drop-shadow(0 3px 2px #0008)"><span class="doux" style="font-size:13px">${{ Nature: "Nature", Electricite: "Foudre", Lumiere: "Lumière", Tenebres: "Ténèbres", Cosmique: "Cosmique" }[f]}</span></div>`).join("")}
        <span class="doux" style="margin-left:auto;width:260px;font-size:15px">Le contenu d'un œuf est fixé dès son apparition : la couveuse ne le change pas.</span></div>`)}
    ${piedC("Incubateurs · PC · vrais rendus des œufs du jeu")}`;
  };

  // =================================================================== 4. ÉCLOSION — révélation (rayons dorés, violet)
  SUP.eclosion = () => {
    const id = parR("Legendaire")[6] || parR("Legendaire")[0], d = D.dragons[id], mut = "Or", mm = mutDe(mut);
    const prod = d.prod * 40 * mm.mult;
    const grandCadre = (t) => `<div class="carte r-Legendaire" style="width:${t}px;height:${t * 1.18}px;border-radius:26px;box-shadow:0 0 0 6px #ffe98a,0 0 60px 20px #ffd23caa,0 10px 0 #0a0503">
      <div class="fondC" style="border-radius:20px"></div><div style="position:absolute;left:50%;top:-34px;transform:translateX(-50%) scale(${t / 160});transform-origin:50% 100%">${cimier("Legendaire")}</div>
      <div class="grandpor" style="position:absolute;left:8%;top:6%;width:84%;height:84%">${portrait(id, mut, "")}</div></div>`;
    const etapes = ["Tremble", "Fissures", "Lumière", "Rareté", "Éclats", "Silhouette", "Couleurs", "Mutation", "Envol", "Nom", "Fiche"];
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "eclosion", titre: "Éclosion !", gemme: "#ffd23c", teinte: ["#ffe98a", "#c86a0a", "#6a3000"], fermer: false }, `
        <div style="display:grid;grid-template-columns:220px 210px 1fr;gap:12px;height:100%;align-items:center">
          <div style="display:flex;flex-direction:column;gap:6px">${T("Nouveau dans l'Index !", 15, "color:#8dff6a")}${ligneStat("orbe", "Production", nf(prod) + "/s", 1)}${ligneStat("vitesse", "Vol", fr((d.speed * mm.speedMult).toFixed(1)), 1)}${ligneStat("force", "Puissance", d.power + mm.powerBonus, 1)}</div>
          <div style="display:flex;flex-direction:column;align-items:center;gap:4px;margin-top:22px">${grandCadre(140)}<div style="margin-top:4px">${T(d.n, 22)}</div>
            <div style="display:flex;gap:6px"><span class="badgeMut" style="background:${RC.Legendaire}">Légendaire</span>${badgeMut(mut, true)}</div></div>
          <div style="display:flex;flex-direction:column;gap:10px">${Bt("vert", icone("bases", 26) + "Poser (8 / 21)")}${Bt("bleu", icone("dragon", 26) + "Ranger")}${Bt("violet", icone("fusion", 24) + "Fusions")}<div class="doux" style="font-size:11px">Œuf de Feu · Gros · Volcan</div></div></div>`)}
      ${piedC("Éclosion · téléphone · fiche finale de la révélation en 11 temps")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "eclosion", titre: "Éclosion !", bw: 420, gemme: "#ffd23c", teinte: ["#ffe98a", "#c86a0a", "#6a3000"], fermer: false, pad: "40px 26px 18px" }, `
      <svg width="1450" height="690" viewBox="0 0 1450 690" style="position:absolute;left:0;top:0;pointer-events:none">${[[420, 120, 22, "#fff"], [1030, 100, 18, "#ffe98a"], [380, 420, 14, "#ffe98a"], [1080, 400, 24, "#fff"], [560, 70, 10, "#fff"], [900, 60, 12, "#ffe98a"], [1120, 250, 10, "#fff"], [330, 260, 12, "#fff"]].map(([x, y, s, c]) => eclat(x, y, s, c)).join("")}</svg>
      <div style="display:grid;grid-template-columns:330px 1fr 330px;gap:20px;height:100%">
        <div style="display:flex;flex-direction:column;gap:10px;padding-top:30px">
          <div class="boite" style="border-color:#8dff6a;background:#2fbf4a44;display:flex;gap:10px;align-items:center">${icone("grimoire", 46)}<div>${T("Nouveau !", 24, "color:#8dff6a")}<div class="doux petit">ajouté à l'Index : Légendaire 4 / 10</div></div></div>
          ${ligneStat("orbe", "Production", nf(prod) + "/s")}${ligneStat("vitesse", "Vol", fr((d.speed * mm.speedMult).toFixed(1)))}${ligneStat("force", "Puissance", d.power + mm.powerBonus)}${ligneStat("oeuf", "Taille", "Gros")}
          <div class="boite"><div class="doux petit">Venu de</div>${T("Œuf de Feu · Volcan", 19)}</div>
          <div class="boite or"><div class="doux petit">Mutation Or</div>${T("×1,5 production", 19)}<div class="doux petit">chance naturelle 6 % (provisoire)</div></div></div>
        <div style="display:flex;flex-direction:column;align-items:center">
          <div style="margin-top:70px">${grandCadre(350)}</div>
          <div style="margin-top:12px">${T(d.n, 50)}</div>
          <div style="display:flex;gap:10px;margin-top:6px"><span class="badgeMut" style="background:${RC.Legendaire};font-size:20px;padding:5px 14px">Légendaire</span>${badgeMut(mut)}</div></div>
        <div style="display:flex;flex-direction:column;gap:16px;padding-top:60px">
          ${B("vert sel", icone("bases", 40) + "Poser dans la base", "min-height:72px;font-size:25px")}<div class="doux petit" style="margin-top:-8px;text-align:center">emplacement libre : 8 / 21</div>
          ${B("bleu", icone("dragon", 40) + "Ranger dans l'antre", "min-height:64px;font-size:23px")}
          ${B("violet", icone("fusion", 36) + "Voir les fusions", "min-height:60px;font-size:22px")}
          <div class="boite"><div class="doux petit">Le bouton « Passer » reste visible pendant toute la révélation ; la révélation ne bloque jamais le jeu.</div></div></div></div>
      <div style="position:absolute;left:24px;right:24px;bottom:12px;display:flex;gap:6px;align-items:center;justify-content:center">
        ${etapes.map((e, i) => `<span class="pastilleS" style="background:${i < 10 ? "#c86a0a" : "#2fbf4a"}">${i + 1}. ${e}</span>`).join("")}</div>`)}
    ${piedC("Éclosion · PC · dernière des 11 étapes de la révélation (fiche du dragon)")}`;
  };

  // =================================================================== 5. FUSION — Cercle de fusion (alchimie verte)
  const runes = (w) => `<svg width="${w}" height="${w}" viewBox="-100 -100 200 200" style="position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);pointer-events:none;opacity:.8"><circle r="92" fill="none" stroke="#3affc8" stroke-width="3" stroke-dasharray="6 6"/><circle r="74" fill="none" stroke="#3affc8" stroke-width="2"/>
    ${Array.from({ length: 12 }, (_, i) => `<path d="M0 -84 l5 -6 l-5 -6 l-5 6 z" fill="#3affc8" transform="rotate(${i * 30})"/>`).join("")}</svg>`;
  SUP.fusion = () => {
    const idd = parR("Legendaire")[4], d = D.dragons[idd], base = { ...COLL[1], id: idd, n: d.n, r: "Legendaire", mut: "Or", prod: d.prod * 40 * 1.5 };
    const A = { ...base, eq: true, fav: false, prot: false, niv: 30 }, Bd = { ...base, eq: false, fav: false, prot: false, niv: 18 };
    const m1 = mutDe("Or"), m2 = mutDe("Diamant");
    const R = { ...A, mut: "Diamant", prod: A.prod / m1.mult * m2.mult, eq: true };
    const lignes = [["orbe", "Production", nf(A.prod) + "/s", nf(R.prod) + "/s"], ["vitesse", "Vol", fr((d.speed * m1.speedMult).toFixed(1)), fr((d.speed * m2.speedMult).toFixed(1))], ["force", "Puissance", d.power + m1.powerBonus, d.power + m2.powerBonus], ["etoile", "Niveau", "30", "30 (le meilleur)"]].map((x, k, arr) => TEL && k === 3 ? [x[0], x[1], x[2], "30"] : x);
    const fleche = (s = 1) => `<svg width="${60 * s}" height="${40 * s}" viewBox="0 0 34 22"><path d="M2 11 H24 M18 3 L30 11 L18 19" fill="none" stroke="${KC}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/><path d="M2 11 H24 M18 3 L30 11 L18 19" fill="none" stroke="#3affc8" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
    const autel = (inner, w, h) => `<div style="position:relative;width:${w}px;height:${h}px;display:grid;place-items:center">${runes(w)}${inner}</div>`;
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "alchimie", titre: "Cercle de fusion", gemme: "#3affc8", teinte: ["#9affe0", "#1a8a6a", "#0a3a2a"] }, `
        <div style="display:grid;grid-template-columns:1fr 236px;gap:10px;height:100%">
          <div><div style="display:flex;align-items:center;justify-content:space-between;margin-top:16px">${autel(carteX(A, { mini: true }), 140, 156)}${T("+", 30)}${autel(carteX(Bd, { mini: true }), 140, 156)}${fleche(0.8)}${autel(carteX(R, { mini: true, sel: true }), 140, 156)}</div>
            <div class="doux" style="font-size:12px;text-align:center;margin-top:6px">même espèce + même mutation → mutation supérieure (Or → Diamant)</div>
            <div style="display:flex;flex-wrap:wrap;gap:6px;justify-content:center;margin-top:10px">${["garde la meilleure taille", "garde les meilleurs niveaux", "reprend l'emplacement", "cadenas : jamais proposé", "confirmation dès Légendaire"].map(x => `<span class="pastilleS" style="background:#1a8a6a;font-size:12px">${x}</span>`).join("")}</div></div>
          <div class="boite" style="display:flex;flex-direction:column;gap:5px;padding:8px">
            ${lignes.map(([i, l, a, b]) => `<div style="display:flex;align-items:center;gap:6px">${icone(i, 22)}<span class="doux" style="font-size:12px;width:70px">${l}</span>${T(a, 13)}<span class="t t-or" style="font-size:13px;-webkit-text-stroke-width:3px">➜</span>${T(b, 13, "color:#8dff6a")}</div>`).join("")}
            <div style="display:flex;align-items:center;gap:6px;margin-top:2px">${icone("piece", 24)}${T("250 000", 16)} ${prov()}</div>
            ${Bt("violet sel", icone("fusion", 26) + "Fusionner", "margin-top:auto")}</div></div>`)}
      ${piedC("Fusion · téléphone · confirmation obligatoire avant l'animation")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "alchimie", titre: "Cercle de fusion", gemme: "#3affc8", teinte: ["#9affe0", "#1a8a6a", "#0a3a2a"], pad: "44px 22px 18px" }, `
      <div style="display:flex;align-items:center;justify-content:center;gap:26px;height:420px">
        <div style="text-align:center">${autel(`<div style="transform:scale(1.2)">${carteX(A, {})}</div>`, 320, 330)}${T("Autel gauche", 20)}</div>${T("+", 64)}
        <div style="text-align:center">${autel(`<div style="transform:scale(1.2)">${carteX(Bd, {})}</div>`, 320, 330)}${T("Autel droit", 20)}</div>${fleche(1.6)}
        <div style="text-align:center">${autel(`<div style="transform:scale(1.32)">${carteX(R, { sel: true })}</div>`, 360, 350)}${T("Résultat · aperçu", 20, "color:#8dff6a")}</div></div>
      <div style="display:grid;grid-template-columns:1.25fr 1fr 360px;gap:18px;margin-top:10px;height:236px">
        <div class="boite or">${T("Avant ➜ après", 23)}
          ${lignes.map(([i, l, a, b]) => `<div style="display:grid;grid-template-columns:40px 130px 1fr 30px 1fr;align-items:center;gap:6px;margin-top:6px">${icone(i, 36)}<span class="doux">${l}</span>${T(a, 21)}<span class="t t-or" style="font-size:22px">➜</span>${T(b, 21, "color:#8dff6a")}</div>`).join("")}</div>
        <div class="boite">${T("Recette", 23)}
          <div class="doux" style="font-size:16px;line-height:1.45;margin-top:4px">• Même espèce + même mutation → mutation supérieure<br>• Le résultat garde la meilleure taille, les meilleurs niveaux et la meilleure puissance<br>• Il reprend l'emplacement de production<br>• Un dragon avec cadenas n'est jamais proposé</div></div>
        <div class="boite or" style="display:flex;flex-direction:column;gap:10px">
          <div style="display:flex;align-items:center;gap:10px">${icone("piece", 46)}<div><div class="doux petit">Coût de la fusion</div>${T("250 000", 30)}</div>${prov()}</div>
          ${B("violet sel", icone("fusion", 40) + "Fusionner", "min-height:66px;font-size:28px")}
          <div class="doux petit">Légendaire ou plus : une confirmation récapitule tout avant l'animation.</div></div></div>`)}
    ${piedC("Fusion · PC · recette déterministe proposée dans GAME_DESIGN (non définitive)")}`;
  };

  // =================================================================== 6. MUTATION — Cabinet des fioles (verre violet)
  SUP.mutation = () => {
    const base = parR("Epique")[5], vues = ["Normal", "Or", "Diamant", "ArcEnCiel", "Radioactif"];
    const tuile = (m, t) => {
      const mu = mutDe(m), vu = vues.includes(m);
      return `<div style="position:relative;height:${t ? 132 : 262}px;border-radius:16px;border:3px solid ${m === "Spectral" ? "#ffe98a" : "#fff3"};background:radial-gradient(#ffffff22,#0000 70%),#0006;${m === "Spectral" ? "box-shadow:0 0 18px #ffd23c88" : ""}">
        <div class="grandpor" style="width:${t ? 74 : 172}px;height:${t ? 74 : 172}px;margin-top:${t ? 4 : 10}px">${vu || m === "Spectral" ? portrait(base, m, "") : `<img class="por silh" src="${D.pd[base]}">`}</div>
        <div style="position:absolute;left:0;right:0;top:${t ? 76 : 186}px;text-align:center">${m === "Normal" ? `<span class="badgeMut" style="background:#888">Normal</span>` : badgeMut(m, t)}</div>
        <div style="position:absolute;left:0;right:0;bottom:${t ? 4 : 8}px;text-align:center">${T("×" + fr(mu.mult), t ? 14 : 20)}${t ? "" : `<span class="doux" style="font-size:14px"> · ${mu.naturalChancePercent == null ? "base" : fr(mu.naturalChancePercent) + " %"}</span>`}</div>
        ${!vu && m !== "Spectral" ? `<div style="position:absolute;right:6px;top:6px">${icone("cadenas", t ? 22 : 30)}</div>` : ""}</div>`;
    };
    const fioles = [["Spectral", 1], ["Or", 2], ["ArcEnCiel", 1]];
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "fioles", titre: "Cabinet des mutations", gemme: "#d8a8ff", teinte: ["#e2b4ff", "#7a2ad8", "#2a0a5a"] }, `
        <div style="display:grid;grid-template-columns:1fr 228px;gap:10px;height:100%">
          <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:8px;align-content:start;margin-top:4px">${["Normal", ...MUTS].map(m => tuile(m, true)).join("")}</div>
          <div class="boite" style="display:flex;flex-direction:column;gap:6px;padding:8px">${T("Tes fioles", 16)}
            ${fioles.map(([m, n], i) => `<div style="display:flex;align-items:center;gap:6px;padding:3px 6px;border-radius:10px;background:${i === 0 ? "#ffd23c33" : "#0005"};border:2px solid ${i === 0 ? "#ffe98a" : "#fff2"}">${icone("mutation", 26)}<span class="t" style="font-size:14px;-webkit-text-stroke-width:3px;color:${MC[m]}">${MN[m]}</span><span class="t" style="font-size:14px;-webkit-text-stroke-width:3px;margin-left:auto">×${n}</span></div>`).join("")}
            <div class="doux" style="font-size:11px">sur un dragon (immédiat) ou un œuf (à l'éclosion)</div>
            ${Bt("violet sel", "Appliquer", "margin-top:auto")}</div></div>`)}
      ${piedC("Mutation · téléphone · multiplicateurs et chances = valeurs provisoires du jeu")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "fioles", titre: "Cabinet des mutations", gemme: "#d8a8ff", teinte: ["#e2b4ff", "#7a2ad8", "#2a0a5a"], pad: "44px 22px 18px" }, `
      <div style="display:grid;grid-template-columns:1fr 420px;gap:22px;height:100%">
        <div style="display:flex;flex-direction:column">
          <div style="display:flex;align-items:baseline;gap:12px">${T("Les 8 états d'un dragon", 26)}<span class="doux">production × · chance naturelle à l'éclosion (provisoires) · 5 / 8 vues</span></div>
          <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:14px;margin-top:12px">${["Normal", ...MUTS].map(m => tuile(m, false)).join("")}</div>
          <div class="boite" style="margin-top:auto;display:flex;gap:12px;align-items:center">${icone("mutation", 44)}<div class="doux" style="font-size:16px">Une mutation change l'apparence <b>et</b> les statistiques (production, vol, puissance). Elle s'obtient à l'éclosion, par fusion, par une fiole ou lors d'un événement.</div></div></div>
        <div class="boite or" style="display:flex;flex-direction:column;gap:10px">
          <div style="display:flex;align-items:center;gap:8px">${icone("potion", 48)}${T("Tes fioles", 26)}</div>
          ${fioles.map(([m, n], i) => `<div style="display:flex;align-items:center;gap:10px;padding:6px 10px;border-radius:14px;background:${i === 0 ? "#ffd23c33" : "#0006"};border:3px solid ${i === 0 ? "#ffe98a" : "#fff2"}">${icone("mutation", 40)}<div><span class="t" style="font-size:21px;color:${MC[m]}">Fiole ${MN[m]}</span><div class="doux petit">garantit la mutation ${MN[m]}</div></div>${T("×" + n, 24, "margin-left:auto")}</div>`).join("")}
          <div class="doux" style="font-size:15px">Appliquer sur :</div>
          <div>${seg(["Un dragon", "Un œuf"], 0)}</div>
          <div style="display:flex;align-items:center;gap:8px;justify-content:center">${carteX({ id: base, n: D.dragons[base].n, r: "Epique", niv: 22, mut: "Normal", prod: D.dragons[base].prod * 15 * 3.5 }, {})}
            <span class="t t-or" style="font-size:30px">➜</span>${carteX({ id: base, n: D.dragons[base].n, r: "Epique", niv: 22, mut: "Spectral", prod: D.dragons[base].prod * 15 * 3.5 * 8 }, { sel: true })}</div>
          ${B("violet sel", icone("mutation", 38) + "Appliquer la fiole", "min-height:62px;font-size:24px;margin-top:auto")}
          <div class="doux petit">Les fioles se gagnent en jouant (récompenses, événements) : sources à définir.</div></div></div>`)}
    ${piedC("Mutation · PC · même dragon montré avec les 8 états (calque découpé à la silhouette)")}`;
  };

  // =================================================================== 7. GRIMOIRE — Grimoire d'aide (cuir + parchemin)
  const CHAP = [["oeuf", "Voler un œuf", 1], ["sauvage", "Les biomes", 1], ["dragon", "Dragons et base", 1], ["lezard", "Lézards et vente", 1], ["ameliorer", "La forge", 1], ["rebirth", "Renaître", 0], ["monture", "Montures", 0], ["fusion", "Fusions", 0]];
  const etapeG = (i, titre, txt, t) => `<div style="display:flex;gap:${t ? 6 : 10}px;align-items:flex-start;margin-top:${t ? 4 : 10}px"><span style="flex:none;width:${t ? 24 : 34}px;height:${t ? 24 : 34}px;border-radius:50%;display:grid;place-items:center;background:linear-gradient(#ffe98a,#e08a0a);border:3px solid var(--contour)" class="t"><span style="font-size:${t ? 13 : 18}px;-webkit-text-stroke-width:3px">${i}</span></span><div><div class="sombre" style="font-size:${t ? 13 : 21}px">${titre}</div><div class="sombre" style="font-size:${t ? 12 : 17}px;font-weight:700;opacity:.85">${txt}</div></div></div>`;
  const page = (inner, css = "") => `<div style="position:relative;border-radius:10px;border:3px solid var(--contour);background:radial-gradient(ellipse at 50% 40%,#fff8e4 0,#f1d9a6 70%,#dcb478 100%);color:var(--texte-sombre);box-shadow:inset 0 0 30px #a8743e66;${css}">${inner}</div>`;
  SUP.grimoire = () => {
    const illus = (s) => `<div style="display:flex;align-items:center;justify-content:center;gap:${6 * s}px;padding:${6 * s}px;border-radius:12px;background:#c9a05a44">${icone("sauvage", 52 * s)}<span class="t t-or" style="font-size:${24 * s}px">➜</span>${icone("oeuf", 52 * s)}<span class="t t-or" style="font-size:${24 * s}px">➜</span>${icone("vitesse", 52 * s)}<span class="t t-or" style="font-size:${24 * s}px">➜</span>${icone("bases", 52 * s)}</div>`;
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "cuir", titre: "Grimoire d'aide", gemme: "#ffb04a", teinte: ["#e8b070", "#8a4a1e", "#3a1a08"] }, `
        <div style="display:grid;grid-template-columns:150px 1fr 170px;gap:10px;height:100%">
          <div style="display:flex;flex-direction:column;gap:4px">${CHAP.map(([i, n, ok], k) => `<div style="display:flex;align-items:center;gap:4px;padding:1px 6px;border-radius:10px;border:2px solid var(--contour);background:${k === 0 ? "linear-gradient(#ffe98a,#e08a0a)" : ok ? "linear-gradient(#a8743e,#6e4724)" : "#3a2a1e"}">${icone(i, 26)}<span class="t" style="font-size:12px;-webkit-text-stroke-width:3px;${ok ? "" : "color:#c8b8a8"}">${n}</span></div>`).join("")}</div>
          ${page(`<div style="padding:8px 12px"><div class="t t-or" style="font-size:19px;-webkit-text-stroke-width:4px">Voler un œuf</div>${illus(0.55)}
            ${etapeG(1, "Choisis un œuf", "Le mot sur l'œuf dit s'il est accessible.", 1)}${etapeG(2, "Fuis le gardien", "Il abandonne à l'entrée du village.", 1)}${etapeG(3, "Rapporte-le", "Pose-le dans une couveuse de ta base.", 1)}<div class="sombre" style="font-size:12px;font-weight:700;margin-top:6px;padding:4px 8px;border-radius:8px;background:#c9a05a44">${icone("monture", 22)} Œuf dans les bras : pas de vol en monture.</div></div>`, "height:100%")}
          <div class="boite" style="display:flex;flex-direction:column;gap:6px;padding:8px">${T("Assistance", 15)}
            ${["Débutant", "Autonome", "Expert"].map((n, i) => `<span class="onglet ${i === 1 ? "actif" : ""}" style="height:34px;font-size:15px;border-radius:12px;justify-content:center;border-width:3px">${n}</span>`).join("")}
            <div class="doux" style="font-size:12px">23 / 34 pages</div>${barre(68, "height:12px")}<div class="doux" style="font-size:11px;margin-top:auto">Pages « à découvrir » lisibles aussi.</div></div></div>`)}
      ${piedC("Grimoire · téléphone · une page à la fois, chapitres à gauche")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "cuir", titre: "Grimoire d'aide", gemme: "#ffb04a", teinte: ["#e8b070", "#8a4a1e", "#3a1a08"], pad: "44px 22px 18px" }, `
      <div style="display:grid;grid-template-columns:250px 1fr;gap:18px;height:100%">
        <div style="display:flex;flex-direction:column;gap:8px">${T("Chapitres", 23)}
          ${CHAP.map(([i, n, ok], k) => `<div style="display:flex;align-items:center;gap:8px;padding:4px 10px;border-radius:12px 22px 22px 12px;border:3px solid var(--contour);background:${k === 0 ? "linear-gradient(#ffe98a,#e08a0a)" : ok ? "linear-gradient(#a8743e,#6e4724)" : "linear-gradient(#5a4636,#3a2a1e)"};${k === 0 ? "transform:translateX(10px)" : ""}">${icone(i, 40)}<div>${T(n, 18, ok ? "" : "color:#d8c8b8")}${ok ? "" : `<div class="doux" style="font-size:13px">à découvrir · lisible</div>`}</div></div>`).join("")}
          <div class="boite" style="margin-top:auto"><div class="doux" style="font-size:14px">23 / 34 pages découvertes</div>${barre(68, "height:14px;margin-top:4px")}</div></div>
        <div style="display:flex;flex-direction:column;gap:12px">
          <div style="position:relative;display:grid;grid-template-columns:1fr 1fr;gap:0;flex:1;padding:12px;border-radius:18px;background:linear-gradient(#5a2e12,#3a1a08);border:4px solid var(--contour);box-shadow:inset 0 3px 0 #fff3">
            <div style="position:absolute;left:50%;top:12px;bottom:12px;width:18px;transform:translateX(-50%);background:linear-gradient(90deg,#0000,#3a1a0888,#0000);z-index:2"></div>
            ${page(`<div style="padding:16px 22px"><div class="t t-or" style="font-size:32px">Voler un œuf</div><div class="sombre" style="font-size:15px;opacity:.8;margin-bottom:8px">Chapitre 1 · page 1 / 4</div>${illus(1.3)}
              ${etapeG(1, "Choisis un œuf à ta portée", "Le mot affiché sur l'œuf (« Accessible », « Difficile ») compare ta vitesse à celle du gardien.")}
              ${etapeG(2, "Fuis le gardien du biome", "Un seul gardien te suit : celui du biome de l'œuf. Il abandonne à l'entrée du village.")}
              ${etapeG(3, "Rapporte l'œuf chez toi", "Pose-le dans une couveuse de ta base pour le faire éclore.")}
              <div style="display:flex;gap:12px;align-items:center;margin-top:22px;padding:12px;border-radius:12px;background:#ffd23c33;border:2px solid #c9a05a">${icone("ameliorer", 60)}<div class="sombre" style="font-size:17px"><b>Astuce :</b> la forge augmente ta vitesse ; un œuf « Difficile » peut alors devenir « Accessible ».</div></div></div>`, "border-radius:10px 0 0 10px")}
            ${page(`<div style="padding:16px 22px"><div class="t t-or" style="font-size:28px">Bon à savoir</div>
              <div style="display:flex;gap:12px;align-items:center;margin-top:10px;padding:10px;border-radius:12px;background:#c9a05a44">${icone("monture", 64)}<div class="sombre" style="font-size:16px">Avec un œuf dans les bras, tu ne peux pas voler sur ta monture : à toi de courir !</div></div>
              <div style="display:flex;gap:12px;align-items:center;margin-top:10px;padding:10px;border-radius:12px;background:#c9a05a44">${icone("nuit", 64)}<div class="sombre" style="font-size:16px">La nuit, les œufs éclosent deux fois plus vite.</div></div>
              <div style="display:flex;gap:12px;align-items:center;margin-top:10px;padding:10px;border-radius:12px;background:#0001;border:2px dashed #8a6a4a">${icone("cadenas", 56)}<div class="sombre" style="font-size:16px;opacity:.75">« Les gardiens fatigués » — page à découvrir, lisible dès maintenant.</div></div>
              <div style="display:flex;gap:12px;align-items:center;margin-top:10px;padding:10px;border-radius:12px;background:#c9a05a44">${icone("sac", 64)}<div class="sombre" style="font-size:16px">Ton sac garde 15 œufs : vide-le dans tes couveuses avant de repartir.</div></div>
              <div style="display:flex;gap:12px;align-items:center;margin-top:10px;padding:10px;border-radius:12px;background:#c9a05a44">${icone("sauvage", 64)}<div class="sombre" style="font-size:16px">Les 12 biomes se suivent, de la Prairie au Primordial : plus loin, des œufs plus rares.</div></div></div>`, "border-radius:0 10px 10px 0")}</div>
          <div style="display:flex;align-items:center;gap:14px">${B("bleu", "◀ Page", "font-size:20px")}${B("bleu", "Page ▶", "font-size:20px")}
            <span class="doux" style="margin-left:auto">Niveau d'assistance :</span>${seg(["Débutant", "Autonome", "Expert"], 1)}</div></div></div>`)}
    ${piedC("Grimoire · PC · toutes les pages restent consultables, rien n'est obligatoire")}`;
  };

  // =================================================================== 8. INDEX — Index de la collection (cuir bleu nuit + or)
  const BONUS = { Commun: "+5 % argent", PeuCommun: "+5 % vitesse", Rare: "+5 % chance", Epique: "+10 % force", Legendaire: "+10 % argent", Mythique: "+10 % incubation", Divin: "+10 % récolte", Cosmique: "+15 % argent", Celeste: "+10 % chance", Transcendant: "+15 % force", Secret: "+20 % argent", Primordial: "+25 % production" };
  const TROUVES = { Commun: 15, PeuCommun: 12, Rare: 7, Epique: 5, Legendaire: 4, Mythique: 2, Divin: 1, Cosmique: 1, Celeste: 0, Transcendant: 0, Secret: 1, Primordial: 0 };
  SUP.index = () => {
    const rar = D.raretes.map(r => r.id);
    const tuile = (r, t, sel) => {
      const n = D.compte[r], f = TROUVES[r], fini = f >= n;
      return `<div style="position:relative;border-radius:14px;padding:${t ? "4px 6px 5px" : "26px 10px 8px"};border:3px solid ${sel ? "#ffe98a" : fini ? "#8dff6a" : "#fff3"};background:${fini ? "#2fbf4a33" : "#0007"};${sel ? "box-shadow:0 0 16px #ffd23c99" : ""}">
        ${t ? "" : `<div style="position:absolute;left:50%;top:-20px;transform:translateX(-50%) scale(.8)">${cimier(r)}</div>`}
        <div style="display:flex;justify-content:space-between;align-items:baseline;gap:4px"><span class="t" style="font-size:${t ? 13 : 19}px;-webkit-text-stroke-width:${t ? 3 : 4}px;color:${r === "Secret" ? "#c8c8d8" : RC[r]};white-space:nowrap">${RN[r]}</span>${T(f + "/" + n, t ? 13 : 18)}</div>
        ${barre(f / n * 100, `height:${t ? 11 : 14}px;margin:${t ? 3 : 5}px 0`, fini ? "" : "linear-gradient(#ffe98a,#e08a0a)")}
        <div class="doux" style="font-size:${t ? 11 : 14}px;white-space:nowrap">${fini ? "✔ " : ""}${BONUS[r]}</div>
        ${t ? "" : `<div style="display:flex;justify-content:center;gap:2px;margin-top:6px">${parR(r).slice(0, 4).map((id, k) => `<img src="${D.pd[id]}" class="${k < f ? "" : "silh"}" style="width:46px;height:46px;object-fit:contain">`).join("")}</div>`}</div>`;
    };
    const sel = "Rare", esp = parR(sel);
    const vu = new Set(esp.slice(0, TROUVES[sel]));
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "index", titre: "Index", gemme: "#4a9aff", teinte: ["#9ac8ff", "#2a4ab0", "#0a1a5a"] }, `
        <div style="display:flex;gap:6px">${ongletsT(["Dragons", "Lézards", "Mutations", "Tailles", "Fusions"])}<span class="doux" style="margin-left:auto;font-size:12px;align-self:center">bonus provisoires</span></div>
        <div style="display:grid;grid-template-columns:1fr 250px;gap:10px;margin-top:6px">
          <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:6px">${rar.map(r => tuile(r, true, r === sel)).join("")}</div>
          <div class="boite" style="padding:6px 8px">${T("Rare · 7 / 12", 15)}
            <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:4px;margin-top:4px">${esp.map(id => `<img src="${D.pd[id]}" class="${vu.has(id) ? "" : "silh"}" style="width:50px;height:44px;object-fit:contain">`).join("")}</div></div></div>
        <div class="boite" style="margin-top:6px;display:flex;gap:8px;align-items:center;padding:2px 10px">${icone("etoile", 22)}${T("Bonus actifs :", 14)}${["+5 % argent", "+5 % vitesse", "+5 % force"].map(b => `<span class="pastilleS" style="background:#2fbf4a;font-size:12px">${b}</span>`).join("")}</div>`)}
      ${piedC("Index · téléphone · silhouettes pour les espèces non trouvées")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "index", titre: "Index de la collection", gemme: "#4a9aff", teinte: ["#9ac8ff", "#2a4ab0", "#0a1a5a"], pad: "40px 22px 18px" }, `
      <div style="display:flex;gap:10px;align-items:flex-end">${onglets(["Dragons 48 / 93", "Lézards 22 / 60", "Mutations 5 / 8", "Tailles 4 / 5", "Œufs 8 / 8", "Fusions 3"])}</div>
      <div style="display:grid;grid-template-columns:1fr 470px;gap:20px;margin-top:14px">
        <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:30px 12px;padding-top:18px">${rar.map(r => tuile(r, false, r === sel)).join("")}</div>
        <div class="boite or" style="display:flex;flex-direction:column;gap:8px">
          <div style="display:flex;align-items:center;gap:10px">${cimier("Rare").replace('class="cimier"', 'style="position:static"')}<div>${T("Rare · 7 / 12", 26)}<div class="doux petit">bonus à la fin de la catégorie : <b style="color:#8ae4ff">${BONUS.Rare}</b> (provisoire)</div></div></div>
          <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:8px">${esp.map(id => `<div style="text-align:center;padding:4px;border-radius:12px;background:${vu.has(id) ? "radial-gradient(#3a98e855,#0000 70%),#0005" : "#0005"};border:2px solid #fff2"><img src="${D.pd[id]}" class="${vu.has(id) ? "" : "silh"}" style="width:86px;height:86px;object-fit:contain"><div class="t" style="font-size:13px;-webkit-text-stroke-width:3px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${vu.has(id) ? D.dragons[id].n : "???"}</div></div>`).join("")}</div>
          <div class="doux petit" style="margin-top:auto">Chaque catégorie terminée donne un bonus permanent, cumulable.</div></div></div>
      <div class="boite" style="margin-top:16px;display:flex;gap:16px;align-items:center">${icone("etoile", 44)}${T("Bonus actifs :", 21)}
        ${["+5 % argent (Commun)", "+5 % vitesse (Peu commun)", "+5 % force (Tailles)"].map(b => `<span class="pastilleS" style="background:#2fbf4a;font-size:16px">${b}</span>`).join("")}<span class="doux petit" style="margin-left:auto">valeurs provisoires</span></div>`)}
    ${piedC("Index · PC · 12 catégories de rareté avec leur cimier, bonus de l'Index (provisoires)")}`;
  };

  // =================================================================== 9. APPARENCES DE BASE — Catalogue royal (velours bleu + or)
  const vortexMini = (cx, cy, r) => { const [, c1, c2] = STADES[3], id = "vm" + (++_uid); return `<defs>${rad(id, [[0, "#fff"], [0.25, c1], [0.75, c2], [1, c2, 0]], 0.5, 0.5, 0.5)}</defs><ellipse cx="${cx}" cy="${cy}" rx="${r}" ry="${r * 1.25}" fill="url(#${id})"/>${[0, 90, 180, 270].map(a => `<path d="M${cx} ${cy} c0 -${r * 0.5} ${r * 0.5} -${r * 0.7} ${r * 0.8} -${r * 0.35}" fill="none" stroke="#fff" stroke-width="3" opacity=".6" transform="rotate(${a} ${cx} ${cy})"/>`).join("")}`; };
  const ks = `stroke="${KC}" stroke-width="4" stroke-linejoin="round"`;
  const tourC = (x, y, w, h, c1, c2, toit) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${c1}" ${ks}/>${toit === "cren" ? Array.from({ length: 3 }, (_, i) => `<rect x="${x + i * w / 3 + 1}" y="${y - 10}" width="${w / 3 - 6}" height="12" fill="${c1}" ${ks}/>`).join("") : `<path d="M${x - 6} ${y} L${x + w / 2} ${y - h * 0.7} L${x + w + 6} ${y} Z" fill="${c2}" ${ks}/>`}<rect x="${x + w / 2 - 6}" y="${y + 16}" width="12" height="18" rx="6" fill="#2a1406"/>`;
  const APP = [
    { n: "Bastion de pierre", rang: 0, prix: "de base", etat: "equipe", ciel: ["#8ad0ff", "#d8f0ff"], sol: "#5ab04a", deco: ["Remparts crénelés", "Bannières rouges", "Porte en chêne"], fx: ["Fumée des braseros"],
      d: () => `${tourC(40, 120, 50, 90, "#9a958c", "#b4141e", "cren")}${tourC(310, 120, 50, 90, "#9a958c", "#b4141e", "cren")}<rect x="90" y="150" width="220" height="60" fill="#8a857c" ${ks}/>${Array.from({ length: 9 }, (_, i) => `<rect x="${94 + i * 24}" y="140" width="16" height="12" fill="#8a857c" ${ks}/>`).join("")}<path d="M180 210 V176 C180 160 220 160 220 176 V210 Z" fill="#6e4724" ${ks}/><path d="M60 120 V70 M330 120 V70" stroke="${KC}" stroke-width="4"/><path d="M62 72 H96 L86 84 L96 96 H62 Z M332 72 H366 L356 84 L366 96 H332 Z" fill="#d8283a" ${ks}/>` },
    { n: "Sanctuaire sylvestre", rang: 1, prix: "250 k", etat: "possede", ciel: ["#bff0a0", "#f0ffd8"], sol: "#4a9a3a", deco: ["Palissade de pieux", "Deux arbres anciens", "Arche de racines"], fx: ["Lucioles", "Champignons lumineux"],
      d: () => `${Array.from({ length: 15 }, (_, i) => `<path d="M${40 + i * 22} 212 V160 L${51 + i * 22} 146 L${62 + i * 22} 160 V212 Z" fill="${i % 2 ? "#a8743e" : "#8a5a2e"}" ${ks}/>`).join("")}<path d="M150 214 C140 120 260 120 250 214" fill="none" stroke="${KC}" stroke-width="18"/><path d="M150 214 C140 120 260 120 250 214" fill="none" stroke="#7a4e26" stroke-width="10"/><rect x="40" y="96" width="16" height="70" fill="#6e4724" ${ks}/><circle cx="48" cy="80" r="44" fill="#4fb83a" ${ks}/><rect x="344" y="96" width="16" height="70" fill="#6e4724" ${ks}/><circle cx="352" cy="80" r="44" fill="#4fb83a" ${ks}/>${[[90, 200], [300, 204], [120, 206]].map(([x, y]) => `<path d="M${x - 12} ${y} Q${x} ${y - 22} ${x + 12} ${y} Z" fill="#ff7ad8" ${ks}/><rect x="${x - 3}" y="${y}" width="6" height="8" fill="#fff6dc" ${ks}/>`).join("")}${[[100, 60], [280, 50], [200, 100], [330, 140]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="4" fill="#fffba0"/><circle cx="${x}" cy="${y}" r="9" fill="#fffba0" opacity=".3"/>`).join("")}` },
    { n: "Palais de givre", rang: 2, prix: "1,2 M", etat: "achat", ciel: ["#a0c8ff", "#e8f6ff"], sol: "#e8f6ff", deco: ["Flèches de glace", "Murs translucides", "Lustre de cristal"], fx: ["Neige légère", "Aurore boréale"],
      d: () => `<path d="M0 40 C80 10 160 60 240 30 C300 10 360 40 400 30" fill="none" stroke="#7affc8" stroke-width="14" opacity=".45"/>${[[50, 70, 40], [110, 40, 34], [290, 40, 34], [350, 70, 40], [170, 90, 24], [230, 90, 24]].map(([x, y, w]) => `<path d="M${x - w / 2} 212 L${x - w / 2} ${y + 60} L${x} ${y} L${x + w / 2} ${y + 60} L${x + w / 2} 212 Z" fill="#cdeeff" ${ks}/><path d="M${x} ${y + 10} L${x} 200" stroke="#fff" stroke-width="3" opacity=".8"/>`).join("")}<rect x="80" y="160" width="240" height="52" fill="#bfe6ff" fill-opacity=".8" ${ks}/>${[[60, 30], [200, 20], [330, 50], [150, 60]].map(([x, y]) => eclat(x, y, 6, "#fff")).join("")}` },
    { n: "Forge volcanique", rang: 2, prix: "4,5 M", etat: "achat", ciel: ["#3a1410", "#a8401e"], sol: "#3a2a26", deco: ["Murs de basalte", "Cheminées de forge", "Enclumes géantes"], fx: ["Rivières de lave", "Braises qui montent"],
      d: () => `<path d="M30 212 L40 120 L80 110 L90 212 Z M310 212 L320 110 L360 120 L370 212 Z" fill="#4a3a36" ${ks}/><rect x="90" y="150" width="220" height="62" fill="#3a2e2a" ${ks}/><rect x="56" y="70" width="18" height="44" fill="#2a2220" ${ks}/><rect x="326" y="70" width="18" height="44" fill="#2a2220" ${ks}/>${flamme(65, 72, 0.8)}${flamme(335, 72, 0.8)}<path d="M20 224 C80 214 120 236 200 224 C260 214 320 236 384 222" fill="none" stroke="#ff7a1a" stroke-width="10"/><path d="M20 224 C80 214 120 236 200 224 C260 214 320 236 384 222" fill="none" stroke="#ffe14a" stroke-width="4"/>${[[120, 60], [260, 40], [200, 80], [90, 30], [320, 20]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="3" fill="#ffb03a"/>`).join("")}<path d="M150 150 L170 132 H230 L250 150" fill="#5a4a46" ${ks}/>` },
    { n: "Citadelle d'obsidienne", rang: 3, prix: "18 M", etat: "achat", ciel: ["#1a0a3a", "#5a2a8a"], sol: "#2a1e3a", deco: ["Tours à pointes", "Pont de chaînes", "Statues de dragons"], fx: ["Runes flottantes", "Halo violet"],
      d: () => `<path d="M330 30 C316 34 308 48 312 60 C318 50 326 44 340 44 C336 38 334 34 330 30 Z" fill="#e8e0ff"/>${[[50, 40, 36], [110, 70, 26], [290, 70, 26], [350, 40, 36], [200, 20, 30]].map(([x, y, w]) => `<path d="M${x - w / 2} 212 V${y + 40} L${x - w / 2 - 8} ${y + 30} L${x} ${y} L${x + w / 2 + 8} ${y + 30} L${x + w / 2} ${y + 40} V212 Z" fill="#2a1e3a" ${ks}/><path d="M${x} ${y + 14} V${y + 60}" stroke="#d070ff" stroke-width="3"/>`).join("")}<rect x="70" y="160" width="260" height="52" fill="#1e1430" ${ks}/>${[[90, 110], [310, 110], [200, 140]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="13" fill="#d070ff" opacity=".3"/><circle cx="${x}" cy="${y}" r="9" fill="none" stroke="#f0c8ff" stroke-width="3"/><path d="M${x - 4} ${y - 3} L${x} ${y + 4} L${x + 4} ${y - 3}" fill="none" stroke="#f0c8ff" stroke-width="2"/>`).join("")}` },
    { n: "Temple céleste", rang: 3, prix: "60 M", etat: "achat", ciel: ["#ffe8b0", "#b8e0ff"], sol: "#f4f0ff", deco: ["Colonnades de marbre", "Dômes d'or", "Îles flottantes"], fx: ["Rayons dorés", "Cascades dans le vide", "Plumes lumineuses"],
      d: () => `${[0, 1, 2, 3, 4, 5].map(i => `<path d="M200 -20 L${60 + i * 56} 230" stroke="#fff6c8" stroke-width="16" opacity=".25"/>`).join("")}<ellipse cx="60" cy="60" rx="34" ry="10" fill="#f4f0ff" ${ks}/><path d="M48 62 V96" stroke="#8ae4ff" stroke-width="5"/><ellipse cx="345" cy="50" rx="30" ry="9" fill="#f4f0ff" ${ks}/><path d="M354 52 V84" stroke="#8ae4ff" stroke-width="5"/>${[90, 130, 270, 310].map(x => `<rect x="${x}" y="120" width="16" height="92" fill="#fffbf0" ${ks}/>`).join("")}<rect x="78" y="108" width="252" height="16" fill="#fffbf0" ${ks}/><path d="M130 108 C130 60 270 60 270 108 Z" fill="#ffc93a" ${ks}/><path d="M60 108 C60 84 100 84 100 108 Z M300 108 C300 84 340 84 340 108 Z" fill="#ffc93a" ${ks}/><circle cx="200" cy="66" r="8" fill="#fff6c8" ${ks}/><path d="M150 150 C120 130 96 140 84 156 C110 150 130 156 150 166 Z M250 150 C280 130 304 140 316 156 C290 150 270 156 250 166 Z" fill="#fff" ${ks}/>` },
  ];
  const baseSvg = (a, w, h, ajuste) => { const id = "bs" + (++_uid); return `<svg width="${w}" height="${h}" viewBox="0 0 400 250" preserveAspectRatio="xMidYMid ${ajuste ? "meet" : "slice"}" style="display:block;border-radius:12px;max-width:100%;background:linear-gradient(${a.ciel[0]},${a.ciel[1]})"><defs>${lin(id, [[0, a.ciel[0]], [1, a.ciel[1]]])}</defs><rect width="400" height="250" fill="url(#${id})"/>
    ${a.d()}<path d="M14 214 C40 252 360 252 386 214" fill="#6a4a2a" ${ks}/><ellipse cx="200" cy="214" rx="188" ry="22" fill="${a.sol}" ${ks}/>${vortexMini(200, 186, 16)}</svg>`; };
  const etoilesRang = (r, s = 18) => Array.from({ length: 3 }, (_, i) => `<svg width="${s}" height="${s}" viewBox="-10 -10 20 20">${etoile5(0, 0, 9, i < r ? "#ffd23c" : "#5a5a6a", 2)}</svg>`).join("");
  SUP.bases = () => {
    const sel = 5, a = APP[sel];
    const vignette = (x, i, t) => `<div style="position:relative;min-width:0;border-radius:14px;padding:${t ? 3 : 5}px;border:3px solid ${i === sel ? "#ffe98a" : "var(--contour)"};background:linear-gradient(#ffd86a,#b86400);${i === sel ? "box-shadow:0 0 0 4px #ffe98a,0 0 20px #ffd23caa" : ""}">
      ${baseSvg(x, t ? 122 : 206, t ? 36 : 132)}
      <div style="padding:${t ? "2px 3px 0" : "4px 4px 0"}"><div class="t" style="font-size:${t ? 12 : 16}px;-webkit-text-stroke-width:3px;${t ? "line-height:1.05;min-height:26px;display:flex;align-items:center" : "white-space:nowrap;overflow:hidden;text-overflow:ellipsis"}">${x.n}</div>
      <div style="display:flex;justify-content:space-between;align-items:center;gap:2px">${x.etat === "equipe" ? `<span class="pastilleS" style="background:#2fbf4a">Équipée</span>` : x.etat === "possede" ? `<span class="pastilleS" style="background:#3aa8f0">Possédée</span>` : `<span class="t" style="font-size:${t ? 12 : 15}px;-webkit-text-stroke-width:3px;white-space:nowrap">${icone("piece", t ? 14 : 18)} ${x.prix}</span>`}${t ? "" : `<span>${etoilesRang(x.rang, 14)}</span>`}</div></div></div>`;
    if (TEL) {
      return `${fondEcran("hud")}${cadre({ matiere: "royal", titre: "Apparences de base", gemme: "#ffd23c", teinte: ["#9ab8ff", "#1f3a8a", "#0a1440"] }, `
        <div style="display:grid;grid-template-columns:272px 252px 1fr;gap:10px;height:100%">
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:6px;align-content:start">${APP.map((x, i) => vignette(x, i, true)).join("")}</div>
          <div style="display:flex;flex-direction:column;gap:4px;min-width:0">
            <div style="border-radius:14px;border:4px solid #ffe98a;overflow:hidden;box-shadow:0 0 18px #ffd23c88">${baseSvg(a, 244, 140)}</div>
            <div style="display:flex;align-items:center;gap:6px">${T(a.n, 17)}<span>${etoilesRang(a.rang, 14)}</span></div>
            <div class="doux" style="font-size:12px">${a.deco.join(" · ")}</div><div class="doux" style="font-size:12px;color:#ffe98a">Effets : ${a.fx.join(" · ")}</div></div>
          <div class="boite" style="display:flex;flex-direction:column;gap:5px;padding:8px">
            <div style="display:flex;align-items:center;gap:4px">${icone("piece", 28)}${T("60 M", 20)}</div>${prov("prix provisoire")}
            <div class="doux" style="font-size:11px">pièces du jeu, aucun Robux · conservée après Rebirth · décor seulement</div>
            <div class="doux" style="font-size:12px;margin-top:auto">tu as 1,84 M</div>${Bt("off", "Pas assez", "")}<div class="doux" style="font-size:11px">si possédée : ${Bt("vert", "Équiper", "min-height:30px;font-size:13px;padding:1px 8px 5px;border-width:3px")}</div></div></div>`)}
      ${piedC("Apparences de base · téléphone · prix en pièces du jeu")}`;
    }
    return `${fondEcran("hud")}${cadre({ matiere: "royal", titre: "Apparences de base", gemme: "#ffd23c", teinte: ["#9ab8ff", "#1f3a8a", "#0a1440"], pad: "44px 22px 18px" }, `
      <div style="display:grid;grid-template-columns:450px 1fr;gap:20px;height:100%">
        <div style="display:flex;flex-direction:column;gap:10px">
          <div style="display:flex;gap:8px">${onglets(["Toutes", "Possédées", "Avancées"], 0, "height:44px;font-size:19px")}</div>
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px">${APP.map((x, i) => vignette(x, i, false)).join("")}</div></div>
        <div style="display:flex;flex-direction:column;gap:12px">
          <div style="position:relative;border-radius:18px;border:5px solid #ffe98a;overflow:hidden;box-shadow:0 0 0 4px var(--contour),0 0 30px #ffd23c88">${baseSvg(a, 958, 360, true)}
            <div style="position:absolute;left:14px;top:12px;display:flex;gap:8px"><span class="pastilleS" style="background:#7a2ad8;font-size:16px">Apparence avancée</span><span class="pastilleS" style="background:#0008;font-size:16px">aperçu de concept</span></div>
            <div style="position:absolute;right:14px;bottom:12px" class="boite">${T("vortex de ton stade : inchangé", 16)}</div></div>
          <div style="display:grid;grid-template-columns:1fr 1fr 330px;gap:14px;flex:1">
            <div class="boite or">${T(a.n, 26)}<div style="margin:2px 0 6px">${etoilesRang(a.rang, 22)} <span class="doux" style="font-size:15px">apparence avancée</span></div>${T("Décorations", 20, "color:#ffe98a")}${a.deco.map(t => `<div class="doux" style="display:flex;gap:8px;align-items:center;font-size:18px;margin-top:4px">${ic("fanion", 24)}${t}</div>`).join("")}</div>
            <div class="boite or">${T("Effets", 20, "color:#ffe98a")}${a.fx.map(t => `<div class="doux" style="display:flex;gap:8px;align-items:center;font-size:18px;margin-top:4px">${icone("eclair", 24)}${t}</div>`).join("")}
              <div class="boite" style="margin-top:8px;background:#2fbf4a33;border-color:#8dff6a66">${T("Conservée après Rebirth", 17, "color:#8dff6a")}<div class="doux" style="font-size:15px">décor seulement : ni production, ni vitesse ; les 21 emplacements ne bougent pas</div></div></div>
            <div class="boite or" style="display:flex;flex-direction:column;gap:8px">
              <div style="display:flex;align-items:center;gap:8px">${icone("piece", 44)}${T("60 000 000", 28)}</div>
              <div>${prov("prix provisoire")}</div><div class="doux" style="font-size:16px">payé en pièces gagnées en jouant ; aucun Robux, achat facultatif</div><div class="doux" style="font-size:15px;opacity:.85">Tu possèdes : 1,84 M pièces</div>
              ${B("off", "Pas encore assez de pièces", "font-size:19px;margin-top:auto")}<div class="doux" style="font-size:14px">« Acheter » s'active à 60 M pièces ; aucune offre en Robux.</div>
              <div class="doux" style="font-size:13px">Possédée ? Le bouton devient ${B("vert", "Équiper", "min-height:34px;font-size:15px;padding:2px 10px 6px;border-width:3px")}</div></div></div></div></div>`)}
    ${piedC("Apparences de base · PC · 6 architectures différentes, prix en pièces du JEU, tous provisoires · achats facultatifs")}`;
  };

  // =================================================================== 10. ARÈNE (future) — Arène des blasons (rouge + or, trophées)
  SUP.arene = () => {
    const equipe = [COLL[0], COLL[2], COLL[5]].map(c => ({ ...c, eq: false, fav: false, prot: false }));
    const adv = [COLL[1], COLL[3], COLL[6]].map(c => ({ ...c, eq: false, fav: false, prot: false }));
    const trophees = [["Écuyer", 1], ["Chevalier", 1], ["Baron", 0], ["Duc", 0], ["Roi-dragon", 0]];
    if (TEL) {
      return `${fondEcran("monture")}${cadre({ matiere: "arene", titre: "Arène des blasons", gemme: "#ff4a3a", teinte: ["#ff8a7a", "#a8141e", "#4a0408"] }, `
        <div style="display:grid;grid-template-columns:160px 1fr 172px;gap:8px;height:100%;padding-top:40px">
          <div class="boite" style="text-align:center;padding:6px">${ic("blason", 84)}${T("Chevalier", 18)}<div class="doux" style="font-size:12px">1 240 points d'honneur</div><div style="display:flex;justify-content:center;gap:2px;margin-top:4px">${trophees.map(([, ok]) => ic("trophee", 28, ok ? "" : "filter:grayscale(1) brightness(.6)")).join("")}</div></div>
          <div><div style="display:flex;justify-content:center;gap:8px;margin-top:14px">${[COLL[0], COLL[5]].map(c => carteX({ ...c, eq: false }, { mini: true })).join("")}<div style="align-self:center">${ic("epees", 44)}</div>${adv.slice(0, 1).map(c => carteX(c, { mini: true, silh: true, bas: "adversaire" })).join("")}</div>
            <div class="doux" style="font-size:12px;text-align:center;margin-top:8px">duel amical de dragons · règles à définir</div></div>
          <div style="display:flex;flex-direction:column;gap:8px;padding-top:14px">${Bt("rouge", ic("epees", 24) + "Défier", "font-size:16px")}${Bt("bleu", "Entraînement", "font-size:15px")}${Bt("violet", "Tournoi", "font-size:16px")}<div class="doux" style="font-size:11px">aucune récompense vendue</div></div></div>`)}
      ${futur()}${piedC("Arène · téléphone · FONCTIONNALITÉ FUTURE, aucune mécanique de combat n'existe")}`;
    }
    return `${fondEcran("monture")}${cadre({ matiere: "arene", titre: "Arène des blasons", gemme: "#ff4a3a", teinte: ["#ff8a7a", "#a8141e", "#4a0408"], futur: true }, `
      <div style="display:grid;grid-template-columns:300px 1fr 300px;gap:20px;height:100%">
        <div style="display:flex;flex-direction:column;gap:12px">
          <div class="boite or" style="text-align:center">${ic("blason", 130)}${T("Chevalier", 32)}<div class="doux">1 240 points d'honneur</div>${barre(62, "margin-top:8px")}<div class="doux petit" style="margin-top:4px">prochain blason : Baron (2 000)</div></div>
          <div class="boite" style="flex:1">${T("Trophées", 21)}<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:10px 4px;margin-top:8px">${trophees.map(([n, ok]) => `<div style="text-align:center">${ic("trophee", 58, ok ? "" : "filter:grayscale(1) brightness(.55)")}<div class="doux" style="font-size:14px;white-space:nowrap">${n}</div></div>`).join("")}</div></div></div>
        <div style="display:flex;flex-direction:column;align-items:center">
          <div style="display:flex;align-items:center;gap:14px;margin-top:6px;width:100%">${T("Ton équipe", 22, "width:120px")}<div style="display:flex;gap:14px;margin-top:24px">${equipe.map(c => carteX(c)).join("")}</div></div>
          <div style="display:flex;align-items:center;gap:14px;width:100%;margin:2px 0 -8px 40px">${ic("epees", 56)}<span class="doux">contre</span></div>
          <div style="display:flex;align-items:center;gap:14px;width:100%">${T("Adversaire", 22, "width:120px")}<div style="display:flex;gap:14px;margin-top:24px">${adv.map(c => carteX(c, { silh: true, bas: "???" })).join("")}</div></div>
          <div class="boite" style="margin-top:14px;width:100%"><div class="doux" style="font-size:15px">Idée de concept : duel amical entre équipes de 3 dragons, résolu par leurs statistiques (puissance, vol). <b>Règles, récompenses et équilibrage restent à définir.</b> Les points d'honneur se gagnent uniquement par les victoires.</div></div>
          <div style="display:flex;gap:16px;margin-top:auto;width:100%">${B("rouge", ic("epees", 36) + "Défier (amical)", "flex:1;min-height:58px;font-size:23px")}${B("bleu", "Entraînement", "flex:1;min-height:58px;font-size:23px")}</div></div>
        <div style="display:flex;flex-direction:column;gap:12px">
          ${[["epees", "Duel amical", "1 contre 1, sans mise"], ["trophee", "Tournoi", "à définir"], ["amis", "Duel entre amis", "invitation"], ["bouclier", "Défense de base", "idée à étudier"], ["calendrier", "Saisons d'arène", "à définir"]].map(([i, n, d], k) => `<div class="boite ${k === 0 ? "or" : ""}" style="display:flex;gap:10px;align-items:center">${ic(i, 48)}<div>${T(n, 19)}<div class="doux petit">${d}</div></div></div>`).join("")}
          <div class="boite" style="margin-top:auto;background:#2fbf4a33;border-color:#8dff6a66"><div class="doux" style="font-size:14px">Aucune récompense d'arène n'est vendue ; aucun objet payant ne donne d'avantage en duel.</div></div></div></div>`)}
    ${futur()}${piedC("Arène · PC · FONCTIONNALITÉ FUTURE : aucune mécanique de combat n'existe dans le jeu")}`;
  };

  // =================================================================== 11. CLASSEMENTS — Tableaux d'honneur (ardoise gravée)
  const JOUEURS = [["Écaille-Rousse", "4,12 Md"], ["Nimbus_Vert", "3,80 Md"], ["TroisCornes", "2,95 Md"], ["Sorbet de Lune", "2,41 Md"], ["Brindille", "1,97 Md"], ["Toi", "1,84 Md"], ["Givrelune", "1,52 Md"], ["Plume-d'Ocre", "1,20 Md"], ["Kaïro", "988 M"], ["Ombelle", "870 M"]];
  SUP.classements = () => {
    const podium = (s) => {
      const bloc = (k, h, c) => `<div style="display:flex;flex-direction:column;align-items:center;width:${150 * s}px">${icone("amis", 64 * s)}<div class="t" style="font-size:${Math.max(13, 18 * s)}px;-webkit-text-stroke-width:3px;white-space:nowrap">${JOUEURS[k][0]}</div><div class="doux" style="font-size:${Math.max(11, 14 * s)}px">${JOUEURS[k][1]}</div>
        <div style="width:100%;height:${h * s}px;margin-top:4px;border-radius:10px 10px 0 0;border:4px solid var(--contour);background:${c};display:grid;place-items:center;box-shadow:inset 0 3px 0 #fff8">${T(k + 1, 38 * s)}</div></div>`;
      return `<div style="display:flex;align-items:flex-end;justify-content:center;gap:${8 * s}px">${bloc(1, 90, "linear-gradient(#ffffff,#9aa6b4)")}${bloc(0, 130, "linear-gradient(#fff3a6,#ffc93a 40%,#c06a08)")}${bloc(2, 64, "linear-gradient(#ffc08a,#a8581e)")}</div>`;
    };
    const liste = (de, a, t) => JOUEURS.slice(de, a).map(([n, v], i) => { const k = de + i, moi = n === "Toi"; return `<div style="display:flex;align-items:center;gap:${t ? 6 : 10}px;padding:${t ? "2px 8px" : "14px 12px"};border-radius:12px;background:${moi ? "linear-gradient(#ffe98a55,#e08a0a55)" : "#0005"};border:${moi ? 3 : 2}px solid ${moi ? "#ffe98a" : "#fff2"}">${T(k + 1, t ? 14 : 20, "width:" + (t ? 22 : 30) + "px")}${icone("amis", t ? 22 : 32)}<span class="t" style="font-size:${t ? 14 : 19}px;-webkit-text-stroke-width:${t ? 3 : 4}px;${moi ? "color:#ffe98a" : ""}">${n}</span>${T(v, t ? 14 : 19, "margin-left:auto")}</div>`; }).join("");
    const cats = ["Richesse", "Récolte", "Collection", "Renaissances"];
    if (TEL) {
      return `${fondEcran("hud")}${cadre({ matiere: "ardoise", titre: "Tableaux d'honneur", gemme: "#ffd23c", teinte: ["#c8d0dc", "#5a6274", "#22262e"] }, `
        <div style="display:flex;gap:6px">${ongletsT(cats)}<span style="margin-left:auto">${seg(["Serveur", "Amis", "Monde"], 0)}</span></div>
        <div style="display:grid;grid-template-columns:330px 1fr;gap:12px;margin-top:6px">
          <div>${podium(0.62)}<div class="doux" style="font-size:12px;text-align:center;margin-top:10px">${icone("bouclier", 18)} aucun classement de dépenses</div></div>
          <div style="display:flex;flex-direction:column;gap:4px">${liste(3, 10, true)}</div></div>`)}
      ${piedC("Classements · téléphone · pseudonymes fictifs")}`;
    }
    return `${fondEcran("hud")}${cadre({ matiere: "ardoise", titre: "Tableaux d'honneur", gemme: "#ffd23c", teinte: ["#c8d0dc", "#5a6274", "#22262e"], pad: "44px 22px 18px" }, `
      <div style="display:flex;gap:10px;align-items:flex-end">${onglets(cats.map((c, i) => [icone(["piece", "orbe", "grimoire", "rebirth"][i], 30) + c][0]))}<span style="margin-left:auto">${seg(["Serveur", "Amis", "Monde"], 0)}</span></div>
      <div style="display:grid;grid-template-columns:560px 1fr 360px;gap:20px;margin-top:16px;height:600px">
        <div class="boite or" style="display:flex;flex-direction:column;gap:14px;justify-content:space-around">${T("Richesse · ce serveur", 24, "text-align:center")}<div style="margin-top:8px">${podium(1.15)}</div>
          <div class="boite" style="display:flex;gap:10px;align-items:center">${ic("trophee", 50)}<div>${T("Ton record", 19)}<div class="doux" style="font-size:15px">meilleure place : 4e · cette semaine : +2 places</div></div></div>
          <div class="doux" style="font-size:14px;text-align:center">Le classement se met à jour toutes les quelques minutes ; il ne donne aucun avantage en jeu.</div></div>
        <div style="display:flex;flex-direction:column;gap:8px">${liste(3, 10, false)}</div>
        <div style="display:flex;flex-direction:column;gap:12px">
          <div class="boite or">${T("Ta place", 22)}<div style="display:flex;align-items:center;gap:10px;margin-top:6px">${ic("podium", 60)}<div>${T("6e sur ce serveur", 24, "color:#ffe98a")}<div class="doux petit">Amis : 2e · Monde : non classé</div></div></div></div>
          <div class="boite">${T("Ce qui compte", 20)}<div class="doux" style="font-size:15px;line-height:1.4">Richesse : pièces gagnées<br>Récolte : orbes vendus<br>Collection : espèces trouvées<br>Renaissances : nombre de Rebirth</div></div>
          <div class="boite">${T("Tes autres places", 20)}${[["orbe", "Récolte", "9e"], ["grimoire", "Collection", "3e"], ["rebirth", "Renaissances", "12e"]].map(([i, n, v]) => `<div style="display:flex;align-items:center;gap:8px;margin-top:6px">${icone(i, 30)}<span class="doux" style="font-size:16px">${n}</span>${T(v, 19, "margin-left:auto")}</div>`).join("")}</div>
          <div class="boite" style="background:#2fbf4a33;border-color:#8dff6a66;display:flex;gap:10px;align-items:center;margin-top:auto">${icone("bouclier", 50)}<div class="doux" style="font-size:15px"><b>Aucun classement de dépenses</b> : les achats ne sont jamais classés ni affichés.</div></div></div></div>`)}
    ${piedC("Classements · PC · pseudonymes fictifs · Monde et Amis : à implémenter (GAME_DESIGN §15)")}`;
  };

  // =================================================================== 12. ÉVÉNEMENTS (futur) — Fêtes du royaume (nuit + lanternes)
  SUP.evenements = () => {
    const taches = [["oeuf", "Voler 10 œufs la nuit", 7, 10, "Fanion « Étoile filante »"], ["sablier", "Faire éclore 5 œufs", 5, 5, "Élixir de récolte"], ["mutation", "Obtenir une mutation", 0, 1, "Selle « Comète » (apparence)"], ["etoile", "Trouver 3 étoiles tombées", 2, 3, "Emblème « Comète » (décor)"]];
    const affiche = (s) => `<div style="position:relative;height:${200 * s}px;border-radius:14px;overflow:hidden;border:3px solid var(--contour);background:radial-gradient(ellipse at 70% 30%,#6a5aff,#1a0e3a 70%)">
      <svg width="100%" height="100%" viewBox="0 0 400 200" preserveAspectRatio="xMidYMid slice" style="position:absolute;inset:0">${[[40, 30, 6], [120, 60, 4], [200, 24, 5], [330, 140, 4], [260, 80, 3], [80, 150, 4]].map(([x, y, r]) => eclat(x, y, r * 2, "#fff")).join("")}
        ${[[90, 40], [200, 90], [300, 30]].map(([x, y]) => `<path d="M${x} ${y} l60 -26" stroke="#fff" stroke-width="3" stroke-linecap="round" opacity=".8"/><circle cx="${x}" cy="${y}" r="5" fill="#ffe98a"/>`).join("")}
        <path d="M0 200 L0 160 C60 140 120 170 200 150 C280 130 340 160 400 140 L400 200 Z" fill="#2a1e46" stroke="${KC}" stroke-width="4"/></svg>
      <div style="position:absolute;right:${12 * s}px;top:${10 * s}px">${ic("lune", 90 * s)}</div></div>`;
    const agenda = [["Nuit des étoiles filantes", "en cours", "#2fbf4a"], ["Marché d'hiver", "décor saisonnier", "#3aa8f0"], ["Fête des moissons", "à venir", "#8a6a4a"], ["Grande migration", "idée", "#8a6a4a"]];
    if (TEL) {
      return `${fondEcran("hud")}${cadre({ matiere: "fete", titre: "Fêtes du royaume", gemme: "#ffb04a", teinte: ["#ffd86a", "#c86a0a", "#4a2000"] }, `
        <div style="display:grid;grid-template-columns:250px 1fr;gap:10px;height:100%;padding-top:40px">
          <div>${affiche(0.6)}<div style="margin-top:4px">${T("Nuit des étoiles filantes", 15)}</div><div class="doux" style="font-size:12px">chance de mutation Astral ×2 la nuit (provisoire) · dates à définir</div><div class="boite" style="margin-top:6px;padding:4px 8px"><div class="doux" style="font-size:11px">Thèmes de fête : décor seulement, mécaniques inchangées.</div></div></div>
          <div style="display:flex;flex-direction:column;gap:5px">${taches.slice(0, 3).map(([i, n, a, b, r]) => `<div class="boite" style="display:flex;align-items:center;gap:6px;padding:4px 8px">${ic(i, 26)}<div style="flex:1"><div style="display:flex;justify-content:space-between"><span class="doux" style="font-size:12px">${n}</span>${T(a + "/" + b, 13)}</div>${barre(a / b * 100, "height:10px;margin-top:2px")}<div class="doux" style="font-size:11px;margin-top:2px">${icone("cadeau", 14)} ${r}</div></div></div>`).join("")}
            <div class="doux" style="font-size:11px;text-align:center">objectifs facultatifs · aucun compte à rebours · rien n'est vendu</div></div></div>`)}
      ${futur()}${piedC("Événements · téléphone · FONCTIONNALITÉ FUTURE")}`;
    }
    return `${fondEcran("hud")}${cadre({ matiere: "fete", titre: "Fêtes du royaume", gemme: "#ffb04a", teinte: ["#ffd86a", "#c86a0a", "#4a2000"], futur: true }, `${lanterne(1426, 40)}
      <div style="display:grid;grid-template-columns:470px 1fr 340px;gap:20px;height:100%">
        <div style="display:flex;flex-direction:column;gap:10px">${affiche(1.5)}
          ${T("Nuit des étoiles filantes", 30)}
          <div class="doux" style="font-size:16px">La nuit, des étoiles tombent sur les biomes : la chance d'obtenir la mutation <b style="color:#d8a8ff">Astral</b> à l'éclosion est doublée.</div>
          <div style="display:flex;gap:8px;flex-wrap:wrap">${prov("valeur provisoire")}<span class="pastilleS" style="background:#3aa8f0">dates à définir</span><span class="pastilleS" style="background:#2fbf4a">aucun compte à rebours</span></div>
          <div class="boite" style="margin-top:auto">${T("Pendant la fête", 19)}<div class="doux" style="font-size:15px;line-height:1.4">• ciel étoilé et étoiles filantes (décor)<br>• musique de fête dans le village<br>• objectifs facultatifs, à faire à ton rythme</div></div></div>
        <div class="boite or" style="display:flex;flex-direction:column;gap:12px">${T("Objectifs de la fête (facultatifs)", 23)}
          ${taches.map(([i, n, a, b, r]) => `<div class="boite" style="display:flex;align-items:center;gap:14px;padding:14px">${ic(i, 66)}<div style="flex:1"><div style="display:flex;justify-content:space-between"><span class="t" style="font-size:19px;-webkit-text-stroke-width:4px">${n}</span>${T(a + " / " + b, 19, a >= b ? "color:#8dff6a" : "")}</div>${barre(a / b * 100, "height:14px;margin:5px 0")}<div class="doux petit">${icone("cadeau", 18)} ${r}</div></div>${a >= b ? B("vert", "Prendre", "font-size:19px;min-height:48px") : ""}</div>`).join("")}
          <div class="doux" style="font-size:14px;margin-top:auto">Les récompenses de fête sont décoratives ou temporaires ; aucune ne se vend.</div></div>
        <div style="display:flex;flex-direction:column;gap:10px">${T("Calendrier du royaume", 22)}
          ${agenda.map(([n, e, c], i) => `<div class="boite" style="display:flex;align-items:center;gap:12px;padding:16px 12px">${ic(i === 0 ? "lune" : "calendrier", 56)}<div>${T(n, 19)}<div><span class="pastilleS" style="background:${c}">${e}</span></div></div></div>`).join("")}
          <div class="boite" style="margin-top:auto;background:#2fbf4a33;border-color:#8dff6a66"><div class="doux" style="font-size:14px">Thèmes saisonniers : décor seulement ; progression, chemins et mécaniques inchangés.</div></div></div></div>`)}
    ${futur()}${piedC("Événements · PC · FONCTIONNALITÉ FUTURE · noms et règles d'événements = exemples")}`;
  };

  // =================================================================== 13. ACTIVITÉS ENTRE AMIS (futur) — Taverne des amis (bois chaud)
  const AMIS = [["Écaille-Rousse", "en ligne · biome 7", 1], ["Givrelune", "en ligne · au village", 1], ["Kaïro", "en ligne · biome 3", 1], ["Ombelle", "hors ligne", 0], ["Plume-d'Ocre", "hors ligne", 0]];
  SUP.amis = () => {
    const ACT = [["oeuf", "Expédition à deux", "Voler un œuf ensemble : chacun garde sa récompense", "2"], ["bases", "Visite de base", "Voir la base d'un ami et laisser un emblème", "2 à 4"], ["monture", "Course de montures", "Parcours amical entre deux biomes", "2 à 4"], ["grimoire", "Défi de collection", "Compléter une page de l'Index à plusieurs", "2 à 4"]];
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "taverne", titre: "Taverne des amis", gemme: "#ffb04a", teinte: ["#ffc08a", "#a8581e", "#4a2008"] }, `
        <div style="display:grid;grid-template-columns:230px 1fr;gap:10px;height:100%;padding-top:40px">
          <div style="display:flex;flex-direction:column;gap:4px">${AMIS.slice(0, 4).map(([n, s, on]) => `<div class="boite" style="display:flex;align-items:center;gap:6px;padding:3px 8px;${on ? "" : "opacity:.65"}">${icone("amis", 26)}<div>${T(n, 13)}<div class="doux" style="font-size:11px">${s}</div></div><span style="margin-left:auto;width:12px;height:12px;border-radius:50%;background:${on ? "#4fd23a" : "#888"};border:2px solid var(--contour)"></span></div>`).join("")}</div>
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px">${ACT.map(([i, n, d, j], k) => `<div class="boite ${k === 0 ? "or" : ""}" style="display:flex;flex-direction:column;gap:3px;padding:6px 8px"><div style="display:flex;align-items:center;gap:6px">${icone(i, 32)}${T(n, 14)}</div><div class="doux" style="font-size:11px">${j} joueurs</div>${Bt(k === 0 ? "vert" : "bleu", "Inviter", "min-height:40px;font-size:15px")}</div>`).join("")}</div></div>`)}
      ${futur()}${piedC("Activités entre amis · téléphone · FONCTIONNALITÉ FUTURE")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "taverne", titre: "Taverne des amis", gemme: "#ffb04a", teinte: ["#ffc08a", "#a8581e", "#4a2008"], futur: true }, `${lanterne(1426, 40)}
      <div style="display:grid;grid-template-columns:380px 1fr 330px;gap:20px;height:100%">
        <div style="display:flex;flex-direction:column;gap:8px">${T("Tes amis (3 en ligne)", 23)}
          ${AMIS.map(([n, s, on], k) => `<div class="boite ${k === 0 ? "or" : ""}" style="display:flex;align-items:center;gap:10px;${on ? "" : "opacity:.65"}">${icone("amis", 44)}<div>${T(n, 19)}<div class="doux petit">${s}</div></div><span style="margin-left:auto;width:16px;height:16px;border-radius:50%;background:${on ? "#4fd23a" : "#888"};border:3px solid var(--contour)"></span></div>`).join("")}
          <div class="boite or" style="margin-top:auto">${T("Invitation reçue", 19)}<div class="doux" style="font-size:15px">Givrelune te propose une visite de base</div><div style="display:flex;gap:8px;margin-top:6px">${B("vert", "Accepter", "flex:1;min-height:42px;font-size:18px;padding:2px 10px 6px")}${B("off", "Plus tard", "flex:1;min-height:42px;font-size:18px;padding:2px 10px 6px")}</div></div>
          ${B("bleu", icone("amis", 34) + "Inviter un ami", "font-size:21px")}</div>
        <div style="display:grid;grid-template-columns:1fr 1fr;grid-template-rows:1fr 1fr;gap:16px">
          ${ACT.map(([i, n, d, j], k) => `<div class="boite bois" style="display:flex;flex-direction:column;gap:8px;padding:14px;min-height:250px"><div style="display:flex;align-items:center;gap:10px">${icone(i, 84)}<div>${T(n, 23)}<div><span class="pastilleS" style="background:#3a2210">${j} joueurs</span></div></div></div>
            <div class="doux" style="font-size:18px">${d}</div><div class="doux" style="font-size:16px;opacity:.85">✔ ${["la récompense de chacun reste à lui", "l'ami visiteur ne peut rien prendre", "aucun pari, aucune mise", "chacun garde ses propres dragons"][k]}</div>${B(k === 0 ? "vert" : "bleu", k === 0 ? "Inviter Écaille-Rousse" : "Choisir un ami", "margin-top:auto;font-size:20px")}</div>`).join("")}</div>
        <div style="display:flex;flex-direction:column;gap:12px">
          <div class="boite or">${T("Emblèmes reçus", 21)}<div style="display:flex;gap:8px;margin-top:6px">${["fanion", "blason", "trophee", "lune"].map(i => `<div style="width:62px;height:62px;border-radius:12px;background:#0006;border:2px solid #fff2;display:grid;place-items:center">${ic(i, 48)}</div>`).join("")}</div><div class="doux petit" style="margin-top:6px">décoratifs, laissés lors des visites</div></div>
          <div class="boite"><div class="doux" style="font-size:15px">Les activités se lancent seulement entre amis qui acceptent l'invitation ; chacun peut quitter à tout moment.</div></div>
          <div class="boite" style="margin-top:auto;background:#ff4a3a33;border-color:#ff8a6a66"><div class="doux" style="font-size:15px">Proposition de sécurité : <b>aucun échange</b> d'objets, de dragons ou de pièces entre joueurs (à valider).</div></div></div></div>`)}
    ${futur()}${piedC("Activités entre amis · PC · FONCTIONNALITÉ FUTURE · pseudonymes fictifs")}`;
  };

  // =================================================================== 14. PASS DE SAISON (futur) — route de parchemin
  SUP.pass = () => {
    const PAL = [["piece", "5 000 pièces", "potion", "Élixir ×2"], ["potion", "Élixir de récolte", "fanion", "Fanion des cimes"], ["oeuf", "Œuf Rare", "selleCimes", "Selle des cimes"], ["fanion", "Fanion S1", "citadelle", "Décor de base"], ["mutation", "Fiole Or", "blason", "Cadre portrait"], ["piece", "25 000 pièces", "lune", "Halo de monture"], ["cadeau", "Coffret", "trophee", "Titre Cimier"], ["etoile", "Emblème", "couronne", "Couronne"]];
    const case_ = (i, txt, ok, t, royal) => `<div style="position:relative;text-align:center;padding:${t ? "4px 2px" : "14px 6px"};border-radius:14px;border:3px solid var(--contour);background:${royal ? "linear-gradient(#e2b4ff,#a456f0)" : "linear-gradient(#fff6dc,#e8c88a)"};${ok ? "" : "filter:saturate(.55)"};box-shadow:0 4px 0 #5a3a12">${ic(i, t ? 40 : 84)}<div class="sombre" style="font-size:${t ? 11 : 15}px;line-height:1.1;white-space:nowrap;${royal ? "color:#2a0a4a" : ""}">${txt}</div>${ok ? `<div style="position:absolute;right:-8px;top:-8px">${ic("etoile", t ? 22 : 30)}</div>` : ""}</div>`;
    const n = TEL ? 6 : 8, fait = 3;
    const route = (t) => `<div style="display:grid;grid-template-columns:${t ? "92px" : "150px"} repeat(${n},1fr);gap:${t ? 6 : 10}px;align-items:center">
      <div>${T("Voie gratuite", t ? 13 : 19)}<div class="sombre" style="font-size:${t ? 11 : 14}px;font-weight:800">pour tous</div></div>${PAL.slice(0, n).map(([a, b], k) => case_(a, b, k < fait, t, false)).join("")}
      <div></div>${PAL.slice(0, n).map((_, k) => `<div style="display:flex;align-items:center;gap:4px"><div style="flex:1;height:${t ? 8 : 12}px;border-radius:6px;border:2px solid var(--contour);background:${k < fait ? "linear-gradient(#b4ff7a,#3ab02a)" : "#c9a05a"}"></div><span style="width:${t ? 24 : 34}px;height:${t ? 24 : 34}px;border-radius:50%;display:grid;place-items:center;border:3px solid var(--contour);background:${k < fait ? "linear-gradient(#ffe98a,#e08a0a)" : "#d8c8a8"}"><span class="t" style="font-size:${t ? 12 : 16}px;-webkit-text-stroke-width:3px">${k + 1}</span></span><div style="flex:1;height:${t ? 8 : 12}px;border-radius:6px;border:2px solid var(--contour);background:${k < fait - 1 ? "linear-gradient(#b4ff7a,#3ab02a)" : "#c9a05a"}"></div></div>`).join("")}
      <div>${T("Voie royale", t ? 13 : 19, "color:#e2b4ff")}<div class="sombre" style="font-size:${t ? 11 : 14}px;font-weight:800">facultative</div></div>${PAL.slice(0, n).map(([, , c, d], k) => case_(c, d, false, t, true)).join("")}</div>`;
    if (TEL) {
      return `${fondEcran("hud")}${cadre({ matiere: "saison", titre: "Pass de saison", gemme: "#b07aff", teinte: ["#e2b4ff", "#7a2ad8", "#2a0a5a"] }, `
        <div style="display:flex;align-items:center;gap:8px;padding:34px 4px 4px">${T("Saison 1 · Les Cimes gelées", 16)}<span class="sombre" style="font-size:12px">dates à définir</span><span style="margin-left:auto" class="sombre">${icone("etoile", 20)} <b style="font-size:13px">palier 3 · 140 / 300 pts</b></span></div>
        ${route(true)}
        <div style="display:flex;align-items:center;gap:8px;margin-top:8px"><span class="sombre" style="font-size:12px;font-weight:800">Points gagnés en jouant · décor ou temporaire · Voie royale : R$ — prix provisoire</span>${Bt("violet", "Détails", "margin-left:auto;min-height:34px;font-size:15px;margin-bottom:6px")}</div>`)}
      ${futur()}${piedC("Pass de saison · téléphone · FONCTIONNALITÉ FUTURE")}`;
    }
    return `${fondEcran("hud")}${cadre({ matiere: "saison", titre: "Pass de saison", gemme: "#b07aff", teinte: ["#e2b4ff", "#7a2ad8", "#2a0a5a"], pad: "60px 26px 18px" }, `
      <div style="display:flex;align-items:center;gap:16px;margin-bottom:16px">${ic("calendrier", 70)}<div>${T("Saison 1 · « Les Cimes gelées »", 34)}<div class="sombre" style="font-size:16px">dates à définir · thème décoratif</div></div>
        <div style="margin-left:auto;width:420px" class="boite clair"><div style="display:flex;justify-content:space-between"><span class="sombre">Palier 3 → 4</span><span class="sombre">140 / 300 points</span></div>${barre(47, "margin-top:6px")}</div></div>
      ${route(false)}
      <div style="display:grid;grid-template-columns:1fr 1fr 420px;gap:16px;margin-top:24px;min-height:190px">
        <div class="boite clair"><div class="t" style="font-size:21px">Gagner des points</div><div class="sombre" style="font-size:16px;line-height:1.4;font-weight:700">Voler des œufs, faire éclore, vendre des orbes, objectifs du jour. Aucun point ne s'achète.</div><div style="display:flex;gap:18px;margin-top:8px">${["oeuf", "incubateur", "orbe", "etoile"].map(i => icone(i, 46)).join("")}</div></div>
        <div class="boite clair"><div class="t" style="font-size:21px">Ce que contient le pass</div><div class="sombre" style="font-size:16px;line-height:1.4;font-weight:700">Apparences, fanions, emblèmes et élixirs temporaires. Aucun avantage permanent de production.</div><div style="display:flex;gap:18px;margin-top:8px">${["fanion", "blason", "potion", "monture"].map(i => ic(i, 46)).join("")}</div></div>
        <div class="boite clair" style="display:flex;flex-direction:column;gap:6px"><div style="display:flex;align-items:center;gap:8px"><span class="t" style="font-size:22px;color:#e2b4ff">Voie royale</span><span class="t" style="font-size:24px;color:#8dff6a">R$ —</span>${prov("prix provisoire")}</div>
          <div class="sombre" style="font-size:14px">Facultative. La voie gratuite donne une récompense à chaque palier.</div>${B("violet", "Voir le détail", "font-size:20px")}</div></div>`)}
    ${futur("top:96px;left:1180px")}${piedC("Pass de saison · PC · FONCTIONNALITÉ FUTURE · aucun prix fixé, aucun compte à rebours")}`;
  };

  // =================================================================== 15. SECRETS (futur) — Carnet des secrets (encre et runes)
  const SECR = [["La cloche engloutie", "Marais", 1, "fanion"], ["Le nid vide", "Forêt", 1, "oeuf"], ["L'œil du désert", "Désert", 1, "loupe"], ["La flamme bleue", "Volcan", 0, "Là où la lave chante la nuit…"], ["Le givre qui parle", "Glaces", 0, "Écoute le vent derrière la cascade gelée."], ["L'éclair figé", "Foudre", 0, "Un rocher ne craint pas l'orage."], ["La géode cachée", "Cristaux", 0, "?"], ["Le nuage immobile", "Céleste", 0, "?"], ["La racine noire", "Corrompu", 0, "?"], ["L'étoile éteinte", "Néant", 0, "?"], ["Le premier œuf", "Primordial", 0, "?"], ["Le treizième vortex", "???", 0, "?"]];
  SUP.secrets = () => {
    const tuile = ([n, b, ok, x], t, sel) => `<div style="position:relative;border-radius:14px;padding:${t ? "4px" : "8px"};text-align:center;border:3px solid ${sel ? "#3affe8" : ok ? "#ffe98a99" : "#fff2"};background:${ok ? "radial-gradient(#3affe833,#0000 70%),#0008" : "#0006"};${sel ? "box-shadow:0 0 18px #3affe888" : ""}">
      <div style="height:${t ? 56 : 110}px;display:grid;place-items:center">${ok ? ic(x, t ? 50 : 100) : `<span class="t" style="font-size:${t ? 40 : 76}px;color:#3a4a5a">?</span>`}</div>
      ${t && ok ? `<div class="t" style="font-size:12px;-webkit-text-stroke-width:3px;color:#8affe8">✔ trouvé</div>` : `<div class="t" style="font-size:${t ? 11 : 18}px;-webkit-text-stroke-width:3px;white-space:nowrap;${ok ? "" : "color:#8aa0b4"}">${ok ? n : "???"}</div>`}<div class="doux" style="font-size:${t ? 11 : 15}px">${b}</div></div>`;
    if (TEL) {
      return `${fondEcran("base")}${cadre({ matiere: "secrets", titre: "Carnet des secrets", gemme: "#3affe8", teinte: ["#8affe8", "#1a6a7a", "#08242a"] }, `
        <div style="display:grid;grid-template-columns:minmax(0,1fr) 250px;gap:10px;height:100%;padding-top:40px">
          <div style="display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:6px;align-content:start">${SECR.map((s, i) => tuile(s, true, i === 3)).join("")}</div>
          <div class="boite" style="display:flex;flex-direction:column;gap:5px;padding:8px">${T("Secret n° 4 · Volcan", 15)}<div class="doux" style="font-size:12px">Indice 1 / 3 :</div><div class="t" style="font-size:14px;-webkit-text-stroke-width:3px;color:#8affe8">« Là où la lave chante… »</div>
            <div class="doux" style="font-size:12px">Récompense : emblème (décor)</div><div class="doux" style="font-size:11px">indices gratuits · aucun secret ne se vend</div>
            ${Bt("bleu", "Indice suivant", "margin-top:auto;font-size:15px")}</div></div>`)}
      ${futur()}${piedC("Secrets · téléphone · FONCTIONNALITÉ FUTURE")}`;
    }
    return `${fondEcran("base")}${cadre({ matiere: "secrets", titre: "Carnet des secrets", gemme: "#3affe8", teinte: ["#8affe8", "#1a6a7a", "#08242a"], futur: true }, `
      <div style="display:grid;grid-template-columns:1fr 440px;gap:22px;height:100%">
        <div style="display:flex;flex-direction:column">
          <div style="display:flex;align-items:baseline;gap:12px">${T("3 / 12 secrets trouvés", 26)}<span class="doux">un secret par biome, plus un dernier…</span></div>
          <div style="display:grid;grid-template-columns:repeat(4,1fr);grid-auto-rows:1fr;flex:1;gap:16px;margin-top:16px">${SECR.map((s, i) => tuile(s, false, i === 3)).join("")}</div></div>
        <div class="boite" style="display:flex;flex-direction:column;gap:10px;border-color:#3affe866">
          <div style="display:flex;align-items:center;gap:10px">${ic("loupe", 60)}<div>${T("Secret n° 4", 26)}<div class="doux">biome · Volcan</div></div></div>
          ${page(`<div style="padding:12px 16px"><div class="sombre" style="font-size:15px;opacity:.8">Indice 1 / 3</div><div class="t t-or" style="font-size:22px">« Là où la lave chante la nuit… »</div><div class="sombre" style="font-size:14px;margin-top:6px;opacity:.7">Indices 2 et 3 : encore cachés</div></div>`)}
          <div class="boite or" style="display:flex;align-items:center;gap:10px">${ic("coffre", 56)}<div>${T("Récompense", 19)}<div class="doux petit">emblème « Chercheur de flammes » (décor)</div></div></div>
          <div class="boite">${T("Indices suivants", 19)}${[["Indice 2", "se révèle en explorant le Volcan"], ["Indice 3", "se révèle après l'indice 2"]].map(([a, b]) => `<div style="display:flex;align-items:center;gap:8px;margin-top:6px">${icone("cadenas", 28)}<span class="t" style="font-size:16px;-webkit-text-stroke-width:3px">${a}</span><span class="doux" style="font-size:15px">${b}</span></div>`).join("")}</div>
          ${B("bleu", ic("loupe", 34) + "Révéler l'indice suivant", "margin-top:auto;font-size:21px")}
          <div class="doux" style="font-size:14px">Les indices sont gratuits. Aucun secret n'est vendu ni révélé contre de l'argent.</div></div></div>`)}
    ${futur()}${piedC("Secrets · PC · FONCTIONNALITÉ FUTURE · secrets et indices = exemples originaux")}`;
  };

  // =================================================================== 16. PARAMÈTRES — Réglages (acier bleuté + laiton)
  SUP.parametres = () => {
    const curseur = (i, n, v, t) => `<div style="display:grid;grid-template-columns:${t ? "30px 92px 1fr 46px" : "56px 150px 1fr 70px 76px"};align-items:center;gap:${t ? 8 : 14}px;padding:${t ? "3px 8px" : "8px 12px"};border-radius:14px;background:#0006;border:2px solid #fff2">
      ${ic(i, t ? 30 : 52)}${T(n, t ? 14 : 21)}<div class="curseur" style="${t ? "height:18px" : ""}"><i style="width:${v}%"></i><b style="left:${v}%;${t ? "width:28px;height:28px;margin-left:-14px" : ""}"></b></div>${T(v + " %", t ? 14 : 21)}${t ? "" : `<span class="interr on"></span>`}</div>`;
    const bascule = (i, n, d, on, t) => `<div style="display:flex;align-items:center;gap:${t ? 6 : 12}px;padding:${t ? "3px 8px" : "8px 12px"};border-radius:14px;background:#0006;border:2px solid ${n.startsWith("Cinématique") || n.startsWith("Réduire") ? "#ffe98a88" : "#fff2"}">
      ${ic(i, t ? 28 : 48)}<div style="flex:1">${T(n, t ? 14 : 20)}${d ? `<div class="doux" style="font-size:${t ? 11 : 14}px">${d}</div>` : ""}</div><span class="interr ${on ? "on" : ""}" style="${t ? "transform:scale(.85)" : ""}"></span></div>`;
    if (TEL) {
      return `${fondEcran("hud")}${cadre({ matiere: "laiton", titre: "Réglages", gemme: "#ffd23c", teinte: ["#c8d0dc", "#4a5468", "#1a1e28"] }, `
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;height:100%">
          <div style="display:flex;flex-direction:column;gap:6px">${T("Son", 16)}${curseur("note", "Musique", 70, 1)}${curseur("cor", "Effets", 85, 1)}${curseur("clochette", "Interface", 50, 1)}
            <div style="display:flex;align-items:center;gap:6px;margin-top:2px">${T("Assistance", 14)}${seg(["Débutant", "Autonome", "Expert"], 1)}</div>${bascule("bulle", "Conseils contextuels", "", true, 1)}</div>
          <div style="display:flex;flex-direction:column;gap:6px">${T("Confort", 16)}${bascule("escargot", "Réduire les animations", "", true, 1)}${bascule("vortex", "Cinématique de Rebirth", "", false, 1)}${bascule("monture", "Secousses de caméra", "", false, 1)}
            <div style="display:flex;align-items:center;gap:6px">${T("Particules", 14)}${seg(["Toutes", "Réduites", "Min."], 1)}</div><div style="display:flex;align-items:center;gap:6px">${T("Taille", 14)}${seg(["90 %", "100 %", "115 %"], 1)}</div></div></div>`)}
      ${piedC("Réglages · téléphone · enregistrés automatiquement")}`;
    }
    return `${fondEcran("hud")}${cadre({ matiere: "laiton", titre: "Réglages", bw: 420, gemme: "#ffd23c", teinte: ["#c8d0dc", "#4a5468", "#1a1e28"], pad: "44px 22px 18px" }, `
      <div style="display:grid;grid-template-columns:230px 1fr 1fr;gap:20px;height:100%">
        <div style="display:flex;flex-direction:column;gap:10px">${["Son", "Confort", "Affichage", "Assistance", "Commandes"].map((o, i) => `<span class="onglet ${i < 2 ? "actif" : ""}" style="border-radius:14px;justify-content:flex-start;height:56px">${ic(["note", "escargot", "reglages", "bulle", "monture"][i], 36)}${o}</span>`).join("")}
          <div class="boite" style="margin-top:14px">${T("Langue", 19)}<div style="margin-top:6px">${seg(["Français", "English"], 0)}</div></div>
          <div class="boite" style="margin-top:auto"><div class="doux" style="font-size:14px">Les réglages s'enregistrent tout seuls et suivent ton compte.</div></div></div>
        <div style="display:flex;flex-direction:column;gap:12px">${T("Son : trois réglages séparés", 24)}
          ${curseur("note", "Musique", 70)}${curseur("cor", "Effets", 85)}${curseur("clochette", "Interface", 50)}
          <div class="boite"><div class="doux" style="font-size:15px">Musique = ambiances des biomes · Effets = monde, dragons, gardiens · Interface = boutons et menus. L'interrupteur coupe sans perdre le niveau.</div></div>
          ${T("Assistance", 24)}<div style="display:flex;align-items:center;gap:12px">${seg(["Débutant", "Autonome", "Expert"], 1)}</div>
          ${bascule("sauvage", "Chemin lumineux", "seulement quand tu le demandes", false)}
          ${bascule("bulle", "Conseils contextuels", "un seul à la fois, jamais pendant une poursuite", true)}
          ${bascule("loupe", "Texte agrandi", "pour les petits écrans", false)}</div>
        <div style="display:flex;flex-direction:column;gap:12px">${T("Confort et accessibilité", 24)}
          ${bascule("escargot", "Réduire les animations", "remplace les mouvements par de simples fondus", true)}
          ${bascule("vortex", "Cinématique de Rebirth", "désactivée : le vortex change directement", false)}
          ${bascule("monture", "Secousses de caméra", "pendant les poursuites", false)}
          ${bascule("eclair", "Éclairs et flashs", "atténués", true)}
          <div style="display:flex;align-items:center;gap:12px;padding:8px 12px;border-radius:14px;background:#0006;border:2px solid #fff2">${icone("etoile", 48)}${T("Particules", 20)}<span style="margin-left:auto">${seg(["Toutes", "Réduites", "Minimales"], 1)}</span></div>
          <div style="display:flex;align-items:center;gap:12px;padding:8px 12px;border-radius:14px;background:#0006;border:2px solid #fff2">${icone("loupe" in ICS ? "reglages" : "reglages", 48)}${T("Taille de l'interface", 20)}<span style="margin-left:auto">${seg(["90 %", "100 %", "115 %"], 1)}</span></div>
          ${bascule("loupe", "Raretés lisibles sans couleur", "ajoute le nom ou un symbole sur chaque cadre", true)}
          ${B("bleu", "Réglages par défaut", "margin-top:auto;font-size:20px")}</div></div>`)}
    ${piedC("Réglages · PC · Musique / Effets / Interface séparés, Réduire les animations, cinématique de Rebirth désactivable")}`;
  };

  // =================================================================== 17. ASSISTANCE CONTEXTUELLE — conseil sur le HUD
  SUP.assistance = () => {
    const bulle = (s) => `<div style="position:relative;width:${560 * s}px;padding:${16 * s}px ${18 * s}px ${14 * s}px;border-radius:${22 * s}px;border:4px solid var(--contour);background:linear-gradient(#fff8e4,#ecd29c);box-shadow:inset 0 0 0 3px #c9a05a,0 8px 0 #5a3a12,0 12px 22px #0009;color:var(--texte-sombre)">
      <div style="position:absolute;left:50%;bottom:-26px;transform:translateX(-50%);width:0;height:0;border-left:22px solid transparent;border-right:22px solid transparent;border-top:26px solid var(--contour)"></div>
      <div style="position:absolute;left:50%;bottom:-19px;transform:translateX(-50%);width:0;height:0;border-left:17px solid transparent;border-right:17px solid transparent;border-top:20px solid #ecd29c"></div>
      <div style="display:flex;gap:${12 * s}px;align-items:center">${ic("bulle", 64 * s)}<div><div class="t t-or" style="font-size:${Math.round(25 * s)}px">Rapporte l'œuf à ta base</div><div class="sombre" style="font-size:${Math.max(13, Math.round(16 * s))}px">Le gardien abandonne à l'entrée du village. Pose l'œuf dans une couveuse.</div></div></div>
      <div style="display:flex;align-items:center;justify-content:center;gap:${8 * s}px;margin:${8 * s}px 0;padding:${6 * s}px;border-radius:12px;background:#c9a05a44">${icone("oeuf", 46 * s)}<span class="t t-or" style="font-size:${22 * s}px">➜</span>${icone("bases", 46 * s)}<span class="t t-or" style="font-size:${22 * s}px">➜</span>${icone("incubateur", 46 * s)}</div>
      <div style="display:flex;gap:${10 * s}px">${B("vert", "Compris", `flex:1;min-height:${48 * s}px;font-size:${Math.round(21 * s)}px;padding:4px 10px 8px`)}${B("bleu", ic("sauvage", 28 * s) + "Montrer le chemin", `flex:1.4;min-height:${48 * s}px;font-size:${Math.round(19 * s)}px;padding:4px 10px 8px`)}</div>
      <div class="sombre" style="text-align:center;font-size:${Math.max(12, Math.round(14 * s))}px;margin-top:${16 * s}px;opacity:.75">Ne plus montrer ce type de conseil · niveau : Autonome</div></div>`;
    const chemin = (w, h, pts) => `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" style="position:absolute;left:0;top:0;pointer-events:none"><path d="${pts}" fill="none" stroke="#ffe98a" stroke-width="16" stroke-linecap="round" opacity=".25"/><path d="${pts}" fill="none" stroke="#fff6c8" stroke-width="6" stroke-linecap="round" stroke-dasharray="2 18"/></svg>`;
    if (TEL) {
      return `<div class="fond" style="background-image:url(${FOND("hud")})"></div><div class="voile2"></div>
      ${chemin(844, 390, "M422 370 C440 330 520 320 560 280 C600 240 660 236 700 220")}
      <div style="position:absolute;left:28px;top:10px;display:flex;gap:22px;transform:scale(.72);transform-origin:0 0"><div class="plaque">${icone("piece", 64)}1,84 M</div><div class="plaque">${icone("orbe", 60)}+12,4 k/s</div></div>
      <div style="position:absolute;right:12px;top:8px">${icone("reglages", 46)}</div>
      <div style="position:absolute;left:180px;top:62px">${bulle(0.86)}</div>
      <div style="position:absolute;left:24px;bottom:24px;width:112px;height:112px;border-radius:50%;border:4px dashed #fff6;display:grid;place-items:center" class="doux"><span style="font-size:12px;text-align:center">zone du<br>joystick</span></div>
      <div style="position:absolute;right:24px;bottom:24px;width:96px;height:96px;border-radius:50%;border:4px solid #fff8;background:#0005;display:grid;place-items:center" class="t">Saut</div>
      ${piedC("Assistance · téléphone · bulle agrandie, loin des zones du joystick et du saut")}`;
    }
    return `<div class="fond" style="background-image:url(${FOND("hud")})"></div><div class="voile2"></div>
    ${chemin(1600, 900, "M800 860 C820 780 960 760 1040 700 C1120 640 1240 640 1320 600")}
    <div style="position:absolute;left:34px;top:18px;display:flex;gap:30px"><div class="plaque">${icone("piece", 66)}1,84 M</div><div class="plaque">${icone("orbe", 62)}+12,4 k/s</div></div>
    <div style="position:absolute;right:20px;top:18px;display:flex;gap:30px;align-items:center"><div class="plaque">${icone("jour", 62)}Jour · 4:12</div>${icone("reglages", 58)}</div>
    <div style="position:absolute;left:50%;top:330px;transform:translateX(-50%)">${bulle(1)}</div>
    <div style="position:absolute;left:1306px;top:560px;text-align:center"><div class="t t-or" style="font-size:20px">chemin lumineux</div><div class="doux" style="font-size:15px;background:#0008;padding:2px 8px;border-radius:8px">seulement si demandé</div></div>
    <div style="position:absolute;left:36px;top:110px;width:360px" class="boite clair">
      <div style="display:flex;align-items:center;gap:8px">${icone("grimoire", 46)}<span class="t" style="font-size:24px">Comment ça marche</span></div>
      <div class="sombre" style="font-size:15px;line-height:1.45;margin-top:6px">• Un seul conseil à la fois, court et illustré<br>• Validé tout seul quand l'action est faite<br>• Ignorer ou désactiver à tout moment<br>• Disparaît pendant une poursuite ou un vol<br>• Aucune caméra imposée, aucun blocage<br>• Tous les conseils restent dans le Grimoire<br>• Niveaux : Débutant · Autonome · Expert</div></div>
    <div style="position:absolute;left:50%;bottom:40px;transform:translateX(-50%)"><div class="plaque" style="padding-left:66px">${icone("sac", 70)}Sac 10 / 15</div></div>
    <div style="position:absolute;right:24px;bottom:44px">${ecusson("monture", "Monture", "#e8b070", "#7a3a12", { taille: 110 })}</div>
    ${piedC("Assistance contextuelle · PC · conseil affiché sur le HUD réel (fond = rendu du jeu)")}`;
  };

  window.ECRANS_SUP = SUP;
  if (SUP[ECRAN]) document.head.insertAdjacentHTML("beforeend", `<style>${CSS}${cssCarteFuture}</style>`);
})();
