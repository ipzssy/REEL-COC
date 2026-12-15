// Royaume draconique — ornements ORIGINAUX (SVG) : coins en aile de dragon, ruban à têtes de dragon, écussons,
// cimiers des 12 raretés, grain de matière (bruit non répétitif à l'échelle d'un panneau).
const svgU = (w, h, corps) => `url("data:image/svg+xml;utf8,${encodeURIComponent(`<svg xmlns='http://www.w3.org/2000/svg' width='${w}' height='${h}'>${corps}</svg>`)}")`;
const GRAIN = svgU(900, 900, `<filter id='n'><feTurbulence type='fractalNoise' baseFrequency='.85' numOctaves='3' seed='11'/><feColorMatrix values='0 0 0 0 .5  0 0 0 0 .5  0 0 0 0 .5  0 0 0 .9 0'/></filter><rect width='900' height='900' filter='url(#n)'/>`);

// coin : crochet d'or recourbé + nageoire d'aile à 3 pointes + gemme ; c = couleur de la gemme ; pos = hg|hd|bg|bd
function coin(pos, c = "#3ae0ff") {
  const id = "cn" + (++_uid), t = { hg: "", hd: "translate(92 0) scale(-1 1)", bg: "translate(0 92) scale(1 -1)", bd: "translate(92 92) scale(-1 -1)" }[pos];
  const css = { hg: "left:-22px;top:-22px", hd: "right:-22px;top:-22px", bg: "left:-22px;bottom:-22px", bd: "right:-22px;bottom:-22px" }[pos];
  return `<svg class="coin" style="${css}" viewBox="-8 -8 108 108"><defs>${lin(id, ORF)}${rad(id + "g", [[0, "#ffffff"], [0.35, c], [1, "#0a2a5a"]])}</defs><g transform="${t}">
    <path d="M28 4 L40 -6 L44 10 Z M4 28 L-6 40 L10 44 Z M52 6 L66 -2 L64 14 Z M6 52 L-2 66 L14 64 Z" fill="url(#${id})" stroke="${CONTOUR}" stroke-width="3.5" stroke-linejoin="round"/>
    <path d="M6 88 V30 C6 14 14 6 30 6 H88 C74 14 60 20 46 20 C30 20 20 30 20 46 C20 60 14 74 6 88 Z" fill="url(#${id})" stroke="${CONTOUR}" stroke-width="4" stroke-linejoin="round"/>
    <path d="M12 70 C14 40 22 22 46 14" fill="none" stroke="#fff6b0" stroke-width="3" stroke-linecap="round" opacity=".8"/>
    <circle cx="24" cy="24" r="12" fill="url(#${id}g)" stroke="${CONTOUR}" stroke-width="3.5"/><ellipse cx="20" cy="20" rx="4" ry="2.4" fill="#fff" opacity=".8" transform="rotate(-40 20 20)"/></g></svg>`;
}
const coins = c => ["hg", "hd", "bg", "bd"].map(p => coin(p, c)).join("");

// ruban de titre : bande cintrée + queues repliées + deux têtes de dragon (reprises de l'icône, en miroir)
function banniere(texte, w = 560, teinte = ["#ff6a5a", "#a8141e", "#5a0610"]) {
  const id = "bn" + (++_uid), h = 96;
  const tete = (x, miroir) => `<g transform="translate(${x} 4) ${miroir ? "scale(-.62 .62)" : "scale(.62)"}">${IC.dragon(id + (miroir ? "a" : "b"))}</g>`;
  return `<div class="banniere"><svg width="${w + 60}" height="${h}" viewBox="-30 0 ${w + 60} ${h}"><defs>${lin(id, [[0, teinte[0]], [0.5, teinte[1]], [1, teinte[2]]])}${lin(id + "o", ORF)}</defs>
    <path d="M-4 34 H66 L54 56 L66 78 H-4 L12 56 Z" fill="${teinte[2]}" stroke="${CONTOUR}" stroke-width="4" stroke-linejoin="round"/>
    <path d="M${w + 4} 34 H${w - 66} L${w - 54} 56 L${w - 66} 78 H${w + 4} L${w - 12} 56 Z" fill="${teinte[2]}" stroke="${CONTOUR}" stroke-width="4" stroke-linejoin="round"/>
    <path d="M40 18 Q${w / 2} 2 ${w - 40} 18 V70 Q${w / 2} 54 40 70 Z" fill="url(#${id})" stroke="${CONTOUR}" stroke-width="5" stroke-linejoin="round"/>
    <path d="M46 25 Q${w / 2} 10 ${w - 46} 25" fill="none" stroke="url(#${id}o)" stroke-width="4"/><path d="M46 63 Q${w / 2} 48 ${w - 46} 63" fill="none" stroke="url(#${id}o)" stroke-width="4"/>
    ${tete(66, true)}${tete(w - 66, false)}</svg><div class="t">${texte}</div></div>`;
}

