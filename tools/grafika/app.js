'use strict';
(() => {
const $ = (s, el = document) => el.querySelector(s);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]));
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
let OP = {};

// ---------------------------------------------------------------- opinions
async function loadOp() {
  try { OP = await (await fetch('/api/opinie')).json(); } catch (e) { OP = {}; }
}
let saveTimer = {};
function setOp(id, patch, delay = 0) {
  OP[id] = {...(OP[id] || {}), ...patch};
  clearTimeout(saveTimer[id]);
  saveTimer[id] = setTimeout(async () => {
    const e = OP[id] || {};
    try {
      const r = await fetch('/api/opinie', {method: 'POST', headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({id, choice: e.choice || null, option: e.option || null, note: e.note || null})});
      flash(r.ok ? 'Zapisano' : 'Nie zapisano');
    } catch (err) { flash('Brak połączenia z serwerem'); }
  }, delay);
}
function flash(t) { const s = $('#saved'); s.textContent = t; clearTimeout(flash.t); flash.t = setTimeout(() => s.textContent = '', 1800); }

function feedback(id, choices, opts = {}) {
  const e = OP[id] || {};
  const btns = choices.map(([v, label]) => `<button type="button" data-fb="${id}" data-choice="${v}" aria-pressed="${e.choice === v}">${esc(label)}</button>`).join('');
  return `<div class="fb">${btns ? `<div class="row">${btns}</div>` : ''}
    <textarea data-note="${id}" placeholder="${esc(opts.ph || 'Uwagi (zapisują się same)')}" rows="1">${esc(e.note || '')}</textarea></div>`;
}
document.addEventListener('click', ev => {
  const b = ev.target.closest('[data-fb]');
  if (b) {
    const id = b.dataset.fb, v = b.dataset.choice;
    const cur = (OP[id] || {}).choice;
    setOp(id, {choice: cur === v ? null : v});
    b.parentElement.querySelectorAll('button').forEach(x => x.setAttribute('aria-pressed', x.dataset.choice === (cur === v ? '' : v)));
    return;
  }
  const o = ev.target.closest('[data-opt]');
  if (o && !ev.target.closest('textarea,button')) {
    const id = o.dataset.opt, k = o.dataset.k;
    const cur = (OP[id] || {}).option;
    setOp(id, {option: cur === k ? null : k});
    document.querySelectorAll(`[data-opt="${id}"]`).forEach(x => x.setAttribute('aria-pressed', x.dataset.k === (cur === k ? '' : k)));
  }
});
document.addEventListener('keydown', ev => {
  const o = ev.target.closest && ev.target.closest('[data-opt]');
  if (o && (ev.key === 'Enter' || ev.key === ' ') && ev.target === o) { ev.preventDefault(); o.click(); }
});
document.addEventListener('input', ev => {
  const t = ev.target.closest('[data-note]');
  if (t) setOp(t.dataset.note, {note: t.value}, 700);
});

// ---------------------------------------------------------------- tabs
const TABS = {wygenerowane: renderGen, ikony: renderIcons, skiny: renderSkins, ramki: renderFrames, decyzje: renderDocs, uwagi: renderSummary};
function show(tab) {
  if (!TABS[tab]) tab = 'ikony';
  document.querySelectorAll('.tabs button').forEach(b => b.setAttribute('aria-selected', b.dataset.tab === tab));
  stopAnims();
  TABS[tab]($('#main'));
  if (location.hash !== '#' + tab) history.replaceState(null, '', '#' + tab);
  try { localStorage.setItem('tab', tab); } catch (e) {}
  window.scrollTo(0, 0);
}
document.querySelectorAll('.tabs button').forEach(b => b.onclick = () => show(b.dataset.tab));

// ---------------------------------------------------------------- icons
const VERD = {ok: 'pasuje', powtorka: 'powtórka', zmien: 'do zmiany', brak: 'brak ikony'};
let iconFilter = 'all';
function tileCur(it) {
  return it.obecna ? `<div class="tileimg"><img src="/art/${it.obecna}.png" alt="${esc(it.obecna)}" loading="lazy"></div>`
    : `<div class="tileimg"><span class="glyph">${esc(it.tekst || '?')}</span></div>`;
}
function tileEm(p) { return `<div class="tileimg"><span class="em">${p.e}</span>${p.c ? `<span class="co">${p.c}</span>` : ''}</div>`; }
function renderIcons(el) {
  const all = IKONY.grupy.flatMap(g => g.items);
  const cnt = k => all.filter(i => i.ocena === k).length;
  el.innerHTML = `
  <section class="group">
    <h2>Przegląd ikon</h2>
    <p class="lede">Wszystkie miejsca w grze, w których jest obrazek, z oceną: czy pasuje, czy ta sama ikona znaczy gdzie indziej coś innego, czy trzeba ją zmienić. Propozycje to emoji jako szkic pomysłu. Docelowo każda ikona będzie narysowana w stylu B. Stuknij propozycję, żeby ją wybrać, a przyciskami zostaw obecną albo poproś o inny pomysł.</p>
    <div class="stats"><span><b>${all.length}</b>miejsc</span><span style="color:var(--ok)"><b>${cnt('ok')}</b>pasuje</span><span style="color:var(--rep)"><b>${cnt('powtorka')}</b>powtórka</span><span style="color:var(--chg)"><b>${cnt('zmien')}</b>do zmiany</span><span style="color:var(--none)"><b>${cnt('brak')}</b>brak</span></div>
  </section>
  <section class="group">
    <h2>Arkusz postaci: wspólny wzór dla fabuły i interfejsu</h2>
    <p class="lede">Sceny i portrety (Flux 3) oraz ikony zegarów Dziadek, Babcia i Chronos (Nano Banana) dostaną ten arkusz jako referencję, żeby postacie były te same w całej grze. Powstał w teście 22.11. Od niego zależy reszta, więc warto go zatwierdzić albo poprawić przed produkcją (np. wygląd Chronosa).</p>
    <div class="card"><img src="/postacie/flux3_cast.png" alt="Dziadek, Babcia i Chronos" style="width:100%;max-width:820px;border-radius:10px;display:block"></div>
    ${feedback('postacie', [['tak', 'Zatwierdzam'], ['popraw', 'Do poprawki']], {ph: 'Co zmienić w postaciach (strój, twarz, proporcje, Chronos…)'})}
  </section>
  <section class="group">
    <h2>Zasada: jedno znaczenie, jedna ikona</h2>
    <p class="lede">Najwięcej kłopotu robią ikony, które gra używa do kilku różnych rzeczy: tarcza strzelecka znaczy dziś PERFEKT, Zimną krew, równe 5.00, ŚWIETNIE i Szwajcarską precyzję. Proponuję słownik, którego trzymamy się wszędzie:</p>
    <div class="dict">${IKONY.slownik.map(s => `<div><span class="em">${s.e}${s.c ? `<small>${s.c}</small>` : ''}</span><p><b>${esc(s.pojecie)}</b><span>${esc(s.uwaga)}</span></p></div>`).join('')}</div>
    ${feedback('ico:slownik', [['tak', 'Słownik OK'], ['zmien', 'Do poprawki']], {ph: 'Uwagi do słownika'})}
  </section>
  <div class="filters" role="group" aria-label="Filtr">
    ${[['all', 'Wszystkie'], ['todo', 'Do zmiany i powtórki'], ['ok', 'Tylko pasujące']].map(([k, l]) => `<button class="chip" data-filter="${k}" aria-pressed="${iconFilter === k}">${l}</button>`).join('')}
  </div>
  ${IKONY.grupy.map(g => `<section class="group">
    <h2>${esc(g.tytul)}</h2>${g.intro ? `<p class="lede">${esc(g.intro)}</p>` : ''}
    <div class="icons">${g.items.filter(visible).map(iconCard).join('') || '<p class="lede">Nic w tym filtrze.</p>'}</div>
  </section>`).join('')}`;
  el.querySelectorAll('[data-filter]').forEach(b => b.onclick = () => { iconFilter = b.dataset.filter; renderIcons(el); });
}
function visible(it) {
  if (iconFilter === 'todo') return it.ocena !== 'ok';
  if (iconFilter === 'ok') return it.ocena === 'ok';
  return true;
}
const VC = {ok: 'var(--ok)', powtorka: 'var(--rep)', zmien: 'var(--chg)', brak: 'var(--none)'};
function iconCard(it) {
  const id = 'ico:' + it.id, e = OP[id] || {};
  const props = it.prop || [];
  const multi = props.length > 1;
  const propHtml = props.map((p, i) => {
    const k = String.fromCharCode(65 + i);
    return `<div class="prop" role="button" tabindex="0" data-opt="${id}" data-k="${k}" aria-pressed="${e.option === k}">${tileEm(p)}<span class="lbl">${multi ? `<span class="k">${k}</span> ` : ''}${esc(p.t)}</span></div>`;
  }).join('');
  const choices = props.length ? [['zostaw', 'Zostaw obecną'], ['inny', 'Inny pomysł']] : [['zmien', 'Jednak zmień']];
  return `<article class="ico" style="--vc:${VC[it.ocena]}">
    <div class="head"><div><b>${esc(it.gdzie)}</b>${it.znaczy ? `<div class="mean">${esc(it.znaczy)}</div>` : ''}</div><span class="pill v-${it.ocena}">${VERD[it.ocena]}</span></div>
    <div class="pair">${tileCur(it)}${props.length ? `<span class="arrow">→</span>${propHtml}` : ''}</div>
    ${it.dlaczego ? `<p class="why">${esc(it.dlaczego)}</p>` : ''}
    ${feedback(id, choices)}
  </article>`;
}

