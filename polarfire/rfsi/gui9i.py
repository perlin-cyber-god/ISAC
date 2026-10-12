import sqlite3, json, sys, time, os, math, hmac, secrets, subprocess, threading, signal
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse, parse_qs
DB = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else 'rfsi8e.db')
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
N_EV, S_EV, WEAK = 40, 4, 5.0      # broadband-event display rule (display only, nothing is suppressed)
NR = 120                           # time rows of waterfall / tape
CACHE = {}
HERE = os.path.dirname(os.path.abspath(__file__))
TOKEN = secrets.token_hex(16)
LOCK = threading.Lock()
SC = {'proc': None, 'args': None, 't': 0.0}
GAINS = [0.0, 0.9, 1.4, 2.7, 3.7, 7.7, 8.7, 12.5, 14.4, 15.7, 16.6, 19.7, 20.7, 22.9, 25.4, 28.0, 29.7, 32.8, 33.8, 36.4, 37.2, 38.6, 40.2, 42.1, 43.4, 43.9, 44.5, 48.0, 49.6]

def running():
    try: r = subprocess.run(['pgrep', '-f', 'scanner2.py'], capture_output=True, text=True, timeout=3)
    except Exception: return []
    return [p for p in r.stdout.split() if p.isdigit() and int(p) != os.getpid()]

def scanner_info():
    return {'running': bool(running()), 'args': SC['args'], 'since': (time.time() - SC['t']) if SC['t'] else None}

def stop_scanner():
    p = SC['proc']
    if p is not None and p.poll() is None: p.terminate()
    if running(): subprocess.run(['pkill', '-f', 'scanner2.py'])
    for _ in range(40):
        if not running(): break
        time.sleep(0.15)
    else:
        subprocess.run(['pkill', '-9', '-f', 'scanner2.py']); time.sleep(0.5)
    time.sleep(1.0)                                   # let the USB device be released

def log_tail():
    try: return [l.rstrip() for l in open(os.path.join(HERE, 'scan_gui.log')) if 'Using avx' not in l][-6:]
    except Exception: return []

def start_scanner(lo, hi, gain, minutes):
    script = os.path.join(HERE, 'scanner2.py')
    if not os.path.exists(script): return {'ok': False, 'error': 'scanner2.py not found next to gui9g.py'}
    with LOCK:
        stop_scanner()
        cmd = [sys.executable, script, '%g' % lo, '%g' % hi, '%g' % gain, '%g' % minutes, 'act', '32', DB]
        p = subprocess.Popen(cmd, stdout=open(os.path.join(HERE, 'scan_gui.log'), 'w'), stderr=subprocess.STDOUT, cwd=HERE, start_new_session=True)
        SC.update(proc=p, args={'lo': lo, 'hi': hi, 'gain': gain, 'minutes': minutes}, t=time.time())
        time.sleep(3.0)
        if p.poll() is not None: return {'ok': False, 'error': 'scanner stopped at once (dongle busy?)', 'log': log_tail()}
    return {'ok': True}

def check_scan(j):
    lo, hi, gain, mins = float(j['lo']), float(j['hi']), float(j['gain']), float(j['minutes'])
    if not all(math.isfinite(x) for x in (lo, hi, gain, mins)): raise ValueError('not a number')
    if not (24 <= lo and hi <= 1700): raise ValueError('band must lie inside 24-1700 MHz')
    if not (2 <= hi - lo <= 200): raise ValueError('span must be 2-200 MHz')
    g = min(GAINS, key=lambda x: abs(x - gain))
    if abs(g - gain) > 0.05: raise ValueError('gain must be one of the 29 tuner steps')
    if not (1 <= mins <= 720): raise ValueError('minutes must be 1-720')
    return lo, hi, g, mins

def shutdown(*a):
    stop_scanner() if (SC['proc'] is not None and SC['proc'].poll() is None) else None
    sys.exit(0)

def latest(c):
    r = c.execute('select max(run_id) from runs8').fetchone()[0]
    if running(): return r
    v = c.execute('select max(run_id) from visits').fetchone()[0]
    return v if v is not None else r

def ro():
    return sqlite3.connect('file:%s?mode=ro' % DB, uri=True, timeout=2)