// pointe basse du panneau : gemme taillée sertie d'or (le panneau n'est plus un simple rectangle)
function pointe(c = "#ff4a6a") {
  const id = "pt" + (++_uid);
  return `<svg class="pointe" width="110" height="70" viewBox="-55 -10 110 70"><defs>${lin(id, ORF)}${rad(id + "g", [[0, "#fff"], [0.3, c], [1, "#300818"]])}</defs>
    <path d="M-52 0 C-30 4 -20 10 -14 22 L0 50 L14 22 C20 10 30 4 52 0 Z" fill="url(#${id})" stroke="${CONTOUR}" stroke-width="4" stroke-linejoin="round"/>
    <path d="M0 6 L14 20 L0 42 L-14 20 Z" fill="url(#${id}g)" stroke="${CONTOUR}" stroke-width="3" stroke-linejoin="round"/><path d="M-4 12 L-9 20 L-3 20 Z" fill="#fff" opacity=".8"/></svg>`;
}

// écusson de menu (bouclier non rectangulaire) teinté par catégorie
function ecusson(nomIcone, libelle, c1, c2, opt = {}) {
  const id = "ec" + (++_uid), t = opt.taille || 96;
  return `<div class="ecusson" style="width:${t}px;height:${t * 1.06}px">
    <svg class="fondE" viewBox="0 0 96 102"><defs>${lin(id, [[0, c1], [1, c2]])}${lin(id + "o", ORF)}</defs>
      <path d="M48 3 C62 9 78 11 92 11 V52 C92 75 74 91 48 99 C22 91 4 75 4 52 V11 C18 11 34 9 48 3 Z" fill="url(#${id}o)" stroke="${CONTOUR}" stroke-width="4" stroke-linejoin="round"/>
      <path d="M48 11 C59 16 72 18 84 18 V52 C84 70 70 83 48 90 C26 83 12 70 12 52 V18 C24 18 37 16 48 11 Z" fill="url(#${id})"/>
      <path d="M16 22 C28 22 38 20 48 15 C58 20 68 22 80 22 V34 C60 30 36 30 16 40 Z" fill="#fff" opacity=".22"/></svg>
    ${icone(nomIcone, t * 0.66)}<div class="nom" style="font-size:${Math.round(t * 0.19)}px">${libelle}</div>${opt.pastille ? `<div class="pastille">${opt.pastille}</div>` : ""}</div>`;
}

