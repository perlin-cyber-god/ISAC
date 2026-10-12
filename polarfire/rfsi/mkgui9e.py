s = open('gui9d.py').read()
def rep(o, n, cnt=1):
    global s
    assert s.count(o) == cnt, (o[:70], s.count(o)); s = s.replace(o, n)
# ---- server
rep("def state(run, end, win):", "def state(run, end, win, cb=None):")
rep("        df = max(25000.0, (hi - lo) / 800.0); dt = win / NR",
    "        cbh = (cb * 1000.0) if cb else (200000.0 if (lo >= 86e6 and hi <= 109e6) else 25000.0)   # channel group width: FM broadcast 200 kHz, else 25 kHz\n        df = max(25000.0, (hi - lo) / 800.0); dt = win / NR")
rep("avg(proc_ms) from visits where run_id=? and t_unix between ? and ?', W).fetchone()", "avg(proc_ms), max(proc_ms) from visits where run_id=? and t_unix between ? and ?', W).fetchone()")
rep("'proc': v[4]}", "'proc': v[4], 'procmax': v[5]}")
rep("top = c.execute('select cast(f_hz/25000 as int), count(*), max(excess_db), avg(f_hz), count(distinct track_id) from obs8 where run_id=? and t_unix between ? and ? group by 1 order by 2 desc limit 10', W).fetchall()",
    "top = c.execute('select cast(f_hz/%d as int), count(*), max(excess_db), avg(f_hz), count(distinct track_id) from obs8 where run_id=? and t_unix between ? and ? group by 1 order by 2 desc limit 10' % cbh, W).fetchall()")
rep("first = dict(c.execute('select cast(f_hz/25000 as int), min(t_unix) from obs8 where run_id=? and t_unix<=? and cast(f_hz/25000 as int) in (%s) group by 1' % ids3, (run, b)).fetchall())",
    "first = dict(c.execute('select cast(f_hz/%d as int), min(t_unix) from obs8 where run_id=? and t_unix<=? and cast(f_hz/%d as int) in (%s) group by 1' % (cbh, cbh, ids3), (run, b)).fetchall())")
rep("chcells = c.execute('select cast(f_hz/25000 as int), cast((t_unix-?)/? as int), max(excess_db) from obs8 where run_id=? and t_unix between ? and ? and cast(f_hz/25000 as int) in (%s) group by 1,2' % ids, (a, dt) + W).fetchall()",
    "chcells = c.execute('select cast(f_hz/%d as int), cast((t_unix-?)/? as int), max(excess_db) from obs8 where run_id=? and t_unix between ? and ? and cast(f_hz/%d as int) in (%s) group by 1,2' % (cbh, cbh, ids), (a, dt) + W).fetchall()")
rep("        h10 = c.execute(", "        lc = c.execute('select count(*) from (select k from visits where run_id=? and t_unix<=? group by k having count(*)<20)', (run, b)).fetchone()[0]\n        h10 = c.execute(")
rep("'tpm': tpm, 'flag': flag,", "'tpm': tpm, 'learning': lc, 'cb': cbh / 1000.0, 'flag': flag,")
rep("class H(BaseHTTPRequestHandler):", '''def export(end, win):
    c = sqlite3.connect('file:%s?mode=ro' % DB, uri=True, timeout=2)
    try:
        run = c.execute('select max(run_id) from runs8').fetchone()[0]
        t0, tmax = c.execute('select min(t_unix), max(t_unix) from visits where run_id=?', (run,)).fetchone()
        end = (tmax - t0) if end is None else min(max(end, 0), tmax - t0)
        a, b = t0 + end - win, t0 + end
        rows = c.execute('select track_id, min(t_unix)-?, max(t_unix)-?, count(*), avg(f_hz)/1e6, max(excess_db), max(width_khz) from obs8 where run_id=? and t_unix between ? and ? group by track_id order by 2', (t0, t0, run, a, b)).fetchall()
        return 'track_id,first_s,last_s,hits,f_mhz,max_excess_db,max_width_khz\\n' + ''.join('%d,%.2f,%.2f,%d,%.4f,%.1f,%.0f\\n' % r for r in rows)
    finally:
        c.close()

class H(BaseHTTPRequestHandler):''')
rep("            win = float(q.get('win', ['300'])[0])\n            try:\n                d = state(run, end, win); CACHE['last'] = d",
    "            win = float(q.get('win', ['300'])[0]); cb = float(q['cb'][0]) if 'cb' in q else None\n            try:\n                d = state(run, end, win, cb); CACHE['last'] = d")
rep("        else:\n            body, ctype = HTML.encode(), 'text/html; charset=utf-8'\n        self.send_response(200); self.send_header('Content-Type', ctype);",
    "        elif u.path == '/export.csv':\n            q = parse_qs(u.query)\n            try: body = export(float(q['end'][0]) if 'end' in q else None, float(q.get('win', ['300'])[0])).encode()\n            except Exception as e: body = ('error: %s' % e).encode()\n            ctype = 'text/csv'\n        else:\n            body, ctype = HTML.encode(), 'text/html; charset=utf-8'\n        self.send_response(200); self.send_header('Content-Type', ctype);\n        if u.path == '/export.csv': self.send_header('Content-Disposition', 'attachment; filename=\"rfsi_window.csv\"')\n       ")
# ---- page
rep('<span id="fol" class="on">FOLLOW</span>', '<span id="fol" class="on">FOLLOW</span><span><a id="csv" href="/export.csv" style="color:inherit;text-decoration:none">CSV</a></span>')
rep("async function poll(){const p=new URLSearchParams({win:win});if(!live)p.set('end',$('sl').value);",
    "async function poll(){const p=new URLSearchParams({win:win});const cbq=new URLSearchParams(location.search).get('cb');if(cbq)p.set('cb',cbq);if(!live)p.set('end',$('sl').value);")
rep("$('ev').textContent=d.event_now?'!! BROADBAND EVENT: >= '+d.rule[0]+' weak hits from >= '+d.rule[1]+' slices in 10 s (display rule, unvalidated)':'';",
    """const al=[];if(d.event_now)al.push('BROADBAND EVENT: >= '+d.rule[0]+' weak hits from >= '+d.rule[1]+' slices in 10 s (display rule, unvalidated)');
 if(v.clipped>0)al.push('CLIPPING: '+v.clipped+' visits clipped in window, lower the gain');
 if((v.dur||0)>200||(v.durmax||0)>400)al.push('TIMING: visit mean '+(v.dur||0).toFixed(0)+' ms, max '+(v.durmax||0).toFixed(0)+' ms (normal about 173)');
 if((v.procmax||0)>100)al.push('SLOW PROCESSING: max '+v.procmax.toFixed(0)+' ms');
 $('ev').style.color=al.length?'var(--al)':'var(--txt)';$('ev').textContent=al.length?'!! '+al.join('  |  '):(d.learning>0?'learning baselines: '+d.learning+' of '+d.nslices+' slices have fewer than 20 visits, no detection there yet':'');
 $('csv').href='/export.csv?win='+d.win+(live?'':'&end='+d.end.toFixed(1));""")
rep("txt(g,'CHANNEL LOG   MHz  dB  hits',4,FS,C.txt);", "txt(g,'CHANNEL LOG '+(d.cb>25?d.cb+' kHz groups':'')+'  MHz dB hits',4,FS,C.txt);")
open('gui9e.py', 'w').write(s)
