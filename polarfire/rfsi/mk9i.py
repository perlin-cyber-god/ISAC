s = open('gui9h.py').read()
o = "run = c.execute('select max(run_id) from runs8').fetchone()[0]"
assert s.count(o) == 3
s = s.replace(o, "run = latest(c)")
a = "def ro():"
assert s.count(a) == 1
s = s.replace(a, '''def latest(c):
    r = c.execute('select max(run_id) from runs8').fetchone()[0]
    if running(): return r
    v = c.execute('select max(run_id) from visits').fetchone()[0]
    return v if v is not None else r

def ro():''')
open('gui9i.py', 'w').write(s)
