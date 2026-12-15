// Royaume draconique — icônes ORIGINALES dessinées en SVG (aucune image externe, aucun élément recopié).
// Style commun : contour brun foncé épais, volumes en dégradés, reflet blanc en haut à gauche, ombre portée (CSS).
// icone(nom, taille) renvoie un <svg> autonome (identifiants de dégradés uniques).
const CONTOUR = "#2a1406";
const S = `stroke='${CONTOUR}' stroke-width='6' stroke-linejoin='round' stroke-linecap='round' paint-order='stroke'`;
const S4 = `stroke='${CONTOUR}' stroke-width='4' stroke-linejoin='round' stroke-linecap='round' paint-order='stroke'`;
const lin = (id, stops, x1 = 0, y1 = 0, x2 = 0, y2 = 1) =>
  `<linearGradient id='${id}' x1='${x1}' y1='${y1}' x2='${x2}' y2='${y2}'>${stops.map(([o, c, a]) => `<stop offset='${o}' stop-color='${c}'${a != null ? ` stop-opacity='${a}'` : ""}/>`).join("")}</linearGradient>`;
const rad = (id, stops, cx = 0.38, cy = 0.32, r = 0.75) =>
  `<radialGradient id='${id}' cx='${cx}' cy='${cy}' r='${r}'>${stops.map(([o, c, a]) => `<stop offset='${o}' stop-color='${c}'${a != null ? ` stop-opacity='${a}'` : ""}/>`).join("")}</radialGradient>`;
const reflet = (x, y, rx, ry, rot = -35, o = 0.55) => `<ellipse cx='${x}' cy='${y}' rx='${rx}' ry='${ry}' fill='#fff' opacity='${o}' transform='rotate(${rot} ${x} ${y})'/>`;
const eclat = (x, y, s, c = "#fff") => `<path d='M${x} ${y - s} Q${x + s * 0.18} ${y - s * 0.18} ${x + s} ${y} Q${x + s * 0.18} ${y + s * 0.18} ${x} ${y + s} Q${x - s * 0.18} ${y + s * 0.18} ${x - s} ${y} Q${x - s * 0.18} ${y - s * 0.18} ${x} ${y - s}Z' fill='${c}'/>`;
const OR = [[0, "#fff3a6"], [0.45, "#ffc93a"], [1, "#c06a08"]];
const ORF = [[0, "#ffe07a"], [1, "#b05e00"]];