// ---------------------------------------------------------------- skins
const TIERN = {zwykla: 'Zwykła', rzadka: 'Rzadka', epicka: 'Epicka', legendarna: 'Legendarna'};
const LEG = {ok: 'legalnie OK', ostroznie: 'ostrożnie'};
function genThumb(path) {
  if (!path) return '';
  const [file, cell] = path.split('#');
  let style = `background-image:url('/gen/${file}');background-size:contain;background-position:center`;
  if (cell !== undefined) {
    const i = +cell, c = i % 3, r = Math.floor(i / 3);
    style = `background-image:url('/gen/${file}');background-size:300% 200%;background-position:${c * 50}% ${r * 100}%`;
  }
  return `<div class="genimg" style="${style}" title="Szkic wygenerowany wcześniej (płatny)"><span>szkic AI</span></div>`;
}
function optCard(slotId, o, chosen, single) {
  const rows = [['Nawiązanie', o.nawiazanie], ['Spoczynek', o.spoczynek], ['PERFEKT', o.perfekt], ['Pudło', o.pudlo], ['Ruch', o.ruch]]
    .filter(r => r[1]).map(([a, b]) => `<dt>${a}</dt><dd>${esc(b)}</dd>`).join('');
  return `<div class="opt" role="button" tabindex="0" data-opt="${slotId}" data-k="${o.k || 'tak'}" aria-pressed="${chosen === (o.k || 'tak')}">
    <div class="vis"><canvas data-sketch='${esc(JSON.stringify(o.s || {}))}' width="300" height="300"></canvas>${genThumb(o.gen)}</div>
    <h3>${single ? '' : `<span class="pill" style="background:var(--ink)">${o.k}</span>`}${esc(o.nazwa)} <span class="pill t-${o.tier}">${TIERN[o.tier]}</span> <span class="pill l-${o.legal}">${LEG[o.legal]}</span></h3>
    ${o.za ? `<p class="meta"><b>Za co:</b> ${esc(o.za)}</p>` : ''}
    <dl>${rows}</dl>
    ${o.uwaga ? `<p class="note">${esc(o.uwaga)}</p>` : ''}
    ${o.legalNota ? `<p class="note">⚖ ${esc(o.legalNota)}</p>` : ''}
  </div>`;
}
function renderSkins(el) {
  const sk = SKINY;
  const paths = sk.sciezki.map(p => {
    const slots = sk.miejsca.filter(m => m.sciezka === p.id);
    return `<section class="path"><h2>${esc(p.nazwa)} <span class="lede" style="font-size:14px;font-weight:400">${esc(p.opis)}</span></h2>
      ${slots.map(m => {
        const id = 'skin:' + m.id, e = OP[id] || {};
        const single = m.opcje.length === 1;
        return `<div class="slot">
          <div class="meta"><b>Za co:</b> ${esc(m.za)} · <b>Dziś:</b> ${esc(m.dzis)}${single ? '' : ' · <b>Stuknij wariant, który wolisz</b>'}</div>
          <div class="opts">${m.opcje.map(o => optCard(id, o, e.option, single)).join('')}</div>
          ${feedback(id, single ? [['tak', 'Tak'], ['popraw', 'Do poprawki'], ['inny', 'Inny pomysł']] : [['popraw', 'Do poprawki'], ['inny', 'Żaden, inny pomysł']])}
        </div>`;
      }).join('')}</section>`;
  }).join('');
  el.innerHTML = `
  <section class="group">
    <h2>Skiny tarcz: szkic do wyboru</h2>
    <p class="lede">Miejsca i warunki są z docs/17 (5 ścieżek, 17 tarcz) plus finał fabuły. Przy wielu miejscach są dwa warianty, stuknij lepszy. Szkice obok opisów to uproszczone rysunki z kodu (emoji udają malowane elementy). Tam, gdzie wcześniej powstał płatny szkic AI, jest obok. Nic nowego nie było generowane.</p>
    <div class="tiers">${sk.tiery.map(t => `<div class="tier" style="--c:var(--${t.id})"><b>${t.nazwa}</b><br>${esc(t.co)}</div>`).join('')}</div>
    <p class="lede">Wszystkie skiny zmieniają tylko wygląd. Zasady: efekty nie zasłaniają cyfr; w trybie Na ślepo nic nie zależy od czasu rundy; ograniczony ruch wyłącza animacje.</p>
  </section>
  ${rarityLadder(sk)}
  ${paths}
  <section class="path" ${sk.decyzje.length ? '' : 'hidden'}><h2>Decyzja: stare tarcze z pieczęci</h2>
    ${sk.decyzje.map(d => {
      const id = 'skin:' + d.id, e = OP[id] || {};
      return `<div class="slot"><p>${esc(d.pytanie)}</p><div class="opts">${d.opcje.map(o => `<div class="opt" role="button" tabindex="0" data-opt="${id}" data-k="${o.k}" aria-pressed="${e.option === o.k}"><h3><span class="pill" style="background:var(--ink)">${o.k}</span></h3><p>${esc(o.t)}</p></div>`).join('')}</div>${feedback(id, [])}</div>`;
    }).join('')}
  </section>
  <section class="path"><h2>Na później: ścieżka Osiągnięcia <span class="lede" style="font-size:14px;font-weight:400">Pomysły z popkultury powiązane z konkretnymi osiągnięciami. Docs/17 widzi tę ścieżkę po premierze.</span></h2>
    <div class="later">${sk.pozniej.map(o => {
      const id = 'skin:' + o.id, e = OP[id] || {};
      return `<div class="slot">${optCard(id, o, e.option, true)}${feedback(id, [['tak', 'Tak'], ['moze', 'Może'], ['nie', 'Nie']])}</div>`;
    }).join('')}</div>
  </section>
  <section class="path"><h2>Czego nie robimy</h2><div class="card"><ul class="nolist">${sk.nie.map(n => `<li>${esc(n)}</li>`).join('')}</ul></div></section>
  <section class="path"><h2>Motywy sezonowe</h2><p class="lede">${esc(sk.motywy.intro)}</p>
    <div class="themes">${sk.motywy.lista.map(m => `<div><b>${m.e} ${esc(m.n)}</b>${esc(m.t)}</div>`).join('')}</div>
    ${feedback('skin:motywy', [['tak', 'Kierunek OK'], ['popraw', 'Do poprawki']], {ph: 'Uwagi do motywów'})}
  </section>`;
  startSketches(el);
}

