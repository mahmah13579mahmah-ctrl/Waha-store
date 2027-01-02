import asyncio, os, sys
from playwright.async_api import async_playwright
SRC=os.path.abspath(sys.argv[1]); OUT=sys.argv[2]; os.makedirs(OUT,exist_ok=True)
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(channel="chrome")
        c=await b.new_context(viewport={"width":412,"height":915},device_scale_factor=2.625,is_mobile=True,has_touch=True,
            locale="ar-SA",timezone_id="Asia/Riyadh",geolocation={"latitude":24.7136,"longitude":46.6753},permissions=["geolocation"])
        pg=await c.new_page()
        await pg.goto("file://"+SRC+"#home"); await pg.wait_for_timeout(15000)
        await pg.screenshot(path=f"{OUT}/w-home.png")
        for h in ["mushaf","tilawa","quiz","tasmee","basair","azkar","hadith","prayer","qibla"]:
            await pg.evaluate(f"location.hash='#{h}'"); await pg.wait_for_timeout(9000)
            await pg.screenshot(path=f"{OUT}/w-{h}.png")
        await pg.evaluate("location.hash='#home'"); await pg.wait_for_timeout(4000)
        for txt in ["الأذكار","الحديث","الصلاة","القبلة"]:
            try:
                await pg.evaluate("location.hash='#home'"); await pg.wait_for_timeout(3000)
                await pg.get_by_text(txt,exact=False).first.click(timeout=5000); await pg.wait_for_timeout(8000)
                await pg.screenshot(path=f"{OUT}/t-{txt}.png")
            except Exception as e: print(txt,e)
        await b.close()
asyncio.run(main())
