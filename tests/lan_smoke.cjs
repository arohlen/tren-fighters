// Cross-platform loopback runner. Pass the Godot console executable and suite.
const {spawn}=require('node:child_process')
const [godot,suite='lan_mixed',...options]=process.argv.slice(2)
if(!['lan','lan_mixed'].includes(suite)) throw Error('Expected lan or lan_mixed')
let joined=false
function launch(role){
  const child=spawn(godot,['--headless','--path','.','--max-fps','120','--quit-after','3600','--log-file',
    '.godot/'+suite+'-'+role+'.log','--script','tests/'+suite+'.gd','--',role,...options],{windowsHide:true})
  let log=''
  function record(data){
    log+=data
    if(role==='host'&&!joined&&log.includes('HOST LISTENING')){
      joined=true
      launch('guest')
      if(suite==='lan')setTimeout(()=>launch('late'),5000)
    }
  }
  child.stdout.on('data',record)
  child.stderr.on('data',record)
  child.on('close',code=>{
    console.log(role,code,log.replace(/PASS four seats .*/g,'PASS four seats').slice(-650))
    if(code!==0||/ERROR:|FAIL/.test(log)||!joined)process.exitCode=1
  })
}
launch('host')