// Rozkład rzadkości: wybrany wariant na każdej ścieżce, w kolejności zdobywania.
// Zasada (1.12): na jednej ścieżce rzadkość nie spada.
const TIER_RANK = {zwykla: 0, rzadka: 1, epicka: 2, legendarna: 3};
function rarityLadder(sk) {
  const tierName = id => (sk.tiery.find(t => t.id === id) || {}).nazwa || id;
  const rows = sk.sciezki.map(p => {
    let prev = -1;
    const steps = sk.miejsca.filter(m => m.sciezka === p.id).map(m => {
      const pick = (OP['skin:' + m.id] || {}).option;
      const o = m.opcje.find(x => x.k === pick) || m.opcje[0];
      const r = TIER_RANK[o.tier], drop = r < prev;
      prev = Math.max(prev, r);
      return `<span class="step${drop ? ' drop' : ''}" title="${esc(m.za)}"><span class="pill t-${o.tier}">${tierName(o.tier)}</span> ${esc(o.nazwa)}${drop ? (m.spadekOk ? ' <b>▼ świadomie</b>' : ' <b>▼ spadek</b>') : ''}<small>${esc(m.za)}</small></span>`;
    });
    return `<div class="ladder"><b>${esc(p.nazwa)}</b><div class="steps">${steps.join('<span class="arrow">→</span>')}</div></div>`;
  }).join('');
  const later = sk.pozniej.map(o => `<span class="step"><span class="pill t-${o.tier}">${tierName(o.tier)}</span> ${esc(o.nazwa)}<small>${esc(o.za)}</small></span>`).join('');
  return `<section class="path"><h2>Rozkład rzadkości</h2>
    <p class="lede">Twoje wybrane warianty w kolejności zdobywania. Zasady z 1.12: na jednej ścieżce rzadkość nie spada (wyjątek: legendarny Przedwieczny w środku fabuły, zostawiony świadomie); legendarne na końcu dużych ścieżek; łatwe albo przypadkowe osiągnięcia dają rzadkie, nie epickie; w pierwszym tygodniu najwyżej kilka skinów.</p>
    <div class="card ladders">${rows}<div class="ladder"><b>Osiągnięcia (po premierze)</b><div class="steps">${later}</div></div></div>
  </section>`;
}