const IC = {
  piece: p => `<defs>${lin(p + "r", ORF)}${rad(p + "c", OR)}</defs>
    <circle cx='64' cy='66' r='50' fill='url(#${p}r)' ${S}/>
    <circle cx='64' cy='66' r='38' fill='url(#${p}c)' stroke='#9a5200' stroke-width='3'/>
    <path d='M38 66 C48 50 80 50 90 66 C80 82 48 82 38 66 Z' fill='#e0920c' stroke='#8a4600' stroke-width='3.5' stroke-linejoin='round'/>
    <ellipse cx='64' cy='66' rx='4.5' ry='12' fill='#6a3000'/><path d='M44 52 L38 44 M84 52 L90 44' stroke='#8a4600' stroke-width='4' stroke-linecap='round'/>${reflet(44, 42, 15, 7)}${eclat(104, 24, 9)}`,
  orbe: p => `<defs>${rad(p + "o", [[0, "#f2ffff"], [0.3, "#7af3ff"], [0.75, "#1d93e0"], [1, "#0a4a96"]])}</defs>
    <circle cx='64' cy='66' r='46' fill='url(#${p}o)' ${S}/>
    <path d='M32 72 C38 42 82 36 90 58 C96 74 76 86 62 76 C54 70 58 60 66 62' fill='none' stroke='#fff' stroke-width='5' stroke-linecap='round' opacity='.65'/>
    ${reflet(48, 44, 14, 8)}${eclat(102, 26, 10)}${eclat(24, 102, 6)}`,
  oeuf: p => `<defs>${lin(p + "e", [[0, "#c9a2ff"], [0.55, "#7a4ce0"], [1, "#2f8fb0"]], 0, 0, 1, 1)}</defs>
    <path d='M64 10 C92 10 108 56 108 80 C108 104 88 118 64 118 C40 118 20 104 20 80 C20 56 36 10 64 10 Z' fill='url(#${p}e)' ${S}/>
    <ellipse cx='46' cy='92' rx='7' ry='5' fill='#ffffff' opacity='.35'/><ellipse cx='84' cy='52' rx='8' ry='6' fill='#2a1260' opacity='.35'/><ellipse cx='74' cy='98' rx='5' ry='4' fill='#2a1260' opacity='.35'/>
    <path d='M26 74 L40 68 L48 78 L60 66 L72 78 L84 68 L102 76' fill='none' stroke='#2a1406' stroke-width='8' stroke-linejoin='round'/>
    <path d='M26 74 L40 68 L48 78 L60 66 L72 78 L84 68 L102 76' fill='none' stroke='#ffd84a' stroke-width='4' stroke-linejoin='round'/>
    ${reflet(46, 34, 12, 7, -50)}`,
  dragon: p => `<defs>${lin(p + "t", [[0, "#ff8a4a"], [1, "#b81c18"]])}${lin(p + "c", [[0, "#fff4d0"], [1, "#d9a35a"]])}${lin(p + "m", [[0, "#ffc06a"], [1, "#ff7a2a"]])}</defs>
    <path d='M48 40 C40 22 28 12 12 10 C22 22 28 34 34 46 Z' fill='url(#${p}c)' ${S4}/>
    <path d='M64 36 C62 20 56 10 46 4 C50 16 50 28 50 38 Z' fill='url(#${p}c)' ${S4}/>
    <path d='M26 60 L8 56 L22 72 L6 78 L26 84 Z' fill='#d9481e' ${S4}/>
    <path d='M22 80 C20 56 36 38 60 36 C80 34 96 42 106 52 C114 58 116 68 110 74 C104 80 94 78 88 78 C80 88 68 96 52 96 C36 96 24 92 22 80 Z' fill='url(#${p}t)' ${S}/>
    <path d='M58 82 C72 84 88 80 104 72 C100 84 86 90 72 92 C64 92 58 88 58 82 Z' fill='url(#${p}m)'/>
    <path d='M62 82 C76 84 92 80 108 72' fill='none' stroke='${CONTOUR}' stroke-width='4' stroke-linecap='round'/>
    <path d='M84 81 L87 88 L90 80 Z M95 77 L97 83 L100 76 Z' fill='#fff'/>
    <path d='M58 44 C66 38 78 40 84 46' fill='none' stroke='#7a1010' stroke-width='5' stroke-linecap='round'/>
    <ellipse cx='70' cy='56' rx='10' ry='9' fill='#fff' ${S4}/><ellipse cx='72' cy='56' rx='6' ry='7' fill='#ffd23c'/><ellipse cx='72' cy='56' rx='2.2' ry='6' fill='#1a0a00'/>
    <ellipse cx='104' cy='58' rx='3' ry='2' fill='#5a0c0c'/>
    ${reflet(46, 52, 12, 6, -25, 0.45)}`,
  lezard: p => `<defs>${lin(p + "v", [[0, "#b8f56a"], [1, "#2f9a2a"]])}</defs>
    <path d='M38 92 C16 98 6 82 16 70 C24 62 34 70 28 78 C26 82 32 84 38 80 Z' fill='url(#${p}v)' ${S4}/>
    <ellipse cx='58' cy='86' rx='30' ry='19' fill='url(#${p}v)' ${S}/>
    <ellipse cx='44' cy='104' rx='8' ry='6' fill='#3fae32' ${S4}/><ellipse cx='72' cy='104' rx='8' ry='6' fill='#3fae32' ${S4}/>
    <circle cx='88' cy='58' r='26' fill='url(#${p}v)' ${S}/>
    <circle cx='96' cy='52' r='11' fill='#fff' ${S4}/><circle cx='99' cy='53' r='6' fill='#1a1a1a'/><circle cx='101' cy='50' r='2.2' fill='#fff'/>
    <path d='M82 70 C88 76 98 76 106 68' fill='none' stroke='${CONTOUR}' stroke-width='4' stroke-linecap='round'/>
    <ellipse cx='76' cy='64' rx='5' ry='3.5' fill='#ff8aa0' opacity='.7'/>
    <circle cx='50' cy='80' r='4' fill='#ffe14a'/><circle cx='62' cy='76' r='3.5' fill='#ffe14a'/><circle cx='56' cy='90' r='3' fill='#ffe14a'/>
    ${reflet(80, 42, 10, 5, -30, 0.5)}`,
  ameliorer: p => `<defs>${lin(p + "f", [[0, "#9aa6b4"], [1, "#3a4048"]])}${lin(p + "o", ORF)}</defs>
    <path d='M18 64 H90 C100 64 110 60 118 52 C114 68 104 76 92 78 V84 H80 L84 100 H100 V114 H28 V100 H44 L48 84 H36 C26 84 18 76 18 64 Z' fill='url(#${p}f)' ${S}/>
    <path d='M22 66 H90' stroke='#d6e0ea' stroke-width='4' stroke-linecap='round' opacity='.8'/>
    <path d='M64 6 L92 36 H76 V56 H52 V36 H36 Z' fill='url(#${p}o)' ${S}/>${reflet(56, 30, 7, 4, -45)}
    ${eclat(26, 44, 8, "#ffd84a")}${eclat(104, 32, 7, "#ffd84a")}`,
  grimoire: p => `<defs>${lin(p + "c", [[0, "#a8542c"], [1, "#55220e"]], 0, 0, 1, 1)}${rad(p + "g", [[0, "#d8ff9a"], [0.6, "#2fbf6a"], [1, "#0d5a30"]])}${lin(p + "o", ORF)}</defs>
    <path d='M30 18 H102 C108 18 110 22 110 28 V108 C110 114 106 118 100 118 H30 Z' fill='#f6e6bf' ${S}/>
    <path d='M104 30 V106' stroke='#c9b080' stroke-width='3'/>
    <rect x='16' y='10' width='86' height='102' rx='10' fill='url(#${p}c)' ${S}/>
    <rect x='16' y='10' width='16' height='102' rx='6' fill='#43180a' opacity='.6'/>
    <path d='M84 12 L100 12 L100 28 Z M84 110 L100 110 L100 94 Z' fill='url(#${p}o)' stroke='${CONTOUR}' stroke-width='3' stroke-linejoin='round'/>
    <circle cx='62' cy='60' r='22' fill='url(#${p}o)' ${S4}/>
    <ellipse cx='62' cy='60' rx='15' ry='11' fill='url(#${p}g)' stroke='${CONTOUR}' stroke-width='3'/><ellipse cx='62' cy='60' rx='3' ry='10' fill='#0a1a0a'/>
    <rect x='98' y='54' width='16' height='14' rx='4' fill='url(#${p}o)' ${S4}/>
    ${reflet(36, 24, 9, 4, -20, 0.35)}`,
  rebirth: p => `<defs>${lin(p + "a", [[0, "#ffe36a"], [1, "#ff5a1e"]])}${lin(p + "b", [[0, "#e6a6ff"], [1, "#6a2ad8"]])}${rad(p + "g", [[0, "#ffffff"], [0.4, "#9af6ff"], [1, "#2a8ad0"]])}</defs>
    <path d='M28 64 A36 36 0 0 1 89 38.5' fill='none' stroke='${CONTOUR}' stroke-width='22' stroke-linecap='round'/>
    <path d='M28 64 A36 36 0 0 1 89 38.5' fill='none' stroke='url(#${p}a)' stroke-width='13' stroke-linecap='round'/>
    <path d='M101 50 L99 27 L79 47 Z' fill='url(#${p}a)' ${S4}/>
    <g transform='rotate(180 64 64)'><path d='M28 64 A36 36 0 0 1 89 38.5' fill='none' stroke='${CONTOUR}' stroke-width='22' stroke-linecap='round'/>
    <path d='M28 64 A36 36 0 0 1 89 38.5' fill='none' stroke='url(#${p}b)' stroke-width='13' stroke-linecap='round'/>
    <path d='M101 50 L99 27 L79 47 Z' fill='url(#${p}b)' ${S4}/></g>
    <path d='M64 44 L78 64 L64 84 L50 64 Z' fill='url(#${p}g)' ${S4}/>${eclat(60, 56, 5)}`,
  boutique: p => `<defs>${lin(p + "s", [[0, "#ff7a8a"], [1, "#a8162e"]], 0, 0, 1, 1)}${lin(p + "o", ORF)}</defs>
    <path d='M40 52 C20 68 16 94 28 106 C40 118 88 118 100 106 C112 94 108 68 88 52 Z' fill='url(#${p}s)' ${S}/>
    <path d='M42 40 C38 24 52 26 56 32 C58 20 70 20 72 32 C76 24 92 24 86 40 Z' fill='url(#${p}s)' ${S4}/>
    <path d='M40 50 C54 42 74 42 88 50' fill='none' stroke='${CONTOUR}' stroke-width='12' stroke-linecap='round'/>
    <path d='M40 50 C54 42 74 42 88 50' fill='none' stroke='url(#${p}o)' stroke-width='6' stroke-linecap='round'/>
    <circle cx='64' cy='82' r='15' fill='url(#${p}o)' ${S4}/><path d='M64 72 L67 80 L75 80 L69 85 L71 93 L64 88 L57 93 L59 85 L53 80 L61 80 Z' fill='#b05e00'/>
    <circle cx='102' cy='108' r='12' fill='url(#${p}o)' ${S4}/><circle cx='22' cy='112' r='9' fill='url(#${p}o)' ${S4}/>
    ${reflet(46, 70, 10, 5, -50, 0.4)}`,
  bases: (p, m1 = "#d8dce6", m2 = "#7f879a", t1 = "#5ab0ff", t2 = "#1f4fb0") => `<defs>${lin(p + "p", [[0, m1], [1, m2]])}${lin(p + "t", [[0, t1], [1, t2]])}</defs>
    <path d='M84 30 V8 L104 14 L84 20' fill='#ff4a4a' stroke='${CONTOUR}' stroke-width='3' stroke-linejoin='round'/>
    <rect x='40' y='56' width='48' height='58' fill='url(#${p}p)' ${S}/>
    <path d='M40 56 V46 H50 V54 H58 V46 H70 V54 H78 V46 H88 V56' fill='url(#${p}p)' ${S4}/>
    <rect x='14' y='52' width='28' height='62' fill='url(#${p}p)' ${S}/><rect x='86' y='52' width='28' height='62' fill='url(#${p}p)' ${S}/>
    <path d='M10 54 L28 22 L46 54 Z' fill='url(#${p}t)' ${S}/><path d='M82 54 L100 22 L118 54 Z' fill='url(#${p}t)' ${S}/>
    <path d='M52 114 V92 C52 82 76 82 76 92 V114 Z' fill='#7a4220' ${S4}/>
    <rect x='22' y='68' width='10' height='14' rx='5' fill='#3a2a50'/><rect x='96' y='68' width='10' height='14' rx='5' fill='#3a2a50'/>
    ${reflet(24, 36, 6, 3, -60, 0.5)}`,
  monture: (p, c1 = "#c2733a", c2 = "#6a3212", o = ORF) => `<defs>${lin(p + "c", [[0, c1], [1, c2]])}${lin(p + "o", o)}</defs>
    <path d='M44 70 H88 L84 102 C74 108 58 108 48 102 Z' fill='${c2}' ${S}/>
    <path d='M16 58 C28 40 44 52 64 52 C84 52 96 34 110 44 C114 58 104 72 88 76 H40 C26 76 14 70 16 58 Z' fill='url(#${p}c)' ${S}/>
    <path d='M98 44 C98 28 108 22 116 26 C114 34 110 40 108 48 Z' fill='url(#${p}c)' ${S4}/>
    <path d='M22 60 C30 54 42 62 64 62 C86 62 96 50 106 50' fill='none' stroke='url(#${p}o)' stroke-width='4' stroke-linecap='round'/>
    <rect x='60' y='96' width='8' height='14' fill='#4a2208' ${S4}/>
    <path d='M54 108 C54 122 74 122 74 108 Z' fill='none' stroke='${CONTOUR}' stroke-width='10'/><path d='M54 108 C54 122 74 122 74 108 Z' fill='none' stroke='url(#${p}o)' stroke-width='5'/>
    <circle cx='34' cy='66' r='4' fill='url(#${p}o)'/><circle cx='94' cy='66' r='4' fill='url(#${p}o)'/>
    ${reflet(40, 50, 10, 4, -20, 0.45)}`,
  jour: p => `<defs>${rad(p + "s", [[0, "#fffbd0"], [0.5, "#ffd23c"], [1, "#ff8a1e"]])}</defs>
    ${Array.from({ length: 8 }, (_, i) => `<path d='M64 4 L74 28 L54 28 Z' fill='#ffb21e' ${S4} transform='rotate(${i * 45} 64 64)'/>`).join("")}
    <circle cx='64' cy='64' r='32' fill='url(#${p}s)' ${S}/>${reflet(52, 50, 10, 6)}`,
  nuit: p => `<defs>${lin(p + "l", [[0, "#f4f0ff"], [1, "#9a8ae6"]], 0, 0, 1, 1)}</defs>
    <path d='M78 12 A50 50 0 1 0 116 86 A40 40 0 1 1 78 12 Z' fill='url(#${p}l)' ${S}/>
    <circle cx='44' cy='76' r='5' fill='#8a7ad6' opacity='.6'/><circle cx='56' cy='98' r='4' fill='#8a7ad6' opacity='.6'/>
    ${eclat(100, 30, 9, "#ffe98a")}${eclat(112, 56, 5, "#ffe98a")}`,
  force: p => `<defs>${lin(p + "f", [[0, "#cfd8e4"], [1, "#5a6476"]])}${lin(p + "o", ORF)}</defs>
    <rect x='34' y='98' width='56' height='20' rx='5' fill='url(#${p}o)' ${S}/>
    <rect x='28' y='50' width='70' height='54' rx='16' fill='url(#${p}f)' ${S}/>
    ${[0, 1, 2, 3].map(i => `<rect x='${28 + i * 17.5}' y='30' width='17.5' height='32' rx='8.5' fill='url(#${p}f)' ${S4}/>`).join("")}
    <path d='M28 76 C40 66 64 66 74 74 C76 84 62 88 46 88 C36 88 28 84 28 76 Z' fill='url(#${p}f)' ${S4}/>
    <path d='M42 104 V112 M62 104 V112 M82 104 V112' stroke='#8a4a00' stroke-width='3'/>
    ${reflet(40, 40, 6, 3, -60, 0.6)}${reflet(46, 58, 10, 4, -20, 0.45)}`,
  vitesse: p => `<defs>${lin(p + "a", [[0, "#ffffff"], [1, "#6ad6ff"]], 1, 0, 0, 1)}</defs>
    <path d='M10 64 H34 M6 82 H30 M16 100 H36' stroke='${CONTOUR}' stroke-width='10' stroke-linecap='round'/>
    <path d='M10 64 H34 M6 82 H30 M16 100 H36' stroke='#9ae6ff' stroke-width='5' stroke-linecap='round'/>
    <path d='M30 96 C40 58 70 30 120 22 C112 36 102 42 92 46 C104 48 110 50 112 58 C100 62 90 62 82 62 C92 66 96 70 96 78 C82 80 70 78 62 76 C56 88 46 98 30 96 Z' fill='url(#${p}a)' ${S}/>
    <path d='M62 76 C72 66 84 56 100 48 M82 62 C88 56 96 52 108 46' fill='none' stroke='#4aa8d8' stroke-width='3' stroke-linecap='round'/>`,
  chance: p => `<defs>${lin(p + "v", [[0, "#8cf06a"], [1, "#1f8a3a"]])}</defs>
    <path d='M64 70 C70 90 76 104 92 118' fill='none' stroke='${CONTOUR}' stroke-width='11' stroke-linecap='round'/><path d='M64 70 C70 90 76 104 92 118' fill='none' stroke='#2f9a3a' stroke-width='6' stroke-linecap='round'/>
    ${[0, 90, 180, 270].map(a => `<path d='M0 0 C-4 -14 -26 -18 -26 -32 C-26 -44 -10 -48 0 -36 C10 -48 26 -44 26 -32 C26 -18 4 -14 0 0 Z' fill='url(#${p}v)' ${S4} transform='translate(64 62) rotate(${a})'/>`).join("")}
    <circle cx='64' cy='62' r='6' fill='#1f8a3a'/>${reflet(50, 30, 6, 3, -30, 0.5)}`,
  amis: p => `<defs>${lin(p + "a", [[0, "#7ac8ff"], [1, "#2a62c8"]])}${lin(p + "b", [[0, "#ffc06a"], [1, "#e0661e"]])}</defs>
    <path d='M58 112 C58 86 70 74 86 74 C102 74 114 86 114 112 Z' fill='url(#${p}a)' ${S}/><circle cx='86' cy='50' r='19' fill='url(#${p}a)' ${S}/>
    <path d='M14 116 C14 88 28 76 46 76 C64 76 78 88 78 116 Z' fill='url(#${p}b)' ${S}/><circle cx='46' cy='50' r='21' fill='url(#${p}b)' ${S}/>
    ${reflet(38, 40, 7, 4)}`,
  reglages: p => {
    const dents = [];
    for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4; for (const [da, r] of [[-0.27, 42], [-0.17, 56], [0.17, 56], [0.27, 42]]) dents.push((64 + r * Math.cos(a + da)).toFixed(1) + " " + (64 + r * Math.sin(a + da)).toFixed(1)); }
    return `<defs>${lin(p + "g", [[0, "#dfe6ef"], [1, "#6a7486"]])}${rad(p + "c", [[0, "#c8f8ff"], [0.6, "#3aa8e8"], [1, "#16408a"]])}</defs>
    <path d='M${dents.join(" L")} Z' fill='url(#${p}g)' ${S}/><circle cx='64' cy='64' r='20' fill='url(#${p}c)' ${S4}/>${reflet(56, 56, 6, 3)}${reflet(44, 30, 8, 3, -40, 0.4)}`;
  },
  sac: p => `<defs>${lin(p + "c", [[0, "#c98a4a"], [1, "#6a3a16"]])}${rad(p + "o", [[0, "#f2ffff"], [0.4, "#7af3ff"], [1, "#1d6ad0"]])}${lin(p + "o2", ORF)}</defs>
    <path d='M34 44 C34 14 94 14 94 44' fill='none' stroke='${CONTOUR}' stroke-width='14'/><path d='M34 44 C34 14 94 14 94 44' fill='none' stroke='#8a4a1e' stroke-width='8'/>
    <circle cx='50' cy='42' r='13' fill='url(#${p}o)' ${S4}/><circle cx='74' cy='40' r='11' fill='url(#${p}o)' ${S4}/>
    <rect x='18' y='44' width='92' height='72' rx='18' fill='url(#${p}c)' ${S}/>
    <path d='M18 62 C18 48 26 44 40 44 H88 C102 44 110 48 110 62 V74 C96 82 32 82 18 74 Z' fill='#8a4a1e' ${S4}/>
    <rect x='54' y='70' width='20' height='18' rx='4' fill='url(#${p}o2)' ${S4}/><rect x='61' y='76' width='6' height='6' fill='#6a3a00'/>
    ${reflet(32, 92, 8, 4, -60, 0.3)}`,
  incubateur: p => `<defs>${lin(p + "o", ORF)}${rad(p + "v", [[0, "#ffffff", 0.9], [0.5, "#9af0ff", 0.55], [1, "#3a7ad8", 0.5]])}${lin(p + "e", [[0, "#ffd0f0"], [1, "#d04aa8"]])}</defs>
    <ellipse cx='64' cy='60' rx='42' ry='50' fill='#9af0ff' opacity='.35'/>
    <path d='M64 34 C80 34 88 60 88 72 C88 86 78 94 64 94 C50 94 40 86 40 72 C40 60 48 34 64 34 Z' fill='url(#${p}e)' ${S4}/>
    <path d='M24 92 V60 C24 28 44 12 64 12 C84 12 104 28 104 60 V92' fill='url(#${p}v)' ${S}/>
    <path d='M14 96 H114 L104 118 H24 Z' fill='url(#${p}o)' ${S}/><rect x='18' y='88' width='92' height='12' rx='5' fill='url(#${p}o)' ${S4}/>
    ${reflet(40, 40, 6, 16, 20, 0.6)}${eclat(96, 24, 7)}`,
  fusion: p => `<defs>${lin(p + "f", [[0, "#5a5e6e"], [1, "#1a1c24"]])}${rad(p + "l", [[0, "#f4b0ff"], [1, "#7a1ad8"]], 0.5, 0.3, 0.8)}</defs>
    <circle cx='46' cy='30' r='9' fill='#c070ff' ${S4}/><circle cx='78' cy='20' r='7' fill='#c070ff' ${S4}/><circle cx='64' cy='40' r='6' fill='#e8a8ff' ${S4}/>
    <path d='M16 56 H112 C112 92 94 114 64 114 C34 114 16 92 16 56 Z' fill='url(#${p}f)' ${S}/>
    <ellipse cx='64' cy='56' rx='48' ry='12' fill='url(#${p}l)' ${S4}/>
    <path d='M30 112 L24 122 M98 112 L104 122' stroke='${CONTOUR}' stroke-width='8' stroke-linecap='round'/>
    <path d='M8 56 H120' stroke='${CONTOUR}' stroke-width='10' stroke-linecap='round'/><path d='M10 56 H118' stroke='#8a90a2' stroke-width='5' stroke-linecap='round'/>
    ${reflet(36, 80, 6, 12, 10, 0.25)}`,
  mutation: p => `<defs>${lin(p + "l", [[0, "#7affb0"], [0.5, "#38d0e8"], [1, "#b03ae8"]], 0, 0, 1, 1)}</defs>
    <rect x='52' y='6' width='24' height='16' rx='4' fill='#b07a40' ${S4}/>
    <path d='M54 20 H74 V44 C96 52 110 68 110 86 C110 106 90 120 64 120 C38 120 18 106 18 86 C18 68 32 52 54 44 Z' fill='#dff4ff' opacity='.9' ${S}/>
    <path d='M22 84 C40 76 52 94 70 86 C86 78 98 84 106 88 C104 106 88 116 64 116 C40 116 24 104 22 84 Z' fill='url(#${p}l)'/>
    <circle cx='52' cy='96' r='5' fill='#fff' opacity='.7'/><circle cx='74' cy='102' r='3.5' fill='#fff' opacity='.7'/><circle cx='86' cy='92' r='4' fill='#fff' opacity='.7'/>
    ${reflet(40, 66, 6, 14, 30, 0.6)}`,
  vortex: p => `<defs>${rad(p + "v", [[0, "#ffffff"], [0.3, "#e0a0ff"], [1, "#4a14a8"]], 0.5, 0.5, 0.6)}</defs>
    <circle cx='64' cy='64' r='52' fill='url(#${p}v)' ${S}/>
    ${[0, 120, 240].map(a => `<path d='M64 64 C64 40 92 34 104 52' fill='none' stroke='#fff' stroke-width='6' stroke-linecap='round' opacity='.75' transform='rotate(${a} 64 64)'/>`).join("")}
    <circle cx='64' cy='64' r='9' fill='#fff'/>${eclat(108, 18, 7, "#ffe0ff")}`,
  entonnoir: p => `<defs>${lin(p + "o", OR)}${rad(p + "b", [[0, "#f2ffff"], [0.4, "#7af3ff"], [1, "#1d6ad0"]])}</defs>
    <circle cx='64' cy='22' r='14' fill='url(#${p}b)' ${S4}/>
    <path d='M12 44 H116 L76 86 V114 H52 V86 Z' fill='url(#${p}o)' ${S}/>
    <ellipse cx='64' cy='44' rx='52' ry='9' fill='#ffe98a' ${S4}/><ellipse cx='64' cy='44' rx='38' ry='5' fill='#b06a00'/>
    ${reflet(36, 56, 10, 4, 30, 0.5)}`,
  cadeau: p => `<defs>${lin(p + "r", [[0, "#ff6a7a"], [1, "#b0142a"]])}${lin(p + "o", ORF)}</defs>
    <path d='M64 38 C50 14 26 16 32 32 C36 42 56 40 64 38 C72 40 92 42 96 32 C102 16 78 14 64 38 Z' fill='url(#${p}o)' ${S4}/>
    <rect x='20' y='56' width='88' height='60' rx='6' fill='url(#${p}r)' ${S}/><rect x='14' y='38' width='100' height='22' rx='6' fill='url(#${p}r)' ${S}/>
    <rect x='56' y='38' width='16' height='78' fill='url(#${p}o)' ${S4}/>${reflet(30, 44, 8, 3, 0, 0.5)}`,
  quete: p => `<defs>${lin(p + "p", [[0, "#fff4d6"], [1, "#e0bf86"]])}</defs>
    <rect x='22' y='18' width='84' height='92' rx='4' fill='url(#${p}p)' ${S}/>
    <rect x='12' y='10' width='104' height='18' rx='9' fill='#d9b070' ${S4}/><rect x='12' y='100' width='104' height='18' rx='9' fill='#d9b070' ${S4}/>
    <path d='M36 46 H92 M36 60 H86 M36 74 H74' stroke='#8a6a3a' stroke-width='5' stroke-linecap='round'/>
    <circle cx='88' cy='86' r='12' fill='#d02a2a' ${S4}/><path d='M84 96 L80 108 L88 102 L94 108 L92 96' fill='#d02a2a' ${S4}/>`,
  etoile: p => `<defs>${lin(p + "o", OR)}</defs>
    <path d='M64 8 L80 44 L118 46 L88 72 L98 112 L64 90 L30 112 L40 72 L10 46 L48 44 Z' fill='url(#${p}o)' ${S}/>
    <path d='M64 22 L64 70 L28 52 Z M64 70 L96 52' fill='#fff' opacity='.25'/>${reflet(52, 40, 8, 4)}`,
  cadenas: p => `<defs>${lin(p + "o", ORF)}${lin(p + "a", [[0, "#e6ecf4"], [1, "#7a8496"]])}</defs>
    <path d='M36 58 V40 C36 18 92 18 92 40 V58' fill='none' stroke='${CONTOUR}' stroke-width='18'/><path d='M36 58 V40 C36 18 92 18 92 40 V58' fill='none' stroke='url(#${p}a)' stroke-width='10'/>
    <rect x='20' y='54' width='88' height='62' rx='12' fill='url(#${p}o)' ${S}/>
    <circle cx='64' cy='80' r='8' fill='#5a2a00'/><path d='M60 84 L56 100 H72 L68 84 Z' fill='#5a2a00'/>${reflet(36, 64, 8, 3, 0, 0.5)}`,
  favori: p => `<defs>${lin(p + "c", [[0, "#ff8a9a"], [1, "#c0142e"]])}</defs>
    <path d='M64 112 C30 88 10 66 14 42 C18 20 46 14 64 36 C82 14 110 20 114 42 C118 66 98 88 64 112 Z' fill='url(#${p}c)' ${S}/>${reflet(36, 38, 10, 6)}`,
  de: p => `<defs>${lin(p + "a", [[0, "#ffffff"], [1, "#e8dcc4"]])}${lin(p + "b", [[0, "#e6d6b4"], [1, "#b8a07a"]])}</defs>
    <path d='M64 12 L112 36 L64 60 L16 36 Z' fill='url(#${p}a)' ${S}/><path d='M16 36 L64 60 V116 L16 92 Z' fill='url(#${p}b)' ${S}/><path d='M112 36 L64 60 V116 L112 92 Z' fill='#cdb68c' ${S}/>
    <ellipse cx='64' cy='36' rx='7' ry='4' fill='#d02a2a'/><circle cx='30' cy='56' r='4.5' fill='#3a2a1a'/><circle cx='50' cy='92' r='4.5' fill='#3a2a1a'/><circle cx='40' cy='74' r='4.5' fill='#3a2a1a'/>
    <circle cx='80' cy='72' r='4.5' fill='#3a2a1a'/><circle cx='96' cy='88' r='4.5' fill='#3a2a1a'/><circle cx='80' cy='96' r='4.5' fill='#3a2a1a'/><circle cx='96' cy='64' r='4.5' fill='#3a2a1a'/>`,
  sauvage: p => `<defs>${lin(p + "m", [[0, "#c8d2e0"], [1, "#5a6a86"]])}${lin(p + "s", [[0, "#7ad86a"], [1, "#1f6a2a"]])}</defs>
    <path d='M4 112 L44 34 L64 66 L82 40 L124 112 Z' fill='url(#${p}m)' ${S}/><path d='M44 34 L54 54 L46 50 L38 58 Z M82 40 L90 54 L82 52 L76 56 Z' fill='#fff'/>
    <path d='M30 116 L44 78 L58 116 Z' fill='url(#${p}s)' ${S4}/><path d='M74 116 L90 70 L106 116 Z' fill='url(#${p}s)' ${S4}/>`,
  couronne: p => `<defs>${lin(p + "o", OR)}</defs>
    <path d='M14 46 L38 70 L64 28 L90 70 L114 46 L104 104 H24 Z' fill='url(#${p}o)' ${S}/><rect x='22' y='98' width='84' height='16' rx='5' fill='url(#${p}o)' ${S4}/>
    <circle cx='64' cy='28' r='8' fill='#ff3a5a' ${S4}/><circle cx='14' cy='46' r='7' fill='#3ab0ff' ${S4}/><circle cx='114' cy='46' r='7' fill='#3ab0ff' ${S4}/><circle cx='64' cy='86' r='8' fill='#3ae08a' ${S4}/>${reflet(40, 80, 8, 3, -20)}`,
  bouclier: p => `<defs>${lin(p + "b", [[0, "#5ab0ff"], [1, "#1a3a96"]])}${lin(p + "o", ORF)}</defs>
    <path d='M64 8 C82 18 100 20 114 20 C114 70 98 102 64 120 C30 102 14 70 14 20 C28 20 46 18 64 8 Z' fill='url(#${p}o)' ${S}/>
    <path d='M64 22 C78 30 92 32 102 32 C100 70 88 92 64 106 C40 92 28 70 26 32 C36 32 50 30 64 22 Z' fill='url(#${p}b)'/>
    <path d='M64 40 L74 58 L64 88 L54 58 Z' fill='url(#${p}o)' stroke='${CONTOUR}' stroke-width='3'/>${reflet(44, 40, 8, 4)}`,
  eclair: p => `<defs>${lin(p + "e", [[0, "#fff9b0"], [1, "#ffb000"]])}</defs>
    <path d='M76 6 L28 70 H60 L46 122 L102 50 H68 Z' fill='url(#${p}e)' ${S}/>${reflet(60, 36, 8, 3, -55)}`,
  potion: p => `<defs>${lin(p + "l", [[0, "#ff9a5a"], [1, "#e01a3a"]])}</defs>
    <rect x='50' y='8' width='28' height='14' rx='4' fill='#b07a40' ${S4}/>
    <path d='M52 20 H76 V40 L104 92 C110 106 100 118 86 118 H42 C28 118 18 106 24 92 L52 40 Z' fill='#e8f6ff' opacity='.9' ${S}/>
    <path d='M34 80 H94 L102 96 C106 108 98 114 88 114 H40 C30 114 22 108 26 96 Z' fill='url(#${p}l)'/>${eclat(64, 98, 8, "#fff3c0")}${reflet(46, 60, 5, 12, 25, 0.6)}`,
  fermer: p => `<defs>${lin(p + "r", [[0, "#ff7a6a"], [1, "#b0141e"]])}</defs><circle cx='64' cy='64' r='52' fill='url(#${p}r)' ${S}/>
    <path d='M42 42 L86 86 M86 42 L42 86' stroke='${CONTOUR}' stroke-width='22' stroke-linecap='round'/><path d='M42 42 L86 86 M86 42 L42 86' stroke='#fff' stroke-width='12' stroke-linecap='round'/>${reflet(44, 34, 12, 5)}`,
  // CQ V3 : deux vitesses distinctes. « course » = Vitesse du joueur (botte ailée) ; « lezardRapide » = Vitesse des
  // lézards (lézard lancé, traînée verte). Dessins originaux, même style que les autres icônes.
  course: p => `<defs>${lin(p + "c", [[0, "#e7a35a"], [1, "#8a4a18"]])}${lin(p + "o", ORF)}${lin(p + "a", [[0, "#ffffff"], [1, "#bfe9ff"]])}</defs>
    <path d='M6 60 H26 M2 78 H22 M8 96 H24' stroke='${CONTOUR}' stroke-width='10' stroke-linecap='round'/>
    <path d='M6 60 H26 M2 78 H22 M8 96 H24' stroke='#ffe07a' stroke-width='5' stroke-linecap='round'/>
    <path d='M44 18 H74 V70 C90 72 108 80 116 94 C118 102 114 108 106 108 H40 C36 108 34 104 34 100 V30 C34 24 38 18 44 18 Z' fill='url(#${p}c)' ${S}/>
    <path d='M34 96 H116' stroke='${CONTOUR}' stroke-width='5'/>
    <path d='M38 100 H112 V110 H38 Z' fill='url(#${p}o)' ${S4}/>
    <path d='M42 30 H72' stroke='#ffd28a' stroke-width='4' stroke-linecap='round' opacity='.8'/>
    <path d='M74 26 C88 10 108 8 122 14 C112 18 106 22 102 28 C112 28 118 32 120 38 C108 40 98 40 90 38 C96 42 98 46 96 52 C86 50 80 46 74 42 Z' fill='url(#${p}a)' ${S4}/>
    <circle cx='56' cy='44' r='4' fill='#ffcf4a' stroke='${CONTOUR}' stroke-width='2.5'/><circle cx='56' cy='60' r='4' fill='#ffcf4a' stroke='${CONTOUR}' stroke-width='2.5'/>
    ${reflet(48, 34, 6, 3, -60, 0.45)}`,
  lezardRapide: p => `<defs>${lin(p + "v", [[0, "#b8f56a"], [1, "#2f9a2a"]])}</defs>
    <path d='M4 62 H30 M0 80 H24 M8 98 H30' stroke='${CONTOUR}' stroke-width='10' stroke-linecap='round'/>
    <path d='M4 62 H30 M0 80 H24 M8 98 H30' stroke='#9cf06a' stroke-width='5' stroke-linecap='round'/>
    <path d='M50 90 C34 96 26 90 24 84 C30 86 38 84 46 78 Z' fill='url(#${p}v)' ${S4}/>
    <ellipse cx='66' cy='84' rx='26' ry='16' fill='url(#${p}v)' ${S} transform='rotate(-8 66 84)'/>
    <path d='M50 96 L40 108 M80 96 L92 106' stroke='${CONTOUR}' stroke-width='9' stroke-linecap='round'/>
    <path d='M50 96 L40 108 M80 96 L92 106' stroke='#3fae32' stroke-width='4.5' stroke-linecap='round'/>
    <circle cx='96' cy='60' r='24' fill='url(#${p}v)' ${S}/>
    <circle cx='104' cy='54' r='10' fill='#fff' ${S4}/><circle cx='107' cy='55' r='5.5' fill='#1a1a1a'/><circle cx='109' cy='52' r='2' fill='#fff'/>
    <path d='M92 72 C98 76 106 74 112 68' fill='none' stroke='${CONTOUR}' stroke-width='4' stroke-linecap='round'/>
    <circle cx='60' cy='80' r='3.5' fill='#ffe14a'/><circle cx='72' cy='78' r='3' fill='#ffe14a'/>
    ${reflet(88, 46, 9, 4, -30, 0.5)}`,
};
let _uid = 0;
// variantes illustrées (vraies palettes, pas un simple filtre de teinte)
IC.selleCimes = p => IC.monture(p, "#eaf6ff", "#5a8ad8", [[0, "#ffffff"], [1, "#7a90b0"]]) + `<path d='M100 26 L108 6 L114 24 Z' fill='#bff0ff' ${S4}/>`;
IC.citadelle = p => IC.bases(p, "#6a5a8a", "#2a1e46", "#d070ff", "#5a14a8") + `<path d='M8 118 L16 92 L24 118 Z M104 118 L112 88 L120 118 Z' fill='#c070ff' ${S4}/>`;
function icone(nom, taille = 64, style = "") {
  const f = IC[nom];
  if (!f) return `<span style="color:red">[${nom}]</span>`;
  _uid++;
  return `<svg class="icone" viewBox="0 0 128 128" width="${taille}" height="${taille}" style="${style}">${f("i" + _uid + "_")}</svg>`;
}
const NOMS_ICONES = {
  piece: "Pièces", orbe: "Orbes", oeuf: "Œufs", dragon: "Dragons", lezard: "Lézards", ameliorer: "Améliorer", grimoire: "Grimoire",
  rebirth: "Rebirth", boutique: "Marché royal", bases: "Bases", monture: "Monture", jour: "Jour", nuit: "Nuit", force: "Force",
  vitesse: "Vitesse", chance: "Chance", amis: "Amis", reglages: "Réglages", sac: "Sac (15 orbes)", incubateur: "Couveuse",
  fusion: "Fusion", mutation: "Mutation", vortex: "Vortex", entonnoir: "Entonnoir", cadeau: "Cadeau", quete: "Objectif",
  etoile: "Étoile de maîtrise", cadenas: "Verrouillé", favori: "Favori", de: "Roll", sauvage: "Biomes", couronne: "Royal",
  bouclier: "Protégé", eclair: "Boost", potion: "Potion", fermer: "Fermer",
};

