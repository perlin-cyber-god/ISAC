import sqlite3, json, sys, time
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse, parse_qs
DB = sys.argv[1] if len(sys.argv) > 1 else 'rfsi8e.db'
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
N_EV, S_EV, WEAK = 40, 4, 5.0           # broadband-event display rule (rule 62, unvalidated until step 9a)
CACHE = {}

def state(run, end, win):
    c = sqlite3.connect('file:%s?mode=ro' % DB, uri=True, timeout=2)
    try:
        if run is None: run = c.execute('select max(run_id) from runs8').fetchone()[0]
        meta = c.execute('select started,lo_hz,hi_hz,gain_db,thr_db,mode,g,maxwait_s from runs8 where run_id=?', (run,)).fetchone()
        t0, tmax, nk = c.execute('select min(t_unix), max(t_unix), max(k) from visits where run_id=?', (run,)).fetchone()
        if meta is None or t0 is None: return {'empty': True}
        el = tmax - t0
        end = el if end is None else min(max(end, 0), el)
        a, b = t0 + end - win, t0 + end
        W = (run, a, b)
        v = c.execute('select count(*), avg(dur_ms), max(dur_ms), sum(clip_pct>=0.01), avg(proc_ms) from visits where run_id=? and t_unix between ? and ?', W).fetchone()
        sv = dict(c.execute('select k, count(*) from visits where run_id=? and t_unix between ? and ? group by k', W).fetchall())
        sh = dict(c.execute('select k, count(*) from obs8 where run_id=? and t_unix between ? and ? group by k', W).fetchall())
        fh = c.execute('select cast(f_hz/50000 as int), count(*), max(excess_db) from obs8 where run_id=? and t_unix between ? and ? group by 1', W).fetchall()
        h10 = c.execute('select cast((t_unix-?)/10 as int) bn, count(*), sum(excess_db<?), count(distinct case when excess_db<? then k end) from obs8 where run_id=? and t_unix between ? and ? group by bn', (t0, WEAK, WEAK) + W).fetchall()
        tpm = c.execute('select cast((mt-?)/60 as int) m, count(*) from (select min(t_unix) mt from obs8 where run_id=? and t_unix<=? group by track_id) group by m', (t0, run, b)).fetchall()
        ch = c.execute('select cast(f_hz/10000 as int), count(*), count(distinct track_id), max(excess_db), max(t_unix) from obs8 where run_id=? and t_unix<=? group by 1 order by 2 desc limit 12', (run, b)).fetchall()
        fd = c.execute('select t_unix, k, f_hz, excess_db, width_khz, tags from obs8 where run_id=? and t_unix<=? order by t_unix desc limit 14', (run, b)).fetchall()
        ev = [[bn*10, n, w, s] for bn, n, w, s in h10]
        flagged = [e for e in ev if e[2] >= N_EV and e[3] >= S_EV]
        return {'run': run, 'meta': dict(zip(['started','lo','hi','gain','thr','mode','g','maxwait'], meta)), 'nslices': (nk or 0) + 1,
                'elapsed': el, 'end': end, 'win': win,
                'visits': {'n': v[0], 'dur': v[1], 'durmax': v[2], 'clipped': v[3] or 0, 'proc': v[4]},
                'slice_visits': sv, 'slice_hits': sh,
                'freq': [[(x+.5)*0.05, n, m] for x, n, m in fh], 'hit10': ev,
                'tpm': tpm, 'channels': [[(x+.5)*0.01, n, t, m, tl-t0] for x, n, t, m, tl in ch],
                'feed': [[t-t0, k, f/1e6, ex, wd, tg] for t, k, f, ex, wd, tg in fd],
                'event_now': any(e[0] >= end-30 for e in flagged), 'flagged': len(flagged), 'rule': [N_EV, S_EV, WEAK], 'age': time.time() - tmax}
    finally:
        c.close()