def state(run, end, win, cb=None, f0=None, f1=None):
    c = ro()
    try:
        if run is None: run = latest(c)
        meta = c.execute('select started,lo_hz,hi_hz,gain_db,thr_db,mode,g,maxwait_s from runs8 where run_id=?', (run,)).fetchone()
        t0, tmax, nk = c.execute('select min(t_unix), max(t_unix), max(k) from visits where run_id=?', (run,)).fetchone()
        if meta is None or t0 is None: return {'empty': True}
        lo, hi = meta[1], meta[2]
        f0 = lo if f0 is None else max(lo, f0); f1 = hi if f1 is None else min(hi, f1)
        if f1 - f0 < 100e3: f0, f1 = lo, hi
        span = f1 - f0; df = max(5000.0, span / 800.0); dt = win / NR
        cbh = int(cb * 1000) if cb else (200000 if (lo >= 86e6 and hi <= 109e6) else 25000)
        el = tmax - t0; end = el if end is None else min(max(end, 0), el)
        a, b = t0 + end - win, t0 + end; W = (run, a, b)
        v = c.execute('select count(*), avg(dur_ms), max(dur_ms), sum(clip_pct>=0.01), avg(proc_ms), max(proc_ms) from visits where run_id=? and t_unix between ? and ?', W).fetchone()
        nh = c.execute('select count(*) from obs8 where run_id=? and t_unix between ? and ?', W).fetchone()[0]
        cells = c.execute('select cast((t_unix-?)/? as int), cast((f_hz-?)/? as int), max(excess_db) from obs8 where run_id=? and t_unix between ? and ? and f_hz between ? and ? group by 1,2', (a, dt, f0, df) + W + (f0, f1)).fetchall()
        tv = c.execute('select k, cast((t_unix-?)/? as int), count(*) from visits where run_id=? and t_unix between ? and ? group by 1,2', (a, dt) + W).fetchall()
        th = c.execute('select k, cast((t_unix-?)/? as int), count(*) from obs8 where run_id=? and t_unix between ? and ? group by 1,2', (a, dt) + W).fetchall()
        sv = dict(c.execute('select k, count(*) from visits where run_id=? and t_unix between ? and ? group by k', W).fetchall())
        top = c.execute('select cast(f_hz/%d as int), count(*), max(excess_db), avg(f_hz), count(distinct track_id), avg(excess_db) from obs8 where run_id=? and t_unix between ? and ? group by 1 order by 2 desc limit 12' % cbh, W).fetchall()
        active = c.execute('select count(*) from (select 1 from obs8 where run_id=? and t_unix between ? and ? group by cast(f_hz/%d as int) having count(*)>=3)' % cbh, W).fetchone()[0]
        chcells, first, occ = [], {}, {}
        if top:
            ids = ','.join(str(int(x[0])) for x in top)
            ids3 = ','.join(str(int(x[0]) + d) for x in top for d in (-1, 0, 1))
            first = dict(c.execute('select cast(f_hz/%d as int), min(t_unix) from obs8 where run_id=? and t_unix<=? and cast(f_hz/%d as int) in (%s) group by 1' % (cbh, cbh, ids3), (run, b)).fetchall())
            chcells = c.execute('select cast(f_hz/%d as int), cast((t_unix-?)/? as int), max(excess_db) from obs8 where run_id=? and t_unix between ? and ? and cast(f_hz/%d as int) in (%s) group by 1,2' % (cbh, cbh, ids), (a, dt) + W).fetchall()
            for bn, k, n in c.execute('select cast(f_hz/%d as int), k, count(distinct t_unix) from obs8 where run_id=? and t_unix between ? and ? and cast(f_hz/%d as int) in (%s) group by 1,2' % (cbh, cbh, ids), W).fetchall():
                if n > occ.get(bn, (0, 0))[0]: occ[bn] = (n, k)
        lc = c.execute('select count(*) from (select k from visits where run_id=? and t_unix<=? group by k having count(*)<20)', (run, b)).fetchone()[0]
        h10 = c.execute('select cast((t_unix-?)/10 as int) bn, count(*), sum(excess_db<?), count(distinct case when excess_db<? then k end) from obs8 where run_id=? and t_unix between ? and ? group by bn', (t0, WEAK, WEAK) + W).fetchall()
        flag = [bn * 10 for bn, n, w, s in h10 if (w or 0) >= N_EV and s >= S_EV]
        chans = []
        for x in top:
            bn = int(x[0]); n, k = occ.get(bn, (0, 0)); vis = sv.get(k, 0)
            chans.append({'bin': bn, 'f': x[3] / 1e6, 'lo': bn * cbh / 1e6, 'hi': (bn + 1) * cbh / 1e6, 'n': x[1], 'max': x[2], 'avg': x[5], 'trk': x[4],
                          'occ': min(1.0, n / vis) if vis else 0.0,
                          'new': min(first.get(bn + d, 1e18) for d in (-1, 0, 1)) >= a and a > t0 + 120})
        return {'run': run, 'meta': dict(zip(['started', 'lo', 'hi', 'gain', 'thr', 'mode', 'g', 'maxwait'], meta)), 'nslices': (nk or 0) + 1,
                'elapsed': el, 'end': end, 'win': win, 'age': time.time() - tmax, 'nr': NR, 'f0': f0, 'f1': f1, 'df': df, 'ncols': int(span // df) + 1,
                'cb': cbh / 1000.0, 'visits': {'n': v[0], 'dur': v[1], 'durmax': v[2], 'clipped': v[3] or 0, 'proc': v[4], 'procmax': v[5]},
                'nh': nh, 'active': active, 'cells': cells, 'tv': tv, 'th': th, 'channels': chans, 'chcells': chcells,
                'learning': lc, 'flag': flag, 'event_now': any(f >= end - 30 for f in flag), 'rule': [N_EV, S_EV, WEAK]}
    finally:
        c.close()

def overview(run):
    c = ro()
    try:
        if run is None: run = latest(c)
        lo, hi = c.execute('select lo_hz, hi_hz from runs8 where run_id=?', (run,)).fetchone()
        t0, tmax = c.execute('select min(t_unix), max(t_unix) from visits where run_id=?', (run,)).fetchone()
        if t0 is None: return {'nc': 1, 'nr': 1, 'elapsed': 1, 'lo': lo, 'hi': hi, 'cells': [], 'flag': []}
        NC, NRW = 240, 40; el = max(tmax - t0, 1.0)
        cells = c.execute('select cast((t_unix-?)/? as int), cast((f_hz-?)/? as int), count(*) from obs8 where run_id=? group by 1,2', (t0, el / NC, lo, (hi - lo) / NRW, run)).fetchall()
        h10 = c.execute('select cast((t_unix-?)/10 as int), sum(excess_db<?), count(distinct case when excess_db<? then k end) from obs8 where run_id=? group by 1', (t0, WEAK, WEAK, run)).fetchall()
        return {'nc': NC, 'nr': NRW, 'elapsed': el, 'lo': lo, 'hi': hi, 'cells': cells, 'flag': [b * 10 for b, w, s in h10 if (w or 0) >= N_EV and s >= S_EV]}
    finally:
        c.close()

def export(end, win):
    c = ro()
    try:
        run = latest(c)
        t0, tmax = c.execute('select min(t_unix), max(t_unix) from visits where run_id=?', (run,)).fetchone()
        end = (tmax - t0) if end is None else min(max(end, 0), tmax - t0)
        a, b = t0 + end - win, t0 + end
        rows = c.execute('select track_id, min(t_unix)-?, max(t_unix)-?, count(*), avg(f_hz)/1e6, max(excess_db), max(width_khz) from obs8 where run_id=? and t_unix between ? and ? group by track_id order by 2', (t0, t0, run, a, b)).fetchall()
        return 'track_id,first_s,last_s,hits,f_mhz,max_excess_db,max_width_khz\n' + ''.join('%d,%.2f,%.2f,%d,%.4f,%.1f,%.0f\n' % r for r in rows)
    finally:
        c.close()

HTML = r"""<!doctype html><html><head><meta charset="utf-8"><title>RFSI band monitor</title><meta name="viewport" content="width=device-width,initial-scale=1"><style>
:root{--bg:#0a0e13;--pn:#10161e;--bd:#1b2531;--tx:#cbd6e2;--mu:#6c7d90;--ac:#5eead4;--al:#ff6b4a;--gr:#16202b}
*{box-sizing:border-box}html,body{height:100%;margin:0;background:var(--bg);color:var(--tx);font:13px/1.35 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
.num,.mono{font-family:ui-monospace,"DejaVu Sans Mono",Menlo,monospace;font-variant-numeric:tabular-nums}
#app{height:100%;display:grid;grid-template-rows:auto auto auto minmax(0,1fr) 128px;gap:10px;padding:12px}
#hd{display:flex;gap:14px;align-items:center;flex-wrap:wrap}
#hd .logo{font-weight:700;letter-spacing:.14em;color:#fff}#hd .sub{color:var(--mu)}
.pill{display:inline-flex;align-items:center;gap:6px;border:1px solid var(--bd);border-radius:99px;padding:2px 10px;font-size:11px;letter-spacing:.06em}
.dot{width:8px;height:8px;border-radius:50%;background:var(--mu)}.live .dot{background:var(--ac);box-shadow:0 0 0 0 rgba(94,234,212,.6);animation:pl 1.6s infinite}
@keyframes pl{70%{box-shadow:0 0 0 7px rgba(94,234,212,0)}100%{box-shadow:0 0 0 0 rgba(94,234,212,0)}}
.sp{flex:1}.seg{display:inline-flex;border:1px solid var(--bd);border-radius:8px;overflow:hidden}
.seg span,.btn{padding:3px 10px;cursor:pointer;color:var(--mu);user-select:none}.seg span:hover,.btn:hover{color:#fff}.seg .on{background:var(--gr);color:#fff}
.btn{border:1px solid var(--bd);border-radius:8px;text-decoration:none}.btn.on{color:var(--ac);border-color:var(--ac)}
#alert{min-height:0;color:var(--al);font-weight:600}#alert.dim{color:var(--mu);font-weight:400}
#kpis{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:10px}
.k{background:var(--pn);border:1px solid var(--bd);border-radius:10px;padding:8px 12px}.k small{color:var(--mu);font-size:10.5px;letter-spacing:.08em;text-transform:uppercase}
.k b{display:block;font-size:22px;color:#fff;font-weight:600;margin:1px 0}.k i{font-style:normal;color:var(--mu);font-size:11.5px}
#main{display:grid;grid-template-columns:minmax(0,1fr) 390px;gap:10px;min-height:0}
.p{background:var(--pn);border:1px solid var(--bd);border-radius:10px;min-height:0;display:flex;flex-direction:column;overflow:hidden}
.ph{display:flex;justify-content:space-between;gap:10px;padding:7px 12px 0;color:var(--mu);font-size:11px;letter-spacing:.05em;text-transform:uppercase}.ph b{color:var(--tx);font-weight:600}
.ph .h{text-transform:none;letter-spacing:0;color:var(--ac)}
.cw{position:relative;flex:1;min-height:0}.cw canvas{position:absolute;inset:0;width:100%;height:100%}
#plots{display:grid;grid-template-rows:32% minmax(0,1fr);min-height:0}#plots .cw{cursor:crosshair}
#xh{position:absolute;top:0;bottom:0;width:1px;background:rgba(255,255,255,.28);display:none;pointer-events:none;z-index:3}
#rb{position:absolute;top:0;bottom:0;background:rgba(94,234,212,.12);border:1px solid var(--ac);display:none;pointer-events:none;z-index:3}
#side{display:grid;grid-template-rows:minmax(0,1fr) 36%;gap:10px;min-height:0}
#list{flex:1;overflow:auto;padding:4px 8px 8px}
.ch{display:grid;grid-template-columns:96px 1fr 96px;gap:8px;align-items:center;padding:5px 6px;border-radius:8px;cursor:pointer;border:1px solid transparent}
.ch:hover{background:var(--gr)}.ch.sel{background:var(--gr);border-color:var(--ac)}
.ch .f{font-weight:600;color:#fff}.ch .nw{color:var(--al);font-size:10px;margin-left:4px}
.ch .bar{height:6px;background:#0b1118;border-radius:3px;overflow:hidden}.ch .bar i{display:block;height:100%;background:linear-gradient(90deg,#14b8a6,#fcd34d)}
.ch .m{color:var(--mu);font-size:11px;display:flex;justify-content:space-between;margin-top:2px}.ch canvas{width:96px;height:22px;display:block}
#selbar{display:none;align-items:center;gap:10px;padding:6px 12px;border-top:1px solid var(--bd);color:var(--tx)}
#selbar .sp{flex:1}
#ovp{min-height:0}
#bp{display:none;position:fixed;right:12px;top:54px;width:370px;z-index:20;background:var(--pn);border:1px solid var(--bd);border-radius:12px;padding:12px 14px;box-shadow:0 12px 40px rgba(0,0,0,.6)}
#bp h3{margin:0 0 8px;font-size:11px;letter-spacing:.08em;color:var(--mu);text-transform:uppercase;font-weight:600}
#bp .row{display:flex;gap:8px;margin-bottom:8px;align-items:center}#bp label{color:var(--mu);font-size:11px;display:block}
#bp input,#bp select{width:100%;background:#0b1118;border:1px solid var(--bd);border-radius:7px;color:var(--tx);padding:5px 7px;font:inherit}
#bp .btn{flex:1;text-align:center}#bp .go{color:#06201c;background:var(--ac);border-color:var(--ac);font-weight:600}#bp .go:hover{color:#000}
#bp .est{color:var(--tx);margin:2px 0 8px;font-size:12px}#bst{color:var(--mu);font-size:12px;min-height:16px;white-space:pre-wrap}#bst.er{color:var(--al)}
@media(max-width:1100px){#main{grid-template-columns:1fr}#side{grid-template-rows:auto}#kpis{grid-template-columns:repeat(2,1fr)}#app{height:auto}}
</style></head><body><div id="app">
<div id="hd"><span class="logo">RFSI</span><span class="sub">receive-only band monitor</span><span id="st" class="pill"><i class="dot"></i><span id="stt">-</span></span><span id="info" class="sub mono"></span><span class="sp"></span>
<span class="seg" id="wseg"><span data-w="60">1 min</span><span data-w="300" class="on">5 min</span><span data-w="900">15 min</span></span>
<span class="btn on" id="fol">FOLLOW</span><span class="btn" id="full" style="display:none">FULL BAND</span><span class="btn" id="bandb">BAND</span><a class="btn" id="csv" href="/export.csv">CSV</a></div>
<div id="alert"></div>
<div id="kpis"></div>
<div id="main"><div class="p" id="plots"><div class="p" style="border:0;border-radius:0"><div class="ph"><span><b>Spectrum of detections</b> dB over each slice's own baseline</span><span class="h" id="hov">drag to zoom / double-click to reset</span></div><div class="cw"><canvas id="spec"></canvas></div></div>
<div class="p" style="border:0;border-radius:0;border-top:1px solid var(--bd)"><div class="ph"><span><b>Hit waterfall</b> detections over time (newest on top), not raw power</span><span id="wfr"></span></div><div class="cw"><canvas id="wf"></canvas></div></div><div id="xh"></div><div id="rb"></div></div>
<div id="side"><div class="p"><div class="ph"><span><b>Busiest channels</b></span><span class="h">bar = share of visits that heard it</span></div><div id="list"></div>
<div id="selbar"><span id="seltx" class="mono"></span><span class="sp"></span><span class="btn" id="bz">ZOOM</span><span class="btn" id="bc">COPY MHz</span><span class="btn" id="bx">&times;</span></div></div>
<div class="p"><div class="ph"><span><b>Scheduler</b> visits per slice</span><span class="h">dim = visit, bright = hit</span></div><div class="cw"><canvas id="tape"></canvas></div></div></div></div>
<div class="p" id="ovp"><div class="ph"><span><b>Run history</b> every hit stored in the database, frequency up, time right</span><span class="h">click or drag to jump</span></div><div class="cw"><canvas id="ov"></canvas></div></div>
</div><div id="bp"><h3>Band selector (restarts the scanner)</h3>
<div class="row"><span class="btn" data-p="air">AIRBAND</span><span class="btn" data-p="fm">FM</span><span class="btn" data-p="wide">AIR+ 118-146</span></div>
<div class="row"><div><label>start MHz</label><input id="blo" type="number" step="0.1"></div><div><label>end MHz</label><input id="bhi" type="number" step="0.1"></div></div>
<div class="row"><div><label>gain dB</label><select id="bg"></select></div><div><label>run for (min)</label><input id="bm" type="number" min="1" max="720" value="120"></div></div>
<div class="est" id="best"></div>
<div class="row"><span class="btn go" id="bgo">APPLY &amp; RESTART</span><span class="btn" id="bstop">STOP SCAN</span></div><div id="bst"></div></div><script>
const $=id=>document.getElementById(id),Q=new URLSearchParams(location.search);
let live=true,win=300,zoom=null,sel=null,last=null,ov=null,WFG=null,drag=null,lastRun=null;
const TOKEN='__TOKEN__';
const C={ac:'#5eead4',al:'#ff6b4a',mu:'#6c7d90',gr:'#16202b',tx:'#cbd6e2'};
const ST=[[8,6,24],[44,12,92],[105,22,110],[160,40,96],[212,70,62],[245,125,21],[250,193,39],[252,255,164]];
const LUT=[...Array(256)].map((_,i)=>{const x=i/255*(ST.length-1),k=Math.min(ST.length-2,Math.floor(x)),f=x-k,a=ST[k],b=ST[k+1];return 'rgb('+[0,1,2].map(j=>a[j]+(b[j]-a[j])*f|0)+')'});
const cm=t=>LUT[Math.round(Math.min(1,Math.max(0,t))*255)],ex2t=e=>(e-3)/42;
const fmt=t=>{t=Math.max(0,Math.floor(t));return Math.floor(t/60)+':'+String(t%60).padStart(2,'0')};
const esc=s=>String(s).replace(/[&<>]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;'}[c]));
const L=54,R=14;
function cv(id){const c=$(id),r=c.getBoundingClientRect(),d=window.devicePixelRatio||1;c.width=r.width*d;c.height=r.height*d;const g=c.getContext('2d');g.setTransform(d,0,0,d,0,0);g.clearRect(0,0,r.width,r.height);g.font='11px ui-monospace,"DejaVu Sans Mono",monospace';g.lineWidth=1;g.setLineDash([]);return[g,r.width,r.height]}
const ln=(g,a,b,c,d)=>{g.beginPath();g.moveTo(a,b);g.lineTo(c,d);g.stroke()},tx=(g,s,x,y,c,al)=>{g.fillStyle=c||C.mu;g.textAlign=al||'left';g.fillText(s,x,y)};
function ticks(lo,hi){const span=hi-lo,st=[.1,.2,.5,1,2,5,10].find(s=>span/s<=11)||10,o=[];for(let f=Math.ceil(lo/st)*st;f<=hi+1e-9;f+=st)o.push(+f.toFixed(3));return o}
function drawSpec(d){const[g,W,H]=cv('spec'),T=8,B=18,pw=W-L-R,ph=H-T-B,v0=d.f0/1e6,v1=d.f1/1e6,nc=d.ncols,cw=pw/nc,xf=f=>L+(f-v0)/(v1-v0)*pw;
 g.strokeStyle=C.gr;for(let i=0;i<=5;i++){const y=Math.round(T+ph*i/5)+.5;ln(g,L,y,L+pw,y);tx(g,String(50-10*i),L-8,y+4,C.mu,'right')}
 for(const f of ticks(v0,v1)){const x=Math.round(xf(f))+.5;ln(g,x,T,x,T+ph);tx(g,f%1?f.toFixed(1):String(f),x,H-4,C.mu,'center')}
 if(sel){g.fillStyle='rgba(255,255,255,.07)';g.fillRect(xf(sel.lo),T,xf(sel.hi)-xf(sel.lo),ph)}
 const pk=new Float32Array(nc+1),lv=new Float32Array(nc+1),r0=d.nr*.9;
 for(const e of d.cells){const c=e[1];if(c<0||c>nc)continue;if(e[2]>pk[c])pk[c]=e[2];if(e[0]>=r0&&e[2]>lv[c])lv[c]=e[2]}
 const area=(a,fill,stroke)=>{g.beginPath();g.moveTo(L,T+ph);for(let c=0;c<=nc;c++)g.lineTo(L+(c+.5)*cw,T+ph*(1-Math.min(a[c],50)/50));g.lineTo(L+pw,T+ph);g.closePath();g.fillStyle=fill;g.fill();g.strokeStyle=stroke;g.stroke()};
 area(pk,'rgba(94,234,212,.12)','rgba(94,234,212,.45)');area(lv,'rgba(252,211,77,.35)','#fcd34d');
 const y3=T+ph*(1-d.meta.thr/50);g.strokeStyle=C.al;g.setLineDash([5,4]);ln(g,L,y3,L+pw,y3);g.setLineDash([]);tx(g,'threshold '+d.meta.thr+' dB',L+pw-4,y3-4,C.al,'right');
 let lx=-99;for(const c of d.channels.slice(0,6).sort((a,b)=>a.f-b.f)){if(c.f<v0||c.f>v1)continue;const x=xf(c.f),y=T+ph*(1-Math.min(c.max,50)/50);if(x-lx<46)continue;lx=x;tx(g,c.f.toFixed(3),x,Math.max(T+9,y-5),'#fff','center')}
 g.strokeStyle=C.gr;g.strokeRect(L+.5,T+.5,pw,ph)}
function drawWf(d){const[g,W,H]=cv('wf'),T=6,B=18,pw=W-L-R,ph=H-T-B,v0=d.f0/1e6,v1=d.f1/1e6,nc=d.ncols,nr=d.nr,cw=pw/nc,rh=ph/nr,map=new Map(),xf=f=>L+(f-v0)/(v1-v0)*pw;
 g.fillStyle=cm(0);g.fillRect(L,T,pw,ph);
 for(const e of d.cells){const r=Math.min(e[0],nr-1),c=e[1];if(c<0||c>=nc||r<0)continue;map.set(r*65536+c,e[2]);g.fillStyle=cm(ex2t(e[2]));g.fillRect(L+c*cw-.4,T+(nr-1-r)*rh,Math.max(2,cw+.6),Math.ceil(rh)+.5)}
 g.strokeStyle='rgba(255,255,255,.07)';for(const f of ticks(v0,v1)){const x=Math.round(xf(f))+.5;ln(g,x,T,x,T+ph);tx(g,f%1?f.toFixed(1):String(f),x,H-4,C.mu,'center')}
 for(let i=0;i<=4;i++)tx(g,fmt(d.end-d.win*i/4),L-8,T+ph*i/4+(i?4:11),C.mu,'right');
 if(sel){g.fillStyle='rgba(255,255,255,.08)';g.fillRect(xf(sel.lo),T,xf(sel.hi)-xf(sel.lo),ph);g.strokeStyle='rgba(255,255,255,.5)';ln(g,xf(sel.lo),T,xf(sel.lo),T+ph);ln(g,xf(sel.hi),T,xf(sel.hi),T+ph)}
 g.strokeStyle=C.al;g.lineWidth=2;for(const f of d.flag){const y1=T+ph*(d.end-f-10)/d.win,y2=T+ph*(d.end-f)/d.win;if(y2<T||y1>T+ph)continue;ln(g,L+pw+5,Math.max(T,y1),L+pw+5,Math.min(T+ph,y2))}g.lineWidth=1;
 WFG={T,ph,pw,v0,v1,nc,nr,end:d.end,win:d.win,map}}
function drawTape(d){const[g,W,H]=cv('tape'),Lt=44,Rt=44,T=6,B=6,pw=W-Lt-Rt,ph=H-T-B,n=d.nslices,nr=d.nr,cw=pw/nr,rh=ph/n,lo=d.meta.lo/1e6;let vm=1,tot=0;const sv=new Array(n).fill(0);
 for(const e of d.tv){if(e[2]>vm)vm=e[2];sv[e[0]]=(sv[e[0]]||0)+e[2];tot+=e[2]}
 for(let k=0;k<n;k++){const y=T+k*rh+rh/2;tx(g,(lo+.9+1.6*k).toFixed(1),Lt-6,y+4,C.mu,'right');tx(g,tot?Math.round(100*sv[k]/tot)+'%':'',W-4,y+4,sv[k]/tot>.12?C.ac:C.mu,'right')}
 for(const e of d.tv){const r=Math.min(e[1],nr-1);g.fillStyle='rgba(94,234,212,'+(.18+.5*e[2]/vm)+')';g.fillRect(Lt+r*cw,T+e[0]*rh+rh*.32,Math.max(1,cw-.3),rh*.36)}
 for(const e of d.th){const r=Math.min(e[1],nr-1);g.fillStyle='#fcd34d';g.fillRect(Lt+r*cw,T+e[0]*rh+rh*.1,Math.max(1,cw-.3),rh*.8)}}
function drawOv(){if(!ov||!last)return;const[g,W,H]=cv('ov'),T=6,B=14,pw=W-L-R,ph=H-T-B,nc=ov.nc,nr=ov.nr,cw=pw/nc,rh=ph/nr;let m=1;for(const e of ov.cells)if(e[2]>m)m=e[2];
 g.fillStyle=cm(0);g.fillRect(L,T,pw,ph);
 for(const e of ov.cells){if(e[0]>=nc||e[1]>=nr||e[1]<0)continue;g.fillStyle=cm(Math.sqrt(e[2]/m)*.95);g.fillRect(L+e[0]*cw,T+(nr-1-e[1])*rh,cw+.5,rh+.5)}
 g.fillStyle=C.al;for(const f of ov.flag)g.fillRect(L+pw*f/ov.elapsed,T,Math.max(2,pw*10/ov.elapsed),3);
 const x0=L+pw*Math.max(0,last.end-last.win)/ov.elapsed,x1=L+pw*last.end/ov.elapsed;g.strokeStyle=C.ac;g.lineWidth=1.5;g.strokeRect(x0,T,Math.max(2,x1-x0),ph);g.fillStyle='rgba(94,234,212,.1)';g.fillRect(x0,T,Math.max(2,x1-x0),ph);g.lineWidth=1;
 tx(g,(ov.hi/1e6).toFixed(0),L-8,T+8,C.mu,'right');tx(g,(ov.lo/1e6).toFixed(0),L-8,T+ph,C.mu,'right');
 const st=ov.elapsed>1800?600:ov.elapsed>600?120:60;for(let t=0;t<=ov.elapsed;t+=st)tx(g,fmt(t),L+pw*t/ov.elapsed,H-2,C.mu,'center');
 g.strokeStyle=C.gr;g.strokeRect(L+.5,T+.5,pw,ph)}
function renderList(d){const el=$('list');el.innerHTML=d.channels.map(c=>'<div class="ch'+(sel&&sel.bin===c.bin?' sel':'')+'" data-b="'+c.bin+'"><div class="f mono">'+c.f.toFixed(3)+(c.new?'<span class="nw">NEW</span>':'')+'</div><div><div class="bar"><i style="width:'+Math.max(2,c.occ*100)+'%"></i></div><div class="m"><span>'+(c.occ*100).toFixed(0)+'% on air</span><span>'+c.n+' hits &middot; '+c.max.toFixed(0)+' dB</span></div></div><canvas data-b="'+c.bin+'"></canvas></div>').join('')||'<div style="color:#6c7d90;padding:10px">no detections in this window</div>';
 const by={};d.chcells.forEach(e=>(by[e[0]]=by[e[0]]||[]).push(e));
 el.querySelectorAll('canvas').forEach(cn=>{const r=cn.getBoundingClientRect(),dp=window.devicePixelRatio||1;cn.width=r.width*dp;cn.height=r.height*dp;const g=cn.getContext('2d');g.scale(dp,dp);const cw=r.width/d.nr;g.fillStyle='#0b1118';g.fillRect(0,0,r.width,r.height);for(const e of by[cn.dataset.b]||[]){g.fillStyle=cm(ex2t(e[2]));g.fillRect(Math.min(e[1],d.nr-1)*cw,2,Math.max(1,cw),r.height-4)}});
 el.querySelectorAll('.ch').forEach(r=>r.addEventListener('click',()=>{const c=d.channels.find(x=>x.bin==r.dataset.b);sel=sel&&sel.bin===c.bin?null:c;renderSel();renderList(last);drawSpec(last);drawWf(last)}))}
function renderSel(){const b=$('selbar');if(!sel){b.style.display='none';return}b.style.display='flex';$('seltx').textContent=sel.f.toFixed(3)+' MHz  '+(sel.occ*100).toFixed(0)+'% on air  '+sel.trk+' tracks  avg '+sel.avg.toFixed(0)+' dB  max '+sel.max.toFixed(0)+' dB'}
function render(d){if(d.empty){$('info').textContent=d.scanner&&d.scanner.running?'scanner starting, first data in a few seconds...':(d.nodb?'no database yet - click BAND, pick a band, press APPLY & RESTART':(d.error||'no data yet'));return}
 if(lastRun!==d.run){if(lastRun!==null){zoom=null;sel=null;renderSel()}lastRun=d.run}
 const m=d.meta,lo=m.lo/1e6,hi=m.hi/1e6,fresh=d.age>-5&&d.age<15,v=d.visits,top=d.channels[0];
 const stt=!live?'REPLAY':fresh?'LIVE':'FINISHED';$('stt').textContent=stt;$('st').className='pill'+(live&&fresh?' live':'');
 $('info').textContent='run '+d.run+' | '+lo+'-'+hi+' MHz | gain '+m.gain+' dB | THR '+m.thr+' dB | '+m.mode+' g='+m.g+' | t '+fmt(d.end)+' / '+fmt(d.elapsed);
 const age=d.age<3600?d.age.toFixed(0)+' s':(d.age/3600).toFixed(1)+' h';
 const K=(a,b,c)=>'<div class="k"><small>'+a+'</small><b class="num">'+b+'</b><i>'+c+'</i></div>';
 $('kpis').innerHTML=K('Band covered',(hi-lo).toFixed(1)+' MHz','one receiver window is 2.4 MHz: '+((hi-lo)/2.4).toFixed(1)+'x wider, '+d.nslices+' slices')+K('Memory',fmt(d.elapsed),'every detection kept and replayable')+K('Active channels',d.active,'with 3+ hits in the window')+
  K('Busiest',top?top.f.toFixed(3):'-',top?(top.occ*100).toFixed(0)+'% on air, '+top.n+' hits':'no hits')+K('Receiver link',v.dur?v.dur.toFixed(0)+' ms/visit':'-','clipped '+v.clipped+' | proc '+(v.proc||0).toFixed(1)+' ms | last visit '+age+' ago');
 const al=[];if(d.event_now)al.push('BROADBAND EVENT: many weak hits from several slices in the last 30 s');if(v.clipped>0)al.push('CLIPPING: '+v.clipped+' clipped visits, lower the gain');
 if((v.dur||0)>200||(v.durmax||0)>400)al.push('TIMING: visit mean '+(v.dur||0).toFixed(0)+' ms, max '+(v.durmax||0).toFixed(0)+' ms (normal about 173)');if((v.procmax||0)>100)al.push('SLOW PROCESSING: max '+v.procmax.toFixed(0)+' ms');
 $('alert').className=al.length?'':'dim';$('alert').textContent=al.length?al.join('   |   '):(d.learning>0?'learning baselines: '+d.learning+' of '+d.nslices+' slices have fewer than 20 visits, no detection there yet':'');
 $('csv').href='/export.csv?win='+d.win+(live?'':'&end='+d.end.toFixed(1));$('full').style.display=zoom?'':'none';
 if(sel){const c=d.channels.find(x=>x.bin===sel.bin);if(c){sel=c;renderSel()}}
 drawSpec(d);drawWf(d);drawTape(d);renderList(d);drawOv()}
async function poll(){const p=new URLSearchParams({win:win});if(Q.get('cb'))p.set('cb',Q.get('cb'));if(!live&&Number.isFinite(endv))p.set('end',endv);if(zoom){p.set('f0',zoom[0]*1e6);p.set('f1',zoom[1]*1e6)}
 try{last=await(await fetch('/api?'+p)).json();if(last.error&&!last.meta&&!last.empty)$('info').textContent=last.error;else render(last)}catch(e){$('info').textContent='no connection to server'}}
async function pollOv(){try{ov=await(await fetch('/overview')).json();drawOv()}catch(e){}}
let endv=0;const setEnd=t=>{endv=Math.max(0,Math.min(last?last.elapsed:t,t));live=false;$('fol').className='btn';poll()};
function fAt(cx){const r=$('wf').getBoundingClientRect(),x=cx-r.left;if(!last)return null;const pw=r.width-L-R;if(x<L||x>L+pw)return null;return{x,f:last.f0/1e6+(x-L)/pw*(last.f1-last.f0)/1e6}}
function hover(e,id){const p=fAt(e.clientX);if(!p){$('hov').textContent='drag to zoom / double-click to reset';$('xh').style.display='none';return}
 let s=p.f.toFixed(3)+' MHz';if(id==='wf'&&WFG){const r=$('wf').getBoundingClientRect(),y=e.clientY-r.top,G=WFG;if(y>=G.T&&y<=G.T+G.ph){const c=Math.floor((p.x-L)/G.pw*G.nc),rr=G.nr-1-Math.floor((y-G.T)/G.ph*G.nr);let ex=null;for(let k=-1;k<=1;k++){const v=G.map.get(rr*65536+c+k);if(v!==undefined&&(ex===null||v>ex))ex=v}s+='  '+fmt(G.end-(y-G.T)/G.ph*G.win)+(ex===null?'':'  '+ex.toFixed(0)+' dB')+'  click = copy'}}
 $('hov').textContent=s;const pr=$('plots').getBoundingClientRect();$('xh').style.left=(e.clientX-pr.left)+'px';$('xh').style.display='block'}
['spec','wf'].forEach(id=>{const c=$(id);c.addEventListener('mousemove',e=>{hover(e,id);if(drag){const pr=$('plots').getBoundingClientRect(),a=Math.min(drag.cx,e.clientX),b=Math.max(drag.cx,e.clientX);const rb=$('rb');rb.style.display=b-a>6?'block':'none';rb.style.left=(a-pr.left)+'px';rb.style.width=(b-a)+'px'}});
 c.addEventListener('mouseleave',()=>{$('xh').style.display='none';$('hov').textContent='drag to zoom / double-click to reset'});
 c.addEventListener('mousedown',e=>{drag={cx:e.clientX,id}});c.addEventListener('dblclick',()=>{zoom=null;poll()})});
window.addEventListener('mouseup',e=>{if(!drag)return;const d0=drag;drag=null;$('rb').style.display='none';const a=fAt(d0.cx),b=fAt(e.clientX);
 if(Math.abs(e.clientX-d0.cx)>10&&a&&b){const f0=Math.min(a.f,b.f),f1=Math.max(a.f,b.f);if(f1-f0>=.1){zoom=[f0,f1];poll()}}
 else if(d0.id==='wf'&&a){const f=a.f.toFixed(3);if(navigator.clipboard)navigator.clipboard.writeText(f).then(()=>{$('hov').textContent='copied '+f+' MHz'},()=>{$('hov').textContent=f+' MHz (copy blocked)'})}});
document.querySelectorAll('#wseg span').forEach(e=>e.addEventListener('click',()=>{win=+e.dataset.w;document.querySelectorAll('#wseg span').forEach(o=>o.className=o===e?'on':'');poll()}));
$('fol').addEventListener('click',()=>{live=!live;$('fol').className='btn'+(live?' on':'');if(!live&&last&&Number.isFinite(last.end))endv=last.end;if(!Number.isFinite(endv))endv=0;poll()});
$('full').addEventListener('click',()=>{zoom=null;poll()});$('bx').addEventListener('click',()=>{sel=null;renderSel();if(last)render(last)});
$('bc').addEventListener('click',()=>{if(sel&&navigator.clipboard)navigator.clipboard.writeText(sel.f.toFixed(3))});
$('bz').addEventListener('click',()=>{if(sel){zoom=[sel.lo-.15,sel.hi+.15];poll()}});
function ovAt(e){const r=$('ov').getBoundingClientRect(),pw=r.width-L-R;return ov?(e.clientX-r.left-L)/pw*ov.elapsed:0}
let od=false;$('ov').addEventListener('mousedown',e=>{od=true;setEnd(ovAt(e)+(last?last.win/2:0))});window.addEventListener('mousemove',e=>{if(od)setEnd(ovAt(e)+(last?last.win/2:0))});window.addEventListener('mouseup',()=>{od=false});
document.addEventListener('keydown',e=>{if(!last||/INPUT|SELECT/.test(e.target.tagName))return;if(e.key==='Escape'){sel=null;zoom=null;renderSel();poll();return}if(e.key!=='ArrowLeft'&&e.key!=='ArrowRight')return;const s=(e.shiftKey?60:10)*(e.key==='ArrowLeft'?-1:1);setEnd(last.end+s)});
const GAINS=[0,0.9,1.4,2.7,3.7,7.7,8.7,12.5,14.4,15.7,16.6,19.7,20.7,22.9,25.4,28.0,29.7,32.8,33.8,36.4,37.2,38.6,40.2,42.1,43.4,43.9,44.5,48.0,49.6],PRE={air:[118,137,40.2],fm:[87.5,108,14.4],wide:[118,146,40.2]};
$('bg').innerHTML=GAINS.map(g=>'<option>'+g.toFixed(1)+'</option>').join('');
function est(){const lo=+$('blo').value,hi=+$('bhi').value,sp=hi-lo;if(!(sp>=2)){$('best').textContent='span must be at least 2 MHz';return}const n=Math.ceil((sp-1.8)/1.6)+1,t=n*.173;
 $('best').textContent=sp.toFixed(1)+' MHz in '+n+' slices, one sweep about '+t.toFixed(1)+' s'+(t>5?'  (longer than the 5 s MAXWAIT cap: idle slices wait longer)':'')+'. About 40 s of baseline learning after the restart.'}
function fill(lo,hi,g){$('blo').value=lo;$('bhi').value=hi;$('bg').value=g.toFixed(1);est()}
function openBp(){const b=$('bp');if(b.style.display==='block'){b.style.display='none';return}b.style.display='block';const m=last&&last.meta;if(m)fill(m.lo/1e6,m.hi/1e6,m.gain);else fill(...PRE.air)}
$('bandb').addEventListener('click',openBp);document.querySelectorAll('#bp [data-p]').forEach(e=>e.addEventListener('click',()=>fill(...PRE[e.dataset.p])));
['blo','bhi'].forEach(i=>$(i).addEventListener('input',est));
async function post(path,body){const r=await fetch(path,{method:'POST',headers:{'Content-Type':'application/json','X-Token':TOKEN},body:JSON.stringify(body||{})});return r.json()}
function bmsg(t,er){$('bst').textContent=t;$('bst').className=er?'er':''}
$('bgo').addEventListener('click',async()=>{bmsg('restarting scanner, about 5 s...');$('bgo').style.opacity=.5;
 try{const j=await post('/scan',{lo:+$('blo').value,hi:+$('bhi').value,gain:+$('bg').value,minutes:+$('bm').value});
  if(j.ok){bmsg('');$('bp').style.display='none';live=true;$('fol').className='btn on';zoom=null;sel=null;renderSel();poll();pollOv()}else bmsg((j.error||'failed')+(j.log?'\n'+j.log.join('\n'):''),true)}
 catch(e){bmsg('request failed: '+e,true)}$('bgo').style.opacity=1});
$('bstop').addEventListener('click',async()=>{bmsg('stopping...');try{const j=await post('/stop');bmsg(j.ok?'scanner stopped':(j.error||'failed'),!j.ok)}catch(e){bmsg('request failed',true)}});
window.addEventListener('resize',()=>{if(last)render(last)});setInterval(poll,2000);setInterval(pollOv,8000);poll();pollOv();
</script></body></html>"""

def num(q, k, typ=float):
    try:
        v = typ(q[k][0]) if k in q else None
    except (ValueError, TypeError, IndexError):
        return None
    return None if (v is not None and typ is float and v != v) else v

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        u = urlparse(self.path); q = parse_qs(u.query); disp = None
        if u.path == '/api':
            try:
                if not os.path.exists(DB): d = {'empty': True, 'nodb': True}
                else:
                    d = state(num(q, 'run', int), num(q, 'end'), num(q, 'win') or 300.0, num(q, 'cb'), num(q, 'f0'), num(q, 'f1'))
                    CACHE['last'] = d
            except sqlite3.Error as e:
                if 'no such table' in str(e) or 'unable to open' in str(e) or 'not a database' in str(e): d = {'empty': True, 'nodb': True}
                else: d = dict(CACHE.get('last') or {'empty': True}); d['stale'] = True; d['error'] = str(e)
            except Exception as e:
                d = {'empty': True, 'error': 'bad request: %s' % e}
            d['scanner'] = scanner_info()
            body, ctype = json.dumps(d).encode(), 'application/json'
        elif u.path == '/scanlog':
            body, ctype = json.dumps({'log': log_tail(), 'scanner': scanner_info()}).encode(), 'application/json'
        elif u.path == '/overview':
            try: d = overview(None); CACHE['ov'] = d
            except Exception as e: d = CACHE.get('ov') or {'nc': 1, 'nr': 1, 'elapsed': 1, 'lo': 0, 'hi': 1, 'cells': [], 'flag': []}
            body, ctype = json.dumps(d).encode(), 'application/json'
        elif u.path == '/export.csv':
            try: body = export(num(q, 'end'), num(q, 'win') or 300.0).encode()
            except Exception as e: body = ('error: %s' % e).encode()
            ctype, disp = 'text/csv', 'attachment; filename="rfsi_window.csv"'
        else:
            body, ctype = HTML.replace('__TOKEN__', TOKEN).encode(), 'text/html; charset=utf-8'
        self.send_response(200); self.send_header('Content-Type', ctype); self.send_header('Content-Length', str(len(body)))
        if disp: self.send_header('Content-Disposition', disp)
        self.end_headers(); self.wfile.write(body)

def do_POST(self):
    out, code = {'ok': False, 'error': 'forbidden'}, 403
    try:
        host_ok = self.headers.get('Host', '') in ('127.0.0.1:%d' % PORT, 'localhost:%d' % PORT)
        tok_ok = hmac.compare_digest(self.headers.get('X-Token', ''), TOKEN)
        n = int(self.headers.get('Content-Length', '0'))
        if host_ok and tok_ok and 0 < n <= 2000 and self.headers.get('Content-Type', '').startswith('application/json'):
            j = json.loads(self.rfile.read(n))
            if self.path == '/scan':
                try: lo, hi, g, m = check_scan(j)
                except (ValueError, KeyError, TypeError) as e: out, code = {'ok': False, 'error': str(e)}, 400
                else: out = start_scanner(lo * 1e6, hi * 1e6, g, m); code = 200
            elif self.path == '/stop':
                with LOCK: stop_scanner()
                SC['t'] = 0.0; out, code = {'ok': True}, 200
            else: out, code = {'ok': False, 'error': 'unknown'}, 404
    except Exception as e:
        out, code = {'ok': False, 'error': str(e)}, 500
    body = json.dumps(out).encode()
    self.send_response(code); self.send_header('Content-Type', 'application/json'); self.send_header('Content-Length', str(len(body))); self.end_headers(); self.wfile.write(body)
H.do_POST = do_POST

if __name__ == '__main__':
    print('GUI for %s at http://127.0.0.1:%d  (Ctrl-C to stop)' % (DB, PORT))
    signal.signal(signal.SIGTERM, shutdown)
    try: ThreadingHTTPServer(('127.0.0.1', PORT), H).serve_forever()
    except KeyboardInterrupt: pass
    finally:
        if SC['proc'] is not None and SC['proc'].poll() is None: stop_scanner()
