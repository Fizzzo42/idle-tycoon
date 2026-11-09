# /// script
# dependencies = ["playwright==1.55.0"]
# ///
# Real-output audio check (Firefox + PulseAudio null sink "probe"): RMS before any gesture vs. while tapping/buying.
import asyncio, sys, subprocess, array, math, os
from playwright.async_api import async_playwright
URL=sys.argv[1]
def rms(fn):
    a=array.array('h'); a.frombytes(open(fn,'rb').read()[:(os.path.getsize(fn)//2)*2])
    return round(math.sqrt(sum(x*x for x in a)/max(1,len(a))),1)
async def main():
    async with async_playwright() as p:
        b = await p.firefox.launch(headless=False, firefox_user_prefs={"media.autoplay.default":0,"media.autoplay.block-webaudio":False})
        pg = await (await b.new_context(viewport={"width":1280,"height":720})).new_page()
        await pg.goto(URL)
        for _ in range(80):
            await pg.wait_for_timeout(500)
            if await pg.evaluate("window.__boomtown || null"): break
        async def rec(tag, act):
            fn=f"/tmp/it_{tag}.raw"; pr=subprocess.Popen(["parec","-d","probe.monitor","--format=s16le","--channels=1","--rate=22050",fn])
            await act(); pr.terminate(); pr.wait(); print(tag, "rms", rms(fn), flush=True)
        await rec("idle-no-gesture", lambda: pg.wait_for_timeout(2000))
        S=1280/1138.0
        async def taps():
            for k in range(8):
                await pg.mouse.click(250*S,148*S); await pg.wait_for_timeout(300)
        await rec("tapping-lemon", taps)
        await b.close()
asyncio.run(main())