// ---------------------------------------------------------------- sketch renderer
let anims = [], rafId = 0;
function stopAnims() { cancelAnimationFrame(rafId); anims = []; }
function startSketches(root) {
  const io = 'IntersectionObserver' in window ? new IntersectionObserver(es => es.forEach(en => en.target._vis = en.isIntersecting), {rootMargin: '100px'}) : null;
  root.querySelectorAll('canvas[data-sketch]').forEach(cv => {
    let spec = {};
    try { spec = JSON.parse(cv.dataset.sketch); } catch (e) {}
    cv._vis = !io; if (io) io.observe(cv);
    anims.push({cv, spec, ctx: cv.getContext('2d')});
  });
  const t0 = performance.now();
  const loop = now => {
    const t = reduce ? 0 : (now - t0) / 1000;
    for (const a of anims) if (a.cv._vis || !a.drawn) { drawSketch(a.ctx, a.cv.width, a.spec, t); a.drawn = true; }
    rafId = requestAnimationFrame(loop);
  };
  rafId = requestAnimationFrame(loop);
}
const P2 = Math.PI * 2;
function drawSketch(x, S, s, t) {
  x.setTransform(1, 0, 0, 1, 0, 0); x.clearRect(0, 0, S, S);
  const d = s.d || [], has = k => d.includes(k);
  const R = S * 0.27, c = {x: S / 2, y: S * 0.55};
  x.save();
  if (has('wobble')) { x.translate(c.x, c.y + R); x.rotate(Math.sin(t * 1.6) * 0.12); x.translate(-c.x, -c.y - R); }
  // --- behind the dial
  if (has('tentacles')) for (let i = 0; i < 4; i++) {
    const a = [-0.3, 0.6, 2.5, 3.4][i] + Math.sin(t * 1.3 + i) * 0.1;
    x.strokeStyle = '#4B3168'; x.lineWidth = R * 0.16; x.lineCap = 'round';
    x.beginPath(); const bx = c.x + Math.cos(a) * R * 1.05, by = c.y + Math.sin(a) * R * 1.05;
    x.moveTo(bx, by); x.quadraticCurveTo(bx + Math.cos(a + 0.6) * R * 0.7, by + Math.sin(a + 0.6) * R * 0.7, bx + Math.cos(a - 0.2) * R * 0.95, by + Math.sin(a - 0.2) * R * 0.95); x.stroke();
  }
  if (has('cup')) { x.fillStyle = '#F4F0EA'; x.strokeStyle = '#8C7A66'; x.lineWidth = 2; x.beginPath(); x.ellipse(c.x, c.y + R * 0.08, R * 1.42, R * 1.32, 0, 0, P2); x.fill(); x.stroke();
    x.lineWidth = R * 0.14; x.strokeStyle = '#F4F0EA'; x.beginPath(); x.arc(c.x + R * 1.18, c.y, R * 0.28, -1.2, 1.2); x.stroke(); }
  if (has('pumpkin')) { x.fillStyle = '#E8761E'; for (let i = -2; i <= 2; i++) { x.beginPath(); x.ellipse(c.x + i * R * 0.32, c.y, R * 0.75, R * 1.3, 0, 0, P2); x.fill(); }
    x.strokeStyle = '#3E7A2A'; x.lineWidth = R * 0.12; x.beginPath(); x.moveTo(c.x, c.y - R * 1.25); x.quadraticCurveTo(c.x + R * 0.1, c.y - R * 1.6, c.x + R * 0.35, c.y - R * 1.6); x.stroke(); }
  if (has('ears')) for (const sx of [-1, 1]) { const tw = Math.sin(t * 2 + sx) * 0.08; x.save(); x.translate(c.x + sx * R * 0.45, c.y - R * 0.85); x.rotate(sx * 0.25 + tw);
    x.fillStyle = s.rim || '#ccc'; x.beginPath(); x.ellipse(0, -R * 0.55, R * 0.2, R * 0.6, 0, 0, P2); x.fill(); x.fillStyle = '#F6B7C6'; x.beginPath(); x.ellipse(0, -R * 0.55, R * 0.1, R * 0.45, 0, 0, P2); x.fill(); x.restore(); }
  if (has('wings')) for (const sx of [-1, 1]) { const fl = Math.sin(t * 3) * 0.12; x.save(); x.translate(c.x + sx * R * 1.05, c.y - R * 0.25); x.rotate(sx * (0.2 + fl)); x.scale(sx, 1);
    x.fillStyle = '#FFF8EC'; x.strokeStyle = '#B79A6A'; x.lineWidth = 2; for (let i = 0; i < 3; i++) { x.beginPath(); x.ellipse(R * 0.35, -R * 0.1 + i * R * 0.17, R * 0.42 - i * R * 0.08, R * 0.11, -0.3, 0, P2); x.fill(); x.stroke(); } x.restore(); }
  if (has('roof')) { x.fillStyle = '#6A4424'; x.beginPath(); x.moveTo(c.x - R * 1.45, c.y - R * 0.55); x.lineTo(c.x, c.y - R * 1.6); x.lineTo(c.x + R * 1.45, c.y - R * 0.55); x.closePath(); x.fill(); }
  if (has('cones')) for (const sx of [-1, 1]) { const sw = Math.sin(t * 1.4 + sx) * R * 0.06; x.strokeStyle = '#6B5A3A'; x.lineWidth = 1.5; x.beginPath(); x.moveTo(c.x + sx * R * 0.4, c.y + R); x.lineTo(c.x + sx * R * 0.4 + sw, c.y + R * 1.5); x.stroke();
    x.fillStyle = '#7A4A1E'; x.beginPath(); x.ellipse(c.x + sx * R * 0.4 + sw, c.y + R * 1.62, R * 0.12, R * 0.2, 0, 0, P2); x.fill(); }
  if (has('bells')) for (const sx of [-1, 1]) { x.fillStyle = '#D9A21F'; x.beginPath(); x.arc(c.x + sx * R * 0.62, c.y - R * 1.02, R * 0.32, Math.PI, 0); x.fill(); }
  if (has('pendulum')) { const a = Math.sin(t * 2.2) * 0.3; x.save(); x.translate(c.x, c.y + R * 0.95); x.rotate(a); x.strokeStyle = '#8C6A2A'; x.lineWidth = 2; x.beginPath(); x.moveTo(0, 0); x.lineTo(0, R * 0.6); x.stroke(); x.fillStyle = '#D9A21F'; x.beginPath(); x.arc(0, R * 0.68, R * 0.14, 0, P2); x.fill(); x.restore(); }
  if (has('laurel')) { x.fillStyle = '#7FA04A'; for (let i = 0; i < 14; i++) { const a = Math.PI * 0.15 + i / 13 * Math.PI * 0.7; for (const sx of [-1, 1]) { x.save(); x.translate(c.x + sx * Math.cos(a) * R * 1.2, c.y + Math.sin(a) * R * 1.2); x.rotate(sx * a); x.beginPath(); x.ellipse(0, 0, R * 0.12, R * 0.05, 0, 0, P2); x.fill(); x.restore(); } } }
  if (has('eggcup')) { x.fillStyle = '#E1A21A'; x.beginPath(); x.moveTo(c.x - R * 0.9, c.y + R * 0.5); x.quadraticCurveTo(c.x, c.y + R * 1.7, c.x + R * 0.9, c.y + R * 0.5); x.fill(); x.fillRect(c.x - R * 0.5, c.y + R * 1.35, R, R * 0.18); }
  // --- face
  const f = s.f || ['#fff', '#eee'];
  const g = x.createRadialGradient(c.x, c.y - R * 0.2, R * 0.1, c.x, c.y, R * 1.05);
  g.addColorStop(0, f[0]); g.addColorStop(1, f[1] || f[0]);
  x.fillStyle = g; x.beginPath(); x.arc(c.x, c.y, R, 0, P2); x.fill();
  x.save(); x.beginPath(); x.arc(c.x, c.y, R, 0, P2); x.clip();
  if (has('grain')) { x.strokeStyle = 'rgba(90,52,16,.25)'; x.lineWidth = 1.2; for (let i = 1; i < 8; i++) { x.beginPath(); x.ellipse(c.x - R * 0.2, c.y + R * 0.1, R * 0.16 * i, R * 0.12 * i, 0, 0, P2); x.stroke(); } }
  if (has('dots')) { x.fillStyle = '#2F5DA8'; for (let i = 0; i < 24; i++) { const a = i * P2 / 24; x.beginPath(); x.arc(c.x + Math.cos(a) * R * 0.9, c.y + Math.sin(a) * R * 0.9, i % 2 ? R * 0.015 : R * 0.03, 0, P2); x.fill(); } }
  if (has('checker')) { const n = 8, w = R * 2 / n; for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) if ((i + j) % 2) { x.fillStyle = 'rgba(43,45,66,.08)'; x.fillRect(c.x - R + i * w, c.y - R + j * w, w, w); } }
  if (has('crack')) { x.strokeStyle = 'rgba(43,45,66,.6)'; x.lineWidth = 1.5; x.beginPath(); x.moveTo(c.x - R * 0.9, c.y - R * 0.5); x.lineTo(c.x - R * 0.4, c.y - R * 0.2); x.lineTo(c.x - R * 0.5, c.y + R * 0.3); x.moveTo(c.x - R * 0.4, c.y - R * 0.2); x.lineTo(c.x + R * 0.1, c.y - R * 0.6); x.lineTo(c.x + R * 0.5, c.y - R * 0.9); x.stroke();
    x.globalAlpha = .4 + .3 * Math.sin(t * 2); x.strokeStyle = '#fff'; x.stroke(); x.globalAlpha = 1; }
  if (has('runes')) { x.strokeStyle = 'rgba(244,235,216,.35)'; x.lineWidth = 1.2; x.beginPath(); x.arc(c.x, c.y, R * 0.82, 0, P2); x.stroke(); for (let i = 0; i < 12; i++) { const a = i * P2 / 12; x.save(); x.translate(c.x + Math.cos(a) * R * 0.82, c.y + Math.sin(a) * R * 0.82); x.rotate(a); x.strokeRect(-3, -3, 6, 6); x.restore(); } }
  if (has('keyhole')) { const gl = .5 + .5 * Math.sin(t * 1.5); x.fillStyle = `rgba(255,220,140,${.25 + .4 * gl})`; x.beginPath(); x.arc(c.x, c.y - R * 0.55, R * 0.12, 0, P2); x.fill(); x.beginPath(); x.moveTo(c.x - R * 0.06, c.y - R * 0.5); x.lineTo(c.x + R * 0.06, c.y - R * 0.5); x.lineTo(c.x + R * 0.1, c.y - R * 0.3); x.lineTo(c.x - R * 0.1, c.y - R * 0.3); x.fill(); }
  if (has('bubbles')) for (let i = 0; i < 8; i++) { const p = (t * 0.25 + i / 8) % 1; x.strokeStyle = `rgba(200,255,250,${.6 * (1 - p)})`; x.lineWidth = 1.2; x.beginPath(); x.arc(c.x + Math.sin(i * 2.3 + t) * R * 0.6, c.y + R - p * R * 2, 2 + (i % 3), 0, P2); x.stroke(); }
  if (has('sand')) for (const sx of [-1, 1]) { const p = (t * 0.2) % 1; x.fillStyle = '#E2B85A'; x.beginPath(); x.moveTo(c.x + sx * R * 0.75, c.y + R * 0.6); x.lineTo(c.x + sx * R * 0.55, c.y + R * 0.6); x.lineTo(c.x + sx * R * 0.65, c.y + R * (0.6 - 0.35 * p)); x.fill(); }
  if (has('cloud') && has('cup')) { /* drawn later on rim */ }
  x.restore();
  // --- ring
  const ring = R * 0.085, inner = R - ring * 1.3;
  x.lineWidth = ring; x.strokeStyle = 'rgba(0,0,0,.12)'; x.beginPath(); x.arc(c.x, c.y, inner, 0, P2); x.stroke();
  x.strokeStyle = '#4FA3FF'; x.beginPath(); x.arc(c.x, c.y, inner, -Math.PI / 2, -Math.PI / 2 + P2 * 0.68); x.stroke();
  if (has('gears')) for (let i = 0; i < 6; i++) { const a = i * P2 / 6 + 0.3, gx = c.x + Math.cos(a) * R * 0.98, gy = c.y + Math.sin(a) * R * 0.98, gr = R * (i % 2 ? 0.17 : 0.22); gear(x, gx, gy, gr, (i % 2 ? -1 : 1) * t * 0.8, '#C9A23A'); }
  // --- rim
  x.lineWidth = R * (s.rw || 0.11); x.strokeStyle = s.rim || '#2B2D42'; x.beginPath(); x.arc(c.x, c.y, R * 1.04, 0, P2); x.stroke();
  if (has('rivets')) { x.fillStyle = '#8C6414'; for (let i = 0; i < 12; i++) { const a = i * P2 / 12; x.beginPath(); x.arc(c.x + Math.cos(a) * R * 1.04, c.y + Math.sin(a) * R * 1.04, R * 0.03, 0, P2); x.fill(); } }
  if (has('glint')) { const p = ((t * 0.35) % 1.6) - 0.3; x.save(); x.beginPath(); x.arc(c.x, c.y, R * 1.1, 0, P2); x.arc(c.x, c.y, R * 0.98, 0, P2, true); x.clip(); x.fillStyle = 'rgba(255,255,255,.75)'; x.translate(c.x - R * 1.2 + p * R * 2.4, c.y); x.rotate(0.5); x.fillRect(-R * 0.08, -R * 1.5, R * 0.16, R * 3); x.restore(); }
  if (has('coil')) { x.strokeStyle = '#B98A2A'; x.lineWidth = 2; const br = 1 + Math.sin(t * 2) * 0.015; x.beginPath(); for (let a = 0; a < P2 * 1.0; a += 0.05) { const rr = R * (1.2 + 0.07 * Math.sin(a * 18)) * br; const px = c.x + Math.cos(a) * rr, py = c.y + Math.sin(a) * rr; a ? x.lineTo(px, py) : x.moveTo(px, py); } x.closePath(); x.stroke(); }
  if (has('reddot')) { x.fillStyle = '#D62828'; x.beginPath(); x.arc(c.x, c.y + R * 0.6, R * 0.07, 0, P2); x.fill(); }
  if (has('band')) { x.save(); x.beginPath(); x.rect(c.x - R * 1.3, c.y - R * 0.75, R * 2.6, R * 0.42); x.fillStyle = '#B5523B'; x.fill(); x.strokeStyle = '#7A2E1E'; x.lineWidth = 1.5; x.stroke();
    x.strokeStyle = '#3B1A10'; x.lineWidth = 2; for (const sx of [-1, 1]) { x.beginPath(); x.arc(c.x + sx * R * 0.38, c.y - R * 0.56, R * 0.13, 0.2, Math.PI - 0.2); x.stroke(); }
    const fl = Math.sin(t * 4) * 0.25; x.fillStyle = '#B5523B'; for (const k of [0, 1]) { x.save(); x.translate(c.x + R * 0.9, c.y - R * 0.62); x.rotate(-0.6 + k * 0.5 + fl * (k ? -1 : 1)); x.fillRect(0, -R * 0.07, R * 0.6, R * 0.14); x.restore(); } x.restore(); }
  if (has('cloud')) { const dx = Math.sin(t * 0.5) * R * 0.15; x.fillStyle = '#E3E7EE'; x.strokeStyle = '#8C96A6'; x.lineWidth = 1.5;
    for (const [ox, oy, rr] of [[-0.3, 0, .3], [0, -0.12, .36], [0.32, 0, .28]]) { x.beginPath(); x.arc(c.x - R * 0.35 + dx + ox * R, c.y - R * 1.05 + oy * R, rr * R, 0, P2); x.fill(); x.stroke(); }
    x.fillStyle = '#FFC300'; x.beginPath(); x.arc(c.x + R * 0.35 + dx, c.y - R * 1.25, R * 0.18, 0, P2); x.fill(); }
  if (has('steam')) { x.strokeStyle = 'rgba(255,255,255,.7)'; x.lineWidth = 2; for (let i = 0; i < 2; i++) { x.beginPath(); for (let k = 0; k < 20; k++) { const yy = c.y - R * 0.2 - k * R * 0.05, xx = c.x + R * 0.6 + i * R * 0.25 + Math.sin(k * 0.5 + t * 2 + i) * R * 0.07; k ? x.lineTo(xx, yy) : x.moveTo(xx, yy); } x.stroke(); } }
  if (has('fuse')) { x.strokeStyle = '#7A5A3A'; x.lineWidth = 3; x.beginPath(); x.moveTo(c.x + R * 0.25, c.y - R * 1.05); x.quadraticCurveTo(c.x + R * 0.5, c.y - R * 1.55, c.x + R * 0.85, c.y - R * 1.45); x.stroke();
    x.fillStyle = '#222'; x.fillRect(c.x + R * 0.08, c.y - R * 1.18, R * 0.34, R * 0.2); const sp = .6 + .4 * Math.sin(t * 20); x.fillStyle = '#FFD23C'; for (let i = 0; i < 6; i++) { const a = i * P2 / 6 + t * 5; x.beginPath(); x.arc(c.x + R * 0.85 + Math.cos(a) * R * 0.08 * sp, c.y - R * 1.45 + Math.sin(a) * R * 0.08 * sp, 2, 0, P2); x.fill(); } }
  if (has('tag')) { const a = Math.sin(t * 1.5) * 0.25; x.save(); x.translate(c.x + R * 1.08, c.y - R * 0.2); x.rotate(a); x.strokeStyle = '#8C7A66'; x.lineWidth = 1; x.beginPath(); x.moveTo(0, 0); x.lineTo(0, R * 0.35); x.stroke(); x.fillStyle = '#F2E2C2'; x.fillRect(-R * 0.14, R * 0.35, R * 0.28, R * 0.4); x.restore(); }
  if (has('slot')) { x.fillStyle = '#5A1E30'; x.fillRect(c.x - R * 0.3, c.y - R * 1.12, R * 0.6, R * 0.08); }
  if (has('lid')) { x.fillStyle = s.rim || '#8C6414'; x.beginPath(); x.ellipse(c.x - R * 0.9, c.y - R * 1.0, R * 0.6, R * 0.55, -0.7, 0, P2); x.fill(); x.fillStyle = 'rgba(255,255,255,.25)'; x.beginPath(); x.ellipse(c.x - R * 0.9, c.y - R * 1.0, R * 0.42, R * 0.38, -0.7, 0, P2); x.fill(); }
  if (has('chain')) { const sw = Math.sin(t * 1.5) * R * 0.15; x.strokeStyle = '#B88A20'; x.lineWidth = 2; x.setLineDash([4, 3]); x.beginPath(); x.moveTo(c.x + R * 0.7, c.y - R * 0.85); x.quadraticCurveTo(c.x + R * 1.6 + sw, c.y + R * 0.4, c.x + R * 0.6 + sw, c.y + R * 1.5); x.stroke(); x.setLineDash([]); }
  if (has('loupe')) { const p = Math.sin(t * 0.8); x.strokeStyle = '#3E2A14'; x.lineWidth = R * 0.07; const lx = c.x + R * 0.9 + p * R * 0.1, ly = c.y - R * 0.85; x.beginPath(); x.arc(lx, ly, R * 0.3, 0, P2); x.stroke(); x.fillStyle = 'rgba(180,220,255,.35)'; x.fill(); x.beginPath(); x.moveTo(lx + R * 0.21, ly + R * 0.21); x.lineTo(lx + R * 0.45, ly + R * 0.45); x.stroke(); }
  if (has('pages')) { x.fillStyle = '#fff'; x.strokeStyle = '#B5523B'; x.lineWidth = 2; x.fillRect(c.x - R * 0.45, c.y - R * 1.45, R * 0.9, R * 0.55); x.strokeRect(c.x - R * 0.45, c.y - R * 1.45, R * 0.9, R * 0.55); x.fillStyle = '#B5523B'; x.fillRect(c.x - R * 0.45, c.y - R * 1.45, R * 0.9, R * 0.14);
    x.fillStyle = '#2B2D42'; x.font = `800 ${R * 0.3}px Nunito,sans-serif`; x.textAlign = 'center'; x.textBaseline = 'middle'; x.fillText(String(new Date().getDate()), c.x, c.y - R * 1.1); }
  if (has('petals')) for (let i = 0; i < 5; i++) { const p = (t * 0.3 + i / 5) % 1; x.fillStyle = `rgba(240,120,150,${1 - p})`; x.beginPath(); x.ellipse(c.x - R + i * R * 0.5 + Math.sin(t + i) * 6, c.y - R * 1.1 + p * R * 2.5, 3, 5, t + i, 0, P2); x.fill(); }
  if (has('flaps')) { x.fillStyle = '#C9A06A'; x.strokeStyle = '#7A5530'; x.lineWidth = 1.5; for (const sx of [-1, 1]) { x.beginPath(); x.moveTo(c.x + sx * R * 0.2, c.y - R * 1.0); x.lineTo(c.x + sx * R * 1.1, c.y - R * 1.35); x.lineTo(c.x + sx * R * 1.0, c.y - R * 0.75); x.closePath(); x.fill(); x.stroke(); } }
  if (has('blades')) { const p = (Math.sin(t * 1.2) + 1) / 2; x.fillStyle = '#C9CED6'; x.save(); x.translate(c.x + R * 0.9, c.y - R * 0.6); x.rotate(-0.9 - p * 0.3); x.fillRect(0, -R * 0.06, R * 0.7, R * 0.12); x.restore(); }
  if (has('key')) { x.save(); x.translate(c.x + R * 1.25, c.y); x.rotate(t * 1.5); x.fillStyle = '#C9A23A'; x.fillRect(-R * 0.04, -R * 0.25, R * 0.08, R * 0.5); x.beginPath(); x.arc(0, -R * 0.25, R * 0.12, 0, P2); x.arc(0, R * 0.25, R * 0.12, 0, P2); x.fill(); x.restore(); }
  if (has('smoke')) for (let i = 0; i < 4; i++) { const p = (t * 0.2 + i / 4) % 1; x.fillStyle = `rgba(200,200,210,${.25 * (1 - p)})`; x.beginPath(); x.arc(c.x - R * 0.5 + i * R * 0.35, c.y - R * 1.2 - p * R * 0.8, R * (0.1 + p * 0.2), 0, P2); x.fill(); }
  if (has('sparks')) if (Math.sin(t * 3) > 0.7) { x.strokeStyle = '#7FE9FF'; x.lineWidth = 2; x.beginPath(); x.moveTo(c.x - R * 1.1, c.y - R * 0.6); x.lineTo(c.x - R * 0.9, c.y - R * 0.75); x.lineTo(c.x - R * 1.05, c.y - R * 0.85); x.lineTo(c.x - R * 0.85, c.y - R * 1.0); x.stroke(); }
  // --- digits
  x.fillStyle = s.dig || '#2B2D42'; x.font = `800 ${R * 0.42}px "Paytone One",Nunito,sans-serif`; x.textAlign = 'center'; x.textBaseline = 'middle';
  if (has('lcd')) x.font = `700 ${R * 0.42}px ui-monospace,monospace`;
  x.fillText('5.00', c.x, c.y + R * 0.04);
  // --- emoji placeholders
  for (const [ch, ang, dist, size, an] of (s.e || [])) {
    const a = ang * Math.PI / 180; let px = c.x + Math.cos(a) * R * dist, py = c.y + Math.sin(a) * R * dist, sc = 1, rot = 0;
    if (an === 'bob' || an === 'breathe') py += Math.sin(t * 2 + ang) * R * 0.04;
    if (an === 'sway') rot = Math.sin(t * 1.5 + ang) * 0.15;
    if (an === 'flick') sc = 1 + Math.sin(t * 13 + ang) * 0.05;
    if (an === 'peek') py -= Math.max(0, Math.sin(t * 1.2 + ang)) * R * 0.15;
    if (an === 'flap') { px += Math.sin(t * 1.3 + ang) * R * 0.2; sc = 1 + Math.sin(t * 9) * 0.08; }
    if (an === 'flip') rot = Math.floor(t / 2.5) % 2 ? Math.PI : 0;
    if (an === 'roll') rot = t;
    x.save(); x.translate(px, py); x.rotate(rot); x.scale(sc, sc); x.font = `${R * size * 2}px "Noto Color Emoji","Apple Color Emoji","Segoe UI Emoji",sans-serif`; x.fillText(ch, 0, 0); x.restore();
  }
  x.restore();
}
function gear(x, gx, gy, r, rot, col) {
  x.save(); x.translate(gx, gy); x.rotate(rot); x.fillStyle = col; x.strokeStyle = 'rgba(0,0,0,.35)'; x.lineWidth = 1; x.beginPath();
  for (let i = 0; i < 16; i++) { const a = i * P2 / 16, rr = i % 2 ? r : r * 0.78; x.lineTo(Math.cos(a) * rr, Math.sin(a) * rr); }
  x.closePath(); x.fill(); x.stroke(); x.fillStyle = 'rgba(0,0,0,.25)'; x.beginPath(); x.arc(0, 0, r * 0.3, 0, P2); x.fill(); x.restore();
}

