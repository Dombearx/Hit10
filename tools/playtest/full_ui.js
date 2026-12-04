// Game screen with EVERYTHING on: daily challenges, springs, chronons,
// full shields, combo streak, Blind, auto buyer, a loop with rules,
// Frenzy and "Na start!", second clock (TWO=1). Check the game screen's
// layout with this, not with a fresh save (owner, 3.12.2026).
//
//   make web-qa && (cd app/build/web-qa && python3 -m http.server 8713) &
//   node tools/playtest/full_ui.js OUTDIR classic,bouquet   # env VW, VH, TWO
//   (QA_URL, CHROME=/usr/bin/google-chrome; TOASTS=ms to wait out the
//   unlock toasts, 40 s by default; TURBO=s of Turbo running; RUN=ms taps each dial and shoots that
//   long into the round, to see the progress ring)
const { chromium } = require('playwright');
const out = process.argv[2], dials = (process.argv[3] || 'classic').split(',');
const url = process.env.QA_URL || 'http://localhost:8713/';
const VW = +(process.env.VW || 390), VH = +(process.env.VH || 844);
(async () => {
  const b = await chromium.launch({ ...(process.env.CHROME ? { executablePath: process.env.CHROME } : {}), args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  const p = await b.newPage({ viewport: { width: VW, height: VH }, deviceScaleFactor: 2, isMobile: true, hasTouch: true, locale: 'pl-PL' });
  p.on('pageerror', (e) => console.log('pageerror', e.message));
  const q = (f, a) => p.evaluate(f, a);
  const ready = async () => { await p.waitForFunction(() => window.hit10Qa, null, { timeout: 60000 }); await p.waitForTimeout(1500); };
  await p.goto(url); await ready();
  await q(() => window.hit10Qa.wipe()); await p.reload(); await ready();
  await q(() => { const h = window.hit10Qa;
    h.setup(JSON.stringify({ tutorialDone: true, playSeconds: 90000, secondsPlayed: 90000, perfects: 5000,
      tipsSeen: ['golden', 'prestige', 'skills', 'combo', 'notifyAsked', 'modes', 'springs', 'challenges', 'loop', 'milestone'],
      perks: ['secondClock', 'autoBuyer'], prestiges: 6, springs: 14, chronons: 230, loop: 12, loopsDone: 11,
      loopRules: ['precision', 'inflation'],
      owned: { grandpa: 140, grandma: 90, cuckoo: 60, metronome: 40, alarm: 25 } }));
    h.grant(5e12); h.save(); });
  await p.reload(); await ready();
  await p.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await p.waitForTimeout(800);
  for (let k = 0; k < 6; k++) {
    const at = await p.evaluate(() => {
      const e = [...document.querySelectorAll('flt-semantics')].filter((e) => /Odbierz|OK|Dalej|Zamknij/.test((e.getAttribute('aria-label') || e.textContent || '').trim())).pop();
      if (!e) return null; const r = e.getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2];
    });
    if (!at) break; await p.touchscreen.tap(at[0], at[1]); await p.waitForTimeout(1200);
  }
  await q((turbo) => { const h = window.hit10Qa;
    h.setup(JSON.stringify({ secondsPlayed: 200000, skills: { shield: 5 }, modeBlind: true, autoBuyerOn: true, combo: 40, turboLeft: turbo, warmUpHits: 5, warmUpMultiplier: 2 }));
    h.effect('frenzy', 600); }, +(process.env.TURBO || 0));
  if (process.env.TWO === '1') await q(() => window.hit10Qa.setup(JSON.stringify({ twoClocks: true })));
  await p.waitForTimeout(7000);
  await q((x) => window.hit10Qa.setup(JSON.stringify({ dial: x })), dials[0]);
  await p.waitForTimeout(+(process.env.TOASTS || 40000));
  for (const d of dials) {
    await q((x) => window.hit10Qa.setup(JSON.stringify({ dial: x })), d);
    await p.waitForTimeout(3000);
    try { await q(() => window.hit10Qa.dismissTip()); } catch (e) {}
    for (let k = 0; k < 40; k++) {
      const toast = await p.evaluate(() => [...document.querySelectorAll('flt-semantics')].some((e) => /Nowe osiągnięcie|Nowa tarcza|Premia/.test(e.getAttribute('aria-label') || e.textContent || '')));
      if (!toast) break; await p.waitForTimeout(500);
    }
    if (process.env.RUN) {
      const L = JSON.parse(await q(() => window.hit10Qa.layout()));
      for (const dd of L.dials) await p.touchscreen.tap(L.top[0] + dd.c[0], L.top[1] + dd.c[1]);
      await p.waitForTimeout(+process.env.RUN);
    }
    await p.screenshot({ path: `${out}/${d}.png` });
    console.log(d);
  }
  console.log('LAYOUT', await q(() => window.hit10Qa.layout()));
  await b.close();
})().catch((e) => { console.error(e); process.exit(1); });
