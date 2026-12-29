import assert from "node:assert/strict";
import { startGame } from "./web.mjs";
const K = "__boomtown";
const g = await startGame();
try {
  const d = await g.open("desktop", "/", { context: { viewport: { width: 1280, height: 720 } } });
  const s0 = await d.waitState(K, () => true, "boot");
  assert.equal(s0.owned[0], 1);
  assert.equal(s0.world, "earth");
  await d.page.waitForTimeout(1000);
  const S = 1280 / 1138;
  for (let i = 0; i < 12 && (await d.state(K)).money <= 0; i++) { await d.page.mouse.click(250 * S, 148 * S); await d.page.waitForTimeout(700); }
  assert.ok((await d.state(K)).money > 0, "clicking the stand earns money");
  const opened = new Set();
  for (let y = 200; y < 700; y += 40) {
    await d.page.mouse.click(107, y);
    await d.page.waitForTimeout(450);
    const m = (await d.state(K)).modal;
    if (m) { opened.add(m); await d.page.keyboard.press("Escape"); await d.waitState(K, (s) => !s.modal, "close " + m, 5000); }
  }
  for (const k of ["managers", "upgrades", "pennies", "trophies", "settings"]) assert.ok(opened.has(k), "menu " + k + " opens; got " + [...opened]);
  await d.page.mouse.click(1084, 51);
  await d.waitState(K, (s) => s.auto && s.owned.reduce((a, b) => a + b) > 2, "auto player buys", 40000);
  await d.page.waitForTimeout(6500);
  await d.page.reload();
  await d.waitState(K, (s) => s.auto && s.total > 0, "progress survives reload");
  await d.finish();

  const m = await g.open("mobile");
  await m.waitState(K, () => true, "mobile boot");
  await m.page.waitForTimeout(1000);
  await m.page.touchscreen.tap(302, 27);
  await m.waitState(K, (s) => s.auto && s.total > 0, "mobile tap enables auto", 20000);
  await m.finish();
  console.log("PASS web smoke");
} finally { await g.stop(); }
