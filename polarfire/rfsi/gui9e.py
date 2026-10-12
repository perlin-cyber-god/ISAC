import sqlite3, json, sys, time
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse, parse_qs
DB = sys.argv[1] if len(sys.argv) > 1 else 'rfsi8e.db'
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
N_EV, S_EV, WEAK = 40, 4, 5.0           # broadband-event display rule (rule 62, unvalidated until step 9a)
NR = 120                                # time rows of the waterfall / tape
CACHE = {}

def state(run, end, win, cb=None):
    c = sqlite3.connect('file:%s?mode=ro' % DB, uri=True, timeout=2)
    try:
        if run is None: run = c.execute('select max(run_id) from runs8').fetchone()[0]
        meta = c.execute('select started,lo_hz,hi_hz,gain_db,thr_db,mode,g,maxwait_s from runs8 where run_id=?', (run,)).fetchone()
        t0, tmax, nk = c.execute('select min(t_unix), max(t_unix), max(k) from visits where run_id=?', (run,)).fetchone()
        if meta is None or t0 is None: return {'empty': True}
        lo, hi = meta[1], meta[2]
        cbh = (cb * 1000.0) if cb else (200000.0 if (lo >= 86e6 and hi <= 109e6) else 25000.0)   # channel group width: FM broadcast 200 kHz, else 25 kHz
        df = max(25000.0, (hi - lo) / 800.0); dt = win / NR
        el = tmax - t0
        end = el if end is None else min(max(end, 0), el)
        a, b = t0 + end - win, t0 + end
        W = (run, a, b)
        v = c.execute('select count(*), avg(dur_ms), max(dur_ms), sum(clip_pct>=0.01), avg(proc_ms), max(proc_ms) from visits where run_id=? and t_unix between ? and ?', W).fetchone()
        nh = c.execute('select count(*) from obs8 where run_id=? and t_unix between ? and ?', W).fetchone()[0]
        cells = c.execute('select cast((t_unix-?)/? as int), cast((f_hz-?)/? as int), max(excess_db) from obs8 where run_id=? and t_unix between ? and ? group by 1,2', (a, dt, lo, df) + W).fetchall()
        tv = c.execute('select k, cast((t_unix-?)/? as int), count(*) from visits where run_id=? and t_unix between ? and ? group by 1,2', (a, dt) + W).fetchall()
        th = c.execute('select k, cast((t_unix-?)/? as int), count(*) from obs8 where run_id=? and t_unix between ? and ? group by 1,2', (a, dt) + W).fetchall()
        top = c.execute('select cast(f_hz/%d as int), count(*), max(excess_db), avg(f_hz), count(distinct track_id) from obs8 where run_id=? and t_unix between ? and ? group by 1 order by 2 desc limit 10' % cbh, W).fetchall()
        chcells = []; first = {}
        if top:
            ids = ','.join(str(int(x[0])) for x in top)
            ids3 = ','.join(str(int(x[0]) + d) for x in top for d in (-1, 0, 1))
            first = dict(c.execute('select cast(f_hz/%d as int), min(t_unix) from obs8 where run_id=? and t_unix<=? and cast(f_hz/%d as int) in (%s) group by 1' % (cbh, cbh, ids3), (run, b)).fetchall())
            chcells = c.execute('select cast(f_hz/%d as int), cast((t_unix-?)/? as int), max(excess_db) from obs8 where run_id=? and t_unix between ? and ? and cast(f_hz/%d as int) in (%s) group by 1,2' % (cbh, cbh, ids), (a, dt) + W).fetchall()
        lc = c.execute('select count(*) from (select k from visits where run_id=? and t_unix<=? group by k having count(*)<20)', (run, b)).fetchone()[0]
        h10 = c.execute('select cast((t_unix-?)/10 as int) bn, count(*), sum(excess_db<?), count(distinct case when excess_db<? then k end) from obs8 where run_id=? and t_unix between ? and ? group by bn', (t0, WEAK, WEAK) + W).fetchall()
        flag = [bn * 10 for bn, n, w, s in h10 if (w or 0) >= N_EV and s >= S_EV]
        tpm = c.execute('select cast((mt-?)/60 as int) m, count(*) from (select min(t_unix) mt from obs8 where run_id=? and t_unix<=? group by track_id) group by m', (t0, run, b)).fetchall()
        return {'run': run, 'meta': dict(zip(['started', 'lo', 'hi', 'gain', 'thr', 'mode', 'g', 'maxwait'], meta)), 'nslices': (nk or 0) + 1,
                'elapsed': el, 'end': end, 'win': win, 'age': time.time() - tmax, 'nr': NR, 'df': df, 'ncols': int((hi - lo) // df) + 1,
                'visits': {'n': v[0], 'dur': v[1], 'durmax': v[2], 'clipped': v[3] or 0, 'proc': v[4], 'procmax': v[5]}, 'nh': nh,
                'cells': cells, 'tv': tv, 'th': th,
                'channels': [{'f': x[3] / 1e6, 'n': x[1], 'max': x[2], 'trk': x[4], 'bin': int(x[0]), 'new': min(first.get(int(x[0]) + d, 1e18) for d in (-1, 0, 1)) >= a and a > t0 + 120} for x in top], 'chcells': chcells,
                'tpm': tpm, 'learning': lc, 'cb': cbh / 1000.0, 'flag': flag, 'event_now': any(f >= end - 30 for f in flag), 'rule': [N_EV, S_EV, WEAK]}
    finally:
        c.close()

HTML = r"""<!doctype html><html><head><meta charset="utf-8"><title>RFSI monitor</title><style>
:root{--bg:#050807;--ph:#6dff9c;--mid:#2f9c5c;--dim:#1a5232;--grid:#0f2a1c;--txt:#4fae78;--al:#ff6a3d}
html,body{height:100%;margin:0;background:var(--bg);color:var(--txt);font:13px "DejaVu Sans Mono","Liberation Mono","Ubuntu Mono",monospace}
#scr{height:100%;display:grid;grid-template-rows:auto auto 1fr auto auto;padding:8px 12px;box-sizing:border-box;gap:6px}
#top{display:flex;justify-content:space-between;align-items:baseline;border-bottom:1px solid var(--dim);padding-bottom:4px}
#top b{color:var(--ph);letter-spacing:.12em;font-weight:normal}#ann{color:var(--txt);white-space:pre}
.ctl span{cursor:pointer;margin-left:10px;padding:0 4px}.ctl .on{background:var(--ph);color:var(--bg)}
#main{display:grid;grid-template-columns:1fr 420px;gap:12px;min-height:0}
#left{display:grid;grid-template-rows:30% 1fr;min-height:0}#right{display:grid;grid-template-rows:auto 1fr 1.1fr;min-height:0;gap:6px}
.pn{position:relative;min-height:0}.pn canvas{position:absolute;left:0;top:0;width:100%;height:100%}
#ro{margin:0;color:var(--ph);line-height:1.35;border-top:1px solid var(--dim);border-bottom:1px solid var(--dim);padding:4px 0;font:inherit;white-space:pre}
#strip{height:54px}#evr{display:flex;justify-content:space-between;min-height:20px}#ev{color:var(--al)}#hov{color:var(--ph)}
#wf{cursor:crosshair}#xh{position:absolute;top:0;bottom:0;width:1px;background:rgba(109,255,156,.35);display:none;pointer-events:none}
input[type=range]{-webkit-appearance:none;appearance:none;width:100%;height:14px;background:transparent;margin:0}
input[type=range]::-webkit-slider-runnable-track{height:1px;background:var(--dim)}input[type=range]::-moz-range-track{height:1px;background:var(--dim)}
input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:7px;height:13px;background:var(--ph);border:0;border-radius:0}
input[type=range]::-moz-range-thumb{width:7px;height:13px;background:var(--ph);border:0;border-radius:0}
</style></head><body><div id="scr">
<div id="top"><span><b>RFSI</b> receive-only spectrum watch</span><span id="ann"></span><span class="ctl"><span class="w" data-w="60">1M</span><span class="w on" data-w="300">5M</span><span class="w" data-w="900">15M</span><span id="fol" class="on">FOLLOW</span><span><a id="csv" href="/export.csv" style="color:inherit;text-decoration:none">CSV</a></span></span></div>
<div id="evr"><span id="ev"></span><span id="hov"></span></div>
<div id="main"><div id="left"><div class="pn"><canvas id="spec"></canvas></div><div class="pn"><canvas id="wf"></canvas><div id="xh"></div></div></div>
<div id="right"><pre id="ro"></pre><div class="pn"><canvas id="tape"></canvas></div><div class="pn"><canvas id="chan"></canvas></div></div></div>
<div class="pn" id="strip"><canvas id="stripc"></canvas></div><input type="range" id="sl" min="0" max="1" step="1" value="0">
</div><script>
const $=id=>document.getElementById(id);let live=true,win=300,last=null;
const FS=Math.max(10,Math.min(22,+(new URLSearchParams(location.search).get('fs')||13))),CW=.602*FS,LM=Math.ceil(5*CW)+12;
const FONT=FS+'px "DejaVu Sans Mono","Liberation Mono","Ubuntu Mono",monospace';document.body.style.fontSize=FS+'px';let WFG=null;
const C={ph:'#6dff9c',mid:'#2f9c5c',dim:'#1a5232',grid:'#0f2a1c',txt:'#4fae78',al:'#ff6a3d'};
const ramp=v=>{v=.2+.8*Math.min(1,Math.max(0,v));return 'rgb('+((10+190*Math.pow(v,1.5))|0)+','+((45+210*Math.pow(v,.8))|0)+','+((22+175*Math.pow(v,1.7))|0)+')'};
const fmt=t=>{t=Math.max(0,Math.floor(t));return Math.floor(t/60)+':'+String(t%60).padStart(2,'0')};
function cv(id){const c=$(id),r=c.getBoundingClientRect(),d=window.devicePixelRatio||1;c.width=r.width*d;c.height=r.height*d;const g=c.getContext('2d');g.setTransform(d,0,0,d,0,0);g.clearRect(0,0,r.width,r.height);g.font=FONT;g.lineWidth=1;g.setLineDash([]);return[g,r.width,r.height]}
function ln(g,x1,y1,x2,y2){g.beginPath();g.moveTo(x1,y1);g.lineTo(x2,y2);g.stroke()}
function txt(g,s,x,y,col,al){g.fillStyle=col||C.txt;g.textAlign=al||'left';g.fillText(s,x,y)}
function grat(g,L,T,pw,ph,nx,ny){g.strokeStyle=C.grid;g.setLineDash([1,3]);for(let i=0;i<=nx;i++){const x=Math.round(L+pw*i/nx)+.5;ln(g,x,T,x,T+ph)}for(let i=0;i<=ny;i++){const y=Math.round(T+ph*i/ny)+.5;ln(g,L,y,L+pw,y)}g.setLineDash([]);g.strokeStyle=C.dim;g.strokeRect(L+.5,T+.5,pw,ph)}
function drawSpec(d){const[g,W,H]=cv('spec'),L=LM,R=14,T=FS+8,B=4,pw=W-L-R,ph=H-T-B,lo=d.meta.lo/1e6,hi=d.meta.hi/1e6,nc=d.ncols,cw=pw/nc;
 grat(g,L,T,pw,ph,10,5);for(let i=0;i<=5;i++)txt(g,String(50-10*i),L-6,T+ph*i/5+FS*.35,C.txt,'right');
 txt(g,'dB over slice baseline',L,FS,C.txt);txt(g,'dim = peak hold '+fmt(d.win)+'   bright = newest '+Math.round(d.win*.1)+' s',L+pw,FS,C.txt,'right');
 const pk=new Float32Array(nc+1),lv=new Float32Array(nc+1),r0=d.nr*.9;
 for(const e of d.cells){const c=e[1];if(c<0||c>nc)continue;if(e[2]>pk[c])pk[c]=e[2];if(e[0]>=r0&&e[2]>lv[c])lv[c]=e[2]}
 const stick=(a,col,blur)=>{g.strokeStyle=col;g.shadowColor=C.ph;g.shadowBlur=blur;for(let c=0;c<=nc;c++){if(a[c]<=0)continue;const x=Math.round(L+(c+.5)*cw)+.5,y=T+ph*(1-Math.min(a[c],50)/50);ln(g,x,T+ph,x,y)}g.shadowBlur=0};
 stick(pk,C.mid,0);stick(lv,C.ph,5);
 const y3=T+ph*(1-d.meta.thr/50);g.strokeStyle=C.al;g.setLineDash([4,4]);ln(g,L,y3,L+pw,y3);g.setLineDash([]);txt(g,'THR '+d.meta.thr,L+pw-2,y3-3,C.al,'right')}
function drawWf(d){const[g,W,H]=cv('wf'),L=LM,R=14,T=4,B=FS+9,pw=W-L-R,ph=H-T-B,lo=d.meta.lo/1e6,hi=d.meta.hi/1e6,nc=d.ncols,nr=d.nr,cw=pw/nc,rh=ph/nr,map=new Map();
 g.fillStyle='#07100b';g.fillRect(L,T,pw,ph);
 for(const e of d.cells){const r=Math.min(e[0],nr-1),c=e[1];if(c<0||c>=nc||r<0)continue;map.set(r*65536+c,e[2]);g.fillStyle=ramp((e[2]-3)/42);g.fillRect(L+c*cw-.5,T+(nr-1-r)*rh,Math.max(2,cw+.3),Math.ceil(rh)+.5)}
 grat(g,L,T,pw,ph,10,4);
 for(let i=0;i<=10;i++)txt(g,(lo+(hi-lo)*i/10).toFixed(1),i===10?W-2:L+pw*i/10,H-4,C.txt,i===10?'right':'center');
 for(let i=0;i<=4;i++)txt(g,fmt(d.end-d.win*i/4),L-6,T+ph*i/4+(i?0:FS*.7)+FS*.3,C.txt,'right');
 WFG={L,T,pw,ph,lo,hi,nc,nr,end:d.end,win:d.win,map};
 g.strokeStyle=C.al;let first=true;for(const f of d.flag){const y1=T+ph*(d.end-f-10)/d.win,y2=T+ph*(d.end-f)/d.win;if(y2<T||y1>T+ph)continue;const a=Math.max(T,y1),b=Math.min(T+ph,y2),x=L+pw+7;ln(g,x,a,x,b);ln(g,x-3,a+.5,x,a+.5);ln(g,x-3,b-.5,x,b-.5);if(first){txt(g,'BB',x-6,a+FS,C.al,'right');first=false}}}
function drawTape(d){const[g,W,H]=cv('tape'),L=Math.ceil(5*CW)+10,R=6,T=FS+8,B=4,pw=W-L-R,ph=H-T-B,n=d.nslices,nr=d.nr,cw=pw/nr,rh=ph/n,lo=d.meta.lo/1e6;
 txt(g,'SCHEDULER TAPE   dim = visit  bright = hit',4,FS,C.txt);let vm=1;for(const e of d.tv)if(e[2]>vm)vm=e[2];
 g.strokeStyle=C.grid;g.setLineDash([1,3]);for(let k=0;k<n;k++){const y=Math.round(T+k*rh+rh/2)+.5;ln(g,L,y,L+pw,y);txt(g,(lo+.9+1.6*k).toFixed(1),L-6,y+FS*.35,C.txt,'right')}g.setLineDash([]);
 for(const e of d.tv){const r=Math.min(e[1],nr-1);g.fillStyle='rgba(47,156,92,'+(.3+.7*e[2]/vm)+')';g.fillRect(L+r*cw,T+e[0]*rh+rh*.3,Math.max(1,cw-.3),rh*.4)}
 for(const e of d.th){const r=Math.min(e[1],nr-1);g.fillStyle=C.ph;g.fillRect(L+r*cw,T+e[0]*rh+rh*.08,Math.max(1,cw-.3),rh*.84)}
 g.strokeStyle=C.dim;g.strokeRect(L+.5,T+.5,pw,ph)}
function drawChan(d){const[g,W,H]=cv('chan'),L=Math.ceil(4+22*CW)+6,R=6,T=FS+8,B=4,pw=W-L-R,ph=H-T-B,nr=d.nr,cw=pw/nr,n=Math.max(10,d.channels.length),rh=Math.min(FS+9,ph/n);
 txt(g,'CHANNEL LOG '+(d.cb>25?d.cb+' kHz groups':'')+'  MHz dB hits',4,FS,C.txt);const idx={};
 d.channels.forEach((c,i)=>{idx[c.bin]=i;const y=T+i*rh;txt(g,c.f.toFixed(3)+' '+c.max.toFixed(0).padStart(3)+' '+String(c.n).padStart(5),4,y+rh*.72,C.ph);if(c.new)txt(g,'NEW',4+18*CW,y+rh*.72,C.al);g.strokeStyle=C.grid;g.setLineDash([1,3]);ln(g,L,Math.round(y+rh/2)+.5,L+pw,Math.round(y+rh/2)+.5);g.setLineDash([])});
 for(const e of d.chcells){const i=idx[e[0]];if(i===undefined)continue;const r=Math.min(e[1],nr-1);g.fillStyle=ramp((e[2]-3)/42);g.fillRect(L+r*cw,T+i*rh+rh*.15,Math.max(1,cw-.3),rh*.7)}
 g.strokeStyle=C.dim;g.strokeRect(L+.5,T+.5,pw,Math.max(rh*d.channels.length,1))}
function drawStrip(d){const[g,W,H]=cv('stripc'),L=LM,R=14,T=FS+3,B=2,pw=W-L-R,ph=H-T-B,nm=Math.max(1,Math.ceil(d.elapsed/60)),arr=new Array(nm).fill(0);let m=1;
 for(const e of d.tpm)if(e[0]<nm){arr[e[0]]=e[1];if(e[1]>m)m=e[1]}
 txt(g,'NEW TRACKS / MIN  (max '+m+')   click to scrub',L,FS-2,C.txt);
 const x0=L+pw*Math.max(0,d.end-d.win)/d.elapsed,x1=L+pw*d.end/d.elapsed;g.fillStyle=C.grid;g.fillRect(x0,T,Math.max(1,x1-x0),ph);
 g.strokeStyle=C.mid;g.beginPath();arr.forEach((v,i)=>{const xa=L+pw*i/nm,xb=L+pw*(i+1)/nm,y=T+ph*(1-v/m);if(i===0)g.moveTo(xa,y);else g.lineTo(xa,y);g.lineTo(xb,y)});g.stroke();
 g.strokeStyle=C.ph;ln(g,Math.round(x1)+.5,T,Math.round(x1)+.5,T+ph);g.strokeStyle=C.dim;g.strokeRect(L+.5,T+.5,pw,ph)}
function wfloc(e){const G=WFG;if(!G)return null;const r=$('wf').getBoundingClientRect(),x=e.clientX-r.left,y=e.clientY-r.top;if(x<G.L||x>G.L+G.pw||y<G.T||y>G.T+G.ph)return null;
 const c=Math.floor((x-G.L)/G.pw*G.nc),rr=G.nr-1-Math.floor((y-G.T)/G.ph*G.nr);let ex=null;for(let k=-1;k<=1;k++){const v=G.map.get(rr*65536+c+k);if(v!==undefined&&(ex===null||v>ex))ex=v}
 return{x,f:G.lo+(x-G.L)/G.pw*(G.hi-G.lo),t:G.end-(y-G.T)/G.ph*G.win,ex}}
$('wf').addEventListener('mousemove',e=>{const p=wfloc(e);if(!p){$('hov').textContent='';$('xh').style.display='none';return}
 $('hov').textContent=p.f.toFixed(3)+' MHz   '+fmt(p.t)+(p.ex===null?'':'   '+p.ex.toFixed(0)+' dB')+'   click = copy MHz';$('xh').style.left=p.x+'px';$('xh').style.display='block'});
$('wf').addEventListener('mouseleave',()=>{$('hov').textContent='';$('xh').style.display='none'});
$('wf').addEventListener('click',e=>{const p=wfloc(e);if(!p)return;const f=p.f.toFixed(3);if(navigator.clipboard)navigator.clipboard.writeText(f).then(()=>{$('hov').textContent='copied '+f+' MHz'},()=>{$('hov').textContent=f+' MHz (copy blocked by the browser)'})});
function render(d){
 if(d.empty){$('ann').textContent='no data yet';return}
 const m=d.meta,lo=m.lo/1e6,hi=m.hi/1e6,fresh=d.age>-5&&d.age<15,v=d.visits,tp=d.tpm,full=Math.floor(d.end/60);
 const tot=tp.reduce((s,x)=>s+x[1],0),l5=tp.filter(x=>x[0]<full&&x[0]>=full-5).reduce((s,x)=>s+x[1],0);
 $('ann').textContent='CENTER '+((lo+hi)/2).toFixed(3)+' MHz   SPAN '+(hi-lo).toFixed(1)+' MHz   BIN '+(d.df/1000).toFixed(0)+' kHz   WINDOW '+fmt(d.win)+'   t '+fmt(d.end)+' / '+fmt(d.elapsed);
 const state=!live?'REPLAY':(fresh?'LIVE':'FINISHED (no scanner writing)'),age=d.age<3600?d.age.toFixed(0)+' s':(d.age/3600).toFixed(1)+' h',p=(a,b)=>String(a).padEnd(16)+String(b).padStart(14);
 $('ro').textContent=[(live&&fresh?'\u25cf ':'\u25cb ')+state,'RUN '+d.run+'  '+m.mode.toUpperCase()+' g='+m.g+'  MAXWAIT '+m.maxwait+' s',lo+'-'+hi+' MHz  '+d.nslices+' slices','GAIN '+m.gain+' dB  THR '+m.thr+' dB','',p('VISITS (WIN)',v.n),p('VISIT MEAN',v.dur?v.dur.toFixed(0)+' ms':'-'),p('CLIPPED',v.clipped),p('PROC MEAN',v.proc?v.proc.toFixed(1)+' ms':'-'),p('HITS (WIN)',d.nh),p('TRACKS',tot),p('TRACKS/MIN',(l5/Math.max(1,Math.min(5,full))).toFixed(1)),p('LAST VISIT',age+' ago')].join('\n');
 const al=[];if(d.event_now)al.push('BROADBAND EVENT: >= '+d.rule[0]+' weak hits from >= '+d.rule[1]+' slices in 10 s (display rule, unvalidated)');
 if(v.clipped>0)al.push('CLIPPING: '+v.clipped+' visits clipped in window, lower the gain');
 if((v.dur||0)>200||(v.durmax||0)>400)al.push('TIMING: visit mean '+(v.dur||0).toFixed(0)+' ms, max '+(v.durmax||0).toFixed(0)+' ms (normal about 173)');
 if((v.procmax||0)>100)al.push('SLOW PROCESSING: max '+v.procmax.toFixed(0)+' ms');
 $('ev').style.color=al.length?'var(--al)':'var(--txt)';$('ev').textContent=al.length?'!! '+al.join('  |  '):(d.learning>0?'learning baselines: '+d.learning+' of '+d.nslices+' slices have fewer than 20 visits, no detection there yet':'');
 $('csv').href='/export.csv?win='+d.win+(live?'':'&end='+d.end.toFixed(1));
 $('sl').max=Math.floor(d.elapsed);if(live)$('sl').value=Math.floor(d.end);
 drawSpec(d);drawWf(d);drawTape(d);drawChan(d);drawStrip(d)}
async function poll(){const p=new URLSearchParams({win:win});const cbq=new URLSearchParams(location.search).get('cb');if(cbq)p.set('cb',cbq);if(!live)p.set('end',$('sl').value);
 try{last=await(await fetch('/api?'+p)).json();if(last.error&&!last.meta){$('ann').textContent=last.error}else render(last)}catch(e){$('ann').textContent='no connection to server'}}
function setLive(x){live=x;$('fol').className=x?'on':'';poll()}
document.querySelectorAll('.w').forEach(e=>e.addEventListener('click',()=>{win=+e.dataset.w;document.querySelectorAll('.w').forEach(o=>o.className='w'+(o===e?' on':''));poll()}));
$('fol').addEventListener('click',()=>setLive(!live));$('sl').addEventListener('input',()=>{live=false;$('fol').className='';poll()});
$('stripc').addEventListener('click',e=>{if(!last)return;const r=e.target.getBoundingClientRect(),t=(e.clientX-r.left-LM)/(r.width-LM-14)*last.elapsed;$('sl').value=Math.max(0,Math.min(last.elapsed,t));live=false;$('fol').className='';poll()});
document.addEventListener('keydown',e=>{if(!last||(e.key!=='ArrowLeft'&&e.key!=='ArrowRight'))return;const s=(e.shiftKey?60:10)*(e.key==='ArrowLeft'?-1:1);$('sl').value=Math.max(0,Math.min(last.elapsed,last.end+s));live=false;$('fol').className='';poll()});
window.addEventListener('resize',()=>{if(last)render(last)});setInterval(poll,2000);poll();
</script></body></html>"""

def export(end, win):
    c = sqlite3.connect('file:%s?mode=ro' % DB, uri=True, timeout=2)
    try:
        run = c.execute('select max(run_id) from runs8').fetchone()[0]
        t0, tmax = c.execute('select min(t_unix), max(t_unix) from visits where run_id=?', (run,)).fetchone()
        end = (tmax - t0) if end is None else min(max(end, 0), tmax - t0)
        a, b = t0 + end - win, t0 + end
        rows = c.execute('select track_id, min(t_unix)-?, max(t_unix)-?, count(*), avg(f_hz)/1e6, max(excess_db), max(width_khz) from obs8 where run_id=? and t_unix between ? and ? group by track_id order by 2', (t0, t0, run, a, b)).fetchall()
        return 'track_id,first_s,last_s,hits,f_mhz,max_excess_db,max_width_khz\n' + ''.join('%d,%.2f,%.2f,%d,%.4f,%.1f,%.0f\n' % r for r in rows)
    finally:
        c.close()

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        u = urlparse(self.path)
        if u.path == '/api':
            q = parse_qs(u.query)
            run = int(q['run'][0]) if 'run' in q else None
            end = float(q['end'][0]) if 'end' in q else None
            win = float(q.get('win', ['300'])[0]); cb = float(q['cb'][0]) if 'cb' in q else None
            try:
                d = state(run, end, win, cb); CACHE['last'] = d
            except sqlite3.Error as e:
                d = dict(CACHE.get('last') or {'empty': True}); d['stale'] = True; d['error'] = str(e)
            body, ctype = json.dumps(d).encode(), 'application/json'
        elif u.path == '/export.csv':
            q = parse_qs(u.query)
            try: body = export(float(q['end'][0]) if 'end' in q else None, float(q.get('win', ['300'])[0])).encode()
            except Exception as e: body = ('error: %s' % e).encode()
            ctype = 'text/csv'
        else:
            body, ctype = HTML.encode(), 'text/html; charset=utf-8'
        self.send_response(200); self.send_header('Content-Type', ctype);
        if u.path == '/export.csv': self.send_header('Content-Disposition', 'attachment; filename="rfsi_window.csv"')
        self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)

if __name__ == '__main__':
    print('GUI for %s at http://127.0.0.1:%d  (Ctrl-C to stop)' % (DB, PORT))
    ThreadingHTTPServer(('127.0.0.1', PORT), H).serve_forever()