// ---------------------------------------------------------------- frames
function renderFrames(el) {
  const fr = [
    ['zablokowana', '#B8B0A4', '#EDE7DE', '', 'locked'],
    ['brąz', '#B5713A', '#F6E2CC', '★'],
    ['srebro', '#9AA3B0', '#EEF1F5', '★★'],
    ['złoto', '#E0A800', '#FFF3C4', '★★★'],
    ['platyna', '#6FB7C9', '#E6F7FB', '★★★★'],
    ['mistrz', '#E08A00', '', '★★★★★', 'master'],
  ];
  const badge = (icon, f) => `<div class="frame"><div class="badge ${f[4] || ''}" style="--fc:${f[1]};--fbg:${f[2] || '#FFF4C2'}"><img src="/art/${icon}.png" alt=""></div><span class="stars" style="--fc:${f[1]}">${f[3] || '·'}</span>${f[0]}</div>`;
  el.innerHTML = `
  <section class="group"><h2>Ramki poziomów</h2>
    <p class="lede">Osiągnięcia z progami (100, 1000, 10 000 PERFEKTÓW…), perki z poziomami (Pamięć mięśniowa I–III) i mistrzostwo zegarów mają tę samą ikonę i różną ramkę. Ramki rysuje kod, więc potrzeba ok. 25 ikon zamiast setek. Gwiazdki stoją pod ikoną i się nie kręcą. Najwyższy poziom ma tylko błysk przelatujący po ramce i delikatną poświatę.</p>
  </section>
  <div class="card"><div class="frames">${fr.map(f => badge('bullseye', f)).join('')}</div></div>
  <div class="card"><p class="lede" style="margin-bottom:10px">Ten sam pomysł na perku z poziomami i na mistrzostwie zegara:</p><div class="frames">${[fr[1], fr[2], fr[3]].map(f => badge('brain', f)).join('')}${[fr[1], fr[3], fr[5]].map(f => badge('cuckoo', f)).join('')}</div></div>
  ${feedback('ramki', [['tak', 'Tak, tak zostaje'], ['popraw', 'Do poprawki']], {ph: 'Uwagi do ramek (kolory, gwiazdki, animacja mistrza)'})}`;
}

