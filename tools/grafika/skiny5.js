// Skiny epickie z partii 5 (docs/20, szkice: dane_partia5.js) na planszy testowej.
// Plansza woła haki: back (za twarzą), overFace (nad twarzą i paskiem, pod ramką), bezel (zamiast
// zwykłej ramki), front (nad ramką), result (reakcja na wynik), xf (ruch całości), box (co wystaje).
// Położenia są w promieniach tarczy od jej środka (zmierzone na ramkach z siatką).
// Ruch według tools/art/skille_animacja: wyprzedzenie przed akcją, wygładzony start i koniec,
// dobicie na końcu, ściśnięcie i rozciągnięcie przy podskokach, w pętlach spoczynku różne fazy.
// Zasady gry: cyfry zawsze na wierzchu (plansza rysuje je na końcu), w trakcie rundy nic nie
// zasłania cyfr ani paska, przy Na ślepo (a.hid) stają animacje spoczynku, ograniczony ruch je wyłącza.
(() => {
  const clamp = q => Math.max(0, Math.min(1, q));
  const easeOut = q => 1 - Math.pow(1 - clamp(q), 3);
  const easeIn = q => Math.pow(clamp(q), 3);
  const easeInOut = q => { q = clamp(q); return q < .5 ? 4 * q * q * q : 1 - Math.pow(-2 * q + 2, 3) / 2; };
  const easeOutBack = (q, s = 1.7) => { q = clamp(q) - 1; return 1 + (s + 1) * q * q * q + s * q * q; };
  // tłumione drgnięcie po uderzeniu (dobicie): 1 na starcie, zanika do 0
  const wobble = (t, f = 14, d = 6) => t < 0 ? 0 : Math.exp(-d * t) * Math.cos(f * t);
  // okno spoczynku: co „per” sekund przez „dur” sekund zwraca 0..1, poza oknem -1
  const cyc = (now, per, dur, ph = 0) => { const e = ((now + ph) % per + per) % per; return e < dur ? e / dur : -1; };
  const S5 = {};   // stan każdego skina
  const st5 = id => S5[id] || (S5[id] = {});
  const idle = a => !a.st.reduce && !a.hid;

  // obrazek z kotwicą (ax, ay) w ułamkach obrazka, wysokość h w promieniach
  function part(a, n, x, y, h, rot = 0, alpha = 1, ax = .5, ay = .5, sx = 1, sy = 1) {
    const i = a.IMG[n]; if (!a.ok(i) || alpha <= 0) return;
    const H = h * a.R, W = H * i.naturalWidth / i.naturalHeight, c = a.ctx;
    c.save(); c.globalAlpha *= Math.min(1, alpha); c.translate(a.C + x * a.R, a.CY + y * a.R); c.rotate(rot); c.scale(sx, sy);
    c.drawImage(i, -W * ax, -H * ay, W, H); c.restore();
  }
  // ramka obrócona wokół środka tarczy (Klepsydra)
  function bezelRot(a, n, rot) {
    const c = a.ctx; c.save(); c.translate(a.C, a.CY); c.rotate(rot); c.translate(-a.C, -a.CY); a.drawBezel(n); c.restore();
  }
  const click = a => a.st.sound && a.tone(2600, .025, 'square', .05);

  const skins = [], hooks = {};
  const add = (skin, hook) => { skins.push(Object.assign({tier: 'epicka', p: 5}, skin)); hooks[skin.id] = hook; };

  // ------------------------------------------------------------ 5.1 Scyzoryk
  // Narzędzia leżą pod ramką, w szczelinach (promień SCYZ_R = 1,39), wygięte po łuku ramki, więc złożone są
  // niewidoczne jak w prawdziwym scyzoryku. Otwierają się na zewnątrz wokół nitu, nigdy na cyfry.
  // Dwie wersje: „kod” wygina w kodzie proste narzędzia, „rys” ma narzędzia narysowane już
  // wygięte (model wygiął wyraźnie tylko ostrze, resztę dogina kod).
  const SCYZ_R = 1.39;
  const TOOLS = [   // nit (kąt w stopniach, 0 = w prawo, rośnie zgodnie z zegarem), kierunek złożenia
    {n: 'ostrze', ang: 212, cw: true}, {n: 'nozyczki', ang: 328, cw: false},
    {n: 'korkociag', ang: 30, cw: false}, {n: 'pila', ang: 150, cw: true},
    {n: 'otwieracz', ang: 92, cw: true}, {n: 'pilnik', ang: 88, cw: false},
  ];
  // narzędzie wygięte po łuku: obrazek cięty na pionowe paski, każdy obrócony wzdłuż łuku
  function bentTool(a, name, tl, open, bend, L = .98) {
    const i = a.IMG[name]; if (!a.ok(i)) return;
    const u0 = .07, iw = i.naturalWidth, ih = i.naturalHeight, h = L * ih / iw;
    const al = tl.ang * Math.PI / 180, sg = tl.cw ? 1 : -1;
    const Rc = bend > .01 ? SCYZ_R / bend : 1e9, c = a.ctx, R = a.R;
    c.save();
    c.translate(a.C + Math.cos(al) * SCYZ_R * R, a.CY + Math.sin(al) * SCYZ_R * R);
    c.rotate(al + sg * Math.PI / 2 - sg * open);
    const N = 18;
    for (let k = 0; k < N; k++) {
      const ua = k / N, ub = (k + 1) / N, s = ((ua + ub) / 2 - u0) * L, ph = s / Rc;
      c.save();
      c.translate(Rc * Math.sin(ph) * R, sg * Rc * (1 - Math.cos(ph)) * R);
      c.rotate(sg * ph);
      const w = (ub - ua) * L * R;
      c.drawImage(i, ua * iw, 0, (ub - ua) * iw + .5, ih, -w / 2, -h * R / 2, w * 1.06, h * R);
      c.restore();
    }
    c.restore();
  }
  add({id: 'scyzoryk', name: 'Scyzoryk', bezel: 'scyz_ramka', face: ['#F7F4EE', '#DED7CB'], dig: '#3A1410',
    d: {spoczynek: 'Narzędzia są schowane w szczelinach ramki. Co kilka sekund ostrze lekko wysuwa się spod ramki i chowa z kliknięciem.', perfekt: 'Trzy narzędzia wychodzą spod ramki wachlarzem na zewnątrz, po chwili chowają się jedno po drugim.', pudlo: 'Wyskakuje korkociąg, chwieje się jak sprężyna i chowa.', exact: 'Wszystkie sześć narzędzi wychodzi jak pawi ogon i chowa się po kolei dookoła z sześcioma kliknięciami.', blind: 'Ostrze w spoczynku stoi.'}}, {
    // wybrane 2.12: większe narzędzia wygięte w kodzie (wersje „kod” i „rys” zostają w kodzie, bez przełącznika)
    box: v => v === 'duze' ? [-2.75, 2.75, -2.75, 2.8] : [-2.35, 2.35, -2.35, 2.4],
    wer0: 'duze',
    result(kind, now, a) {
      const s = st5('scyzoryk');
      if (kind === 'exact') s.ev = {k: 'exact', at: now, tools: [0, 1, 2, 3, 4, 5]};
      else if (kind === 'perfect') s.ev = {k: 'fan', at: now, tools: [0, 2, 4]};
      else if (kind === 'miss' || kind === 'early') s.ev = {k: 'cork', at: now};
      else if (kind === 'great') s.ev = {k: 'half', at: now, tools: [1]};   // ŚWIETNIE: nożyczki do połowy i z powrotem
      else if (kind === 'good') s.ev = {k: 'twitch', at: now};            // DOBRZE: ostrze tylko drgnie
      s.clicked = {}; s.shone = 0;
    },
    back(a) {   // pod twarzą i ramką: złożone narzędzie chowa się pod ramką
      const s = st5('scyzoryk'), e = s.ev, now = a.now, ver = a.st.wer.scyzoryk || 'duze';
      TOOLS.forEach((tl, i) => {
        let open = 0;
        if (i === 0 && idle(a)) { const q = cyc(now, 4.2, .6); if (q >= 0) open = .32 * Math.sin(q * Math.PI); if (q > .95 && !s.idleClick) { s.idleClick = 1; click(a); } if (q < 0 || q < .5) s.idleClick = 0; }
        if (e) {
          const t = now - e.at;
          if ((e.k === 'fan' || e.k === 'exact' || e.k === 'half') && e.tools.includes(i)) {
            const k = e.tools.indexOf(i), big = e.k === 'exact', half = e.k === 'half';
            const tOpen = t - k * (big ? .05 : .07), hold = big ? 1.1 : half ? .3 : .7, tClose = t - hold - k * (big ? .12 : .1);
            const amp = big ? 1.5 : half ? .6 : 1.15;
            if (tOpen > 0) open = amp * easeOutBack(tOpen / .22);
            if (tClose > 0) {
              open = amp * (1 - easeIn(tClose / .14));
              if (tClose >= .14 && !s.clicked[i]) { s.clicked[i] = 1; click(a); }
            }
          }
          if (e.k === 'twitch' && i === 0 && t < .32) { open = .2 * Math.sin(t / .32 * Math.PI); if (t > .28 && !s.clicked[0]) { s.clicked[0] = 1; click(a); } }
          if (e.k === 'cork' && i === 2) {
            if (t < .15) open = 1.35 * easeOut(t / .15);
            else if (t < 1) open = 1.35 + .3 * wobble(t - .15, 16, 4);
            else if (t < 1.18) open = 1.35 * (1 - easeIn((t - 1) / .18));
            if (t > 1.18 && !s.clicked[i]) { s.clicked[i] = 1; click(a); }
          }
        }
        const bend = ver === 'rys' && tl.n === 'ostrze' ? .15 : 1;
        // „duze”: narzędzia o 40% dłuższe (wygięte w kodzie), dalej chowają się pod ramką
        bentTool(a, (ver === 'rys' ? 'scyzl_' : 'scyz_') + tl.n, tl, Math.max(0, open) * (ver === 'duze' ? .85 : 1), bend, ver === 'duze' ? 1.38 : .98);
      });
      if (e && e.k === 'exact' && now - e.at > 1.95 && !s.shone) { s.shone = 1; a.burst('star', 12, '#D9D9E0'); }
    },
  });

  // ------------------------------------------------------------ 5.2 Zegarek Dziadka
  // Wieczko z okienkiem (jak w zegarkach z okienkiem w wieczku): zamknięte nie zasłania cyfr.
  // Stan wieczka „s”: dodatni = otwarte w lewo (widać wierzch), ujemny = nad tarczą (lustro),
  // -1 = zamknięte. Okienko wycina kod, złoty rant okienka też.
  const HINGE = {x: -1.4, y: 0}, CHAIN = {x: .3, y: -1.85}, LID_H = 2.8, WIN = .97, LID_OPEN = .42;   // WIN: okienko jak szybka tarczy
  add({id: 'zegarek', name: 'Zegarek Dziadka', bezel: 'zdz_ramka', face: ['#FFF8E6', '#EFDDB0'], dig: '#4A3508',
    d: {spoczynek: 'Łańcuszek kołysze się powoli, zaczepiony o kółko koronki. Wieczko otwarte na lewo.', perfekt: 'Wieczko stoi, po kopercie i wieczku zapalają się po kolei złote gwiazdki.', pudlo: 'Zegarek szarpie się, wieczko grzechocze, łańcuszek mocno się rozhuśtuje.', exact: 'Wieczko zamyka się z trzaskiem. Ma okienko z szybką (także otwarte) dokładnie nad szybką tarczy, więc cyfry widać cały czas. Po chwili otwiera się z dobiciem.', blind: 'Łańcuszek staje.'}}, {
    box: [-2.75, 2.5, -2.15, 1.5],
    result(kind, now, a) {
      const s = st5('zegarek');
      if (kind === 'exact') { s.ev = {k: 'close', at: now}; s.snd = {}; }
      else if (kind === 'perfect') { s.ev = {k: 'pop', at: now}; if (a.st.sound) [0, 120, 240].forEach((d, i) => setTimeout(() => a.tone(2200 + i * 400, .08, 'sine', .04), d)); }
      else if (kind === 'great') { s.ev = {k: 'star1', at: now}; if (a.st.sound) a.tone(2600, .08, 'sine', .04); }   // ŚWIETNIE: jedna gwiazdka
      else if (kind === 'good') s.ev = {k: 'sway', at: now};   // DOBRZE: łańcuszek lekko się bujnie
      else if (kind === 'miss' || kind === 'early') { s.ev = {k: 'shake', at: now}; if (a.st.sound) { a.noise(.06, .2, 1200); setTimeout(() => a.noise(.05, .15, 1600), 90); } }
    },
    lid(now) {   // stan wieczka w chwili now
      const e = st5('zegarek').ev, t = e ? now - e.at : 99;
      if (e && e.k === 'shake' && t < 1) return LID_OPEN + .1 * wobble(t, 34, 5);
      if (e && e.k === 'close' && t < 2.4) {
        if (t < .12) return LID_OPEN + .14 * easeOut(t / .12);                       // wyprzedzenie: uchyla się szerzej
        if (t < .42) return LID_OPEN + .14 - (LID_OPEN + 1.14) * easeIn((t - .12) / .3);   // trzask
        if (t < 1.6) return -1 + .04 * Math.max(0, wobble(t - .42, 30, 9));           // odbicie po zamknięciu
        return -1 + (1 + LID_OPEN) * easeOutBack((t - 1.6) / .45, 1.4);               // otwiera się z dobiciem
      }
      return LID_OPEN;
    },
    xf(now) {
      const e = st5('zegarek').ev; if (!e) return null;
      const t = now - e.at;
      if (e.k === 'shake' && t < 1) return {dx: .07 * wobble(t, 42, 5), rot: .05 * wobble(t, 36, 5)};
      if (e.k === 'close' && t > .42 && t < .8) return {dy: .025 * wobble(t - .42, 30, 8)};
      return null;
    },
    back(a) {   // łańcuszek za ramką, zwisa z kółka koronki po prawej, poza paskiem postępu
      const s = st5('zegarek'), e = s.ev, now = a.now, i = a.IMG.zdz_lancuszek; if (!a.ok(i)) return;
      let sw = idle(a) ? Math.sin(now * 1.7) * .06 + Math.sin(now * 2.9 + 1) * .015 : 0;
      if (e && e.k === 'shake') sw += .25 * wobble(now - e.at, 8, 2);
      if (e && e.k === 'sway') sw += .1 * Math.sin((now - e.at) * 8) * Math.exp(-(now - e.at) * 2);
      if (e && e.k === 'close') sw += .25 * wobble(now - e.at - .42, 9, 2.5);
      // lewa nitka łańcuszka (obrazek ma kształt V): kółko na górze zaczepione o kółko koronki,
      // zawieszka w kształcie T zwisa za kopertą po prawej. Kółko łańcuszka w obrazku: (0,13; 0,105).
      const H = 3.24 * a.R, W = H * i.naturalWidth / i.naturalHeight, c = a.ctx;
      c.save(); c.translate(a.C + CHAIN.x * a.R, a.CY + CHAIN.y * a.R); c.rotate(-.14 + sw);
      c.translate(-W * .13, -H * .105);
      // odcina prawą nitkę: wielokąt wzdłuż środka obrazka, na dole cała zawieszka
      c.beginPath(); [[-.1, -.1], [.5, -.1], [.5, .66], [.52, .74], [.62, .765], [1.1, .765], [1.1, 1.1], [-.1, 1.1]].forEach(([x, y], k) => k ? c.lineTo(W * x, H * y) : c.moveTo(W * x, H * y)); c.closePath(); c.clip();
      c.drawImage(i, 0, 0, W, H); c.restore();
    },
    front(a) {
      const s = st5('zegarek'), e = s.ev, now = a.now, t = e ? now - e.at : 99, c = a.ctx, R = a.R;
      const k = this.lid(now), ak = Math.abs(k), lw = LID_H * 1.036;
      if (e && e.k === 'close' && t >= .42 && !s.snd.shut) { s.snd.shut = 1; if (a.st.sound) { a.noise(.05, .3, 2500); a.tone(1900, .04, 'square', .05); } }
      if (e && e.k === 'close' && t >= 1.6 && !s.snd.open) { s.snd.open = 1; click(a); }
      if (ak < .07) part(a, 'zdz_wieczko_bok', HINGE.x + (k < 0 ? .04 : -.04), HINGE.y, LID_H * .95, 0, 1, .5, .5);
      else {
        // wieczko zawsze z okienkiem i szybką; otwarte leży w lewo od zawiasu, zamknięte (lustro) nad tarczą,
        // wtedy okienko pokrywa się z szybką tarczy
        const sg = k > 0 ? -1 : 1, wx = a.C + (HINGE.x + sg * .48 * lw * ak) * R, wy = a.CY + HINGE.y * R;
        c.save(); c.beginPath(); c.rect(0, 0, a.S, a.S); c.ellipse(wx, wy, WIN * R * ak, WIN * R, 0, 0, Math.PI * 2); c.clip('evenodd');
        part(a, 'zdz_wieczko', HINGE.x, HINGE.y, LID_H, 0, 1, .98, .5, -sg * ak, 1);
        c.restore();
        c.save(); c.translate(wx, wy); c.scale(ak, 1);
        // szybka: lekko niebieskawa, z nieruchomym odblaskiem
        c.fillStyle = 'rgba(225,238,250,.16)'; c.beginPath(); c.arc(0, 0, WIN * R, 0, Math.PI * 2); c.fill();
        c.lineCap = 'round'; c.lineWidth = R * .05; c.strokeStyle = 'rgba(255,255,255,.4)'; c.beginPath(); c.arc(0, 0, WIN * R * .8, Math.PI * 1.1, Math.PI * 1.4); c.stroke();
        c.lineWidth = R * .025; c.beginPath(); c.arc(0, 0, WIN * R * .8, Math.PI * 1.47, Math.PI * 1.55); c.stroke();
        // rant okienka: złoty pierścień z ciemnym konturem
        c.lineWidth = R * .11; c.strokeStyle = '#4A2E10'; c.beginPath(); c.arc(0, 0, WIN * R + R * .02, 0, Math.PI * 2); c.stroke();
        c.lineWidth = R * .07; c.strokeStyle = '#D9A93E'; c.stroke();
        c.lineWidth = R * .02; c.strokeStyle = '#F7DD8E'; c.beginPath(); c.arc(0, 0, WIN * R, Math.PI * 1.05, Math.PI * 1.6); c.stroke();
        if (k < 0 && ak > .9 && e && e.k === 'close') {   // po zamknięciu błysk przelatuje po szybce
          const q = clamp((t - .55) / .7);
          if (q > 0 && q < 1) {
            c.beginPath(); c.arc(0, 0, WIN * R * .97, 0, Math.PI * 2); c.clip();
            const g = c.createLinearGradient(-WIN * R, -WIN * R, WIN * R, WIN * R), p = q * 1.4 - .2;
            g.addColorStop(clamp(p - .12), 'rgba(255,255,255,0)'); g.addColorStop(clamp(p), 'rgba(255,255,255,.45)'); g.addColorStop(clamp(p + .12), 'rgba(255,255,255,0)');
            c.fillStyle = g; c.fillRect(-WIN * R, -WIN * R, WIN * R * 2, WIN * R * 2);
          }
        }
        c.restore();
      }
      if (e && e.k === 'star1' && t < .7) part(a, 'zdz_blysk', 1.05, -.95, .38 * easeOutBack(t / .2), t * 2.5, 1 - clamp((t - .4) / .3));
      if (e && e.k === 'pop' && t < 1.2) [[1.05, -.95, 0], [-.2, -1.45, .15], [1.25, .55, .3], [-2.3, -.7, .2]].forEach(([x, y, d]) => {   // PERFEKT: gwiazdki na kopercie i wieczku
        const q = t - d; if (q > 0 && q < .7) part(a, 'zdz_blysk', x, y, .42 * easeOutBack(q / .2), q * 2.5, 1 - clamp((q - .4) / .3));
      });
      if (e && e.k === 'close' && t > 1.6 && t < 2.3) part(a, 'zdz_blysk', -2.0, -.9, .45 * easeOutBack((t - 1.6) / .25), 0, 1 - clamp((t - 1.95) / .35));
    },
  });

  // ------------------------------------------------------------ 5.3 Świnka-skarbonka
  const EYE = {x: -1.47, y: -.47}, SLOT = {x: .47, y: -1.42}, TAIL = {x: 1.8, y: -.02}, SNOUT = {x: -2.35, y: .02};
  add({id: 'swinka', name: 'Świnka-skarbonka', bezel: 'swi_ramka', face: ['#FFF6F6', '#F7DADF'], dig: '#7A2E45',
    d: {spoczynek: 'Świnka co kilka sekund mruga, czasem kręci ogonkiem.', perfekt: 'Moneta spada, kręci się i wpada w szparę („brzdęk”), oczy na chwilę szczęśliwe.', pudlo: 'Świnka nabiera powietrza i kicha: cała podskakuje, ze szpary wyskakuje moneta i odlatuje.', exact: 'Strumień monet wpada w szparę, świnka podskakuje z radości (ściśnięcie i rozciągnięcie), ostatnia moneta zostaje chwilę w szparze z błyskiem.', blind: 'Mruganie i ogonek stają.'}}, {
    box: [-2.6, 2.4, -2.0, 1.75],
    result(kind, now, a) {
      const s = st5('swinka');
      if (kind === 'exact') s.ev = {k: 'party', at: now};
      else if (kind === 'perfect') s.ev = {k: 'coin', at: now};
      else if (kind === 'miss' || kind === 'early') s.ev = {k: 'sneeze', at: now};
      else if (kind === 'great') s.ev = {k: 'coinS', at: now};   // ŚWIETNIE: moneta wpada, bez podskoku
      else if (kind === 'good') s.ev = {k: 'blink', at: now};    // DOBRZE: świnka mrugnie
      s.snd = {};
    },
    xf(now) {
      const e = st5('swinka').ev; if (!e) return null;
      const t = now - e.at;
      if (e.k === 'coin') { const q = t - .35; return q > 0 && q < .5 ? {sy: 1 - .04 * wobble(q, 22, 7), sx: 1 + .03 * wobble(q, 22, 7)} : null; }
      if (e.k === 'sneeze') {   // wyprzedzenie: nabiera powietrza (odchyla się), potem kichnięcie do przodu
        if (t < .35) { const q = easeInOut(t / .35); return {rot: .06 * q, sy: 1 + .04 * q, sx: 1 - .02 * q}; }
        const q = t - .35; return q < 1 ? {rot: -.08 * wobble(q, 12, 5), dx: -.08 * Math.max(0, wobble(q, 12, 8)), sy: 1 - .05 * Math.max(0, wobble(q, 18, 8))} : null;
      }
      if (e.k === 'party') {   // podskok z radości po monetach: przysiad, lot z rozciągnięciem, lądowanie ze ściśnięciem
        const q = t - 1.0;
        if (q < 0 || q > 1.1) return null;
        if (q < .15) { const k = easeOut(q / .15); return {sy: 1 - .1 * k, sx: 1 + .08 * k, dy: .05 * k}; }
        if (q < .5) { const k = (q - .15) / .35; return {dy: -.35 * Math.sin(k * Math.PI), sy: 1 + .06 * Math.sin(k * Math.PI), sx: 1 - .05 * Math.sin(k * Math.PI)}; }
        const k = q - .5; return {sy: 1 - .09 * wobble(k, 16, 6), sx: 1 + .07 * wobble(k, 16, 6), dy: .03 * Math.max(0, wobble(k, 16, 6))};
      }
      return null;
    },
    back(a) {   // ogonek za ramką, wystaje z tyłu świnki (lustro, żeby kręcił się na zewnątrz)
      const now = a.now, q = idle(a) ? cyc(now, 5.3, .5, 1.3) : -1;
      const flick = q >= 0 && (q < .25 || (q > .5 && q < .75));
      part(a, flick ? 'swi_ogonek2' : 'swi_ogonek1', TAIL.x, TAIL.y, .72, q >= 0 ? Math.sin(q * Math.PI * 4) * .12 : 0, 1, .82, .92, -1, 1);
    },
    front(a) {
      const s = st5('swinka'), e = s.ev, now = a.now, t = e ? now - e.at : 99;
      // oczy: mrugnięcie w spoczynku, szczęśliwe po monecie, zamknięte przy kichnięciu
      let eye = null;
      if (idle(a) && cyc(now, 3.7, .16, .4) >= 0) eye = 'swi_oko_zamkniete';
      if (e && (e.k === 'coin' || e.k === 'coinS') && t > .35 && t < (e.k === 'coin' ? 1.3 : .9)) eye = 'swi_oko_wesole';
      if (e && e.k === 'blink' && t < .16) eye = 'swi_oko_zamkniete';
      if (e && e.k === 'party' && t > .3 && t < 2.6) eye = 'swi_oko_wesole';
      if (e && e.k === 'sneeze' && t > .2 && t < .55) eye = 'swi_oko_zamkniete';
      if (eye) part(a, eye, EYE.x, EYE.y + .02, .44);
      // moneta wpada w szparę: spada z przyspieszeniem, kręci się, chowa za krawędź szpary
      const coin = (t0, gold, stay) => {
        const q = t - t0; if (q < 0) return;
        const fall = .35, y0 = SLOT.y - 1.3;
        let y = q < fall ? y0 + (SLOT.y - y0) * easeIn(q / fall) : SLOT.y, sink = 0;
        if (q >= fall) { sink = stay && q < fall + 1 ? .25 : clamp((q - fall - (stay ? 1 : 0)) / .12); if (sink >= 1) return; }
        const key = 'c' + t0;
        if (q >= fall && !s.snd[key]) { s.snd[key] = 1; if (a.st.sound) { a.tone(1800, .12, 'triangle', .06); setTimeout(() => a.tone(2500, .18, 'sine', .04), 50); } }
        const c = a.ctx; c.save(); c.beginPath(); c.rect(0, 0, a.S, a.CY + (SLOT.y + .02) * a.R); c.clip();
        part(a, 'swi_moneta', SLOT.x, y + sink * .35, .36, -.35, 1, .5, .5, q < fall ? Math.max(.2, Math.abs(Math.cos(q * 16))) : 1, 1);
        c.restore();
        if (gold && q > fall && q < fall + 1) part(a, 'zdz_blysk', SLOT.x + .25, SLOT.y - .25, .35 * easeOutBack((q - fall) / .25), q * 2, 1 - clamp((q - fall - .7) / .3));
      };
      if (e && (e.k === 'coin' || e.k === 'coinS')) coin(0);
      if (e && e.k === 'party') for (let i = 0; i < 6; i++) coin(i * .13, i === 5, i === 5);
      // kichnięcie: chmurka przy ryjku i moneta wyskakuje ze szpary
      if (e && e.k === 'sneeze') {
        const q = t - .35;
        if (q > 0 && q < .8) part(a, 'swi_kichniecie', SNOUT.x - .2 - q * .5, SNOUT.y, .55 * easeOutBack(q / .2), 0, 1 - clamp((q - .45) / .35), .7, .5, -1, 1);
        if (q > 0 && !s.snd.sneeze) { s.snd.sneeze = 1; if (a.st.sound) a.noise(.18, .3, 2200); }
        if (q > .02 && q < 1.4) {
          const x = SLOT.x + q * .9, y = SLOT.y - 1.7 * q + 2.2 * q * q;
          part(a, 'swi_moneta', x, y, .32, q * 9, 1 - clamp((q - 1.1) / .3), .5, .5, Math.max(.2, Math.abs(Math.cos(q * 18))), 1);
        }
      }
    },
  });

  // ------------------------------------------------------------ 5.4 Stłuczony stoper
  const CRACK_ANG = [2.3, .75, 3.9, 5.5, 1.6];   // przy brzegu, z dala od pasa cyfr
  const CRACKS = ['sto_rysa1', 'sto_rysa2', 'sto_rysa3'];
  add({id: 'stoper', name: 'Stłuczony stoper', bezel: 'sto_ramka', face: ['#FBFBFB', '#E1E4E8'], dig: '#2B2D42',
    d: {spoczynek: 'Po rysach przy brzegu szybki co kilka sekund przelatuje błysk.', perfekt: 'Wymiana szybki: popękana odskakuje w bok i znika, z drugiej strony wlatuje nowa i wskakuje z kliknięciem.', pudlo: '„Trzask”: przybywa rysa przy brzegu, okruch spada.', exact: 'Stara szybka rozpryskuje się na kawałki lecące na zewnątrz, z góry spada nowa ze złotym błyskiem.', blind: 'Błysk po rysach staje.'}}, {
    box: [-1.5, 1.5, -2.05, 1.45],
    xf(now) {   // DOBRZE: stoper drgnie jak po wciśnięciu koronki
      const e = st5('stoper').ev; if (!e || e.k !== 'tick') return null;
      const t = now - e.at; return t < .4 ? {dy: .02 * Math.sin(t * 40) * Math.exp(-t * 9)} : null;
    },
    result(kind, now, a) {
      const s = st5('stoper'); s.cracks = s.cracks || [];
      if (kind === 'exact') {
        s.ev = {k: 'shatter', at: now, old: s.cracks}; s.cracks = [];
        s.shards = Array.from({length: 14}, (_, i) => ({ang: i / 14 * Math.PI * 2 + Math.random() * .3, r0: .45 + Math.random() * .45, n: i % 2 ? 'sto_okruch1' : 'sto_okruch2', spin: (Math.random() - .5) * 8}));
        if (a.st.sound) { a.noise(.25, .3, 4000); setTimeout(() => click(a), 800); }
      } else if (kind === 'perfect') {
        s.ev = {k: 'swap', at: now, old: s.cracks}; s.cracks = [];
        if (a.st.sound) setTimeout(() => click(a), 900);
      } else if (kind === 'great') { s.ev = {k: 'glint', at: now}; if (a.st.sound) a.tone(3000, .06, 'sine', .03);   // ŚWIETNIE: błysk po szybce
      } else if (kind === 'good') { s.ev = {k: 'tick', at: now}; click(a);                                       // DOBRZE: tik koronki
      } else if (kind === 'miss' || kind === 'early') {
        if (s.cracks.length < 5) s.cracks.push({n: CRACKS[s.cracks.length % 3], ang: CRACK_ANG[s.cracks.length], at: now});
        s.drop = {at: now, ang: CRACK_ANG[s.cracks.length - 1] ?? 2.3};
        if (a.st.sound) { a.noise(.08, .3, 5000); a.tone(3200, .04, 'square', .03); }
      }
    },
    overFace(a) {
      const s = st5('stoper'), now = a.now;
      if (!s.cracks) s.cracks = [{n: 'sto_rysa1', ang: CRACK_ANG[0], at: -9}, {n: 'sto_rysa2', ang: CRACK_ANG[1], at: -9}];
      const e = s.ev, t = e ? now - e.at : 99;
      // sc > 1: szybka uniesiona nad tarczą (większa, pod nią cień), jak wyciągana palcami
      const glass = (cracks, dx, dy, rot, alpha, gold, sc = 1) => {
        const c = a.ctx; c.save(); c.globalAlpha = alpha;
        if (sc > 1.001) {
          const lift = (sc - 1) / .1;
          c.save(); c.fillStyle = `rgba(40,30,20,${.22 * lift})`; c.filter = `blur(${a.R * .05}px)`;
          c.beginPath(); c.arc(a.C + (dx + .07 * lift) * a.R, a.CY + (dy + .1 * lift) * a.R, a.R, 0, Math.PI * 2); c.fill(); c.restore();
        }
        c.translate(a.C + dx * a.R, a.CY + dy * a.R); c.rotate(rot); c.scale(sc, sc); c.translate(-a.C, -a.CY);
        c.beginPath(); c.arc(a.C, a.CY, a.R * 1.03, 0, Math.PI * 2); c.clip();
        if (gold) c.filter = 'sepia(1) saturate(2) hue-rotate(-12deg)';
        part(a, 'sto_szybka', 0, 0, 2.0, 0, gold ? .35 : .5);
        c.filter = 'none';
        const sh = idle(a) ? cyc(now, 3.1, .5) : -1;
        cracks.forEach((k, i) => {
          const grow = k.at > 0 ? easeOutBack((now - k.at) / .12) : 1;
          const x = Math.cos(k.ang) * .84, y = Math.sin(k.ang) * .84;   // przy samym brzegu, z dala od cyfr
          part(a, k.n, x, y, .38 * grow, k.ang + 1.2, .85);
          if (sh >= 0 && (i % 2 === Math.floor(now / 3.1) % 2)) {   // błysk przelatuje po rysie
            c.save(); c.globalCompositeOperation = 'lighter'; part(a, k.n, x, y, .38, k.ang + 1.2, .5 * Math.sin(sh * Math.PI)); c.restore();
          }
        });
        c.restore();
      };
      if (e && e.k === 'swap' && t < 1.1) {
        // stara: unosi się (0–0,18 s), potem odjeżdża w lewo; nowa: wjeżdża uniesiona z prawej
        // (0,4–0,72 s) i opada na miejsce z małym dobiciem (do 0,9 s, wtedy klik)
        const up = easeOut(t / .18), qo = easeIn((t - .18) / .32);
        if (qo < 1) glass(e.old, -qo * 2.4, -qo * .3, -qo * .35, 1 - qo * .5, false, 1 + .1 * up);
        if (t > .4) {
          const qi = easeOut((t - .4) / .32), down = t < .72 ? 0 : easeOutBack((t - .72) / .18, 2.2);
          glass([], (1 - qi) * 2.4, 0, (1 - qi) * .3, Math.min(1, qi * 2), false, 1.1 - .1 * down);
        }
        return;
      }
      if (e && e.k === 'shatter' && t < 1.5) {   // nowa (złota) szybka wkładana jak przy PERFEKCIE: wjeżdża uniesiona, opada
        if (t > .3) {
          const qi = easeOut((t - .3) / .32), down = t < .62 ? 0 : easeOutBack((t - .62) / .18, 2.2);
          glass([], (1 - qi) * 2.4, 0, (1 - qi) * .3, Math.min(1, qi * 2), t < 1.4, 1.1 - .1 * down);
        }
        return;
      }
      glass(s.cracks, 0, 0, 0, 1);
      if (e && e.k === 'glint' && t < .7) {   // ŚWIETNIE: jasny pas przelatuje po szybce (pod cyframi)
        const c = a.ctx, R = a.R, q = easeInOut(t / .7), p = q * 1.6 - .3;
        c.save(); c.beginPath(); c.arc(a.C, a.CY, R, 0, Math.PI * 2); c.clip();
        const g = c.createLinearGradient(a.C - R, a.CY - R, a.C + R, a.CY + R);
        g.addColorStop(clamp(p - .1), 'rgba(255,255,255,0)'); g.addColorStop(clamp(p), 'rgba(255,255,255,.55)'); g.addColorStop(clamp(p + .1), 'rgba(255,255,255,0)');
        c.fillStyle = g; c.fillRect(a.C - R, a.CY - R, 2 * R, 2 * R); c.restore();
      }
    },
    front(a) {
      const s = st5('stoper'), now = a.now, e = s.ev, t = e ? now - e.at : 99;
      if (e && e.k === 'shatter' && t < .9 && s.shards) s.shards.forEach(sh => {   // kawałki lecą na zewnątrz, od cyfr
        const r = sh.r0 + easeOut(t / .9) * 1.6;
        part(a, sh.n, Math.cos(sh.ang) * r, Math.sin(sh.ang) * r + t * t * .6, .22, sh.spin * t, 1 - clamp((t - .6) / .3));
      });
      if (s.drop && now - s.drop.at < 1) {   // okruch spada z nowej rysy i znika pod ramką
        const q = now - s.drop.at, x = Math.cos(s.drop.ang) * .9, y = Math.sin(s.drop.ang) * .9 + 1.4 * q * q;
        part(a, 'sto_okruch1', x, y, .16, q * 6, 1 - clamp((q - .6) / .4));
      }
    },
  });

  // ------------------------------------------------------------ 5.5 Herbata w pochmurny dzień
  add({id: 'herbata', name: 'Herbata w pochmurny dzień', bezel: 'her_ramka', face: ['#A26A32', '#5C3714'], dig: '#FFF6E8',
    d: {spoczynek: 'Dwie smużki pary unoszą się przy brzegu filiżanki, chmurka sunie powoli po górze.', perfekt: 'Zza chmurki wygląda słońce, po herbacie przebiega złoty błysk.', pudlo: 'Chmurka ciemnieje i spadają z niej trzy krople, na herbacie kółka.', exact: 'Chmurka rozdziela się na dwie połówki, wychodzi całe słońce, po herbacie rozchodzi się złoty krąg. Potem chmurka wraca.', blind: 'Para i chmurka stają.'}}, {
    box: [-1.75, 1.75, -1.85, 1.65],
    result(kind, now, a) {
      const s = st5('herbata');
      if (kind === 'exact') s.ev = {k: 'sun', at: now};
      else if (kind === 'perfect') s.ev = {k: 'peek', at: now};
      else if (kind === 'miss' || kind === 'early') s.ev = {k: 'rain', at: now};
      else if (kind === 'great') s.ev = {k: 'peekS', at: now};   // ŚWIETNIE: słońce wychyla się tylko trochę
      else if (kind === 'good') s.ev = {k: 'swirl', at: now};    // DOBRZE: para się zawinie
    },
    overFace(a) {   // złoty błysk i złote kręgi na herbacie (pod cyframi)
      const s = st5('herbata'), e = s.ev, t = e ? a.now - e.at : 99, c = a.ctx;
      if (e && e.k === 'peek' && t < 1.1) {
        const q = easeInOut((t - .25) / .7); if (q > 0 && q < 1) {
          c.save(); c.strokeStyle = 'rgba(255,214,110,.75)'; c.lineWidth = a.R * .06; c.lineCap = 'round';
          c.beginPath(); c.arc(a.C, a.CY, a.R * .82, -2.6 + q * 2.2, -2.2 + q * 2.2); c.stroke(); c.restore();
        }
      }
      if (e && e.k === 'sun') for (let i = 0; i < 2; i++) {
        const q = (t - .45 - i * .35) / 1.3; if (q <= 0 || q >= 1) continue;
        c.save(); c.strokeStyle = `rgba(255,205,90,${.8 * (1 - q)})`; c.lineWidth = a.R * .05 * (1 - q * .5);
        c.beginPath(); c.arc(a.C, a.CY, a.R * (.12 + .85 * easeOut(q)), 0, Math.PI * 2); c.stroke(); c.restore();
      }
      if (e && e.k === 'rain') for (let i = 0; i < 3; i++) {   // kółka po kroplach przy górnym brzegu herbaty
        const q = (t - .55 - i * .18) / .6; if (q <= 0 || q >= 1) continue;
        const x = s.cloudX - .25 + i * .25;
        c.save(); c.strokeStyle = `rgba(255,240,220,${.6 * (1 - q)})`; c.lineWidth = a.R * .015;
        c.beginPath(); c.ellipse(a.C + x * a.R, a.CY - .82 * a.R, a.R * (.03 + q * .12), a.R * (.012 + q * .05), 0, 0, Math.PI * 2); c.stroke(); c.restore();
      }
    },
    front(a) {
      const s = st5('herbata'), e = s.ev, now = a.now, t = e ? now - e.at : 99;
      const run = idle(a);
      s.ct = (s.ct || 0) + (run ? .016 : 0) + (e && e.k === 'swirl' && t < .8 ? .05 * (1 - t / .8) : 0);
      // para: dwie smużki przy brzegu (nad cyframi, nie na nich), każda w innej fazie
      [[-.5, 0], [.45, 1.4]].forEach(([x, ph], i) => {
        const q = ((s.ct * .4 + ph / 2.8) % 1 + 1) % 1;
        part(a, i ? 'her_para2' : 'her_para1', x + Math.sin(q * 6 + i) * .06, -.72 - q * .45, .46, Math.sin(q * 4) * .1, Math.sin(q * Math.PI) * .75);
      });
      // chmurka: sunie w tę i z powrotem po górze
      s.cloudX = Math.sin(s.ct * .35) * .75;
      const cx = s.cloudX, cy = -1.35;
      if (e && (e.k === 'peek' || e.k === 'peekS') && t < 1.4) {
        const up = (t < .35 ? easeOutBack(t / .35) : t > 1 ? 1 - easeIn((t - 1) / .4) : 1) * (e.k === 'peekS' ? .5 : 1);
        part(a, 'her_slonce', cx + .15, cy - .05 - up * .32, .42, 0, Math.min(1, up * 1.5));
      }
      if (e && e.k === 'sun' && t < 3.2) {   // do 3,2 s, potem zwykła chmurka (ta sama, co pojawiła się z przezroczystości)
        const up = easeOutBack(t / .5), out = t > 2.6 ? easeIn((t - 2.6) / .6) : 0;
        part(a, 'her_slonce', 0, -1.35 - up * .2 + out * .3, .7 * up, 0, 1 - out);
        const sp = easeOut((t - .1) / .8), fade = 1 - clamp((t - .2) / .7);
        const c = a.ctx, X = a.C + cx * a.R;
        if (fade > 0) [-1, 1].forEach(sd => {   // dwie połówki chmurki odpływają na boki i znikają całkiem
          c.save(); c.beginPath(); sd < 0 ? c.rect(0, 0, X, a.S) : c.rect(X, 0, a.S, a.S); c.clip();
          part(a, 'her_chmurka', cx + sd * sp * .9, cy, .58, 0, fade);
          c.restore();
        });
        if (t > 2.5) part(a, 'her_chmurka', cx, cy, .58 * (.92 + .08 * easeOut((t - 2.5) / .7)), 0, easeInOut((t - 2.5) / .7));   // nowa chmurka
        return;
      }
      const rain = e && e.k === 'rain' && t < 1.5;
      part(a, rain ? 'her_chmura_deszcz' : 'her_chmurka', cx, cy + (rain ? .02 * Math.sin(t * 30) * (t < .2 ? 1 : 0) : 0), .58);
      if (rain) for (let i = 0; i < 3; i++) {
        const q = (t - .2 - i * .18) / .35; if (q <= 0 || q >= 1) continue;
        part(a, 'her_kropla', cx - .25 + i * .25, cy + .25 + easeIn(q) * .3, .14, 0, 1 - clamp((q - .8) / .2));
      }
    },
  });

  // ------------------------------------------------------------ 5.6 Klepsydra Chronosa
  // Piasek z fizyką: ok. 200 ziarenek w układzie ramki (obraca się z nią), zderzenia między sobą
  // i ze ściankami baniek (mapa odległości z tools/art/klepsydra_banki.py), tarcie, więc robi
  // się lejek na górze i kopczyk na dole. Szyjka jest za tarczą: ziarenko przy wylocie górnej
  // bańki przechodzi do wlotu dolnej (najwyżej SAND_RATE na sekundę). Grawitacja w układzie ramki
  // zależy od obrotu ramki i przechyłu całego skina, więc piasek osypuje się przy przechyleniu
  // i przy obrocie. Po obrocie klepsydra zostaje odwrócona (bez podmiany ramki), piasek leci dalej.
  const SAND_N = 460, SAND_G = .018, SAND_RATE = 26, SAND_GRAV = 14, OVER = .028;   // OVER: przekręcenie po obrocie (ok. 1,6°)
  const KB = {};
  fetch('/out/partia5/cut/kle_banki.json').then(r => r.json()).then(o => { o.dv = Uint8Array.from(o.d, ch => ch.charCodeAt(0) - 48); KB.o = o; }).catch(() => {});
  function kDist(o, x, y) {   // odległość od ścianki bańki w promieniach (≤ 0: ścianka albo poza)
    const fx = (x - o.x0) / o.cell - .5, fy = (y - o.y0) / o.cell - .5, ix = Math.floor(fx), iy = Math.floor(fy);
    if (ix < 0 || iy < 0 || ix >= o.nx - 1 || iy >= o.ny - 1) return -1;
    const tx = fx - ix, ty = fy - iy, d = o.dv, n = o.nx, k = iy * n + ix;
    const v = (d[k] * (1 - tx) + d[k + 1] * tx) * (1 - ty) + (d[k + n] * (1 - tx) + d[k + n + 1] * tx) * ty;
    return v * .5 * o.cell - .5 * o.cell;
  }
  function sandInit(o) {   // 40% piasku w górnej bańce, reszta w dolnej, ułożone od dna
    const g = SAND_G, pts = [], nTop = Math.round(SAND_N * .4);
    const fill = (n, yStart, dir) => {
      for (let y = yStart, row = 0; pts.length < n && Math.abs(y) < 3.1; y += dir * g * 1.75, row++) {
        for (let x = -1 + (row % 2) * g; x < 1 && pts.length < n; x += g * 2.02) {
          if (kDist(o, x, y) > g) pts.push({x, y, px: x, py: y});
        }
      }
    };
    fill(nTop, o.wylotA[1] - g, -1);
    const top = pts.length;
    fill(SAND_N, 2.9, -1);
    pts.forEach((p, i) => { p.c = i % 3; });
    return {pts, tokens: 0, top};
  }
  function sandStep(sim, o, gx, gy, dt) {
    const g = sim.g || SAND_G, D = 2 * g, pts = sim.pts, acc = SAND_GRAV * dt * dt;
    for (const p of pts) {
      let vx = (p.x - p.px) * .996, vy = (p.y - p.py) * .996;
      p.px = p.x; p.py = p.y; p.x += vx + gx * acc; p.y += vy + gy * acc;
    }
    // szyjka: ziarenko przy wylocie bańki, która jest teraz na górze, przechodzi do drugiej
    const down = gy > .35 ? 1 : gy < -.35 ? -1 : 0;
    if (down) {
      sim.tokens = Math.min(2, sim.tokens + SAND_RATE * dt);
      const out = down > 0 ? o.wylotA : o.wylotB, inn = down > 0 ? o.wylotB : o.wylotA;
      for (const p of pts) {
        if (sim.tokens < 1) break;
        if (Math.abs(p.x) < .09 && Math.abs(p.y - out[1]) < .08 && Math.sign(p.y) === -down) {   // szersza szyjka: drobny piasek nie zatyka
          p.x = (Math.random() - .5) * g * .6; p.y = inn[1] + down * g * 1.2; p.px = p.x; p.py = p.y - down * .012;
          sim.tokens -= 1;
        }
      }
    }
    for (let it = 0; it < 3; it++) {
      const H = new Map(), key = (i, j) => i * 4096 + j;
      for (const p of pts) { const k = key(Math.floor(p.x / D) + 2048, Math.floor(p.y / D) + 2048); let b = H.get(k); if (!b) H.set(k, b = []); b.push(p); }
      for (const p of pts) {
        const ci = Math.floor(p.x / D) + 2048, cj = Math.floor(p.y / D) + 2048;
        for (let di = -1; di <= 1; di++) for (let dj = -1; dj <= 1; dj++) {
          const b = H.get(key(ci + di, cj + dj)); if (!b) continue;
          for (const q of b) {
            if (q === p) continue;
            const dx = q.x - p.x, dy = q.y - p.y, d2 = dx * dx + dy * dy;
            if (d2 >= D * D || d2 < 1e-12) continue;
            const d = Math.sqrt(d2), push = (D - d) * .25, nx = dx / d, ny = dy / d;
            p.x -= nx * push; p.y -= ny * push; q.x += nx * push; q.y += ny * push;
            // tarcie między ziarenkami: wyrównanie prędkości stycznej, żeby trzymał się kopczyk
            const rvx = (q.x - q.px) - (p.x - p.px), rvy = (q.y - q.py) - (p.y - p.py), tn = rvx * -ny + rvy * nx;
            const f = tn * .09;   // trochę więcej tarcia zamiast zamrażania ziarenek (zamrożone utykały) p.px -= -ny * f; p.py -= nx * f; q.px += -ny * f; q.py += nx * f;
          }
        }
      }
      for (const p of pts) {
        const w = kDist(o, p.x, p.y);
        if (w < g) {
          const e = o.cell, gxd = kDist(o, p.x + e, p.y) - kDist(o, p.x - e, p.y), gyd = kDist(o, p.x, p.y + e) - kDist(o, p.x, p.y - e), L = Math.hypot(gxd, gyd);
          if (L > 1e-9) { p.x += gxd / L * (g - w); p.y += gyd / L * (g - w); p.px += (p.x - p.px) * .15; p.py += (p.y - p.py) * .15; }
          else { const cy = p.y < 0 ? -2.15 : 2.15; p.x *= .9; p.y += (cy - p.y) * .1; p.px = p.x; p.py = p.y; }   // zgubione: z powrotem do bańki
        }
      }
    }
  }
  const SANDC = ['#D9B36A', '#C79A52', '#E8CB8C'], GOLDC = ['#FFD34D', '#F0B12C', '#FFE58F'];
  add({id: 'klepsydra', name: 'Klepsydra Chronosa', bezel: 'kle_ramka', face: ['#FFF6E2', '#EEDDB4'], dig: '#4A3006',
    d: {spoczynek: 'Piasek z fizyką przesypuje się cienką strużką, na górze robi się lejek, na dole rośnie kopczyk. Nie odmierza rundy.', perfekt: 'Klepsydra obraca się o pół obrotu wokół tarczy (z wyprzedzeniem i dobiciem) i zostaje odwrócona, piasek zaczyna się przesypywać w drugą stronę. Tarcza stoi, żeby cyfry nie były do góry nogami.', pudlo: 'Cała klepsydra przechyla się, piasek osypuje się na bok, potem wraca do pionu z dobiciem.', exact: 'Półtora obrotu (trzy połówki, więc piasek na koniec znów się przesypuje), piasek robi się złoty i iskrzy.', blind: 'Piasek staje w miejscu.'}}, {
    result(kind, now, a) {
      const s = st5('klepsydra');
      if (s.ev && s.ev.turns && !s.ev.done) { s.orient = (s.orient || 0) + s.ev.turns * Math.PI; s.ev.done = 1; }   // poprzedni obrót dokończony od razu
      if (kind === 'exact') { s.ev = {k: 'spin', at: now, turns: 3}; s.goldAt = now; }
      else if (kind === 'perfect') s.ev = {k: 'flip', at: now, turns: 1};
      else if (kind === 'miss' || kind === 'early') s.ev = {k: 'tilt', at: now};
      else if (kind === 'great') s.ev = {k: 'rock', at: now};     // ŚWIETNIE: kołysze się o kilka stopni, piasek się przesypuje
      else if (kind === 'good') s.ev = {k: 'twitch', at: now};    // DOBRZE: drgnie
    },
    rot(now) {   // obrót ramki z piaskiem (tarcza stoi), trwały: po obrocie zostaje odwrócona
      const s = st5('klepsydra'), e = s.ev, base = s.orient || 0;
      if (!e || !e.turns || e.done) return base;
      const t = now - e.at, T = e.turns * Math.PI;
      let r;
      if (e.k === 'flip') {
        if (t < .12) r = -.08 * easeOut(t / .12);                               // wyprzedzenie
        else if (t < .62) r = -.08 + (T + .08 + OVER) * easeInOut((t - .12) / .5);   // obrót trochę za daleko
        else if (t < .92) r = T + OVER * (1 - easeInOut((t - .62) / .3));            // i spokojny powrót do pionu
        else { s.orient = base + T; e.done = 1; return s.orient; }
      } else {
        if (t < .15) r = -.1 * easeOut(t / .15);
        else if (t < 1.75) r = -.1 + (T + .1 + OVER) * easeInOut((t - .15) / 1.6);
        else if (t < 2.1) r = T + OVER * (1 - easeInOut((t - 1.75) / .35));
        else { s.orient = base + T; e.done = 1; return s.orient; }
      }
      return base + r;
    },
    xf(now) {   // pudło: przechyla się cała (z tarczą), wraca z dobiciem
      const e = st5('klepsydra').ev; if (!e) return null;
      const t = now - e.at;
      if (e.k === 'rock') return t < 1.6 ? {rot: .075 * Math.sin(t * 7) * Math.exp(-t * 2.2)} : null;
      if (e.k === 'twitch') return t < .5 ? {rot: .02 * Math.sin(t * 24) * Math.exp(-t * 7)} : null;
      if (e.k !== 'tilt') return null;
      if (t < .2) return {rot: .3 * easeOut(t / .2)};
      return t < 1.6 ? {rot: .3 * wobble(t - .2, 6, 2.8)} : null;
    },
    back(a) {
      const s = st5('klepsydra'), now = a.now, o = KB.o; if (!o) return;
      if (!s.sim) s.sim = sandInit(o);
      const rot = this.rot(now), x = a.st.reduce ? null : this.xf(now), th = rot + (x && x.rot || 0);
      const dtF = Math.min(.05, Math.max(0, now - (s.last || now))); s.last = now;
      if (!a.hid && !a.st.reduce) {
        const n = Math.max(1, Math.round(dtF / (1 / 120)));
        for (let i = 0; i < n && dtF > 0; i++) sandStep(s.sim, o, Math.sin(th), Math.cos(th), dtF / n);
      }
      const gold = s.goldAt && now - s.goldAt < 3.5, c = a.ctx, R = a.R, rr = SAND_G * 1.6 * R;
      c.save(); c.translate(a.C, a.CY); c.rotate(rot);
      for (let k = 0; k < 3; k++) {
        c.fillStyle = (gold ? GOLDC : SANDC)[k]; c.beginPath();
        for (const p of s.sim.pts) if (p.c === k) { c.moveTo(p.x * R + rr, p.y * R); c.arc(p.x * R, p.y * R, rr, 0, Math.PI * 2); }
        c.fill();
      }
      c.restore();
      if (gold && !a.st.reduce && Math.random() < .35) {   // iskry przy złotym piasku
        const p = s.sim.pts[Math.floor(Math.random() * s.sim.pts.length)], cs = Math.cos(rot), sn = Math.sin(rot);
        a.addPart({type: 'star', x: p.x * cs - p.y * sn, y: p.x * sn + p.y * cs, vx: 0, vy: -.25, life: .6, age: 0, s: .03, rot: 0, color: '#FFE27A'});
      }
    },
    bezel(a) { bezelRot(a, 'kle_ramka', this.rot(a.now)); },
  });

  // ------------------------------------------------------------ 5.7 Zrywany kalendarz (wersje A i B)
  // Dzień i miesiąc z zegara urządzenia. A: cała skórka to kartka zrywanego kalendarza, data na
  // czerwonym pasku. B: zegar z klapkami (dwie klapki dnia i klapka miesiąca), liczby rysuje kod.
  const MIES_D = ['stycznia', 'lutego', 'marca', 'kwietnia', 'maja', 'czerwca', 'lipca', 'sierpnia', 'września', 'października', 'listopada', 'grudnia'];
  const MIES_S = ['STY', 'LUT', 'MAR', 'KWI', 'MAJ', 'CZE', 'LIP', 'SIE', 'WRZ', 'PAŹ', 'LIS', 'GRU'];
  const NAIL = {x: 0, y: -2.45}, HDR_Y = -1.93, CORNER = {x: 1.4, y: 1.62};
  // okienka klapek (wersja B), zmierzone na ramce: x od, x do; górna połowa od, zawias, dolna do
  // domyślnie okienka ramki B; dla innych ramek z klapkami brane z meta.json (okna, klapki: partia5c_cut.py)
  let FL = [{x0: -1.061, x1: -.646}, {x0: -.523, x1: -.108}, {x0: .04, x1: 1.065, wide: true}], FT = -1.963, FH = -1.6245, FB = -1.28;
  const KAL_BEZ = {a: 'kala_ramka', b: 'kalb_ramka', c: 'kalc_ramka', d: 'kald_ramka'}, BRACKET = {x: 0, y: -2.6};
  const ding = (a, f = 1760, v = .06) => { if (a.st.sound) { a.tone(f, .9, 'sine', v); a.tone(f * 1.5, .5, 'sine', v * .4); a.tone(f * 2.76, .25, 'sine', v * .25); } };
  const flipText = (i, d) => i === 0 ? String(Math.floor(d.getDate() / 10)) : i === 1 ? String(d.getDate() % 10) : MIES_S[d.getMonth()];
  const randText = i => i < 2 ? String(Math.floor(Math.random() * 10)) : MIES_S[Math.floor(Math.random() * 12)];
  const FD = .1;   // czas jednego przeskoku klapki
  function flapPlan(s, now, kind) {   // plan przeskoków każdej klapki: [{at, from, to, stuck}]
    const d = new Date(), plan = [[], [], []];
    FL.forEach((w, i) => {
      const cur = flipText(i, d);
      if (kind === 'perfect') {
        let prev = cur, t = now + i * .06;
        for (let k = 0; k < 4; k++) { const to = k === 3 ? cur : randText(i); plan[i].push({at: t, from: prev, to}); prev = to; t += FD; }
      } else if (kind === 'exact') {
        let prev = cur, t = now + i * .05;
        for (let k = 0; k < 7; k++) { const to = k === 6 ? '★' : randText(i); plan[i].push({at: t, from: prev, to}); prev = to; t += FD * (k > 3 ? 1.5 : 1); }
        plan[i].push({at: now + 2.1 + i * .08, from: '★', to: cur});
      } else if (kind === 'great' && i === 1) {   // ŚWIETNIE: jedność dnia przeskakuje raz w przód i wraca
        const nx = String((+cur + 1) % 10);
        plan[i].push({at: now, from: cur, to: nx}, {at: now + .45, from: nx, to: cur});
      } else if (kind === 'good' && i === 1) {    // DOBRZE: klapka tylko drgnie
        plan[i].push({at: now, from: cur, to: cur, stuck: 1, short: 1});
      } else if (kind === 'miss' && i === 2) {
        plan[i].push({at: now + .05, from: cur, to: cur, stuck: 1});
      } else if (kind === 'day') {
        plan[i].push({at: now + i * .08, from: s.lastText ? s.lastText[i] : cur, to: cur});
      }
    });
    s.plan = plan; s.ticks = {};
  }
  function flapDraw(a, i, from, to, q, stuckT) {   // klapka i w trakcie przeskoku q (0..1) albo stoi (q = 1)
    const w = FL[i], c = a.ctx, R = a.R, x = a.C + w.x0 * R, wd = (w.x1 - w.x0) * R;
    const yT = a.CY + FT * R, yH = a.CY + FH * R, yB = a.CY + FB * R;
    const half = (txt, top, sy) => {   // połowa karty: sy ściska ją do zawiasu
      if (sy <= .01) return;
      const gold = txt === '★', n = 'kalb_' + (top ? 'gora' : 'dol') + (gold ? '_zlota' : w.wide ? '_szeroka' : ''), img = a.IMG[n];
      const y0 = top ? yT : yH, h = top ? yH - yT : yB - yH;
      c.save();
      c.translate(0, top ? yH : yH); c.scale(1, sy); c.translate(0, -yH);
      if (a.ok(img)) c.drawImage(img, x, y0, wd, h);
      if (!gold) {
        c.beginPath(); c.rect(x, y0, wd, h); c.clip();
        c.fillStyle = '#2B2D42'; c.textAlign = 'center'; c.textBaseline = 'middle';
        c.font = `800 ${(w.wide ? .3 : .42) * R}px Nunito, system-ui, sans-serif`;
        c.fillText(txt, x + wd / 2, yH + R * .02);
      }
      if (sy < 1) { c.fillStyle = `rgba(0,0,0,${(1 - sy) * .45})`; c.fillRect(x, y0, wd, h); }
      c.restore();
    };
    // cień spadającej klapki na kartę pod nią (im bardziej pochylona, tym dłuższy i jaśniejszy)
    const shade = (top, amt) => {
      if (amt <= 0) return;
      const y0 = top ? yT : yH, h = top ? yH - yT : yB - yH, g = c.createLinearGradient(0, yH, 0, top ? yT : yB);
      g.addColorStop(0, `rgba(20,15,10,${.35 * amt})`); g.addColorStop(Math.min(1, .2 + amt * .8), 'rgba(20,15,10,0)');
      c.fillStyle = g; c.fillRect(x, y0, wd, h);
    };
    c.save(); c.beginPath(); c.rect(x - 2, yT - 2, wd + 4, yB - yT + 4); c.clip();
    if (q >= 1) { half(to, true, 1); half(to, false, 1); }
    else {
      half(to, true, 1); half(from, false, 1);
      if (q < .5) { const sy = 1 - q / .5; shade(false, 1 - sy); half(from, true, sy); }
      else { const sy = (q - .5) / .5; shade(false, (1 - sy) * .8); half(to, false, sy); }
    }
    // szczelina zawiasu i miękkie cieniowanie górnej i dolnej połowy (karty wyglądają na wypukłe)
    const g1 = c.createLinearGradient(0, yT, 0, yH), g2 = c.createLinearGradient(0, yH, 0, yB);
    g1.addColorStop(0, 'rgba(255,255,255,.12)'); g1.addColorStop(.75, 'rgba(0,0,0,0)'); g1.addColorStop(1, 'rgba(0,0,0,.18)');
    g2.addColorStop(0, 'rgba(0,0,0,.22)'); g2.addColorStop(.3, 'rgba(0,0,0,0)'); g2.addColorStop(1, 'rgba(0,0,0,.1)');
    c.fillStyle = g1; c.fillRect(x, yT, wd, yH - yT); c.fillStyle = g2; c.fillRect(x, yH, wd, yB - yH);
    c.fillStyle = 'rgba(25,20,15,.85)'; c.fillRect(x, yH - R * .008, wd, R * .016);
    c.restore();
  }
  function cornerDraw(a, lift) {   // róg kartki (wersja A): wycinek obrazka z zagiętym rogiem
    const i = a.IMG.kala_rog; if (!a.ok(i) || lift <= 0) return;
    const c = a.ctx, R = a.R, sz = .75 * R * (.6 + .4 * lift), iw = i.naturalWidth, ih = i.naturalHeight;
    c.save(); c.globalAlpha = Math.min(1, lift * 1.5);
    c.drawImage(i, iw * .45, ih * .45, iw * .55, ih * .55, a.C + CORNER.x * R - sz, a.CY + CORNER.y * R - sz * ih / iw, sz, sz * ih / iw);
    c.restore();
  }
  add({id: 'kalendarz', name: 'Zrywany kalendarz', bezel: 'kala_ramka', face: ['#FFFDF8', '#F1E9DA'], dig: '#2B2D42',
    d: {spoczynek: 'Dzisiejsza data z zegara urządzenia. A: na czerwonym pasku kartki, róg kartki czasem unosi się od przeciągu. B: na klapkach (dzień i miesiąc).', perfekt: 'A: kalendarz kołysze się na gwoździu, róg trzepocze i się wygładza. B: klapki przelatują kilka razy z klekotem i wracają do daty.', pudlo: 'A: róg kartki zagina się i zostaje zagięty do następnego PERFEKTU. B: klapka miesiąca zacina się w połowie, drga i dopiero spada.', exact: 'A: kartka zrywa się i odlatuje, pod nią na chwilę złota kartka, zostają strzępki. B: klapki kręcą się i stają na złotych gwiazdkach, potem wraca data. O północy kartka (klapki) zmienia się sama.', blind: 'Róg i klapki stoją.'}}, {
    // wybrany 2.12: Dworcowy (c). Pozostałe wersje zostają w kodzie bez przełącznika (adres #kalendarz?wersja=d itd.)
    wer0: 'c',
    bezelFor: v => KAL_BEZ[v] || 'kala_ramka',
    result(kind, now, a) {
      const s = st5('kalendarz');
      if (kind === 'exact') { s.ev = {k: 'tear', at: now, gold: true}; s.rog = false; if (a.st.sound) a.noise(.22, .25, 3000); }
      else if (kind === 'perfect') { s.ev = {k: 'swing', at: now}; s.rog = false; if (a.st.sound && (a.st.wer.kalendarz || 'c') === 'a') a.noise(.12, .12, 2500); }
      else if (kind === 'miss' || kind === 'early') { s.ev = {k: 'fold', at: now}; s.rog = true; s.rogAt = now; if (a.st.sound && (a.st.wer.kalendarz || 'c') === 'a') a.noise(.05, .15, 1500); }
      if (kind === 'great') s.ev = {k: 'flutterS', at: now}; else if (kind === 'good') s.ev = {k: 'liftS', at: now};
      flapPlan(s, now, kind === 'early' ? 'miss' : kind);
      if (kind === 'exact') { s.bell = {at: now + .25, n: 3}; [250, 650, 1050].forEach(d => setTimeout(() => ding(a), d)); }   // dzwonek (wersja biurkowa)
      else if (kind === 'perfect') { s.bell = {at: now + .3, n: 1}; setTimeout(() => ding(a, 1760, .045), 300); }
      else if (kind === 'great') { s.bell = {at: now + .1, n: 1, soft: 1}; setTimeout(() => ding(a, 2093, .03), 100); }
      else { s.bell = {at: now, n: 0, dull: 1}; }
    },
    xf(now) {   // A, PERFEKT: kołysanie na gwoździu (obrót wokół gwoździa, nie wokół tarczy)
      const s = st5('kalendarz'), e = s.ev; if (!e) return null;
      if (s.ver === 'c' && e.k === 'fold') {   // dworcowy, pudło: zegar kołysze się na wsporniku
        const t = now - e.at; if (t > 2) return null;
        const th = .07 * wobble(t, 5.5, 1.8) * Math.min(1, t * 10);
        return {rot: th, dx: BRACKET.y * Math.sin(th), dy: BRACKET.y * (1 - Math.cos(th))};
      }
      if (e.k !== 'swing' || s.ver !== 'a') return null;
      const t = now - e.at; if (t > 2) return null;
      const th = .17 * wobble(t, 6, 1.8) * Math.min(1, t * 10);
      return {rot: th, dx: NAIL.y * Math.sin(th), dy: NAIL.y * (1 - Math.cos(th))};   // obrót wokół gwoździa
    },
    front(a) {
      const s = st5('kalendarz'), now = a.now, e = s.ev, t = e ? now - e.at : 99, ver = s.ver = a.st.wer.kalendarz || 'c', c = a.ctx, R = a.R;
      const d = new Date(), day = d.getDate();
      if (s.day == null) s.day = day;
      if (s.day !== day) { s.day = day; s.ev = {k: 'tear', at: now}; flapPlan(s, now, 'day'); }   // o północy sama
      if (ver !== 'a') {
        const m = a.META[KAL_BEZ[ver]];
        if (m && m.okna) { FL = m.okna.map((o, i) => ({x0: o[0], x1: o[1], wide: i === 2})); [FT, FH, FB] = m.klapki; }
        if (ver === 'd' && m && m.dzwonek) {   // dzwonek: kołysze się przy uderzeniach, przy pudle tylko głucho drgnie
          const b = s.bell; let rot = 0;
          if (b) for (let k = 0; k < Math.max(1, b.n); k++) { const tt = now - b.at - k * .4; if (tt > 0) rot += (b.dull ? .05 : b.soft ? .08 : .16) * wobble(tt, b.dull ? 30 : 22, b.dull ? 9 : 5); }
          part(a, 'kald_dzwonek', m.dzwonek[0], m.dzwonek[1], m.dzwonek[2], rot, 1, .5, 1);
        }
        FL.forEach((w, i) => {
          const cur = flipText(i, d), plan = (s.plan || [])[i] || [];
          let from = cur, to = cur, q = 1;
          for (let k = 0; k < plan.length; k++) {
            const f = plan[k]; if (now < f.at) break;
            from = f.from; to = f.to;
            const dur = f.short ? .4 : f.stuck ? 1.25 : FD; q = clamp((now - f.at) / dur);
            if (f.short) { const tt = now - f.at; q = tt < .4 ? .1 * Math.abs(Math.sin(tt * 30)) * Math.exp(-tt * 6) : 1; }
            else if (f.stuck) {   // zacina się: górna połowa staje w ok. 1/3 drogi, drga, potem spada
              const tt = now - f.at;
              q = tt < .06 ? tt / .06 * .3 : tt < 1.05 ? .3 + .03 * Math.sin(tt * 70) * Math.exp(-tt * 1.5) : tt < 1.2 ? .3 + .7 * easeIn((tt - 1.05) / .15) : 1;
            }
            if (!s.ticks[i + ':' + k]) { s.ticks[i + ':' + k] = 1; if (a.st.sound) a.tone(900 + Math.random() * 500, .018, 'square', .035); }
          }
          // spoczynek: klapka jedności dnia co kilka sekund lekko drgnie
          if (q >= 1 && i === 1 && idle(a)) { const z = cyc(now, 7.3, .25, 1); if (z >= 0) { flapDraw(a, i, cur, cur, .06 * Math.sin(z * Math.PI)); return; } }
          flapDraw(a, i, from, to, q);
        });
        return;
      }
      // wersja A: data na czerwonym pasku
      c.save(); c.fillStyle = '#FFF3DC'; c.textAlign = 'center'; c.textBaseline = 'middle';
      c.font = `800 ${R * .3}px Nunito, system-ui, sans-serif`;
      c.shadowColor = 'rgba(60,10,0,.45)'; c.shadowOffsetY = R * .015;
      c.fillText(`${day} ${MIES_D[d.getMonth()].toUpperCase()}`, a.C, a.CY + HDR_Y * R);
      c.restore();
      const gold = e && e.k === 'tear' && e.gold && t < 2.4;
      if (gold) {   // złota kartka pod zerwaną: ramka przyciemniona na złoto, tylko kartka (bez paska)
        const al = t < 1.8 ? 1 : 1 - (t - 1.8) / .6;
        c.save(); c.globalAlpha = al * .75; c.beginPath(); c.rect(0, a.CY + (HDR_Y + .42) * R, a.S, a.S); c.clip();
        c.filter = 'sepia(.9) saturate(1.7) hue-rotate(-8deg) brightness(.97)'; a.drawBezel('kala_ramka'); c.filter = 'none'; c.restore();
      }
      if (e && e.k === 'tear' && t < 3) part(a, 'kala_strzepy', 0, HDR_Y + .44, .2, 0, t < 2.4 ? 1 : 1 - (t - 2.4) / .6);
      let lift = 0;
      if (s.rog) lift = easeOutBack((now - (s.rogAt || 0)) / .25);
      else if (e && e.k === 'swing' && t < 1.4) lift = Math.abs(wobble(t, 16, 3.5)) * (1 - t / 1.4);
      else if (e && e.k === 'flutterS' && t < 1) lift = .8 * Math.abs(wobble(t, 16, 4)) * (1 - t);
      else if (e && e.k === 'liftS' && t < .6) lift = .4 * Math.sin(t / .6 * Math.PI);
      else if (idle(a)) { const q = cyc(now, 6.4, .9, 2); if (q >= 0) lift = .55 * Math.sin(q * Math.PI); }
      cornerDraw(a, lift);
      if (e && e.k === 'tear' && t < 1.2) {   // zerwana kartka odlatuje w górę i w prawo, zwija się w locie
        const q = easeOut(t / 1.2);
        part(a, t < .35 ? 'kala_lot1' : 'kala_lot2', .1 + q * 2.1, .2 - q * 1.6 - Math.sin(q * Math.PI) * .3, 3.3 * (1 - q * .55), q * 1.3, 1 - clamp((t - .8) / .4));
        if (!e.burst) { e.burst = 1; if (e.gold) a.burst('star', 12, '#E0B44A'); }
      }
    },
  });

  const images = [].concat(...[
    'scyz_ramka scyz_ostrze scyz_korkociag scyz_nozyczki scyz_otwieracz scyz_pila scyz_pilnik',
    'scyzl_ostrze scyzl_korkociag scyzl_nozyczki scyzl_otwieracz scyzl_pila scyzl_pilnik',
    'zdz_ramka zdz_wieczko zdz_wieczko_bok zdz_lancuszek zdz_blysk',
    'swi_ramka swi_moneta swi_oko_zamkniete swi_oko_wesole swi_ogonek1 swi_ogonek2 swi_kichniecie',
    'sto_ramka sto_rysa1 sto_rysa2 sto_rysa3 sto_okruch1 sto_okruch2 sto_szybka',
    'her_ramka her_chmurka her_chmura_deszcz her_slonce her_kropla her_para1 her_para2',
    'kle_ramka',
    'kala_ramka kala_rog kala_lot1 kala_lot2 kala_strzepy kala_kulka kala_blysk',
    'kalb_ramka kalb_gora kalb_dol kalb_gora_szeroka kalb_dol_szeroka kalb_gora_zlota kalb_dol_zlota',
    'kalc_ramka kald_ramka kald_dzwonek',
  ].map(s => s.split(' ')));
  window.SKINY5 = {skins, hooks, images, state: S5};   // state: podgląd stanu przy testach
})();