// Emblèmes ORIGINAUX des 12 stades (biome conquis), dessinés en blanc sur le médaillon coloré du stade.
const EMBLEMES = [
  "M-14 10 C-14 -2 -6 -8 0 -16 C6 -8 14 -2 14 10 M0 -6 V16", // Prairie : brin d'herbe
  "M0 -18 L12 0 H6 L14 12 H-14 L-6 0 H-12 Z M0 12 V18", // Forêt : sapin
  "M-18 10 C-8 0 4 0 18 10 M-6 -8 A6 6 0 1 0 6 -8 A6 6 0 1 0 -6 -8", // Désert : dune + soleil
  "M-16 6 C-10 0 -4 12 2 6 C8 0 12 10 16 6 M-8 -4 C-6 -12 -2 -14 0 -16 C2 -12 4 -10 2 -4", // Marais : eaux + roseau
  "M0 -16 V16 M-14 -8 L14 8 M14 -8 L-14 8 M-4 -12 L0 -8 L4 -12 M-4 12 L0 8 L4 12", // Glaces : flocon
  "M-16 14 L-4 -8 L0 -2 L4 -8 L16 14 Z M-2 -10 C-4 -16 0 -18 2 -14", // Volcan
  "M4 -18 L-8 2 H2 L-4 18 L10 -4 H0 Z", // Foudre
  "M0 -18 L10 -4 L6 16 H-6 L-10 -4 Z M0 -18 V16 M-10 -4 H10", // Cristaux
  "M-16 4 C-16 -4 -8 -8 -2 -4 C2 -12 14 -10 14 -2 C20 -2 20 8 14 8 H-12 C-16 8 -16 4 -16 4 Z", // Céleste : nuage
  "M0 -16 C10 -8 10 8 0 16 C-10 8 -10 -8 0 -16 Z M-4 -2 A4 4 0 1 0 4 -2", // Corrompu : œil
  "M0 -16 A16 16 0 1 0 0 16 A10 10 0 1 1 0 -16 Z", // Néant : croissant
  "M0 -18 L4 -4 L18 0 L4 4 L0 18 L-4 4 L-18 0 L-4 -4 Z", // Primordial : étoile-éclat
];
const MAITRISE = "M0 -16 L5 -5 L16 -4 L7 3 L10 15 L0 8 L-10 15 L-7 3 L-16 -4 L-5 -5 Z";
const BIOMES = ["Prairie", "Forêt", "Désert", "Marais", "Glaces", "Volcan", "Foudre", "Cristaux", "Céleste", "Corrompu", "Néant", "Primordial"];
const STADES = [["Améthyste", "#9646ff", "#5f37e1"], ["Azur", "#3cbeff", "#8c6eff"], ["Solaire", "#ffbe28", "#ff6e1e"], ["Émeraude", "#28e68c", "#14aae6"],
  ["Écarlate", "#ff4628", "#ffaa28"], ["Glacier", "#aaebff", "#5096ff"], ["Abysses", "#5a3cff", "#ff3cc8"], ["Aurore", "#3cffaa", "#c850ff"],
  ["Tempête", "#fff050", "#3c8cff"], ["Céleste", "#ffb946", "#ff73aa"], ["Néant", "#3c146e", "#aa3cff"], ["Cosmique", "#ff5ac8", "#5ac8ff"]];