// ---------------------------------------------------------------- docs
async function renderDocs(el) {
  el.innerHTML = '<p class="lede">Wczytuję…</p>';
  let md = '';
  try { md = await (await fetch('/docs/19-grafika-decyzje.md')).text(); } catch (e) { md = 'Nie udało się wczytać docs/19-grafika-decyzje.md'; }
  el.innerHTML = `<p class="lede">Plik <code>docs/19-grafika-decyzje.md</code> w repo: wszystkie dotychczasowe decyzje o stylu, modelach, budżecie i zasadach.</p><div class="md">${mdToHtml(md)}</div>`;
}
function mdToHtml(md) {
  const inline = s => esc(s).replace(/`([^`]+)`/g, '<code>$1</code>').replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>').replace(/\[([^\]]+)\]\(([^)]+)\)/g, '$1');
  const out = []; const lines = md.split('\n'); let i = 0;
  while (i < lines.length) {
    const l = lines[i];
    if (/^\|/.test(l)) { const rows = []; while (i < lines.length && /^\|/.test(lines[i])) { if (!/^\|[\s-|]+\|$/.test(lines[i])) rows.push(lines[i].slice(1, -1).split('|').map(c => inline(c.trim()))); i++; }
      out.push('<table>' + rows.map((r, k) => '<tr>' + r.map(c => k ? `<td>${c}</td>` : `<th>${c}</th>`).join('') + '</tr>').join('') + '</table>'); continue; }
    if (/^- /.test(l)) { const items = []; while (i < lines.length && /^(- |  )/.test(lines[i])) { if (/^- /.test(lines[i])) items.push(lines[i].slice(2)); else items[items.length - 1] += ' ' + lines[i].trim(); i++; }
      out.push('<ul>' + items.map(x => `<li>${inline(x)}</li>`).join('') + '</ul>'); continue; }
    if (/^### /.test(l)) out.push(`<h3>${inline(l.slice(4))}</h3>`);
    else if (/^## /.test(l)) out.push(`<h2>${inline(l.slice(3))}</h2>`);
    else if (/^# /.test(l)) out.push(`<h1>${inline(l.slice(2))}</h1>`);
    else if (l.trim()) { let p = l; while (i + 1 < lines.length && lines[i + 1].trim() && !/^(#|- |\|)/.test(lines[i + 1])) { p += ' ' + lines[++i]; } out.push(`<p>${inline(p)}</p>`); }
    i++;
  }
  return out.join('');
}

// ---------------------------------------------------------------- summary
function renderSummary(el) {
  const names = {};
  IKONY.grupy.forEach(g => g.items.forEach(it => names['ico:' + it.id] = 'Ikona: ' + it.gdzie));
  SKINY.miejsca.forEach(m => names['skin:' + m.id] = 'Skin: ' + m.opcje.map(o => o.nazwa).join(' / ') + ' (' + m.za + ')');
  SKINY.pozniej.forEach(o => names['skin:' + o.id] = 'Na później: ' + o.nazwa);
  names['skin:stare6'] = 'Decyzja: stare tarcze z pieczęci'; names['skin:motywy'] = 'Motywy sezonowe'; names['ico:slownik'] = 'Słownik ikon'; names['ramki'] = 'Ramki osiągnięć'; names['postacie'] = 'Arkusz postaci';
  [window.PARTIA1, window.PARTIA2, window.PARTIA3, window.PARTIA4, window.PARTIA5, window.PARTIA6, window.PARTIA7].filter(Boolean).flatMap(P => P.pozycje).forEach(p => names['gen:' + p.id] = 'Wygenerowane ' + p.nr + ': ' + p.tytul);
  const ch = {zostaw: 'zostaw obecną', inny: 'inny pomysł', zmien: 'zmień', tak: 'tak', popraw: 'do poprawki', moze: 'może', nie: 'nie'};
  const keys = Object.keys(OP).filter(k => OP[k] && (OP[k].choice || OP[k].option || OP[k].note));
  el.innerHTML = `<section class="group"><h2>Twoje wybory</h2><p class="lede">${keys.length ? `Zapisane na komputerze w <code>tools/grafika/opinie.json</code>. Claude czyta je przy produkcji.` : 'Jeszcze nic nie wybrano.'}</p>
    <div class="sum">${keys.sort().map(k => { const e = OP[k]; return `<div><b>${esc(names[k] || k.replace(/^plansza:/, 'Plansza testowa: '))}</b>${e.option ? `wariant ${esc(e.option)} ` : ''}${e.choice ? `· ${esc(ch[e.choice] || e.choice)} ` : ''}${e.note ? `· „${esc(e.note)}”` : ''}</div>`; }).join('')}</div></section>`;
}

// ---------------------------------------------------------------- wygenerowane (partie)
function renderGen(el) {
  // najnowsza partia na górze
  el.innerHTML = [window.PARTIA7, window.PARTIA6, window.PARTIA5, window.PARTIA4, window.PARTIA3, window.PARTIA2, window.PARTIA1].filter(Boolean).map(genBatch).join('');
}
// szkic skina przed generowaniem: sam opis do akceptacji
function sketchCard(p, P) {
  const row = (k, v) => v ? `<p class="why"><b>${k}:</b> ${esc(v)}</p>` : '';
  const O = '/out/' + (P.katalog || 'partia1') + '/';
  const orgs = [p.org, p.org2, p.org3, p.org4].filter(Boolean).map(o => `<a href="${O}${o}.png" target="_blank" rel="noopener"><img class="org" src="${O}${o}.png" alt="Oryginał ${esc(o)}" loading="lazy"></a>`).join('');
  const cuts = (p.cut || []).map(c => `<figure><div class="chk"><img src="${O}cut/${c}.png" alt="${esc(c)}" loading="lazy"></div><figcaption>${esc(c.replace(/_/g, ' '))}</figcaption></figure>`).join('');
  return `<article class="slot gen">
    <h3><span class="pill" style="background:var(--ink)">${p.nr}</span> ${esc(p.tytul)} <span class="lede" style="font-size:13px;font-weight:400">${esc(p.za)}${p.koszt ? ' · $' + p.koszt.toFixed(3) : ''}</span></h3>
    ${orgs ? `<div class="orgs">${orgs}</div>` : ''}
    ${p.plansza ? `<p><a class="btn" href="plansza.html#${p.plansza}">Otwórz na planszy testowej →</a></p>` : ''}
    ${cuts ? `<div class="cuts">${cuts}</div>` : ''}
    ${row('Ramka', p.ramka)}
    <p class="why"><b>Arkusz części (3×2):</b> ${p.czesci.map(esc).join(' · ')}</p>
    ${row('Spoczynek', p.spoczynek)}${row('PERFEKT', p.perfekt)}${row('ŚWIETNIE', p.swietnie)}${row('DOBRZE', p.dobrze)}${row('Pudło', p.pudlo)}${row('Równe 5.00', p.rowne + ' Do tego wspólne złote cyfry z błyskiem i akord.')}${row('Mnożnik', p.mnoznik)}${row('Złota Sekunda i Szał', p.zlota)}${row('Dźwięki', p.dzwieki)}${row('Na ślepo', p.naslepo)}
    ${p.ryzyko ? `<p class="why" style="border-left:3px solid var(--accent);padding-left:8px"><b>Na co uważać:</b> ${esc(p.ryzyko)}</p>` : ''}
    ${feedback('gen:' + p.id, p.org ? [['tak', 'Przyjmuję'], ['popraw', 'Do poprawki'], ['nie', 'Od nowa']] : [['tak', 'Generuj tak'], ['popraw', 'Zmień pomysł'], ['nie', 'Od nowa']])}
  </article>`;
}
function genBatch(P) {
  const O = '/out/' + (P.katalog || 'partia1') + '/', CUT = O + 'cut/';
  if (P.szkic) return `<section class="group"><h2>Partia ${P.nr}: ${P.rodzaj || 'skiny epickie'}</h2><p class="lede">${esc(P.opis)}</p></section>` + P.pozycje.map(p => sketchCard(p, P)).join('');
  const cards = P.pozycje.map(p => {
    const id = 'gen:' + p.id;
    const orgs = [p.org, p.org2, p.org3, p.org4].filter(Boolean).map(o => `<a href="${O}${o}.png" target="_blank" rel="noopener"><img class="org" src="${O}${o}.png" alt="Oryginał ${esc(o)}" loading="lazy"></a>`).join('');
    const cuts = p.cut.map((c, i) => `<figure><div class="chk${p.duze ? ' big' : ''}"><img src="${CUT}${c}.png" alt="${esc(c)}" loading="lazy"></div><figcaption>${esc((p.nazwy || [])[i] || c.replace(/_/g, ' '))}</figcaption></figure>`).join('');
    return `<article class="slot gen">
      <h3><span class="pill" style="background:var(--ink)">${p.nr}</span> ${esc(p.tytul)} <span class="lede" style="font-size:13px;font-weight:400">$${p.koszt.toFixed(3)}</span></h3>
      <div class="orgs">${orgs}</div>
      ${p.plansza ? `<p><a class="btn" href="plansza.html#${p.plansza}">Otwórz na planszy testowej →</a></p>` : ''}
      <div class="cuts${p.duze ? ' big' : ''}">${cuts}</div>
      ${p.zmiany ? `<p class="why" style="border-left:3px solid var(--accent);padding-left:8px"><b>${esc(P.zmianyNaglowek || 'Poprawione po Twoich uwagach')}:</b> ${esc(p.zmiany)}</p>` : ''}
      <p class="why"><b>Co wyszło:</b> ${esc(p.dobre)}</p>
      ${p.uwagi ? `<p class="why"><b>Uwagi:</b> ${esc(p.uwagi)}</p>` : ''}
      ${feedback(id, [['tak', 'Przyjmuję'], ['popraw', 'Do poprawki'], ['nie', 'Od nowa']])}
    </article>`;
  }).join('');
  return `<section class="group">
    <h2>Wygenerowane: partia ${P.nr || 1}</h2>
    <p class="lede">${P.opis ? esc(P.opis) + ' ' : 'Wzorce stylu interfejsu (Nano Banana 2.1). '}Razem $${P.koszt.toFixed(2)}. Plan wszystkich partii: <a href="/docs/20-grafika-plan.md" target="_blank">docs/20</a>. Oryginały z modelu są u góry każdej karty (stuknij, żeby powiększyć), pod nimi wycięte elementy na szachownicy, żeby było widać przezroczystość. Skiny przetestujesz na <a href="plansza.html">planszy</a>.</p>
  </section>${cards}`;
}

// ---------------------------------------------------------------- boot
(async () => {
  await loadOp();
  let start = location.hash.slice(1);
  if (!TABS[start]) { try { start = localStorage.getItem('tab') || 'ikony'; } catch (e) { start = 'ikony'; } }
  show(start);
  addEventListener('hashchange', () => show(location.hash.slice(1)));
})();
})();
