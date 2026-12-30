// Run from the project root using Playwright or server/node_modules/playwright-core.
const fs = require('node:fs'), http = require('node:http'), path = require('node:path')
const { chromium } = fs.existsSync('server/node_modules/playwright-core')
  ? require('../server/node_modules/playwright-core') : require('playwright')
const dir = process.argv[2] || '.godot/phase5b-web'
const server = http.createServer((req,res)=>{
  const name = req.url==='/'?'index.html':req.url.slice(1)
  if (!/^index[.\w-]+$/.test(name) || !fs.existsSync(path.join(dir,name))) return res.writeHead(404).end()
  res.setHeader('Content-Type',({js:'text/javascript',html:'text/html',wasm:'application/wasm',png:'image/png'})[name.split('.').pop()]||'application/octet-stream')
  fs.createReadStream(path.join(dir,name)).pipe(res)
})
server.listen(0,'127.0.0.1', async()=>{
  let browser
  try {
    browser = await chromium.launch({channel:process.env.CHANNEL||'msedge',headless:true,args:['--mute-audio']})
    const p = await browser.newPage({viewport:{width:1280,height:720}})
    const errors = []
    p.on('pageerror',e=>errors.push(e.message))
    p.on('console',m=>{if(m.type()==='error')errors.push(m.text().slice(0,200))})
    // Count browser frames with a WebGL color-buffer clear, ignoring idle callbacks.
    await p.addInitScript(()=>{
      let draws=0
      const proto=WebGL2RenderingContext.prototype, clear=proto.clear
      proto.clear=function(mask){
        if(mask & this.COLOR_BUFFER_BIT) draws++
        return clear.call(this,mask)
      }
      window.beachDraws=()=>draws
    })
    await p.goto('http://127.0.0.1:'+server.address().port)
    const wait = ms=>p.waitForTimeout(ms)
    await p.waitForSelector('body[data-menu="title"]',{state:'attached',timeout:45000})
    await wait(400)
    await p.mouse.click(180,266)
    await wait(500)
    await p.mouse.click(965,255)
    await wait(200)
    for(let i=0;i<5;i++){
      await p.keyboard.press('ArrowDown',{delay:60})
      await p.keyboard.press('Enter',{delay:60})
    }
    await p.keyboard.press('Escape')
    await wait(300)
    await p.screenshot({path:'.godot/web-local.png'})
    await p.mouse.click(920,563)
    await wait(4600)
    const match = await p.screenshot({path:'.godot/web-match.png'})
    // Check the red shorts to catch a blank actor layer after menu launch.
    const red = await p.evaluate(async base64=>{
      const img = await createImageBitmap(await (await fetch('data:image/png;base64,'+base64)).blob())
      const canvas = new OffscreenCanvas(img.width,img.height)
      const context = canvas.getContext('2d')
      context.drawImage(img,0,0)
      const data = context.getImageData(1030,510,66,90).data
      let count=0
      for(let i=0;i<data.length;i+=4) if(data[i]>155 && data[i+1]<90 && data[i+2]<95) count++
      return count
    },match.toString('base64'))
    if(red<45) throw Error('Muscle Beach bench cast missing: '+red)
    console.log('Bench cast pixels',red)
    await p.keyboard.down('KeyD')
    await wait(450)
    await p.keyboard.up('KeyD')
    await wait(600)
    const timing=await p.evaluate(()=>new Promise(resolve=>{
      const a=[];let last=performance.now(),start=last,previous=window.beachDraws(),callbacks=0
      function measure(){
        const now=performance.now()
        const count=window.beachDraws()
        callbacks++
        if(count>previous){a.push(now-last);last=now;previous=count}
        if(now-start<12000) requestAnimationFrame(measure)
        else {
          a.sort((a,b)=>a-b)
          resolve({callbacks,frames:a.length,fps:a.length*1000/(now-start),
            p95:a[Math.floor(.95*a.length)],p99:a[Math.floor(.99*a.length)],worst:a.at(-1)})
        }
      }
      requestAnimationFrame(measure)
    }))
    console.log('WebGL frame activity',timing)
    if(!timing.frames) throw Error('No WebGL frames detected')
    if(errors.length)throw Error(errors.slice(0,4).join(' '))
  }catch(e){console.error(String(e).slice(0,450));process.exitCode=1}
  finally{if(browser)await browser.close();server.close()}
})