// stade k (index i) : la Renaissance exige le biome i+2 (règle M7 simulée) ; le 12e stade = 1re étoile de maîtrise
const BIOME_STADE = i => (i < 11 ? BIOMES[i + 1] : "Maîtrise");
const EMBLEME_STADE = i => (i < 11 ? EMBLEMES[i + 1] : MAITRISE);
function medaillon(i, taille = 64, etat = "fait") {
  const [, c1, c2] = STADES[i], id = "md" + (++_uid);
  const gris = etat === "verrou";
  return `<svg class="icone" viewBox="-32 -32 64 64" width="${taille}" height="${taille}"><defs>${rad(id, gris ? [[0, "#8a8aa0"], [1, "#3a3a4a"]] : [[0, "#ffffff"], [0.25, c1], [1, c2]], 0.4, 0.35, 0.8)}${lin(id + "o", ORF)}</defs>
    <path d='M0 -30 L8 -24 L18 -26 L20 -16 L29 -10 L25 0 L29 10 L20 16 L18 26 L8 24 L0 30 L-8 24 L-18 26 L-20 16 L-29 10 L-25 0 L-29 -10 L-20 -16 L-18 -26 L-8 -24 Z' fill='url(#${id}o)' stroke='${CONTOUR}' stroke-width='3' stroke-linejoin='round'/>
    <circle r='19' fill='url(#${id})' stroke='${CONTOUR}' stroke-width='2.5'/>
    <path d='${EMBLEME_STADE(i)}' transform='scale(.75)' fill='none' stroke='${CONTOUR}' stroke-width='6' stroke-linecap='round' stroke-linejoin='round'/>
    <path d='${EMBLEME_STADE(i)}' transform='scale(.75)' fill='none' stroke='${gris ? "#c8c8d8" : "#fff"}' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/>
    ${gris ? "" : `<ellipse cx='-7' cy='-9' rx='7' ry='3.5' fill='#fff' opacity='.45' transform='rotate(-30 -7 -9)'/>`}</svg>`;
}