HTML = r"""<!doctype html><html><head><meta charset="utf-8"><title>RF Spectrum Monitor</title><style>
body{background:#0e1117;color:#d7dde8;font:13px system-ui,sans-serif;margin:0;padding:10px}
h1{font-size:17px;margin:0 0 6px}h2{font-size:12px;margin:0 0 4px;color:#8fa3bf;font-weight:600}
.bar{display:flex;gap:12px;align-items:center;flex-wrap:wrap;margin-bottom:8px}.badge{padding:2px 8px;border-radius:9px;font-weight:700;font-size:11px}
.live{background:#1f7a3d}.rep{background:#8a5a00}.stale{background:#7a1f1f}
.kpis{display:grid;grid-template-columns:repeat(6,1fr);gap:8px;margin-bottom:8px}
.k,.p{background:#161b24;border:1px solid #232b38;border-radius:6px;padding:8px}.k b{display:block;font-size:20px;color:#fff}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:8px}.full{grid-column:1/3}
canvas{width:100%;display:block}table{width:100%;border-collapse:collapse;font-size:12px}td,th{padding:2px 6px;text-align:right;border-bottom:1px solid #232b38}th{color:#8fa3bf}
td:first-child,th:first-child{text-align:left}#ev{display:none;background:#7a1f1f;color:#fff;padding:6px 10px;border-radius:6px;margin-bottom:8px;font-weight:600}
select,input{background:#161b24;color:#d7dde8;border:1px solid #232b38;border-radius:4px}.note{color:#6c7a8f;font-size:11px;margin-top:6px}
</style></head><body>
<h1>RF Spectrum Monitor <span id="mode" class="badge live">LIVE</span> <span id="stale" class="badge stale" style="display:none">STALE</span></h1>
<div class="bar"><span id="info"></span><label>window <select id="win"><option value="60">1 min</option><option value="300" selected>5 min</option><option value="900">15 min</option></select></label>
<label><input type="checkbox" id="live" checked> follow live</label><input type="range" id="sl" min="0" max="1" step="1" value="0" style="width:340px"><span id="clock"></span></div>
<div id="ev"></div>
<div class="kpis"><div class="k">visits in window<b id="k1">-</b></div><div class="k">mean visit (ms)<b id="k2">-</b></div><div class="k">clipped visits<b id="k3">-</b></div>
<div class="k">tracks so far<b id="k4">-</b></div><div class="k">tracks/min (last 5 full)<b id="k5">-</b></div><div class="k">hits in window<b id="k6">-</b></div></div>
<div class="grid"><div class="p full"><h2>Activity by frequency (hits per 50 kHz, colour = strongest excess dB: blue 3 to red 45; grey bands = slices)</h2><canvas id="c1" style="height:190px"></canvas></div>
<div class="p"><h2>Scheduler: visits (blue) and hits (orange) per slice in the window</h2><canvas id="c2" style="height:150px"></canvas></div>
<div class="p"><h2>New tracks per minute (whole run, window shaded)</h2><canvas id="c3" style="height:150px"></canvas></div>
<div class="p full"><h2>Hits per 10 s in the window (red = broadband-event rule fired)</h2><canvas id="c4" style="height:90px"></canvas></div>
<div class="p"><h2>Top channels so far (10 kHz bins)</h2><table id="t1"></table></div><div class="p"><h2>Latest observations</h2><table id="t2"></table></div></div>
<div class="note">Slice centre assumed = lo + 0.9 + 1.6 k MHz (checked on the airband run: 118.9 ... 136.5). Excess is relative dB above the slice baseline, not dBm. Event rule: >= __N__ weak (< __W__ dB) hits from >= __S__ slices in 10 s (proposal, not yet validated).</div>
<script>
let live=true,last=null;const $=id=>document.getElementById(id);
const col=ex=>{const t=Math.min(1,Math.max(0,(ex-3)/42));return 'hsl('+(210-210*t)+',80%,55%)'};
const esc=s=>String(s).replace(/[&<>]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;'}[c]));
function cv(id){const c=$(id),r=c.getBoundingClientRect(),d=window.devicePixelRatio||1;c.width=r.width*d;c.height=r.height*d;const g=c.getContext('2d');g.setTransform(d,0,0,d,0,0);g.clearRect(0,0,r.width,r.height);g.font='10px system-ui';return[g,r.width,r.height]}
function bars(id,vals,colf,mark){const[g,W,H]=cv(id);const n=vals.length,m=Math.max(1,...vals),bw=W/Math.max(n,1);
 if(mark){g.fillStyle='#232b38';g.fillRect(mark[0]*bw,0,Math.max(1,(mark[1]-mark[0])*bw),H-12)}
 vals.forEach((v,i)=>{g.fillStyle=colf(i,v);const h=v/m*(H-24);g.fillRect(i*bw+1,H-12-h,Math.max(1,bw-2),h)});
 g.fillStyle='#8fa3bf';g.fillText('max '+m,2,10);return[g,W,H,bw]}
function render(d){
 if(d.empty){$('info').textContent='no data yet';return}
 const m=d.meta,lo=m.lo/1e6,hi=m.hi/1e6;
 const fresh=d.age>-5&&d.age<15;$('mode').textContent=!live?'REPLAY':(fresh?'LIVE':'FINISHED RUN: no scanner is writing');$('mode').className='badge '+((live&&fresh)?'live':'rep');$('stale').style.display=d.stale?'':'none';
 $('info').textContent='run '+d.run+' | '+m.mode+' g='+m.g+' | '+lo+'-'+hi+' MHz | gain '+m.gain+' dB | THR '+m.thr+' dB | MAXWAIT '+m.maxwait+' s | '+d.nslices+' slices';
 $('sl').max=Math.floor(d.elapsed);if(live)$('sl').value=Math.floor(d.end);
 $('clock').textContent='t = '+d.end.toFixed(0)+' s of '+d.elapsed.toFixed(0)+' s | last visit '+(d.age<3600?d.age.toFixed(0)+' s':(d.age/3600).toFixed(1)+' h')+' ago';
 const v=d.visits,hits=d.freq.reduce((s,x)=>s+x[1],0),tp=d.tpm,full=Math.floor(d.end/60),l5=tp.filter(x=>x[0]<full&&x[0]>=full-5).reduce((s,x)=>s+x[1],0);
 $('k1').textContent=v.n;$('k2').textContent=v.dur?v.dur.toFixed(0):'-';$('k3').textContent=v.clipped;$('k4').textContent=tp.reduce((s,x)=>s+x[1],0);$('k5').textContent=(l5/Math.max(1,Math.min(5,full))).toFixed(1);$('k6').textContent=hits;
 const ev=$('ev');if(d.event_now){ev.style.display='block';ev.textContent='Broadband event suspected: many weak hits from several slices in the last 30 s ('+d.flagged+' flagged 10-s bins in window)'}else ev.style.display='none';
 // c1 frequency
 {const[g,W,H]=cv('c1'),pw=H-14,nmax=Math.max(1,...d.freq.map(x=>x[1]));
  for(let k=0;k<d.nslices;k+=2){const x0=(lo+0.9+1.6*k-0.8-lo)/(hi-lo)*W;g.fillStyle='#1b2230';g.fillRect(x0,0,1.6/(hi-lo)*W,pw)}
  d.freq.forEach(x=>{const px=(x[0]-lo)/(hi-lo)*W,h=Math.sqrt(x[1]/nmax)*(pw-4);g.fillStyle=col(x[2]);g.fillRect(px-1,pw-h,Math.max(2,W*0.05/(hi-lo)),h)});
  g.fillStyle='#8fa3bf';const st=(hi-lo)>25?5:2;for(let f=Math.ceil(lo/st)*st;f<=hi;f+=st)g.fillText(f+'',Math.max(0,(f-lo)/(hi-lo)*W-8),H-2);g.fillText('sqrt scale, max '+nmax+' hits/bin',4,10)}
 // c2 slices
 {const[g,W,H]=cv('c2'),n=d.nslices,bw=W/n,vm=Math.max(1,...Object.values(d.slice_visits)),hm=Math.max(1,...Object.values(d.slice_hits));
  for(let k=0;k<n;k++){const a=d.slice_visits[k]||0,b=d.slice_hits[k]||0,h1=a/vm*(H-30),h2=b/hm*(H-30);
   g.fillStyle='#3f7fd8';g.fillRect(k*bw+2,H-14-h1,bw/2-2,h1);g.fillStyle='#e0902f';g.fillRect(k*bw+bw/2,H-14-h2,bw/2-2,h2);
   g.fillStyle='#8fa3bf';g.fillText((lo+0.9+1.6*k).toFixed(1),k*bw+2,H-3);g.fillText(a,k*bw+2,H-16-h1)}}
 // c3 tracks per minute
 {const nm=Math.floor(d.elapsed/60)+1,arr=new Array(nm).fill(0);tp.forEach(x=>{if(x[0]<nm)arr[x[0]]=x[1]});
  bars('c3',arr,()=>'#4bb37a',[Math.max(0,(d.end-d.win)/60),d.end/60])}
 // c4 hit10
 {const b0=Math.floor((d.end-d.win)/10),b1=Math.floor(d.end/10),arr=[],fl=[];for(let i=b0;i<=b1;i++){arr.push(0);fl.push(0)}
  d.hit10.forEach(e=>{const i=e[0]/10-b0;if(i>=0&&i<arr.length){arr[i]=e[1];fl[i]=(e[2]>=d.rule[0]&&e[3]>=d.rule[1])?1:0}});
  bars('c4',arr,i=>fl[i]?'#d9423e':'#3f7fd8')}
 $('t1').innerHTML='<tr><th>MHz</th><th>hits</th><th>tracks</th><th>max dB</th><th>last seen s</th></tr>'+d.channels.map(c=>'<tr><td>'+c[0].toFixed(3)+'</td><td>'+c[1]+'</td><td>'+c[2]+'</td><td style="color:'+col(c[3])+'">'+c[3].toFixed(1)+'</td><td>'+c[4].toFixed(0)+'</td></tr>').join('');
 $('t2').innerHTML='<tr><th>t s</th><th>MHz</th><th>dB</th><th>kHz</th><th>tag</th></tr>'+d.feed.map(f=>'<tr><td>'+f[0].toFixed(1)+'</td><td>'+f[2].toFixed(3)+'</td><td style="color:'+col(f[3])+'">'+f[3].toFixed(1)+'</td><td>'+f[4].toFixed(0)+'</td><td>'+esc(f[5]||'')+'</td></tr>').join('')}
async function poll(){const p=new URLSearchParams({win:$('win').value});if(!live)p.set('end',$('sl').value);
 try{last=await(await fetch('/api?'+p)).json();if(last.error&&!last.meta){$('info').textContent=last.error}else render(last)}catch(e){$('info').textContent='no connection to server'}}
$('live').addEventListener('change',e=>{live=e.target.checked;poll()});$('sl').addEventListener('input',()=>{live=false;$('live').checked=false;poll()});$('win').addEventListener('change',poll);
window.addEventListener('resize',()=>{if(last)render(last)});setInterval(poll,2000);poll();
</script></body></html>""".replace('__N__', str(N_EV)).replace('__S__', str(S_EV)).replace('__W__', str(int(WEAK)))

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        u = urlparse(self.path)
        if u.path == '/api':
            q = parse_qs(u.query)
            run = int(q['run'][0]) if 'run' in q else None
            end = float(q['end'][0]) if 'end' in q else None
            win = float(q.get('win', ['300'])[0])
            try:
                d = state(run, end, win); CACHE['last'] = d
            except sqlite3.Error as e:
                d = dict(CACHE.get('last') or {'empty': True}); d['stale'] = True; d['error'] = str(e)
            body, ctype = json.dumps(d).encode(), 'application/json'
        else:
            body, ctype = HTML.encode(), 'text/html; charset=utf-8'
        self.send_response(200); self.send_header('Content-Type', ctype); self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)

if __name__ == '__main__':
    print('GUI for %s at http://127.0.0.1:%d  (Ctrl-C to stop)' % (DB, PORT))
    ThreadingHTTPServer(('127.0.0.1', PORT), H).serve_forever()
