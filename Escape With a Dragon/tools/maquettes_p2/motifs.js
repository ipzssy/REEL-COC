// Textures et ornements ORIGINAUX dessinés en SVG (aucune image externe) : pierre, écailles, cuir, parchemin, runes.
const svg = (w, h, corps) =>
  `url("data:image/svg+xml;utf8,${encodeURIComponent(`<svg xmlns='http://www.w3.org/2000/svg' width='${w}' height='${h}' viewBox='0 0 ${w} ${h}'>${corps}</svg>`)}")`;
const bruit = (f, a, oct = 3) =>
  `<filter id='n'><feTurbulence type='fractalNoise' baseFrequency='${f}' numOctaves='${oct}' seed='7'/><feColorMatrix values='0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 ${a} 0'/></filter><rect width='100%' height='100%' filter='url(#n)'/>`;

// écailles : rangées de demi-cercles décalées
function ecailles(c1, c2, r = 14) {
  const w = r * 2, h = r * 1.5;
  const e = (x, y) => `<path d='M${x - r} ${y} a${r} ${r} 0 0 0 ${2 * r} 0' fill='${c1}' stroke='${c2}' stroke-width='1.6'/>`;
  return svg(w, h * 2, e(r, 0) + e(0, h) + e(w, h) + e(r, h * 2));
}

// runes originales (traits simples, aucun alphabet réel recopié)
const RUNES = [
  "M0 -9 L0 9 M0 -9 L6 -3 M0 0 L-6 6",
  "M-6 -9 L6 9 M6 -9 L-6 9 M-6 0 L6 0",
  "M-5 -9 L-5 9 M-5 -9 L5 -2 L-5 4",
  "M0 -9 L-6 0 L0 9 L6 0 Z M0 -3 L0 3",
  "M-6 9 L0 -9 L6 9 M-3 2 L3 2",
  "M-6 -6 L6 -6 M0 -6 L0 9 M-4 4 L4 4",
  "M-6 -9 L6 -9 L-6 9 L6 9",
  "M0 -9 A9 9 0 1 1 -0.1 -9 M0 -4 L0 4",
  "M-6 -9 L-6 9 L6 9 M-6 0 L4 -7",
  "M-6 0 L0 -9 L6 0 L0 9 Z",
  "M-6 -9 L0 0 L6 -9 M0 0 L0 9",
  "M-6 -4 L6 -4 M-6 4 L6 4 M0 -9 L0 9",
];
const rune = (i, couleur, ep = 1.8) =>
  `<svg viewBox='-11 -11 22 22' class='rune'><path d='${RUNES[i % 12]}' fill='none' stroke='${couleur}' stroke-width='${ep}' stroke-linecap='round' stroke-linejoin='round'/></svg>`;

const MOTIFS = {
  // Forge royale : pierre taillée en blocs + bruit minéral
  pierre: svg(160, 96, `<rect width='160' height='96' fill='#3a3836'/>${bruit(0.9, 0.35)}<path d='M0 48 H160 M0 96 H160 M60 0 V48 M140 0 V48 M20 48 V96 M100 48 V96' stroke='#1f1d1c' stroke-width='3' opacity='.7'/><path d='M0 50 H160 M62 0 V46 M22 50 V94' stroke='#6b6560' stroke-width='1' opacity='.35'/>`),
  metal: svg(120, 120, `<rect width='120' height='120' fill='#55493d'/>${bruit(2.2, 0.28, 2)}`),
  // Grimoire : parchemin fibreux + cuir grainé
  parchemin: svg(220, 220, `<rect width='220' height='220' fill='#efdcb4'/>${bruit(0.012, 0.22, 4)}`),
  cuir: svg(90, 90, `<rect width='90' height='90' fill='#6a3f24'/>${bruit(1.4, 0.45, 2)}`),
  // Cristal draconique : écailles nacrées sur nuit profonde
  ecaillesNuit: ecailles("rgba(120,140,255,.07)", "rgba(160,190,255,.16)", 16),
  ecaillesCuivre: ecailles("rgba(180,110,50,.10)", "rgba(120,60,20,.35)", 12),
  ecaillesBraise: ecailles("rgba(255,140,40,.05)", "rgba(255,170,80,.14)", 18),
};
