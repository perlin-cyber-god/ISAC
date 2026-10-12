s = open('gui9g.py').read()
def rep(o, n, cnt=1):
    global s
    assert s.count(o) == cnt, (o[:70], s.count(o)); s = s.replace(o, n)
rep("class H(BaseHTTPRequestHandler):\n    def log_message",
'''def num(q, k, typ=float):
    try:
        v = typ(q[k][0]) if k in q else None
    except (ValueError, TypeError, IndexError):
        return None
    return None if (v is not None and typ is float and v != v) else v

class H(BaseHTTPRequestHandler):
    def log_message''')
rep("""                d = state(int(q['run'][0]) if 'run' in q else None, float(q['end'][0]) if 'end' in q else None, float(q.get('win', ['300'])[0]),
                          float(q['cb'][0]) if 'cb' in q else None, float(q['f0'][0]) if 'f0' in q else None, float(q['f1'][0]) if 'f1' in q else None)
                CACHE['last'] = d
            except sqlite3.Error as e:
                d = dict(CACHE.get('last') or {'empty': True}); d['stale'] = True; d['error'] = str(e)""",
"""                if not os.path.exists(DB): d = {'empty': True, 'nodb': True}
                else:
                    d = state(num(q, 'run', int), num(q, 'end'), num(q, 'win') or 300.0, num(q, 'cb'), num(q, 'f0'), num(q, 'f1'))
                    CACHE['last'] = d
            except sqlite3.Error as e:
                if 'no such table' in str(e) or 'unable to open' in str(e) or 'not a database' in str(e): d = {'empty': True, 'nodb': True}
                else: d = dict(CACHE.get('last') or {'empty': True}); d['stale'] = True; d['error'] = str(e)
            except Exception as e:
                d = {'empty': True, 'error': 'bad request: %s' % e}""")
rep("try: body = export(float(q['end'][0]) if 'end' in q else None, float(q.get('win', ['300'])[0])).encode()",
    "try: body = export(num(q, 'end'), num(q, 'win') or 300.0).encode()")
rep("if(!live)p.set('end',endv);", "if(!live&&Number.isFinite(endv))p.set('end',endv);")
rep("if(!live&&last)endv=last.end;poll()", "if(!live&&last&&Number.isFinite(last.end))endv=last.end;if(!Number.isFinite(endv))endv=0;poll()")
rep("function render(d){if(d.empty){$('info').textContent=d.scanner&&d.scanner.running?'scanner starting, first data in a few seconds...':'no data yet';return}",
    "function render(d){if(d.empty){$('info').textContent=d.scanner&&d.scanner.running?'scanner starting, first data in a few seconds...':(d.nodb?'no database yet - click BAND, pick a band, press APPLY & RESTART':(d.error||'no data yet'));return}")
rep("if(last.error&&!last.meta)$('info').textContent=last.error;else render(last)", "if(last.error&&!last.meta&&!last.empty)$('info').textContent=last.error;else render(last)")
open('gui9h.py', 'w').write(s)
