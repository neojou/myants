# 用法：python3 shot115.py PORT OUT.png SHOT LS RUN_MS ACTIONS
#  LS: localStorage antsim.ui.v1 內容（\n 分隔，"-" 表示不寫）；ACTIONS: "click:x,y;run:ms;move:x,y;down:x,y;dragto:x,y;up"（"-" 無）
# 同 r86/shot86.py：假時鐘 RUN_MS 後 resume，再依 ACTIONS 操作、最後截圖。
import asyncio,sys
from playwright.async_api import async_playwright
port,out,shot,ls,run_ms,actions=sys.argv[1:7]
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path="/usr/bin/google-chrome",args=["--use-angle=swiftshader","--enable-unsafe-swiftshader","--ignore-gpu-blocklist","--disable-webgpu"])
        ctx=await b.new_context(viewport={"width":1600,"height":900})
        if ls!="-":
            txt=ls
            await ctx.add_init_script(f"try{{localStorage.setItem('antsim.ui.v1','{txt}\\n')}}catch(e){{}}")
        w=await ctx.new_page(); await w.goto(f"http://localhost:{port}/index.html?backend=gl"); await w.wait_for_timeout(15000); await w.close()
        pg=await ctx.new_page()
        await pg.clock.install(time="2026-10-26T12:00:00+08:00")
        q=f"&shot={shot}" if shot!="-" else ""
        await pg.goto(f"http://localhost:{port}/index.html?backend=gl&seed=12345&quality=medium{q}")
        pg.set_default_timeout(0)
        await pg.clock.run_for(int(run_ms))
        if actions!="-":
            for a in actions.split(";"):
                k,_,v=a.partition(":")
                if k=="click":
                    x,y=map(float,v.split(",")); await pg.mouse.move(x,y); await pg.clock.run_for(400); await pg.mouse.click(x,y); await pg.clock.run_for(1500)
                elif k=="move":
                    x,y=map(float,v.split(",")); await pg.mouse.move(x,y); await pg.clock.run_for(1500)
                elif k=="down":
                    x,y=map(float,v.split(",")); await pg.mouse.move(x,y); await pg.clock.run_for(400); await pg.mouse.down(); await pg.clock.run_for(600)
                elif k=="dragto":
                    x,y=map(float,v.split(","))
                    await pg.mouse.move(x,y,steps=6); await pg.clock.run_for(800)
                elif k=="up": await pg.mouse.up(); await pg.clock.run_for(600)
                elif k=="run": await pg.clock.run_for(int(v))
        await pg.clock.resume()
        ls2=await pg.evaluate("localStorage.getItem('antsim.ui.v1')")
        print('LS',repr(ls2)[:200])
        await pg.screenshot(path=out); await pg.close()
        await b.close()
asyncio.run(main())