// cimiers des 12 raretés (viewBox -40 -26 80 52) : chaque rareté a une forme propre, pas une simple couleur
const CIMIERS = {
  Commun: p => `<rect x="-24" y="-12" width="48" height="24" rx="4" fill="#a8743e" ${S4}/><path d="M-18 -4 H18 M-18 4 H12" stroke="#6e4724" stroke-width="2"/><circle cx="-18" cy="0" r="2.5" fill="#555"/><circle cx="18" cy="0" r="2.5" fill="#555"/>`,
  PeuCommun: p => `<path d="M-6 0 C-20 -18 -34 -10 -30 2 C-24 10 -12 6 -6 0 Z M6 0 C20 -18 34 -10 30 2 C24 10 12 6 6 0 Z" fill="#5bd15b" ${S4}/><circle r="10" fill="#d88a3a" ${S4}/>`,
  Rare: p => `<defs>${lin(p, [[0, "#ffffff"], [1, "#7a90b0"]])}${rad(p + "g", [[0, "#fff"], [0.4, "#3fa9f5"], [1, "#0a2a7a"]])}</defs><path d="M-26 6 L-14 -10 H14 L26 6 L0 16 Z" fill="url(#${p})" ${S4}/><path d="M0 -18 L12 0 L0 14 L-12 0 Z" fill="url(#${p}g)" ${S4}/>`,
  Epique: p => `<defs>${lin(p, [[0, "#f0d0ff"], [1, "#6a18c8"]])}</defs><path d="M-16 12 L-24 -10 L-8 4 Z" fill="url(#${p})" ${S4}/><path d="M16 12 L24 -10 L8 4 Z" fill="url(#${p})" ${S4}/><path d="M0 14 L-9 -4 L0 -24 L9 -4 Z" fill="url(#${p})" ${S4}/>`,
  Legendaire: p => `<defs>${lin(p, OR)}</defs><path d="M-6 4 C-18 -14 -30 -18 -38 -10 C-30 -8 -30 -2 -36 2 C-28 2 -26 8 -30 12 C-20 12 -12 10 -6 4 Z" fill="url(#${p})" ${S4}/><path d="M6 4 C18 -14 30 -18 38 -10 C30 -8 30 -2 36 2 C28 2 26 8 30 12 C20 12 12 10 6 4 Z" fill="url(#${p})" ${S4}/><circle r="11" fill="url(#${p})" ${S4}/><path d="M0 -6 L2 -1 L7 -1 L3 2 L4 7 L0 4 L-4 7 L-3 2 L-7 -1 L-2 -1 Z" fill="#c06a08"/>`,
  Mythique: p => `<defs>${lin(p, [[0, "#fff0d0"], [1, "#8a2a1a"]])}${rad(p + "g", [[0, "#fff"], [0.4, "#ff4d6d"], [1, "#4a0410"]])}</defs><path d="M-8 6 C-14 -6 -22 -14 -30 -22 C-28 -8 -22 4 -14 12 Z" fill="url(#${p})" ${S4}/><path d="M8 6 C14 -6 22 -14 30 -22 C28 -8 22 4 14 12 Z" fill="url(#${p})" ${S4}/><circle r="12" fill="url(#${p}g)" ${S4}/>`,
  Divin: p => `<defs>${lin(p, OR)}</defs>${Array.from({ length: 9 }, (_, i) => `<path d="M0 -6 L3 -26 L-3 -26 Z" fill="#fff3a3" stroke="${CONTOUR}" stroke-width="2" transform="rotate(${-80 + i * 20} 0 4)"/>`).join("")}<ellipse cx="0" cy="2" rx="20" ry="8" fill="none" stroke="${CONTOUR}" stroke-width="8"/><ellipse cx="0" cy="2" rx="20" ry="8" fill="none" stroke="url(#${p})" stroke-width="4"/>`,
  Cosmique: p => `<defs>${rad(p, [[0, "#c8b8ff"], [0.6, "#4b3bff"], [1, "#140a50"]])}</defs><circle r="13" fill="url(#${p})" ${S4}/><ellipse rx="26" ry="7" fill="none" stroke="${CONTOUR}" stroke-width="7" transform="rotate(-15)"/><ellipse rx="26" ry="7" fill="none" stroke="#ff9af0" stroke-width="3" transform="rotate(-15)"/>${eclat(-26, -14, 5)}${eclat(28, 12, 4)}`,
  Celeste: p => `<path d="M-4 6 C-14 -10 -28 -16 -38 -12 C-30 -8 -34 -2 -28 0 C-34 4 -30 8 -24 8 C-26 12 -16 14 -4 6 Z" fill="#fff" ${S4}/><path d="M4 6 C14 -10 28 -16 38 -12 C30 -8 34 -2 28 0 C34 4 30 8 24 8 C26 12 16 14 4 6 Z" fill="#fff" ${S4}/><circle r="10" fill="#7ff3ff" ${S4}/>${eclat(0, -1, 5)}`,
  Transcendant: p => `<defs>${lin(p, [[0, "#ff7af2"], [0.33, "#ffd86a"], [0.66, "#7affc8"], [1, "#7ab4ff"]], 0, 0, 1, 0)}</defs><path d="M-30 -8 L0 0 L-30 8 Z M30 -8 L0 0 L30 8 Z" fill="url(#${p})" opacity=".85"/><path d="M0 -22 L14 -4 L0 16 L-14 -4 Z" fill="url(#${p})" ${S4}/><path d="M0 -22 L0 16 M-14 -4 H14" stroke="#fff" stroke-width="1.5" opacity=".7"/>`,
  Secret: p => `<path d="M-26 0 C-14 -16 14 -16 26 0 C14 16 -14 16 -26 0 Z" fill="#0a0a0e" ${S4}/><circle r="9" fill="#ff2a4a"/><text y="6" text-anchor="middle" font-family="Fredoka" font-size="17" fill="#0a0a0e">?</text>`,
  Primordial: p => `<defs>${lin(p, [[0, "#ffe06a"], [0.5, "#ff5a00"], [1, "#4a0a00"]])}</defs><path d="M-28 12 L-22 -10 L-12 2 L-6 -22 L0 -4 L6 -22 L12 2 L22 -10 L28 12 Z" fill="url(#${p})" ${S4}/><path d="M-14 8 L-8 -2 L-2 6 M4 6 L10 -4" stroke="#ffe06a" stroke-width="2" fill="none"/>`,
};
const cimier = r => `<svg class="cimier" width="84" height="54" viewBox="-42 -27 84 54">${CIMIERS[r]("cm" + (++_uid))}</svg>`;
