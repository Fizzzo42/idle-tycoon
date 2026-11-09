# /// script
# dependencies = ["playwright==1.55.0"]
# ///
# Mid-game + offline-earnings check: writes a mid-game save (saved 2h ago) straight into Godot's IndexedDB file store, reloads.
# usage: webtest2.py URL PREFIX
import asyncio, sys, json, time
from playwright.async_api import async_playwright
URL=sys.argv[1]; PFX=sys.argv[2]; OUT="/workspace/idle-tycoon/screenshots"
SAVE={"v":1,"money":2.5e9,"run":4e10,"total":4e10,"pennies":0,"claimed":0,
 "owned":[150,60,52,45,40,26,12,3,0,0],"progress":[0,0.3,0.5,0.2,0.7,0.1,0.4,0.6,0,0],"running":[False]*10,
 "managers":[True,True,True,True,True,True,True,False,False,False],"bought":[True]*9+[False]*101,"resets":0,"play_time":2400,
 "settings":{"volume":0.8,"muted":False,"buy_mode":0},"saved_at":time.time()-7200}
JS="""async (txt) => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('/userfs'); r.onsuccess = () => res(r.result); r.onerror = rej; });
  const tx = db.transaction('FILE_DATA', 'readwrite'); const st = tx.objectStore('FILE_DATA');
  const keys = await new Promise(res => { const r = st.getAllKeys(); r.onsuccess = () => res(r.result); });
  const key = keys.find(k => String(k).endsWith('boomtown_save.json'));
  const rec = await new Promise(res => { const r = st.get(key); r.onsuccess = () => res(r.result); });
  rec.contents = new TextEncoder().encode(txt); rec.timestamp = new Date();
  await new Promise(res => { const r = st.put(rec, key); r.onsuccess = res; });
  return key;
}"""
async def state(pg):
    s = await pg.evaluate("window.__boomtown || null"); return json.loads(s) if s else None
async def boot(pg):
    for _ in range(80):
        await pg.wait_for_timeout(500)
        if await state(pg): return
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"])
        for name, vp, extra in (("desktop", {"width":1280,"height":720}, {}), ("phone", {"width":390,"height":844}, {"device_scale_factor":2,"is_mobile":True,"has_touch":True})):
            ctx = await b.new_context(viewport=vp, **extra); pg = await ctx.new_page()
            logs=[]; pg.on("console", lambda m: logs.append(f"{m.type}: {m.text}")); pg.on("pageerror", lambda e: logs.append(f"PAGEERROR: {e}"))
            await pg.goto(URL); await boot(pg); await pg.wait_for_timeout(6000)   # first autosave creates the file
            key = await pg.evaluate(JS, json.dumps(SAVE)); print(name, "patched", key)
            await pg.goto("about:blank"); await pg.goto(URL); await boot(pg); await pg.wait_for_timeout(1500)
            st = await state(pg); print(name, "after reload modal=", st["modal"], "money=%.4g" % st["money"])
            print("OFFLINE_OK" if st["modal"]=="welcome" and st["money"] > 2.5e9 else "OFFLINE_FAIL")
            await pg.screenshot(path=f"{OUT}/{PFX}_{name}_welcome_back.png")
            await pg.keyboard.press("Escape")
            box = await pg.evaluate("(()=>{const r=document.querySelector('canvas').getBoundingClientRect();return [r.width,r.height]})()")
            # Collect button is the last thing in the modal; Escape doesn't close 'welcome' -> click center-bottom of modal
            W,H = box; sc = max(W,H)/max(W,H) 
            for y in range(int(H*0.55), int(H*0.85), 12):
                if name=="desktop": await pg.mouse.click(W/2, y)
                else: await pg.touchscreen.tap(W/2, y)
                await pg.wait_for_timeout(150)
                st = await state(pg)
                if st["modal"]=="": break
            await pg.wait_for_timeout(2500)
            await pg.screenshot(path=f"{OUT}/{PFX}_{name}_midgame.png")
            st = await state(pg)
            print(name, "after welcome: modal=", st["modal"], "trophies=", st["trophies"], "upgrades=", st["bought"], "money=%.4g" % st["money"])
            if st["modal"]=="daily":
                await pg.screenshot(path=f"{OUT}/{PFX}_{name}_daily.png")
                for y in range(int(H*0.45), int(H*0.8), 12):
                    if name=="desktop": await pg.mouse.click(W/2, y)
                    else: await pg.touchscreen.tap(W/2, y)
                    await pg.wait_for_timeout(150)
                    st = await state(pg)
                    if st["modal"]=="": break
                print(name, "DAILY_OK" if st["modal"]=="" else "DAILY_FAIL", "money=%.4g" % st["money"])
                await pg.wait_for_timeout(1200)
                await pg.screenshot(path=f"{OUT}/{PFX}_{name}_daily_collected.png")
            print("MIGRATION_OK" if st["trophies"] >= 10 and st["bought"] == 9 else "MIGRATION_FAIL")
            await pg.keyboard.press("t"); await pg.wait_for_timeout(900)
            await pg.screenshot(path=f"{OUT}/{PFX}_{name}_trophies.png")
            await pg.keyboard.press("Escape")
            errs=[l for l in logs if l.startswith(("error","PAGEERROR")) or "ERROR" in l or "SCRIPT" in l]
            print(name, "console errors:", errs if errs else "none")
            await ctx.close()
        await b.close()
asyncio.run(main())
