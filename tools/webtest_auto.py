# /// script
# dependencies = ["playwright==1.55.0"]
# ///
# usage: webtest_auto.py URL PREFIX -> turns AUTO on (desktop click + phone tap), checks it buys, screenshots
import asyncio, sys, json
from playwright.async_api import async_playwright
URL=sys.argv[1]; PFX=sys.argv[2]; OUT="/workspace/idle-tycoon/screenshots"
async def state(pg):
    s = await pg.evaluate("window.__boomtown || null")
    return json.loads(s) if s else None
async def boot(pg):
    for _ in range(80):
        await pg.wait_for_timeout(500)
        if await state(pg): return
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
        logs=[]
        ctx = await b.new_context(viewport={"width":1280,"height":720})
        pg = await ctx.new_page(); pg.on("console", lambda m: logs.append(f"{m.type}: {m.text}")); pg.on("pageerror", lambda e: logs.append(f"PAGEERROR: {e}"))
        await pg.goto(URL); await boot(pg)
        s0=await state(pg); print("start", s0["owned"], s0["auto"])
        await pg.mouse.click(1084, 51); await pg.wait_for_timeout(1500)
        await pg.screenshot(path=f"{OUT}/{PFX}_desktop_auto_on.png")
        for t in range(int(sys.argv[3]) if len(sys.argv) > 3 else 6):
            await pg.wait_for_timeout(10000); s=await state(pg); print(f"desktop +{(t+1)*10}s", s["owned"], s["managers"].count(True), round(s["money"],1), "bags", s.get("bags"), "trophies", s.get("trophies"), "|", s["auto_status"])
        await pg.screenshot(path=f"{OUT}/{PFX}_desktop_auto_mid.png")
        s1=await state(pg)
        ok = s1["auto"] and sum(s1["owned"])>sum(s0["owned"])+5
        await pg.wait_for_timeout(6000); await pg.reload(); await boot(pg); await pg.wait_for_timeout(1000)
        s2=await state(pg); print("after reload auto=", s2["auto"], s2["owned"])
        print("AUTO_DESKTOP_OK" if ok and s2["auto"] else "AUTO_DESKTOP_FAIL")
        ph = await b.new_context(viewport={"width":390,"height":844}, device_scale_factor=2, is_mobile=True, has_touch=True)
        pp = await ph.new_page(); pp.on("console", lambda m: logs.append(f"phone {m.type}: {m.text}")); pp.on("pageerror", lambda e: logs.append(f"PHONE PAGEERROR: {e}"))
        await pp.goto(URL); await boot(pp)
        p0=await state(pp)
        await pp.touchscreen.tap(302, 27); await pp.wait_for_timeout(45000)
        p1=await state(pp); print("phone", p0["owned"], "->", p1["owned"], p1["auto"], "|", p1["auto_status"])
        await pp.screenshot(path=f"{OUT}/{PFX}_phone_auto_mid.png")
        print("AUTO_PHONE_OK" if p1["auto"] and sum(p1["owned"])>sum(p0["owned"])+5 else "AUTO_PHONE_FAIL")
        errs=[l for l in logs if "error" in l.lower()]
        print("console errors:", errs if errs else "none"); print("\n".join(logs[-8:]))
        await b.close()
asyncio.run(main())
