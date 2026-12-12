// Phase 9 V2 : lézards explorateurs (maquettes, rien n'est intégré). Bonus PROVISOIRES issus de tools/simulation_vitesse_v2.py.
const XB = (id, n) => 1 + R[lz(id).r].order * 0.27 + 0.15 * n; // % de vitesse en exploration
const XP = n => Math.floor(1200 * 1.55 ** n); // coût du niveau suivant (pièces, PROVISOIRE)
const EXPL = [["BasilicVeloce", 8], ["SalamandreArdente", 3]];
S.explorateurs = () => {
  const [sel, n] = EXPL[0], x = lz(sel), tot = EXPL.reduce((s, [i, k]) => s + XB(i, k), 0);
  const repos = ["UromastyxDore", "CameleonRieur", "RoiVaran", "CameleonSpectral", "ColleretteOrange", "IguaneBougon", "Lezardeau", "PattesVertes", "GeckoBavard", "CameleonPrisme"];
  const slot = ([i, k], s) => carte(i, { l: 1, sel: s, n: k, bas: `${ic("speed")}+${vir(XB(i, k).toFixed(1))} %`, st: "aspect-ratio:.98" });
  return fen("Lézards", "lizard", ["Récolteurs", "Explorateurs"], `<div class=corps><div class=col style="min-height:0"><div class=lig><h3 style="font-size:1.35rem">Avec moi en exploration</h3>${puce(`Bonus total +${vir(tot.toFixed(1))} % · plafond 12 %`, "speed")}</div>
<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:.85rem;padding:0 1rem">${EXPL.map((e, k) => slot(e, !k)).join("")}<div class=vide><div>${ic("lock", "width:2.4rem;height:2.4rem")}<br>3<sup>e</sup> place<br>${b(piece("250 K"), "v", "", "margin-top:.4rem;min-height:2.6rem")}</div></div></div>
<div class=lig style="font-size:1rem;color:var(--sourd);padding:0 1rem">Ils courent derrière toi dans les biomes. Avec un œuf, leur bonus est réduit de moitié.</div>
<h3 style="font-size:1.35rem">Disponibles</h3>${grille(5, repos.slice(0, TEL ? 5 : 10).map(i => carte(i, { l: 1, st: "aspect-ratio:.98", bas: `${ic("speed")}+${vir(XB(i, 1).toFixed(1))} %` })).join(""))}</div>
<div class=fiche>${vueC(sel, { l: 1 }, TEL ? 6.5 : 14)}<h2 style="font-size:1.55rem">${x.n}</h2><div class=s>Explorateur · niveau ${n} / 20</div>
<div class="puits col" style="padding:.8rem">${stat("speed", "Bonus d'exploration", `+${vir(XB(sel, n).toFixed(2))} % → +${vir(XB(sel, n + 1).toFixed(2))} %`, n * 5, "#12a474")}${TEL ? "" : stat("lizard", "Vitesse de course", vir(x.v), 62, "#f2c200")}</div>
<div class=lig style="gap:.5rem">${b(piece(fmt(XP(n))), "v pl", "", "", "amx")}</div><span class=g1></span><div class=lig style="gap:.5rem">${b("Récolteur", "n pl", "", TEL ? "min-height:2.8rem" : "")}${b("Au repos", "n pl", "", TEL ? "min-height:2.8rem" : "")}</div></div></div>`, { past: 1, a: 1, c: "lezards" });
};
S.explorateurs_hud = () => {
  const tot = EXPL.reduce((s, [i, k]) => s + XB(i, k), 0);
  return hud({ fond: "explorateurs_v2", sans: 1 }) + `<div class="abs plaq" style="right:1.4rem;top:${TEL ? 19.5 : 21.5}rem;padding:.4rem .7rem;border-radius:1.4rem"><div class=lig style="gap:.4rem">${EXPL.map(([i]) => `<img src="${D.pl[i]}" style="width:${TEL ? 3 : 3.6}rem;height:${TEL ? 3 : 3.6}rem;border-radius:50%;border:.18rem solid var(--encre);background:#fff;object-fit:cover">`).join("")}<div><div class=t style="font-size:1.05rem">Explorateurs</div><b class=num style="color:#1d7a0a;font-size:1.15rem">+${vir(tot.toFixed(1))} % ${ic("speed", "width:1.3rem;height:1.3rem")}</b></div></div></div>`;
};
