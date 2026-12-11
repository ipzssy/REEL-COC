// Maquettes de la phase 8 : réglages, couleurs de rareté et formules (suite : composants.js, ecrans.js, tutoriel.js). index.html?e=<écran>&f=<format>. Chiffres calculés avec les formules du jeu (Economy, MutationStats).
const Q = new URLSearchParams(location.search), E = Q.get("e") || "hud", F = Q.get("f") || "pc";
document.documentElement.style.fontSize = { pc: 16, con: 20.5, tab: 15, tel: 10.6 }[F] + "px";
document.body.className = F;
const TEL = F == "tel", CON = F == "con", TAB = F == "tab";
const R = Object.fromEntries(D.raretes.map(r => [r.id, r]));
const COUL = { Commun: "#9fb0c2", PeuCommun: "#4cc94c", Rare: "#2f97ee", Epique: "#a45cf2", Legendaire: "#ffab1a", Mythique: "#ff4566", Divin: "#f7dc5c", Cosmique: "#5a49ff", Celeste: "#45dcf0", Transcendant: "#ff6fe6", Secret: "#4a4458", Primordial: "#ff3a0a" };
const FONCE = { Divin: 1, Celeste: 1, Commun: 1, Legendaire: 1, PeuCommun: 1 };
const MUT = { Or: ["#ffc21a", "#3b2200"], Diamant: ["#8fe9ff", "#06344a"], ArcEnCiel: ["linear-gradient(90deg,#d93a3a,#c98a00,#2f9c12,#1b7fd0,#8a3fe0)", "#fff"], Radioactif: ["#9cf01e", "#1d3300"], Galactique: ["#4a35d8", "#fff"], Spectral: ["#c9d6ff", "#1c2350"], Astral: ["#fff1b8", "#5a3a00"] };
const M = Object.fromEntries(D.mutations.map(m => [m.id, m]));
const T = { Petit: 1, Moyen: 1.15, DemiGrand: 1.3, Grand: 1.5, Gros: 1.8 }, TN = { Petit: "Petit", Moyen: "Moyen", DemiGrand: "Demi-grand", Grand: "Grand", Gros: "Gros" };
const VENTE = (1 + 12 * .1) * (1 + 2 * .5) * 1.05; // valeur des orbes niv. 12, Rebirth 2, bonus d'Index
const dr = id => D.dragons[id], lz = id => D.lezards[id];
const vir = s => String(s).replace(".", ",");
function fmt(n) {
  const s = ["", "K", "M", "B", "T"]; let i = 0;
  while (n >= 1000 && i < 4) { n /= 1000; i++; }
  const k = n >= 100 ? 1 : n >= 10 ? 10 : 100;
  return (i ? vir(Math.floor(n * k) / k) : Math.floor(n)) + (i ? " " + s[i] : "");
}
function prod(id, o = {}) {
  const d = dr(id), m = M[o.m || "Normal"];
  const v = Math.floor(d.prod * R[d.r].productionMult * m.mult * T[o.t || "Petit"] * (1 + (d.power + m.powerBonus) / 100) * (1 + ((o.n || 1) - 1) * .12) + .5) * VENTE;
  const sp = d.speed * m.speedMult * (1 + (o.s || 0) * .05), tr = Math.max(1.5, d.trip * 16 / sp);
  return { orbe: v, trajet: tr, min: v * 60 / tr, vit: sp, pui: d.power + m.powerBonus };
}
const cNiv = (id, o) => Math.round(40 * R[dr(id).r].productionMult * T[o.t] * 1.42 ** (o.n - 1)), cVit = (id, o) => Math.round(60 * R[dr(id).r].productionMult * T[o.t] * 1.6 ** (o.s || 0));
