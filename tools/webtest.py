# /// script
# dependencies = ["playwright==1.55.0"]
# ///
# usage: webtest.py URL PREFIX  -> screenshots in /workspace/idle-tycoon/screenshots/
import asyncio, sys, json
from playwright.async_api import async_playwright
URL=sys.argv[1]; PFX=sys.argv[2]; OUT="/workspace/idle-tycoon/screenshots"
async def state(pg):
    s = await pg.evaluate("window.__boomtown || null")
    return json.loads(s) if s else None
async def main():
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader","--autoplay-policy=no-user-gesture-required"])
        ctx = await b.new_context(viewport={"width":1280,"height":720})
        pg = await ctx.new_page()
        logs=[]; pg.on("console", lambda m: logs.append(f"{m.type}: {m.text}")); pg.on("pageerror", lambda e: logs.append(f"PAGEERROR: {e}"))
        resp={}
        pg.on("response", lambda r: resp.__setitem__(r.url.split('/')[-1] or "/", (r.status, r.headers.get('content-type'), r.headers.get('content-encoding'))))
        await pg.goto(URL)
        for _ in range(60):
            await pg.wait_for_timeout(500)
            if await state(pg): break
        await pg.screenshot(path=f"{OUT}/{PFX}_desktop_start.png")
        S=1280/1138.0
        icon=(250*S,148*S)
        # tap lemon stand + buy a few
        for k in range(40):
            await pg.mouse.click(*icon); await pg.wait_for_timeout(330)
            if k%5==4:
                await pg.mouse.click(440*S, 185*S); await pg.wait_for_timeout(60)
        st=await state(pg); print("after clicking", st)
        await pg.screenshot(path=f"{OUT}/{PFX}_desktop_play.png")
        # open managers panel and screenshot, then close
        await pg.mouse.click(95*S, 250*S); await pg.wait_for_timeout(700)
        await pg.screenshot(path=f"{OUT}/{PFX}_desktop_managers.png")
        await pg.keyboard.press("Escape"); await pg.wait_for_timeout(300)
        await pg.mouse.click(95*S, 314*S); await pg.wait_for_timeout(700)
        await pg.screenshot(path=f"{OUT}/{PFX}_desktop_upgrades.png")
        await pg.keyboard.press("Escape"); await pg.wait_for_timeout(300)
        await pg.mouse.click(95*S, 378*S); await pg.wait_for_timeout(700)
        await pg.screenshot(path=f"{OUT}/{PFX}_desktop_investors.png")
        await pg.keyboard.press("Escape"); await pg.wait_for_timeout(300)
        await pg.mouse.click(95*S, 442*S); await pg.wait_for_timeout(700)
        await pg.screenshot(path=f"{OUT}/{PFX}_desktop_settings.png")
        await pg.keyboard.press("Escape"); await pg.wait_for_timeout(6500)  # autosave
        before=await state(pg)
        await pg.reload()
        for _ in range(60):
            await pg.wait_for_timeout(500)
            st=await state(pg)
            if st: break
        await pg.wait_for_timeout(1000); after=await state(pg)
        print("SAVE/LOAD before reload", before["owned"], round(before["money"],2), "after", after["owned"], round(after["money"],2))
        print("SAVELOAD_OK" if after["owned"]==before["owned"] and after["money"]>=before["money"]*0.5 else "SAVELOAD_FAIL")
        # phone portrait
        ph = await b.new_context(viewport={"width":390,"height":844}, device_scale_factor=2, is_mobile=True, has_touch=True)
        pp = await ph.new_page(); pp.on("console", lambda m: logs.append(f"phone {m.type}: {m.text}")); pp.on("pageerror", lambda e: logs.append(f"PHONE PAGEERROR: {e}"))
        await pp.goto(URL)
        for _ in range(60):
            await pp.wait_for_timeout(500)
            if await state(pp): break
        await pp.screenshot(path=f"{OUT}/{PFX}_phone_start.png")
        # logical 640 wide => scale 390/640
        s2=390/640.0
        for k in range(25):
            await pp.tap.__self__.touchscreen.tap((8+48)*s2, (108+42)*s2) if False else await pp.touchscreen.tap(56*s2, 150*s2)
            await pp.wait_for_timeout(330)
            if k%5==4: await pp.touchscreen.tap(250*s2, 185*s2); await pp.wait_for_timeout(60)
        print("phone state", await state(pp))
        await pp.screenshot(path=f"{OUT}/{PFX}_phone_play.png")
        print("\n".join(l for l in logs if not l.startswith("phone log") )[:3000])
        for k in ("/","index.html","index.wasm","index.pck","index.js"):
            if k in resp: print(k, resp[k])
        await b.close()
asyncio.run(main())
