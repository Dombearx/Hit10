// Coach-mark check: walks every tutorial step (first run and replay) and
// every tip (R-TUT-1/2) in the QA web build, screenshots each and reports
// what the dim and ring are pinned to and whether the bubble fits. Run it
// after header or shop layout changes. TWO=1 checks the tips with two clocks.
// (Hit10Qa.coach() catches up a frame or two late after grant(): the
// first-run "earned" step can read as pinned to the arena; see its shot.)
//
//   make web-qa && (cd app/build/web-qa && python3 -m http.server 8713) &
//   node tools/playtest/coach_check.js        # CHROME=/usr/bin/google-chrome
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const URL = process.env.QA_URL || 'http://localhost:8713/';
const OUT = process.env.OUT || path.resolve(__dirname, '../../build/coach', process.env.TWO ? 'two' : 'one');
const W = +(process.env.W || 360), H = +(process.env.H || 740);
fs.mkdirSync(OUT, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const overlap = (a, b) => a && b && a.l < b.l + b.w && b.l < a.l + a.w && a.t < b.t + b.h && b.t < a.t + a.h;
const TIPS = ['skills', 'milestone', 'modes', 'combo', 'prestige', 'springs', 'challenges', 'loop', 'golden'];
const results = [];

async function fresh(browser) {
  const page = await browser.newPage({ viewport: { width: W, height: H }, isMobile: true, hasTouch: true, locale: 'pl-PL' });
  page.on('pageerror', (e) => console.log('  pageerror', e.message));
  await page.goto(URL);
  await page.waitForFunction(() => window.hit10Qa, null, { timeout: 60000 });
  await page.evaluate(() => window.hit10Qa.wipe()); await page.reload();
  await page.waitForFunction(() => window.hit10Qa, null, { timeout: 60000 });
  await sleep(1500);
  return page;
}
const coach = async (p) => JSON.parse(await p.evaluate(() => window.hit10Qa.coach()));
const setup = (p, o) => p.evaluate((j) => window.hit10Qa.setup(j), JSON.stringify(o));

async function record(page, name, expectPin) {
  await sleep(1200);
  const c = await coach(page);
  const pin = (c.pinnedTo || '').replace(/.*coach-([\w-]+).*/, '$1') || null;
  const b = c.bubble, t = c.target;
  const r = {
    name, step: c.step, tip: c.tip, pin, expectPin,
    target: t && [t.l, t.t, t.w, t.h].map(Math.round),
    bubble: b && [b.l, b.t, b.w, b.h].map(Math.round),
    onScreen: !!b && b.l >= 0 && b.t >= 0 && b.l + b.w <= W && b.t + b.h <= H,
    targetOnScreen: !!t && t.l >= -1 && t.t >= -1 && t.l + t.w <= W + 1 && t.t + t.h <= H + 1,
    coversTarget: pin !== 'arena' && overlap(b, t),
  };
  r.ok = r.pin === expectPin && r.onScreen && r.targetOnScreen && !r.coversTarget;
  results.push(r);
  console.log(`${r.ok ? 'OK ' : 'BAD'} ${name.padEnd(18)} pin=${pin} (want ${expectPin}) target=${r.target} bubble=${r.bubble}${r.onScreen ? '' : ' OFFSCREEN'}${r.coversTarget ? ' COVERS' : ''}`);
  await page.screenshot({ path: path.join(OUT, `${String(results.length).padStart(2, '0')}-${name}.png`) });
}

(async () => {
  const browser = await chromium.launch(process.env.CHROME ? { executablePath: process.env.CHROME } : {});
  let p;
  if (!process.env.TWO) {
  // ---- first-run tutorial
  p = await fresh(browser);
  await setup(p, { tipsSeen: ['prologue'] });
  await record(p, 'tut-aim', 'arena');
  await p.evaluate(() => window.hit10Qa.grant(1));
  await record(p, 'tut-earned', 'balance');
  await p.evaluate(() => window.hit10Qa.grant(1000));
  await record(p, 'tut-buyGrandpa', 'grandpa-buy');
  await p.evaluate(() => window.hit10Qa.buy('grandpa', 1));
  await record(p, 'tut-grandpaInfo', 'per-second');
  await p.evaluate(() => window.hit10Qa.tutorialOk());
  await record(p, 'tut-autoStart', 'arena');
  await p.evaluate(() => window.hit10Qa.tutorialOk());
  await sleep(500);
  console.log('after tutorial:', (await coach(p)).step);
  // ---- replay from help (owns grandpa → replay steps)
  await p.evaluate(() => window.hit10Qa.replayTutorial());
  for (const [n, pin] of [['aim', 'arena'], ['earned', 'balance'], ['buyGrandpa', 'grandpa-buy'], ['grandpaInfo', 'per-second'], ['autoStart', 'arena']]) {
    await record(p, 'replay-' + n, pin);
    await p.evaluate(() => window.hit10Qa.tutorialOk());
  }
  await p.close();
  }

  // ---- each tip alone
  const want = { skills: 'skills-tab', milestone: 'milestone-bar', modes: 'modes', combo: 'combo', prestige: 'prestige',
    springs: 'springs', challenges: 'challenges', loop: 'prestige', golden: 'arena' };
  const cond = {
    skills: { owned: { grandpa: 1 } },
    milestone: { owned: { grandpa: 3 } },
    modes: { owned: { grandpa: 1 }, perks: ['autoBuyer'] },
    combo: { owned: { grandpa: 1 }, combo: 5 },
    prestige: { owned: { grandpa: 1 }, earnedTotal: 1e12 },
    springs: { owned: { grandpa: 1 }, prestiges: 1, shards: 5 },
    challenges: { owned: { grandpa: 1 }, prestiges: 1 },
    loop: { owned: { grandpa: 1 }, prestiges: 1, loop: 2, loopsDone: 1 },
    golden: { owned: { grandpa: 1 } },
  };
  for (const tip of TIPS) {
    p = await fresh(browser);
    const seen = TIPS.filter((t) => t !== tip).concat(['prologue', 'tutorial:grandpaInfo', 'story_atomic', 'story_paradox', 'story_timeMachine', 'story_altar']);
    await setup(p, { ...cond[tip], tipsSeen: seen, tutorialDone: true });
    await setup(p, { playSeconds: 100000, secondsPlayed: 100000, ...(process.env.TWO ? { twoClocks: true } : {}) });
    if (tip === 'skills') await p.evaluate(() => window.hit10Qa.grant(1e6));
    if (tip === 'golden') await p.evaluate(() => window.hit10Qa.summonGolden());
    let got = false;
    for (let i = 0; i < 40 && !got; i++) {
      const c = await coach(p);
      if (c.tip === tip) got = true;
      else if (c.tip) { console.log(`  ${tip}: other tip ${c.tip} up, dismissing`); await p.evaluate(() => window.hit10Qa.dismissTip()); }
      else if (tip === 'combo' || tip === 'challenges') {
        const s = JSON.parse(await p.evaluate(() => window.hit10Qa.state()));
        if (s.phase !== 'running') await p.evaluate(() => window.hit10Qa.tapNow());
        else await p.evaluate(() => window.hit10Qa.tapAt(5.0, 0));
        await sleep(1500);
      }
      await sleep(400);
    }
    if (!got) { console.log(`??? tip ${tip} never showed`); results.push({ name: 'tip-' + tip, ok: false, never: true }); await p.screenshot({ path: path.join(OUT, `x-${tip}.png`) }); }
    else await record(p, 'tip-' + tip, want[tip]);
    await p.close();
  }
  await browser.close();
  fs.writeFileSync(path.join(OUT, 'results.json'), JSON.stringify(results, null, 1));
  console.log(results.every((r) => r.ok) ? 'ALL OK' : 'PROBLEMS: ' + results.filter((r) => !r.ok).map((r) => r.name).join(', '));
})();
