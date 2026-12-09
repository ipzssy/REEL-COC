// Éléments SVG partagés : arbre low-poly + œil, maisons cubiques, ciel.
function hex(cx, cy, r, rot = 0) {
  let p = [];
  for (let i = 0; i < 7; i++) {
    const a = (Math.PI / 3.5) * i + rot;
    p.push((cx + r * Math.cos(a)).toFixed(1) + ',' + (cy + r * Math.sin(a) * 0.9).toFixed(1));
  }
  return p.join(' ');
}
// Arbre centré en (0,0) = pied du tronc ; hauteur ~ 560
function tree(eyeGlow = true) {
  const blobs = [
    [-170, -330, 120, '#2f6b35'], [170, -330, 120, '#2f6b35'], [0, -420, 140, '#3a7d3e'],
    [-110, -470, 110, '#4b9447'], [120, -470, 110, '#428a42'], [0, -300, 120, '#357539'],
    [-230, -250, 85, '#2a6030'], [230, -250, 85, '#2a6030'], [-60, -540, 90, '#5aa352'],
    [80, -545, 80, '#539c4c'], [190, -420, 80, '#c9822f'], [-200, -410, 70, '#d99a3a']
  ];
  let canopy = blobs.map(([x, y, r, c], i) =>
    `<polygon points="${hex(x, y, r, i * 0.4)}" fill="${c}"/>` +
    `<polygon points="${hex(x - r * 0.18, y - r * 0.22, r * 0.55, i * 0.4)}" fill="#ffffff" opacity="0.08"/>`).join('');
  const trunk = `
    <path d="M-95,0 L-70,-200 L-110,-290 L-60,-280 L-30,-330 L0,-270 L35,-335 L60,-280 L115,-295 L72,-200 L95,0 Z" fill="#5b3a24"/>
    <path d="M-95,0 L-70,-200 L-110,-290 L-60,-280 L-45,-200 L-55,0 Z" fill="#4a2e1c"/>
    <path d="M-95,0 L-210,18 L-200,-8 L-90,-30 Z" fill="#4a2e1c"/>
    <path d="M95,0 L215,14 L205,-10 L90,-32 Z" fill="#5b3a24"/>
    <path d="M-62,0 L-34,-175 L40,-175 L66,0 Z" fill="#120c10"/>`;
  const eye = `
    ${eyeGlow ? '<circle cx="4" cy="-85" r="110" fill="url(#glow)"/>' : ''}
    <ellipse cx="4" cy="-85" rx="50" ry="34" fill="#f6efd9"/>
    <circle cx="4" cy="-85" r="24" fill="#f2b632"/>
    <ellipse cx="4" cy="-85" rx="7" ry="20" fill="#120c10"/>
    <circle cx="13" cy="-95" r="6" fill="#fff"/>`;
  return trunk + canopy + eye;
}
function house(x, y, w, h, wall, roof, lit = 1) {
  const win = (wx, wy, on) => `<rect x="${wx}" y="${wy}" width="${w * 0.2}" height="${h * 0.26}" fill="${on ? '#ffd36b' : '#2b2b45'}"/>` +
    (on ? `<rect x="${wx - 6}" y="${wy - 6}" width="${w * 0.2 + 12}" height="${h * 0.26 + 12}" fill="#ffd36b" opacity="0.18"/>` : '');
  return `<g>
    <rect x="${x}" y="${y - h}" width="${w}" height="${h}" fill="${wall}"/>
    <rect x="${x + w * 0.62}" y="${y - h}" width="${w * 0.38}" height="${h}" fill="#000" opacity="0.15"/>
    <polygon points="${x - w * 0.08},${y - h} ${x + w / 2},${y - h - w * 0.45} ${x + w * 1.08},${y - h}" fill="${roof}"/>
    ${win(x + w * 0.15, y - h * 0.75, lit >= 1)}${win(x + w * 0.62, y - h * 0.75, lit >= 2)}
  </g>`;
}
const DEFS = `<defs>
  <radialGradient id="glow"><stop offset="0" stop-color="#ffcf4a" stop-opacity="0.9"/><stop offset="1" stop-color="#ffcf4a" stop-opacity="0"/></radialGradient>
  <linearGradient id="dusk" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#2a2050"/><stop offset="0.45" stop-color="#7a3f6e"/>
    <stop offset="0.75" stop-color="#e2765a"/><stop offset="1" stop-color="#f6b26b"/></linearGradient>
</defs>`;
