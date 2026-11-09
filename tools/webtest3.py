# /// script
# dependencies = ["playwright==1.55.0"]
# ///
# Moon check: injects a late v3-style Earth save (just under $1T lifetime, AUTO on) -> offline earnings open the Moon,
# AUTO flies there and plays it; reload must keep the Moon (v4 save). usage: webtest3.py URL PREFIX
import asyncio, sys, json, time
from playwright.async_api import async_playwright
sys.path.insert(0, "/workspace/idle-tycoon/tools")
URL=sys.argv[1]; PFX=sys.argv[2]; OUT="/workspace/idle-tycoon/screenshots"
SAVE={"v":3,"money":5e10,"run":9.9e11,"total":9.9e11,"pennies":0.0,"claimed":0,
 "owned":[200,100,100,100,100,75,60,30,10,0],"progress":[0]*10,"running":[False]*10,
 "managers":[True]*9+[False],"bought_names":[],"resets":0,"play_time":5000,
 "settings":{"volume":0.8,"muted":True,"buy_mode":0,"auto":True,"auto_prestige":True,"music":False},"saved_at":time.time()-3600}
src=open("/workspace/idle-tycoon/tools/webtest2.py").read()
JS=src.split('JS="""')[1].split('"""')[0]
async def state(pg):
    s = await pg.evaluate("window.__boomtown || null"); return json.loads(s) if s else None
async def boot(pg):
    for _ in range(80):
        await pg.wait_for_timeout(500)
        if await state(pg): return
async def main():
    ok=True
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"])
        for name, vp, extra in (("desktop", {"width":1280,"height":720}, {}), ("phone", {"width":390,"height":844}, {"device_scale_factor":2,"is_mobile":True,"has_touch":True})):
            ctx = await b.new_context(viewport=vp, **extra); pg = await ctx.new_page()
            logs=[]; pg.on("console", lambda m: logs.append(f"{m.type}: {m.text}")); pg.on("pageerror", lambda e: logs.append(f"PAGEERROR: {e}"))
            await pg.goto(URL); await boot(pg); await pg.wait_for_timeout(6000)
            await pg.evaluate(JS, json.dumps(SAVE))
            await pg.goto("about:blank"); await pg.goto(URL); await boot(pg)
            seen_moon=False
            for k in range(24):
                await pg.wait_for_timeout(1000)
                st = await state(pg)
                if st["world"]=="moon" and not seen_moon:
                    seen_moon=True; await pg.wait_for_timeout(8000); await pg.screenshot(path=f"{OUT}/{PFX}_{name}_moon.png"); break
            st = await state(pg)
            print(name, "world=", st["world"], "moon=", st["moon"], "moon_owned=", st["moon_owned"], "trophies=", st["trophies"], "status=", st["auto_status"])
            good = st["moon"] and st["world"]=="moon" and sum(st["moon_owned"])>1
            print(name, "MOON_AUTO_OK" if good else "MOON_AUTO_FAIL"); ok = ok and good
            await pg.keyboard.press("w"); await pg.wait_for_timeout(1500)
            st = await state(pg); print(name, "after W world=", st["world"])
            await pg.screenshot(path=f"{OUT}/{PFX}_{name}_earth_after_moon.png")
            await pg.keyboard.press("w"); await pg.wait_for_timeout(1500)
            await pg.wait_for_timeout(5000)   # autosave
            await pg.goto("about:blank"); await pg.goto(URL); await boot(pg); await pg.wait_for_timeout(2500)
            st = await state(pg)
            good = st["moon"] and sum(st["moon_owned"])>1
            print(name, "reload world=", st["world"], "moon_owned=", st["moon_owned"], "MOON_SAVE_OK" if good else "MOON_SAVE_FAIL"); ok = ok and good
            errs=[l for l in logs if l.startswith(("error","PAGEERROR")) or "ERROR" in l or "SCRIPT" in l]
            print(name, "console errors:", errs if errs else "none")
            await ctx.close()
        await b.close()
    print("ALL_OK" if ok else "SOME_FAIL")
asyncio.run(main())
