// Skiny legendarne z partii 6 (docs/20, szkice: dane_partia6.js) na planszy testowej.
// Te same haki co w skiny5.js (back, overFace, bezel, front, result, xf, box), dopisywane do SKINY5.
// Legendarna = epicka + postać z minami, mnożnik widać na skinie, własna Złota Sekunda i Szał, własne dźwięki.
// Dodatkowe elementy mają wyglądać na część zegara (lekcja z tacki Zegara szachowego): macki
// obejmują pierścień (część za ramką, koniec na przodzie, z cieniem), Chronos wychyla się zza
// koperty, skrzydła wyrastają zza wieńca, talerzyk stoi przy ramce i rzuca cień.
(() => {
  if (!window.SKINY5) return;
  const clamp = q => Math.max(0, Math.min(1, q));
  const easeOut = q => 1 - Math.pow(1 - clamp(q), 3);
  const easeIn = q => Math.pow(clamp(q), 3);
  const easeInOut = q => { q = clamp(q); return q < .5 ? 4 * q * q * q : 1 - Math.pow(-2 * q + 2, 3) / 2; };
  const easeOutBack = (q, s = 1.7) => { q = clamp(q) - 1; return 1 + (s + 1) * q * q * q + s * q * q; };
  const wobble = (t, f = 14, d = 6) => t < 0 ? 0 : Math.exp(-d * t) * Math.cos(f * t);
  const cyc = (now, per, dur, ph = 0) => { const e = ((now + ph) % per + per) % per; return e < dur ? e / dur : -1; };
  const S6 = {};
  const st6 = id => S6[id] || (S6[id] = {});
  const idle = a => !a.st.reduce && !a.hid;

  function part(a, n, x, y, h, rot = 0, alpha = 1, ax = .5, ay = .5, sx = 1, sy = 1) {
    const i = a.IMG[n]; if (!a.ok(i) || alpha <= 0) return;
    const H = h * a.R, W = H * i.naturalWidth / i.naturalHeight, c = a.ctx;
    c.save(); c.globalAlpha *= Math.min(1, alpha); c.translate(a.C + x * a.R, a.CY + y * a.R); c.rotate(rot); c.scale(sx, sy);
    c.drawImage(i, -W * ax, -H * ay, W, H); c.restore();
  }
  // mina postaci z płynną zmianą (krótkie przenikanie i małe „pac” przy zmianie)
  function face(s, now, want) {
    if (s.cur !== want) { s.prev = s.cur; s.cur = want; s.swap = now; }
    const q = clamp((now - (s.swap ?? -9)) / .14);
    return {cur: s.cur, prev: q < 1 ? s.prev : null, q, pop: 1 + .04 * Math.sin(q * Math.PI)};
  }
  // własne cząstki (bąbelki, okruszki), w promieniach od środka tarczy
  function stepParts(s, a, dt) {
    s.p = (s.p || []).filter(p => (p.age += dt) < p.life);
    for (const p of s.p) {
      if (p.age < 0) continue;
      p.x += p.vx * dt; p.y += p.vy * dt; p.vy += (p.g || 0) * dt;
      const k = p.age / p.life, wob = p.wob ? Math.sin(p.age * 6 + p.ph) * p.wob : 0;
      part(a, p.n, p.x + wob, p.y, p.h * (p.grow ? .6 + .4 * clamp(p.age / .3) : 1), p.rot ? p.age * p.rot : 0, Math.min(1, (1 - k) * 2.5) * (p.alpha || 1));
    }
  }
  const skins = [], hooks = {};
  const add = (skin, hook) => { skins.push(Object.assign({tier: 'legendarna', p: 6}, skin)); hooks[skin.id] = hook; };

  // ------------------------------------------------------------ 6.1 Przedwieczny
  // Głowa wyrasta zza ramki z lewej góry (rysowana za ramką i tarczą, więc broda z macek chowa się
  // za pierścieniem). Mnożnik: dodatkowe macki obejmujące pierścień (×2 jedna ... ×5 cztery).
  // Macka sięga zza zegara jak we wzorze: słup schowany za tarczą i pierścieniem, zgięcie wystaje
  // za zewnętrzny brzeg, koniec leży na przodzie pierścienia z cieniem. Nie wchodzi na pasek (r ≥ 1,0).
  const PRZ_HEAD = {x: -1.32, y: -.92, h: 1.45};
  const PRZ_SLOTS = [15, 62, -32, 108];   // kąty dodatkowych macek (stopnie, 0 = w prawo, zgodnie z zegarem)
  const PRZ_TOP = 1.5, PRZ_H = .95, PRZ_SPLIT = .47;   // zgięcie tuż za zewnętrznym brzegiem (1,37); lewa część obrazka = koniec (przód)
  const PRZ_EYES = [[.37, .43], [.63, .43]];   // oczy w ułamkach obrazka głowy
  // atrament: losowo obok tarczy albo na pierścieniu (środek plamy r ≥ 1,22, więc nie sięga paska ani cyfr)
  const PRZ_INK = [{x: 1.5, y: 1.0}, {x: 1.0, y: .72}, {x: .62, y: 1.06}, {x: 1.17, y: -.36}, {x: -.35, y: 1.18}];
  function przHead(a, hd) {
    for (const [n, al] of hd.list) {
      const i = a.IMG['prz_glowa_' + n]; if (!a.ok(i)) continue;
      part(a, 'prz_glowa_' + n, hd.x, hd.y, PRZ_HEAD.h * i.naturalHeight / 389 * hd.pop, hd.rot, al, .5, .45);
    }
  }
  // głowa na osobnej warstwie z miękkim przejściem: od linii pod oczami macki stopniowo wychodzą
  // na przód pierścienia (bez twardej krawędzi i bez cienia wzdłuż cięcia)
  function przHeadSoft(a, hd, s) {
    const R = a.R, L = s.soft || (s.soft = document.createElement('canvas'));
    let lw = 0, lh = 0;
    const items = hd.list.map(([n, al]) => { const i = a.IMG['prz_glowa_' + n]; if (!a.ok(i)) return null; const H = PRZ_HEAD.h * i.naturalHeight / 389 * hd.pop * R, W = H * i.naturalWidth / i.naturalHeight; lw = Math.max(lw, W); lh = Math.max(lh, H); return [i, al, W, H]; }).filter(Boolean);
    if (!items.length) return;
    lw = Math.ceil(lw) + 4; lh = Math.ceil(lh) + 4;
    if (L.width !== lw || L.height !== lh) { L.width = lw; L.height = lh; }
    const lc = L.getContext('2d'); lc.clearRect(0, 0, lw, lh);
    for (const [i, al, W, H] of items) { lc.globalAlpha = al; lc.drawImage(i, lw / 2 - W / 2, lh * .45 - H * .45, W, H); }
    lc.globalAlpha = 1; lc.globalCompositeOperation = 'destination-in';
    const g = lc.createLinearGradient(0, lh * .56, 0, lh * .8);
    g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(.5, 'rgba(0,0,0,.65)'); g.addColorStop(1, 'rgba(0,0,0,1)');
    lc.fillStyle = g; lc.fillRect(0, 0, lw, lh); lc.globalCompositeOperation = 'source-over';
    const c = a.ctx; c.save(); c.translate(a.C + hd.x * R, a.CY + hd.y * R); c.rotate(hd.rot); c.drawImage(L, -lw / 2, -lh * .45); c.restore();
  }
  function przTent(a, i, k, front) {
    const s = st6('przedwieczny'), now = a.now, img = a.IMG[k.n || 'prz_macka1']; if (!a.ok(img)) return;
    const th = PRZ_SLOTS[i] * Math.PI / 180, out = k.out;   // out: 0 = na miejscu, 1 = schowana za zegarem
    const r0 = PRZ_TOP - out * .55, H = PRZ_H * a.R, W = H * img.naturalWidth / img.naturalHeight;
    const fast = a.st.frenzy ? 3 : 1;
    const sway = idle(a) ? Math.sin(now * 1.3 * fast + i * 1.7) * .05 * fast : 0;
    const c = a.ctx; c.save();
    c.globalAlpha *= front ? clamp(1 - out * 2) : 1;
    c.translate(a.C + Math.cos(th) * r0 * a.R, a.CY + Math.sin(th) * r0 * a.R);   // wierzchołek zawinięcia
    c.rotate(th + Math.PI / 2);   // góra obrazka (zgięcie) na zewnątrz
    // kołysanie wokół podstawy (dół obrazka), wierzchołek na górze
    c.translate(0, H); c.rotate(sway); c.translate(0, -H);
    c.beginPath();
    if (front) c.rect(-W * .5 - 2, -2, W * PRZ_SPLIT + 2, H + 4); else c.rect(-W * .5 + W * PRZ_SPLIT, -2, W, H + 4);
    c.clip();
    if (front) { c.shadowColor = 'rgba(10,20,30,.45)'; c.shadowBlur = a.R * .05; c.shadowOffsetX = a.R * .015; c.shadowOffsetY = a.R * .03; }
    c.drawImage(img, -W * .5, 0, W, H);
    c.restore();
  }
  add({id: 'przedwieczny', name: 'Przedwieczny', bezel: 'prz_ramka', face: ['#1F6E7C', '#0B2733'], dig: '#E6FFFB',
    d: {spoczynek: 'Przedwieczny drzemie za ramką, a macki z jego głowy zwisają na pierścień: głowa unosi się i opada w oddechu, macki lekko falują, co kilka sekund z boku ulatuje bąbelek.', perfekt: 'Mruży oczy z satysfakcją, głęboki pomruk, kilka złotych bąbelków.', great: 'Wychyla się zza ramki z otwartymi oczami, mruczy i znowu zasypia.', good: 'Chrapnięcie: głowa drgnie, ulatuje jeden bąbelek.', pudlo: 'Gniew: czerwone oczy, macka uderza w ramkę, cały zegar się trzęsie, atrament chlapie w losowe miejsca (obok tarczy albo na pierścieniu, nigdy na cyfry) i po chwili znika.', exact: 'Złota mina z koralową koroną, macki unoszą cały zegar i opuszczają, po bokach lecą w górę złote bąbelki.', blind: 'Śpi, oddech, macki i bąbelki stoją.', mult: 'Dodatkowe macki obejmują pierścień: ×2 jedna, ×3 dwie, ×4 trzy, ×5 cztery. Nowa wsuwa się zza ramki, przy pudle wszystkie dodatkowe się chowają.', gold: 'Złota Sekunda: budzi się, oczy świecą na złoto. Szał: macki falują szybko, bąbelki lecą strumieniem.'}}, {
    box: [-2.0, 1.85, -1.9, 1.8],
    // wybrane 2.12: cała głowa przed ramką (poza tarczą). Pozostałe zostają w kodzie: ?wersja=pop / cut / za
    wer0: 'przed',
    result(kind, now, a) {
      const s = st6('przedwieczny'), snd = a.st.sound;
      s.ev = {k: kind === 'early' ? 'miss' : kind, at: now}; s.snd = {};
      const bub = (n, gold, opt = {}) => { for (let i = 0; i < n; i++) s.p.push(Object.assign({n: gold ? 'prz_babel_zloty' : 'prz_babel', x: 1.25 + Math.random() * .35, y: -.4 + Math.random() * .6, vx: .05, vy: -.5 - Math.random() * .3, h: .1 + Math.random() * .08, wob: .04, ph: Math.random() * 6, age: -i * .12, life: 1.6, grow: 1}, opt)); };
      s.p = s.p || [];
      if (kind === 'exact') {
        for (let i = 0; i < 22; i++) { const L = i % 2 ? 1 : -1; s.p.push({n: 'prz_babel_zloty', x: L * (1.55 + Math.random() * .35), y: 1.7, vx: 0, vy: -1.6 - Math.random() * .6, h: .1 + Math.random() * .1, wob: .06, ph: Math.random() * 6, age: -.3 - i * .07, life: 2.2, grow: 1}); }
        if (snd) { a.tone(60, .9, 'sawtooth', .05, 40); [523, 659, 784].forEach((f, i) => setTimeout(() => a.tone(f * 2, .2, 'sine', .04), 300 + i * 120)); }
      } else if (kind === 'perfect') { bub(5, true); if (snd) a.tone(75, .6, 'sawtooth', .05, 20); }
      else if (kind === 'great') { bub(1, false); if (snd) a.tone(90, .35, 'sawtooth', .035, 10); }
      else if (kind === 'good') { bub(1, false); if (snd) a.noise(.28, .12, 260); }
      else if (kind === 'miss' || kind === 'early') {
        if (snd) setTimeout(() => { a.noise(.3, .4, 380); a.tone(55, .3, 'square', .06); }, 300);
        // jedna albo dwie plamy w losowych miejscach (obok i/lub na pierścieniu)
        const pick = PRZ_INK.map((p, i) => [Math.random(), i]).sort((x, y) => x[0] - y[0]).slice(0, Math.random() < .4 ? 2 : 1);
        s.ink = pick.map(([, i], j) => ({...PRZ_INK[i], rot: Math.random() * 6, d: j * .12, sc: .5 + Math.random() * .12}));
      }
    },
    xf(now) {
      const e = st6('przedwieczny').ev; if (!e) return null;
      const t = now - e.at;
      if (e.k === 'miss') { const q = t - .3; return q > 0 && q < .8 ? {dx: .06 * wobble(q, 30, 6), rot: .025 * wobble(q, 24, 6)} : null; }
      if (e.k === 'exact') {   // macki unoszą zegar: przysiad, uniesienie, opuszczenie z dobiciem
        if (t < .25) return {dy: .04 * easeOut(t / .25), sy: 1 - .03 * easeOut(t / .25)};
        if (t < .8) { const q = easeOut((t - .25) / .55); return {dy: .04 - .26 * q, rot: .02 * Math.sin(q * Math.PI)}; }
        if (t < 1.5) return {dy: -.22 + .01 * Math.sin((t - .8) * 6)};
        const q = t - 1.5; if (q < .35) return {dy: -.22 * (1 - easeIn(q / .35))};
        const k = q - .35; return k < .6 ? {sy: 1 - .03 * wobble(k, 18, 7), dy: .01 * Math.max(0, wobble(k, 18, 7))} : null;
      }
      if (e.k === 'good') return t < .3 ? {dy: -.012 * Math.sin(t / .3 * Math.PI)} : null;
      return null;
    },
    back(a) {
      const s = st6('przedwieczny'), now = a.now, e = s.ev, t = e ? now - e.at : 99;
      // macki dla mnożnika: wsuwają się po kolei, chowają razem przy resecie
      const want = Math.max(0, Math.min(4, Math.floor(a.st.mult + 1e-6) - 1));
      s.t = s.t || [0, 1, 2, 3].map(() => ({on: 0, at: -9}));
      s.t.forEach((k, i) => { const on = i < want ? 1 : 0; if (k.on !== on) { k.on = on; k.at = now + (on ? i * .12 * (e && e.k === 'exact' && t < .1 ? 1 : 0) : 0); if (on && a.st.sound) setTimeout(() => a.tone(140, .12, 'sine', .04, -60), 0); } });
      s.t.forEach((k, i) => {
        const q = now - k.at;
        k.out = k.on ? (q < 0 ? 1 : 1 - easeOutBack(q / .45)) : easeIn(q / .3);
        if (k.out < 1) przTent(a, i, k, false);
      });
      // głowa: mina, oddech, przy zmianie małe „pac”
      let want2 = 'sleep';
      if (a.st.golden) want2 = 'alert'; else if (a.st.frenzy) want2 = 'watch';
      if (e) {
        if (e.k === 'exact' && t < 3.2) want2 = 'gold';
        else if (e.k === 'perfect' && t < 1.8) want2 = 'pleased';
        else if (e.k === 'great' && t < 1.3) want2 = 'watch';
        else if (e.k === 'miss' && t < 1.8) want2 = 'wrath';
      }
      if (a.hid) want2 = 'sleep';
      const f = face(s, now, want2);
      const br = idle(a) ? Math.sin(now * 1.5) * .025 : 0;
      const jolt = e && e.k === 'good' && t < .35 ? -.06 * Math.sin(t / .35 * Math.PI) : 0;
      const wr = e && e.k === 'miss' && t < 1.2 ? .04 * wobble(t - .3, 26, 5) : 0;
      // ŚWIETNIE: wychyla się zza ramki (wyżej i bliżej), patrzy, wraca do drzemki
      const lift = e && e.k === 'great' && t < 1.3 ? (t < .3 ? easeOutBack(t / .3) : t > .95 ? 1 - easeInOut((t - .95) / .35) : 1) : 0;
      // zapamiętane do front(): macki z głowy rysowane jeszcze raz na przodzie pierścienia
      s.hd = {x: PRZ_HEAD.x + .1 * lift, y: PRZ_HEAD.y + br + jolt - .16 * lift, rot: -.12 + wr + .08 * lift, pop: f.pop * (1 + .04 * lift), list: (f.prev ? [[f.prev, 1 - f.q], [f.cur, f.q]] : [[f.cur, 1]])};
      przHead(a, s.hd);
      // Złota Sekunda: złota poświata oczu (kod)
      if ((a.st.golden || (e && e.k === 'exact' && t < 3.2)) && !a.hid) {
        const c = a.ctx, R = a.R, pulse = a.st.reduce ? 1 : .8 + .2 * Math.sin(now * 5);
        for (const [ex, ey] of PRZ_EYES) {
          const x = a.C + (PRZ_HEAD.x + (ex - .5) * PRZ_HEAD.h * .72) * R, y = a.CY + (PRZ_HEAD.y + br + (ey - .45) * PRZ_HEAD.h) * R;
          const g = c.createRadialGradient(x, y, 0, x, y, R * .16);
          g.addColorStop(0, `rgba(255,215,80,${.75 * pulse})`); g.addColorStop(1, 'rgba(255,215,80,0)');
          c.save(); c.globalCompositeOperation = 'lighter'; c.fillStyle = g; c.fillRect(x - R * .2, y - R * .2, R * .4, R * .4); c.restore();
        }
      }
    },
    front(a) {
      const s = st6('przedwieczny'), now = a.now, e = s.ev, t = e ? now - e.at : 99;
      const dt = Math.min(.05, Math.max(0, now - (s.last || now))); s.last = now;
      (s.t || []).forEach((k, i) => { if (k.out < 1) przTent(a, i, k, true); });
      // macki z głowy (poniżej oczu) zwisają na przód pierścienia, z cieniem; nigdy do środka tarczy (r < 1,02)
      // wersje do porównania (2.12): pop = miękkie przejście, cut = twarde cięcie (poprzednia),
      // za = cała głowa za ramką, przed = cała głowa przed ramką (poza tarczą)
      const ver = a.st.wer.przedwieczny || 'przed';
      if (s.hd && ver !== 'za') {
        const c = a.ctx, R = a.R;
        c.save(); c.beginPath(); c.rect(0, 0, a.S, a.S); c.arc(a.C, a.CY, R * 1.02, 0, Math.PI * 2, true); c.clip('evenodd');
        if (ver === 'cut') { const cut = a.CY + (s.hd.y + .2 * PRZ_HEAD.h) * R; c.beginPath(); c.rect(0, cut, a.S, a.S); c.clip(); }
        c.shadowColor = 'rgba(5,15,25,.4)'; c.shadowBlur = R * .05; c.shadowOffsetX = R * .012; c.shadowOffsetY = R * .025;
        if (ver === 'pop') przHeadSoft(a, s.hd, s); else przHead(a, s.hd);
        c.restore();
      }
      // pudło: macka unosi się (wyprzedzenie) i uderza w prawy górny bok pierścienia
      if (e && e.k === 'miss' && t < 1.5) {
        let rot;
        if (t < .22) rot = -.55 * easeOut(t / .22);
        else if (t < .3) rot = -.55 + .55 * easeIn((t - .22) / .08);
        else rot = .05 * wobble(t - .3, 20, 6);
        const al = t > 1.1 ? 1 - (t - 1.1) / .4 : clamp(t / .1);
        const c = a.ctx; c.save(); c.shadowColor = 'rgba(10,20,30,.45)'; c.shadowBlur = a.R * .05; c.shadowOffsetY = a.R * .03;
        part(a, 'prz_macka_cios', 1.75, -1.95, 1.35, Math.PI / 4 + rot, al, .3, .02);
        c.restore();
        if (t > .3 && !s.snd.ink) { s.snd.ink = 1; }
      }
      // atrament obok tarczy (nigdy na cyfrach), znika po chwili
      if (e && e.k === 'miss' && t > .3 && t < 2.8) for (const k of s.ink || []) {
        const q = t - .3 - k.d; if (q < 0) continue;
        const sc = easeOutBack(q / .25), al = q > 2 ? 1 - (q - 2) / .5 : 1;
        part(a, 'prz_atrament', k.x, k.y, k.sc * sc, k.rot, al * .95);
      }
      // bąbelki w spoczynku i w Szale
      if (idle(a)) {
        const per = a.st.frenzy ? .18 : 3.4;
        if (now - (s.lastB || 0) > per) {
          s.lastB = now; s.p = s.p || [];
          s.p.push({n: 'prz_babel', x: 1.3 + Math.random() * .3, y: -.2 + Math.random() * .5, vx: .03, vy: -.35 - Math.random() * .2, h: .07 + Math.random() * .06, wob: .03, ph: Math.random() * 6, age: 0, life: 1.8, grow: 1, alpha: .9});
          if (!a.st.frenzy && a.st.sound) a.tone(520, .05, 'sine', .015, 200);
        }
      }
      stepParts(s, a, dt);
    },
  });

  // ------------------------------------------------------------ 6.2 Punkt piąta
  // Złoty zegarek Chronosa: skrzydła zza wieńca (machają wokół nasady), klepsydra na koronce
  // (osobny element: przesypuje się powoli, w spoczynku co ok. 40 s sama się przewraca, przy PERFEKCIE
  // pełny obrót), Chronos z filiżanką wychyla się zza koperty z prawej góry (dół postaci znika za
  // wieńcem i miękko przechodzi w przezroczystość), talerzyk z sernikiem przy prawym dolnym brzegu.
  // Mnożnik: kawałki sernika (×1 okruszki, ×2..×4 kawałki, ×5 cały sernik).
  const PUN_WING = {x: 1.3, y: -.45, h: 1.75};
  const PUN_CHR = {x: 1.28, y: -.82, h: 1.75};
  const PUN_PLATE = {x: 1.6, y: 1.55, h: .6};
  // kawałki na talerzu: obrazek (1–4), przesunięcie, przekrzywienie, skala; każdy trochę inaczej
  const SLICES = [{n: 3, dx: -.44, dy: .01, r: -.1, s: 1}, {n: 1, dx: -.15, dy: .045, r: .07, s: .95}, {n: 4, dx: .15, dy: -.02, r: -.05, s: 1.03}, {n: 2, dx: .45, dy: .035, r: .12, s: .97}];
  // kolejność po skosie (tył-lewo, przód-prawo, tył-prawo, przód-lewo), żeby przy 2 kawałkach talerz nie był pusty z przodu
  const SLICES2 = [{n: 3, dx: -.24, dy: -.07, r: -.08, s: .95}, {n: 2, dx: .26, dy: .08, r: -.07, s: 1}, {n: 4, dx: .2, dy: -.08, r: .06, s: .97}, {n: 1, dx: -.3, dy: .07, r: .1, s: 1.02}];
  const EAT = .45;   // sekundy na zjedzenie jednego kawałka przy pudle
  // sernik krojony na ćwiartki: elipsa wierzchu i wysokość boku w ułamkach obrazka pun_sernik
  const CAKE = {cx: .5, cy: .336, rx: .478, ry: .295, dh: .336};
  function drawCake(a, x, y, h, frac, rot = 0) {
    const i = a.IMG.pun_sernik; if (!a.ok(i) || frac <= 0) return;
    const R = a.R, H = h * R, W = H * i.naturalWidth / i.naturalHeight, c = a.ctx;
    if (frac >= .999) { part(a, 'pun_sernik', x, y, h, rot); return; }
    const s = st6('punkt'), L = s.cake || (s.cake = document.createElement('canvas'));
    const lw = Math.ceil(W) + 4, lh = Math.ceil(H) + 4; if (L.width !== lw || L.height !== lh) { L.width = lw; L.height = lh; }
    const lc = L.getContext('2d'); lc.setTransform(1, 0, 0, 1, 2, 2); lc.clearRect(-2, -2, lw, lh);
    const cx = CAKE.cx * W, cy = CAKE.cy * H, rx = CAKE.rx * W, ry = CAKE.ry * H, dh = CAKE.dh * H;
    // zostaje wycinek od s0 do s1 (kąty elipsy, y w dół); brakujące ćwiartki są z przodu
    const s0 = Math.PI / 2 + (1 - frac) * Math.PI, s1 = s0 + frac * 2 * Math.PI;
    const P = (t, d = 0) => [cx + rx * Math.cos(t), cy + ry * Math.sin(t) + d];
    const arc = (d, rev) => { const pts = []; for (let k = 0; k <= 40; k++) pts.push(P(s0 + (s1 - s0) * (rev ? 1 - k / 40 : k / 40), d)); return pts; };
    const poly = pts => { lc.beginPath(); pts.forEach(([px, py], k) => k ? lc.lineTo(px, py) : lc.moveTo(px, py)); lc.closePath(); lc.fill(); };
    lc.fillStyle = '#000';
    poly([[cx, cy], ...arc(0)]); poly([[cx, cy + dh], ...arc(dh)]); poly([...arc(0), ...arc(dh, true)]);
    for (const t of [s0, s1]) poly([[cx, cy], P(t), P(t, dh), [cx, cy + dh]]);
    lc.globalCompositeOperation = 'source-in'; lc.drawImage(i, 0, 0, W, H); lc.globalCompositeOperation = 'source-over';
    // przekroje: widoczne, gdy brakująca część jest z przodu
    for (const [t, vis] of [[s0, Math.cos(s0) < .05], [s1, Math.cos(s1) > -.05]]) {
      if (!vis) continue;
      const g = lc.createLinearGradient(0, cy, 0, cy + dh);
      g.addColorStop(0, '#FBEFC8'); g.addColorStop(.72, '#F1D9A0'); g.addColorStop(.8, '#C8964E'); g.addColorStop(1, '#A87436');
      lc.fillStyle = g; poly([[cx, cy], P(t), P(t, dh), [cx, cy + dh]]);
      lc.strokeStyle = '#4A2A10'; lc.lineWidth = Math.max(1, H * .014); lc.lineJoin = 'round'; lc.stroke();
    }
    // wierzch jeszcze raz na przekrojach
    lc.save(); lc.beginPath(); lc.moveTo(cx, cy); arc(0).forEach(([px, py]) => lc.lineTo(px, py)); lc.closePath(); lc.clip();
    lc.drawImage(i, 0, 0, W, H); lc.restore();
    lc.strokeStyle = '#4A2A10'; lc.lineWidth = Math.max(1, H * .014); lc.beginPath(); lc.moveTo(...P(s0)); lc.lineTo(cx, cy); lc.lineTo(...P(s1)); lc.stroke();
    c.save(); c.translate(a.C + x * R, a.CY + y * R); c.rotate(rot); c.drawImage(L, -lw / 2, -lh / 2); c.restore();
  }
  const SAND_T = 40;   // sekundy na przesypanie
  function punHourglass(a, rot) {
    const m = a.META.pun_ramka; if (!m || !m.klepsydra) return;
    const [kx, ky, kh] = m.klepsydra, i = a.IMG.pun_klepsydra; if (!a.ok(i)) return;
    const s = st6('punkt'), c = a.ctx, R = a.R, H = kh * R, W = H * i.naturalWidth / i.naturalHeight;
    c.save(); c.translate(a.C + kx * R, a.CY + ky * R); c.rotate(rot);
    c.drawImage(i, -W / 2, -H / 2, W, H);
    // piasek (kod): w układzie klepsydry; „góra” to strona, z której się sypie
    const up = Math.cos(s.flipBase || 0) > 0 ? 1 : -1, top = s.sand ?? .7, gx = W * .19;
    const neckY = 0, bulb = H * .3;
    const tri = (dir, fill) => {   // trójkąt bańki: wierzchołek w szyjce, podstawa na końcu bańki
      if (fill <= 0) return;
      c.save(); c.beginPath(); c.moveTo(0, neckY); c.lineTo(-gx, dir * bulb); c.lineTo(gx, dir * bulb); c.closePath(); c.clip();
      c.fillStyle = 'rgba(214,170,80,.9)';
      if (dir === -up) {   // górna bańka: piasek przy szyjce
        const yL = dir * bulb * fill; c.fillRect(-gx, Math.min(0, yL), 2 * gx, Math.abs(yL));
      } else {   // dolna: kopczyk od podstawy
        const y0 = dir * bulb, yL = dir * bulb * (1 - fill); c.beginPath(); c.moveTo(-gx, y0); c.lineTo(gx, y0); c.lineTo(gx * .3, yL); c.lineTo(-gx * .3, yL); c.closePath(); c.fill();
      }
      c.restore();
    };
    tri(-up, Math.sqrt(top));
    tri(up, Math.sqrt(1 - top) * .9);
    if (top > .01 && Math.abs(Math.sin(rot - (s.flipBase || 0))) < .05) {   // strużka
      c.fillStyle = 'rgba(214,170,80,.9)'; c.fillRect(-R * .005, -up * 0, R * .01, up * bulb * .85);
    }
    c.restore();
  }
  add({id: 'punkt', name: 'Punkt piąta', bezel: 'pun_ramka', face: ['#FFF8E2', '#F2D99A'], dig: '#5A3C00',
    d: {spoczynek: 'Skrzydełka drgają, klepsydra na koronce przesypuje się powoli i co jakiś czas sama się przewraca, Chronos zza koperty popija herbatę.', perfekt: 'Skrzydła machają, klepsydra robi pełny obrót, brzęk łyżeczki o filiżankę, Chronos zadowolony.', great: 'Chronos kiwa głową nad filiżanką, skrzydła raz machną.', good: 'Chronos bierze łyk herbaty, łyżeczka cicho brzęknie.', pudlo: 'Chronos unosi brew i zjada kawałki sernika (ugryzienie, okruszki nad kawałkiem), skrzydełka na chwilę opadają.', exact: 'Chronos zachwycony: skrzydła rozkładają się szeroko, zegar unosi się na nich i ląduje, wieniec rozbłyska złotem, na półmisku po kolei pojawiają się wszystkie cztery kawałki.', blind: 'Chronos zasłania oczy dłonią, klepsydra i skrzydełka stoją.', mult: 'Kawałki sernika na półmisku, każdy trochę inny i inaczej przekrzywiony: ×1 okruszki, ×2 jeden, ×3 dwa, ×4 trzy, ×5 cztery. Przy pudle Chronos zjada je po kolei: kawałek dostaje ugryzienie, nad nim sypią się okruszki i znika.', gold: 'Złota Sekunda: Chronos odstawia herbatę i nachyla się nad tarczą, skupiony, klepsydra świeci. Szał: skrzydła machają szybko, Chronos zachwycony.'}}, {
    box: [-2.55, 2.6, -2.35, 2.0],
    // wybrane 2.12: 4 osobne, różne kawałki (kaw). Pozostałe w kodzie: ?wersja=cw / pietra / swieczki
    wer0: 'kaw',
    result(kind, now, a) {
      const s = st6('punkt'), snd = a.st.sound;
      s.ev = {k: kind === 'early' ? 'miss' : kind, at: now};
      const clink = (d = 0, v = 1) => snd && setTimeout(() => { a.tone(2350, .09, 'triangle', .05 * v); a.tone(3150, .16, 'sine', .03 * v); }, d);
      const wings = d => snd && setTimeout(() => a.noise(.22, .1, 1400), d);
      if (kind === 'exact') { s.spin = {at: now, turns: 1}; wings(0); wings(250); clink(900); setTimeout(() => snd && [784, 988, 1175, 1568].forEach((f, i) => setTimeout(() => a.tone(f, .25, 'sine', .04), i * 90)), 1300); }
      else if (kind === 'perfect') { s.spin = {at: now + .15, turns: 1}; if (snd) setTimeout(() => a.noise(.5, .05, 5000), 150); wings(0); clink(450); }
      else if (kind === 'great') { wings(0); clink(200, .6); }
      else if (kind === 'good') clink(80, .4);
      else if (kind === 'miss' || kind === 'early') { if (snd) { a.tone(330, .12, 'sine', .04, -80); } }
      // talerzyk: przy pudle Chronos zjada kawałki (po kolei), przy 5.00 wlatuje cały sernik
      s.eat = kind === 'miss' || kind === 'early' ? {at: now + .4, n: s.shown || 0} : null;
      if (s.eat && snd) for (let i = 0; i < s.eat.n; i++) setTimeout(() => (a.st.wer.punkt === 'swieczki' ? a.noise(.16, .12, 1600) : (a.tone(180, .07, 'triangle', .05), a.noise(.08, .06, 900))), 400 + i * EAT * 1000);   // zdmuchiwanie albo „mniam”
    },
    xf(now) {
      const e = st6('punkt').ev; if (!e) return null;
      const t = now - e.at;
      if (e.k === 'exact') {   // wznosi się na skrzydłach i ląduje z dobiciem
        if (t < .2) return {dy: .03 * easeOut(t / .2), sy: 1 - .03 * easeOut(t / .2)};
        if (t < .9) { const q = easeOut((t - .2) / .7); return {dy: .03 - .3 * q + .015 * Math.sin(t * 18)}; }
        if (t < 1.4) return {dy: -.27 + .02 * Math.sin(t * 18)};
        const q = t - 1.4; if (q < .3) return {dy: -.27 * (1 - easeIn(q / .3))};
        const k = q - .3; return k < .6 ? {sy: 1 - .035 * wobble(k, 18, 7), sx: 1 + .02 * wobble(k, 18, 7)} : null;
      }
      return null;
    },
    back(a) {
      const s = st6('punkt'), now = a.now, e = s.ev, t = e ? now - e.at : 99;
      // skrzydła: kąt wokół nasady; spoczynek = drżenie co kilka sekund
      let flap = 0, fold = 0;
      if (idle(a)) { const q = cyc(now, 4.2, .5, .7); if (q >= 0) flap = .05 * Math.sin(q * Math.PI * 6) * (1 - q); }
      if (a.st.frenzy && idle(a)) flap = .22 * Math.sin(now * 16);
      if (e) {
        if (e.k === 'perfect' && t < 1.2) flap = .3 * Math.sin(t / .3 * Math.PI * 2) * (1 - t / 1.2);
        if (e.k === 'great' && t < .6) flap = .25 * Math.sin(t / .3 * Math.PI) * (t < .3 ? 1 : 0);
        if (e.k === 'exact' && t < 2.4) flap = (t < 1.6 ? -.25 * easeOut(t / .3) : -.25 * (1 - easeInOut((t - 1.6) / .8))) + .18 * Math.sin(t * 18) * (t > .2 && t < 1.45 ? 1 : 0);
        if (e.k === 'miss' && t < 1.4) fold = t < .12 ? t / .12 : t > 1.25 ? 1 - (t - 1.25) / .15 : 1;
      }
      for (const side of [-1, 1]) {
        // skrzydło lewe jest w obrazku (nasada w prawym dole); prawe = lustro. Dodatni kąt lewego = w górę.
        const x = side * PUN_WING.x, rot = -side * flap;
        part(a, 'pun_skrzydlo', x, PUN_WING.y, PUN_WING.h, rot, 1 - fold, .88, .86, -side, 1);
        if (fold > 0) part(a, 'pun_skrzydlo_zlozone', x, PUN_WING.y + .1, PUN_WING.h * .95, 0, fold, .9, .2, -side, 1);
      }
      // Chronos: mina, popijanie, przy Złotej Sekundzie nachyla się nad tarczą
      let want = 'spokojny';
      if (a.st.frenzy) want = 'zachwyt';
      if (e) {
        if (e.k === 'exact' && t < 3.2) want = 'zachwyt';
        else if ((e.k === 'perfect' && t < 1.8) || (e.k === 'great' && t < 1.1)) want = 'zadowolony';
        else if (e.k === 'miss' && t < 2.2) want = 'brew';
      }
      if (a.hid || (a.st.blind && a.st.running)) want = 'oczy';
      const f = face(s, now, want);
      let rot = 0, dy = 0, sc = 1;
      if (idle(a)) { const q = cyc(now, 7.1, 1.4, 3); if (q >= 0) { rot = -.04 * Math.sin(q * Math.PI); dy = -.03 * Math.sin(q * Math.PI); } }   // łyk herbaty
      if (a.st.golden) { rot = -.08; sc = 1.04; dy = .04; }
      if (e && e.k === 'great' && t < .7) rot += .06 * Math.sin(t / .35 * Math.PI);
      if (e && e.k === 'good' && t < .8) { const q = Math.sin(t / .8 * Math.PI); rot -= .05 * q; dy -= .035 * q; }   // DOBRZE: łyk herbaty
      if (e && e.k === 'miss' && t < .4) dy -= .03 * Math.sin(t / .4 * Math.PI);
      const c = a.ctx, R = a.R, i0 = a.IMG['pun_chronos_' + f.cur]; if (!a.ok(i0)) return;
      // osobna warstwa: postać z miękko znikającym dołem
      const H = PUN_CHR.h * R * sc * f.pop, W = H * i0.naturalWidth / i0.naturalHeight;
      const L = s.layer || (s.layer = document.createElement('canvas'));
      const lw = Math.ceil(W) + 4, lh = Math.ceil(H) + 4; if (L.width !== lw || L.height !== lh) { L.width = lw; L.height = lh; }
      const lc = L.getContext('2d'); lc.clearRect(0, 0, lw, lh);
      const draw = (n, al) => { const im = a.IMG['pun_chronos_' + n]; if (!a.ok(im) || al <= 0) return; lc.globalAlpha = al; lc.drawImage(im, 2, 2, W, H); };
      if (f.prev) draw(f.prev, 1 - f.q); draw(f.cur, f.prev ? f.q : 1); lc.globalAlpha = 1;
      lc.globalCompositeOperation = 'destination-out';
      const g = lc.createLinearGradient(0, lh * .62, 0, lh * .9); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(0,0,0,1)');
      lc.fillStyle = g; lc.fillRect(0, 0, lw, lh); lc.globalCompositeOperation = 'source-over';
      c.save(); c.translate(a.C + PUN_CHR.x * R, a.CY + (PUN_CHR.y + dy) * R); c.rotate(rot);
      c.drawImage(L, -lw / 2, -lh * .8); c.restore();
    },
    bezel(a) {
      const s = st6('punkt'), now = a.now, e = s.ev, t = e ? now - e.at : 99;
      const dt = Math.min(.05, Math.max(0, now - (s.lastB || now))); s.lastB = now;
      const flash = e && e.k === 'exact' && t > .6 && t < 2.2 ? Math.sin((t - .6) / 1.6 * Math.PI) : 0;
      const c = a.ctx;
      if (flash > 0) { c.save(); c.filter = `brightness(${1 + .35 * flash}) saturate(${1 + .4 * flash})`; a.drawBezel('pun_ramka'); c.restore(); }
      else a.drawBezel('pun_ramka');
      if (flash > 0 && !a.st.reduce) {   // złoty błysk biegnie po wieńcu
        const R = a.R, k = clamp((t - .6) / 1.2);
        c.save(); c.beginPath(); c.arc(a.C, a.CY, R * 1.8, 0, Math.PI * 2); c.arc(a.C, a.CY, R * 1.3, 0, Math.PI * 2, true); c.clip('evenodd');
        c.globalCompositeOperation = 'source-atop';
        for (const sd of [-1, 1]) { const ang = Math.PI / 2 - sd * k * Math.PI, x = a.C + Math.cos(ang) * R * 1.55, y = a.CY + Math.sin(ang) * R * 1.55;
          const g = c.createRadialGradient(x, y, 0, x, y, R * .45); g.addColorStop(0, 'rgba(255,240,170,.85)'); g.addColorStop(1, 'rgba(255,240,170,0)'); c.fillStyle = g; c.fillRect(x - R * .5, y - R * .5, R, R); }
        c.restore();
      }
      // klepsydra: piasek, samoczynne przewracanie, obrót przy PERFEKCIE
      if (s.sand == null) { s.sand = .7; s.flipBase = 0; }
      const run = idle(a);
      if (run && !s.flip) s.sand = Math.max(0, s.sand - dt / SAND_T);
      if (run && s.sand <= 0 && !s.flip) s.flip = {at: now};
      let rot = s.flipBase;
      if (s.flip) { const q = (now - s.flip.at) / .7; rot += Math.PI * easeInOut(q); if (q >= 1) { s.flipBase += Math.PI; s.sand = 1 - s.sand; s.flip = null; rot = s.flipBase; } }
      if (s.spin) { const q = (now - s.spin.at) / .9; if (q > 0) rot += 2 * Math.PI * s.spin.turns * (q < 1 ? easeOutBack(q, 1.2) : 1); if (q >= 1.2) s.spin = null; }
      punHourglass(a, rot);
      if (a.st.golden && !a.hid) {   // klepsydra świeci (kod)
        const m = a.META.pun_ramka, R = a.R; if (m && m.klepsydra) {
          const x = a.C + m.klepsydra[0] * R, y = a.CY + m.klepsydra[1] * R, p = a.st.reduce ? 1 : .75 + .25 * Math.sin(now * 5);
          const g = c.createRadialGradient(x, y, 0, x, y, R * .5); g.addColorStop(0, `rgba(255,210,80,${.5 * p})`); g.addColorStop(1, 'rgba(255,210,80,0)');
          c.save(); c.globalCompositeOperation = 'lighter'; c.fillStyle = g; c.fillRect(x - R * .5, y - R * .5, R, R); c.restore();
        }
      }
    },
    front(a) {
      const s = st6('punkt'), now = a.now, e = s.ev, t = e ? now - e.at : 99, c = a.ctx, R = a.R;
      const dt = Math.min(.05, Math.max(0, now - (s.lastF || now))); s.lastF = now;
      const ver = a.st.wer.punkt || 'kaw';
      const m = Math.floor(a.st.mult + 1e-6);
      let n = m >= 5 ? 4 : Math.max(0, m - 1);
      if (s.eat && now - s.eat.at > s.eat.n * EAT + .3) s.eat = null;
      if (ver === 'kaw') { if (s.eat) n = s.eat.n; s.shown = s.eat ? Math.max(0, s.eat.n - Math.max(0, Math.ceil((now - s.eat.at) / EAT))) : n; }
      else { if (s.eat) { const q = now - s.eat.at, gone = q < 0 ? 0 : Math.floor(q / .28) + 1; n = Math.max(0, s.eat.n - gone); } s.shown = n; }
      const exK = e && e.k === 'exact' ? t : 99;   // czas od 5.00
      punPlate(a, s, ver, n, exK, now);
      if (exK > 1.6) s.landed = 0;
      // okruszki przy zjadaniu (pozostałe wersje; w „kaw” sypią się nad zjadanym kawałkiem)
      if (ver !== 'kaw' && s.eat && now > s.eat.at && Math.random() < .3) { s.p = s.p || []; s.p.push({n: 'pun_okruszki', x: P.x + (Math.random() - .5) * .4, y: P.y - .15, vx: (Math.random() - .5) * .6, vy: -.6, g: 3, h: .06, age: 0, life: .5}); }
      stepParts(s, a, dt);
    },
  });
  // talerzyk i licznik w czterech wersjach. n = 0..4 (×1..×5), exK = czas od 5.00 (wlot/zapalanie)
  const ell = (a, x, y, rx, ry, col) => { const c = a.ctx; c.save(); c.fillStyle = col; c.beginPath(); c.ellipse(a.C + x * a.R, a.CY + y * a.R, rx * a.R, ry * a.R, 0, 0, Math.PI * 2); c.fill(); c.restore(); };
  function punPlate(a, s, ver, n, exK, now) {
    const P = PUN_PLATE, R = a.R;
    const wide = ver === 'kaw' ? 1.3 : 1;
    if (ver === 'kaw') flatPlate(a, P.x, P.y + .02);
    else { ell(a, P.x + .02, P.y + .13, .5 * wide, .11, 'rgba(60,35,0,.25)'); part(a, 'pun_talerzyk', P.x, P.y, P.h, 0, 1, .5, .5, wide, 1); }
    const land = () => { if (exK > 1.5 && exK < 1.6 && !s.landed) { s.landed = 1; burstStars(s, P.x, P.y - .25); } };
    if (ver === 'cw') {   // jeden sernik krojony na ćwiartki
      const CY0 = P.y - .13, CH = .42;
      if (n >= 4 && exK < 1.6) {
        const q = easeInOut(clamp((exK - .8) / .7));
        if (q > 0) ell(a, P.x + .02, P.y + .03, .32 * q, .085, 'rgba(90,60,20,.28)');
        if (exK > .8) drawCake(a, P.x + (1 - q) * .9, CY0 - (1 - q) * 2.2 - Math.sin(q * Math.PI) * .25, CH, 1, (1 - q) * 3);
        land();
      } else if (n > 0) { ell(a, P.x + .02, P.y + .03, .32, .085, 'rgba(90,60,20,.28)'); drawCake(a, P.x, CY0, CH, n / 4); }
      if (n < 4) part(a, 'pun_okruszki', P.x + (n ? .2 : 0), P.y + (n ? .02 : -.02), n ? .1 : .15);
    } else if (ver === 'kaw') {   // 4 osobne, różne kawałki, lekko przekrzywione; zjadane od ostatniego
      s.slAt = s.slAt || [-9, -9, -9, -9]; s.slOn = s.slOn || [0, 0, 0, 0]; s.eatF = s.eatF || {};
      const eq = s.eat ? now - s.eat.at : null;
      if (!s.eat) s.eatF = {};
      let left = 0;
      // po próbach (2.12): dwa rzędy, kawałki spłaszczone w pionie (0,66), żeby leżały w perspektywie talerza
      const SLS = SLICES2, SY = .66, SC = .4, SH = {x: .075, y: .04};
      const order = SLS.map((sl, i) => [sl, i]).sort((p, q) => p[0].dy - q[0].dy);   // dalsze najpierw
      for (const [sl, i] of order) {
        const on = i < n ? 1 : 0;
        if (on !== s.slOn[i]) { s.slOn[i] = on; if (on) s.slAt[i] = now + (n >= 4 && exK < .2 ? .5 + i * .15 : 0); }
        if (!on) continue;
        let pop = easeOutBack(clamp((now - s.slAt[i]) / .3)), name = 'pun_kawalek' + sl.n, al = 1;
        if (eq != null) {
          const q = eq - (n - 1 - i) * EAT;
          if (q >= 0) {
            name += '_ugryziony';
            if (!s.eatF[i + 'a']) { s.eatF[i + 'a'] = 1; crumbs(s, P.x + sl.dx, P.y - .12 + sl.dy, 6); }
            if (q > .22 && !s.eatF[i + 'b']) { s.eatF[i + 'b'] = 1; crumbs(s, P.x + sl.dx, P.y - .12 + sl.dy, 5); }
            if (q > .28) { const k = clamp((q - .28) / (EAT - .28)); pop *= 1 - .4 * k; al = 1 - k; }
            if (q >= EAT) continue;
          }
        }
        if (pop <= 0) continue;
        left++;
        // cień = sylwetka kawałka, spłaszczona na talerz i zawsze przesunięta w prawo w dół
        // (światło z lewej góry), niezależnie od przekrzywienia kawałka
        { const c = a.ctx; c.save(); c.filter = `brightness(0) blur(${Math.max(1, a.R * .012)}px)`;
          part(a, name, P.x + sl.dx + SH.x, P.y - .12 * SY + sl.dy + SH.y + .05, SC * sl.s * pop, sl.r, .42 * al, .5, .55, 1.02, SY * .62);
          c.restore(); }
        part(a, name, P.x + sl.dx, P.y - .12 * SY + sl.dy, SC * sl.s * pop, sl.r, al, .5, .55, 1, SY);
      }
      if (!left) part(a, 'pun_okruszki', P.x, P.y - .02, .15);
      land();
    } else if (ver === 'pietra') {   // piętrowy sernik: każde ×1 to piętro wyżej, na górze złota gwiazdka
      if (!n) part(a, 'pun_okruszki', P.x, P.y - .02, .15);
      else ell(a, P.x + .02, P.y + .03, .34, .09, 'rgba(90,60,20,.28)');
      let y = P.y - .08;
      for (let i = 0; i < n; i++) {
        const h = .4 * (1 - i * .17), pop = n >= 4 && exK < 1.6 ? easeOutBack(clamp((exK - .5 - i * .18) / .3)) : 1;
        if (pop <= 0) break;
        const ih = h * pop;
        part(a, 'pun_sernik', P.x, y - ih * .5 + ih * .06, ih);
        y -= ih * CAKE.dh * 1.05;
      }
      if (n >= 4 && exK > 1.2) part(a, 'zdz_blysk', P.x, y - .1, .22 * easeOutBack(clamp((exK - 1.2) / .3)), now * 1.5);
      else if (n >= 4 && exK > 50) part(a, 'zdz_blysk', P.x, y - .1, .22, now * .8);
      land();
    } else {   // świeczki na całym serniku: każde ×1 to jedna świeczka, przy pudle Chronos je zdmuchuje
      const CY0 = P.y - .15, CH = .46;
      ell(a, P.x + .02, P.y + .03, .34, .09, 'rgba(90,60,20,.28)');
      drawCake(a, P.x, CY0, CH, 1);
      const i = a.IMG.pun_sernik; if (!a.ok(i)) return;
      const W = CH * i.naturalWidth / i.naturalHeight, tx = P.x, ty = CY0 + (CAKE.cy - .5) * CH, rx = CAKE.rx * W * .62, ry = CAKE.ry * CH * .5;
      const blow = s.eat ? s.eat : null, total = blow ? blow.n : n;
      const pos = [[-.75, -.35], [.75, -.35], [-.3, .45], [.35, .5]].slice(0, total).sort((p, q) => p[1] - q[1]);
      const COL = ['#F4A6B8', '#9FD3F0', '#F7D774', '#B8E3A8'], c = a.ctx;
      pos.forEach(([u, v], k) => {
        const x = tx + u * rx, y = ty + v * ry, idx = [[-.75, -.35], [.75, -.35], [-.3, .45], [.35, .5]].findIndex(p => p[0] === u);
        const lit = blow ? now < blow.at + (total - 1 - idx) * .28 : (n >= 4 && exK < 1.6 ? exK > .5 + idx * .2 : true);
        const ch = .17, cw = .034;
        c.save(); c.translate(a.C + x * R, a.CY + y * R);
        c.fillStyle = COL[idx]; c.strokeStyle = '#4A2A10'; c.lineWidth = Math.max(1, R * .006);
        c.beginPath(); c.rect(-cw / 2 * R, -ch * R, cw * R, ch * R); c.fill(); c.stroke();
        c.strokeStyle = 'rgba(255,255,255,.75)'; c.lineWidth = R * .008;
        for (let j = 1; j < 4; j++) { c.beginPath(); c.moveTo(-cw / 2 * R, -ch * R * j / 4 + R * .012); c.lineTo(cw / 2 * R, -ch * R * j / 4 - R * .012); c.stroke(); }
        c.strokeStyle = '#3B2410'; c.lineWidth = Math.max(1, R * .006); c.beginPath(); c.moveTo(0, -ch * R); c.lineTo(0, -(ch + .025) * R); c.stroke();
        if (lit) {
          const fl = a.st.reduce ? 1 : 1 + .12 * Math.sin(now * 23 + idx * 2) + .06 * Math.sin(now * 37 + idx);
          const fy = -(ch + .07) * R, g = c.createRadialGradient(0, fy, 0, 0, fy, R * .1);
          g.addColorStop(0, 'rgba(255,200,90,.55)'); g.addColorStop(1, 'rgba(255,200,90,0)');
          c.fillStyle = g; c.fillRect(-R * .1, fy - R * .1, R * .2, R * .2);
          c.save(); c.translate(0, -(ch + .025) * R); c.scale(1, fl);
          c.fillStyle = '#FFB733'; c.beginPath(); c.moveTo(0, -R * .085); c.quadraticCurveTo(R * .03, -R * .03, 0, 0); c.quadraticCurveTo(-R * .03, -R * .03, 0, -R * .085); c.fill();
          c.fillStyle = '#FFF4C0'; c.beginPath(); c.moveTo(0, -R * .05); c.quadraticCurveTo(R * .014, -R * .015, 0, 0); c.quadraticCurveTo(-R * .014, -R * .015, 0, -R * .05); c.fill();
          c.restore();
        } else if (blow) {   // smużka dymu po zdmuchnięciu
          const q = now - (blow.at + (total - 1 - idx) * .28);
          if (q > 0 && q < .8) { c.globalAlpha = .6 * (1 - q / .8); c.strokeStyle = '#9A9590'; c.lineWidth = R * .012; c.beginPath(); c.moveTo(0, -(ch + .03) * R); for (let j = 1; j <= 6; j++) c.lineTo(Math.sin(j * 1.3 + q * 6) * R * .015, -(ch + .03 + j * .02 + q * .12) * R); c.stroke(); }
        }
        c.restore();
      });
    }
  }
  // płaski półmisek rysowany kodem (2.12): duża płaska część, cienki złoty brzeg daleko od środka,
  // spłaszczenie jak kawałki (perspektywa), cień w prawo w dół (światło z lewej góry)
  function flatPlate(a, x, y) {
    const c = a.ctx, R = a.R, X = a.C + x * R, Y = a.CY + y * R, rx = .68 * R, ry = .22 * R, lw = Math.max(1, R * .011);
    const E = (k, dy = 0) => { c.beginPath(); c.ellipse(X, Y + dy * R, rx * k, ry * k, 0, 0, Math.PI * 2); };
    c.save();
    c.filter = `blur(${Math.max(1, R * .015)}px)`; c.fillStyle = 'rgba(60,35,0,.25)'; c.beginPath(); c.ellipse(X + .06 * R, Y + .07 * R, rx * 1.01, ry * 1.01, 0, 0, Math.PI * 2); c.fill(); c.filter = 'none';
    // grubość talerza (krawędź widoczna od przodu)
    E(1, .028); c.fillStyle = '#C9C2B6'; c.fill(); c.strokeStyle = '#4A3420'; c.lineWidth = lw; c.stroke();
    // wierzch: płaski, jasny, z lekkim cieniowaniem od światła
    E(1); const g = c.createLinearGradient(X - rx, Y - ry, X + rx, Y + ry);
    g.addColorStop(0, '#FFFFFF'); g.addColorStop(.55, '#F4F1EC'); g.addColorStop(1, '#DDD7CD');
    c.fillStyle = g; c.fill(); c.strokeStyle = '#4A3420'; c.lineWidth = lw; c.stroke();
    // złoty pasek blisko krawędzi i delikatne przejście rant/płaska część
    E(.9); c.strokeStyle = '#C9982E'; c.lineWidth = lw * 1.3; c.stroke();
    E(.86); c.strokeStyle = 'rgba(150,135,115,.25)'; c.lineWidth = lw; c.stroke();
    // odblask na lewej górze
    c.beginPath(); c.ellipse(X - rx * .45, Y - ry * .45, rx * .22, ry * .12, -.15, 0, Math.PI * 2); c.fillStyle = 'rgba(255,255,255,.7)'; c.fill();
    c.restore();
  }
  // okruszki tryskają nad zjadanym kawałkiem i opadają na talerz
  function crumbs(s, x, y, k) {
    s.p = s.p || [];
    for (let i = 0; i < k; i++) s.p.push({n: 'pun_okruszki', x: x + (Math.random() - .5) * .14, y, vx: (Math.random() - .5) * .7, vy: -.5 - Math.random() * .45, g: 3.2, h: .045 + Math.random() * .03, rot: (Math.random() - .5) * 8, age: 0, life: .45 + Math.random() * .2});
  }
  function burstStars(s, x, y) {
    s.p = s.p || [];
    for (let i = 0; i < 7; i++) { const an = -Math.PI / 2 + (i - 3) * .35; s.p.push({n: 'zdz_blysk', x, y, vx: Math.cos(an) * .8, vy: Math.sin(an) * .8, g: .8, h: .12, rot: 4, age: 0, life: .8}); }
  }

  window.SKINY5.skins.push(...skins);
  Object.assign(window.SKINY5.hooks, hooks);
  window.SKINY5.images.push(...[
    'prz_ramka prz_glowa_sleep prz_glowa_watch prz_glowa_alert prz_glowa_pleased prz_glowa_wrath prz_glowa_gold',
    'prz_macka1 prz_macka2 prz_macka_cios prz_atrament prz_babel prz_babel_zloty',
    'pun_ramka pun_klepsydra pun_skrzydlo pun_skrzydlo_zlozone pun_talerzyk pun_sernik pun_sernik_kawalek pun_okruszki',
    'pun_kawalek1 pun_kawalek2 pun_kawalek3 pun_kawalek4 pun_kawalek1_ugryziony pun_kawalek2_ugryziony pun_kawalek3_ugryziony pun_kawalek4_ugryziony',
    'pun_chronos_spokojny pun_chronos_zadowolony pun_chronos_brew pun_chronos_zachwyt pun_chronos_oczy pun_chronos_spiacy',
  ].join(' ').split(' '));
  window.SKINY5.state6 = S6;
})();
